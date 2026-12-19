var REMOTE_APPLICATIONS = [
  "^com\\.microsoft\\.rdc$",
  "^com\\.microsoft\\.rdc\\.mac$",
  "^com\\.microsoft\\.rdc\\.macos$",
  "^com\\.microsoft\\.rdc\\.osx\\.beta$",
  "^net\\.sf\\.cord$",
  "^com\\.thinomenon\\.RemoteDesktopConnection$",
  "^com\\.itap-mobile\\.qmote$",
  "^com\\.nulana\\.remotixmac$",
  "^com\\.p5sys\\.jump\\.mac\\.viewer$",
  "^com\\.p5sys\\.jump\\.mac\\.viewer\\.web$",
  "^com\\.teamviewer\\.TeamViewer$",
  "^com\\.2X\\.Client\\.Mac$",
  "^com\\.vmware\\.",
  "^com\\.parallels\\.",
  "^org\\.virtualbox\\.app\\.VirtualBoxVM$",
  "^com\\.citrix\\.XenAppViewer$",
];

var ITERM_APPLICATIONS = ["^com\\.googlecode\\.iterm2$"];
var CHROMIUM_BROWSER_APPLICATIONS = [
  "^com\\.google\\.Chrome$",
  "^org\\.chromium\\.Chromium$",
  "^com\\.brave\\.Browser$",
  "^com\\.microsoft\\.edgemac$",
  "^com\\.vivaldi\\.Vivaldi$",
  "^company\\.thebrowser\\.Browser$",
  "^com\\.operasoftware\\.Opera$",
  "^net\\.imput\\.helium$",
];

var ANY = ["any"];
var FN = ["fn"];
var CTRL = ["control"];
var CTRL_SHIFT = ["control", "shift"];
var COMMAND = ["command"];
var OPTION = ["option"];
var COMMAND_OPTION = ["command", "option"];
var LEFT_COMMAND = ["left_command"];
var LEFT_COMMAND_SHIFT = ["left_command", "left_shift"];
var LEFT_COMMAND_OPTION = ["left_command", "left_option"];

var UNLESS_REMOTE_APPLICATIONS = [
  {
    type: "frontmost_application_unless",
    bundle_identifiers: REMOTE_APPLICATIONS,
  },
];

var CTRL_SHORTCUTS = UNLESS_REMOTE_APPLICATIONS.concat([
  dotaFrontmost("frontmost_application_unless"),
]);

var CTRL_SHORTCUTS_EXCEPT_ITERM = CTRL_SHORTCUTS.concat([
  {
    type: "frontmost_application_unless",
    bundle_identifiers: ITERM_APPLICATIONS,
  },
]);

var ONLY_ITERM = [
  {
    type: "frontmost_application_if",
    bundle_identifiers: ITERM_APPLICATIONS,
  },
];

var ONLY_CHROMIUM_BROWSER_APPLICATIONS = [
  {
    type: "frontmost_application_if",
    bundle_identifiers: CHROMIUM_BROWSER_APPLICATIONS,
  },
];

var ONLY_GITCOMET = [
  {
    type: "frontmost_application_if",
    bundle_identifiers: ["^ai\\.autoexplore\\.gitcomet$"],
  },
];

function dotaFrontmost(type) {
  return {
    type: type,
    bundle_identifiers: ["^com\\.valvesoftware\\.dota2$"],
    file_paths: ["/dota2\\.exe$"],
  };
}

var ONLY_DOTA = [dotaFrontmost("frontmost_application_if")];

var ENGLISH_LAYOUT = {
  input_source_id: "^org\\.unknown\\.keylayout\\.English–IlyaBirmanTypography$",
};
var RUSSIAN_LAYOUT = {
  input_source_id: "^org\\.unknown\\.keylayout\\.Russian–IlyaBirmanTypography$",
};
var SWITCH_LAYOUT = [
  {
    select_input_source: RUSSIAN_LAYOUT,
    conditions: [{ type: "input_source_if", input_sources: [ENGLISH_LAYOUT] }],
  },
  {
    select_input_source: ENGLISH_LAYOUT,
    conditions: [
      { type: "input_source_unless", input_sources: [ENGLISH_LAYOUT] },
    ],
  },
];

var BUILT_IN_KEYBOARD_IN_DOTA = ONLY_DOTA.concat([
  {
    type: "device_if",
    identifiers: [{ is_built_in_keyboard: true }],
  },
]);

var EXTERNAL_KEYBOARD = [
  {
    type: "device_unless",
    identifiers: [{ is_built_in_keyboard: true }],
  },
];

function trigger(keyCode, options) {
  var event = { key_code: keyCode };
  var modifiers = options && options.modifiers;
  var optional = options && options.optional;

  if (modifiers || optional) {
    event.modifiers = {};
  }
  if (modifiers) {
    event.modifiers.mandatory = modifiers;
  }
  if (optional) {
    event.modifiers.optional = optional;
  }

  return event;
}

function press(keyCode, options) {
  var event = { key_code: keyCode };

  if (options && options.modifiers) {
    event.modifiers = options.modifiers;
  }
  if (options && options.repeat !== undefined) {
    event.repeat = options.repeat;
  }

  return event;
}

function shell(command) {
  return { shell_command: command };
}

function rule(spec) {
  var manipulator = {
    type: "basic",
    description: spec.description,
    from: spec.from,
  };

  if (spec.to) {
    manipulator.to = [spec.to];
  }
  if (spec.conditions) {
    manipulator.conditions = spec.conditions;
  }
  return manipulator;
}

function ctrlShortcuts(keys, modifiers, conditions) {
  var shifted = modifiers.indexOf("shift") !== -1;
  var prefix =
    conditions === ONLY_CHROMIUM_BROWSER_APPLICATIONS
      ? "Chromium browsers: "
      : "";
  return keys.split("").map(function (key) {
    var shortcut = (shifted ? "Shift+" : "") + key.toUpperCase();
    return rule({
      description: prefix + "Ctrl+" + shortcut + " -> Command+" + shortcut,
      from: trigger(key, { modifiers: modifiers, optional: ANY }),
      to: press(key, {
        modifiers: shifted ? LEFT_COMMAND_SHIFT : LEFT_COMMAND,
      }),
      conditions: conditions,
    });
  });
}

var RULES = [
  rule({
    description: "External keyboard: left Option -> left Command",
    from: trigger("left_option", { optional: ANY }),
    to: press("left_command"),
    conditions: EXTERNAL_KEYBOARD,
  }),
  rule({
    description: "External keyboard: left Command -> left Option",
    from: trigger("left_command", { optional: ANY }),
    to: press("left_option"),
    conditions: EXTERNAL_KEYBOARD,
  }),
  rule({
    description: "Dota 2 built-in keyboard: left Option -> left Command",
    from: trigger("left_option", { optional: ANY }),
    to: press("left_command"),
    conditions: BUILT_IN_KEYBOARD_IN_DOTA,
  }),
  {
    type: "basic",
    description:
      "Dota 2 built-in keyboard: left Command -> left Option except with Tab or backtick",
    from: trigger("left_command", { optional: ANY }),
    to: [press("left_option")],
    to_if_other_key_pressed: [
      {
        other_keys: [
          trigger("tab", { optional: ANY }),
          trigger("grave_accent_and_tilde", { optional: ANY }),
        ],
        to: [press("left_command")],
      },
    ],
    conditions: BUILT_IN_KEYBOARD_IN_DOTA,
  },
  {
    type: "basic",
    description:
      "Dota 2 built-in keyboard: left Command+Space -> open Vicinae in English",
    from: trigger("spacebar", { modifiers: ["left_option"] }),
    to: [{ select_input_source: ENGLISH_LAYOUT }],
    to_after_key_up: [shell("/opt/homebrew/bin/vicinae open")],
    conditions: BUILT_IN_KEYBOARD_IN_DOTA,
  },
  rule({
    description:
      "Dota 2 built-in keyboard: left Command+Shift+1 -> CleanShot area",
    from: trigger("1", { modifiers: ["left_option", "shift"] }),
    to: press("1", { modifiers: LEFT_COMMAND_SHIFT, repeat: false }),
    conditions: BUILT_IN_KEYBOARD_IN_DOTA,
  }),
  rule({
    description:
      "Dota 2 built-in keyboard: left Command+Shift+2 -> CleanShot fullscreen",
    from: trigger("2", { modifiers: ["left_option", "shift"] }),
    to: press("2", { modifiers: LEFT_COMMAND_SHIFT, repeat: false }),
    conditions: BUILT_IN_KEYBOARD_IN_DOTA,
  }),
  rule({
    description:
      "Dota 2 built-in keyboard: left Command+Shift+3 -> CleanShot all-in-one",
    from: trigger("3", { modifiers: ["left_option", "shift"] }),
    to: press("3", { modifiers: LEFT_COMMAND_SHIFT, repeat: false }),
    conditions: BUILT_IN_KEYBOARD_IN_DOTA,
  }),
  rule({
    description: "Fn + Backspace -> Forward Delete",
    from: trigger("delete_or_backspace", { modifiers: FN }),
    to: press("delete_forward"),
  }),
  rule({
    description: "Command + Esc -> Command + `",
    from: trigger("escape", { modifiers: LEFT_COMMAND }),
    to: press("grave_accent_and_tilde", { modifiers: LEFT_COMMAND }),
  }),
  rule({
    description: "Command + E -> Finder",
    from: trigger("e", { modifiers: COMMAND }),
    to: shell("open -a 'Finder.app'"),
    conditions: UNLESS_REMOTE_APPLICATIONS,
  }),
  rule({
    description: "Right Command+Space -> Handy dictation",
    from: trigger("spacebar", { modifiers: ["right_command"] }),
    to: press("spacebar", {
      modifiers: ["left_control", "left_option"],
      repeat: false,
    }),
  }),
  rule({
    description: "External keyboard: right Alt+Space -> Handy dictation",
    from: trigger("spacebar", { modifiers: ["right_option"] }),
    to: press("spacebar", {
      modifiers: ["left_control", "left_option"],
      repeat: false,
    }),
    conditions: EXTERNAL_KEYBOARD,
  }),
  {
    type: "basic",
    description: "Option+Space: select English, then toggle Vicinae",
    from: trigger("spacebar", { modifiers: OPTION }),
    to: [{ select_input_source: ENGLISH_LAYOUT }],
    to_after_key_up: [press("spacebar", { modifiers: OPTION, repeat: false })],
  },
  rule({
    description: "GitComet: Ctrl+Tab -> Command+Option+Right",
    from: trigger("tab", { modifiers: CTRL }),
    to: press("right_arrow", { modifiers: LEFT_COMMAND_OPTION }),
    conditions: ONLY_GITCOMET,
  }),
  rule({
    description: "GitComet: Ctrl+Shift+Tab -> Command+Option+Left",
    from: trigger("tab", { modifiers: CTRL_SHIFT }),
    to: press("left_arrow", { modifiers: LEFT_COMMAND_OPTION }),
    conditions: ONLY_GITCOMET,
  }),
  rule({
    description: "iTerm2: Ctrl+Shift+C -> Command+C",
    from: trigger("c", { modifiers: CTRL_SHIFT, optional: ANY }),
    to: press("c", { modifiers: LEFT_COMMAND }),
    conditions: ONLY_ITERM,
  }),
  rule({
    description: "iTerm2: Disable Command+R (Reset)",
    from: trigger("r", { modifiers: COMMAND }),
    conditions: ONLY_ITERM,
  }),
  ctrlShortcuts("c", CTRL_SHIFT, CTRL_SHORTCUTS),
  rule({
    description: "Ctrl+Shift+V -> Command+V",
    from: trigger("v", { modifiers: CTRL_SHIFT, optional: ANY }),
    to: press("v", { modifiers: LEFT_COMMAND }),
    conditions: CTRL_SHORTCUTS,
  }),
  ctrlShortcuts("fxzawt", CTRL_SHIFT, CTRL_SHORTCUTS),
  ctrlShortcuts("rbn", CTRL_SHIFT, ONLY_CHROMIUM_BROWSER_APPLICATIONS),
  rule({
    description: "Chromium browsers: Ctrl+Shift+I -> Command+Option+I",
    from: trigger("i", { modifiers: CTRL_SHIFT, optional: ANY }),
    to: press("i", { modifiers: LEFT_COMMAND_OPTION }),
    conditions: ONLY_CHROMIUM_BROWSER_APPLICATIONS,
  }),
  rule({
    description: "Chromium browsers: Ctrl+Shift+J -> Command+Option+J",
    from: trigger("j", { modifiers: CTRL_SHIFT, optional: ANY }),
    to: press("j", { modifiers: LEFT_COMMAND_OPTION }),
    conditions: ONLY_CHROMIUM_BROWSER_APPLICATIONS,
  }),
  rule({
    description: "Chromium browsers: Ctrl+Shift+Delete -> Command+Shift+Delete",
    from: trigger("delete_or_backspace", {
      modifiers: CTRL_SHIFT,
      optional: ANY,
    }),
    to: press("delete_or_backspace", { modifiers: LEFT_COMMAND_SHIFT }),
    conditions: ONLY_CHROMIUM_BROWSER_APPLICATIONS,
  }),
  ctrlShortcuts("123456789", CTRL_SHIFT, CTRL_SHORTCUTS),
  ctrlShortcuts("f", CTRL, CTRL_SHORTCUTS),
  ctrlShortcuts("c", CTRL, CTRL_SHORTCUTS_EXCEPT_ITERM),
  ctrlShortcuts("v", CTRL, CTRL_SHORTCUTS),
  ctrlShortcuts("x", CTRL, CTRL_SHORTCUTS_EXCEPT_ITERM),
  ctrlShortcuts("z", CTRL, CTRL_SHORTCUTS),
  rule({
    description: "Ctrl+Y -> Command+Shift+Z",
    from: trigger("y", { modifiers: CTRL, optional: ANY }),
    to: press("z", { modifiers: LEFT_COMMAND_SHIFT }),
    conditions: CTRL_SHORTCUTS,
  }),
  ctrlShortcuts("a", CTRL, CTRL_SHORTCUTS_EXCEPT_ITERM),
  ctrlShortcuts("wt", CTRL, CTRL_SHORTCUTS),
  ctrlShortcuts("rldnops", CTRL, ONLY_CHROMIUM_BROWSER_APPLICATIONS),
  rule({
    description: "Chromium browsers: Ctrl+H -> Command+Y",
    from: trigger("h", { modifiers: CTRL, optional: ANY }),
    to: press("y", { modifiers: LEFT_COMMAND }),
    conditions: ONLY_CHROMIUM_BROWSER_APPLICATIONS,
  }),
  rule({
    description: "Chromium browsers: Ctrl+U -> Command+Option+U",
    from: trigger("u", { modifiers: CTRL, optional: ANY }),
    to: press("u", { modifiers: LEFT_COMMAND_OPTION }),
    conditions: ONLY_CHROMIUM_BROWSER_APPLICATIONS,
  }),
  ctrlShortcuts("123456789", CTRL, CTRL_SHORTCUTS),
  {
    type: "basic",
    description: "Dota 2: Caps Lock -> Page Down and switch language",
    from: trigger("caps_lock", { optional: ANY }),
    to: [press("page_down", { repeat: false })].concat(SWITCH_LAYOUT),
    conditions: ONLY_DOTA,
  },
  {
    type: "basic",
    description: "Caps Lock -> switch language",
    from: trigger("caps_lock"),
    to: SWITCH_LAYOUT,
  },
  rule({
    description: "Disable Command+Q",
    from: trigger("q", { modifiers: COMMAND }),
  }),
  rule({
    description: "Disable Command+H",
    from: trigger("h", { modifiers: COMMAND }),
  }),
  rule({
    description: "Disable Command+Option+H",
    from: trigger("h", { modifiers: COMMAND_OPTION, optional: ANY }),
  }),
  rule({
    description: "Disable Command+Option+M",
    from: trigger("m", { modifiers: COMMAND_OPTION, optional: ANY }),
  }),
];

({
  description: "Keyboard modifications",
  manipulators: [].concat.apply([], RULES),
});
