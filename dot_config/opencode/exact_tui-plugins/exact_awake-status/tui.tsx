import { Rpc } from "@opencode/plugin/rpc";
import { Plugin } from "@opencode/plugin/tui";
import { createSignal, onCleanup } from "solid-js";
import { awakeReasons, awakeRpcDefinition } from "../../awake-rpc.mjs";

const AwakeRpc = Rpc.define(awakeRpcDefinition);
const reasonSet: ReadonlySet<unknown> = new Set(awakeReasons);

type SleepStatus = {
  state: "blocked" | "allowed";
  reason: string;
  activeCount: number;
};

type ViewStatus =
  SleepStatus | { state: "checking" } | { state: "disconnected" };

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null;
}

function parseStatus(value: unknown): SleepStatus | undefined {
  if (!isRecord(value)) return;
  const { state, reason, activeCount } = value;
  if (
    (state !== "blocked" && state !== "allowed") ||
    typeof reason !== "string" ||
    !reasonSet.has(reason) ||
    typeof activeCount !== "number" ||
    !Number.isSafeInteger(activeCount) ||
    activeCount < 0
  )
    return;
  return { state, reason, activeCount };
}

function statusLabel(status: ViewStatus) {
  if (status.state === "checking") return "Global sleep: checking…";
  if (status.state === "disconnected") return "Global sleep: unavailable";
  if (status.state === "blocked") {
    if (status.reason === "active")
      return `Global sleep: blocked · ${status.activeCount} active`;
    if (status.reason === "release-pending")
      return "Global sleep: blocked · release pending";
    return "Global sleep: blocked · external";
  }
  switch (status.reason) {
    case "waiting":
      return "Global sleep: allowed · waiting";
    case "idle":
      return "Global sleep: allowed · idle";
    case "battery-limit":
      return "Global sleep: allowed · battery limit";
    case "time-limit":
      return "Global sleep: allowed · time limit";
    case "permission-unavailable":
      return "Global sleep: allowed · permission unavailable";
    default:
      return "Global sleep: allowed · unavailable";
  }
}

export default Plugin.define({
  id: "awake-status",
  setup(context) {
    function Status() {
      const controller = new AbortController();
      const { signal } = controller;
      const [status, setStatus] = createSignal<ViewStatus>({
        state: "checking",
      });
      let reading = false;

      const refresh = async () => {
        if (reading || signal.aborted) return;
        reading = true;
        try {
          const result: unknown = await context.client.rpc(AwakeRpc).status(
            {},
            {
              location: context.location ?? context.data.location.default(),
              signal,
            },
          );
          if (!signal.aborted)
            setStatus(parseStatus(result) ?? { state: "disconnected" });
        } catch {
          if (!signal.aborted) setStatus({ state: "disconnected" });
        } finally {
          reading = false;
        }
      };

      const color = () => {
        const current = status();
        if (current.state === "checking") return context.theme.text.muted;
        if (current.state === "disconnected")
          return context.theme.text.feedback.warning.base;
        if (current.state === "blocked" && current.reason === "active")
          return context.theme.text.base;
        if (current.reason === "waiting" || current.reason === "idle")
          return context.theme.text.muted;
        return context.theme.text.feedback.warning.base;
      };

      const timer = setInterval(() => void refresh(), 2_000);
      void refresh();
      onCleanup(() => {
        clearInterval(timer);
        controller.abort();
      });
      return (
        <text fg={color()} wrapMode="none" flexShrink={0} truncate>
          {statusLabel(status())}
        </text>
      );
    }
    return context.ui.slot({
      append: "sidebar.footer",
      render: () => <Status />,
    });
  },
});
