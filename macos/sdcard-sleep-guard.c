#include <DiskArbitration/DiskArbitration.h>
#include <IOKit/IOMessage.h>
#include <IOKit/pwr_mgt/IOPMLib.h>
#include <dispatch/dispatch.h>
#include <errno.h>
#include <fcntl.h>
#include <libproc.h>
#include <os/log.h>
#include <signal.h>
#include <spawn.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <sys/attr.h>
#include <sys/mount.h>
#include <sys/wait.h>
#include <unistd.h>
#include <uuid/uuid.h>

extern char **environ;

enum guard_phase {
    PHASE_READY,
    PHASE_PREPARING,
    PHASE_UNMOUNTED,
    PHASE_PREPARED_MOUNTED,
    PHASE_FLUSHING,
    PHASE_RESTORING
};

struct power_request {
    bool pending;
    uint64_t generation;
    long token;
};

struct preparation_result {
    bool volume_was_mounted;
    bool opencloud_was_running;
    bool unmounted;
    bool flushed;
};

static const char *volume_path;
static const char *opencloud_executable;
static const char *opencloud_bundle_id;
static DASessionRef disk_session;
static io_connect_t power_connection;
static dispatch_queue_t work_queue;
static enum guard_phase phase;
static struct power_request can_sleep_request;
static struct power_request will_sleep_request;
static uint64_t next_generation;
static uuid_t volume_uuid;
static uuid_string_t volume_uuid_text;
static bool volume_uuid_valid;
static bool restart_opencloud;
static bool resume_requested;
static int restore_attempts;

static void restore_if_requested(void);
static void handle_sleep_request(natural_t message);

static void handle_pending_sleep_request(void) {
    if (will_sleep_request.pending) {
        handle_sleep_request(kIOMessageSystemWillSleep);
    } else if (can_sleep_request.pending) {
        handle_sleep_request(kIOMessageCanSystemSleep);
    }
}

static bool matches_volume(const struct statfs *mount) {
    return (mount->f_flags & MNT_LOCAL) && !(mount->f_flags & MNT_RDONLY) &&
           strcmp(mount->f_mntonname, volume_path) == 0;
}

static bool mounted(void) {
    struct statfs mount;
    return statfs(volume_path, &mount) == 0 && matches_volume(&mount);
}

static void volume_uuid_attributes(struct attrlist *attributes) {
    memset(attributes, 0, sizeof(*attributes));
    attributes->bitmapcount = ATTR_BIT_MAP_COUNT;
    attributes->volattr = ATTR_VOL_UUID;
}

static bool copy_volume_uuid_at_path(uuid_t uuid) {
    struct attrlist attributes = {0};
    struct {
        uint32_t length;
        uuid_t uuid;
    } result;
    volume_uuid_attributes(&attributes);
    if (getattrlist(volume_path, &attributes, &result, sizeof(result), 0) != 0) {
        os_log_error(OS_LOG_DEFAULT, "Cannot read sdcard volume UUID: %{darwin.errno}d", errno);
        return false;
    }
    uuid_copy(uuid, result.uuid);
    return true;
}

static bool copy_volume_uuid_from_fd(int fd, uuid_t uuid) {
    struct attrlist attributes = {0};
    struct {
        uint32_t length;
        uuid_t uuid;
    } result;
    volume_uuid_attributes(&attributes);
    if (fgetattrlist(fd, &attributes, &result, sizeof(result), 0) != 0) {
        os_log_error(OS_LOG_DEFAULT, "Cannot verify sdcard volume UUID: %{darwin.errno}d", errno);
        return false;
    }
    uuid_copy(uuid, result.uuid);
    return true;
}

static bool copy_volume_uuid(void) {
    if (!copy_volume_uuid_at_path(volume_uuid)) {
        return false;
    }
    uuid_unparse_upper(volume_uuid, volume_uuid_text);
    return true;
}

static bool expected_volume_mounted(void) {
    uuid_t current_uuid;
    return mounted() && volume_uuid_valid && copy_volume_uuid_at_path(current_uuid) &&
           uuid_compare(current_uuid, volume_uuid) == 0;
}

static bool flush_volume(void) {
    int fd = open(volume_path, O_RDONLY | O_DIRECTORY | O_NOFOLLOW | O_CLOEXEC);
    if (fd == -1) {
        if (errno == ENOENT) {
            return true;
        }
        os_log_error(OS_LOG_DEFAULT, "Cannot open sdcard to flush it: %{darwin.errno}d", errno);
        return false;
    }
    struct statfs mount;
    bool success = true;
    if (fstatfs(fd, &mount) == -1) {
        os_log_error(OS_LOG_DEFAULT, "Cannot inspect sdcard before sleep: %{darwin.errno}d", errno);
        success = false;
    } else if (matches_volume(&mount)) {
        uuid_t current_uuid;
        if (volume_uuid_valid &&
            (!copy_volume_uuid_from_fd(fd, current_uuid) ||
             uuid_compare(current_uuid, volume_uuid) != 0)) {
            os_log_error(OS_LOG_DEFAULT, "Refusing to flush an unexpected volume at sdcard path");
            success = false;
        } else if (fsync_volume_np(fd, SYNC_VOLUME_WAIT | SYNC_VOLUME_FULLSYNC) != 0) {
            os_log_error(OS_LOG_DEFAULT, "Cannot flush sdcard before sleep: %{darwin.errno}d", errno);
            success = false;
        }
    }
    close(fd);
    return success;
}

static bool process_matches(pid_t pid) {
    char path[PROC_PIDPATHINFO_MAXSIZE];
    int length = proc_pidpath(pid, path, sizeof(path));
    return length > 0 && strcmp(path, opencloud_executable) == 0;
}

static pid_t find_opencloud(void) {
    int required = proc_listpids(PROC_ALL_PIDS, 0, NULL, 0);
    if (required <= 0) {
        os_log_error(OS_LOG_DEFAULT, "Cannot list processes: %{darwin.errno}d", errno);
        return -1;
    }
    int capacity = required + 64 * (int)sizeof(pid_t);
    pid_t *processes = calloc(1, (size_t)capacity);
    if (processes == NULL) {
        os_log_error(OS_LOG_DEFAULT, "Cannot allocate process list");
        return -1;
    }
    int used = proc_listpids(PROC_ALL_PIDS, 0, processes, capacity);
    if (used < 0) {
        os_log_error(OS_LOG_DEFAULT, "Cannot read process list: %{darwin.errno}d", errno);
        free(processes);
        return -1;
    }
    pid_t found = 0;
    int count = used / (int)sizeof(pid_t);
    for (int index = 0; index < count; index++) {
        if (processes[index] > 0 && process_matches(processes[index])) {
            found = processes[index];
            break;
        }
    }
    free(processes);
    return found;
}

static bool wait_for_child(pid_t child, int timeout_milliseconds) {
    int status;
    for (int elapsed = 0; elapsed < timeout_milliseconds; elapsed += 100) {
        pid_t result = waitpid(child, &status, WNOHANG);
        if (result == child) {
            return WIFEXITED(status) && WEXITSTATUS(status) == 0;
        }
        if (result == -1 && errno != EINTR) {
            os_log_error(OS_LOG_DEFAULT, "Cannot wait for child process: %{darwin.errno}d", errno);
            return false;
        }
        usleep(100000);
    }
    kill(child, SIGTERM);
    for (int elapsed = 0; elapsed < 1000; elapsed += 100) {
        pid_t result = waitpid(child, &status, WNOHANG);
        if (result == child) {
            return false;
        }
        if (result == -1 && errno != EINTR) {
            return false;
        }
        usleep(100000);
    }
    kill(child, SIGKILL);
    while (waitpid(child, &status, 0) == -1 && errno == EINTR) {
    }
    return false;
}

static bool run_command(const char *executable, char *const arguments[], int timeout_milliseconds) {
    pid_t child;
    int result = posix_spawn(&child, executable, NULL, NULL, arguments, environ);
    if (result != 0) {
        os_log_error(OS_LOG_DEFAULT, "Cannot start %{public}s: %{public}s", executable,
                     strerror(result));
        return false;
    }
    return wait_for_child(child, timeout_milliseconds);
}

static bool stop_opencloud(pid_t application) {
    char *arguments[] = {(char *)opencloud_executable, "--quit", NULL};
    pid_t helper;
    int result = posix_spawn(&helper, opencloud_executable, NULL, NULL, arguments, environ);
    if (result != 0) {
        os_log_error(OS_LOG_DEFAULT, "Cannot ask OpenCloud to quit: %{public}s", strerror(result));
        return false;
    }
    bool helper_running = true;
    for (int elapsed = 0; elapsed < 5000; elapsed += 100) {
        if (!process_matches(application)) {
            if (helper_running) {
                wait_for_child(helper, 1000);
            }
            return true;
        }
        if (helper_running) {
            int status;
            pid_t waited = waitpid(helper, &status, WNOHANG);
            if (waited == helper || (waited == -1 && errno != EINTR)) {
                helper_running = false;
            }
        }
        usleep(100000);
    }
    if (helper_running) {
        wait_for_child(helper, 0);
    }
    os_log_error(OS_LOG_DEFAULT, "OpenCloud did not quit before unmount");
    return !process_matches(application);
}

static bool unmount_volume(void) {
    if (!mounted()) {
        return true;
    }
    if (!expected_volume_mounted()) {
        os_log_error(OS_LOG_DEFAULT, "Refusing to unmount an unexpected volume at sdcard path");
        return false;
    }
    char *arguments[] = {"/usr/sbin/diskutil", "quiet", "unmount", volume_uuid_text, NULL};
    run_command("/usr/sbin/diskutil", arguments, 7000);
    return !mounted();
}

static bool mount_volume(void) {
    if (mounted()) {
        if (!volume_uuid_valid) {
            return true;
        }
        if (expected_volume_mounted()) {
            return true;
        }
        os_log_error(OS_LOG_DEFAULT, "An unexpected volume is mounted at sdcard path");
        return false;
    }
    if (!volume_uuid_valid) {
        return false;
    }
    char *arguments[] = {"/usr/sbin/diskutil", "quiet", "mount", volume_uuid_text, NULL};
    run_command("/usr/sbin/diskutil", arguments, 15000);
    return expected_volume_mounted();
}

static bool launch_opencloud(void) {
    pid_t application = find_opencloud();
    if (application > 0) {
        return true;
    }
    if (application < 0) {
        return false;
    }
    char *arguments[] = {"/usr/bin/open", "-g", "-j", "-b", (char *)opencloud_bundle_id, NULL};
    if (!run_command("/usr/bin/open", arguments, 5000)) {
        return false;
    }
    for (int elapsed = 0; elapsed < 5000; elapsed += 100) {
        application = find_opencloud();
        if (application > 0) {
            return true;
        }
        if (application < 0) {
            return false;
        }
        usleep(100000);
    }
    return false;
}

static void allow_request(struct power_request *request) {
    if (request->pending) {
        request->pending = false;
        IOAllowPowerChange(power_connection, request->token);
    }
}

static void allow_all_requests(void) {
    allow_request(&can_sleep_request);
    allow_request(&will_sleep_request);
}

static void set_request(struct power_request *request, long token) {
    allow_request(request);
    request->pending = true;
    request->token = token;
    request->generation = ++next_generation;
    uint64_t generation = request->generation;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 20 * NSEC_PER_SEC),
                   dispatch_get_main_queue(), ^{
        if (request->pending && request->generation == generation) {
            os_log_error(OS_LOG_DEFAULT, "sdcard sleep preparation timed out; allowing sleep");
            allow_request(request);
        }
    });
}

static void schedule_restore_retry(void) {
    if (!resume_requested || restore_attempts >= 12) {
        return;
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC),
                   dispatch_get_main_queue(), ^{
        restore_if_requested();
    });
}

static void start_restore(void) {
    phase = PHASE_RESTORING;
    restore_attempts++;
    bool should_restart_opencloud = restart_opencloud;
    dispatch_async(work_queue, ^{
        bool volume_ready = mount_volume();
        bool opencloud_ready =
            !should_restart_opencloud || (volume_ready && launch_opencloud());
        dispatch_async(dispatch_get_main_queue(), ^{
            if (volume_ready && opencloud_ready) {
                phase = PHASE_READY;
                restart_opencloud = false;
                resume_requested = false;
                restore_attempts = 0;
            } else {
                phase = volume_ready ? PHASE_PREPARED_MOUNTED : PHASE_UNMOUNTED;
                os_log_error(OS_LOG_DEFAULT, "Cannot fully restore sdcard after sleep");
                schedule_restore_retry();
            }
            handle_pending_sleep_request();
        });
    });
}

static void restore_if_requested(void) {
    if (!resume_requested || phase == PHASE_PREPARING || phase == PHASE_FLUSHING ||
        phase == PHASE_RESTORING) {
        return;
    }
    if (phase == PHASE_READY && !restart_opencloud) {
        resume_requested = false;
        restore_attempts = 0;
        return;
    }
    start_restore();
}

static void request_restore(void) {
    if (!resume_requested) {
        restore_attempts = 0;
    }
    resume_requested = true;
    restore_if_requested();
}

static void start_final_flush(void) {
    phase = PHASE_FLUSHING;
    dispatch_async(work_queue, ^{
        bool success = flush_volume();
        bool volume_still_mounted = mounted();
        dispatch_async(dispatch_get_main_queue(), ^{
            if (!success) {
                os_log_error(OS_LOG_DEFAULT, "sdcard flush failed; allowing sleep");
            }
            phase = volume_still_mounted ? PHASE_PREPARED_MOUNTED : PHASE_UNMOUNTED;
            allow_all_requests();
            restore_if_requested();
        });
    });
}

static void start_preparation(void) {
    phase = PHASE_PREPARING;
    __block struct preparation_result result = {0};
    dispatch_async(work_queue, ^{
        result.volume_was_mounted = mounted();
        volume_uuid_valid = result.volume_was_mounted && copy_volume_uuid();
        if (result.volume_was_mounted) {
            pid_t application = find_opencloud();
            result.opencloud_was_running = application > 0;
            if (application > 0) {
                stop_opencloud(application);
            }
            if (volume_uuid_valid) {
                result.unmounted = unmount_volume();
            }
            if (!result.unmounted) {
                result.flushed = flush_volume();
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            restart_opencloud = restart_opencloud || result.opencloud_was_running;
            if (!result.volume_was_mounted) {
                phase = PHASE_READY;
            } else if (result.unmounted) {
                phase = PHASE_UNMOUNTED;
            } else {
                phase = PHASE_PREPARED_MOUNTED;
                if (!result.flushed) {
                    os_log_error(OS_LOG_DEFAULT,
                                 "sdcard unmount and fallback flush failed; allowing sleep");
                } else {
                    os_log_error(OS_LOG_DEFAULT,
                                 "sdcard unmount failed; used full-flush fallback");
                }
            }
            allow_all_requests();
            restore_if_requested();
        });
    });
}

static void handle_sleep_request(natural_t message) {
    switch (phase) {
        case PHASE_READY:
            start_preparation();
            break;
        case PHASE_UNMOUNTED:
            allow_all_requests();
            break;
        case PHASE_PREPARED_MOUNTED:
            if (message == kIOMessageSystemWillSleep) {
                start_final_flush();
            } else {
                allow_request(&can_sleep_request);
            }
            break;
        case PHASE_PREPARING:
        case PHASE_FLUSHING:
        case PHASE_RESTORING:
            break;
    }
}

static void power_changed(void *context __unused, io_service_t service __unused,
                          natural_t message, void *argument) {
    long token = (long)(intptr_t)argument;
    switch (message) {
        case kIOMessageCanSystemSleep:
            resume_requested = false;
            set_request(&can_sleep_request, token);
            handle_sleep_request(message);
            break;
        case kIOMessageSystemWillSleep:
            resume_requested = false;
            set_request(&will_sleep_request, token);
            handle_sleep_request(message);
            break;
        case kIOMessageSystemWillNotSleep:
        case kIOMessageSystemHasPoweredOn:
            request_restore();
            break;
    }
}

static void disk_changed(DADiskRef disk __unused, void *context __unused) {
    if (resume_requested) {
        restore_attempts = 0;
        restore_if_requested();
    }
}

static void volume_path_changed(DADiskRef disk, CFArrayRef keys __unused, void *context) {
    disk_changed(disk, context);
}

int main(int argc, const char *argv[]) {
    if (argc != 4 || argv[1][0] != '/' || argv[2][0] != '/' || argv[3][0] == '\0') {
        return 2;
    }
    volume_path = argv[1];
    opencloud_executable = argv[2];
    opencloud_bundle_id = argv[3];
    work_queue = dispatch_queue_create("local.sdcard-sleep-guard.work", DISPATCH_QUEUE_SERIAL);

    disk_session = DASessionCreate(kCFAllocatorDefault);
    IONotificationPortRef power_port;
    io_object_t notifier;
    power_connection = IORegisterForSystemPower(NULL, &power_port, power_changed, &notifier);
    if (disk_session == NULL || power_connection == IO_OBJECT_NULL) {
        os_log_error(OS_LOG_DEFAULT, "Cannot subscribe to disk and power notifications");
        return 1;
    }
    DARegisterDiskAppearedCallback(disk_session, NULL, disk_changed, NULL);
    DARegisterDiskDescriptionChangedCallback(disk_session, NULL, kDADiskDescriptionWatchVolumePath,
                                             volume_path_changed, NULL);
    DASessionSetDispatchQueue(disk_session, dispatch_get_main_queue());
    IONotificationPortSetDispatchQueue(power_port, dispatch_get_main_queue());
    dispatch_main();
}
