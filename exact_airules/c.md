# C

- Use the latest published ISO C standard. Check WG14 when the version is uncertain. Select the standard explicitly
  for builds, checks and CI. A draft mode or an accepted flag does not prove support. Check `__STDC_VERSION__` and
  compile, link and exercise the features used with each target's compiler, SDK and C library.
- Use the latest stable toolchain supported by the target. Prefer Apple Clang with the macOS SDK on macOS. On
  Linux, check both GCC and Clang when practical. On Windows, match the required ABI, runtime and SDK. Choose
  between compatible compilers by diagnostics, reliability and measured results on the target.
- If a required target blocks an upgrade, verify the constraint and report it. Use the newest supported mode for
  that target. Keep the others current. For release flags and CPU compatibility, follow `performance/builds.md`.
- Keep floating-point checks valid in optimized builds. Avoid `-ffast-math`, `-Ofast` and equivalent options
  when correctness depends on NaN, infinity, rounding or evaluation order. Test those cases with release flags.
- Enable strict warnings and fail on diagnostics. For GCC and Clang, start with
  `-Wall -Wextra -Wpedantic -Wconversion -Wshadow -Wformat=2 -Werror`. Check prototypes, array bounds, narrowing
  and discarded qualifiers.
- Check formatting with clang-format. Run a C linter such as clang-tidy or Cppcheck and static analysis with Clang
  or GCC `-fanalyzer`. Use the real target flags and headers where supported. In my projects, make these checks
  repeatable locally and in CI. Verify diagnostics fail the job. A formatting check is not a lint pass.
- Check ownership, buffer sizes, arithmetic overflow, short I/O, signal handling and cleanup on failure. Verify
  consequential writes against the resulting state. Test partial success, failed recovery and retry when applicable.
- For changes to memory handling or low-level I/O, exercise representative paths with AddressSanitizer and
  UndefinedBehaviorSanitizer where supported. Test the optimized build separately. Report untested targets.
- For ports, check the installed layout, launchers, runtime libraries and release consumers from a clean staging
  directory. Verify that updates replace stale binaries. Distinguish cross-compilation from native execution.
