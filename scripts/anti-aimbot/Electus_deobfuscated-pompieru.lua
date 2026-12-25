-- deobfuscated and skadooshed by mr pompierihno and zuhill

local _NAME = "electus"
local v3 = "Electus"
local v4 = "beta"
local up10 = {}
local local_config_key = "electus_configs"
local saved_configs = database.read(local_config_key)
if type(saved_configs) == "table" then up10 = saved_configs end
local tbl4 = {"Local 1", "Local 2", "Local 3"}
for _, name in ipairs(tbl4) do
    if type(up10[name]) ~= "string" then
        up10[name] = "{}"
    end
end

local function v5(kind, args)
    local creator = assert(ui[kind], "Unsupported UI constructor: " .. tostring(kind))
    return creator("AA", "Anti-aimbot angles", unpack(args))
end
local function v6(tab, group, name)
    return {ui.reference(tab, group, name)}
end
local module2 = require("vector")
local get_prop = entity.get_prop
local get_local_player = entity.get_local_player
local max, min, sqrt = math.max, math.min, math.sqrt
local v13 = pcall

local function fn(ent)
    local flags = ent and get_prop(ent, "m_fFlags") or 0
    return bit.band(flags or 0, 1) == 0
end
local function fn2(ent)
    return (ent and get_prop(ent, "m_flDuckAmount") or 0) > 0.1
end
local function fn3(n)
    return math.floor(n or 0)
end
local function fn4(ent)
    local speed_x, speed_y = get_prop(ent, "m_vecVelocity")
    local speed = math.sqrt((speed_x or 0)^2 + (speed_y or 0)^2)
    local movement = math.min(1, speed / 260)
    local duck = math.min(1, get_prop(ent, "m_flDuckAmount") or 0)
    return 58 * (1 - 0.55 * movement) * (1 - 0.35 * duck)
end
local function fn5(ent)
    local x, y = get_prop(ent, "m_vecVelocity")
    return fn3(math.min(10000, math.sqrt((x or 0)^2 + (y or 0)^2)))
-- deobfuscated and skadooshed by mr pompierihno and zuhill
end
local function fn6(degrees)
    local n = (degrees % 360 + 360) % 360
    return n > 180 and n - 360 or n
end
local function fn7(ent, animation_state, key)
    if not ent then return nil end
    if key == "m_flEyeYaw" then
        local ok, angle = pcall(get_prop, ent, "m_angEyeAngles[1]")
        if ok and type(angle) == "number" then return angle end
        local ok2, fallback = pcall(get_prop, ent, "m_flLowerBodyYawTarget")
        return ok2 and (fallback or 0) or 0
    end
    return nil
end

local notifications = {list = {}}
function notifications.new_bottom(r, g, b, parts)
    local text = ""
    for _, part in ipairs(parts or {}) do text = text .. tostring(part[1] or "") end
    notifications.list[#notifications.list+1] = {
        text = text, r = r, g = g, b = b, created = globals.realtime()
    }
end
client.set_event_callback("paint_ui", function()
    local w, h = client.screen_size()
    local now = globals.realtime()
    local active = {}
    for _, n in ipairs(notifications.list) do
        if now - n.created < 5 then active[#active+1] = n end
    end
    notifications.list = active
    for i = math.max(1,#active-5), #active do
        local n = active[i]
        if n then
            renderer.rectangle(w / 2 - 160, h - 82 - (i-1)*25, 320, 22, 15, 15, 21, 190)
            renderer.text(w / 2, h - 76 - (i-1)*25, n.r, n.g, n.b, 255, "c", 0, n.text)
        end
    end
end)
local tbl6 = notifications

local v14 = {
    draw = function(self, x, y, width, height, r, g, b, a)
        renderer.rectangle(x, y, width, height, 16, 16, 22, math.max(0,math.min(255,a or 255)))
        renderer.text(x + width/2, y + height/2 - 7, r, g, b, math.max(0,math.min(255,a or 255)), "cb", 0, "ELECTUS")
    end
-- deobfuscated and skadooshed by mr pompierihno and zuhill
}
local v16 = false
local v8 = {title = "ELECTUS", x = 0, y = 0}
function v8:init(scale, name, build, x, y)
    self.title = "ELECTUS " .. tostring(build)
    self.x, self.y = x, y
end
function v8:draw(asset, avatar)
    renderer.rectangle(self.x, self.y, 320, 23, 20, 20, 29, 205)
    renderer.text(self.x + 8, self.y + 6, 249, 185, 183, 255, "", 0, self.title)
end

local clipboard = {}
do
    local ok, ffi = pcall(require, "ffi")
    if ok then
        pcall(ffi.cdef, [[
          typedef void* HWND;
          typedef void* HGLOBAL;
          typedef unsigned int UINT;
          typedef unsigned long DWORD;
          typedef unsigned long long SIZE_T;
          int __stdcall OpenClipboard(HWND);
          int __stdcall CloseClipboard(void);
          int __stdcall EmptyClipboard(void);
          HGLOBAL __stdcall GetClipboardData(UINT);
          HGLOBAL __stdcall SetClipboardData(UINT, HGLOBAL);
          HGLOBAL __stdcall GlobalAlloc(UINT, SIZE_T);
          void* __stdcall GlobalLock(HGLOBAL);
          int __stdcall GlobalUnlock(HGLOBAL);
          SIZE_T __stdcall GlobalSize(HGLOBAL);
        ]])
        local uok, u32 = pcall(ffi.load, "user32")
        local kok, k32 = pcall(ffi.load, "kernel32")
        if uok and kok then
            function clipboard.export(s)
                if u32.OpenClipboard(nil) == 0 then return false end
                local success = false
                if u32.EmptyClipboard() ~= 0 then
                    local mem = k32.GlobalAlloc(2, #s+1)
                    if mem ~= nil then
                        local ptr = k32.GlobalLock(mem)
                        if ptr ~= nil then
                            ffi.copy(ptr, s, #s)
                            ffi.cast("char*",ptr)[#s] = 0
                            k32.GlobalUnlock(mem)
                            success = u32.SetClipboardData(1, mem) ~= nil
                        end
                    end
                end
                u32.CloseClipboard()
                return success
            end
            function clipboard.import()
                if u32.OpenClipboard(nil) == 0 then return "" end
                local mem = u32.GetClipboardData(1)
                local s = ""
                if mem ~= nil then
                    local ptr = k32.GlobalLock(mem)
                    if ptr ~= nil then
                        s = ffi.string(ptr)
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                        k32.GlobalUnlock(mem)
                    end
                end
                u32.CloseClipboard()
                return s
            end
        end
    end
end
clipboard.export = clipboard.export or function(s)
    database.write("electus_local_export", s)
end
clipboard.import = clipboard.import or function()
    return database.read("electus_local_export") or ""
end
local tbl5 = clipboard

local trace_fallback = {}
function trace_fallback.hull(a, b, mins, maxs, opts)
    local skip = opts and opts.skip and opts.skip[1] or -1
    local fraction = client.trace_line(skip, a.x,a.y,a.z, b.x,b.y,b.z)
    local end_pos = a + (b - a) * (fraction or 0)
    return {fraction = fraction or 0, end_pos = end_pos, start_pos = a,
        all_solid = fraction == 0, plane={normal = module2(0,0,1)}}
end

local function colored_span(r, g, b, a, text)
    local function ch(n) return math.floor(math.max(0,math.min(255,n or 0))) end
    return ("\7%02x%02x%02x%02x%s"):format(ch(r),ch(g),ch(b),ch(a),tostring(text or ""))
end
local function color_text(a2, b, c, d, ...)
    return ("\7%02x%02x%02x%02x"):format(a2,b,c,d) .. tostring((...))
end
local screen_w, screen_h = client.screen_size()
v8:init(0.2, v3, "[" .. v4:upper() .. "]", screen_w - 333, 11)
tbl6.new_bottom(150, 175, 245, {{"Loading"}, {"...", true}})
local a2 = 69
local flag = false
client.set_event_callback("paint_ui", function()
    if a2 <= 0 or not flag then
        if not flag then
            a2 = a2 + 2
            if a2 >= 254 then flag = true end
        end
    else
        if a2 >= 168.5 and a2 <= 169.5 then
            tbl6.new_bottom(150, 175, 245, {{"Welcome: "}, {v3 .. " ", true}})
-- deobfuscated and skadooshed by mr pompierihno and zuhill
        end
        a2 = a2 - 0.5
    end
    if a2 > 1 then
        v14:draw(screen_w/2-130,screen_h/2-30,260,60,255,255,255,a2-69)
        renderer.gradient(0,0,screen_w,screen_h,0,0,0,a2,0,0,0,a2,false)
    end
end)

local function fn8(a3, b, c, d)
    return math.deg(math.atan2(b-d, a3-c))
end
local function fn9(degrees, degrees2)
    local sn, cs = math.sin(math.rad(degrees2)), math.cos(math.rad(degrees2))
    local sn2, cs2 = math.sin(math.rad(degrees)), math.cos(math.rad(degrees))
    return cs2*cs, cs2*sn, -sn2
end
local function fn10(ent)
    if not ent or not entity.is_alive(ent) or entity.is_dormant(ent) then return false end
    for i=0,18 do
        if client.visible(entity.hitbox_position(ent,i)) then return true end
    end
    return false
end
local move_type_check, move_type_check2 = false, false
local n, n2 = 0, 0
local tbl9 = {}
tbl9.defensive = {
    cmd = 0, check = 0, defensive = 0,
    run = function(cmd)
        tbl9.defensive.cmd = cmd.command_number
        local ent = get_local_player()
        move_type_check2 = ent and get_prop(ent, "m_MoveType") == 9 or false
    end,
    predict = function(cmd)
        local ent = get_local_player()
        if not ent then return end
        move_type_check = get_prop(ent,"m_MoveType") == 9
        local tick_base = get_prop(ent,"m_nTickBase") or 0
        if cmd.command_number == tbl9.defensive.cmd then
            tbl9.defensive.defensive = math.abs(tick_base-tbl9.defensive.check)
            tbl9.defensive.check = math.max(tick_base,tbl9.defensive.check)
            tbl9.defensive.cmd = 0
        end
        if math.abs(tick_base-n) > 64 then n=0 end
        local d = 0
-- deobfuscated and skadooshed by mr pompierihno and zuhill
        if n >= tick_base then
            if tick_base < n then d=math.min(14,math.max(0,n-tick_base-1)) end
        else n=tick_base end
        n2 = d
    end
}
client.set_event_callback("predict_command",tbl9.defensive.predict)
client.set_event_callback("run_command",tbl9.defensive.run)
client.set_event_callback("level_init",function()
    tbl9.defensive.defensive=0
    tbl9.defensive.check=0
end)
local function fn11(a3,b,c,d,e,f)
    return math.sqrt((a3-d)^2+(b-e)^2)
end
local function fn12(ent,ticks,c,d,e)
    local x,y,z = get_prop(ent,"m_vecVelocity")
    return c+globals.tickinterval()*(x or 0)*ticks, d+globals.tickinterval()*(y or 0)*ticks, e+globals.tickinterval()*(z or 0)*ticks
end
local function fn13(ent)
    if not ent then return 0 end
    local x,y,z=get_prop(ent,"m_vecVelocity")
    return math.sqrt((x or 0)^2+(y or 0)^2+(z or 0)^2)
end
local function fn14(ent,cmd,speed)
    if not ent then return false end
    local weapon=entity.get_player_weapon(ent)
    if not weapon then return false end
    local throw_time=get_prop(weapon,"m_fThrowTime")
    if throw_time and throw_time ~= 0 then return false end
    if cmd.in_attack == 1 then
        local cls=entity.get_classname(weapon) or ""
        if not cls:find("Grenade") then return false end
    end
    local rules=entity.get_game_rules()
    if rules and get_prop(rules,"m_bFreezePeriod") == 1 then return false end
    if (get_prop(ent,"m_MoveType")==9 or move_type_check or move_type_check2) and speed ~= 0 then return false end
    return cmd.in_use ~= 1
end
local manual = 0
local n3 = 0
local jitter = false
local function fn15(cmd,tbl10,ent)
    cmd.force_defensive=true
    local custom = ui.get(tbl10.keysettings)
-- deobfuscated and skadooshed by mr pompierihno and zuhill
    local _, yaw = client.camera_angles()
    local threat = client.current_threat()
    if threat and manual==0 then
        local a=module2(client.eye_position())
        local b=a:to(module2(entity.get_origin(threat))+module2(0,0,40))
        local _,v=b:angles()
        yaw=v
    end
    local base=(yaw or 0)+180+manual
    if fn14(ent,cmd,fn13(ent)) then
        local defensive = tbl9.defensive.defensive > 2 and tbl9.defensive.defensive < 12
        if not defensive then
            if cmd.chokedcommands % 2 ~= 0 then
                cmd.allow_send_packet=true
                local delta=custom and ((jitter and -1 or 1)*ui.get(tbl10.jitter)+ui.get(tbl10.yaw))
                    or ((jitter and -client.random_int(39,49) or client.random_int(29,39))+9)
                cmd.yaw=base+delta
            else
                jitter=not jitter
                cmd.allow_send_packet=false
                cmd.yaw=base+(custom and ((jitter and 1 or -1)*ui.get(tbl10.body))
                    or ((jitter and 1 or -1)*client.random_int(123,169)))
            end
        else
            cmd.allow_send_packet=false
            cmd.yaw=base+(custom and ((cmd.command_number%3==1 and 1 or -1)*ui.get(tbl10.slider))
                or ((cmd.command_number%3==1 and 1 or -1)*client.random_int(122,144)))
        end
        cmd.pitch=89
    end
    cmd.roll=0
end

          (function(lib)
            lib.fs = 0
            lib.manual = 0
            lib.count = 5
            lib.auto = false

            lib.items = {
              enabled = lib.ref("aa", "anti-aimbot angles", "enabled"),
              pitch = lib.ref("aa", "anti-aimbot angles", "pitch"),
              base = lib.ref("aa", "anti-aimbot angles", "yaw base"),
              jitter = lib.ref("aa", "anti-aimbot angles", "yaw jitter"),
              yaw = lib.ref("aa", "anti-aimbot angles", "yaw"),
              body = lib.ref("aa", "anti-aimbot angles", "body yaw"),
              fsbody = lib.ref("aa", "anti-aimbot angles", "freestanding body yaw"),
-- deobfuscated and skadooshed by mr pompierihno and zuhill
              edge = lib.ref("aa", "anti-aimbot angles", "edge yaw"),
              roll = lib.ref("aa", "anti-aimbot angles", "roll"),
              fs = lib.ref("aa", "anti-aimbot angles", "freestanding")
            }

            lib.ref = {
              duck = lib.ref("rage", "other", "duck peek assist"),
              safe = lib.ref("rage", "aimbot", "force safe point"),
              baim = lib.ref("rage", "aimbot", "force body aim"),
              dt = lib.ref("rage", "aimbot", "double tap"),
              hide = lib.ref("aa", "other", "on shot anti-aim"),
              slow = lib.ref("aa", "other", "slow motion"),
              mindmg = lib.ref("rage", "aimbot", "minimum damage override")
            }

            local lib2 = {title = lib.item("new_label", {"\n"})}
            local item = lib.item
            local str4 = "new_combobox"
            local tbl10 = v4 == "beta" and {"\n\n\n", "-", "Aimbot", "Anti Aim", "Visuals", "Config"} or {"\n\n\n", "-", "Anti Aim", "Visuals", "Config"}
            lib2.menu = item(str4, tbl10)

            lib2["-"] = {
              welcome = lib.item("new_label", {color_text(249, 185, 183, 255, "Welcome:") .. color_text(125, 135, 155, 255, " ") .. v3}),
              build = lib.item("new_label", {color_text(249, 185, 183, 255, "Version:") .. color_text(125, 135, 155, 255, " ") .. v4}),
              site = lib.item("new_button", {
                "E L E C T U S",
                function()
                  client.log("[Electus] External links are disabled")
                  return
                end
              })
            }

            lib2.Aimbot = {
              recharge = lib.item("new_combobox", {color_text(249, 185, 183, 255, "Recharge:") .. color_text(125, 135, 155, 255, " Method"), "Default", "Electus"}),
              resolver = lib.item("new_combobox", {color_text(249, 185, 183, 255, "Resolver:") .. color_text(125, 135, 155, 255, " Electus"), "No", "Yes"}),
              resolvers = lib.item("new_multiselect", {"\n resolver", {"Air", "Run", "Stand", "Crouch"}}),
              peeklabel = lib.item("new_label", {color_text(249, 185, 183, 255, "Peek:") .. color_text(125, 135, 155, 255, " Use key release to avoid stuck!")}),
              peekbot = lib.item("new_combobox", {
                color_text(249, 185, 183, 255, "Peek:") .. color_text(125, 135, 155, 255, " Bot"),
                "-",
                "Default",
                "Electus",
                "Safety"
              }),
              peek_key = lib.item("new_hotkey", {"\npeek key", true}),
              peekdmg = lib.item("new_combobox", {"\nkey dmg", "-", "FPS", "Smart", "Performance"}),
              keypeek = lib.item("new_combobox", {"\nkey peek", "Peek Key: No", "Peek Key: Yes"}),
              flicker = lib.item("new_combobox", {
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                color_text(249, 185, 183, 255, "Flicker:") .. color_text(125, 135, 155, 255, " Key (Double Tap)"),
                "Left",
                "Right"
              }),
              flickertoggle = lib.item("new_hotkey", {"\nFlicker", true}),
              flickermode = lib.item("new_combobox", {"\nMode: Flicker", "Automatic", "Manual"}),
              flickermanual = lib.item("new_hotkey", {"\nInverter", true}),
              flickeroptions = lib.item("new_combobox", {"\nOptions: Flicker", "Default", "Custom"}),
              flickerlabel = lib.item("new_label", {color_text(249, 185, 183, 255, "Left/Right:") .. color_text(125, 135, 155, 255, " Default")}),
              Left = {
                fleft = lib.item("new_slider", {color_text(249, 185, 183, 255, "Left:") .. color_text(125, 135, 155, 255, " Left"), -180, 180, -20}),
                fright = lib.item("new_slider", {color_text(249, 185, 183, 255, "Left:") .. color_text(125, 135, 155, 255, " Right"), -180, 180, 30}),
                body = lib.item("new_slider", {color_text(249, 185, 183, 255, "Left:") .. color_text(125, 135, 155, 255, " Body"), -60, 60, -50}),
                delay = lib.item("new_slider", {color_text(249, 185, 183, 255, "Left:") .. color_text(125, 135, 155, 255, " Delay"), 3, 9, 3})
              },
              Right = {
                fleft = lib.item("new_slider", {color_text(249, 185, 183, 255, "Right:") .. color_text(125, 135, 155, 255, " Left"), -180, 180, -20}),
                fright = lib.item("new_slider", {color_text(249, 185, 183, 255, "Right:") .. color_text(125, 135, 155, 255, " Right"), -180, 180, 30}),
                body = lib.item("new_slider", {color_text(249, 185, 183, 255, "Right:") .. color_text(125, 135, 155, 255, " Body"), -60, 60, -50}),
                delay = lib.item("new_slider", {color_text(249, 185, 183, 255, "Right:") .. color_text(125, 135, 155, 255, " Delay"), 3, 9, 3})
              },
              baim = lib.item("new_multiselect", {
                color_text(249, 185, 183, 255, "Baim:") .. color_text(125, 135, 155, 255, " Conditions"),
                "Air",
                "Duck",
                "Standing",
                "Damage",
                "Not Height",
                "Height",
                "Peek"
              }),
              method = lib.item("new_combobox", {"\nbaim method:", "Prefer", "Force", "Dangerous", "Prefer + Safety"}),
              damage = lib.item("new_slider", {color_text(249, 185, 183, 255, "Baim:") .. color_text(125, 135, 155, 255, " Damage"), 0, 100, 50})
            }

            local tbl11 = {states = lib.item("new_combobox", {"\n\n\n\n\n", lib.states})}
            local item2 = lib.item
            local str5 = "new_multiselect"
            local tbl12 = v4 == "beta" and {"\nFeatures", "Safe Head", "Anti Backstab", "Prefer Defensive", "Defensive Modes"} or {"\nFeatures", "Safe Head", "Anti Backstab", "Defensive Modes"}
            tbl11.features = item2(str5, tbl12)
            tbl11.builder = {}
            lib2["Anti Aim"] = tbl11

            local tbl13 = {
              esp = lib.item("new_multiselect", {"\nESP", "Keybinds", "Watermark", "Arrows", "Notify", "Show Manual & FS"}),
              label = lib.item("new_label", {color_text(249, 185, 183, 255, "Keybinds:") .. color_text(125, 135, 155, 255, " ESP")}),
              color = lib.item("new_color_picker", {"\nKeybinds", 249, 185, 183}),
-- deobfuscated and skadooshed by mr pompierihno and zuhill
              fs = lib.item("new_hotkey", {"\nFS", true})
            }

            local newCombobox = v4 == "beta" and lib.item("new_combobox", {
              color_text(249, 185, 183, 255, "Keybinds:") .. color_text(125, 135, 155, 255, " Indicator"),
              "Electus",
              "Original",
              "Default"
            }) or nil

            tbl13.keybinds = newCombobox

            local newMultiselect = v4 == "beta" and lib.item("new_multiselect", {
              "\nOptions Original",
              "States",
              "Always DT",
              "Charge DT",
              "Center Keys",
              "Background",
              "Show Damage"
            }) or nil

            tbl13.options = newMultiselect
            local newCombobox2 = v4 == "beta" and lib.item("new_combobox", {"\nOriginal Background", "Default", "Custom", "RGB"}) or nil
            tbl13.background = newCombobox2
            local newColorPicker = v4 == "beta" and lib.item("new_color_picker", {"\nBackground Color", 255, 255, 255}) or nil
            tbl13.bg_color = newColorPicker
            local newSlider = v4 == "beta" and lib.item("new_slider", {"\nBackground Speed", 1, 25, 20}) or nil
            tbl13.speed = newSlider

            tbl13.disabler = lib.item("new_multiselect", {
              color_text(249, 185, 183, 255, "Keybinds:") .. color_text(125, 135, 155, 255, " FS & Disablers"),
              "Air",
              "Slow",
              "Duck",
              "Manual"
            })

            tbl13.notify = lib.item("new_multiselect", {color_text(249, 185, 183, 255, "Notify:") .. color_text(125, 135, 155, 255, " ESP"), "Hit", "Miss", "Shot"})
            tbl13.arrow = lib.item("new_combobox", {color_text(249, 185, 183, 255, "Arrows:") .. color_text(125, 135, 155, 255, " ESP"), "Default", "Simple"})
            tbl13.arrows = lib.item("new_color_picker", {"\nArrows", 249, 185, 183})
            tbl13.arrowtype = lib.item("new_combobox", {"\nArrow Type", "Dynamic", "Static"})
            tbl13.arrowshow = lib.item("new_combobox", {"\nArrow Show", "-", "Always", "Enabled"})
            tbl13.arrowfs = lib.item("new_combobox", {color_text(249, 185, 183, 255, "Arrows:") .. color_text(125, 135, 155, 255, " Freestand"), "No", "Yes"})
            tbl13.manualtype = lib.item("new_combobox", {color_text(249, 185, 183, 255, "Manual:") .. color_text(125, 135, 155, 255, " Anti Aim"), "Static", "Jitter"})
            tbl13.backward = lib.item("new_hotkey", {color_text(249, 185, 183, 255, "Manual:") .. color_text(125, 135, 155, 255, " Forward")})
            tbl13.forward = lib.item("new_hotkey", {color_text(249, 185, 183, 255, "Manual:") .. color_text(125, 135, 155, 255, " Backward")})
            tbl13.left = lib.item("new_hotkey", {color_text(249, 185, 183, 255, "Manual:") .. color_text(125, 135, 155, 255, " Left")})
            tbl13.right = lib.item("new_hotkey", {color_text(249, 185, 183, 255, "Manual:") .. color_text(125, 135, 155, 255, " Right")})
            lib2.Visuals = tbl13

            lib2.Config = {
-- deobfuscated and skadooshed by mr pompierihno and zuhill
              export = lib.item("new_button", {
                "E X P O R T",
                function()
                  local tbl14 = {}

                  for k, ref in pairs(lib.menu["Anti Aim"].builder) do
                    if type(ref) ~= "table" then
                      tbl14[k] = ui.get(ref)
                    else
                      tbl14[k] = {}

                      for k2, ref2 in pairs(ref) do
                        tbl14[k][k2] = {}

                        if type(ref2) ~= "table" then
                          tbl14[k][k2] = ui.get(ref2)
                        else
                          for k3, ref3 in pairs(ref2) do
                            tbl14[k][k2][k3] = ui.get(ref3)
                          end
                        end
                      end
                    end
                  end

                  tbl5.export(json.stringify({["electus-" .. v4] = {features = ui.get(lib.menu["Anti Aim"].features), aa = tbl14}}))
                  tbl6.new_bottom(150, 175, 245, {{"Exported config to "}, {"clipboard", true}, {"!"}})
                  return
                end
              }),
              import = lib.item("new_button", {
                "I M P O R T",
                function()
                  local tbl14 = tbl5.import()

                  local ok, result = pcall(function()
                    tbl14 = json.parse(tbl14)

                    if type(tbl14["electus-" .. v4]) == "table" then
                      tbl14 = tbl14["electus-" .. v4]
                      ui.set(lib.menu["Anti Aim"].features, tbl14.features)
                      local builder = lib.menu["Anti Aim"].builder

                      for k, value in pairs(tbl14.aa) do
                        if type(value) ~= "table" then
                          if builder[k] ~= nil then
                            ui.set(builder[k], value)
                          end
                        else
                          for k2, value2 in pairs(value) do
                            if type(value2) ~= "table" then
                              if builder[k][k2] ~= nil then
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                                ui.set(builder[k][k2], value2)
                              end
                            else
                              for k3, value3 in pairs(value2) do
                                if builder[k][k2][k3] ~= nil then
                                  ui.set(builder[k][k2][k3], value3)
                                end
                              end
                            end
                          end
                        end
                      end

                      return
                    end

                    tbl6.new_bottom(150, 175, 245, {{"Config is for a differnt version, you are using: "}, {v4, true}, {"..."}})
                    return "build"
                  end)

                  if ok then
                    if result ~= "build" then
                      tbl6.new_bottom(150, 175, 245, {{"Imported config from "}, {"clipboard", true}, {"!"}})
                    end
                  else
                    tbl6.new_bottom(150, 175, 245, {{"Error while importing, please try again! "}})
                  end

                  return
                end
              }),
              list = lib.item("new_combobox", {color_text(249, 185, 183, 255, "Config:") .. color_text(125, 135, 155, 255, " Configs"), tbl4}),
              default = lib.item("new_button", {
                "L O A D",
                function()
                  local tbl14 = up10[ui.get(lib.menu.Config.list)]

                  local ok, result = pcall(function()
                    tbl14 = json.parse(tbl14)

                    if type(tbl14["electus-" .. v4]) == "table" then
                      tbl14 = tbl14["electus-" .. v4]
                      ui.set(lib.menu["Anti Aim"].features, tbl14.features)
                      local builder = lib.menu["Anti Aim"].builder

                      for k, value in pairs(tbl14.aa) do
                        if type(value) ~= "table" then
                          if builder[k] ~= nil then
                            ui.set(builder[k], value)
                          end
                        else
                          for k2, value2 in pairs(value) do
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                            if type(value2) ~= "table" then
                              if builder[k][k2] ~= nil then
                                ui.set(builder[k][k2], value2)
                              end
                            else
                              for k3, value3 in pairs(value2) do
                                if builder[k][k2][k3] ~= nil then
                                  ui.set(builder[k][k2][k3], value3)
                                end
                              end
                            end
                          end
                        end
                      end

                      return
                    end

                    tbl6.new_bottom(150, 175, 245, {{"Config is for a differnt version, you are using: "}, {v4, true}, {"..."}})
                    return "build"
                  end)

                  if ok then
                    if result ~= "build" then
                      tbl6.new_bottom(150, 175, 245, {{"Loaded the "}, {"config", true}, {"!"}})
                    end
                  else
                    tbl6.new_bottom(150, 175, 245, {{"Error while loading, please try again! "}})
                  end

                  return
                end
              })
            }

            lib2.Config.save_local = lib.item("new_button", {"S A V E   L O C A L", function()
              local slot = ui.get(lib2.Config.list)
              local snapshot = {}
              for state, group in pairs(lib2["Anti Aim"].builder) do
                local saved_state = {}
                for key, section in pairs(group) do
                  if type(section) == "table" then
                    local saved_section = {}
                    for k, ref in pairs(section) do
                      if ref ~= nil then
                        local val = ui.get(ref)
                        saved_section[k] = val
                      end
                    end
                    saved_state[key] = saved_section
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                  elseif section ~= nil then
                    saved_state[key] = ui.get(section)
                  end
                end
                snapshot[state] = saved_state
              end
              up10[slot] = json.stringify({["electus-" .. v4] = {
                features = ui.get(lib2["Anti Aim"].features), aa = snapshot
              }})
              database.write(local_config_key, up10)
              tbl6.new_bottom(150,175,245,{{"Saved "},{slot,true},{" locally"}})
            end})
            lib.menu = lib2

            client.set_event_callback("round_prestart", function()
              lib.manual = 0
              n3 = 0
              return
            end)

            client.set_event_callback("paint_ui", function()
              if not lib.contains(ui.get(lib.menu.Visuals.esp), "Watermark") then
                if get_local_player() ~= nil then
                  local screen_w2, screen_h2 = client.screen_size()
                  local text = ui.get(lib.menu.title)

                  if v4 == "beta" then
                    local tbl14 = "\7%x%x%x%x"
                    text = text .. tbl14:format(200, 69, 69, 255) .. " [BETA]"
                  end

                  local text2 = renderer.text
                  local n4 = v4 == "beta" and 55 or 35
                  text2(screen_w2 - n4, screen_h2 - 555, 249, 185, 183, 255, "c", 0, text)
                  return
                end

                return
              end

              return nil
            end)

            local function fn16(a3, b)
              local tbl14 = {}

              for match in string.gmatch(a3, "([^" .. b .. "]+)") do
                tbl14[#tbl14 + 1] = match
              end

              return tbl14
            end

            local function fn17(ent)
              local x, y, z = entity.get_origin(get_local_player())
-- deobfuscated and skadooshed by mr pompierihno and zuhill
              local x2, y2, z2 = entity.get_origin(ent)
              return (z or 0) - 85 > (z2 or 0)
            end

            local ref, ref2 = ui.reference("rage", "aimbot", "enabled")
            local flag2 = false

            client.set_event_callback("setup_command", function(tbl14)
              if v4 == "beta" then
                if ui.get(lib.menu.Aimbot.recharge) ~= "Electus" then
                  if flag2 then
                    ui.set(ref2, "always on")
                  end
                else
                  local band_check = bit.band(get_prop(get_local_player(), "m_fFlags"), 1) == 0

                  if tbl14.quick_stop or not ui.get(lib.ref.dt[1]) or not ui.get(lib.ref.dt[2]) or not band_check and tbl14.in_jump ~= 1 or tbl14.chokedcommands ~= 1 then
                    ui.set(ref2, "always on")
                  else
                    ui.set(ref2, "on hotkey")
                    flag2 = true
                  end
                end

                local value = ui.get(lib.menu.Aimbot.baim)
                local value2 = ui.get(lib.menu.Aimbot.method)
                local value22 = value2

                if value2 == "Prefer" or value2 == "Prefer + Safety" then
                  value2 = "On"
                end

                if value2 == "Dangerous" then
                  value2 = "Off"
                end

                if 0 < #value then
                  local players, v17 = entity.get_players(true)

                  for k, ent in pairs(players) do
                    if value22 == "Prefer + Safety" or value22 == "Dangerous" then
                      plist.set(ent, "Override safe point", "-")
                    end

                    plist.set(ent, "Override prefer body aim", "-")
                    local flag3 = false

                    if lib.contains(value, "Damage") then
                      local value3 = ui.get(lib.menu.Aimbot.damage)

                      if get_prop(ent, "m_iHealth") <= value3 then
                        flag3 = true
                      end
                    end

                    if lib.contains(value, "Air") and bit.band(get_prop(ent, "m_fFlags"), 1) == 0 then
                      flag3 = true
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                    end

                    if lib.contains(value, "Duck") and 0.1 < get_prop(ent, "m_flDuckAmount") then
                      flag3 = true
                    end

                    if lib.contains(value, "Standing") and fn13(ent) < 1.1 then
                      flag3 = true
                    end

                    if lib.contains(value, "Not Height") and not fn17(ent) then
                      flag3 = true
                    end

                    if lib.contains(value, "Height") and fn17(ent) then
                      flag3 = true
                    end

                    if lib.contains(value, "Peek") and tbl14.quick_stop then
                      flag3 = true
                    end

                    if flag3 then
                      plist.set(ent, "Override prefer body aim", value2)

                      if value22 == "Prefer + Safety" or value22 == "Dangerous" then
                        plist.set(ent, "Override safe point", value2)
                      end
                    end
                  end
                end

                return
              end

              return nil
            end)

            for k, state in pairs(lib.states) do
              local builder = lib.menu["Anti Aim"].builder
              local tbl14 = {}
              local newCheckbox = state ~= "Global" and lib.item("new_checkbox", {color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Toggle")}) or nil
              tbl14.toggled = newCheckbox
              local item3 = lib.item
              local str6 = "new_combobox"
              local tbl15 = v4 == "beta" and {"\n" .. state, "Default", "Advanced", "Special", "Breaker", "Delay", "Automatic"} or {"\n" .. state, "Default", "Advanced", "Special", "Breaker"}
              tbl14.desync = item3(str6, tbl15)

              tbl14.Default = {
                mode = lib.item("new_combobox", {
                  color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Mode"),
                  "Normal",
                  "Accurate",
                  "Dangerous"
                }),
                left = lib.item("new_slider", {color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Left"), -180, 180, 0}),
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                right = lib.item("new_slider", {color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Right"), -180, 180, 0}),
                center = lib.item("new_combobox", {
                  color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Jitter"),
                  "Off",
                  "Center",
                  "Skitter"
                }),
                jitter = lib.item("new_slider", {"\n jitter: " .. state, -180, 180, 0}),
                body = lib.item("new_combobox", {
                  color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Body"),
                  "Opposite",
                  "Jitter",
                  "Static",
                  "Off"
                }),
                fake = lib.item("new_slider", {"\n body: " .. state, -180, 180, 0}),
                freestand = lib.item("new_combobox", {
                  color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Freestand"),
                  "-",
                  "Electus",
                  "Default"
                }),
                defensive = lib.item("new_combobox", {
                  color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Defensive"),
                  "-",
                  "Electus",
                  "Always"
                }),
                defensivemode = ui.new_combobox("aa", "anti-aimbot angles", "\n\ndefensive:" .. state, {"Off", "Pitch", "Spin", "Random", "Random Pitch", "Sideways"}),
                fixer = ui.new_combobox("aa", "anti-aimbot angles", "\n\nfixer" .. state, {"Default", "Electus"}),
                defensive_pitch = lib.item("new_slider", {"\n\n pitch: " .. state, -89, 89, 0})
              }

              tbl14.Advanced = {
                trigger = lib.item("new_combobox", {
                  color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Trigger"),
                  "A: Yui",
                  "B: Best",
                  "C: Experimental",
                  "Automatic"
                }),
                left = lib.item("new_slider", {color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Left\n"), -180, 180, 0}),
                right = lib.item("new_slider", {color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Right\n"), -180, 180, 0}),
                freestand = lib.item("new_combobox", {
                  color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Freestand\n"),
                  "-",
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                  "Electus",
                  "Default"
                }),
                defensive = lib.item("new_combobox", {
                  color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Defensive\n"),
                  "-",
                  "Electus",
                  "Always"
                }),
                defensivemode = ui.new_combobox("aa", "anti-aimbot angles", "\n\n\ndefensive:" .. state, {"Off", "Pitch", "Spin", "Random", "Random Pitch", "Sideways"}),
                fixer = ui.new_combobox("aa", "anti-aimbot angles", "\n\n\nfixer" .. state, {"Default", "Electus"}),
                defensive_pitch = lib.item("new_slider", {"\n\n\n pitch: " .. state, -89, 89, 0})
              }

              tbl14.Special = {
                method = lib.item("new_combobox", {
                  color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Method"),
                  "Correction",
                  "Layered",
                  "Counter"
                }),
                left = lib.item("new_slider", {color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Left\n\n\n"), -180, 180, 0}),
                right = lib.item("new_slider", {color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Right\n\n\n"), -180, 180, 0}),
                slider = lib.item("new_slider", {color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Fake"), 0, 180, 90}),
                freestand = lib.item("new_combobox", {
                  color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Freestand\n\n\n"),
                  "-",
                  "Electus",
                  "Default"
                }),
                defensive = lib.item("new_combobox", {
                  color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Defensive\n\n\n"),
                  "-",
                  "Electus",
                  "Always"
                }),
                defensivemode = ui.new_combobox("aa", "anti-aimbot angles", "\n\n\n\ndefensive:" .. state, {"Off", "Pitch", "Spin", "Random", "Random Pitch", "Sideways"}),
                fixer = ui.new_combobox("aa", "anti-aimbot angles", "\n\n\n\nfixer" .. state, {"Default", "Electus"}),
                defensive_pitch = lib.item("new_slider", {"\n\n\n\n pitch: " .. state, -89, 89, 0})
              }

              local tbl16 = {
                keysettings = lib.item("new_checkbox", {color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Settings")}),
                yaw = lib.item("new_slider", {color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Yaw\n\n\n\n"), -180, 180, 0}),
                jitter = lib.item("new_slider", {color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Jitter\n\n\n\n"), 0, 180, 40}),
                body = lib.item("new_slider", {color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Body\n\n\n\n"), 0, 180, 80}),
                slider = lib.item("new_slider", {
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                  color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Defensive\n\n\n\n"),
                  0,
                  180,
                  180
                })
              }

              local newCombobox3 = v4 == "beta" and lib.item("new_combobox", {
                color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Fake Lag\n"),
                "Default",
                "Jitter",
                "Freestand"
              }) or nil

              tbl16.fakelag = newCombobox3
              tbl14.Breaker = tbl16

              local delay = v4 == "beta" and {
                method = lib.item("new_combobox", {"\n delay method: ", "Default", "Electus"}),
                delay = lib.item("new_slider", {"\n delay timer: " .. state, 0, 10, 5}),
                left = lib.item("new_slider", {color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Left\n\n\n\n"), -180, 180, -15}),
                right = lib.item("new_slider", {color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Right\n\n\n\n"), -180, 180, 15}),
                freestand = lib.item("new_combobox", {
                  color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Freestand\n\n\n\n\n\n"),
                  "-",
                  "Electus",
                  "Default"
                }),
                defensive = lib.item("new_combobox", {
                  color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Defensive\n\n\n\n\n\n"),
                  "-",
                  "Electus",
                  "Always"
                }),
                defensivemode = ui.new_combobox("aa", "anti-aimbot angles", "\n\n\n\n\ndefensive:" .. state, {"Off", "Pitch", "Random", "Random Pitch", "Sideways"}),
                fixer = ui.new_combobox("aa", "anti-aimbot angles", "\n\n\n\n\nfixer" .. state, {"Default", "Electus"}),
                defensive_pitch = lib.item("new_slider", {"\n\n\n\n\n pitch: " .. state, -89, 89, 0})
              } or nil

              tbl14.Delay = delay

              local automatic = v4 == "beta" and {
                auto = lib.item("new_combobox", {color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Auto"), "Default", "Yui"}),
                freestand = lib.item("new_combobox", {
                  color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Freestand\n\n\n\n\n"),
                  "-",
                  "Electus",
                  "Default"
                }),
                defensive = lib.item("new_combobox", {
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                  color_text(249, 185, 183, 255, state .. ": ") .. color_text(125, 135, 155, 255, "Defensive\n\n\n\n\n"),
                  "-",
                  "Electus",
                  "Always"
                }),
                defensivemode = ui.new_combobox("aa", "anti-aimbot angles", "\ndefensive:" .. state, {"Off", "Pitch", "Random", "Random Pitch", "Sideways"}),
                fixer = ui.new_combobox("aa", "anti-aimbot angles", "\nfixer" .. state, {"Default", "Electus"}),
                defensive_pitch = lib.item("new_slider", {"\n pitch: " .. state, -89, 89, 0})
              } or nil

              tbl14.Automatic = automatic
              builder[state] = tbl14
            end

            local is_scoped_check = false
            local n4 = 0
            local tbl14 = {dt = 0, duck = 0, hide = 0, safe = 0, baim = 0, fs = 0}
            local n5 = 0

            local v17 = (function()
              local tbl15 = {}
              local n6 = 16

              for i = 1, n6 do
                tbl15[#tbl15 + 1] = 0
              end
              return tbl15
            end)()

            tbl9.dtshift = function()
              return nil
            end
            client.set_event_callback("net_update_start", tbl9.dtshift)

            local function fn18(cmd, value, value2, value3, e)
              ui.set(lib.items.enabled[1], true)
              ui.set(lib.items.base[1], "at targets")
              ui.set(lib.items.pitch[1], "default")
              ui.set(lib.items.yaw[1], "180")
              ui.set(lib.items.yaw[2], 0)
              ui.set(lib.items.jitter[1], "off")
              ui.set(lib.items.jitter[2], 0)
              ui.set(lib.items.body[1], "jitter")
              ui.set(lib.items.body[2], 0)
              ui.set(lib.items.fsbody[1], true)
              ui.set(lib.items.edge[1], false)
              ui.set(lib.items.fs[1], false)
              ui.set(lib.items.fs[2], "always on")
              ui.set(lib.items.roll[1], 0)

              if get_prop(get_local_player(), "m_nTickBase") % e ~= 0 then
                cmd.force_defensive = false
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                ui.set(lib.items.body[1], "static")
                ui.set(lib.items.yaw[2], value2)
                ui.set(lib.items.body[2], value3)
              else
                ui.set(lib.items.body[1], "off")
                ui.set(lib.items.yaw[2], value)
                cmd.force_defensive = true
                local velocity_x, velocity_y, velocity_z = get_prop(get_local_player(), "m_vecVelocity")

                if math.sqrt(velocity_x * velocity_x + velocity_y * velocity_y + velocity_z * velocity_z) < 1.1 then
                  local forwardmove = globals.tickcount() % 4 < 2 and 55 or -55
                  cmd.forwardmove = forwardmove
                  local sidemove = globals.tickcount() % 4 < 2 and 55 or -55
                  cmd.sidemove = sidemove
                end
              end

              return
            end

            local function fn19(a3)
              return globals.curtime() - a3 * globals.tickinterval()
            end

            local function fn20()
              return false
            end

            local text_w = 1
            local n6 = 0
            local n7 = 0
            local n8 = 0
            local flag3 = false
            local n9 = 0
            local n10 = 0
            local n11 = 0
            local tbl15 = {}
            local tbl16 = {}
            local tbl17 = {}
            local tbl18 = {cache = {scope = 0, state = "Global"}}

            local function fn21(a3)
              return (function(a4, b, c)
                local floor = math.floor(a4 * 6)
                local n12 = a4 * 6 - floor
                local n13 = c * (1 - b)
                local n14 = c * (1 - n12 * b)
                local n15 = c * (1 - (1 - n12) * b)
                local n16 = floor % 6
                local c2, c3, c4

                if n16 ~= 0 then
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                  if n16 ~= 1 then
                    if n16 ~= 2 then
                      if n16 ~= 3 then
                        if n16 ~= 4 then
                          c2 = n14
                          c3 = n13
                          c4 = c
                        else
                          c2 = c
                          c3 = n13
                          c4 = n15
                        end
                      else
                        c2 = c
                        c3 = n14
                        c4 = n13
                      end
                    else
                      c2 = n15
                      c3 = c
                      c4 = n13
                    end
                  else
                    c2 = n13
                    c3 = c
                    c4 = n14
                  end
                else
                  c2 = n13
                  c3 = n15
                  c4 = c
                end

                return math.floor(c4 * 255), math.floor(c3 * 255), math.floor(c2 * 255)
              end)(a3 * 0.01 % 1, 1, 1)
            end

            local n12 = 0

            local function fn22(a3)
              local flag4 = false

              if n10 % ui.get(lib.menu.Visuals.speed) == 0 then
                flag4 = true
              end

              if flag4 then
                local value, v18, v19 = ui.get(lib.menu.Visuals.color)

                if ui.get(lib.menu.Visuals.background) == "Custom" then
                  local value2, v20, v21 = ui.get(lib.menu.Visuals.bg_color)
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                  v19 = v21
                  v18 = v20
                  value = value2
                end

                if ui.get(lib.menu.Visuals.background) == "RGB" then
                  local v20, v21, v22 = fn21(n12)
                  v19 = v22
                  v18 = v21
                  value = v20
                  n12 = n12 + 1
                end

                tbl15[n10] = {w = client.random_int(0, text_w), h = 0, o = 0, a = 255, r = value, g = v18, b = v19}
              end

              for k, tbl19 in pairs(tbl15) do
                if tbl19.a >= 5 then
                  if a3 ~= 0 then
                    if 0 >= a3 then
                      tbl19.o = tbl19.o - 0.5
                    else
                      tbl19.o = tbl19.o + 0.5
                    end
                  end

                  tbl19.h = tbl19.h + client.random_int(0, 10) / 10
                  tbl19.a = tbl19.a - client.random_int(5, 25) / 10
                  tbl15[k] = tbl19
                else
                  tbl15[k] = nil
                end
              end

              return
            end

            tbl17.tick_aa = -2147483500
            tbl17.list_aa = {}
            tbl17.reset_aa = false
            tbl17.defensive_aa = 1337

            lib.callbacks = {
              menu = function()
                if ui.is_menu_open() then
                  for k, item3 in pairs(lib.items) do
                    for k2, ref3 in pairs(item3) do
                      ui.set_visible(ref3, false)
                    end
                  end

                  local value = ui.get(lib.menu.menu)

                  for k, v18 in pairs(lib.menu) do
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                    if k ~= "menu" and k ~= "title" then
                      for k2, v19 in pairs(v18) do
                        if k2 ~= "builder" then
                          if type(v19) ~= "table" then
                            local is_yes = true

                            if k2 == "resolvers" then
                              is_yes = ui.get(lib.menu.Aimbot.resolver) == "Yes"
                            end

                            if k2 == "keypeek" or k2 == "peekdmg" or k2 == "peeklabel" then
                              is_yes = ui.get(lib.menu.Aimbot.peekbot) ~= "-"
                            end

                            if k2 == "peek_key" then
                              local get_check = ui.get(lib.menu.Aimbot.peekbot) ~= "-" and ui.get(lib.menu.Aimbot.keypeek) == "Peek Key: Yes"
                              is_yes = get_check
                            end

                            if k2 == "arrow" or k2 == "arrows" or k2 == "left" or k2 == "right" or k2 == "forward" or k2 == "backward" or k2 == "arrowtype" or k2 == "arrowshow" or k2 == "arrowfs" then
                              is_yes = lib.contains(ui.get(lib.menu.Visuals.esp), "Arrows")
                            end

                            if k2 == "color" or (k2 == "label" or k2 == "fs" or k2 == "disabler" or k2 == "keybinds") then
                              is_yes = lib.contains(ui.get(lib.menu.Visuals.esp), "Keybinds")
                            end

                            if k2 == "options" then
                              local is_original = ui.get(lib.menu.Visuals.keybinds) == "Original" and lib.contains(ui.get(lib.menu.Visuals.esp), "Keybinds")
                              is_yes = is_original
                            end

                            if k2 == "background" or k2 == "speed" then
                              local is_original = ui.get(lib.menu.Visuals.keybinds) == "Original" and lib.contains(ui.get(lib.menu.Visuals.options), "Background") and lib.contains(ui.get(lib.menu.Visuals.esp), "Keybinds")
                              is_yes = is_original
                            end

                            if k2 == "bg_color" then
                              local is_custom = ui.get(lib.menu.Visuals.keybinds) == "Original" and lib.contains(ui.get(lib.menu.Visuals.options), "Background") and lib.contains(ui.get(lib.menu.Visuals.esp), "Keybinds") and ui.get(lib.menu.Visuals.background) == "Custom"
                              is_yes = is_custom
                            end

                            if k2 == "notify" then
                              is_yes = lib.contains(ui.get(lib.menu.Visuals.esp), "Notify")
                            end

                            if k2 == "fs" or k2 == "left" or k2 == "right" or k2 == "forward" or k2 == "backward" or k2 == "manualtype" then
                              is_yes = lib.contains(ui.get(lib.menu.Visuals.esp), "Show Manual & FS")
                            end

                            if k2 == "flickermanual" then
                              is_yes = ui.get(lib.menu.Aimbot.flickermode) == "Manual"
                            end

                            if k2 == "flickerlabel" then
                              is_yes = ui.get(lib.menu.Aimbot.flickeroptions) == "Default"
                            end

-- deobfuscated and skadooshed by mr pompierihno and zuhill
                            if k2 == "damage" then
                              is_yes = lib.contains(ui.get(lib.menu.Aimbot.baim), "Damage")
                            end

                            local set_visible = ui.set_visible
                            local ref3 = v19
                            local is_yes2 = k == value and is_yes
                            set_visible(ref3, is_yes2)
                          else
                            for k3, v20 in pairs(v19) do
                              local is_custom = ui.get(lib.menu.Aimbot.flicker) == k2 and ui.get(lib.menu.Aimbot.flickeroptions) == "Custom"
                              local set_visible = ui.set_visible
                              local ref3 = v20
                              local is_custom2 = k == value and is_custom
                              set_visible(ref3, is_custom2)
                            end
                          end
                        end
                      end
                    end
                  end

                  local get_check = ui.get(lib.menu.menu) == "Anti Aim"
                  local value2 = ui.get(lib.menu["Anti Aim"].states)

                  for k, tbl19 in pairs(lib.menu["Anti Aim"].builder) do
                    for k2, tbl20 in pairs(tbl19) do
                      if k2 == "toggled" or k2 == "desync" then
                        local flag4 = value2 == k

                        if k2 == "desync" and k ~= "Global" then
                          local value3 = flag4 and ui.get(tbl19.toggled)
                          flag4 = value3
                        end

                        local set_visible = ui.set_visible
                        local ref3 = tbl20
                        local get_check2 = get_check and flag4
                        set_visible(ref3, get_check2)
                      else
                        for k3, v18 in pairs(tbl20) do
                          local get_check2 = value2 == k and k2 == ui.get(tbl19.desync)
                          local get_check22 = get_check2

                          if k ~= "Global" then
                            local value3 = get_check22 and ui.get(tbl19.toggled)
                            get_check22 = value3
                          end

                          if k3 == "fake" then
                            local not_opposite = get_check22 and (ui.get(tbl20.body) ~= "Off" and ui.get(tbl20.body) ~= "Opposite")
                            get_check22 = not_opposite
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                          end

                          if k2 == "Default" and k3 == "jitter" then
                            local not_off = get_check22 and ui.get(tbl20.center) ~= "Off"
                            get_check22 = not_off
                          end

                          if k2 == "Default" and (k3 == "right" or k3 == "left") then
                            local not_normal = get_check22 and ui.get(tbl20.mode) ~= "Normal"
                            get_check22 = not_normal
                          end

                          if k2 == "Breaker" and (k3 == "yaw" or k3 == "jitter" or k3 == "body" or k3 == "slider" or k3 == "fakelag") then
                            local value3 = get_check22 and ui.get(tbl20.keysettings)
                            get_check22 = value3
                          end

                          if k3 == "defensivemode" then
                            local get_check3 = get_check22 and ui.get(tbl20.defensive) ~= "-" and lib.contains(ui.get(lib.menu["Anti Aim"].features), "Defensive Modes")
                            get_check22 = get_check3
                          end

                          if k3 == "fixer" or k3 == "defensive_pitch" then
                            local not_off = get_check22 and ui.get(tbl20.defensive) ~= "-" and ui.get(tbl20.defensivemode) ~= "Off" and lib.contains(ui.get(lib.menu["Anti Aim"].features), "Defensive Modes")
                            get_check22 = not_off

                            if k3 == "defensive_pitch" then
                              local is_sideways = get_check22 and ui.get(tbl20.defensivemode) == "Sideways"
                              get_check22 = is_sideways
                            end
                          end

                          local set_visible = ui.set_visible
                          local ref3 = v18
                          local get_check222 = get_check and get_check22
                          set_visible(ref3, get_check222)
                        end
                      end
                    end
                  end

                  return
                end

                return nil
              end,
              shutdown = function()
                if flag2 then
                  ui.set(ref2, "always on")
                end

                for k, item3 in pairs(lib.items) do
                  for k2, ref3 in pairs(item3) do
                    ui.set_visible(ref3, true)
                  end
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                end

                ui.set(lib.items.enabled[1], true)
                ui.set(lib.items.base[1], "at targets")
                ui.set(lib.items.pitch[1], "default")
                ui.set(lib.items.yaw[1], "180")
                ui.set(lib.items.yaw[2], 0)
                ui.set(lib.items.jitter[1], "off")
                ui.set(lib.items.jitter[2], 0)
                ui.set(lib.items.body[1], "opposite")
                ui.set(lib.items.body[2], 0)
                ui.set(lib.items.fsbody[1], true)
                ui.set(lib.items.edge[1], false)
                ui.set(lib.items.fs[1], false)
                ui.set(lib.items.fs[2], "always on")
                ui.set(lib.items.roll[1], 0)
                ui.set_visible(lib.items.jitter[2], false)
                ui.set_visible(lib.items.body[2], false)
                return
              end,
              aa = function(cmd)
                n6 = 0

                if v4 ~= "beta" or not lib.contains(ui.get(lib.menu.Visuals.options), "Background") then
                  n12 = 0
                  tbl15 = {}
                else
                  if cmd.sidemove ~= 0 then
                    local n13 = cmd.sidemove > 0 and -1 or 1
                    n6 = n13
                  end

                  fn22(n6)
                end

                n10 = n10 + 1
                n7 = n7 + 1
                local value = ui.get(lib.ref.dt[1]) and ui.get(lib.ref.dt[2])
                local value2 = ui.get(lib.ref.hide[1]) and ui.get(lib.ref.hide[2])

                if fn20() and value and (0 < n5 or 1 < tbl9.defensive.defensive or 0 < n2) then
                  n11 = n10 + 3
                end

                manual = lib.manual
                ui.set(lib.items.enabled[1], true)
                local set = ui.set
                local ref3 = lib.items.base[1]
                local value3 = lib.manual == 0 and "at targets" or "local view"
                set(ref3, value3)
                ui.set(lib.items.pitch[1], "default")
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                ui.set(lib.items.yaw[1], "180")
                ui.set(lib.items.edge[1], false)
                ui.set(lib.items.fs[2], "always on")
                ui.set(lib.items.roll[1], 0)
                ui.set(lib.items.fs[1], false)
                local value4 = ui.get(lib.menu.Visuals.fs)
                local ent = client.current_threat()
                local local_player = get_local_player()
                local band_check = bit.band(get_prop(local_player, "m_fFlags"), 1) == 0

                if not lib.contains(ui.get(lib.menu["Anti Aim"].features), "Anti Backstab") or ent == nil then
                  if not lib.contains(ui.get(lib.menu["Anti Aim"].features), "Safe Head") or ent == nil or lib.manual ~= 0 or value4 then
                    local velocity_x, velocity_y, velocity_z = get_prop(local_player, "m_vecVelocity")
                    local duck_amount_check = get_prop(local_player, "m_flDuckAmount") > 0.1
                    local getstate = lib.getstate
                    local in_jump_check = cmd.in_jump == 1 or band_check
                    local duck_amount_check2 = duck_amount_check
                    local dist = math.sqrt(velocity_x * velocity_x + velocity_y * velocity_y + velocity_z * velocity_z)
                    local value5 = ui.get(lib.ref.slow[1]) and ui.get(lib.ref.slow[2])
                    local state = getstate(in_jump_check, duck_amount_check2, dist, value5)

                    if state ~= "Global" and not ui.get(lib.menu["Anti Aim"].builder[state].toggled) then
                      state = "Global"
                    end

                    tbl18.cache.state = state
                    local value6 = ui.get(lib.menu.Visuals.fs)

                    if lib.contains(ui.get(lib.menu.Visuals.disabler), "Air") and (cmd.in_jump == 1 or band_check) then
                      value6 = false
                    end

                    if lib.contains(ui.get(lib.menu.Visuals.disabler), "Slow") and ui.get(lib.ref.slow[1]) and ui.get(lib.ref.slow[2]) then
                      value6 = false
                    end

                    if lib.contains(ui.get(lib.menu.Visuals.disabler), "Duck") and duck_amount_check then
                      value6 = false
                    end

                    if lib.contains(ui.get(lib.menu.Visuals.disabler), "Manual") and lib.manual ~= 0 then
                      value6 = false
                    end

                    ui.set(lib.items.fs[1], value6)
                    local value22 = value or value2
                    local flag4 = not value22

                    if v4 ~= "beta" or not ui.get(lib.menu.Aimbot.flickertoggle) or not value or value6 or lib.manual ~= 0 then
                      local value7 = ui.get(lib.menu["Anti Aim"].builder[state].desync)
                      local tbl19 = lib.menu["Anti Aim"].builder[state][value7]
                      local value8 = false

                      if value7 ~= "Breaker" and ui.get(tbl19.freestand) == "Default" then
                        value8 = true
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                      end

                      ui.set(lib.items.fsbody[1], value8)

                      if value7 == "Default" then
                        local chokedcommands_check = cmd.chokedcommands ~= 0

                        if ui.get(tbl19.mode) == "Dangerous" then
                          chokedcommands_check = cmd.chokedcommands == 0
                        end

                        if ui.get(tbl19.mode) == "Normal" then
                          ui.set(lib.items.yaw[2], lib.manual)
                        elseif chokedcommands_check then
                          local max2 = math.max
                          local n13 = -60
                          local min2 = math.min
                          local n14 = 60
                          local floor = math.floor
                          local pose_parameter = get_prop(local_player, "m_flPoseParameter", 11) or 0

                          if 0 >= max2(n13, min2(n14, floor(pose_parameter * 120 - 60 + 0.5))) then
                            ui.set(lib.items.yaw[2], lib.clamp(ui.get(tbl19.left) + lib.manual))
                          else
                            ui.set(lib.items.yaw[2], lib.clamp(ui.get(tbl19.right) + lib.manual))
                          end
                        end

                        ui.set(lib.items.jitter[1], ui.get(tbl19.center))
                        local tbl20 = ui.get(tbl19.body)

                        if tbl20:lower() ~= "off" then
                          ui.set(lib.items.jitter[2], ui.get(tbl19.jitter))
                        else
                          ui.set(lib.items.jitter[2], 0)
                        end

                        ui.set(lib.items.body[1], ui.get(tbl19.body))
                        local tbl21 = ui.get(tbl19.body)

                        if tbl21:lower() ~= "opposite" then
                          ui.set(lib.items.body[2], ui.get(tbl19.fake))
                        else
                          ui.set(lib.items.body[2], 0)
                        end
                      end

                      if v4 == "beta" and value7 == "Delay" then
                        local chokedcommands_check = cmd.chokedcommands ~= 0

                        if ui.get(tbl19.method) == "Electus" then
                          chokedcommands_check = cmd.chokedcommands == 0
                        end

                        if chokedcommands_check then
                          local v18 = n9

                          if ui.get(tbl19.delay) > v18 then
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                            n9 = n9 + 1
                          else
                            n9 = 0
                            flag3 = not flag3
                          end
                        end

                        ui.set(lib.items.jitter[1], "off")
                        ui.set(lib.items.jitter[2], 0)
                        ui.set(lib.items.body[1], "static")
                        local set2 = ui.set
                        local ref4 = lib.items.yaw[2]
                        local value9 = flag3 and ui.get(tbl19.left) or ui.get(tbl19.right)
                        set2(ref4, value9)
                        local set3 = ui.set
                        local ref5 = lib.items.body[2]
                        local value10 = flag3 and -123 or 123
                        set3(ref5, value10)
                      end

                      if v4 == "beta" and value7 == "Automatic" then
                        ui.set(lib.items.jitter[1], "off")
                        ui.set(lib.items.jitter[2], 0)
                        ui.set(lib.items.body[1], "static")
                        client.random_int(3, 6)
                        local ent2 = ent

                        if ent2 == nil then
                          ent2 = 123
                        end

                        if cmd.command_number % 321 == 1 then
                          tbl16 = {}
                        end

                        if tbl16[ent2] == nil then
                          if ui.get(tbl19.auto) ~= "Yui" then
                            tbl16[ent2] = {
                              trigger = client.random_int(4, 8),
                              left = client.random_int(3, 9),
                              right = 11,
                              body = client.random_int(30, 45)
                            }
                          else
                            tbl16[ent2] = {trigger = 3, left = client.random_int(3, 9), right = 11, body = client.random_int(30, 45)}
                          end
                        end

                        if cmd.command_number % tbl16[ent2].trigger == 1 then
                          lib.auto = not lib.auto

                          if not lib.auto then
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                            ui.set(lib.items.body[2], tbl16[ent2].body)
                            ui.set(lib.items.yaw[2], lib.clamp(tbl16[ent2].left + lib.manual))
                          else
                            ui.set(lib.items.body[2], -tbl16[ent2].body)
                            ui.set(lib.items.yaw[2], lib.clamp(tbl16[ent2].right + lib.manual))
                          end
                        end
                      end

                      if value7 == "Advanced" then
                        ui.set(lib.items.jitter[1], "off")
                        ui.set(lib.items.jitter[2], 0)
                        ui.set(lib.items.body[1], "static")
                        local rand = client.random_int(3, 6)

                        if ui.get(tbl19.trigger) == "A: Yui" then
                          rand = 5
                        end

                        if ui.get(tbl19.trigger) == "B: Best" then
                          rand = 6
                        end

                        if ui.get(tbl19.trigger) == "C: Experimental" then
                          if rand == 1 or rand == 2 then
                            rand = 9
                          else
                            rand = rand + 1
                          end
                        end

                        if cmd.command_number % rand == 1 then
                          lib.auto = not lib.auto

                          if not lib.auto then
                            ui.set(lib.items.body[2], 123)
                            ui.set(lib.items.yaw[2], lib.clamp(ui.get(tbl19.left) + lib.manual))
                          else
                            ui.set(lib.items.body[2], -123)
                            ui.set(lib.items.yaw[2], lib.clamp(ui.get(tbl19.right) + lib.manual))
                          end
                        end
                      end

                      if value7 == "Special" then
                        local count = lib.count
                        lib.count = lib.count + 1

                        if 9 < lib.count then
                          lib.count = 6
                        end

                        if ui.get(tbl19.method) == "Correction" then
                          count = 6
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                        end

                        if ui.get(tbl19.method) == "Layered" then
                          count = 7 + count % 2
                        end

                        ui.set(lib.items.jitter[1], "off")
                        ui.set(lib.items.jitter[2], 0)
                        ui.set(lib.items.body[1], "static")

                        if cmd.command_number % count >= count / 2 then
                          ui.set(lib.items.body[2], ui.get(tbl19.slider))

                          if cmd.chokedcommands == 0 then
                            ui.set(lib.items.yaw[2], lib.clamp(ui.get(tbl19.left) + lib.manual))
                          end
                        else
                          ui.set(lib.items.body[2], -ui.get(tbl19.slider))

                          if cmd.chokedcommands == 0 then
                            ui.set(lib.items.yaw[2], lib.clamp(ui.get(tbl19.right) + lib.manual))
                          end
                        end
                      end

                      if value7 ~= "Breaker" then
                        if value7 ~= "Breaker" and lib.manual == 0 then
                          if ui.get(tbl19.freestand) == "Electus" and lib.fs ~= 0 then
                            ui.set(lib.items.yaw[2], 0)
                            ui.set(lib.items.jitter[1], "off")
                            ui.set(lib.items.jitter[2], 0)
                            ui.set(lib.items.body[1], "static")

                            if lib.fs ~= 1 then
                              ui.set(lib.items.body[2], -123)
                            else
                              ui.set(lib.items.body[2], 123)
                            end
                          end

                          if ui.get(tbl19.defensive) ~= "-" then
                            if ui.get(tbl19.defensive) ~= "Always" then
                              local command_number_check = cmd.command_number % 3 ~= 1 or cmd.weaponselect ~= 0 or cmd.quick_stop == 1
                              cmd.force_defensive = command_number_check
                            else
                              cmd.force_defensive = true
                            end
                          end

                          local defensive_check = tbl9.defensive.defensive > 3 and tbl9.defensive.defensive < 11

                          if lib.contains(ui.get(lib.menu["Anti Aim"].features), "Prefer Defensive") then
                            defensive_check = n2 > 0
                          end

                          if flag4 or not lib.contains(ui.get(lib.menu["Anti Aim"].features), "Defensive Modes") or ui.get(tbl19.defensive) == "-" or ui.get(tbl19.defensivemode) == "Off" or value6 then
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                            defensive_check = false
                          end

                          tbl17.normal_aa = true
                          tbl17.tick_aa = tbl17.tick_aa + 1
                          tbl17.list_aa[tbl17.tick_aa] = {aa = ui.get(lib.items.yaw[2])}

                          if defensive_check then
                            local value9 = ui.get(tbl19.defensivemode)
                            tbl17.normal_aa = false

                            if value9 ~= "Pitch" then
                              if value9 ~= "Random" then
                                if value9 ~= "Random Pitch" then
                                  if value9 == "Sideways" then
                                    ui.set(lib.items.pitch[1], "custom")
                                    ui.set(lib.items.pitch[2], ui.get(tbl19.defensive_pitch))
                                    local set2 = ui.set
                                    local ref4 = lib.items.yaw[2]
                                    local value10 = cmd.command_number % 6 > 3 and 111 or -111
                                    set2(ref4, value10)
                                  end
                                else
                                  local set2 = ui.set
                                  local ref4 = lib.items.pitch[1]
                                  local value10 = cmd.command_number % 4 > 2 and "up" or "down"
                                  set2(ref4, value10)
                                  ui.set(lib.items.yaw[2], client.random_int(-180, 180))
                                end
                              else
                                ui.set(lib.items.yaw[2], client.random_int(-180, 180))
                              end
                            else
                              ui.set(lib.items.pitch[1], "up")
                            end

                            if value9 ~= "Pitch" then
                              tbl17.reset_aa = true
                              tbl17.defensive_aa = ui.get(lib.items.yaw[2])
                            end
                          end

                          tbl17.list_aa[tbl17.tick_aa].check = tbl17.normal_aa

                          if tbl17.normal_aa and tbl17.reset_aa and ui.get(tbl19.fixer) == "Electus" then
                            tbl17.reset_aa = false

                            for i = 1, 69 do
                              local record = tbl17.list_aa[tbl17.tick_aa - i]
                              if record and record.check and tbl17.defensive_aa ~= record.aa then
                                ui.set(lib.items.yaw[2], record.aa)
                                break
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                              end
                            end
                          end
                        end

                        if lib.manual ~= 0 then
                          ui.set(lib.items.yaw[2], lib.manual)
                          ui.set(lib.items.jitter[1], "off")
                          ui.set(lib.items.jitter[2], 0)
                          local value9 = ui.get(lib.menu.Visuals.manualtype)
                          ui.set(lib.items.body[1], value9)

                          if value9 ~= "Jitter" then
                            ui.set(lib.items.body[2], -22)
                          else
                            ui.set(lib.items.body[2], 0)
                          end

                          ui.set(lib.items.fsbody[1], false)
                        end

                        return
                      end

                      ui.set(lib.items.enabled[1], true)
                      local set2 = ui.set
                      local ref4 = lib.items.base[1]
                      local value9 = lib.manual == 0 and "at targets" or "local view"
                      set2(ref4, value9)
                      ui.set(lib.items.pitch[1], "default")
                      ui.set(lib.items.yaw[1], "180")
                      ui.set(lib.items.yaw[2], lib.manual - 5)
                      ui.set(lib.items.jitter[1], "random")
                      ui.set(lib.items.jitter[2], -5)
                      ui.set(lib.items.body[1], "jitter")
                      ui.set(lib.items.body[2], 0)
                      ui.set(lib.items.fsbody[1], true)
                      ui.set(lib.items.edge[1], false)
                      ui.set(lib.items.fs[1], value6)
                      ui.set(lib.items.fs[2], "always on")
                      ui.set(lib.items.roll[1], 0)

                      if flag4 or cmd.chokedcommands ~= 0 and cmd.chokedcommands ~= 1 or lib.manual ~= 0 or value6 then
                        if v4 == "beta" and ui.get(tbl19.fakelag) ~= "Default" then
                          ui.set(lib.items.fsbody[1], false)
                          ui.set(lib.items.yaw[2], lib.manual)

                          if ui.get(tbl19.fakelag) ~= "Jitter" then
                            ui.set(lib.items.jitter[1], "off")
                            ui.set(lib.items.jitter[2], 0)
                            ui.set(lib.items.body[1], "static")

                            if lib.fs == 0 then
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                              local set3 = ui.set
                              local ref5 = lib.items.body[2]
                              local value10 = n10 % 10 > 5 and 180 or -180
                              set3(ref5, value10)
                            else
                              local set3 = ui.set
                              local ref5 = lib.items.body[2]
                              local value10 = lib.fs == 0 and 180 or -180
                              set3(ref5, value10)
                            end
                          else
                            ui.set(lib.items.jitter[1], "off")
                            ui.set(lib.items.jitter[2], 0)
                          end
                        end
                      end

                      ui.set(lib.items.yaw[2], lib.manual)
                      ui.set(lib.items.jitter[1], "off")
                      ui.set(lib.items.jitter[2], 0)
                      ui.set(lib.items.body[1], "static")
                      return fn15(cmd, tbl19, local_player)
                    end

                    ui.get(lib.menu.Aimbot.flicker)

                    if ui.get(lib.menu.Aimbot.flickermode) ~= "Automatic" then
                      local str6 = ui.get(lib.menu.Aimbot.flickermanual) and "Right" or "Left"
                      local v18 = str6
                      local value7 = ui.get(lib.menu.Aimbot[v18].fleft)
                      local value8 = ui.get(lib.menu.Aimbot[v18].fright)
                      local value9 = ui.get(lib.menu.Aimbot[v18].body)
                      local value10 = ui.get(lib.menu.Aimbot[v18].delay)

                      if ui.get(lib.menu.Aimbot.flickeroptions) == "Default" then
                        local n13 = v18 == "Left" and -63 or 63
                        value7 = n13
                        local n14 = v18 == "Left" and 9 or -9
                        value8 = n14
                        value9 = -40
                        value10 = 7
                      end

                      return fn18(cmd, value7, value8, value9, value10)
                    end

                    if lib.fs == 0 then
                    end

                    local str6 = lib.fs == 1 and "Right" or "Left"
                    local v18 = str6
                    local value7 = ui.get(lib.menu.Aimbot[v18].fleft)
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                    local value8 = ui.get(lib.menu.Aimbot[v18].fright)
                    local value9 = ui.get(lib.menu.Aimbot[v18].body)
                    local value10 = ui.get(lib.menu.Aimbot[v18].delay)

                    if ui.get(lib.menu.Aimbot.flickeroptions) == "Default" then
                      local n13 = v18 == "Left" and -63 or 63
                      value7 = n13
                      local n14 = v18 == "Left" and 9 or -9
                      value8 = n14
                      value9 = -40
                      value10 = 7
                    end

                    return fn18(cmd, value7, value8, value9, value10)
                  end

                  local weapon = entity.get_player_weapon(local_player)

                  if fn17(ent) or weapon ~= nil and entity.get_classname(weapon) == "CKnife" then
                    local x, y, z = entity.get_origin(ent)
                    local x2, y2, z2 = entity.get_origin(local_player)

                    if x == nil or x2 == nil then
                    end

                    for i = 1, 9 do
                      local v18, v19, v20 = fn12(local_player, i, x2, y2, z2)

                      if 250 < math.abs(fn11(x, y, z, v18, v19, v20)) or weapon ~= nil and entity.get_classname(weapon) == "CKnife" then
                        ui.set(lib.items.yaw[2], 0)
                        ui.set(lib.items.jitter[1], "off")
                        ui.set(lib.items.jitter[2], 0)
                        ui.set(lib.items.body[1], "opposite")
                        ui.set(lib.items.body[2], 0)
                        ui.set(lib.items.fsbody[1], true)
                        cmd.force_defensive = true
                        return nil
                      end
                    end
                  end
                end

                local weapon = entity.get_player_weapon(ent)

                if weapon == nil or entity.get_classname(weapon) ~= "CKnife" then
                end

                local x, y, z = entity.get_origin(ent)
                local x2, y2, z2 = entity.get_origin(local_player)

                if x == nil or x2 == nil then
                end

                for i = 1, 9 do
                  local v18, v19, v20 = fn12(local_player, i, x2, y2, z2)
                  if math.abs(fn11(x, y, z, v18, v19, v20)) < 169 then
                  ui.set(lib.items.yaw[2], 180)
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                  ui.set(lib.items.jitter[1], "off")
                  ui.set(lib.items.jitter[2], 0)
                  ui.set(lib.items.body[1], "jitter")
                  ui.set(lib.items.body[2], 0)
                  ui.set(lib.items.fsbody[1], true)
                  cmd.force_defensive = true
                  do return nil end
                  end
                end
              end,
              arrow = function()
                local tick = globals.tickcount()
                ui.set(lib.menu.Visuals.left, "on hotkey")
                ui.set(lib.menu.Visuals.right, "on hotkey")
                ui.set(lib.menu.Visuals.backward, "on hotkey")
                ui.set(lib.menu.Visuals.forward, "on hotkey")

                if ui.get(lib.menu.Visuals.left) and n3 < tick - 11 then
                  local lib3 = lib
                  local manual2 = lib.manual == -90 and 0 or -90
                  lib3.manual = manual2
                  n3 = tick
                end

                if ui.get(lib.menu.Visuals.right) and n3 < tick - 11 then
                  local lib3 = lib
                  local manual2 = lib.manual == 90 and 0 or 90
                  lib3.manual = manual2
                  n3 = tick
                end

                if ui.get(lib.menu.Visuals.backward) and n3 < tick - 11 then
                  local lib3 = lib
                  local manual2 = lib.manual == 180 and 0 or 180
                  lib3.manual = manual2
                  n3 = tick
                end

                if ui.get(lib.menu.Visuals.forward) and n3 < tick - 11 then
                  local lib3 = lib
                  local manual2 = lib.manual == 1 and 0 or 1
                  lib3.manual = manual2
                  n3 = tick
                end

                if lib.contains(ui.get(lib.menu.Visuals.esp), "Arrows") then
                  local local_player = get_local_player()
                  if local_player == nil or not entity.is_alive(local_player) then
                    return nil
                  end
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                  local r, g, b = ui.get(lib.menu.Visuals.arrows)
                  local velocity_x, velocity_y, velocity_z = get_prop(local_player, "m_vecVelocity")
                  local n13 = math.sqrt(velocity_x * velocity_x + velocity_y * velocity_y + velocity_z * velocity_z) / 10
                  local n14 = screen_w / 2
                  local y = screen_h / 2

                  if ui.get(lib.menu.Visuals.arrowtype) == "Static" then
                    n13 = 15
                  end

                  local is_always = ui.get(lib.menu.Visuals.arrowshow) == "Always"
                  local is_enabled = ui.get(lib.menu.Visuals.arrowshow) == "Enabled"

                  if ui.get(lib.menu.Visuals.arrow) ~= "Default" then
                    if is_always then
                      renderer.text(n14 + -(50 + n13), y - 2, 69, 69, 69, 155, "cb+", 0, "<")
                      renderer.text(n14 + 50 + n13, y - 2, 69, 69, 69, 155, "cb+", 0, ">")
                    end

                    if lib.manual == -90 and (is_enabled or is_always) then
                      renderer.text(n14 + -(50 + n13), y - 2, r, g, b, 255, "cb+", 0, "<")
                    end

                    if lib.manual == 90 and (is_enabled or is_always) then
                      renderer.text(n14 + 50 + n13, y - 2, r, g, b, 255, "cb+", 0, ">")
                    end

                    if ui.get(lib.menu.Visuals.arrowfs) == "Yes" then
                      if lib.fs == 1 then
                        renderer.text(n14 + -(60 + n13), y, 255, 255, 255, 255, "cb", 0, "<")
                      end

                      if lib.fs == -1 then
                        renderer.text(n14 + 60 + n13, y, 255, 255, 255, 255, "cb", 0, ">")
                      end
                    end
                  else
                    if is_always then
                      renderer.text(n14 + 50 + n13, y - 2.5, 69, 69, 69, 155, "c+", 0, "â¯ˆ")
                      renderer.text(n14 + -(50 + n13), y - 2.5, 69, 69, 69, 155, "c+", 0, "â¯‡")
                    end

                    if lib.manual == -90 and (is_enabled or is_always) then
                      renderer.text(n14 + -(50 + n13), y - 2.5, r, g, b, 255, "c+", 0, "â¯‡")
                    end

                    if lib.manual == 90 and (is_enabled or is_always) then
                      renderer.text(n14 + 50 + n13, y - 2.5, r, g, b, 255, "c+", 0, "â¯ˆ")
                    end

                    if ui.get(lib.menu.Visuals.arrowfs) == "Yes" then
                      if lib.fs == 1 then
                        renderer.text(n14 + -(60 + n13), y, 255, 255, 255, 255, "cb", 0, "<")
                      end

                      if lib.fs == -1 then
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                        renderer.text(n14 + 60 + n13, y, 255, 255, 255, 255, "cb", 0, ">")
                      end
                    end

                    if is_always then
                      renderer.line(n14 + (40 + n13), y - 8, n14 + (40 + n13), y + 8, 69, 69, 69, 255)
                      renderer.line(n14 + -(40 + n13), y - 8, n14 + -(40 + n13), y + 8, 69, 69, 69, 255)
                      local max2 = math.max
                      local n15 = -60
                      local min2 = math.min
                      local n16 = 60
                      local floor = math.floor
                      local pose_parameter = get_prop(local_player, "m_flPoseParameter", 11) or 0

                      if 0 >= max2(n15, min2(n16, floor(pose_parameter * 120 - 60 + 0.5))) then
                        renderer.line(n14 + (40 + n13), y - 8, n14 + (40 + n13), y + 8, r, g, b, 255)
                      else
                        renderer.line(n14 + -(40 + n13), y - 8, n14 + -(40 + n13), y + 8, r, g, b, 255)
                      end
                    end
                  end

                  return
                end

                return nil
              end,
              watermark = function()
                if lib.contains(ui.get(lib.menu.Visuals.esp), "Watermark") then
                  local local_player = get_local_player()
                  if local_player == nil or not entity.is_alive(local_player) then
                    return nil
                  end
                  local tbl19 = v8
                  tbl19:draw(v14, v16)
                  return
                end

                return nil
              end,
              keybinds = function()
                if lib.contains(ui.get(lib.menu.Visuals.esp), "Keybinds") then
                  local local_player = get_local_player()
                  if local_player == nil or not entity.is_alive(local_player) then
                    return nil
                  end
                  local value = ui.get(lib.ref.dt[1]) and ui.get(lib.ref.dt[2])
                  local value2 = ui.get(lib.ref.hide[1]) and ui.get(lib.ref.hide[2])

                  if v4 ~= "beta" or ui.get(lib.menu.Visuals.keybinds) ~= "Original" then
                    is_scoped_check = get_prop(local_player, "m_bIsScoped") ~= 0

-- deobfuscated and skadooshed by mr pompierihno and zuhill
                    if not is_scoped_check then
                      if 0 < n4 then
                        n4 = n4 - 1
                      end
                    elseif n4 < 30 then
                      n4 = n4 + 1
                    end

                    if v4 ~= "beta" or ui.get(lib.menu.Visuals.keybinds) ~= "Electus" then
                      local r, g, b = ui.get(lib.menu.Visuals.color)
                      local n13 = screen_h / 2
                      local x = screen_w / 2 + n4
                      local n14 = 1
                      renderer.text(x, n13 + 15, r, g, b, 255, "c-", 0, ui.get(lib.menu.title))
                      local value3 = ui.get(lib.ref.dt[1]) and ui.get(lib.ref.dt[2])

                      if value3 then
                        local text = renderer.text
                        local x2 = x
                        local y = n13 + 15 + n14 * 8
                        local r2 = r
                        local g2 = g
                        local b2 = b
                        local a3 = n11 > n10 and 255 or 55
                        text(x2, y, r2, g2, b2, a3, "c-", 0, "DT")
                        n14 = n14 + 1
                      end

                      if ui.get(lib.items.fs[1]) then
                        renderer.text(x, n13 + 15 + n14 * 8, r, g, b, 255, "c-", 0, "FS")
                        n14 = n14 + 1
                      end

                      local value4 = ui.get(lib.ref.hide[1]) and ui.get(lib.ref.hide[2])

                      if value4 then
                        renderer.text(x, n13 + 15 + n14 * 8, r, g, b, 255, "c-", 0, "HIDE")
                        n14 = n14 + 1
                      end

                      if ui.get(lib.ref.safe[1]) then
                        renderer.text(x, n13 + 15 + n14 * 8, r, g, b, 255, "c-", 0, "SAFE")
                        n14 = n14 + 1
                      end

                      if ui.get(lib.ref.baim[1]) then
                        renderer.text(x, n13 + 15 + n14 * 8, r, g, b, 255, "c-", 0, "BAIM")
                        n14 = n14 + 1
                      end

                      if v4 == "beta" and ui.get(lib.menu.Aimbot.peek_key) and ui.get(lib.menu.Aimbot.peekbot) ~= "-" and ui.get(lib.menu.Aimbot.keypeek) == "Peek Key: Yes" then
                        renderer.text(x, n13 + 15 + n14 * 8, r, g, b, 255, "c-", 0, "PEEK")
                        n14 = n14 + 1
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                      end

                      local value5 = ui.get(lib.ref.dt[1]) and ui.get(lib.ref.dt[2])
                      local value52 = value5

                      if ui.get(lib.menu.Aimbot.flickertoggle) and ui.get(lib.menu.Aimbot.flickermode) == "Manual" then
                        local text = renderer.text
                        local x2 = x
                        local y = n13 + 15 + n14 * 8
                        local r2 = r
                        local g2 = g
                        local b2 = b
                        local value522 = value52 and 255 or 69
                        local flags = "c-"
                        local max_width = 0
                        local text2 = ui.get(lib.menu.Aimbot.flickermanual) and "RIGHT" or "LEFT"
                        text(x2, y, r2, g2, b2, value522, flags, max_width, text2)
                      end
                    else
                      local screen_w2, screen_h2 = client.screen_size()
                      local n13 = screen_h2 / 2
                      local n14 = screen_w2 / 2
                      local max2 = math.max
                      local n15 = -60
                      local min2 = math.min
                      local n16 = 60
                      local floor = math.floor
                      local pose_parameter = get_prop(local_player, "m_flPoseParameter", 11) or 0
                      max2(n15, min2(n16, floor(pose_parameter * 120 - 60 + 0.5)))
                      local x = n14 + n4 - 2
                      local n17 = 15
                      local value3, v18, v19 = ui.get(lib.menu.Visuals.color)
                      local value32 = value3
                      local g = v18
                      local b = v19
                      local r = 155
                      local g2 = 155
                      local b2 = 155
                      local a3 = 255
                      local n18 = globals.realtime() / 2 % 1.2 * 2 - 1.2
                      local text = ""
                      local str6 = "ELECTUS"

                      for i = 1, #str6 do
                        local tbl19 = str6
                        tbl19:sub(i, i)
                        local value33 = value3
                        local n19 = v18
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                        local n20 = v19
                        local n21 = 55
                        local n22 = 55
                        local n23 = 55
                        local n24 = i / #str6 - n18

                        if 0 <= n24 and n24 <= 1.4 then
                          if 0.7 < n24 then
                            n24 = 1.4 - n24
                          end

                          value33 = value33 + (n21 - value33) * n24 / 0.8
                          n19 = n19 + (n22 - n19) * n24 / 0.8
                          n20 = n20 + (n23 - n20) * n24 / 0.8
                        end

                        local tbl20 = "\7%02x%02x%02x%02x%s"
                        local tbl21 = str6
                        text = text .. colored_span(value33, n19, n20, 255, tbl21:sub(i, i))
                      end

                      renderer.text(x, n13 + n17, 255, 255, 255, 255, "cb", nil, text)

                      if ui.get(lib.menu.Aimbot.flickertoggle) and ui.get(lib.menu.Aimbot.flickermode) == "Manual" then
                        n17 = n17 + 8
                        local text2 = renderer.text
                        local x2 = x
                        local y = n13 + n17
                        local value322 = value32
                        local g3 = g
                        local b3 = b
                        local a4 = value and a3 or 69
                        local flags = "c-"
                        local max_width = nil
                        local text3 = ui.get(lib.menu.Aimbot.flickermanual) and "RIGHT" or "LEFT"
                        text2(x2, y, value322, g3, b3, a4, flags, max_width, text3)
                      end

                      if not ui.get(lib.ref.duck[1]) then
                        tbl14.duck = 0
                      else
                        n17 = n17 + 8
                        renderer.text(x, n13 + n17, r, g2, b2, a3, "c-", nil, "DUCK")

                        if 0.1 >= get_prop(local_player, "m_flDuckAmount") then
                          tbl14.duck = 0
                        else
                          if tbl14.duck < 255 then
                            tbl14.duck = tbl14.duck + 2.5
                          end

                          renderer.text(x, n13 + n17, value32, g, b, tbl14.duck, "c-", nil, "DUCK")
                        end
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                      end

                      if not ui.get(lib.ref.safe[1]) then
                        tbl14.safe = 0
                      else
                        n17 = n17 + 8

                        if tbl14.safe < 255 then
                          tbl14.safe = tbl14.safe + 2.5
                        end

                        renderer.text(x, n13 + n17, value32, g, b, tbl14.safe, "c-", nil, "SAFE")
                      end

                      if not ui.get(lib.ref.baim[1]) then
                        tbl14.baim = 0
                      else
                        n17 = n17 + 8

                        if tbl14.baim < 255 then
                          tbl14.baim = tbl14.baim + 2.5
                        end

                        renderer.text(x, n13 + n17, value32, g, b, tbl14.baim, "c-", nil, "BAIM")
                      end

                      if ui.get(lib.menu.Aimbot.peek_key) and ui.get(lib.menu.Aimbot.peekbot) ~= "-" and ui.get(lib.menu.Aimbot.keypeek) == "Peek Key: Yes" then
                        n17 = n17 + 8
                        renderer.text(x, n13 + n17, value32, g, b, 255, "c-", nil, "PEEK")
                      end

                      if not value then
                        tbl14.dt = 0
                      else
                        n17 = n17 + 8
                        renderer.text(x, n13 + n17, r, g2, b2, a3, "c-", nil, "DT")

                        if n10 >= n11 then
                          tbl14.dt = 0
                        else
                          if tbl14.dt < 255 then
                            tbl14.dt = tbl14.dt + 2.5
                          end

                          renderer.text(x, n13 + n17, value32, g, b, tbl14.dt, "c-", nil, "DT")
                        end
                      end

                      if not value2 then
                        tbl14.hide = 0
                      else
                        n17 = n17 + 8
                        renderer.text(x, n13 + n17, r, g2, b2, a3, "c-", nil, "HS")

                        if value then
                          tbl14.hide = 0
                        else
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                          if tbl14.hide < 255 then
                            tbl14.hide = tbl14.hide + 2.5
                          end

                          renderer.text(x, n13 + n17, value32, g, b, tbl14.hide, "c-", nil, "HS")
                        end
                      end

                      if not ui.get(lib.items.fs[1]) then
                        tbl14.fs = 0
                      else
                        local n19 = n17 + 8

                        if tbl14.fs < 255 then
                          tbl14.fs = tbl14.fs + 2.5
                        end

                        renderer.text(x, n13 + n19, value32, g, b, tbl14.fs, "c-", nil, "FS")
                      end
                    end
                  else
                    local value3, v18, v19 = ui.get(lib.menu.Visuals.color)
                    local value32 = value3
                    local v20 = v18
                    local v21 = v19
                    local n13 = 55
                    local n14 = 55
                    local n15 = 55
                    local n16 = globals.realtime() / 2 % 1.2 * 2 - 1.2
                    local text = ""
                    local str6 = "E L E C T U S"

                    for i = 1, #str6 do
                      local tbl19 = str6
                      tbl19:sub(i, i)
                      local value322 = value32
                      local n17 = v20
                      local n18 = v21
                      local n19 = i / #str6 - n16

                      if 0 <= n19 and n19 <= 1.4 then
                        if 0.7 < n19 then
                          n19 = 1.4 - n19
                        end

                        value322 = value322 + (n13 - value322) * n19 / 0.8
                        n17 = n17 + (n14 - n17) * n19 / 0.8
                        n18 = n18 + (n15 - n18) * n19 / 0.8
                      end

                      local tbl20 = "\7%02x%02x%02x%02x%s"
                      local tbl21 = str6
                      text = text .. colored_span(value322, n17, n18, 255, tbl21:sub(i, i))
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                    end

                    local n17 = 0

                    if get_prop(local_player, "m_bIsScoped") == 0 then
                      if 0 < tbl18.cache.scope then
                        tbl18.cache.scope = tbl18.cache.scope - 1
                      end
                    elseif tbl18.cache.scope < 45 then
                      tbl18.cache.scope = tbl18.cache.scope + 1
                    end

                    local screen_w2, screen_h2 = client.screen_size()
                    local n18 = screen_h2 / 2
                    local n19 = screen_w2 / 2 + tbl18.cache.scope

                    if lib.contains(ui.get(lib.menu.Visuals.options), "Background") then
                      text_w = renderer.measure_text("-", "ELECTUS")

                      for k, tbl19 in pairs(tbl15) do
                        renderer.text(n19 - 23 + tbl19.w + tbl19.o, n18 + 30 + tbl19.h, tbl19.r, tbl19.g, tbl19.b, tbl19.a, "-", 0, "E")
                      end
                    end

                    renderer.text(n19 - 23, n18 + 30, 255, 255, 255, 255, "-", 0, text)
                    local x = n19 - 23
                    local n20 = n18 - 5
                    local n21 = 0
                    local v22 = lib.contains(ui.get(lib.menu.Visuals.options), "Center Keys")

                    if lib.contains(ui.get(lib.menu.Visuals.options), "States") then
                      n17 = n17 + 1
                      local text2 = ""
                      local v23 = string.upper(tbl18.cache.state)

                      for i = 1, #v23 do
                        local tbl19 = v23
                        tbl19:sub(i, i)
                        local n22 = 0
                        local n23 = 100
                        local n24 = 100
                        local n25 = 0
                        local n26 = 100
                        local n27 = 255
                        local n28 = i / #v23 - n16

                        if 0 <= n28 and n28 <= 1.4 then
                          if 0.7 < n28 then
                            n28 = 1.4 - n28
                          end

                          n22 = n22 + (n25 - n22) * n28 / 0.8
                          n23 = n23 + (n26 - n23) * n28 / 0.8
                          n24 = n24 + (n27 - n24) * n28 / 0.8
                        end

-- deobfuscated and skadooshed by mr pompierihno and zuhill
                        local tbl20 = "\7%02x%02x%02x%02x%s"
                        local tbl21 = v23
                        text2 = text2 .. colored_span(n22, n23, n24, 255, tbl21:sub(i, i))
                      end

                      if tbl18.cache.scope > 0 or not v22 then
                        renderer.text(x, n20 + 35 + 9 * n17, 0, 100, 100, 255, "-", 0, text2)
                      else
                        renderer.text(x + 17, n20 + 35 + 9 * n17 + 5.5, 0, 100, 100, 255, "c-", 0, text2)
                      end
                    end

                    if ui.get(lib.ref.duck[1]) then
                      n17 = n17 + 1

                      if tbl18.cache.scope <= 0 and v22 then
                        n21 = renderer.measure_text("-", "DUCK") / 2 - 1
                      end

                      if 0.1 >= get_prop(local_player, "m_flDuckAmount") or get_prop(local_player, "m_flDuckAmount") >= 0.9 then
                        renderer.text(x + n21, n20 + 35 + 9 * n17, 55, 155, 255, 55, "-", 0, "DUCK")
                      else
                        renderer.text(x + n21, n20 + 35 + 9 * n17, 55, 155, 255, 255, "-", 0, "DUCK")
                      end
                    end

                    if value2 then
                      n17 = n17 + 1

                      if tbl18.cache.scope <= 0 and v22 then
                        n21 = renderer.measure_text("-", "HIDE") / 2 + 1
                      end

                      if value then
                        renderer.text(x + n21, n20 + 35 + 9 * n17, 255, 155, 55, 55, "-", 0, "HIDE")
                      else
                        renderer.text(x + n21, n20 + 35 + 9 * n17, 255, 155, 55, 255, "-", 0, "HIDE")
                      end
                    end

                    if ui.get(lib.ref.baim[1]) then
                      n17 = n17 + 1

                      if tbl18.cache.scope <= 0 and v22 then
                        n21 = renderer.measure_text("-", "BAIM") / 2 - 1
                      end

                      renderer.text(x + n21, n20 + 35 + 9 * n17, 255, 55, 155, 255, "-", 0, "BAIM")
                    end

                    if ui.get(lib.ref.safe[1]) then
                      n17 = n17 + 1

                      if tbl18.cache.scope <= 0 and v22 then
                        n21 = renderer.measure_text("-", "SAFE") / 2 - 1
                      end

                      renderer.text(x + n21, n20 + 35 + 9 * n17, 155, 155, 155, 255, "-", 0, "SAFE")
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                    end

                    if ui.get(lib.menu.Aimbot.peek_key) and ui.get(lib.menu.Aimbot.peekbot) ~= "-" and ui.get(lib.menu.Aimbot.keypeek) == "Peek Key: Yes" then
                      n17 = n17 + 1

                      if tbl18.cache.scope <= 0 and v22 then
                        n21 = renderer.measure_text("-", "PEEK") / 2 - 1
                      end

                      renderer.text(x + n21, n20 + 35 + 9 * n17, 155, 55, 155, 255, "-", 0, "PEEK")
                    end

                    if lib.contains(ui.get(lib.menu.Visuals.options), "Show Damage") and ui.get(lib.ref.mindmg[1]) and ui.get(lib.ref.mindmg[2]) then
                      n17 = n17 + 1

                      if tbl18.cache.scope <= 0 and v22 then
                        n21 = renderer.measure_text("-", "DMG") / 2 + 1
                      end

                      renderer.text(x + n21, n20 + 35 + 9 * n17, 255, 255, 155, 255, "-", 0, "DMG")
                    end

                    local value4 = ui.get(lib.items.fs[1])

                    if ui.get(lib.menu.Visuals.fs) or value4 then
                      n17 = n17 + 1

                      if tbl18.cache.scope <= 0 and v22 then
                        n21 = renderer.measure_text("-", "FS") / 2 + 8
                      end

                      if not value4 then
                        renderer.text(x + n21, n20 + 35 + 9 * n17, 255, 255, 55, 55, "-", 0, "FS")
                      else
                        renderer.text(x + n21, n20 + 35 + 9 * n17, 255, 255, 55, 255, "-", 0, "FS")
                      end
                    end

                    local flag4 = n11 > n10

                    if tbl18.cache.scope <= 0 and v22 then
                      n21 = renderer.measure_text("-", "DT") / 2 + 8
                    end

                    if not lib.contains(ui.get(lib.menu.Visuals.options), "Always DT") then
                      if value then
                        n17 = n17 + 1

                        if not flag4 then
                          if not lib.contains(ui.get(lib.menu.Visuals.options), "Charge DT") then
                            renderer.text(x + n21, n20 + 35 + 9 * n17, 55, 255, 55, 55, "-", 0, "DT")
                          else
                            renderer.text(x + n21, n20 + 35 + 9 * n17, 255, 55, 55, 255, "-", 0, "DT")
                          end
                        else
                          renderer.text(x + n21, n20 + 35 + 9 * n17, 55, 255, 55, 255, "-", 0, "DT")
                        end
                      end
                    else
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                      n17 = n17 + 1

                      if not value or not flag4 then
                        if not lib.contains(ui.get(lib.menu.Visuals.options), "Charge DT") then
                          renderer.text(x + n21, n20 + 35 + 9 * n17, 55, 255, 55, 55, "-", 0, "DT")
                        elseif not value then
                          renderer.text(x + n21, n20 + 35 + 9 * n17, 255, 55, 55, 55, "-", 0, "DT")
                        else
                          renderer.text(x + n21, n20 + 35 + 9 * n17, 255, 55, 55, 255, "-", 0, "DT")
                        end
                      else
                        renderer.text(x + n21, n20 + 35 + 9 * n17, 55, 255, 55, 255, "-", 0, "DT")
                      end
                    end

                    if not flag4 then
                      n8 = 0
                    elseif 3 < n7 and n8 < 13 then
                      n7 = 0
                      n8 = n8 + 1
                    end

                    if lib.contains(ui.get(lib.menu.Visuals.options), "Charge DT") and flag4 and n8 ~= 13 then
                      renderer.circle_outline(x + n21 + 15, n20 + 35 + 9 * n17 + 6, 255, 255, 255, 255, 3, 180, n8 / 10, 0.6)
                    end
                  end

                  return
                end

                return nil
              end,
              title = function()
                local n13 = globals.realtime() / 2 % 1.2 * 2 - 1.2
                local value = ""
                local str6 = "E L E C T U S"

                for i = 1, #str6 do
                  local tbl19 = str6
                  tbl19:sub(i, i)
                  local n14 = 249
                  local n15 = 185
                  local n16 = 183
                  local n17 = 55
                  local n18 = 55
                  local n19 = 55
                  local n20 = i / #str6 - n13

                  if 0 <= n20 and n20 <= 1.4 then
                    if 0.7 < n20 then
                      n20 = 1.4 - n20
                    end

-- deobfuscated and skadooshed by mr pompierihno and zuhill
                    n14 = n14 + (n17 - n14) * n20 / 0.8
                    n15 = n15 + (n18 - n15) * n20 / 0.8
                    n16 = n16 + (n19 - n16) * n20 / 0.8
                  end

                  local tbl20 = "\7%02x%02x%02x%02x%s"
                  local tbl21 = str6
                  value = value .. colored_span(n14, n15, n16, 255, tbl21:sub(i, i))
                end

                ui.set(lib.menu.title, value)
                return
              end,
              freestand = function()
                local fs = 0
                local ent = client.current_threat()

                if ent ~= nil and not fn10(ent) then
                  local origin_x, origin_y, origin_z = get_prop(get_local_player(), "m_vecOrigin")
                  local origin_x2, origin_y2, origin_z2 = get_prop(ent, "m_vecOrigin")
                  local v18 = fn8(origin_x, origin_y, origin_x2, origin_y2)
                  local v19, v20, v21 = fn9(0, v18 + 90)
                  local hit_ent, damage = client.trace_bullet(ent, origin_x2, origin_y2, origin_z2 + 70, origin_x + v19 * 55, origin_y + v20 * 55, origin_z + 80, true)

                  if 0 < damage then
                    fs = 1
                  end

                  local v22, v23, v24 = fn9(0, v18 + -90)
                  local hit_ent2, damage2 = client.trace_bullet(ent, origin_x2, origin_y2, origin_z2 + 70, origin_x + v22 * 55, origin_y + v23 * 55, origin_z + 80, true)

                  if 0 < damage2 then
                    fs = -1
                  end
                end

                lib.fs = fs
                return
              end
            }

            lib.events = {
              setup_command = {"aa", "freestand"},
              paint_ui = {"menu", "arrow", "title", "watermark", "keybinds"},
              shutdown = {"shutdown"}
            }

            for k, event in pairs(lib.events) do
              for k2, v18 in pairs(event) do
                client.set_event_callback(k, lib.callbacks[v18])
              end
            end

            local function fn23(ent)
              local origin_x, origin_y, origin_z = get_prop(ent, "m_vecOrigin")
-- deobfuscated and skadooshed by mr pompierihno and zuhill
              if origin_x ~= nil then
                local view_offset_x, view_offset_y, view_offset_z = get_prop(ent, "m_vecViewOffset")
                return origin_x, origin_y, origin_z + (view_offset_z - get_prop(ent, "m_flDuckAmount") * 16)
              end
              return
            end

            local function fn24(ent, skip_ent, c)
              local tbl19 = {fn23(skip_ent)}

              if tbl19[1] ~= nil then
                local tbl20 = {entity.hitbox_position(ent, 0)}
                local tbl21 = {tbl20[1] - tbl19[1], tbl20[2] - tbl19[2], tbl20[3] - tbl19[3]}
                local tbl22 = {c[1] - tbl19[1], c[2] - tbl19[2], c[3] - tbl19[3]}
                local n13 = (tbl21[1] * tbl22[1] + tbl21[2] * tbl22[2] + tbl21[3] * tbl22[3]) / (math.pow(tbl22[1], 2) + math.pow(tbl22[2], 2) + math.pow(tbl22[3], 2))
                local tbl23 = {tbl19[1] + tbl22[1] * n13, tbl19[2] + tbl22[2] * n13, tbl19[3] + tbl22[3] * n13}
                local diff = math.abs(math.sqrt(math.pow(tbl20[1] - tbl23[1], 2) + math.pow(tbl20[2] - tbl23[2], 2) + math.pow(tbl20[3] - tbl23[3], 2)))
                local fraction = client.trace_line(skip_ent, c[1], c[2], c[3], tbl20[1], tbl20[2], tbl20[3])
                local fraction2 = client.trace_line(ent, tbl23[1], tbl23[2], tbl23[3], tbl20[1], tbl20[2], tbl20[3])
                local flag4 = diff < 69 and (fraction > 0.99 or fraction2 > 0.99)
                return flag4
              end

              return
            end

            local tick = 0

            client.set_event_callback("bullet_impact", function(e)
              if lib.contains(ui.get(lib.menu.Visuals.esp), "Notify") then
                if lib.contains(ui.get(lib.menu.Visuals.notify), "Shot") then
                  if get_local_player() ~= nil then
                    local ent = client.userid_to_entindex(e.userid)
                    local local_player = get_local_player()
                    if ent == get_local_player() or not entity.is_enemy(ent) or not entity.is_alive(local_player) then
                      return nil
                    end
                    local v18 = fn24
                    local tbl19 = {e.x, e.y, e.z}

                    if v18(local_player, ent, tbl19) and tick ~= globals.tickcount() then
                      tick = globals.tickcount()
                      local player_name = entity.get_player_name(ent)
                      local tbl20 = {{player_name:lower(), true}, {" shot at you! "}}
                      tbl6.new_bottom(150, 175, 245, tbl20)
                    end

                    return
                  end

                  return
                end

                return nil
-- deobfuscated and skadooshed by mr pompierihno and zuhill
              end

              return nil
            end)

            local tbl19 = {"head", "chest", "stomach", "arm", "arm", "leg", "leg", "neck", "body", "body", [0] = "body"}

            client.set_event_callback("aim_miss", function(e)
              if lib.contains(ui.get(lib.menu.Visuals.esp), "Notify") then
                if lib.contains(ui.get(lib.menu.Visuals.notify), "Miss") then
                  local player_name = entity.get_player_name(e.target)
                  local str6 = player_name:lower()
                  local str7 = tbl19[e.hitgroup] or "?"
                  tbl6.new_bottom(169, 69, 69, {{"Missed "}, {str6, true}, {"'s "}, {str7, true}, {" due to "}, {e.reason, true}, {"! "}})
                  return
                end

                return nil
              end

              return nil
            end)

            client.set_event_callback("aim_hit", function(e)
              if lib.contains(ui.get(lib.menu.Visuals.esp), "Notify") then
                if lib.contains(ui.get(lib.menu.Visuals.notify), "Hit") then
                  local player_name = entity.get_player_name(e.target)
                  local str6 = player_name:lower()
                  local str7 = tbl19[e.hitgroup] or "?"
                  tbl6.new_bottom(69, 169, 69, {{"Hit "}, {str6, true}, {"'s "}, {str7, true}, {" for "}, {e.damage, true}, {"! "}})
                  return
                end

                return nil
              end

              return nil
            end)

            local function fn25(ref3, b, ref4)
              local module4 = require("vector")
              local trace_ok, module5 = pcall(require, "gamesense/trace")
              if not trace_ok or type(module5) ~= "table" or type(module5.hull) ~= "function" then
                module5 = trace_fallback
              end

              local tbl20 = {
                minimum_damage = ui.reference("RAGE", "Aimbot", "Minimum damage"),
                minimum_damage_key = select(2, ui.reference("RAGE", "Aimbot", "Minimum damage override")),
                minimum_damage_new = select(3, ui.reference("RAGE", "Aimbot", "Minimum damage override")),
                double_tap_toggle = ui.reference("RAGE", "Aimbot", "Double tap"),
                double_tap = select(2, ui.reference("RAGE", "Aimbot", "Double tap")),
                double_tap_mode = select(3, ui.reference("RAGE", "Aimbot", "Double tap")),
                double_tap_fakelag = ui.reference("RAGE", "Aimbot", "Double tap fake lag limit"),
                quick_peek_assist_toggle = ui.reference("RAGE", "Other", "Quick peek assist"),
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                quick_peek_assist = select(2, ui.reference("RAGE", "Other", "Quick peek assist")),
                quick_peek_assist_distance = ui.reference("RAGE", "Other", "Quick peek assist distance"),
                target_hitbox = ui.reference("RAGE", "Aimbot", "Target hitbox"),
                prefer_body = ui.reference("rage", "aimbot", "prefer body aim"),
                force_body = ui.reference("rage", "aimbot", "force body aim")
              }

              local function fn26()
                ui.set(tbl20.quick_peek_assist_toggle, true)
                ui.set(tbl20.quick_peek_assist_distance, 201)
                return
              end

              local tbl21 = {key = tbl20.quick_peek_assist, tick_threshold = ref3}
              local local_player = get_local_player()
              local v18 = local_player and module4(entity.get_origin(local_player)) or module4(0, 0, 0)
              local ground_entity_check = true
              local flag4 = false
              local tbl22 = {}
              local str6 = "MASK_PLAYERSOLID"
              local n13 = 0
              local n14 = 5
              local flag5 = false
              local tbl23 = {}
              local tbl24 = {shots = {}, left = {}, right = {}}
              local tbl25 = module4(0, 0, 0)
              local hittableFrom = false
              local sv_gravity = cvar.sv_gravity
              module4(0, 0, sv_gravity:get_int() * globals.tickinterval() * globals.tickinterval() * -1)

              local function fn27()
                local value = ui.get(tbl20.target_hitbox)
                local tbl26 = {}

                if ui.get(ref4) ~= "Performance" then
                  if ui.get(ref4) ~= "FPS" then
                    if b(value, "Head") then
                      tbl26[#tbl26 + 1] = 0

                      if ui.get(ref4) == "Smart" then
                        tbl26[#tbl26 + 1] = 1
                      end
                    end

                    if b(value, "Chest") then
                      tbl26[#tbl26 + 1] = 5

                      if ui.get(ref4) == "Smart" then
                        tbl26[#tbl26 + 1] = 6
                      end
                    end

                    if b(value, "Stomach") then
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                      tbl26[#tbl26 + 1] = 2

                      if ui.get(ref4) == "Smart" then
                        tbl26[#tbl26 + 1] = 3
                        tbl26[#tbl26 + 1] = 4
                      end
                    end

                    if b(value, "Arms") then
                      tbl26[#tbl26 + 1] = 15
                      tbl26[#tbl26 + 1] = 17
                    end

                    if b(value, "Legs") then
                      tbl26[#tbl26 + 1] = 7
                      tbl26[#tbl26 + 1] = 8
                    end

                    if b(value, "Feet") then
                      tbl26[#tbl26 + 1] = 11
                      tbl26[#tbl26 + 1] = 12
                    end
                  else
                    if b(value, "Head") then
                      tbl26[#tbl26 + 1] = 0
                    end

                    if b(value, "Chest") then
                      tbl26[#tbl26 + 1] = 5
                    end

                    if b(value, "Stomach") then
                      tbl26[#tbl26 + 1] = 2
                    end
                  end
                else
                  for i = 0, 10 do
                    tbl26[#tbl26 + 1] = i
                  end

                  local flag6 = false
                  local value2 = ui.get(tbl20.force_body)

                  if ui.get(tbl20.prefer_body) or value2 then
                    flag6 = true
                  end

                  if not flag6 then
                    for i = 0, 10 do
                      tbl26[#tbl26 + 1] = i
                    end

                    local value3 = ui.get(tbl20.minimum_damage)

                    if ui.get(tbl20.minimum_damage_key) then
                      value3 = ui.get(tbl20.minimum_damage_new)
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                    end

                    if 55 < value3 then
                      if b(value, "Arms") then
                        tbl26[#tbl26 + 1] = 15
                        tbl26[#tbl26 + 1] = 17
                      end

                      if b(value, "Feet") then
                        tbl26[#tbl26 + 1] = 11
                        tbl26[#tbl26 + 1] = 12
                      end
                    end
                  elseif not value2 then
                    for i = 0, 10 do
                      tbl26[#tbl26 + 1] = i
                    end
                  else
                    for i = 2, 6 do
                      tbl26[#tbl26 + 1] = i
                    end
                  end
                end

                return tbl26
              end

              local function fn28(ent, b2, tbl26)
                local flag6 = false
                local n15 = 0

                if get_prop(ent, "m_bGunGameImmunity") ~= 1 then
                  for i, hitbox in ipairs(b2) do
                    local tbl27 = module4(entity.hitbox_position(ent, hitbox))
                    local hit_ent, damage = client.trace_bullet(local_player, tbl26.x, tbl26.y, tbl26.z, tbl27.x, tbl27.y, tbl27.z + 5, false)
                    if hit_ent == ent then
                    flag6 = true

                    if n15 < damage then
                      n15 = damage
                    end

                    if 101 <= damage and (ui.get(ref4) == "FPS" or ui.get(ref4) == "Smart") then
                      break
                    end
                    end
                  end
                end

                return flag6, n15
              end

              local function fn29(ent, b2)
                local value = ui.get(tbl20.minimum_damage)

-- deobfuscated and skadooshed by mr pompierihno and zuhill
                if ui.get(tbl20.minimum_damage_key) then
                  value = ui.get(tbl20.minimum_damage_new)
                end

                if 100 >= value then
                  return b2 >= value
                end
                return b2 >= get_prop(ent, "m_iHealth") + (value - 100)
              end

              local function fn30(a3)
                tbl23[a3] = nil

                if tbl23[a3] then
                  tbl23[a3].damage = 0
                  tbl23[a3].hittable_for = 0
                end

                return
              end

              local function fn31()
                for i = 1, 64 do
                  fn30(i)
                end

                return
              end

              local function fn32(a3)
                local v19 = fn27()

                for i, ent in ipairs(a3) do
                  local flag6 = true

                  if not plist.get(ent, "Add to whitelist") and not entity.is_dormant(ent) then
                    for k, v20 in pairs(tbl24) do
                      for i2, v21 in ipairs(v20) do
                        local v22, v23 = fn28(ent, v19, v21[1])

                        if not v22 then
                          tbl24[k][i2][2] = false
                        else
                          tbl24[k][i2][2] = true
                          flag6 = false

                          if tbl23[ent] then
                            if tbl23[ent].damage >= v23 or not flag6 or ui.get(ref4) == "Performance" then
                              local hittableFor = tbl23[ent].hittable_for + 1
                              local v24 = tbl23
                              local tbl26 = {damage = v23}
                              local tbl27 = v21[1]
                              tbl26.hittable_from = module4(tbl27:unpack())
                              tbl26.hittable_for = hittableFor
                              v24[ent] = tbl26
                            else
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                              tbl23[ent].damage = v23
                              local tbl26 = v21[1]
                              tbl23[ent].hittable_from = module4(tbl26:unpack())
                              tbl23[ent].hittable_for = 0
                            end
                          else
                            local v24 = tbl23
                            local tbl26 = {damage = v23}
                            local tbl27 = v21[1]
                            tbl26.hittable_from = module4(tbl27:unpack())
                            tbl26.hittable_for = 1
                            v24[ent] = tbl26
                          end
                        end
                      end
                    end
                  end

                  if flag6 then
                    if tbl23[ent] then
                      tbl23[ent].damage = 0
                      tbl23[ent].hittable_for = 0
                      tbl23[ent].hittable_from = nil
                    end

                    tbl23[ent] = nil
                  end
                end

                return
              end

              local function fn33(a3, b2, c)
                return module5.hull(a3, a3 + module4(0, 0, -18), b2, c, {skip = tbl22, mask = str6})
              end

              local function fn34(a3, b2, c)
                return module5.hull(a3, a3 + module4(0, 0, 82), b2, c, {skip = tbl22, mask = str6})
              end

              local function fn35(a3)
                local tbl26 = {}
                local tbl27 = module4()
                local n15 = tbl27:init_from_angles(0, a3)
                local v19 = module4(get_prop(local_player, "m_vecMins"))
                local v20 = module4(get_prop(local_player, "m_vecMaxs"))
                local n16 = 24
                local tbl28 = v18

                for i = 1, 2 do
                  local next_trace_iteration = false
                  repeat
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                  local n17 = tbl28 + n15 * n16
                  local tbl29 = module5.hull(tbl28, n17, v19, v20, {skip = tbl22, mask = str6})

                  if tbl29.fraction ~= 1 then
                    if 0.7 >= math.abs(tbl29.plane.normal.z) then
                      if tbl29.fraction ~= 1 and math.abs(tbl29.plane.normal.z) <= 0.005 then
                        local normal = tbl29.plane.normal
                        local tbl30 = n15
                        n15 = n15 - normal * tbl30:dot(normal)
                        local tbl31 = n15
                        tbl31:normalize()
                        local tbl32 = module5.hull(tbl29.end_pos, tbl29.end_pos + n15 * (n16 * (1 - tbl29.fraction)), v19, v20, {skip = tbl22, mask = str6})
                        local endPos = tbl32.end_pos
                        local tbl33 = module4(endPos:unpack())
                        local tbl34 = tbl33
                        tbl28 = module4(tbl34:unpack())
                        tbl33.z = tbl33.z + 64
                        tbl26[#tbl26 + 1] = {tbl33, false}
                        if tbl32.fraction == 1 then
                          next_trace_iteration = true; break
                        end
                      end
                    else
                      local tbl30 = fn34(n17, v19, v20)

                      if not tbl30.all_solid then
                        local startPos = tbl30.start_pos
                        local tbl31 = module4(startPos:unpack())

                        if fn33(tbl31, v19, v20).fraction ~= 1 then
                          local tbl32 = tbl31
                          tbl28 = module4(tbl32:unpack())
                          tbl28.z = tbl28.z + 1
                          tbl31.z = tbl31.z + 64
                          tbl26[#tbl26 + 1] = {tbl31, false}
                          next_trace_iteration = true; break
                        end
                      end
                    end
                  else
                    local tbl30 = fn33(tbl29.end_pos, v19, v20)

                    if math.abs(tbl30.start_pos.z - tbl30.end_pos.z) < 18 then
                      local endPos = tbl30.end_pos
                      local tbl31 = module4(endPos:unpack())
                      local tbl32 = tbl31
                      tbl28 = module4(tbl32:unpack())
                      tbl31.z = tbl31.z + 64
                      tbl26[#tbl26 + 1] = {tbl31, false}
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                      next_trace_iteration = true; break
                    end
                  end

                  break
                  until true
                  if not next_trace_iteration then break end
                end

                return tbl26
              end

              local function fn36()
                n13 = 0
                local tbl26 = v18
                tbl25 = module4(tbl26:unpack())
                tbl25.z = tbl25.z + 64
                local tbl27 = module4(client.camera_angles())
                tbl24.left = fn35(tbl27.y + 90)
                tbl24.right = fn35(tbl27.y + -90)
                return
              end

              local function fn37()
                tbl24.shots = {}
                tbl24.left = {}
                tbl24.right = {}
                return
              end

              local tbl26 = {Electus = 0, Default = 3, Safety = 13}

              local function fn38()
                for i = 1, 64 do
                  local record = tbl23[i]
                  if record then
                    if tbl26[ui.get(tbl21.tick_threshold)] >= record.hittable_for or not fn29(i, record.damage) or not flag4 then
                      hittableFrom = false
                    else
                      hittableFrom = record.hittable_from
                      break
                    end
                  end
                end

                return
              end

              local function fn39(e)
                local v19 = client.userid_to_entindex(e.userid)

                if tbl23[v19] then
                  fn30(v19)
                end

-- deobfuscated and skadooshed by mr pompierihno and zuhill
                return
              end

              local function fn40()
                local_player = get_local_player()
                globals.tickcount()

                if not ui.get(tbl21.key) or not local_player or not entity.is_alive(local_player) then
                  flag5 = false
                else
                  v18 = module4(entity.get_origin(local_player))
                  ground_entity_check = get_prop(local_player, "m_hGroundEntity") ~= nil
                  local weapon = entity.get_player_weapon(local_player)
                  local next_attack = get_prop(local_player, "m_flNextAttack")
                  local next_primary_attack = get_prop(weapon, "m_flNextPrimaryAttack")
                  local clip1 = get_prop(weapon, "m_iClip1")
                  local velocity_modifier = get_prop(local_player, "m_flVelocityModifier")
                  local max2 = math.max
                  local n15 = 0
                  local next_primary_attack2 = next_primary_attack or 0
                  local next_attack2 = next_attack or 0
                  local flag6 = max2(n15, next_primary_attack2, next_attack2) - globals.curtime() < 0 and clip1 > 0 and (ground_entity_check and velocity_modifier == 1 or not ground_entity_check)
                  flag4 = flag6

                  if not flag5 then
                    if ground_entity_check then
                      fn31()
                      fn37()
                      fn36()
                    end

                    hittableFrom = false
                    flag5 = true
                  end

                  if ui.get(ref4) == "Performance" or ui.get(ref4) == "Smart" then
                    fn37()
                    fn36()
                    tbl22 = {}
                  else
                    tbl22 = {local_player}
                  end

                  local tbl27 = {}
                  local CCSPlayer = entity.get_all("CCSPlayer")

                  for i, ent in ipairs(CCSPlayer) do
                    if not entity.is_enemy(ent) then
                      tbl22[#tbl22 + 1] = ent
                    else
                      tbl27[#tbl27 + 1] = ent
                    end
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                  end

                  fn32(tbl27)
                end

                return
              end

              local function fn41(e)
                if flag5 then
                  n13 = n13 + 1
                  hittableFrom = false

                  if n14 < n13 then
                    n13 = 1
                  end

                  tbl24.shots[n13] = {module4(client.eye_position()), false}
                  fn30(e.target)
                end

                return
              end

              local function fn42(cmd)
                local v19 = module4(client.eye_position())

                if ui.get(tbl21.key) then
                  fn38()

                  if ground_entity_check then
                    local in_moveleft_check = cmd.in_moveleft == 1 or cmd.in_moveright == 1 or cmd.in_forward == 1 or cmd.in_back == 1 or cmd.in_duck == 1

                    if not hittableFrom or not flag4 or in_moveleft_check then
                      if in_moveleft_check then
                        cmd.force_defensive = true
                      end
                    else
                      cmd.forwardmove = 0
                      cmd.sidemove = 0
                      local tbl27 = v19

                      if 5 >= tbl27:dist(hittableFrom) then
                        hittableFrom = false
                      else
                        local tbl28 = v19
                        local tbl29 = tbl28:to(hittableFrom)
                        local v20, v21 = tbl29:angles()
                        cmd.move_yaw = v21
                        cmd.in_forward = 1
                        cmd.forwardmove = 450
                        cmd.force_defensive = true
                      end
                    end
                  end
                end

-- deobfuscated and skadooshed by mr pompierihno and zuhill
                return
              end

              local function fn43()
                local set_event_callback = ui.get(ref3) ~= "-" and client.set_event_callback or client.unset_event_callback
                set_event_callback("setup_command", fn42)
                set_event_callback("net_update_end", fn40)
                set_event_callback("aim_fire", fn41)
                set_event_callback("player_death", fn39)
                set_event_callback("paint_ui", fn26)
                return
              end

              fn43()
              local value = ui.get(ref3)

              client.set_event_callback("paint_ui", function()
                if ui.get(lib.menu.Aimbot.peekbot) == "-" or ui.get(lib.menu.Aimbot.keypeek) ~= "Peek Key: Yes" then
                  tbl21.key = tbl20.quick_peek_assist
                else
                  tbl21.key = lib.menu.Aimbot.peek_key
                end

                local value2 = ui.get(ref3)

                if value ~= value2 then
                  value = value2
                  fn43()
                end

                return
              end)

              return
            end

            if v4 == "beta" then
              fn25(lib.menu.Aimbot.peekbot, lib.contains, lib.menu.Aimbot.peekdmg)
              local ref3 = ui.reference("rage", "other", "anti-aim correction")
              local ref4 = ui.reference("players", "players", "reset all")
              local flag4 = false
              local tbl20 = {}
              local tbl21 = {}

              client.set_event_callback("aim_miss", function(e)
                if e.reason == "?" and ui.get(lib.menu.Aimbot.resolver) == "Yes" then
                  tbl21[e.target] = not tbl21[e.target]
                  tbl20 = {}
                end

                return
              end)

              client.set_event_callback("net_update_end", function()
                if ui.get(lib.menu.Aimbot.resolver) == "Yes" then
                  flag4 = true
-- deobfuscated and skadooshed by mr pompierihno and zuhill
                  local players, v18 = entity.get_players(true)

                  for k, ent in pairs(players) do
                    if plist.get(ent, "Add to whitelist") or entity.is_dormant(ent) or not ui.get(ref3) then
                      plist.set(ent, "Force body yaw", false)
                      plist.set(ent, "Force body yaw value", 0)
                    else
                      local ent2 = ent
                      local tbl22 = module2(client.eye_position())
                      local tbl23 = tbl22:to(module2(entity.get_origin(ent2)))
                      local v19, v20 = tbl23:angles()

                      if v20 then
                        v19 = fn6(v20 - fn7(ent2, true, "m_flEyeYaw"))
                      end

                      local n13 = fn3(fn4(ent2))
                      local n14 = 0
                      local flag5 = fn5(ent2) > 1.1
                      local v21 = fn2(ent2)
                      local v22 = fn(ent2)
                      local n15

                      if n13 ~= nil then
                        if n13 < 5 then
                          n13 = 25
                        end

                        if not flag5 then
                          n15 = n13 - 6
                        else
                          n15 = n13 - 3
                        end
                      else
                        n15 = 22
                      end

                      if not v22 then
                        if v21 then
                          n15 = n15 / 2 + 11
                        end
                      else
                        n15 = n15 / 2 + 9
                      end

                      if tbl20[ent2] == nil then
                        tbl20[ent2] = client.random_int(2, 22)
                      end

                      local n16 = n15 + tbl20[ent2]

                      if n14 < 50 then
                        n16 = n16 - 15
                      end

-- deobfuscated and skadooshed by mr pompierihno and zuhill
                      local n17

                      if 0 >= v19 then
                        n17 = n16
                      else
                        n17 = -n16
                      end

                      if tbl21[ent2] == true then
                        if v19 >= 0 then
                          n17 = n16
                        else
                          n17 = -n16
                        end
                      end

                      local str6 = "Stand"

                      if get_prop(ent2, "m_hGroundEntity") == nil or v22 then
                        str6 = "Air"
                      elseif not v21 then
                        if flag5 then
                          str6 = "Run"
                        end
                      else
                        str6 = "Crouch"
                      end

                      if not lib.contains(ui.get(lib.menu.Aimbot.resolvers), str6) then
                        plist.set(ent, "Force body yaw", false)
                        plist.set(ent, "Force body yaw value", 0)
                      else
                        plist.set(ent2, "Force body yaw", true)
                        plist.set(ent2, "Force body yaw value", n17)
                      end
                    end
                  end

                  return
                end

                if flag4 then
                  flag4 = false
                  ui.set(ref4, true)
                end

                return nil
              end)
            end

            return
          end)({
            item = v5,
            ref = v6,
-- deobfuscated and skadooshed by mr pompierihno and zuhill
            clamp = function(a3)
              if a3 ~= nil then
                local n4 = (a3 % 360 + 360) % 360
                local n5 = n4 > 180 and n4 - 360 or n4
                return n5
              end

              return 0
            end,
            contains = function(a3, b)
              for k, v17 in pairs(a3) do
                if v17 == b then return true end
              end

              return false
            end,
            states = {"Global", "Stand", "Slow", "Run", "Air", "Air Crouch", "Crouch", "Crouch Move"},
            getstate = function(a3, b, c, d)
              local str4 = "Global"

              if a3 and b then
                str4 = "Air Crouch"
              end

              if a3 and not b then
                str4 = "Air"
              end

              if b and not a3 and c < 1.1 then
                str4 = "Crouch"
              end

              if b and not a3 and 1.1 < c then
                str4 = "Crouch Move"
              end

              if c < 1.1 and not a3 and not b then
                str4 = "Stand"
              end

              if 1.1 < c and not a3 and not b then
                str4 = "Run"
              end

              if d and not a3 and not b and 1.1 < c then
                str4 = "Slow"
              end

              return str4
            end
          })
