import { Plugin } from "@opencode/plugin/tui";
import { MouseButton } from "@opentui/core";
import { createSignal, Show } from "solid-js";

type Location = NonNullable<Plugin.Context["location"]>;

export default Plugin.define({
  id: "mcp-retry",
  setup(context) {
    const [retrying, setRetrying] = createSignal<ReadonlySet<string>>(
      new Set(),
    );
    const servers = context.data.location.mcp.server;
    const isRetrying = (location: Location | undefined) =>
      !!location && retrying().has(location.directory);
    const hasFailures = (location: Location | undefined) =>
      !!location &&
      (servers
        .list(location)
        ?.some(({ status }) => status.status === "failed") ??
        false);

    const retry = async (location: Location) => {
      const { directory } = location;
      if (isRetrying(location)) return;
      setRetrying((pending) => new Set(pending).add(directory));

      try {
        const { data } = await context.client.mcp.list({ location });
        const failed = data.filter(({ status }) => status.status === "failed");
        if (!failed.length) return;

        await Promise.allSettled(
          failed.map(({ name }) =>
            context.client.experimental.mcp.connect({ server: name, location }),
          ),
        );

        const { data: current } = await context.client.mcp.list({ location });
        const connected = new Set(
          current
            .filter(({ status }) => status.status === "connected")
            .map(({ name }) => name),
        );
        const recovered = failed.filter(({ name }) =>
          connected.has(name),
        ).length;
        const complete = recovered === failed.length;
        context.ui.toast.show({
          message: complete
            ? `Reconnected ${recovered} MCP server${recovered === 1 ? "" : "s"}`
            : `Reconnected ${recovered} of ${failed.length} MCP servers. See /mcps for details.`,
          variant: complete ? "success" : "warning",
        });
      } catch {
        context.ui.toast.show({
          message: "Could not check MCP status. See /mcps for details.",
          variant: "error",
        });
      } finally {
        setRetrying((pending) => {
          const next = new Set(pending);
          next.delete(directory);
          return next;
        });
      }
    };

    context.keymap.layer(() => ({
      mode: "global",
      commands: [
        {
          id: "mcp-retry.failed",
          title: "Retry failed MCPs",
          palette: true,
          enabled:
            hasFailures(context.location) && !isRetrying(context.location),
          run: () => {
            const location = context.location;
            if (location) void retry(location);
          },
        },
      ],
    }));

    return context.ui.slot({
      append: "sidebar.content",
      render: (props) => {
        const location = () =>
          context.data.session.get(props.sessionID)?.location;
        const busy = () => isRetrying(location());

        return (
          <Show when={busy() || hasFailures(location())}>
            <text
              alignSelf="flex-start"
              fg={
                busy()
                  ? context.theme.text.muted
                  : context.theme.text.feedback.warning.base
              }
              onMouseUp={(event) => {
                const target = location();
                if (target && event.button === MouseButton.LEFT)
                  void retry(target);
              }}
            >
              {busy() ? "Retrying MCPs…" : "[ Retry failed MCPs ]"}
            </text>
          </Show>
        );
      },
    });
  },
});
