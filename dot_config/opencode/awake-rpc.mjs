export const awakeReasons = [
  "active",
  "waiting",
  "idle",
  "battery-limit",
  "time-limit",
  "permission-unavailable",
  "unavailable",
  "external",
  "release-pending",
];

export const awakeRpcDefinition = {
  id: "local.awake",
  methods: {
    status: {
      input: {
        type: "object",
        additionalProperties: false,
      },
      output: {
        type: "object",
        properties: {
          state: {
            type: "string",
            enum: ["blocked", "allowed"],
          },
          reason: {
            type: "string",
            enum: awakeReasons,
          },
          activeCount: {
            type: "integer",
            minimum: 0,
          },
        },
        required: ["state", "reason", "activeCount"],
        additionalProperties: false,
      },
    },
  },
  events: {},
};
