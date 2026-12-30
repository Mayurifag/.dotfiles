import { spawn } from "node:child_process";
import { homedir } from "node:os";
import { join } from "node:path";
import { createInterface } from "node:readline";

const servers = new Map();

function reasoningEffort(messages) {
  let calls = 0;
  for (let i = messages.length - 1; i >= 0; i--) {
    const { role, content } = messages[i];
    if (role === "user") break;
    for (const part of content) {
      if (part.type !== "tool-result") continue;
      if (part.result.type === "error") return "high";
      if (part.name === "load_tools" || part.name === "connect_mcp") continue;
      if (++calls > 1) return "high";
    }
  }
  return "low";
}

function start({ runtime, weights, id, context }) {
  const root = join(homedir(), ".local", "share", "tiny-local");
  const binary =
    process.platform === "win32" ? "llama-server.exe" : "llama-server";
  const child = spawn(
    join(root, `llama-${runtime}`, binary),
    [
      "--offline",
      "--host",
      "127.0.0.1",
      "--port",
      "0",
      "--cors-origins",
      "localhost",
      "--no-ui",
      "--no-slots",
      "--model",
      join(root, `${weights}.gguf`),
      "--alias",
      id,
      "--ctx-size",
      String(context),
      "--cache-type-k",
      "q8_0",
      "--cache-type-v",
      "q8_0",
      "--parallel",
      "1",
      "--batch-size",
      "256",
      "--ubatch-size",
      "256",
      "--cache-ram",
      "0",
      "--sleep-idle-seconds",
      "60",
    ],
    { cwd: root, stdio: ["ignore", "ignore", "pipe"], windowsHide: true },
  );
  const ready = new Promise((resolve, reject) => {
    const timer = setTimeout(() => {
      child.kill();
      reject(new Error("tiny-local startup timed out"));
    }, 90000);
    child.once("error", reject);
    child.once("close", () => {
      clearTimeout(timer);
      reject(
        new Error(
          "tiny-local failed to start. Run install/tiny-local.py from the chezmoi source.",
        ),
      );
    });
    const lines = createInterface({ input: child.stderr });
    lines.on("line", (line) => {
      const port = line.match(
        /listening on http:\/\/(?:localhost|127\.0\.0\.1):(\d+)/,
      );
      if (!port) return;
      clearTimeout(timer);
      resolve(`http://127.0.0.1:${port[1]}/v1`);
    });
  });
  return { child, ready, users: 0 };
}

function retireWhenIdle(server, url) {
  clearTimeout(server.timer);
  server.timer = setTimeout(async () => {
    const timer = server.timer;
    try {
      const response = await fetch(new URL("/props", url), {
        signal: AbortSignal.timeout(3000),
        redirect: "error",
      });
      const { is_sleeping } = await response.json();
      if (server.timer !== timer) return;
      if (is_sleeping === true) {
        server.child.kill();
        return;
      }
    } catch {
      if (server.timer !== timer) return;
    }
    retireWhenIdle(server, url);
  }, 70000);
  server.timer.unref();
}

export default {
  id: "local.tiny-local",
  async setup(ctx) {
    const { provider, id } = ctx.options;
    const matches = (model) =>
      model?.providerID === provider && model.id === id;
    const key = JSON.stringify(ctx.options);
    let server;
    for (const kind of ["context", "generate", "compaction"]) {
      await ctx.session.hook(
        kind,
        (event) => {
          if (!matches(event.model)) return;
          if (kind === "context" && event.agent === id) {
            event.system.push({
              type: "text",
              text: "Answer the user's last message directly. Treat it as the task. Be precise and follow the requested output format. Check the result before responding. Do not list capabilities or add commentary unless asked.",
            });
          }
          if (event.model.variant && event.model.variant !== "default") return;
          event.options.reasoningEffort =
            kind === "compaction" ? "low" : reasoningEffort(event.messages);
        },
        { providerID: provider },
      );
    }
    await ctx.session.hook("title", async (event) => {
      const session = await ctx.session.get({ sessionID: event.sessionID });
      if (matches(session.model ?? session.data?.model)) event.result = id;
    });
    await ctx.session.hook(
      "model.request",
      async (event) => {
        if (!matches(event.model)) return;
        if (!server || server.child.killed || server.closed) {
          let shared = servers.get(key);
          if (!shared || shared.child.killed) {
            shared = start(ctx.options);
            servers.set(key, shared);
            shared.child.once("close", () => {
              shared.closed = true;
              clearTimeout(shared.timer);
              shared.timer = undefined;
              if (servers.get(key) === shared) servers.delete(key);
            });
          }
          server = shared;
          server.users++;
        }
        event.baseURL = await server.ready;
        retireWhenIdle(server, event.baseURL);
      },
      { providerID: provider },
    );
    return () => {
      if (server && --server.users === 0 && !server.closed) server.child.kill();
    };
  },
};
