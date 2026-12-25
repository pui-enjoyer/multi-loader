## Compact lua-loader

<img src="https://github.com/pui-enjoyer/multi-loader/releases/download/v1.0.0/menu.png" alt="multi-loader menu" width="340">

### Features

- Auto-updating bootstrapper pulling the latest `loader/multi-loader.lua` directly from this repo
- Separate `Global storage` (23 utility, movement, and visual scripts) and `Anti-aimbot scripts` (42 scripts) categories
- Limits active anti-aim scripts to one at a time to avoid conflicts
- Optional local script caching (`Save scripts locally`) and cached list metadata
- Presets for loading and toggling sets of scripts together

### Setup

Download `multi-loader.lua` from [Releases](https://github.com/pui-enjoyer/multi-loader/releases/latest) or save the snippet below as a `.lua` file (for example `multi-loader.lua`), drop it straight into your cs:go folder (next to `csgo.exe`), and load it from the `config -> lua` tab in gamesense (needs `gamesense/http`). It fetches the current `loader/multi-loader.lua` directly from this repo, so you do not have to download a new copy after updates

```lua
local http = require("gamesense/http")
local url = "https://raw.githubusercontent.com/"
    .. "pui-enjoyer/multi-loader/main/loader/multi-loader.lua"

http.get(url, function(s, r)
    if s and r.status == 200 then
        loadstring(r.body)()
    end
end)
```

### Layout

- `loader/multi-loader.lua`: main loader pulled by the bootstrapper (obfuscated to protect the source code)
- `scripts/anti-aimbot/`: 42 anti-aim Lua scripts ([credits](scripts/anti-aimbot/README.md))
- `scripts/other/`: 23 utility, movement, and visual scripts
- `LICENSE`: loader terms and third-party script notice

Most files inside are community scripts; credit belongs to their original authors
