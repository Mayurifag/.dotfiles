# Dota 2 Setup

- Use `-novid` in Steam. Find `<Dota install>` with Steam → Manage → Browse local files. Preview the shared
  config on the target machine:

~~~sh
chezmoi execute-template '{{ template "dota-autoexec.cfg" . }}'
~~~

- Save the result to `<Dota install>/game/dota/cfg/autoexec.cfg` if the file is absent. If it exists, review the
  diff and merge the required settings. Ask before replacing the file.
- macOS Video: default renderer, borderless, High DPI off. Use 1680×1050 on the 16:10 M1 Pro display.
- Windows Video: Direct3D 11, native resolution, highest preset, a cap near monitor refresh, and NVIDIA Reflex if
  supported.
