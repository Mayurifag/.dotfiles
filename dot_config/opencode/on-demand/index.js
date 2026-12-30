const optional = new Set([
  "plannotator",
  "plannotator_inbox",
  "show_image",
  "webfetch",
  "websearch",
]);

const deferred = ["execute", "question", "subagent", "sudo"];
const services = {
  browse: "browse:browse",
  exa: "exa:search",
};

function prepare({ tools, system, messages, sessionID }, users) {
  const servers = tools.execute
    ? [...users.keys()].filter((name) => !users.get(name).has(sessionID))
    : [];
  if (!servers.length) delete tools.connect_mcp;
  else if (tools.connect_mcp) {
    tools.connect_mcp.input = serverInput(servers);
    tools.connect_mcp.description = `Connect for this request: ${servers.map((name) => (name === "browse" ? "browse for browser access" : "exa for web research")).join(", ")}. Load the server's skill before use.`;
  }
  if (!tools.load_tools) return;
  const last = messages.findLastIndex((message) => message.role === "user");
  const loaded = messages
    .slice(last + 1)
    .some((message) =>
      message.content.some(
        (part) =>
          part.type === "tool-result" &&
          (part.name === "load_tools" || part.name === "connect_mcp") &&
          part.result.type === "text",
      ),
    );
  const pending = loaded ? [] : deferred.filter((id) => tools[id]);
  if (!pending.length) {
    delete tools.load_tools;
    return;
  }
  for (const id of pending) delete tools[id];
  const catalog = pending.includes("execute");
  const instructions = [`Call with {} to load ${pending.join(", ")}.`];
  if (catalog)
    instructions.push(
      "Includes tool search, web, PTY, images, automation and OpenCode.",
    );
  if (pending.includes("sudo"))
    instructions.push("Use the sudo tool for root commands, never shell.");
  tools.load_tools.description = instructions.join(" ");
  for (const part of system) {
    const sources = part.metadata?.experimental?.instructions;
    if (!sources || sources.map((s) => s.text).join("\n\n") !== part.text)
      continue;
    part.text = sources
      .filter(
        ({ key }) =>
          !catalog || (key !== "core/codemode" && key !== "core/mcp-guidance"),
      )
      .map(({ key, text }) =>
        key === "core/skill-guidance"
          ? text.replace(
              /  <skill>\n    <id>(.*?)<\/id>\n    <name>.*?<\/name>\n    <description>(.*?)<\/description>\n  <\/skill>/g,
              "$1: $2",
            )
          : text,
      )
      .join("\n\n");
  }
}

function serverInput(servers) {
  return {
    type: "object",
    properties: { server: { type: "string", enum: servers } },
    required: ["server"],
    additionalProperties: false,
  };
}

export default {
  id: "local.on-demand",
  async setup(ctx) {
    const users = new Map();
    await ctx.mcp.transform((editor) => {
      for (const name of Object.keys(services)) {
        const server = editor.get(name);
        if (!server || server.disabled) {
          users.delete(name);
          continue;
        }
        if (!users.has(name)) users.set(name, new Set());
        editor.update(name, (config) => {
          config.disabled = !users.get(name).size;
        });
      }
    });
    await ctx.tool.transform((editor) => {
      editor.add({
        name: "load_tools",
        description: "Load optional tools for this request.",
        options: { codemode: false },
        input: { type: "object", properties: {}, additionalProperties: false },
        execute: async () => ({ content: "Optional tools are now available." }),
      });
      editor.add({
        name: "connect_mcp",
        description: "Connect an optional MCP server.",
        options: { codemode: false },
        input: serverInput(Object.keys(services)),
        execute: async ({ server }, { sessionID }) => {
          const sessions = users.get(server);
          if (!sessions) throw new Error(`${server} is unavailable.`);
          sessions.add(sessionID);
          try {
            await ctx.mcp.reload();
            const { data } = await ctx.mcp.list();
            const status = data.find((item) => item.name === server)?.status
              .status;
            if (status !== "connected")
              throw new Error(`${server}: ${status ?? "unavailable"}`);
          } catch (error) {
            sessions.delete(sessionID);
            if (!sessions.size) await ctx.mcp.reload();
            throw error;
          }
          return {
            content: `Connected ${server}. Load skill ${services[server]} before using execute to search({namespace:"${server}"}).`,
          };
        },
      });
      for (const { id } of editor.list()) {
        if (
          !optional.has(id) &&
          !id.startsWith("opencode_session_") &&
          !id.startsWith("opencode_worktree_")
        )
          continue;

        editor.update(id, (tool) => {
          const codemode = { ...tool.options?.codemode, pinned: false };
          if (id === "plannotator_inbox")
            codemode.description = `Requested code reviews only.\n${tool.description}`;
          tool.options = { ...tool.options, codemode };
        });
      }
    });
    await ctx.session.hook("context", (event) => prepare(event, users));
    for (const kind of ["generate", "compaction"]) {
      await ctx.session.hook(kind, (event) => {
        delete event.tools.load_tools;
        delete event.tools.connect_mcp;
      });
    }
    const controller = new AbortController();
    const events = ctx.event.subscribe({
      signal: controller.signal,
      types: [
        "session.execution.succeeded",
        "session.execution.failed",
        "session.execution.interrupted",
        "session.deleted",
      ],
    });
    void (async () => {
      for await (const event of events) {
        let changed = false;
        for (const sessions of users.values()) {
          if (sessions.delete(event.data.sessionID) && !sessions.size)
            changed = true;
        }
        if (changed) {
          try {
            await ctx.mcp.reload();
          } catch {
            console.error("Could not disconnect unused MCP servers.");
          }
        }
      }
    })().catch(() => {
      if (!controller.signal.aborted)
        console.error("MCP session cleanup stopped.");
    });
    return () => controller.abort();
  },
};
