do
    local v, v_2, tbl, v_3, cond, tmp_1
    do
        v = "wss://evalate.com/api"
        v_2 = "https://evalate.com/api"
        tbl = {cheat = "neverlose", ["content-type"] = "application/json"}
        v_3 = "8b79f7c9c8a3da"
        cond = _USER_NAME or "prince"
        tmp_1 = {PRO = "Pro", BASE = "Base", DEBUG = "Debug"}
    end
    do
        local cond_2, tbl_3, tmp_2, ffi, vector
        do
            cond_2 = ({evalate = tmp_1.BASE, ["evalate Pro"] = tmp_1.PRO, ["evalate Debug"] = tmp_1.DEBUG})[_SCRIPT_NAME] or tmp_1.PRO
            tbl_3 = {
                time = 0,
                start = function(a_2)
                    a_2.time = client.timestamp()
                end,
                stop = function(a_2)
                    return client.timestamp() - a_2.time
                end,
            }
            tmp_2 = tbl_3
            tmp_2.start(tmp_2)
            ffi = require("ffi")
            vector = require("vector")
        end
        do
            local cond_3, cond_4, cond_5, cond_6, cond_7, cond_8
            do
                cond_3 = require("gamesense/pui") or error("gamesense/pui library required")
                cond_4 = require("gamesense/http") or error("gamesense/http library required")
                cond_5 = require("gamesense/chat") or error("gamesense/chat library required")
                cond_6 = require("gamesense/images") or error("gamesense/images library required")
                cond_7 = require("gamesense/base64") or error("gamesense/base64 library required")
                cond_8 = require("gamesense/msgpack") or error("gamesense/msgpack library required")
            end
            do
                local cond_9, cond_10, cond_11, cond_12, cond_13, cond_14, tbl_4, tmp_3, fn_2, fn_3, fn_4, fn_6
                do
                    cond_9 = require("gamesense/surface") or error("gamesense/surface library required")
                    cond_10 = require("gamesense/localize") or error("gamesense/localize library required")
                    cond_11 = require("gamesense/clipboard") or error("gamesense/clipboard library required")
                    cond_12 = require("gamesense/websockets") or error("gamesense/websockets library required")
                    cond_13 = require("gamesense/entity") or error("gamesense/entity library required")
                    cond_14 = require("gamesense/csgo_weapons") or error("gamesense/csgo_weapons library required")
                    cond_3.macros.hint = "\007696969FF"
                    cond_3.macros.grey = "\0071f1f1fFF"
                    cond_3.macros.inv = "\00700000000"
                    cond_3.macros.dot = "•"
                    tmp_2 = function(a_2, b)
                        return function()
                            local playvol = cvar.playvol
                            local invoke_callback = playvol.invoke_callback
                            local v_4 = a_2
                            local cond_16 = b or 1
                            invoke_callback(playvol, v_4, cond_16)
                        end
                    end
                    tbl_4 = {
                        click = tmp_2("buttons\\button14"),
                        select = tmp_2("buttons\\lightswitch2"),
                        click_error = tmp_2("ui\\menu_invalid"),
                    }
                    tmp_2 = require("ffi")
                    tmp_3 = require("bit")
                    local band = tmp_3.band
                    local bxor = tmp_3.bxor
                    local bnot = tmp_3.bnot
                    local bor = tmp_3.bor
                    local rshift = tmp_3.rshift
                    local lshift = tmp_3.lshift
                    local ror = tmp_3.ror
                    local tobit = tmp_3.tobit
                    local tohex = tmp_3.tohex
                    local new = tmp_2.new
                    local copy = tmp_2.copy
                    local v_7 = new("const int32_t[64]", {
                        tobit(1116352408),
                        tobit(1899447441),
                        tobit(3049323471),
                        tobit(3921009573),
                        tobit(961987163),
                        tobit(1508970993),
                        tobit(2453635748),
                        tobit(2870763221),
                        tobit(3624381080),
                        tobit(310598401),
                        tobit(607225278),
                        tobit(1426881987),
                        tobit(1925078388),
                        tobit(2162078206),
                        tobit(2614888103),
                        tobit(3248222580),
                        tobit(3835390401),
                        tobit(4022224774),
                        tobit(264347078),
                        tobit(604807628),
                        tobit(770255983),
                        tobit(1249150122),
                        tobit(1555081692),
                        tobit(1996064986),
                        tobit(2554220882),
                        tobit(2821834349),
                        tobit(2952996808),
                        tobit(3210313671),
                        tobit(3336571891),
                        tobit(3584528711),
                        tobit(113926993),
                        tobit(338241895),
                        tobit(666307205),
                        tobit(773529912),
                        tobit(1294757372),
                        tobit(1396182291),
                        tobit(1695183700),
                        tobit(1986661051),
                        tobit(2177026350),
                        tobit(2456956037),
                        tobit(2730485921),
                        tobit(2820302411),
                        tobit(3259730800),
                        tobit(3345764771),
                        tobit(3516065817),
                        tobit(3600352804),
                        tobit(4094571909),
                        tobit(275423344),
                        tobit(430227734),
                        tobit(506948616),
                        tobit(659060556),
                        tobit(883997877),
                        tobit(958139571),
                        tobit(1322822218),
                        tobit(1537002063),
                        tobit(1747873779),
                        tobit(1955562222),
                        tobit(2024104815),
                        tobit(2227730452),
                        tobit(2361852424),
                        tobit(2428436474),
                        tobit(2756734187),
                        tobit(3204031479),
                        tobit(3329325298),
                    })
                    local v_8 = new("const int32_t[8]", {
                        tobit(1779033703),
                        tobit(3144134277),
                        tobit(1013904242),
                        tobit(2773480762),
                        tobit(1359893119),
                        tobit(2600822924),
                        tobit(528734635),
                        tobit(1541459225),
                    })
                    local v_9 = new("int32_t[64]")
                    local v_10 = new("int32_t[8]")
                    local function fn(a_2, b)
                        for i_4 = 0, 15 do
                            local val_26 = b + i_4 * 4
                            v_9[i_4] = bor(lshift(a_2[val_26], 24), lshift(a_2[val_26 + 1], 16), lshift(a_2[val_26 + 2], 8), a_2[val_26 + 3])
                        end
                        for i_5 = 16, 63 do
                            local v_4 = v_9[i_5 - 15]
                            local v_19 = v_9[i_5 - 2]
                            local v_193 = bxor(ror(v_4, 7), ror(v_4, 18), rshift(v_4, 3))
                            local v_194 = bxor(ror(v_19, 17), ror(v_19, 19), rshift(v_19, 10))
                            v_9[i_5] = tobit(v_9[i_5 - 16] + v_193 + v_9[i_5 - 7] + v_194)
                        end
                        local v_630 = v_10[0]
                        local v_631 = v_10[1]
                        local v_632 = v_10[2]
                        local v_633 = v_10[3]
                        local v_634 = v_10[4]
                        local v_635 = v_10[5]
                        local v_636 = v_10[6]
                        local v_637 = v_10[7]
                        for i_6 = 0, 63 do
                            local v_638 = tobit(v_637 + bxor(ror(v_634, 6), ror(v_634, 11), ror(v_634, 25)) + bxor(band(v_634, v_635), band(bnot(v_634), v_636)) + v_7[i_6] + v_9[i_6])
                            local v_639 = tobit(bxor(ror(v_630, 2), ror(v_630, 13), ror(v_630, 22)) + bxor(band(v_630, v_631), band(v_630, v_632), band(v_631, v_632)))
                            v_637 = v_636
                            v_636 = v_635
                            v_635 = v_634
                            v_634 = tobit(v_633 + v_638)
                            v_633 = v_632
                            v_632 = v_631
                            v_631 = v_630
                            v_630 = tobit(v_638 + v_639)
                        end
                        v_10[0] = tobit(v_10[0] + v_630)
                        v_10[1] = tobit(v_10[1] + v_631)
                        v_10[2] = tobit(v_10[2] + v_632)
                        v_10[3] = tobit(v_10[3] + v_633)
                        v_10[4] = tobit(v_10[4] + v_634)
                        v_10[5] = tobit(v_10[5] + v_635)
                        v_10[6] = tobit(v_10[6] + v_636)
                        v_10[7] = tobit(v_10[7] + v_637)
                    end
                    fn_2 = function(a_2)
                        if type(a_2) ~= "string" then
                            error("sha256: expected string, got " .. type(a_2), 2)
                        end
                        copy(v_10, v_8, 32)
                        local val_26 = #a_2
                        local val_27 = val_26 + 1 + (56 - (val_26 + 1)) % 64 + 8
                        local v_4 = new("uint8_t[?]", val_27)
                        copy(v_4, a_2, val_26)
                        v_4[val_26] = 128
                        local v_19 = tobit(band(val_26, 536870911) * 8)
                        local v_193 = rshift(val_26, 29)
                        local val_28 = val_27 - 8
                        v_4[val_28] = band(rshift(v_193, 24), 255)
                        v_4[val_28 + 1] = band(rshift(v_193, 16), 255)
                        v_4[val_28 + 2] = band(rshift(v_193, 8), 255)
                        v_4[val_28 + 3] = band(v_193, 255)
                        v_4[val_28 + 4] = band(rshift(v_19, 24), 255)
                        v_4[val_28 + 5] = band(rshift(v_19, 16), 255)
                        v_4[val_28 + 6] = band(rshift(v_19, 8), 255)
                        v_4[val_28 + 7] = band(v_19, 255)
                        for i_4 = 0, val_27 - 1, 64 do
                            fn(v_4, i_4)
                        end
                        return tohex(v_10[0]) .. tohex(v_10[1]) .. tohex(v_10[2]) .. tohex(v_10[3]) .. tohex(v_10[4]) .. tohex(v_10[5]) .. tohex(v_10[6]) .. tohex(v_10[7])
                    end
                    assert(fn_2("") == "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855", "failed to validate sha256 output 1")
                    assert(fn_2("abc") == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad", "failed to validate sha256 output 2")
                    assert(fn_2("The quick brown fox jumps over the lazy dog") == "d7a8fbb307d7809469ca9abcb0082e4f8d5651e46d3cdb762d02d0bf37c9e592", "failed to validate sha256 output 3")
                    fn_3 = function(a_2)
                        return fn_2(string.format("%sua", a_2))
                    end
                    fn_4 = function(a_2, b)
                        local str = ""
                        local tbl_2 = {}
                        for k_2, _ in pairs(a_2) do
                            table.insert(tbl_2, k_2)
                        end
                        table.sort(tbl_2)
                        for __4, v_4 in ipairs(tbl_2) do
                            str = str .. v_4 .. tostring(a_2[v_4])
                        end
                        return fn_2(str .. b)
                    end
                    local function fn_5(a_2)
                        local str = ""
                        for i_4 = 1, a_2 do
                            local random = math.random(1, 36)
                            str = str .. ("abcdefghijklmnopqrstuvwxyz0123456789"):sub(random, random)
                        end
                        return str
                    end
                    fn_6 = function(a_2)
                        a_2.username = cond
                        a_2.script_cheat = "GS"
                        a_2.script_build = cond_2
                        a_2.script_version = "2"
                        a_2.timestamp = client.unix_time() * 1000
                        a_2.request_id = fn_5(16)
                        a_2.signature = fn_4(a_2, v_3)
                        return a_2
                    end
                end
                do
                    local fn_7, v_11, getname, getxuid, openexternalbrowserurl
                    do
                        fn_7 = function(a_2, b, c)
                            cond_4.post(v_2 .. a_2, {json = b, headers = tbl}, function(a_3, b_2)
                                local pcall_2, pcall_2_2 = pcall(json.parse, b_2.body)
                                if not a_3 or not pcall_2 or not pcall_2_2 or b_2.status ~= 200 then
                                    client.color_log(255, 0, 0, string.format("[evalate] endpoint: %s | json_parse_status: %s | callback_status: %s | callback_response.status %s | callback_response.body: %s", a_2, pcall_2, a_3, b_2.status, b_2.body))
                                end
                                c(pcall_2_2)
                            end)
                        end
                        v_11 = vector(client.screen_size())
                        tmp_2 = panorama.open()
                        getname = tmp_2.MyPersonaAPI.GetName
                        getxuid = tmp_2.MyPersonaAPI.GetXuid
                        openexternalbrowserurl = tmp_2.SteamOverlayAPI.OpenExternalBrowserURL
                    end
                    do
                        local getservername, val, typeof, typeof_2, typeof_3, vtable_bind_2
                        do
                            getservername = tmp_2.GameStateAPI.GetServerName
                            val = "^" .. cond_10("SFUI_Scoreboard_ServerName", {s1 = "(.*)"}) .. "$"
                            typeof = ffi.typeof("struct { uint64_t version; uint64_t xuid; char name[128]; int userid; char guid[33]; unsigned int friendsID; char friendsName[128]; bool fakeplayer; bool ishltv; unsigned int custom_files[4]; unsigned char files_downloaded; }")
                            typeof_2 = ffi.typeof("struct { char pad0[0x18]; float anim_update_timer; char pad1[0xC]; float started_moving_time; float last_move_time; char pad2[0x10]; float last_lby_time; char pad3[0x8]; float run_amount; char pad4[0x10]; void* entity; void* active_weapon; void* last_active_weapon; float last_client_side_animation_update_time; int\t last_client_side_animation_update_framecount; float eye_timer; float eye_angles_y; float eye_angles_x; float goal_feet_yaw; float current_feet_yaw; float torso_yaw; float last_move_yaw; float lean_amount; char pad5[0x4]; float feet_cycle; float feet_yaw_rate; char pad6[0x4]; float duck_amount; float landing_duck_amount; char pad7[0x4]; float current_origin[3]; float last_origin[3]; float velocity_x; float velocity_y; char pad8[0x4]; float unknown_float1; char pad9[0x8]; float unknown_float2; float unknown_float3; float unknown; float m_velocity; float jump_fall_velocity; float clamped_velocity; float feet_speed_forwards_or_sideways; float feet_speed_unknown_forwards_or_sideways; float last_time_started_moving; float last_time_stopped_moving; bool on_ground; bool hit_in_ground_animation; char pad10[0x4]; float time_since_in_air; float last_origin_z; float head_from_ground_distance_standing; float stop_to_full_running_fraction; char pad11[0x4]; float magic_fraction; char pad12[0x3C]; float world_force; char pad13[0x1CA]; float min_yaw; float max_yaw; } **")
                            typeof_3 = ffi.typeof("struct { char pad_0x0000[0x18]; uint32_t sequence; float prev_cycle; float weight; float weight_delta_rate; float playback_rate; float cycle;void *entity;char pad_0x0038[0x4]; } **")
                            vtable_bind_2 = vtable_bind("client.dll", "VClientEntityList003", 3, "void*(__thiscall*)(void*, int)")
                        end
                        do
                            local vtable_thunk_4, vtable_thunk_5, tmp_4, vtable_bind_7, fn_8, fn_9, fn_10, fn_11, fn_12, fn_13, fn_14, fn_15, fn_16, fn_17, fn_18, fn_20, fn_21, fn_22, fn_23, fn_24, fn_25, fn_26
                            do
                                local vtable_bind_3 = vtable_bind("engine.dll", "VEngineClient014", 8, "bool(__thiscall*)(void*, int, $*)", typeof)
                                local vtable_bind_4 = vtable_bind("engine.dll", "VEngineClient014", 78, "void*(__thiscall*)(void*)")
                                local vtable_thunk_2 = vtable_thunk(1, "const char*(__thiscall*)(void*)")
                                local vtable_thunk_3 = vtable_thunk(6, "bool(__thiscall*)(void*)")
                                vtable_thunk_4 = vtable_thunk(483, "float(__thiscall*)(void*)")
                                vtable_thunk_5 = vtable_thunk(166, "bool(__thiscall*)(void*)")
                                tmp_2 = vtable_bind("filesystem_stdio.dll", "VFileSystem017", 11, "void (__thiscall*)(void*, const char*, const char*, int)")
                                tmp_3 = vtable_bind("filesystem_stdio.dll", "VFileSystem017", 22, "void (__thiscall*)(void*, const char*, const char*)")
                                local vtable_bind_5 = vtable_bind("filesystem_stdio.dll", "VFileSystem017", 12, "bool (__thiscall*)(void*, const char*, const char*)")
                                tmp_4 = vtable_bind("engine.dll", "VEngineClient014", 36, "const char*(__thiscall*)(void*)")
                                vtable_bind_7 = vtable_bind("engine.dll", "VDebugOverlay004", 21, "void(__thiscall*)(void*, const float*, const float*, const float*, const float*, const unsigned char*, const unsigned char*, float)")
                                local sub = string.sub(ffi.string(tmp_4()), 1, -5)
                                tmp_2(sub, "ROOT_PATH", 0)
                                defer(function()
                                    vtable_bind_5(sub, "ROOT_PATH")
                                end)
                                tmp_3("evalate", "ROOT_PATH")
                                math.randomseed(client.timestamp())
                                fn_8 = function(a_2, b, c)
                                    return a_2 + (b - a_2) * c
                                end
                                fn_9 = function(a_2, b, c)
                                    local val_26 = a_2 + (b - a_2) * globals.absoluteframetime() * c
                                    local cond_16 = math.abs(b - val_26) < 0.005 and b
                                    if cond_16 then
                                        return cond_16
                                    end
                                    cond_16 = val_26
                                    return cond_16
                                end
                                fn_10 = function(a_2, b, c)
                                    if not (a_2 < b) then
                                        if not (c < a_2) then
                                            return a_2
                                        end
                                        return c
                                    end
                                    return b
                                end
                                fn_11 = function(a_2)
                                    return math.floor(a_2 + 0.5)
                                end
                                fn_12 = function(a_2, b, c, d, e, f)
                                    local cond_16 = a_2 >= c and b >= d and a_2 <= c + e
                                    if not cond_16 then
                                        return cond_16
                                    end
                                    cond_16 = b <= d + f
                                    return cond_16
                                end
                                fn_13 = function(a_2)
                                    return (a_2 + 180) % 360 - 180
                                end
                                fn_14 = function(a_2)
                                    return (a_2.eye_angles_y - a_2.goal_feet_yaw + 180) % 360 - 180
                                end
                                fn_15 = function(a_2, b, c)
                                    local val_26 = c - b
                                    local v_4 = val_26
                                    local length = v_4.length(v_4)
                                    if length ~= 0 then
                                        local val_27 = val_26 / length
                                        local v_19 = val_27
                                        local dot = v_19.dot(v_19, a_2 - b)
                                        if dot < 0 then
                                            return b
                                        end
                                        if not (length < dot) then
                                            return b + val_27 * dot
                                        end
                                        return c
                                    end
                                    return b
                                end
                                fn_16 = function(a_2)
                                    local x, y, z = entity.get_origin(a_2)
                                    if x then
                                        local x_2, y_2, z_2 = entity.get_prop(a_2, "m_vecViewOffset")
                                        if x_2 then
                                            return x + x_2, y + y_2, z + z_2
                                        end
                                        return
                                    end
                                end
                                fn_17 = function(a_2, b, c, d)
                                    return string.format("%02x%02x%02x%02x", fn_10(a_2, 0, 255), fn_10(b, 0, 255), fn_10(c, 0, 255), fn_10(d, 0, 255))
                                end
                                fn_18 = function(a_2)
                                    local tonumber_2 = tonumber(a_2:sub(1, 2), 16)
                                    local tonumber_3 = tonumber(a_2:sub(3, 4), 16)
                                    local tonumber_4 = tonumber(a_2:sub(5, 6), 16)
                                    local n_36 = 255
                                    if not (6 < #a_2) then
                                        return tonumber_2, tonumber_3, tonumber_4, n_36
                                    end
                                    n_36 = tonumber(a_2:sub(7, 8), 16)
                                    return tonumber_2, tonumber_3, tonumber_4, n_36
                                end
                                local function fn_19(a_2)
                                    local v_4 = typeof(18446744073709547520)
                                    if vtable_bind_3(a_2, v_4) ~= true then
                                        return
                                    end
                                    return v_4
                                end
                                fn_20 = function(a_2)
                                    local v_4 = fn_19(a_2)
                                    if v_4 then
                                        return v_4.fakeplayer
                                    end
                                end
                                fn_21 = function(a_2)
                                    return ffi.cast(typeof_2, ffi.cast("char*", a_2) + 39264)[0]
                                end
                                fn_22 = function(a_2)
                                    return ffi.cast(typeof_3, ffi.cast("char*", a_2) + 10640)[0]
                                end
                                fn_23 = function(a_2)
                                    local v_4 = fn_10(a_2.feet_speed_forwards_or_sideways, 0, 1)
                                    local val_26 = (a_2.stop_to_full_running_fraction * -0.3 - 0.2) * v_4 + 1
                                    local duck_amount = a_2.duck_amount
                                    if not (0 < duck_amount) then
                                        return fn_10(val_26, 0.5, 1)
                                    end
                                    val_26 = val_26 + duck_amount * v_4 * (0.5 - val_26)
                                    return fn_10(val_26, 0.5, 1)
                                end
                                tmp_2 = function(a_2)
                                    return function()
                                        openexternalbrowserurl(a_2)
                                    end
                                end
                                fn_24 = function()
                                    return string.match(getservername(), val)
                                end
                                fn_25 = function()
                                    local v_4 = vtable_bind_4()
                                    if v_4 then
                                        return vtable_thunk_3(v_4)
                                    end
                                end
                                fn_26 = function()
                                    local v_4 = vtable_bind_4()
                                    if v_4 then
                                        local v_19 = vtable_thunk_2(v_4)
                                        if v_19 then
                                            return ffi.string(v_19)
                                        end
                                        return
                                    end
                                end
                            end
                            do
                                local fn_27, fn_28, fn_29, fn_31
                                do
                                    fn_27 = function(a_2)
                                        if a_2 < 60 then
                                            local cond_16 = a_2 == 1 and " second ago"
                                            if cond_16 then
                                                return a_2 .. cond_16
                                            end
                                            cond_16 = " seconds ago"
                                            return a_2 .. cond_16
                                        end
                                        if a_2 < 3600 then
                                            local floor = math.floor(a_2 / 60)
                                            local cond_17 = floor == 1 and " minute ago"
                                            if cond_17 then
                                                return floor .. cond_17
                                            end
                                            cond_17 = " minutes ago"
                                            return floor .. cond_17
                                        end
                                        if a_2 < 86400 then
                                            local floor_2 = math.floor(a_2 / 3600)
                                            local cond_18 = floor_2 == 1 and " hour ago"
                                            if cond_18 then
                                                return floor_2 .. cond_18
                                            end
                                            cond_18 = " hours ago"
                                            return floor_2 .. cond_18
                                        end
                                        local floor_3 = math.floor(a_2 / 86400)
                                        local cond_19 = floor_3 == 1 and " day ago"
                                        if cond_19 then
                                            return floor_3 .. cond_19
                                        end
                                        cond_19 = " days ago"
                                        return floor_3 .. cond_19
                                    end
                                    fn_28 = function(a_2, b, c)
                                        return b + vector(entity.get_prop(a_2, "m_vecVelocity")) * (globals.tickinterval() * c)
                                    end
                                    fn_29 = function(a_2, b, c, d, e, f, g, h, p9)
                                        vtable_bind_7(ffi.new("float[3]", a_2.x, a_2.y, a_2.z), ffi.new("float[3]", b.x, b.y, b.z), ffi.new("float[3]", c.x, c.y, c.z), ffi.new("float[3]", d.x, d.y, d.z), ffi.new("unsigned char[4]", 0, 0, 0, 0), ffi.new("unsigned char[4]", e, f, g, h), p9)
                                    end
                                    local function fn_30(a_2, b)
                                        local pcall_2, pcall_2_2 = pcall(function()
                                            return cvar[a_2]
                                        end)
                                        if pcall_2 and pcall_2_2 then
                                            local v_4 = pcall_2_2
                                            local float = v_4.get_float(v_4)
                                            if float and 0 < float then
                                                return float
                                            end
                                        end
                                        return b
                                    end
                                    local tbl_5 = {}
                                    tbl_5.__index = tbl_5
                                    tbl_5.think = function(a_2, b)
                                        local tickinterval = globals.tickinterval()
                                        local v_4 = fn_30("sv_friction", 5.2)
                                        local v_19 = fn_30("sv_stopspeed", 80)
                                        local v_193 = fn_30("sv_gravity", 800)
                                        local origin = a_2.origin
                                        local velocity = a_2.velocity
                                        for i_4 = 1, b do
                                            if a_2.on_ground then
                                                local v_194 = velocity
                                                local length = v_194.length(v_194)
                                                if 0 < length then
                                                    local cond_16 = length < v_19 and v_19 or length
                                                    local max = math.max(length - cond_16 * v_4 * tickinterval, 0)
                                                    if max ~= length then
                                                        local val_26 = max / length
                                                        velocity = vector(velocity.x * val_26, velocity.y * val_26, velocity.z * val_26)
                                                    end
                                                end
                                            else
                                                velocity = vector(velocity.x, velocity.y, velocity.z - v_193 * tickinterval)
                                            end
                                            local val_27 = origin + velocity * tickinterval
                                            local trace_line = client.trace_line(a_2.entity, origin.x, origin.y, origin.z + 18, val_27.x, val_27.y, val_27.z + 18)
                                            if trace_line and trace_line < 1 then
                                                origin = vector(origin.x + (val_27.x - origin.x) * trace_line, origin.y + (val_27.y - origin.y) * trace_line, origin.z + (val_27.z - origin.z) * trace_line)
                                                velocity = vector(0, 0, 0)
                                                break
                                            end
                                            origin = val_27
                                        end
                                        a_2.origin = origin
                                        a_2.velocity = velocity
                                        return a_2
                                    end
                                    fn_31 = function(a_2)
                                        local prop = entity.get_prop(a_2, "m_fFlags")
                                        if prop then
                                            return setmetatable({
                                                entity = a_2,
                                                origin = vector(entity.get_origin(a_2)),
                                                velocity = vector(entity.get_prop(a_2, "m_vecVelocity")),
                                                on_ground = bit.band(prop, 1) == 1,
                                            }, tbl_5)
                                        end
                                        prop = 0
                                        return setmetatable({
                                            entity = a_2,
                                            origin = vector(entity.get_origin(a_2)),
                                            velocity = vector(entity.get_prop(a_2, "m_vecVelocity")),
                                            on_ground = bit.band(prop, 1) == 1,
                                        }, tbl_5)
                                    end
                                end
                                do
                                    local fn_32, fn_33, tbl_6, tbl_7
                                    do
                                        fn_32 = function(a_2)
                                            if a_2 == nil then
                                                return
                                            end
                                            local steam64 = entity.get_steam64(a_2)
                                            if steam64 ~= nil and steam64 ~= 0 then
                                                local n_36, val_26
                                                if steam64 % 2 ~= 0 then
                                                    n_36 = 1
                                                    val_26 = (steam64 - 1) / 2
                                                else
                                                    n_36 = 0
                                                    val_26 = steam64 / 2
                                                end
                                                return string.format("7656119%s", val_26 * 2 + 7960265728 + n_36)
                                            end
                                        end
                                        fn_33 = function()
                                            local tbl_2 = {}
                                            for i_4 = 1, 64 do
                                                if entity.get_classname(i_4) == "CCSPlayer" then
                                                    tbl_2[#tbl_2 + 1] = i_4
                                                end
                                            end
                                            return tbl_2
                                        end
                                        tbl_6 = {
                                            rage = {
                                                aimbot = {
                                                    enabled = cond_3.reference("RAGE", "Aimbot", "Enabled"),
                                                    force_body_aim = cond_3.reference("RAGE", "Aimbot", "Force body aim"),
                                                    force_safe_point = cond_3.reference("RAGE", "Aimbot", "Force safe point"),
                                                    minimum_hit_chance = cond_3.reference("RAGE", "Aimbot", "Minimum hit chance"),
                                                    minimum_damage = cond_3.reference("RAGE", "Aimbot", "Minimum damage"),
                                                    minimum_damage_override = {cond_3.reference("RAGE", "Aimbot", "Minimum damage override")},
                                                    double_tap = {cond_3.reference("RAGE", "Aimbot", "Double tap")},
                                                    double_tap_fake_lag_limit = {cond_3.reference("RAGE", "Aimbot", "Double tap fake lag limit")},
                                                },
                                                other = {
                                                    quick_peek_assist = cond_3.reference("RAGE", "Other", "Quick peek assist"),
                                                    duck_peek_assist = cond_3.reference("RAGE", "Other", "Duck peek assist"),
                                                    log_misses_due_to_spread = cond_3.reference("RAGE", "Other", "Log misses due to spread"),
                                                },
                                            },
                                            antiaim = {
                                                angles = {
                                                    enabled = cond_3.reference("AA", "Anti-Aimbot angles", "Enabled"),
                                                    pitch = {cond_3.reference("AA", "Anti-Aimbot angles", "Pitch")},
                                                    yaw = {cond_3.reference("AA", "Anti-Aimbot angles", "Yaw")},
                                                    yaw_base = cond_3.reference("AA", "Anti-Aimbot angles", "Yaw base"),
                                                    yaw_jitter = {cond_3.reference("AA", "Anti-Aimbot angles", "Yaw jitter")},
                                                    body_yaw = {cond_3.reference("AA", "Anti-Aimbot angles", "Body yaw")},
                                                    edge_yaw = cond_3.reference("AA", "Anti-Aimbot angles", "Edge yaw"),
                                                    freestanding_body_yaw = cond_3.reference("AA", "Anti-Aimbot angles", "Freestanding body yaw"),
                                                    freestanding = cond_3.reference("AA", "Anti-Aimbot angles", "Freestanding"),
                                                    roll = cond_3.reference("AA", "Anti-Aimbot angles", "Roll"),
                                                },
                                                fakelag = {
                                                    enabled = cond_3.reference("AA", "Fake lag", "Enabled"),
                                                    amount = cond_3.reference("AA", "Fake lag", "Amount"),
                                                    variance = cond_3.reference("AA", "Fake lag", "Variance"),
                                                    limit = cond_3.reference("AA", "Fake lag", "Limit"),
                                                },
                                                other = {
                                                    slow_motion = cond_3.reference("AA", "Other", "Slow motion"),
                                                    leg_movement = cond_3.reference("AA", "Other", "Leg movement"),
                                                    onshot = cond_3.reference("AA", "Other", "On shot anti-aim"),
                                                    fake_peek = cond_3.reference("AA", "Other", "Fake peek"),
                                                },
                                            },
                                            misc = {
                                                zoom_fov = cond_3.reference("MISC", "Miscellaneous", "Override zoom FOV"),
                                                air_strafe = cond_3.reference("MISC", "Movement", "Air strafe"),
                                                clan_tag_spammer = cond_3.reference("MISC", "Miscellaneous", "Clan tag spammer"),
                                                log_damage_dealt = cond_3.reference("MISC", "Miscellaneous", "Log damage dealt"),
                                                ping_spike = {cond_3.reference("MISC", "Miscellaneous", "Ping spike")},
                                                settings = {
                                                    dpi_scale = cond_3.reference("MISC", "Settings", "DPI scale"),
                                                    menu_color = cond_3.reference("MISC", "Settings", "Menu color"),
                                                    sv_maxusrcmdprocessticks2 = cond_3.reference("MISC", "Settings", "sv_maxusrcmdprocessticks2"),
                                                },
                                            },
                                            visuals = {
                                                effects = {remove_scope_overlay = cond_3.reference("VISUALS", "Effects", "Remove scope overlay")},
                                                player_esp = {health_bar = cond_3.reference("VISUALS", "Player ESP", "Health bar")},
                                            },
                                        }
                                        tbl_7 = {}
                                        local tbl_8 = {}
                                        tbl_7.new = function(a_2, b, ...)
                                            assert(tbl_8[a_2] == nil, string.format("menu.new - element with same name already exist (%s)", a_2))
                                            if ... then
                                                local v_4 = b
                                                v_4.depend(v_4, ...)
                                            end
                                            tbl_8[a_2] = b
                                        end
                                        tbl_7.get_data = function()
                                            return tbl_8
                                        end
                                        tbl_7.find = function(a_2)
                                            return tbl_8[a_2]
                                        end
                                        tbl_7.space = function(a_2, ...)
                                            local v_4 = a_2
                                            local label = v_4.label(v_4, "\n")
                                            if not ... then
                                                return
                                            end
                                            local v_19 = label
                                            v_19.depend(v_19, ...)
                                        end
                                        tbl_7.separator = function(a_2, ...)
                                            local v_4 = a_2
                                            local label = v_4.label(v_4, "\012<grey>—————————————————")
                                            if not ... then
                                                return
                                            end
                                            local v_19 = label
                                            v_19.depend(v_19, ...)
                                        end
                                        tbl_7.header = function(a_2, b, ...)
                                            local v_4 = a_2
                                            local label = v_4.label(v_4, "\011" .. b)
                                            tbl_7.separator(a_2, ...)
                                            if not ... then
                                                return
                                            end
                                            local v_19 = label
                                            v_19.depend(v_19, ...)
                                        end
                                        tbl_7.strict = function(a_2)
                                            local function fn_162()
                                                client.delay_call(0.1, a_2.set, a_2, false)
                                            end
                                            fn_162()
                                            local v_4 = a_2
                                            v_4.set_enabled(v_4, false)
                                            local v_19 = a_2
                                            v_19.set_callback(v_19, fn_162)
                                        end
                                    end
                                    do
                                        local tbl_9, tmp_5, tmp_6, tbl_12
                                        do
                                            tbl_9 = {
                                                angles = cond_3.group("AA", "Anti-Aimbot angles"),
                                                fakelag = cond_3.group("AA", "Fake lag"),
                                                other = cond_3.group("AA", "Other"),
                                            }
                                            local tbl_10 = {
                                                __main_list = {
                                                    [1] = "⌂ Overview",
                                                    [2] = " Presets",
                                                    [3] = "✣ Ragebot",
                                                    [4] = "✦ Appearance",
                                                    [5] = "↻ Angles",
                                                    [6] = "⇄ Builder",
                                                    [7] = "⛉ Defensive",
                                                },
                                            }
                                            tmp_3 = tbl_9.angles
                                            tbl_10.main = tmp_3.combobox(tmp_3, "\n", tbl_10.__main_list)
                                            tmp_3 = tbl_7.space
                                            tmp_4 = tbl_9.angles
                                            tmp_5 = {}
                                            tmp_6 = tbl_10.__main_list[2]
                                            tmp_5[1] = tbl_10.main
                                            tmp_5[2] = tmp_6
                                            tmp_5[3] = true
                                            tmp_3(tmp_4, tmp_5)
                                            local read = database.read("evalate_tabs")
                                            if read then
                                                pcall(function()
                                                    local main = tbl_10.main
                                                    main.set(main, read)
                                                end)
                                            end
                                            tmp_3 = tbl_10.main
                                            tmp_3.set_callback(tmp_3, function(a_2)
                                                database.write("evalate_tabs", a_2.value)
                                            end)
                                            tbl_12 = {}
                                            tmp_3 = {}
                                            tmp_4 = tbl_10.__main_list[1]
                                            tmp_3[1] = tbl_10.main
                                            tmp_3[2] = tmp_4
                                            tbl_12.overview = tmp_3
                                            tmp_3 = {}
                                            tmp_4 = tbl_10.__main_list[2]
                                            tmp_3[1] = tbl_10.main
                                            tmp_3[2] = tmp_4
                                            tbl_12.presets = tmp_3
                                            tmp_3 = {}
                                            tmp_4 = tbl_10.__main_list[3]
                                            tmp_3[1] = tbl_10.main
                                            tmp_3[2] = tmp_4
                                            tbl_12.ragebot = tmp_3
                                            tmp_3 = {}
                                            tmp_4 = tbl_10.__main_list[4]
                                            tmp_3[1] = tbl_10.main
                                            tmp_3[2] = tmp_4
                                            tbl_12.appearance = tmp_3
                                            tmp_3 = {}
                                            tmp_4 = tbl_10.__main_list[5]
                                            tmp_3[1] = tbl_10.main
                                            tmp_3[2] = tmp_4
                                            tbl_12.angles = tmp_3
                                            tmp_3 = {}
                                            tmp_4 = tbl_10.__main_list[6]
                                            tmp_3[1] = tbl_10.main
                                            tmp_3[2] = tmp_4
                                            tbl_12.builder = tmp_3
                                            tmp_3 = {}
                                            tmp_4 = tbl_10.__main_list[7]
                                            tmp_3[1] = tbl_10.main
                                            tmp_3[2] = tmp_4
                                            tbl_12.defensive = tmp_3
                                            tmp_3 = {}
                                            tmp_4 = tbl_10.__main_list[6]
                                            tmp_5 = tbl_10.__main_list[7]
                                            tmp_3[1] = tbl_10.main
                                            tmp_3[2] = tmp_4
                                            tmp_3[3] = tmp_5
                                            tbl_12.builder_and_defensive = tmp_3
                                            tmp_3 = cond_3.traverse
                                            tmp_4 = {}
                                            tmp_5 = tbl_6.antiaim.other
                                            tmp_4[1] = tbl_6.antiaim.fakelag
                                            tmp_4[2] = tmp_5
                                            tmp_3(tmp_4, function(a_2)
                                                if a_2 == tbl_6.antiaim.other.leg_movement then
                                                    local v_4 = a_2
                                                    v_4.set_visible(v_4, false)
                                                else
                                                    local v_19 = a_2
                                                    v_19.depend(v_19, tbl_12.angles)
                                                    if not a_2.hotkey then
                                                        return
                                                    end
                                                    local hotkey = a_2.hotkey
                                                    hotkey.depend(hotkey, tbl_12.angles)
                                                end
                                            end)
                                            client.set_event_callback("paint_ui", function()
                                                if not ui.is_menu_open() then
                                                    return
                                                end
                                                cond_3.traverse(tbl_6.antiaim.angles, function(a_2)
                                                    local v_4 = a_2
                                                    v_4.set_visible(v_4, false)
                                                end)
                                            end)
                                            tmp_3 = tbl_9.fakelag
                                            tmp_4 = tmp_3.label(tmp_3, "\011  \rWhat's up, \011" .. cond .. "\r!")
                                            tmp_4.depend(tmp_4, tbl_12.overview)
                                            tbl_7.separator(tbl_9.fakelag, tbl_12.overview)
                                        end
                                        do
                                            local setmetatable_2, tbl_13
                                            do
                                                tmp_3 = tbl_9.fakelag
                                                tmp_4 = tmp_3.label(tmp_3, string.format("\011  \rYour build is \011%s", cond_2))
                                                tmp_4.depend(tmp_4, tbl_12.overview)
                                                tbl_7.separator(tbl_9.fakelag, tbl_12.overview)
                                                tbl_7.new("streak", tbl_9.fakelag:label("\011  \rStreak: \011Loading..."), tbl_12.overview)
                                                tbl_7.separator(tbl_9.fakelag, tbl_12.overview)
                                                tbl_7.new("online", tbl_9.fakelag:label("\011  \rOnline: \011Loading..."), tbl_12.overview)
                                                tbl_7.separator(tbl_9.fakelag, tbl_12.overview)
                                                tbl_7.new("leaderboard", tbl_9.fakelag:label("\011  \rLeaderboard: \011Loading..."), tbl_12.overview)
                                                tbl_7.header(tbl_9.other, "  \rDiscord", tbl_12.overview)
                                                tmp_3 = tbl_9.other
                                                tmp_4 = tmp_3.button(tmp_3, "Join Community", tmp_2("https://discord.gg/BjXqs7WPcp"))
                                                tmp_4.depend(tmp_4, tbl_12.overview)
                                                tmp_3 = tbl_9.other
                                                tmp_4 = tmp_3.button(tmp_3, "Unlock channels", function()
                                                    fn_7("/discord-verification/start", fn_6({}), function(a_2)
                                                        if a_2 and a_2.url then
                                                            openexternalbrowserurl(a_2.url)
                                                            return
                                                        end
                                                        return print("Failed to start verification.")
                                                    end)
                                                end)
                                                tmp_4.depend(tmp_4, tbl_12.overview)
                                                tbl_7.space(tbl_9.other, tbl_12.overview)
                                                tbl_7.header(tbl_9.other, "  \revalate.com", tbl_12.overview)
                                                tmp_3 = tbl_9.other
                                                tmp_4 = tmp_3.button(tmp_3, "Leaderboard", tmp_2("https://evalate.com/leaderboard"))
                                                tmp_4.depend(tmp_4, tbl_12.overview)
                                                tmp_3 = tbl_9.other
                                                tmp_4 = tmp_3.button(tmp_3, "Play Together", tmp_2("https://evalate.com/play-together"))
                                                tmp_4.depend(tmp_4, tbl_12.overview)
                                                local function fn_34(a_2, b, c)
                                                    local val_26 = 3 * a_2
                                                    local val_27 = 3 * (b - a_2) - val_26
                                                    return (((1 - val_26 - val_27) * c + val_27) * c + val_26) * c
                                                end
                                                local function fn_35(a_2, b, c)
                                                    local val_26 = 3 * a_2
                                                    local val_27 = 3 * (b - a_2) - val_26
                                                    return (3 * (1 - val_26 - val_27) * c + 2 * val_27) * c + val_26
                                                end
                                                tmp_2 = function(a_2, b, c, d)
                                                    return function(a_3)
                                                        local v_4 = a_3
                                                        local v_19 = a_3
                                                        for i_4 = 1, 5 do
                                                            local val_26 = fn_34(a_2, c, v_19) - v_4
                                                            local v_193 = fn_35(a_2, c, v_19)
                                                            if math.abs(val_26) < 1e-05 then
                                                                break
                                                            end
                                                            if math.abs(v_193) < 1e-05 then
                                                                break
                                                            end
                                                            v_19 = v_19 - val_26 / v_193
                                                        end
                                                        return fn_34(b, d, v_19)
                                                    end
                                                end
                                                local function fn_36(a_2, b, c)
                                                    if type(a_2) == "number" and type(b) == "number" then
                                                        return a_2 + (b - a_2) * c
                                                    end
                                                    if type(a_2) == "userdata" and a_2.__name and (not (a_2.__name ~= "sol.Vector") or a_2.__name == "sol.ImColor") and type(b) == "userdata" and b.__name and (not (b.__name ~= "sol.Vector") or b.__name == "sol.ImColor") then
                                                        return a_2.lerp(a_2, b, c)
                                                    end
                                                    error("Unsupported types for lerp: " .. type(a_2))
                                                end
                                                __call = function(a_2, b, c, d)
                                                    local cond_16 = c or 0.35
                                                    local cond_17 = d or a_2.default
                                                    local cond_18 = b or 0
                                                    local tbl_2 = {from = cond_18, to = cond_18, value = cond_18, time = 0, active = false}
                                                    return function(a_3)
                                                        if type(a_3) == "boolean" then
                                                            local cond_19 = a_3 and 1 or 0
                                                            a_3 = cond_19
                                                        end
                                                        if a_3 ~= nil and a_3 ~= tbl_2.to then
                                                            tbl_2.from = tbl_2.value
                                                            tbl_2.to = a_3
                                                            tbl_2.time = 0
                                                            tbl_2.active = true
                                                        end
                                                        if not tbl_2.active then
                                                            return tbl_2.value
                                                        end
                                                        tbl_2.time = math.min(tbl_2.time + globals.frametime(), cond_16)
                                                        local val_26 = tbl_2.time / cond_16
                                                        tbl_2.value = fn_36(tbl_2.from, tbl_2.to, cond_17(val_26))
                                                        if not (1 <= val_26) then
                                                            return tbl_2.value
                                                        end
                                                        tbl_2.active = false
                                                        return tbl_2.value
                                                    end
                                                end
                                                setmetatable_2 = setmetatable({
                                                    linear = function(a_2)
                                                        return a_2
                                                    end,
                                                    ease_in = tmp_2(0.42, 0, 1, 1),
                                                    ease_out = tmp_2(0, 0, 0.58, 1),
                                                    ease_in_out = tmp_2(0.42, 0, 0.58, 1),
                                                    bezier_easing = tmp_2,
                                                    default = tmp_2(0.34, 1.6, 0.64, 1),
                                                }, {__call = __call})
                                                tbl_13 = {charged = false, on_ground = false, velocity = 0, duck_amount = 0, is_loopback = false}
                                                client.set_event_callback("setup_command", function()
                                                    tbl_13.is_loopback = fn_25()
                                                    tbl_13.local_player = entity.get_local_player()
                                                    local cond_16 = tbl_13.local_player ~= nil and entity.is_alive(tbl_13.local_player)
                                                    tbl_13.is_valid = cond_16
                                                    local tickcount = globals.tickcount()
                                                    local prop = entity.get_prop(tbl_13.local_player, "m_nTickBase")
                                                    local cond_17 = tbl_13.is_valid and prop and tickcount > prop
                                                    tbl_13.charged = cond_17
                                                end)
                                                client.set_event_callback("pre_render", function()
                                                    tbl_13.local_player = entity.get_local_player()
                                                    local cond_16 = tbl_13.local_player ~= nil and entity.is_alive(tbl_13.local_player)
                                                    tbl_13.is_valid = cond_16
                                                    tbl_13.in_game = globals.mapname() ~= nil
                                                end)
                                                local v_54 = setmetatable_2()
                                                tbl_13.pulse = 0
                                                client.set_event_callback("paint_ui", function()
                                                    tbl_13.is_menu_open = ui.is_menu_open()
                                                    tbl_13.anim_scoped = v_54(tbl_13.is_scoped)
                                                    v_11 = vector(client.screen_size())
                                                    tbl_13.pulse = math.abs(globals.realtime() * 1.5 % 2 - 1)
                                                end)
                                                tmp_2 = function()
                                                    tbl_13.players = fn_33()
                                                    tbl_13.threat = client.current_threat()
                                                    tbl_13.local_player = entity.get_local_player()
                                                    local cond_16 = tbl_13.local_player ~= nil and entity.is_alive(tbl_13.local_player)
                                                    tbl_13.is_valid = cond_16
                                                    tbl_13.game_rules = entity.get_game_rules()
                                                    tbl_13.chokedcommands = globals.chokedcommands()
                                                    tbl_13.weapon = entity.get_player_weapon(tbl_13.local_player)
                                                    local cond_17 = tbl_13.weapon and cond_14(tbl_13.weapon)
                                                    tbl_13.weapon_info = cond_17
                                                    tbl_13.is_scoped = entity.get_prop(tbl_13.local_player, "m_bIsScoped") == 1
                                                    local cond_18 = tbl_13.game_rules and entity.get_prop(tbl_13.game_rules, "m_bWarmupPeriod") == 1
                                                    tbl_13.is_warmup = cond_18
                                                    if tbl_13.is_valid then
                                                        local prop = entity.get_prop(tbl_13.local_player, "m_fFlags")
                                                        local v_4 = vector(entity.get_prop(tbl_13.local_player, "m_vecVelocity"))
                                                        local prop_2 = entity.get_prop(tbl_13.local_player, "m_flDuckAmount")
                                                        tbl_13.velocity = v_4.length2d(v_4)
                                                        tbl_13.duck_amount = prop_2
                                                        tbl_13.on_ground = bit.band(prop, bit.lshift(1, 0)) == 1
                                                    end
                                                    tbl_13.body_yaw = 0
                                                    local v_19 = cond_13(tbl_13.local_player)
                                                    if v_19 then
                                                        local anim_state = cond_13.get_anim_state(v_19)
                                                        if anim_state then
                                                            tbl_13.body_yaw = fn_14(anim_state)
                                                        end
                                                    end
                                                    local value = tbl_6.antiaim.other.slow_motion.value
                                                    if value then
                                                        local hotkey = tbl_6.antiaim.other.slow_motion.hotkey
                                                        value = hotkey.get(hotkey)
                                                    end
                                                    tbl_13.is_slow_motion = value
                                                    local value_2 = tbl_6.antiaim.other.onshot.value
                                                    if value_2 then
                                                        local hotkey_2 = tbl_6.antiaim.other.onshot.hotkey
                                                        value_2 = hotkey_2.get(hotkey_2)
                                                    end
                                                    tbl_13.is_hide_shots = value_2
                                                    local value_3 = tbl_6.rage.aimbot.double_tap[1].value
                                                    if value_3 then
                                                        local hotkey_3 = tbl_6.rage.aimbot.double_tap[1].hotkey
                                                        value_3 = hotkey_3.get(hotkey_3)
                                                    end
                                                    tbl_13.is_double_tap = value_3
                                                    local value_4 = tbl_6.rage.aimbot.minimum_damage_override[1].value
                                                    if value_4 then
                                                        local v_193 = tbl_6.rage.aimbot.minimum_damage_override[1]
                                                        value_4 = v_193.get_hotkey(v_193)
                                                    end
                                                    tbl_13.is_min_damage = value_4
                                                    local cond_19 = tbl_13.is_min_damage and tbl_6.rage.aimbot.minimum_damage_override[2].value or tbl_6.rage.aimbot.minimum_damage.value
                                                    tbl_13.min_damage = cond_19
                                                    local force_body_aim = tbl_6.rage.aimbot.force_body_aim
                                                    tbl_13.is_force_body_aim = force_body_aim.get(force_body_aim)
                                                    local force_safe_point = tbl_6.rage.aimbot.force_safe_point
                                                    tbl_13.is_force_safe_point = force_safe_point.get(force_safe_point)
                                                    local value_5 = tbl_6.antiaim.angles.freestanding.value
                                                    if value_5 then
                                                        local freestanding = tbl_6.antiaim.angles.freestanding
                                                        value_5 = freestanding.get_hotkey(freestanding)
                                                    end
                                                    tbl_13.is_freestanding = value_5
                                                end
                                                tmp_2()
                                                client.set_event_callback("net_update_end", tmp_2)
                                                tbl_13.shifing = 0
                                                local tbl_14 = {}
                                                for i = 1, 16 do
                                                    tbl_14[#tbl_14 + 1] = 0
                                                end
                                                client.set_event_callback("net_update_start", function()
                                                    local local_player = entity.get_local_player()
                                                    local prop = entity.get_prop(local_player, "m_flSimulationTime")
                                                    if local_player and prop then
                                                        local max = math.max(unpack(tbl_14))
                                                        local cond_16 = max < 0 and math.abs(max) or 0
                                                        tbl_13.shifing = cond_16
                                                        tbl_14[#tbl_14 + 1] = prop / globals.tickinterval() - globals.tickcount()
                                                        table.remove(tbl_14, 1)
                                                        return
                                                    end
                                                end)
                                                tbl_13.charge = 0
                                                client.set_event_callback("net_update_start", function()
                                                    local tickcount = globals.tickcount()
                                                    local prop = entity.get_prop(tbl_13.local_player, "m_nTickBase")
                                                    if prop == nil then
                                                        return
                                                    end
                                                    tbl_13.charge = fn_10((tickcount - prop) / (tbl_6.misc.settings.sv_maxusrcmdprocessticks2.value - tbl_6.rage.aimbot.double_tap_fake_lag_limit[1].value - 4), 0, 1)
                                                end)
                                                tbl_13.is_defensive = false
                                                tbl_13.defensive_ticks = 0
                                                local n = 0
                                                local val_2 = nil
                                                client.set_event_callback("predict_command", function(a_2)
                                                    if tbl_13.is_valid and val_2 == a_2.command_number then
                                                        local cond_16 = entity.get_prop(tbl_13.local_player, "m_nTickBase") or 0
                                                        if 64 < math.abs(cond_16 - n) then
                                                            n = 0
                                                        end
                                                        if n < cond_16 then
                                                            n = cond_16
                                                        end
                                                        tbl_13.defensive_ticks = fn_10(n - cond_16 - 1, 0, 14)
                                                        tbl_13.is_defensive = tbl_13.defensive_ticks > 0
                                                        return
                                                    end
                                                end)
                                                client.set_event_callback("run_command", function(a_2)
                                                    val_2 = a_2.command_number
                                                end)
                                                tbl_13.is_left_manual = false
                                                tbl_13.is_right_manual = false
                                                tbl_13.on_peek = false
                                                tbl_13.peek_yaw = nil
                                                local n_2 = 0
                                                client.set_event_callback("setup_command", function()
                                                    local local_player = tbl_13.local_player
                                                    local threat = tbl_13.threat
                                                    local velocity = tbl_13.velocity
                                                    local tickcount = globals.tickcount()
                                                    if not (tickcount < n_2 + 20) then
                                                        local val_26 = nil
                                                        if tbl_13.is_valid and local_player then
                                                            local eye_x, eye_y, eye_z = client.eye_position()
                                                            if eye_x then
                                                                val_26 = vector(eye_x, eye_y, eye_z)
                                                            end
                                                        end
                                                        local pitch, yaw = client.camera_angles()
                                                        if local_player and val_26 and threat and velocity and not (velocity < 2) and yaw then
                                                            local x, y, z = entity.hitbox_position(threat, 6)
                                                            if x then
                                                                local v_4 = vector(x, y, z)
                                                                if client.visible(v_4.x, v_4.y, v_4.z) then
                                                                    tbl_13.on_peek = false
                                                                    tbl_13.peek_yaw = nil
                                                                    return
                                                                end
                                                                local v_19 = fn_31(local_player)
                                                                local v_193 = v_19
                                                                v_193.think(v_193, 13)
                                                                local v_194 = vector(v_19.origin.x, v_19.origin.y, val_26.z)
                                                                local hit_entity, damage = client.trace_bullet(local_player, v_194.x, v_194.y, v_194.z, v_4.x, v_4.y, v_4.z)
                                                                if damage and 0 < damage and hit_entity == threat then
                                                                    local val_27 = vector(val_26:to(v_194):angles()).y - yaw + 180
                                                                    tbl_13.on_peek = true
                                                                    tbl_13.peek_yaw = val_27
                                                                    n_2 = tickcount
                                                                else
                                                                    tbl_13.on_peek = false
                                                                    tbl_13.peek_yaw = nil
                                                                end
                                                                return
                                                            end
                                                            tbl_13.on_peek = false
                                                            tbl_13.peek_yaw = nil
                                                            return
                                                        end
                                                        tbl_13.on_peek = false
                                                        tbl_13.peek_yaw = nil
                                                        return
                                                    end
                                                end)
                                            end
                                            do
                                                local tbl_15, val_3, val_6
                                                do
                                                    tbl_15 = {
                                                        code = {
                                                            texture = renderer.load_svg("            <svg width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\">\n                <path fill=\"none\" d=\"M18 16L22 12L18 8\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path fill=\"none\" d=\"M6 8L2 12L6 16\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path fill=\"none\" d=\"M14.5 4L9.5 20\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n            </svg>\n        ", 12, 12),
                                                            w = 12,
                                                            h = 12,
                                                        },
                                                        search = {
                                                            texture = renderer.load_svg("            <svg width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\">\n                <path fill=\"none\" d=\"M21 21L16.66 16.66\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path fill=\"none\" d=\"M11 19C15.4183 19 19 15.4183 19 11C19 6.58172 15.4183 3 11 3C6.58172 3 3 6.58172 3 11C3 15.4183 6.58172 19 11 19Z\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n            </svg>\n        ", 11, 11),
                                                            w = 11,
                                                            h = 11,
                                                        },
                                                        avatar = {
                                                            texture = renderer.load_svg("            <svg width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\">\n                <circle cx=\"12\" cy=\"12\" r=\"12\" fill=\"#2e2e2e\"/>\n                <path fill=\"#adadad\" d=\"M10.4006 15.152V14.9858C10.4048 14.2145 10.4773 13.6009 10.6179 13.1449C10.7628 12.6889 10.9673 12.3224 11.2315 12.0455C11.4957 11.7642 11.8175 11.5064 12.1967 11.272C12.4567 11.1101 12.6889 10.9332 12.8935 10.7415C13.1023 10.5455 13.2663 10.3281 13.3857 10.0895C13.505 9.84659 13.5646 9.57599 13.5646 9.2777C13.5646 8.94105 13.4858 8.64915 13.3281 8.40199C13.1705 8.15483 12.9574 7.96307 12.6889 7.8267C12.4247 7.69034 12.1286 7.62216 11.8004 7.62216C11.4979 7.62216 11.2102 7.68821 10.9375 7.82031C10.669 7.94815 10.4453 8.14418 10.2663 8.40838C10.0916 8.66832 9.99361 8.99858 9.9723 9.39915H7.69673C7.71804 8.58949 7.91406 7.91193 8.2848 7.36648C8.6598 6.82102 9.15412 6.41193 9.76776 6.1392C10.3857 5.86648 11.0675 5.73011 11.8132 5.73011C12.6271 5.73011 13.343 5.87287 13.9609 6.15838C14.5831 6.44389 15.0668 6.85085 15.4119 7.37926C15.7614 7.90341 15.9361 8.52557 15.9361 9.24574C15.9361 9.73153 15.8572 10.1662 15.6996 10.5497C15.5462 10.9332 15.3267 11.2741 15.0412 11.5724C14.7557 11.8707 14.4169 12.1371 14.0249 12.3714C13.6797 12.5845 13.3963 12.8061 13.1747 13.0362C12.9574 13.2663 12.7955 13.5369 12.6889 13.848C12.5866 14.1548 12.5334 14.5341 12.5291 14.9858V15.152H10.4006ZM11.5128 19.1406C11.1293 19.1406 10.799 19.0043 10.522 18.7315C10.245 18.4588 10.1065 18.1264 10.1065 17.7344C10.1065 17.3509 10.245 17.0227 10.522 16.75C10.799 16.4773 11.1293 16.3409 11.5128 16.3409C11.892 16.3409 12.2202 16.4773 12.4972 16.75C12.7784 17.0227 12.919 17.3509 12.919 17.7344C12.919 17.9943 12.853 18.2308 12.7209 18.4439C12.593 18.657 12.4226 18.8274 12.2095 18.9553C12.0007 19.0788 11.7685 19.1406 11.5128 19.1406Z\"/>\n            </svg>\n        ", 12, 12),
                                                            w = 12,
                                                            h = 12,
                                                        },
                                                        person_running = {
                                                            texture = renderer.load_svg("            <svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\">\n                <path d=\"M12.8391 5.91027C13.5457 5.85363 14.1455 6.17848 14.5752 6.73163C14.7414 6.94565 14.8779 7.1826 15.0216 7.41233L15.6478 8.41713C15.773 8.62188 15.8561 8.7894 15.9994 8.98641C16.249 9.32631 16.5512 9.62421 16.8948 9.86885C17.2641 10.133 17.666 10.3483 18.0905 10.5094C18.2817 10.5821 18.4767 10.6445 18.6745 10.6964C19.059 10.7977 19.4141 10.8271 19.7108 11.1238C19.9016 11.3145 19.9991 11.5424 19.9971 11.8132C19.9963 12.0909 19.8833 12.3565 19.6839 12.5497C19.5116 12.7164 19.2727 12.8261 19.0334 12.8099C18.7576 12.7914 18.4004 12.7073 18.1334 12.633C16.6856 12.23 15.5224 11.487 14.4986 10.4012C14.3766 11.1025 14.2064 11.8104 14.0783 12.5122C14.0264 12.7972 13.9676 13.1132 13.8982 13.3937C14.0072 13.5118 14.2163 13.6949 14.3385 13.8087L15.1678 14.5812C15.3568 14.757 15.5946 14.9501 15.7322 15.1655C16.0756 15.7027 15.9973 16.4545 15.9974 17.0714L15.9976 19.1756L15.9975 20.9914C15.9975 21.1022 15.9993 21.2134 15.9975 21.324C15.9906 21.745 16.0546 22.078 15.7722 22.4292C15.604 22.641 15.3565 22.7743 15.0872 22.7984C14.8212 22.8209 14.5572 22.7367 14.3533 22.5645C14.0058 22.2691 13.993 21.9216 13.9979 21.4985C14.001 21.2481 13.9979 20.9914 13.9979 20.7404L13.9986 18.1494L13.9994 17.3439C13.9995 17.1679 14.005 16.9733 13.9897 16.7995C13.8886 16.6839 13.6996 16.515 13.5837 16.4051L12.8852 15.7406L12.2367 15.1198C12.1452 15.0329 11.9931 14.8818 11.8974 14.8086C11.8539 15.0362 11.7685 15.3502 11.7132 15.5831C11.6843 15.6677 11.6322 15.9144 11.6091 16.0112L11.3914 16.9228C11.3144 17.2453 11.2598 17.5491 11.0875 17.8398C10.7527 18.4045 10.1134 18.7943 9.45808 18.8332C9.16368 18.8507 8.84915 18.7741 8.55873 18.7184L7.74674 18.5632L5.00321 18.042C4.63893 17.972 4.44005 17.8351 4.22301 17.5277C3.74935 16.8568 4.09816 16.0637 4.91837 15.9875C5.14648 15.9663 5.35812 16.031 5.58045 16.0755L6.34015 16.2273L9.20196 16.7996C9.23762 16.5267 9.33625 16.1023 9.39154 15.8234L9.76512 13.9337C10.1071 12.2026 10.438 10.4287 10.8003 8.70496C10.2263 8.93964 9.59037 9.17268 9.00771 9.40042C8.99078 9.5443 9.00016 9.90793 9.00026 10.0701L9.00124 11.3496C9.00151 11.7122 9.03978 12.1002 8.81813 12.41C8.67085 12.6132 8.44825 12.7488 8.20017 12.7864C7.91905 12.8316 7.60531 12.7804 7.37473 12.6117C6.98689 12.3282 6.99013 11.9074 6.99846 11.4716C7.00207 11.283 6.99835 11.0827 6.9984 10.8913L6.99884 9.87246C6.99871 9.57176 6.98646 9.25722 7.0422 8.96356C7.13017 8.49995 7.39871 8.07202 7.81869 7.84412C7.97931 7.75697 8.14676 7.72277 8.31058 7.65281C8.68298 7.49379 9.05553 7.33515 9.42822 7.17674L11.2924 6.38407C11.5548 6.27318 11.8689 6.13193 12.1286 6.03109C12.2131 5.9983 12.7154 5.92949 12.8391 5.91027Z\" fill=\"white\"/>\n                <path d=\"M14.3563 1.30707C15.4546 1.22839 16.4095 2.05309 16.4916 3.15115C16.5736 4.24919 15.7519 5.20667 14.6541 5.29209C13.5515 5.3779 12.5889 4.55177 12.5065 3.44894C12.4241 2.34612 13.2532 1.3861 14.3563 1.30707Z\" fill=\"white\"/>\n            </svg>\n        ", 12, 12),
                                                            w = 12,
                                                            h = 12,
                                                        },
                                                        person_standing = {
                                                            texture = renderer.load_svg("            <svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\">\n                <path d=\"M9.73003 5.28151C10.1963 5.24279 10.8635 5.2711 11.3485 5.26623C12.2015 5.26442 13.055 5.26707 13.9079 5.26911C14.627 5.27085 15.223 5.46636 15.7299 5.99521C16.0265 6.30198 16.2312 6.68577 16.3207 7.10298C16.423 7.58781 16.377 9.02774 16.3807 9.59432C16.383 10.8946 16.3805 12.1648 16.381 13.4681C16.3812 14.1392 15.8451 14.593 15.1852 14.3052C15.0665 14.2534 14.8474 14.0611 14.8127 13.9338C14.6869 13.4711 14.7328 12.8947 14.733 12.4111L14.7343 9.47582C14.734 9.03092 14.7392 8.58566 14.7311 8.1411C14.7251 7.80653 14.3578 7.79966 14.3299 8.07491C14.2987 8.38442 14.31 8.71932 14.3098 9.03285L14.3106 10.9432L14.3126 19.0579L14.3137 21.2482C14.3164 22.0721 14.5059 23.3061 13.2723 23.4014C12.8665 23.4328 12.2978 23.0208 12.2493 22.6154C12.1802 22.0372 12.2089 21.3591 12.209 20.7702L12.2102 17.0742C12.2111 16.7798 12.2527 15.1645 12.1497 15.0358C11.9944 14.9456 11.818 14.9661 11.8008 15.1754C11.7823 15.4011 11.7863 15.619 11.7864 15.8449L11.7872 16.9824L11.7881 20.9327C11.7881 21.4159 11.8009 21.8974 11.7759 22.3853C11.711 23.6513 9.92803 23.7438 9.7084 22.5257C9.65109 22.2078 9.68254 21.6972 9.68299 21.3578L9.68569 19.2298L9.68515 11.7512L9.68318 9.33296C9.68299 9.04909 9.756 8.1381 9.57956 7.89374C9.49514 7.77681 9.27415 7.98711 9.26768 8.15293C9.25605 8.4516 9.26564 8.76709 9.2659 9.07442L9.26695 12.0528C9.26751 12.5774 9.28373 13.1027 9.2485 13.6273C9.18082 14.6355 7.72821 14.6415 7.62848 13.661C7.59525 13.3342 7.61416 12.9626 7.61501 12.63L7.61812 10.7673L7.617 8.64289C7.61597 8.23358 7.59457 7.56847 7.66008 7.19124C7.73036 6.80136 7.89754 6.43539 8.14624 6.12702C8.54585 5.6275 9.10022 5.35213 9.73003 5.28151Z\" fill=\"white\"/>\n                <path d=\"M11.7661 0.623507C12.875 0.495421 13.8773 1.29172 14.0033 2.40086C14.1293 3.51002 13.3311 4.51085 12.2217 4.63474C11.1153 4.7583 10.1177 3.96269 9.99208 2.85651C9.86644 1.75032 10.6601 0.751253 11.7661 0.623507Z\" fill=\"white\"/>\n            </svg>\n        ", 12, 12),
                                                            w = 12,
                                                            h = 12,
                                                        },
                                                        branch = {
                                                            texture = renderer.load_svg("            <svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\">\n                <path fill=\"none\" d=\"M15 6C12.6131 6 10.3239 6.94821 8.63604 8.63604C6.94821 10.3239 6 12.6131 6 15V3\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path fill=\"none\" d=\"M18 9C19.6569 9 21 7.65685 21 6C21 4.34315 19.6569 3 18 3C16.3431 3 15 4.34315 15 6C15 7.65685 16.3431 9 18 9Z\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path fill=\"none\" d=\"M6 21C7.65685 21 9 19.6569 9 18C9 16.3431 7.65685 15 6 15C4.34315 15 3 16.3431 3 18C3 19.6569 4.34315 21 6 21Z\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n            </svg>        \n        ", 12, 12),
                                                            w = 12,
                                                            h = 12,
                                                        },
                                                        satellite = {
                                                            texture = renderer.load_svg("            <svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\">\n                <path fill=\"none\" d=\"M13.5 6.49999L10.352 3.35199C10.126 3.12605 9.81954 2.99911 9.49999 2.99911C9.18043 2.99911 8.87396 3.12605 8.64799 3.35199L6.35199 5.64799C6.12605 5.87396 5.99911 6.18043 5.99911 6.49999C5.99911 6.81954 6.12605 7.12601 6.35199 7.35199L9.49999 10.5\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path fill=\"none\" d=\"M16.5 7.5L19 5\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path fill=\"none\" d=\"M17.5 10.5L20.648 13.648C20.8739 13.874 21.0009 14.1804 21.0009 14.5C21.0009 14.8196 20.8739 15.126 20.648 15.352L18.352 17.648C18.126 17.8739 17.8196 18.0009 17.5 18.0009C17.1804 18.0009 16.874 17.8739 16.648 17.648L13.5 14.5\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path fill=\"none\" d=\"M9 21C9 19.4087 8.36786 17.8826 7.24264 16.7574C6.11742 15.6321 4.5913 15 3 15\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path fill=\"none\" d=\"M9.35202 10.648C9.12608 10.874 8.99915 11.1804 8.99915 11.5C8.99915 11.8195 9.12608 12.126 9.35202 12.352L11.648 14.648C11.874 14.8739 12.1805 15.0009 12.5 15.0009C12.8196 15.0009 13.126 14.8739 13.352 14.648L17.648 10.352C17.874 10.126 18.0009 9.81954 18.0009 9.49999C18.0009 9.18043 17.874 8.87396 17.648 8.64799L15.352 6.35199C15.126 6.12605 14.8196 5.99911 14.5 5.99911C14.1805 5.99911 13.874 6.12605 13.648 6.35199L9.35202 10.648Z\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n            </svg>       \n        ", 12, 12),
                                                            w = 12,
                                                            h = 12,
                                                        },
                                                        person = {
                                                            texture = renderer.load_svg("            <svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\">\n                <path fill=\"none\" d=\"M12 13C14.7614 13 17 10.7614 17 8C17 5.23858 14.7614 3 12 3C9.23858 3 7 5.23858 7 8C7 10.7614 9.23858 13 12 13Z\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path fill=\"none\" d=\"M20 21C20 18.8783 19.1571 16.8434 17.6569 15.3431C16.1566 13.8429 14.1217 13 12 13C9.87827 13 7.84344 13.8429 6.34315 15.3431C4.84285 16.8434 4 18.8783 4 21\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n            </svg>       \n        ", 12, 12),
                                                            w = 12,
                                                            h = 12,
                                                        },
                                                        layers = {
                                                            texture = renderer.load_svg("            <svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\">\n                <g clip-path=\"url(#clip0_16_18)\">\n                    <path d=\"M13 13.74C12.696 13.9156 12.3511 14.008 12 14.008C11.6489 14.008 11.304 13.9156 11 13.74L2.49999 8.87001C2.34609 8.7828 2.21808 8.65632 2.12902 8.50348C2.03997 8.35064 1.99304 8.17691 1.99304 8.00001C1.99304 7.82312 2.03997 7.64939 2.12902 7.49655C2.21808 7.34371 2.34609 7.21723 2.49999 7.13001L11 2.26001C11.304 2.08448 11.6489 1.99207 12 1.99207C12.3511 1.99207 12.696 2.08448 13 2.26001L21.5 7.13001C21.6539 7.21723 21.7819 7.34371 21.871 7.49655C21.96 7.64939 22.0069 7.82312 22.0069 8.00001C22.0069 8.17691 21.96 8.35064 21.871 8.50348C21.7819 8.65632 21.6539 8.7828 21.5 8.87001L13 13.74Z\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                    <path d=\"M20 14.285L21.5 15.13C21.6539 15.2172 21.7819 15.3437 21.871 15.4965C21.96 15.6494 22.0069 15.8231 22.0069 16C22.0069 16.1769 21.96 16.3506 21.871 16.5035C21.7819 16.6563 21.6539 16.7828 21.5 16.87L13 21.74C12.696 21.9155 12.3511 22.008 12 22.008C11.6489 22.008 11.304 21.9155 11 21.74L2.49999 16.87C2.34609 16.7828 2.21808 16.6563 2.12902 16.5035C2.03997 16.3506 1.99304 16.1769 1.99304 16C1.99304 15.8231 2.03997 15.6494 2.12902 15.4965C2.21808 15.3437 2.34609 15.2172 2.49999 15.13L3.99999 14.285\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                </g>\n                <defs>\n                    <clipPath id=\"clip0_16_18\">\n                    <rect width=\"24\" height=\"24\" fill=\"white\"/>\n                    </clipPath>\n                </defs>\n            </svg>      \n        ", 12, 12),
                                                            w = 12,
                                                            h = 12,
                                                        },
                                                        frames = {
                                                            texture = renderer.load_svg("            <svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\">\n                <path fill=\"none\" d=\"M2 7V17\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path fill=\"none\" d=\"M6 5V19\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path fill=\"none\" d=\"M20 3H12C10.8954 3 10 3.89543 10 5V19C10 20.1046 10.8954 21 12 21H20C21.1046 21 22 20.1046 22 19V5C22 3.89543 21.1046 3 20 3Z\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n            </svg>  \n        ", 12, 12),
                                                            w = 12,
                                                            h = 12,
                                                        },
                                                        time = {
                                                            texture = renderer.load_svg("            <svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\">\n                <path fill=\"none\" d=\"M12 22C17.5228 22 22 17.5228 22 12C22 6.47715 17.5228 2 12 2C6.47715 2 2 6.47715 2 12C2 17.5228 6.47715 22 12 22Z\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path fill=\"none\" d=\"M12 6V12L16 14\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n            </svg> \n        ", 12, 12),
                                                            w = 12,
                                                            h = 12,
                                                        },
                                                        graph = {
                                                            texture = renderer.load_svg("            <svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\">\n                <path fill=\"none\" d=\"M22 12H19.52C19.083 11.9991 18.6577 12.1413 18.3091 12.405C17.9606 12.6686 17.708 13.0392 17.59 13.46L15.24 21.82C15.2249 21.8719 15.1933 21.9175 15.15 21.95C15.1067 21.9825 15.0541 22 15 22C14.9459 22 14.8933 21.9825 14.85 21.95C14.8067 21.9175 14.7751 21.8719 14.76 21.82L9.24 2.18C9.22485 2.12807 9.19327 2.08246 9.15 2.05C9.10673 2.01754 9.05409 2 9 2C8.94591 2 8.89327 2.01754 8.85 2.05C8.80673 2.08246 8.77515 2.12807 8.76 2.18L6.41 10.54C6.29246 10.9592 6.04138 11.3285 5.69486 11.592C5.34835 11.8555 4.92532 11.9988 4.49 12H2\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n            </svg>\n        ", 12, 12),
                                                            w = 12,
                                                            h = 12,
                                                        },
                                                        brackets = {
                                                            texture = renderer.load_svg("            <svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\">\n                <path fill=\"none\" d=\"M8 3H7C6.46957 3 5.96086 3.21071 5.58579 3.58579C5.21071 3.96086 5 4.46957 5 5V10C5 10.5304 4.78929 11.0391 4.41421 11.4142C4.03914 11.7893 3.53043 12 3 12C3.53043 12 4.03914 12.2107 4.41421 12.5858C4.78929 12.9609 5 13.4696 5 14V19C5 20.1 5.9 21 7 21H8\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path fill=\"none\" d=\"M16 21H17C17.5304 21 18.0391 20.7893 18.4142 20.4142C18.7893 20.0391 19 19.5304 19 19V14C19 12.9 19.9 12 21 12C20.4696 12 19.9609 11.7893 19.5858 11.4142C19.2107 11.0391 19 10.5304 19 10V5C19 4.46957 18.7893 3.96086 18.4142 3.58579C18.0391 3.21071 17.5304 3 17 3H16\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n            </svg>\n        ", 11, 11),
                                                            w = 11,
                                                            h = 11,
                                                        },
                                                        server = {
                                                            texture = renderer.load_svg("            <svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\">\n                <path fill=\"none\" d=\"M12 8C16.9706 8 21 6.65685 21 5C21 3.34315 16.9706 2 12 2C7.02944 2 3 3.34315 3 5C3 6.65685 7.02944 8 12 8Z\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path fill=\"none\" d=\"M3 5V19C3 19.7956 3.94821 20.5587 5.63604 21.1213C7.32387 21.6839 9.61305 22 12 22C14.3869 22 16.6761 21.6839 18.364 21.1213C20.0518 20.5587 21 19.7956 21 19V5\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path fill=\"none\" d=\"M3 12C3 12.7956 3.94821 13.5587 5.63604 14.1213C7.32387 14.6839 9.61305 15 12 15C14.3869 15 16.6761 14.6839 18.364 14.1213C20.0518 13.5587 21 12.7956 21 12\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n            </svg>\n        ", 12, 12),
                                                            w = 12,
                                                            h = 12,
                                                        },
                                                        dna = {
                                                            texture = renderer.load_svg("            <svg xmlns=\"http://www.w3.org/2000/svg\" width=\"24\" height=\"24\" viewBox=\"0 0 24 24\" fill=\"none\">\n                <path d=\"M10 16L11.5 17.5\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path d=\"M14 8L12.5 6.5\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path d=\"M15 2C13.202 3.998 12.482 5.995 12.193 7.993\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path d=\"M16.5 10.5L17.5 11.5\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path d=\"M17 6.00001L14.109 3.10901\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path d=\"M2 15C8.667 9 15.333 15 22 9\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path d=\"M20 9L20.891 9.891\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path d=\"M3.10901 14.109L4.00001 15\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path d=\"M6.5 12.5L7.5 13.5\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path d=\"M7 18L9.891 20.891\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n                <path d=\"M9 22C10.798 20.002 11.518 18.005 11.807 16.007\" stroke=\"white\" stroke-width=\"2\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>\n            </svg>\n        ", 12, 12),
                                                            w = 12,
                                                            h = 12,
                                                        },
                                                    }
                                                    val_3 = nil
                                                    local val_4 = nil
                                                    local val_5 = nil
                                                    local n_3 = 0
                                                    local flag = false
                                                    local function fn_37()
                                                        client.delay_call(1, function()
                                                            local str = ""
                                                            if globals.mapname() ~= nil then
                                                                str = fn_26()
                                                            end
                                                            pcall(function()
                                                                local v_4 = val_5
                                                                v_4.send(v_4, str)
                                                            end)
                                                        end)
                                                    end
                                                    local function fn_38(a_2)
                                                        local find = tbl_7.find("online")
                                                        if find then
                                                            local v_4 = find
                                                            v_4.set(v_4, string.format("\011  \rOnline: \011%s", a_2))
                                                            return
                                                        end
                                                    end
                                                    local tbl_16 = {
                                                        open = function(a_2)
                                                            n_3 = 0
                                                            val_5 = a_2
                                                            fn_37()
                                                        end,
                                                        message = function(a_2, b)
                                                            local pcall_2, pcall_2_2 = pcall(json.parse, b)
                                                            if pcall_2 then
                                                                fn_38(#pcall_2_2)
                                                                val_3 = pcall_2_2
                                                            else
                                                                fn_38("")
                                                            end
                                                        end,
                                                        error = function()
                                                            val_5 = nil
                                                            val_4()
                                                        end,
                                                        close = function()
                                                            val_5 = nil
                                                            val_4()
                                                        end,
                                                    }
                                                    local function fn_39()
                                                        if 2 < n_3 then
                                                            tbl_4.click_error()
                                                            print("Unable to reconnect after 3 attempts.")
                                                            return
                                                        end
                                                        n_3 = n_3 + 1
                                                        flag = false
                                                        fn_7("/communication/register-key", fn_6({secret = fn_2(string.format("%sua", getxuid()))}), function(a_2)
                                                            if a_2 and a_2.key then
                                                                cond_12.connect(v .. "/communication/" .. a_2.key, tbl_16)
                                                                return
                                                            end
                                                            tbl_4.click_error()
                                                        end)
                                                    end
                                                    val_4 = function()
                                                        if not val_5 and not flag then
                                                            flag = true
                                                            client.delay_call(5, fn_39)
                                                            return
                                                        end
                                                    end
                                                    fn_39()
                                                    client.set_event_callback("level_init", fn_37)
                                                    client.set_event_callback("round_start", fn_37)
                                                    local flag_2 = false
                                                    client.set_event_callback("paint_ui", function()
                                                        local cond_16 = globals.mapname() ~= nil
                                                        if flag_2 == cond_16 then
                                                            return
                                                        end
                                                        if not cond_16 then
                                                            fn_37()
                                                        end
                                                        flag_2 = cond_16
                                                    end)
                                                    val_6 = nil
                                                    local fn_40
                                                    fn_40 = function()
                                                        fn_7("/streak/", fn_6({}), function(a_2)
                                                            if a_2 and a_2.streak then
                                                                local find = tbl_7.find("streak")
                                                                if find == nil then
                                                                    return
                                                                end
                                                                local format = string.format("\011  \rStreak: \011%sx", a_2.streak)
                                                                local v_4 = find
                                                                v_4.set(v_4, format)
                                                                val_6 = a_2.longest_streak
                                                                return
                                                            end
                                                        end)
                                                        client.delay_call(60, fn_40)
                                                    end
                                                    fn_40()
                                                    local n_4 = 0
                                                    local val_7 = nil
                                                    client.set_event_callback("player_hurt", function(a_2)
                                                        local local_player = tbl_13.local_player
                                                        local userid_to_entindex = client.userid_to_entindex(a_2.userid)
                                                        local userid_to_entindex_2 = client.userid_to_entindex(a_2.attacker)
                                                        if not (local_player == userid_to_entindex and local_player ~= userid_to_entindex_2) then
                                                            return
                                                        end
                                                        n_4 = globals.tickcount()
                                                    end)
                                                    client.set_event_callback("bullet_impact", function(a_2)
                                                        local tickcount = globals.tickcount()
                                                        if val_7 == tickcount then
                                                            return
                                                        end
                                                        local local_player = tbl_13.local_player
                                                        local userid_to_entindex = client.userid_to_entindex(a_2.userid)
                                                        if local_player and entity.is_alive(local_player) and userid_to_entindex and not entity.is_dormant(userid_to_entindex) and entity.is_enemy(userid_to_entindex) then
                                                            local v_4 = vector(client.eye_position())
                                                            local v_19 = vector(fn_16(userid_to_entindex))
                                                            if v_4 and v_19 then
                                                                local v_193 = vector(a_2.x, a_2.y, a_2.z)
                                                                local v_194 = fn_15(v_4, v_19, v_193)
                                                                local dist = v_194.dist(v_194, v_4)
                                                                if not (dist < 90) then
                                                                    return
                                                                end
                                                                client.delay_call(totime(1), function()
                                                                    if tickcount - n_4 == 0 then
                                                                        return
                                                                    end
                                                                    client.fire_event("close_shot", {impact = v_193, entity = userid_to_entindex, distance = dist})
                                                                end)
                                                                val_7 = globals.tickcount()
                                                                return
                                                            end
                                                            return
                                                        end
                                                    end)
                                                end
                                                do
                                                    local fn_41, tbl_17
                                                    fn_41 = function(...)
                                                        print(...)
                                                    end
                                                    tbl_17 = {}
                                                    _menu = {}
                                                    _depend = {}
                                                    _menu.preset_information = {}
                                                    tbl_7.header(tbl_9.other, "  \rPresets Settings", tbl_12.presets)
                                                    _menu.storage_list = {[1] = "Storage · Cloud", [2] = "Storage · Local"}
                                                    tmp_2 = _menu
                                                    tmp_3 = tbl_9.other
                                                    tmp_4 = tmp_3.combobox(tmp_3, "\npresets storage", _menu.storage_list)
                                                    tmp_2.storage = tmp_4.depend(tmp_4, tbl_12.presets)
                                                    tmp_2 = _depend
                                                    tmp_3 = {}
                                                    tmp_4 = {}
                                                    tmp_5 = _menu.storage_list[2]
                                                    tmp_4[1] = _menu.storage
                                                    tmp_4[2] = tmp_5
                                                    tmp_3["local"] = tmp_4
                                                    tmp_4 = {}
                                                    tmp_5 = _menu.storage_list[1]
                                                    tmp_4[1] = _menu.storage
                                                    tmp_4[2] = tmp_5
                                                    tmp_3.cloud = tmp_4
                                                    tmp_2.storage = tmp_3
                                                    _menu.filter_list = {[1] = "Filter · None", [2] = "Filter · My", [3] = "Filter · Liked"}
                                                    tmp_2 = _menu
                                                    tmp_3 = tbl_9.other
                                                    tmp_4 = tmp_3.combobox(tmp_3, "\npresets filter", _menu.filter_list)
                                                    tmp_2.filter = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage.cloud)
                                                    _menu.sort_list = {[1] = "Sort · Last Update", [2] = "Sort · Most Liked", [3] = "Sort · Most Loaded"}
                                                    tmp_2 = _menu
                                                    tmp_3 = tbl_9.other
                                                    tmp_4 = tmp_3.combobox(tmp_3, "\npresets sort", _menu.sort_list)
                                                    tmp_2.sort = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage.cloud)
                                                    do
                                                        local flag_3, flag_4
                                                        flag_3 = false
                                                        flag_4 = false
                                                        _menu.cloud_actions = {}
                                                        tmp_2 = _menu
                                                        tmp_3 = tbl_9.angles
                                                        tmp_4 = tmp_3.listbox(tmp_3, "\ncloud presets list", {[1] = "Loading..."})
                                                        tmp_2.cloud_presets = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage.cloud)
                                                        tmp_2 = _menu.cloud_actions
                                                        tmp_3 = tbl_9.angles
                                                        tmp_4 = tmp_3.button(tmp_3, "Load")
                                                        tmp_2.load = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage.cloud)
                                                        tmp_2 = _menu.cloud_actions
                                                        tmp_3 = tbl_9.angles
                                                        tmp_4 = tmp_3.button(tmp_3, "Load Anti-Aim's")
                                                        tmp_2.load_antiaims = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage.cloud)
                                                        tmp_2 = tbl_9.angles
                                                        _menu.cloud_actions.like_callback = tmp_2.checkbox(tmp_2, "Like Callback")
                                                        tmp_2 = _menu.cloud_actions.like_callback
                                                        tmp_2.set_visible(tmp_2, false)
                                                        tmp_2 = _menu.cloud_actions
                                                        tmp_3 = tbl_9.angles
                                                        tmp_4 = tmp_3.button(tmp_3, "Like")
                                                        tmp_2.like = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage.cloud, {
                                                            [1] = _menu.cloud_actions.like_callback,
                                                            [2] = function()
                                                                return not flag_3
                                                            end,
                                                        })
                                                        tmp_2 = _menu.cloud_actions
                                                        tmp_3 = tbl_9.angles
                                                        tmp_4 = tmp_3.button(tmp_3, "Liked")
                                                        tmp_2.liked = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage.cloud, {
                                                            [1] = _menu.cloud_actions.like_callback,
                                                            [2] = function()
                                                                return flag_3
                                                            end,
                                                        })
                                                        tmp_2 = _menu.cloud_actions
                                                        tmp_3 = tbl_9.angles
                                                        tmp_4 = tmp_3.button(tmp_3, "Save")
                                                        tmp_2.save = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage.cloud)
                                                        tmp_2 = _menu.cloud_actions
                                                        tmp_3 = tbl_9.angles
                                                        tmp_4 = tmp_3.button(tmp_3, "Delete")
                                                        tmp_2.delete = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage.cloud)
                                                        _menu.local_actions = {}
                                                        tmp_2 = _menu
                                                        tmp_3 = tbl_9.angles
                                                        tmp_4 = tmp_3.listbox(tmp_3, "\nlocal presets list", {[1] = "Loading..."})
                                                        tmp_2.local_presets = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage["local"])
                                                        tmp_2 = _menu.local_actions
                                                        tmp_3 = tbl_9.angles
                                                        tmp_4 = tmp_3.button(tmp_3, "Load")
                                                        tmp_2.load = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage["local"])
                                                        tmp_2 = _menu.local_actions
                                                        tmp_3 = tbl_9.angles
                                                        tmp_4 = tmp_3.button(tmp_3, "Load Anti-Aim's")
                                                        tmp_2.load_antiaims = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage["local"])
                                                        tmp_2 = _menu.local_actions
                                                        tmp_3 = tbl_9.angles
                                                        tmp_4 = tmp_3.button(tmp_3, "Export")
                                                        tmp_2.copy = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage["local"])
                                                        tmp_2 = _menu.local_actions
                                                        tmp_3 = tbl_9.angles
                                                        tmp_4 = tmp_3.button(tmp_3, "Save")
                                                        tmp_2.save = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage["local"])
                                                        tmp_2 = _menu.local_actions
                                                        tmp_3 = tbl_9.angles
                                                        tmp_4 = tmp_3.button(tmp_3, "Delete")
                                                        tmp_2.delete = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage["local"])
                                                        tbl_7.space(tbl_9.other, tbl_12.presets)
                                                        tbl_7.header(tbl_9.other, "  \rCreate Preset", tbl_12.presets, _depend.storage["local"])
                                                        tmp_2 = _menu.local_actions
                                                        tmp_3 = tbl_9.other
                                                        tmp_4 = tmp_3.textbox(tmp_3, "\npreset name")
                                                        tmp_2.name = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage["local"])
                                                        tmp_2 = _menu.local_actions
                                                        tmp_3 = tbl_9.other
                                                        tmp_4 = tmp_3.button(tmp_3, "Create")
                                                        tmp_2.create = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage["local"])
                                                        do
                                                            local fn_42
                                                            tmp_2 = _menu.local_actions
                                                            tmp_3 = tbl_9.other
                                                            tmp_4 = tmp_3.button(tmp_3, "Import")
                                                            tmp_2.import = tmp_4.depend(tmp_4, tbl_12.presets, _depend.storage["local"])
                                                            tbl_7.header(tbl_9.other, "  \rActions", tbl_12.presets, _depend.storage.cloud)
                                                            tmp_2 = tbl_9.other
                                                            _menu.upload_callback = tmp_2.checkbox(tmp_2, "Upload Callback")
                                                            tmp_2 = _menu.upload_callback
                                                            tmp_2.set_visible(tmp_2, false)
                                                            tmp_2 = function()
                                                                return flag_4
                                                            end
                                                            tmp_3 = _menu
                                                            tmp_4 = tbl_9.other
                                                            tmp_5 = tmp_4.button(tmp_4, "Upload")
                                                            tmp_3.upload = tmp_5.depend(tmp_5, tbl_12.presets, _depend.storage.cloud, {
                                                                [1] = _menu.upload_callback,
                                                                [2] = function()
                                                                    return not flag_4
                                                                end,
                                                            })
                                                            tmp_3 = _menu
                                                            tmp_4 = tbl_9.other
                                                            tmp_5 = tmp_4.label(tmp_4, "\rName  \007808080FFoptional")
                                                            tmp_3.upload_name_label = tmp_5.depend(tmp_5, tbl_12.presets, _depend.storage.cloud, {[1] = _menu.upload_callback, [2] = tmp_2})
                                                            tmp_3 = _menu
                                                            tmp_4 = tbl_9.other
                                                            tmp_5 = tmp_4.textbox(tmp_4, "\nupload preset name")
                                                            tmp_3.upload_name = tmp_5.depend(tmp_5, tbl_12.presets, _depend.storage.cloud, {[1] = _menu.upload_callback, [2] = tmp_2})
                                                            tmp_3 = _menu
                                                            tmp_4 = tbl_9.other
                                                            tmp_5 = tmp_4.label(tmp_4, "\rDescription  \007808080FFoptional")
                                                            tmp_3.upload_description_label = tmp_5.depend(tmp_5, tbl_12.presets, _depend.storage.cloud, {[1] = _menu.upload_callback, [2] = tmp_2})
                                                            tmp_3 = _menu
                                                            tmp_4 = tbl_9.other
                                                            tmp_5 = tmp_4.textbox(tmp_4, "\nupload preset description")
                                                            tmp_3.upload_description = tmp_5.depend(tmp_5, tbl_12.presets, _depend.storage.cloud, {[1] = _menu.upload_callback, [2] = tmp_2})
                                                            tmp_3 = _menu
                                                            tmp_4 = tbl_9.other
                                                            tmp_5 = tmp_4.button(tmp_4, "Upload")
                                                            tmp_3.upload_final = tmp_5.depend(tmp_5, tbl_12.presets, _depend.storage.cloud, {[1] = _menu.upload_callback, [2] = tmp_2})
                                                            tmp_3 = _menu
                                                            tmp_4 = tbl_9.other
                                                            tmp_5 = tmp_4.button(tmp_4, "Cancel")
                                                            tmp_3.upload_cancel = tmp_5.depend(tmp_5, tbl_12.presets, _depend.storage.cloud, {[1] = _menu.upload_callback, [2] = tmp_2})
                                                            fn_42 = function(a_2)
                                                                flag_4 = a_2
                                                                local upload_callback = _menu.upload_callback
                                                                upload_callback.set(upload_callback, not _menu.upload_callback.value)
                                                            end
                                                            tmp_2 = _menu.upload
                                                            tmp_2.set_callback(tmp_2, function()
                                                                fn_42(true)
                                                            end)
                                                            tmp_2 = _menu.upload_cancel
                                                            tmp_2.set_callback(tmp_2, function()
                                                                fn_42(false)
                                                            end)
                                                            do
                                                                local tbl_18, fn_43
                                                                do
                                                                    tbl_18 = {}
                                                                    local tbl_19 = {}
                                                                    tmp_2 = tbl_9.fakelag
                                                                    local checkbox = tmp_2.checkbox(tmp_2, "preset information callback")
                                                                    tmp_2 = checkbox
                                                                    tmp_2.set_visible(tmp_2, false)
                                                                    tbl_18.new = function(a_2, b, c)
                                                                        tbl_19[a_2] = {format_text = b, value = value}
                                                                        local function fn_162()
                                                                            local v_4 = tbl_19[a_2]
                                                                            if not v_4 then
                                                                                return v_4
                                                                            end
                                                                            v_4 = tbl_19[a_2].value ~= nil
                                                                            return v_4
                                                                        end
                                                                        local tbl_2 = {}
                                                                        local tbl_11 = {[1] = _menu.storage, [2] = fn_162}
                                                                        local tbl_112 = {[1] = _menu.cloud_presets, [2] = fn_162}
                                                                        local tbl_113 = {[1] = _menu.local_presets, [2] = fn_162}
                                                                        tbl_2[1] = tbl_12.presets
                                                                        tbl_2[2] = tbl_11
                                                                        tbl_2[3] = tbl_112
                                                                        tbl_2[4] = tbl_113
                                                                        tbl_2[5] = {[1] = checkbox, [2] = fn_162}
                                                                        local preset_information = _menu.preset_information
                                                                        local fakelag = tbl_9.fakelag
                                                                        local label = fakelag.label(fakelag, string.format(b, ""))
                                                                        preset_information[a_2] = label.depend(label, unpack(tbl_2))
                                                                        if c then
                                                                            return
                                                                        end
                                                                        tbl_7.separator(tbl_9.fakelag, unpack(tbl_2))
                                                                    end
                                                                    tbl_18.update = function(a_2, b)
                                                                        tbl_19[a_2].value = b
                                                                        local v_4 = _menu.preset_information[a_2]
                                                                        v_4.set(v_4, string.format(tbl_19[a_2].format_text, b))
                                                                        local v_19 = checkbox
                                                                        v_19.set(v_19, not checkbox:get())
                                                                    end
                                                                    tbl_18.new("likes", " \011❤︎  \rLikes: \011%s")
                                                                    tbl_18.new("loads", "\011  \rLoads: \011%s")
                                                                    tbl_18.new("author", "\011  \rAuthor: \011%s")
                                                                    tbl_18.new("script", "\011  \rBuild: \011%s")
                                                                    tbl_18.new("relevance", "\011  \rRelevance: \011%s")
                                                                    tbl_18.new("last_update", "\011  \rLast Update: \011%s")
                                                                    tbl_18.new("description", "\011  \rDescription: \011%s", true)
                                                                    tbl_18.new("description_long", "\011%s", true)
                                                                    fn_43 = function()
                                                                        return _menu.storage:get() == _menu.storage_list[1]
                                                                    end
                                                                    local function fn_44()
                                                                        return _menu.storage:get() == _menu.storage_list[2]
                                                                    end
                                                                    local tbl_20 = {}
                                                                    local tbl_21 = {}
                                                                    local function fn_45()
                                                                        local cloud_presets = _menu.cloud_presets
                                                                        local get = cloud_presets.get(cloud_presets)
                                                                        if get then
                                                                            return tbl_21[get + 1], get + 1
                                                                        end
                                                                    end
                                                                    local function fn_46()
                                                                        local cond_16 = fn_45() or {}
                                                                        tbl_18.update("likes", cond_16.likes)
                                                                        tbl_18.update("loads", cond_16.loads)
                                                                        local update = tbl_18.update
                                                                        local str = "author"
                                                                        local cond_17 = cond_16.username or ""
                                                                        update(str, cond_17)
                                                                        local cond_18 = type(cond_16.description) == "string" and #cond_16.description > 0 and cond_16.description or nil
                                                                        local v_4 = cond_18
                                                                        local val_26 = nil
                                                                        if cond_18 and 25 < #cond_18 then
                                                                            local n_36 = 25
                                                                            local v_19 = cond_18
                                                                            local sub_2 = v_19.sub(v_19, 1, 26)
                                                                            local match = sub_2.match(sub_2, ".*() ")
                                                                            if match and 1 < match then
                                                                                n_36 = match - 1
                                                                            end
                                                                            local v_193 = cond_18
                                                                            v_4 = v_193.sub(v_193, 1, n_36)
                                                                            local v_194 = cond_18
                                                                            local sub_3 = v_194.sub(v_194, n_36 + 1)
                                                                            val_26 = sub_3.gsub(sub_3, "^%s+", "")
                                                                        end
                                                                        tbl_18.update("description", v_4)
                                                                        tbl_18.update("description_long", val_26)
                                                                        local update_2 = tbl_18.update
                                                                        local str_2 = "script"
                                                                        local cond_19 = cond_16.script_build or ""
                                                                        update_2(str_2, cond_19)
                                                                        local update_3 = tbl_18.update
                                                                        local str_3 = "last_update"
                                                                        local cond_20 = cond_16.last_updated_at and fn_27(client.unix_time() - cond_16.last_updated_at) or ""
                                                                        update_3(str_3, cond_20)
                                                                        local update_4 = tbl_18.update
                                                                        local str_4 = "relevance"
                                                                        local cond_21 = cond_16.script_version ~= nil and (cond_16.script_version == "2" and "\011Updated " or "\007CA402BFFOutdated ") or ""
                                                                        update_4(str_4, cond_21)
                                                                    end
                                                                    tmp_2 = _menu.cloud_presets
                                                                    tmp_2.set_callback(tmp_2, fn_46, true)
                                                                    local function fn_47()
                                                                        local v_4 = fn_45()
                                                                        local cond_16 = v_4 and v_4.liked
                                                                        local cond_17 = v_4 and v_4.username == cond
                                                                        local load = _menu.cloud_actions.load
                                                                        load.set_enabled(load, v_4 ~= nil)
                                                                        local load_antiaims = _menu.cloud_actions.load_antiaims
                                                                        load_antiaims.set_enabled(load_antiaims, v_4 ~= nil)
                                                                        local save = _menu.cloud_actions.save
                                                                        local set_enabled = save.set_enabled
                                                                        local cond_18 = v_4 ~= nil and cond_17
                                                                        set_enabled(save, cond_18)
                                                                        local delete = _menu.cloud_actions.delete
                                                                        local set_enabled_2 = delete.set_enabled
                                                                        local cond_19 = v_4 ~= nil and cond_17
                                                                        set_enabled_2(delete, cond_19)
                                                                        local like = _menu.cloud_actions.like
                                                                        local set_enabled_3 = like.set_enabled
                                                                        local cond_20 = v_4 ~= nil and not cond_16
                                                                        set_enabled_3(like, cond_20)
                                                                        local liked = _menu.cloud_actions.liked
                                                                        local set_enabled_4 = liked.set_enabled
                                                                        local cond_21 = v_4 ~= nil and cond_16
                                                                        set_enabled_4(liked, cond_21)
                                                                        flag_3 = cond_16
                                                                        local like_callback = _menu.cloud_actions.like_callback
                                                                        like_callback.set(like_callback, not _menu.cloud_actions.like_callback.value)
                                                                    end
                                                                    tmp_2 = _menu.cloud_presets
                                                                    tmp_2.set_callback(tmp_2, fn_47, true)
                                                                    local function fn_48(a_2)
                                                                        if type(a_2.name) == "string" and 0 < #a_2.name then
                                                                            return string.format("%s · %s", a_2.name, a_2.username)
                                                                        end
                                                                        return a_2.username
                                                                    end
                                                                    local function fn_49()
                                                                        local tbl_2 = {}
                                                                        for _, v_4 in ipairs(tbl_21) do
                                                                            tbl_2[#tbl_2 + 1] = fn_48(v_4)
                                                                        end
                                                                        local cloud_presets = _menu.cloud_presets
                                                                        local update = cloud_presets.update
                                                                        local cond_16 = #tbl_2 > 0 and tbl_2 or {[1] = "There is no presets yet :("}
                                                                        update(cloud_presets, cond_16)
                                                                    end
                                                                    local function fn_50(a_2)
                                                                        local cond_16 = a_2 or {}
                                                                        tbl_21 = cond_16
                                                                        fn_49()
                                                                        fn_47()
                                                                        fn_46()
                                                                    end
                                                                    local function fn_51(a_2)
                                                                        local v_4 = a_2
                                                                        local filter_list = _menu.filter_list
                                                                        local filter = _menu.filter
                                                                        local get = filter.get(filter)
                                                                        if get ~= filter_list[1] then
                                                                            local tbl_2 = {}
                                                                            for _, v_19 in ipairs(v_4) do
                                                                                if get == filter_list[2] and v_19.username == cond then
                                                                                    tbl_2[#tbl_2 + 1] = v_19
                                                                                end
                                                                                if get == filter_list[3] and v_19.liked then
                                                                                    tbl_2[#tbl_2 + 1] = v_19
                                                                                end
                                                                            end
                                                                            v_4 = tbl_2
                                                                        end
                                                                        local sort_list = _menu.sort_list
                                                                        local sort = _menu.sort
                                                                        local get_2 = sort.get(sort)
                                                                        if get_2 == sort_list[1] then
                                                                            table.sort(v_4, function(a_3, b)
                                                                                return a_3.last_updated_at > b.last_updated_at
                                                                            end)
                                                                        end
                                                                        if get_2 == sort_list[2] then
                                                                            table.sort(v_4, function(a_3, b)
                                                                                return a_3.likes > b.likes
                                                                            end)
                                                                        end
                                                                        if get_2 ~= sort_list[3] then
                                                                            return v_4
                                                                        end
                                                                        table.sort(v_4, function(a_3, b)
                                                                            return a_3.loads > b.loads
                                                                        end)
                                                                        return v_4
                                                                    end
                                                                    tmp_2 = function()
                                                                        fn_50(fn_51(tbl_20))
                                                                    end
                                                                    tmp_3 = _menu.sort
                                                                    tmp_3.set_callback(tmp_3, tmp_2)
                                                                    tmp_3 = _menu.filter
                                                                    tmp_3.set_callback(tmp_3, tmp_2)
                                                                    local function fn_52()
                                                                        if fn_44() then
                                                                            return
                                                                        end
                                                                        fn_7("/presets/gamesense/get", fn_6({}), function(a_2)
                                                                            if a_2 then
                                                                                tbl_20 = a_2
                                                                                fn_50(fn_51(a_2))
                                                                                return
                                                                            end
                                                                            tbl_4.click_error()
                                                                        end)
                                                                    end
                                                                    tmp_2 = _menu.storage
                                                                    tmp_2.set_callback(tmp_2, fn_52, true)
                                                                    local function fn_53(a_2)
                                                                        local v_4 = fn_45()
                                                                        if v_4 then
                                                                            fn_7("/presets/gamesense/load", fn_6({preset_id = v_4.preset_id}), function(a_3)
                                                                                if a_3 and a_3.data then
                                                                                    fn_52()
                                                                                    if pcall(function()
                                                                                        local package = tbl_17.package
                                                                                        local load = package.load
                                                                                        local parse = json.parse(a_3.data)
                                                                                        local cond_18 = a_2 and "antiaim"
                                                                                        if cond_18 then
                                                                                            return load(package, parse, cond_18)
                                                                                        end
                                                                                        cond_18 = nil
                                                                                        return load(package, parse, cond_18)
                                                                                    end) then
                                                                                        tbl_4.click()
                                                                                        local v_19 = fn_41
                                                                                        local cond_16 = a_2 and "Anti-aim's successfully loaded from preset." or "Preset successfully loaded."
                                                                                        v_19(cond_16)
                                                                                    else
                                                                                        tbl_4.click_error()
                                                                                        local v_193 = fn_41
                                                                                        local cond_17 = a_2 and "Failed to load anti-aim's from preset." or "Failed to load preset."
                                                                                        v_193(cond_17)
                                                                                    end
                                                                                    return
                                                                                end
                                                                            end)
                                                                            return
                                                                        end
                                                                        return error("Preset not found.")
                                                                    end
                                                                    tmp_2 = _menu.cloud_actions.load
                                                                    tmp_2.set_callback(tmp_2, function()
                                                                        fn_53()
                                                                    end)
                                                                    tmp_2 = _menu.cloud_actions.load_antiaims
                                                                    tmp_2.set_callback(tmp_2, function()
                                                                        fn_53(true)
                                                                    end)
                                                                    local function fn_54()
                                                                        local _, pcall_2 = pcall(function()
                                                                            return json.stringify(tbl_17.package:save())
                                                                        end)
                                                                        return pcall_2
                                                                    end
                                                                    tmp_2 = _menu.upload_final
                                                                    tmp_2.set_callback(tmp_2, function()
                                                                        local tbl_2 = {data = fn_54()}
                                                                        local upload_name = _menu.upload_name
                                                                        local get = upload_name.get(upload_name)
                                                                        local upload_description = _menu.upload_description
                                                                        local get_2 = upload_description.get(upload_description)
                                                                        if 0 < #get then
                                                                            local v_4 = get
                                                                            tbl_2.name = v_4.sub(v_4, 1, 24)
                                                                        end
                                                                        if 0 < #get_2 then
                                                                            local v_19 = get_2
                                                                            tbl_2.description = v_19.sub(v_19, 1, 128)
                                                                        end
                                                                        fn_7("/presets/gamesense/create", fn_6(tbl_2), function(a_2)
                                                                            if a_2 and a_2.message then
                                                                                if a_2.status then
                                                                                    local upload_name_2 = _menu.upload_name
                                                                                    upload_name_2.set(upload_name_2, "")
                                                                                    local upload_description_2 = _menu.upload_description
                                                                                    upload_description_2.set(upload_description_2, "")
                                                                                    fn_42(false)
                                                                                    fn_52()
                                                                                    tbl_4.click()
                                                                                else
                                                                                    tbl_4.click_error()
                                                                                end
                                                                                fn_41(tostring(a_2.message))
                                                                                return
                                                                            end
                                                                        end)
                                                                    end)
                                                                    tmp_2 = _menu.cloud_actions.delete
                                                                    tmp_2.set_callback(tmp_2, function()
                                                                        local v_4 = fn_45()
                                                                        if v_4 then
                                                                            fn_7("/presets/gamesense/delete", fn_6({preset_id = v_4.preset_id}), function(a_2)
                                                                                if a_2 and a_2.message then
                                                                                    tbl_4.click()
                                                                                    fn_52()
                                                                                    fn_41(tostring(a_2.message))
                                                                                    return
                                                                                end
                                                                            end)
                                                                            return
                                                                        end
                                                                        return error("Preset not found.")
                                                                    end)
                                                                    tmp_2 = _menu.cloud_actions.save
                                                                    tmp_2.set_callback(tmp_2, function()
                                                                        local v_4 = fn_45()
                                                                        if v_4 then
                                                                            fn_7("/presets/gamesense/update", fn_6({preset_id = v_4.preset_id, data = fn_54()}), function(a_2)
                                                                                if a_2 and a_2.message then
                                                                                    tbl_4.click()
                                                                                    fn_52()
                                                                                    fn_41(tostring(a_2.message))
                                                                                    return
                                                                                end
                                                                            end)
                                                                            return
                                                                        end
                                                                        return error("Preset not found.")
                                                                    end)
                                                                    tmp_2 = function()
                                                                        local v_4 = fn_45()
                                                                        if v_4 then
                                                                            fn_7("/presets/gamesense/like", fn_6({preset_id = v_4.preset_id}), function(a_2)
                                                                                if a_2 and a_2.message then
                                                                                    tbl_4.click()
                                                                                    fn_52()
                                                                                    fn_41(tostring(a_2.message))
                                                                                    return
                                                                                end
                                                                            end)
                                                                            return
                                                                        end
                                                                    end
                                                                    tmp_3 = _menu.cloud_actions.like
                                                                    tmp_3.set_callback(tmp_3, tmp_2)
                                                                    tmp_3 = _menu.cloud_actions.liked
                                                                    tmp_3.set_callback(tmp_3, tmp_2)
                                                                end
                                                                do
                                                                    local tbl_22 = {}
                                                                    local function fn_55()
                                                                        local _, pcall_2 = pcall(function()
                                                                            local readfile_2 = readfile("evalate/presets.json")
                                                                            if readfile_2 then
                                                                                local parse = json.parse(readfile_2)
                                                                                if parse then
                                                                                    return parse
                                                                                end
                                                                                return
                                                                            end
                                                                        end)
                                                                        local v_4 = pcall_2
                                                                        if v_4 then
                                                                            return v_4
                                                                        end
                                                                        v_4 = {}
                                                                        return v_4
                                                                    end
                                                                    local function fn_56(a_2)
                                                                        writefile("evalate/presets.json", json.stringify(a_2))
                                                                    end
                                                                    local function fn_57()
                                                                        local local_presets = _menu.local_presets
                                                                        local get = local_presets.get(local_presets)
                                                                        if get then
                                                                            return tbl_22[get + 1], get + 1
                                                                        end
                                                                    end
                                                                    local function fn_58()
                                                                        local v_4 = fn_57()
                                                                        local copy_2 = _menu.local_actions.copy
                                                                        copy_2.set_enabled(copy_2, v_4 ~= nil)
                                                                        local load = _menu.local_actions.load
                                                                        load.set_enabled(load, v_4 ~= nil)
                                                                        local load_antiaims = _menu.local_actions.load_antiaims
                                                                        load_antiaims.set_enabled(load_antiaims, v_4 ~= nil)
                                                                        local save = _menu.local_actions.save
                                                                        save.set_enabled(save, v_4 ~= nil)
                                                                        local delete = _menu.local_actions.delete
                                                                        delete.set_enabled(delete, v_4 ~= nil)
                                                                    end
                                                                    tmp_2 = _menu.local_presets
                                                                    tmp_2.set_callback(tmp_2, fn_58)
                                                                    local function fn_59()
                                                                        local cond_16 = fn_57() or {}
                                                                        tbl_18.update("likes")
                                                                        tbl_18.update("loads")
                                                                        local update = tbl_18.update
                                                                        local str = "author"
                                                                        local cond_17 = cond_16.username or ""
                                                                        update(str, cond_17)
                                                                        tbl_18.update("description")
                                                                        tbl_18.update("description_long")
                                                                        local update_2 = tbl_18.update
                                                                        local str_2 = "script"
                                                                        local cond_18 = cond_16.script_build or ""
                                                                        update_2(str_2, cond_18)
                                                                        local update_3 = tbl_18.update
                                                                        local str_3 = "last_update"
                                                                        local cond_19 = cond_16.last_updated_at and fn_27(client.unix_time() - cond_16.last_updated_at) or ""
                                                                        update_3(str_3, cond_19)
                                                                        local update_4 = tbl_18.update
                                                                        local str_4 = "relevance"
                                                                        local cond_20 = cond_16.script_version ~= nil and (cond_16.script_version == "2" and "\011Updated " or "\007CA402BFFOutdated ") or ""
                                                                        update_4(str_4, cond_20)
                                                                    end
                                                                    tmp_2 = _menu.local_presets
                                                                    tmp_2.set_callback(tmp_2, fn_59, true)
                                                                    local function fn_60()
                                                                        local tbl_2 = {}
                                                                        for _, v_4 in ipairs(tbl_22) do
                                                                            tbl_2[#tbl_2 + 1] = v_4.name
                                                                        end
                                                                        local local_presets = _menu.local_presets
                                                                        local update = local_presets.update
                                                                        local cond_16 = #tbl_2 > 0 and tbl_2 or {[1] = "Create your first preset!"}
                                                                        update(local_presets, cond_16)
                                                                    end
                                                                    local function fn_61(a_2)
                                                                        local cond_16 = a_2 or {}
                                                                        tbl_22 = cond_16
                                                                        fn_60()
                                                                        fn_58()
                                                                        fn_59()
                                                                    end
                                                                    tmp_2 = _menu.storage
                                                                    tmp_2.set_callback(tmp_2, function()
                                                                        if fn_43() then
                                                                            return
                                                                        end
                                                                        fn_61(fn_55())
                                                                    end, true)
                                                                    tmp_2 = _menu.local_actions.create
                                                                    tmp_2.set_callback(tmp_2, function()
                                                                        if pcall(function()
                                                                            local v_4 = fn_55()
                                                                            local name = _menu.local_actions.name
                                                                            local get = name.get(name)
                                                                            local cond_16 = #get > 0 and get or string.format("Preset %s", #v_4 + 1)
                                                                            local tbl_2 = {name = cond_16}
                                                                            local package = tbl_17.package
                                                                            tbl_2.data = package.save(package)
                                                                            tbl_2.last_updated_at = client.unix_time()
                                                                            tbl_2.username = cond
                                                                            tbl_2.script_build = cond_2
                                                                            tbl_2.script_version = "2"
                                                                            table.insert(v_4, 1, tbl_2)
                                                                            fn_56(v_4)
                                                                            fn_61(fn_55())
                                                                            local name_2 = _menu.local_actions.name
                                                                            name_2.set(name_2, "")
                                                                        end) then
                                                                            tbl_4.click()
                                                                            fn_41("Preset successfully created.")
                                                                        else
                                                                            tbl_4.click_error()
                                                                            fn_41("Failed to create preset.")
                                                                        end
                                                                    end)
                                                                    tmp_2 = _menu.local_actions.delete
                                                                    tmp_2.set_callback(tmp_2, function()
                                                                        if pcall(function()
                                                                            local _, ret_2 = fn_57()
                                                                            table.remove(tbl_22, ret_2)
                                                                            fn_56(tbl_22)
                                                                            fn_61(fn_55())
                                                                        end) then
                                                                            tbl_4.click()
                                                                            fn_41("Preset successfully deleted.")
                                                                        else
                                                                            tbl_4.click_error()
                                                                            fn_41("Failed to delete preset.")
                                                                        end
                                                                    end)
                                                                    tmp_2 = _menu.local_actions.save
                                                                    tmp_2.set_callback(tmp_2, function()
                                                                        local _, ret_2 = fn_57()
                                                                        if tbl_22[ret_2] then
                                                                            if pcall(function()
                                                                                tbl_22[ret_2].script_build = cond_2
                                                                                tbl_22[ret_2].script_version = "2"
                                                                                local package = tbl_17.package
                                                                                tbl_22[ret_2].data = package.save(package)
                                                                                tbl_22[ret_2].last_updated_at = client.unix_time()
                                                                                fn_56(tbl_22)
                                                                                fn_61(tbl_22)
                                                                            end) then
                                                                                tbl_4.click()
                                                                                fn_41("Preset successfully saved.")
                                                                            else
                                                                                tbl_4.click_error()
                                                                                fn_41("Failed to save preset.")
                                                                            end
                                                                            return
                                                                        end
                                                                        return error("Preset not found.")
                                                                    end)
                                                                    tmp_2 = _menu.local_actions.load
                                                                    tmp_2.set_callback(tmp_2, function()
                                                                        local v_4 = fn_57()
                                                                        if v_4 then
                                                                            if pcall(function()
                                                                                return tbl_17.package:load(v_4.data)
                                                                            end) then
                                                                                tbl_4.click()
                                                                                fn_41("Preset successfully loaded.")
                                                                            else
                                                                                tbl_4.click_error()
                                                                                fn_41("Failed to load preset.")
                                                                            end
                                                                            return
                                                                        end
                                                                        return error("Preset not found.")
                                                                    end)
                                                                    tmp_2 = _menu.local_actions.load_antiaims
                                                                    tmp_2.set_callback(tmp_2, function()
                                                                        local v_4 = fn_57()
                                                                        if v_4 then
                                                                            if pcall(function()
                                                                                return tbl_17.package:load(v_4.data, "antiaim")
                                                                            end) then
                                                                                tbl_4.click()
                                                                                fn_41("Anti-aim's from preset successfully loaded.")
                                                                            else
                                                                                tbl_4.click_error()
                                                                                fn_41("Failed to anti-aim's from preset.")
                                                                            end
                                                                            return
                                                                        end
                                                                        return print("Preset not found.")
                                                                    end)
                                                                    tmp_2 = _menu.local_actions.copy
                                                                    tmp_2.set_callback(tmp_2, function()
                                                                        local v_4 = fn_57()
                                                                        if v_4 then
                                                                            if pcall(function()
                                                                                cond_11.set(("evalate//gamesense>%s<"):format(cond_7.encode(cond_8.pack(v_4))))
                                                                            end) then
                                                                                tbl_4.click()
                                                                                fn_41("Preset successfully copied.")
                                                                            else
                                                                                tbl_4.click_error()
                                                                                fn_41("Failed to copy preset.")
                                                                            end
                                                                            return
                                                                        end
                                                                        return error("Preset not found.")
                                                                    end)
                                                                    tmp_2 = _menu.local_actions.import
                                                                    tmp_2.set_callback(tmp_2, function()
                                                                        if pcall(function()
                                                                            local unpack = cond_8.unpack(cond_7.decode(cond_11.get():match("evalate//gamesense>(.-)<")))
                                                                            local v_4 = fn_55()
                                                                            table.insert(v_4, 1, unpack)
                                                                            fn_56(v_4)
                                                                            fn_61(fn_55())
                                                                        end) then
                                                                            tbl_4.click()
                                                                            fn_41("Preset successfully imported.")
                                                                        else
                                                                            tbl_4.click_error()
                                                                            fn_41("Failed to import preset.")
                                                                        end
                                                                    end)
                                                                end
                                                            end
                                                        end
                                                    end
                                                    do
                                                        local val_8 = "evalate/statistics_" .. cond:gsub("[^%w_%-]", "_") .. ".json"
                                                        tmp_2 = function(a_2, b)
                                                            local pcall_2, pcall_2_2 = pcall(function()
                                                                local readfile_2 = readfile(a_2)
                                                                if readfile_2 then
                                                                    local parse = json.parse(readfile_2)
                                                                    if parse then
                                                                        if type(parse) ~= "table" then
                                                                            print(parse)
                                                                            return
                                                                        end
                                                                        local tbl_2 = {}
                                                                        for k_2, v_4 in pairs(parse) do
                                                                            if k_2 ~= "signature" then
                                                                                tbl_2[k_2] = v_4
                                                                            end
                                                                        end
                                                                        if fn_4(tbl_2, cond) == parse.signature then
                                                                            return tbl_2
                                                                        end
                                                                        if b then
                                                                            return
                                                                        end
                                                                        print("Seems like you have edited the statistics file. This is not allowed. Your statistics will be reset.")
                                                                        return
                                                                    end
                                                                    return
                                                                end
                                                            end)
                                                            if pcall_2 then
                                                                return pcall_2_2
                                                            end
                                                        end
                                                        local cond_15 = tmp_2(val_8) or tmp_2("evalate/statistics.json", true) or {}
                                                        if not cond_15.time or 72000000 < cond_15.time then
                                                            cond_15.time = 0
                                                        end
                                                        if not cond_15.kills then
                                                            cond_15.kills = 0
                                                        end
                                                        if not cond_15.deaths then
                                                            cond_15.deaths = 0
                                                        end
                                                        if not cond_15.suicides then
                                                            cond_15.suicides = 0
                                                        end
                                                        if not cond_15.headshots then
                                                            cond_15.headshots = 0
                                                        end
                                                        if not cond_15.shots_evaded then
                                                            cond_15.shots_evaded = 0
                                                        end
                                                        if not cond_15.ragebot_hits then
                                                            cond_15.ragebot_hits = 0
                                                        end
                                                        if not cond_15.ragebot_misses then
                                                            cond_15.ragebot_misses = 0
                                                        end
                                                        local unix_time = client.unix_time()
                                                        local unix_time_2 = client.unix_time()
                                                        local function fn_62()
                                                            return client.unix_time() - unix_time
                                                        end
                                                        local function fn_63()
                                                            return client.unix_time() - unix_time_2
                                                        end
                                                        local function fn_64()
                                                            local unix_time_3 = client.unix_time()
                                                            local val_26 = unix_time_3 - unix_time_2
                                                            if val_26 < 0 or 3600 < val_26 then
                                                                val_26 = 0
                                                            end
                                                            cond_15.time = cond_15.time + val_26
                                                            unix_time_2 = unix_time_3
                                                            cond_15.signature = nil
                                                            cond_15.signature = fn_4(cond_15, cond)
                                                            pcall(function()
                                                                local stringify = json.stringify(cond_15)
                                                                if json.parse(stringify) then
                                                                    writefile(val_8, stringify)
                                                                    return
                                                                end
                                                            end)
                                                        end
                                                        local fn_65
                                                        fn_65 = function()
                                                            fn_64()
                                                            client.delay_call(60, fn_65)
                                                        end
                                                        fn_65()
                                                        local flag_5 = false
                                                        local tbl_23 = {
                                                            time = "time",
                                                            kills = "kills",
                                                            deaths = "deaths",
                                                            suicides = "suicides",
                                                            headshots = "headshots",
                                                            shots_evaded = "misses",
                                                            ragebot_hits = "ragebot_hits",
                                                            ragebot_misses = "ragebot_misses",
                                                        }
                                                        local function fn_66()
                                                            if flag_5 then
                                                                fn_64()
                                                                local tbl_2 = {}
                                                                for k_2, v_4 in pairs(tbl_23) do
                                                                    tbl_2[v_4] = cond_15[k_2]
                                                                end
                                                                fn_7("/statistics/gamesense/update", fn_6(tbl_2), function() end)
                                                                return
                                                            end
                                                        end
                                                        local fn_67
                                                        fn_67 = function()
                                                            fn_66()
                                                            client.delay_call(300, fn_67)
                                                        end
                                                        local fn_68
                                                        fn_68 = function(a_2)
                                                            local v_4 = fn_6({})
                                                            cond_4.post(v_2 .. "/statistics/gamesense/get", {json = v_4, headers = tbl}, function(a_3, b)
                                                                local pcall_2, parse, cond_16, ret, ret_2, tonumber_2
                                                                pcall_2 = pcall
                                                                parse = json.parse
                                                                cond_16 = a_3 and b.body or ""
                                                                ret, ret_2 = pcall_2(parse, cond_16)
                                                                if a_3 and b.status == 200 and ret and type(ret_2) == "table" then
                                                                    for k_2, v_19 in pairs(tbl_23) do
                                                                        tonumber_2 = tonumber(ret_2[v_19])
                                                                        if k_2 == "time" and tonumber_2 and 72000000 < tonumber_2 then
                                                                            tonumber_2 = nil
                                                                        end
                                                                        if tonumber_2 and cond_15[k_2] < tonumber_2 then
                                                                            cond_15[k_2] = tonumber_2
                                                                        end
                                                                    end
                                                                    fn_64()
                                                                elseif not (a_3 and b.status == 404) then
                                                                    goto L30
                                                                end
                                                                flag_5 = true
                                                                fn_66()
                                                                do return end
                                                                ::L30::
                                                                if not (a_2 < 3) then
                                                                    return
                                                                end
                                                                client.delay_call(10 * a_2, function()
                                                                    fn_68(a_2 + 1)
                                                                end)
                                                            end)
                                                        end
                                                        fn_68(1)
                                                        client.delay_call(300, fn_67)
                                                        local function fn_69(a_2)
                                                            if a_2 < 60 then
                                                                local cond_16 = a_2 == 1 and " Second"
                                                                if cond_16 then
                                                                    return a_2 .. cond_16
                                                                end
                                                                cond_16 = " Seconds"
                                                                return a_2 .. cond_16
                                                            end
                                                            local floor = math.floor(a_2 / 60)
                                                            if floor < 60 then
                                                                local cond_17 = floor == 1 and " Minute"
                                                                if cond_17 then
                                                                    return floor .. cond_17
                                                                end
                                                                cond_17 = " Minutes"
                                                                return floor .. cond_17
                                                            end
                                                            return string.format("%.1f Hours", a_2 / 3600)
                                                        end
                                                        local tbl_24 = {}
                                                        tmp_2 = function(a_2)
                                                            local v_4 = a_2()
                                                            local angles = tbl_9.angles
                                                            local label = angles.label(angles, v_4)
                                                            local depend_8 = label.depend(label, tbl_12.overview)
                                                            table.insert(tbl_24, {old = v_4, element = depend_8, callback = a_2})
                                                        end
                                                        tmp_2(function()
                                                            return "\011  \rTotal time: \011" .. fn_69(cond_15.time + fn_63())
                                                        end)
                                                        tbl_7.separator(tbl_9.angles, tbl_12.overview)
                                                        tmp_2(function()
                                                            return "\011  \rThis session: \011" .. fn_69(fn_62())
                                                        end)
                                                        tbl_7.separator(tbl_9.angles, tbl_12.overview)
                                                        tmp_2(function()
                                                            local cond_16 = val_6 and val_6 .. "x"
                                                            if cond_16 then
                                                                return "\011  \rLongest streak: \011" .. cond_16
                                                            end
                                                            cond_16 = "Loading..."
                                                            return "\011  \rLongest streak: \011" .. cond_16
                                                        end)
                                                        tbl_7.space(tbl_9.angles, tbl_12.overview)
                                                        tbl_7.space(tbl_9.angles, tbl_12.overview)
                                                        tmp_2(function()
                                                            local cond_16 = cond_15.deaths > 0 and cond_15.kills / cond_15.deaths
                                                            if cond_16 then
                                                                return string.format("\011  \rK/D: \011%.2f", cond_16)
                                                            end
                                                            cond_16 = cond_15.kills
                                                            return string.format("\011  \rK/D: \011%.2f", cond_16)
                                                        end)
                                                        tbl_7.separator(tbl_9.angles, tbl_12.overview)
                                                        tmp_2(function()
                                                            return "\011  \rKills: \011" .. cond_15.kills
                                                        end)
                                                        tbl_7.separator(tbl_9.angles, tbl_12.overview)
                                                        tmp_2(function()
                                                            return "\011  \rDeaths: \011" .. cond_15.deaths
                                                        end)
                                                        tbl_7.separator(tbl_9.angles, tbl_12.overview)
                                                        tmp_2(function()
                                                            return "\011 \rSuicides: \011" .. cond_15.suicides
                                                        end)
                                                        tbl_7.separator(tbl_9.angles, tbl_12.overview)
                                                        tmp_2(function()
                                                            local val_26 = cond_15.headshots / cond_15.kills
                                                            local tostring_2 = tostring
                                                            local cond_16 = val_26 > 0 and math.floor(100 * val_26)
                                                            if cond_16 then
                                                                return "\011  \rHeadshots: \011" .. tostring_2(cond_16) .. "%"
                                                            end
                                                            cond_16 = 0
                                                            return "\011  \rHeadshots: \011" .. tostring_2(cond_16) .. "%"
                                                        end)
                                                        tbl_7.separator(tbl_9.angles, tbl_12.overview)
                                                        tmp_2(function()
                                                            return "\011  \rShots evaded: \011" .. cond_15.shots_evaded
                                                        end)
                                                        tbl_7.space(tbl_9.angles, tbl_12.overview)
                                                        tbl_7.space(tbl_9.angles, tbl_12.overview)
                                                        tmp_2(function()
                                                            return "\011  \rHits: \011" .. cond_15.ragebot_hits
                                                        end)
                                                        tbl_7.separator(tbl_9.angles, tbl_12.overview)
                                                        tmp_2(function()
                                                            return "\011  \rMisses: \011" .. cond_15.ragebot_misses
                                                        end)
                                                        tbl_7.separator(tbl_9.angles, tbl_12.overview)
                                                        tmp_2(function()
                                                            local val_26 = cond_15.ragebot_hits + cond_15.ragebot_misses
                                                            local cond_16 = val_26 > 0 and cond_15.ragebot_hits / val_26
                                                            if cond_16 then
                                                                return "\011  \rHitrate: \011" .. math.floor(100 * cond_16) .. "%"
                                                            end
                                                            cond_16 = 0
                                                            return "\011  \rHitrate: \011" .. math.floor(100 * cond_16) .. "%"
                                                        end)
                                                        client.set_event_callback("paint_ui", function()
                                                            if tbl_13.is_menu_open then
                                                                for _, v_4 in ipairs(tbl_24) do
                                                                    local callback = v_4.callback()
                                                                    if v_4.old ~= callback then
                                                                        local element = v_4.element
                                                                        element.set(element, callback)
                                                                        v_4.old = callback
                                                                    end
                                                                end
                                                            end
                                                        end)
                                                        client.set_event_callback("player_death", function(a_2)
                                                            local local_player = entity.get_local_player()
                                                            local userid_to_entindex = client.userid_to_entindex(a_2.userid)
                                                            local userid_to_entindex_2 = client.userid_to_entindex(a_2.attacker)
                                                            if userid_to_entindex_2 == local_player and userid_to_entindex ~= local_player and not fn_20(userid_to_entindex) then
                                                                cond_15.kills = cond_15.kills + 1
                                                                if a_2.headshot then
                                                                    cond_15.headshots = cond_15.headshots + 1
                                                                end
                                                            end
                                                            if userid_to_entindex ~= local_player then
                                                                return
                                                            end
                                                            cond_15.deaths = cond_15.deaths + 1
                                                            if userid_to_entindex_2 ~= local_player then
                                                                return
                                                            end
                                                            cond_15.suicides = cond_15.suicides + 1
                                                        end)
                                                        client.set_event_callback("close_shot", function(a_2)
                                                            if fn_20(a_2.entity) then
                                                                return
                                                            end
                                                            cond_15.shots_evaded = cond_15.shots_evaded + 1
                                                        end)
                                                        client.set_event_callback("aim_hit", function(a_2)
                                                            if fn_20(a_2.target) then
                                                                return
                                                            end
                                                            cond_15.ragebot_hits = cond_15.ragebot_hits + 1
                                                        end)
                                                        client.set_event_callback("aim_miss", function(a_2)
                                                            if fn_20(a_2.target) then
                                                                return
                                                            end
                                                            cond_15.ragebot_misses = cond_15.ragebot_misses + 1
                                                        end)
                                                        client.set_event_callback("shutdown", fn_66)
                                                        tmp_2 = tbl_9.angles
                                                        tmp_3 = tmp_2.checkbox(tmp_2, "Predict", 0)
                                                    end
                                                    do
                                                        local depend = tmp_3.depend(tmp_3, tbl_12.ragebot)
                                                        tmp_2 = tbl_9.angles
                                                        tmp_3 = tmp_2.label(tmp_2, "\012<hint>Use with low ping only")
                                                        tmp_3.depend(tmp_3, tbl_12.ragebot, depend)
                                                        tmp_2 = tbl_9.angles
                                                        tmp_3 = tmp_2.label(tmp_2, "\012<hint>You may miss more than usual")
                                                        tmp_3.depend(tmp_3, tbl_12.ragebot, depend)
                                                        tbl_7.new("predict", depend)
                                                        local cl_interpolate = cvar.cl_interpolate
                                                        local cl_interp_ratio = cvar.cl_interp_ratio
                                                        local cl_interp = cvar.cl_interp
                                                        local function fn_70()
                                                            local v_4 = cl_interpolate
                                                            v_4.set_int(v_4, 1)
                                                            local v_19 = cl_interp_ratio
                                                            v_19.set_int(v_19, 2)
                                                            local v_193 = cl_interp
                                                            v_193.set_float(v_193, 0.015625)
                                                        end
                                                        tmp_2 = function()
                                                            if depend.hotkey:get() then
                                                                local v_4 = cl_interpolate
                                                                v_4.set_int(v_4, 0)
                                                                local v_19 = cl_interp_ratio
                                                                v_19.set_int(v_19, 1)
                                                                local v_193 = cl_interp
                                                                v_193.set_float(v_193, 0.015625)
                                                            else
                                                                fn_70()
                                                            end
                                                        end
                                                        tmp_3 = function()
                                                            if not (depend.hotkey:get() and tbl_13.is_valid) then
                                                                return
                                                            end
                                                            renderer.indicator(205, 205, 205, 255, "PRED")
                                                        end
                                                        if cond_2 == tmp_1.BASE then
                                                            tbl_7.strict(depend)
                                                        else
                                                            defer(fn_70)
                                                            tmp_4 = depend
                                                            tmp_4.set_event(tmp_4, "paint", tmp_3)
                                                            tmp_5 = depend
                                                            tmp_5.set_event(tmp_5, "setup_command", tmp_2)
                                                            tmp_6 = depend
                                                            tmp_6.set_callback(tmp_6, function(a_2)
                                                                if a_2.value then
                                                                    return
                                                                end
                                                                fn_70()
                                                            end)
                                                        end
                                                        tmp_2 = tbl_9.angles
                                                        tmp_3 = tmp_2.checkbox(tmp_2, "Resolver")
                                                    end
                                                    do
                                                        local tmp_7, tmp_8
                                                        do
                                                            local depend_2 = tmp_3.depend(tmp_3, tbl_12.ragebot)
                                                            tbl_7.new("resolver", depend_2)
                                                            local tbl_25 = {}
                                                            local function fn_71(a_2)
                                                                if 0 < a_2 then
                                                                    return 1
                                                                end
                                                                if a_2 < 0 then
                                                                    return -1
                                                                end
                                                                return 0
                                                            end
                                                            local function fn_72(a_2)
                                                                tbl_25[a_2] = nil
                                                                plist.set(a_2, "Force body yaw", false)
                                                                plist.set(a_2, "Force body yaw value", 0)
                                                            end
                                                            local function fn_73()
                                                                tbl_25 = {}
                                                                for i_4 = 1, globals.maxplayers() do
                                                                    plist.set(i_4, "Force body yaw", false)
                                                                    plist.set(i_4, "Force body yaw value", 0)
                                                                end
                                                            end
                                                            local function fn_74(a_2, b)
                                                                local prop = entity.get_prop(a_2, "m_flSimulationTime")
                                                                if prop == nil then
                                                                    return nil
                                                                end
                                                                local prop_2 = entity.get_prop(a_2, "m_flPoseParameter", 11)
                                                                if prop_2 == nil then
                                                                    return nil
                                                                end
                                                                local _, prop_2_2 = entity.get_prop(a_2, "m_angEyeAngles")
                                                                if prop_2_2 == nil then
                                                                    return nil
                                                                end
                                                                local v_4 = fn_21(b)
                                                                if v_4 == nil then
                                                                    return nil
                                                                end
                                                                return {
                                                                    tick = toticks(prop),
                                                                    pose = prop_2 * 120 - 60,
                                                                    eye_yaw = prop_2_2,
                                                                    goal_feet_yaw = v_4.goal_feet_yaw,
                                                                    max_desync = fn_23(v_4),
                                                                }
                                                            end
                                                            tmp_2 = function()
                                                                client.update_player_list()
                                                                local players = entity.get_players(true)
                                                                for _, v_4 in ipairs(players) do
                                                                    if entity.is_alive(v_4) and not entity.is_dormant(v_4) and not fn_20(v_4) then
                                                                        local v_19 = vtable_bind_2(v_4)
                                                                        local cond_16 = v_19 ~= nil and fn_74(v_4, v_19) or nil
                                                                        if cond_16 ~= nil then
                                                                            local v_193 = tbl_25[v_4]
                                                                            if v_193 == nil then
                                                                                v_193 = {brute = 1}
                                                                                tbl_25[v_4] = v_193
                                                                            end
                                                                            if not (v_193.last ~= nil) or cond_16.tick ~= v_193.last.tick then
                                                                                v_193.prev = v_193.last
                                                                                v_193.last = cond_16
                                                                            end
                                                                            local v_194 = fn_71((fn_13(cond_16.goal_feet_yaw - cond_16.eye_yaw)))
                                                                            if v_194 == 0 then
                                                                                v_194 = v_193.brute
                                                                            end
                                                                            local cond_17 = v_193.prev and v_193.prev.pose or cond_16.pose
                                                                            local abs = math.abs(cond_17)
                                                                            if 0.55 <= cond_16.max_desync and 5 <= abs then
                                                                                local val_26 = abs * v_194 * v_193.brute
                                                                                plist.set(v_4, "Force body yaw", true)
                                                                                plist.set(v_4, "Force body yaw value", val_26)
                                                                                v_193.forced = val_26
                                                                            elseif v_193.forced == nil then
                                                                                plist.set(v_4, "Force body yaw", false)
                                                                            else
                                                                                plist.set(v_4, "Force body yaw", true)
                                                                                plist.set(v_4, "Force body yaw value", v_193.forced)
                                                                            end
                                                                        end
                                                                    elseif tbl_25[v_4] ~= nil then
                                                                        fn_72(v_4)
                                                                    end
                                                                end
                                                            end
                                                            tmp_3 = function(a_2)
                                                                if a_2 ~= nil and a_2.target ~= nil then
                                                                    local reason = a_2.reason
                                                                    if reason ~= nil and reason ~= "resolver" and reason ~= "?" then
                                                                        return
                                                                    end
                                                                    local v_4 = tbl_25[a_2.target]
                                                                    if v_4 == nil then
                                                                        return
                                                                    end
                                                                    v_4.brute = -v_4.brute
                                                                    v_4.forced = nil
                                                                    return
                                                                end
                                                            end
                                                            tmp_4 = function(a_2)
                                                                local userid_to_entindex = client.userid_to_entindex(a_2.userid)
                                                                if not (userid_to_entindex and 0 < userid_to_entindex) then
                                                                    return
                                                                end
                                                                fn_72(userid_to_entindex)
                                                            end
                                                            if cond_2 == tmp_1.BASE then
                                                                tbl_7.strict(depend_2)
                                                            else
                                                                defer(fn_73)
                                                                tmp_5 = depend_2
                                                                tmp_5.set_event(tmp_5, "net_update_end", tmp_2)
                                                                tmp_6 = depend_2
                                                                tmp_6.set_event(tmp_6, "aim_miss", tmp_3)
                                                                tmp_7 = depend_2
                                                                tmp_7.set_event(tmp_7, "player_death", tmp_4)
                                                                tmp_8 = depend_2
                                                                tmp_8.set_event(tmp_8, "round_start", fn_73)
                                                                local v_195 = depend_2
                                                                v_195.set_event(v_195, "level_init", fn_73)
                                                                local v_196 = depend_2
                                                                v_196.set_callback(v_196, function(a_2)
                                                                    if a_2.value then
                                                                        return
                                                                    end
                                                                    fn_73()
                                                                end)
                                                                client.register_esp_flag("RS", 250, 80, 80, function(a_2)
                                                                    local value = depend_2.value
                                                                    if not value then
                                                                        return value, string.upper(plist.get(a_2, "Force body yaw value"))
                                                                    end
                                                                    value = plist.get(a_2, "Force body yaw")
                                                                    return value, string.upper(plist.get(a_2, "Force body yaw value"))
                                                                end)
                                                            end
                                                            tmp_2 = tbl_9.angles
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Unsafe Charge")
                                                            tmp_2 = tmp_3.depend(tmp_3, tbl_12.ragebot)
                                                            tbl_7.new("unsafe_charge", tmp_2)
                                                            local function fn_75()
                                                                if tbl_13.threat == nil then
                                                                    return false
                                                                end
                                                                local esp_data = entity.get_esp_data(tbl_13.threat)
                                                                if esp_data == nil then
                                                                    return false
                                                                end
                                                                return bit.band(esp_data.flags, bit.lshift(1, 11)) ~= 2048
                                                            end
                                                            local function fn_76()
                                                                local enabled = tbl_6.rage.aimbot.enabled
                                                                enabled.set(enabled, true)
                                                            end
                                                            defer(fn_76)
                                                            tmp_3 = tmp_2
                                                            tmp_3.set_event(tmp_3, "setup_command", function()
                                                                local flag_26 = true
                                                                if tbl_13.is_double_tap then
                                                                    local cond_16 = tbl_13.charged or not tbl_13.threat or tbl_13.on_ground or fn_75()
                                                                    flag_26 = cond_16
                                                                end
                                                                local enabled = tbl_6.rage.aimbot.enabled
                                                                enabled.set(enabled, flag_26)
                                                            end)
                                                            tmp_3 = tmp_2
                                                            tmp_3.set_callback(tmp_3, function(a_2)
                                                                if a_2.value then
                                                                    return
                                                                end
                                                                fn_76()
                                                            end)
                                                            local tbl_26 = {
                                                                data = {},
                                                                names = {},
                                                                new = function(a_2, b, c)
                                                                    a_2.data[b] = c
                                                                    a_2.names[#a_2.names + 1] = b
                                                                end,
                                                            }
                                                            tmp_2 = tbl_26
                                                            tmp_2.new(tmp_2, "Stand", function(a_2)
                                                                local cond_16 = tbl_13.on_ground and tbl_13.velocity < 2
                                                                if not cond_16 then
                                                                    return cond_16
                                                                end
                                                                cond_16 = a_2.in_duck ~= 1
                                                                return cond_16
                                                            end)
                                                            tmp_2 = tbl_26
                                                            tmp_2.new(tmp_2, "Crouch", function(a_2)
                                                                local on_ground = tbl_13.on_ground
                                                                if not on_ground then
                                                                    return on_ground
                                                                end
                                                                on_ground = a_2.in_duck == 1
                                                                return on_ground
                                                            end)
                                                            tmp_2 = tbl_26
                                                            tmp_2.new(tmp_2, "Slow walk", function(a_2)
                                                                local cond_16 = tbl_13.is_slow_motion and tbl_13.on_ground
                                                                if not cond_16 then
                                                                    return cond_16
                                                                end
                                                                cond_16 = a_2.in_jump ~= 1
                                                                return cond_16
                                                            end)
                                                            local tbl_27 = {
                                                                data = {},
                                                                names = {},
                                                                new = function(a_2, b, c)
                                                                    a_2.data[b] = c
                                                                    a_2.names[#a_2.names + 1] = b
                                                                end,
                                                            }
                                                            tmp_2 = tbl_27
                                                            tmp_2.new(tmp_2, "Pistols", function(a_2, b)
                                                                local cond_16 = b.weapon_type_int == 1
                                                                if not cond_16 then
                                                                    return cond_16
                                                                end
                                                                cond_16 = b.console_name ~= "weapon_deagle"
                                                                return cond_16
                                                            end)
                                                            tmp_2 = tbl_27
                                                            tmp_2.new(tmp_2, "Desert Eagle", function(a_2, b)
                                                                local cond_16 = b.console_name == "weapon_deagle"
                                                                if not cond_16 then
                                                                    return cond_16
                                                                end
                                                                local cond_17 = tbl_13.on_ground and a_2.in_duck == 1
                                                                cond_16 = not cond_17
                                                                return cond_16
                                                            end)
                                                            tmp_2 = tbl_27
                                                            tmp_2.new(tmp_2, "Auto Snipers", function(a_2, b)
                                                                local cond_16 = b.console_name == "weapon_scar20"
                                                                if cond_16 then
                                                                    return cond_16
                                                                end
                                                                cond_16 = b.console_name == "weapon_g3sg1"
                                                                return cond_16
                                                            end)
                                                            tmp_2 = tbl_27
                                                            tmp_2.new(tmp_2, "Desert Eagle & Crouch", function(a_2, b)
                                                                local cond_16 = b.console_name == "weapon_deagle" and tbl_13.on_ground
                                                                if not cond_16 then
                                                                    return cond_16
                                                                end
                                                                cond_16 = a_2.in_duck == 1
                                                                return cond_16
                                                            end)
                                                            local tbl_28 = {}
                                                            tmp_2 = tbl_9.angles
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Auto OS")
                                                            tbl_28.checkbox = tmp_3.depend(tmp_3, tbl_12.ragebot)
                                                            tmp_2 = tbl_9.angles
                                                            tmp_3 = tmp_2.multiselect(tmp_2, "\011\012<dot>  \rStates", tbl_26.names)
                                                            tbl_28.states = tmp_3.depend(tmp_3, tbl_28.checkbox, tbl_12.ragebot)
                                                            tmp_2 = tbl_9.angles
                                                            tmp_3 = tmp_2.multiselect(tmp_2, "\011\012<dot>  \rAvoid States", tbl_27.names)
                                                            tbl_28.avoid_states = tmp_3.depend(tmp_3, tbl_28.checkbox, {
                                                                [1] = tbl_28.states,
                                                                [2] = function()
                                                                    return #tbl_28.states.value > 0
                                                                end,
                                                            }, tbl_12.ragebot)
                                                            tbl_7.new("auto_os", tbl_28)
                                                            tbl_27.get_active = function(a_2, b, c)
                                                                if c.console_name ~= "weapon_revolver" then
                                                                    for _, v_4 in ipairs(a_2.names) do
                                                                        local v_19 = a_2.data[v_4]
                                                                        if not tbl_28.avoid_states:get(v_4) then
                                                                            break
                                                                        end
                                                                        if not v_19 then
                                                                            break
                                                                        end
                                                                        if not v_19(b, c) then
                                                                            break
                                                                        end
                                                                        return true
                                                                    end
                                                                    return false
                                                                end
                                                                return true
                                                            end
                                                            tbl_26.get_active = function(a_2, b)
                                                                for _, v_4 in ipairs(a_2.names) do
                                                                    local v_19 = a_2.data[v_4]
                                                                    if not tbl_28.states:get(v_4) then
                                                                        break
                                                                    end
                                                                    if not v_19 then
                                                                        break
                                                                    end
                                                                    if not v_19(b) then
                                                                        break
                                                                    end
                                                                    return true
                                                                end
                                                                return false
                                                            end
                                                            local flag_6 = false
                                                            tmp_2 = function(a_2)
                                                                local local_player, player_weapon, v_4, flag_26, hotkey, v_19, v_193, hotkey_2, v_194, v_630, hotkey_3
                                                                local_player = tbl_13.local_player
                                                                if local_player then
                                                                    player_weapon = entity.get_player_weapon(local_player)
                                                                    if player_weapon then
                                                                        v_4 = cond_14(player_weapon)
                                                                        if v_4 then
                                                                            flag_26 = false
                                                                            if tbl_6.rage.aimbot.double_tap[1].hotkey:get() and tbl_13.charged then
                                                                                if tbl_6.rage.other.quick_peek_assist.value then
                                                                                    hotkey = tbl_6.rage.other.quick_peek_assist.hotkey
                                                                                    if not (not hotkey.get(hotkey) and a_2.weaponselect == 0 and tbl_26:get_active(a_2)) then
                                                                                        goto L17
                                                                                    end
                                                                                end
                                                                                if a_2.weaponselect == 0 and tbl_26:get_active(a_2) then
                                                                                    v_19 = tbl_27
                                                                                    if not v_19.get_active(v_19, a_2, v_4) then
                                                                                        flag_26 = true
                                                                                    end
                                                                                end
                                                                            end
                                                                            ::L17::
                                                                            if flag_26 then
                                                                                v_193 = tbl_6.rage.aimbot.double_tap[1]
                                                                                v_193.override(v_193, false)
                                                                                hotkey_2 = tbl_6.antiaim.other.onshot.hotkey
                                                                                hotkey_2.override(hotkey_2, {[1] = "Always on", [2] = 0})
                                                                                flag_6 = true
                                                                            else
                                                                                if not flag_6 then
                                                                                    return
                                                                                end
                                                                                v_194 = tbl_6.rage.aimbot.double_tap[1]
                                                                                v_194.override(v_194)
                                                                                v_630 = tbl_6.rage.aimbot.double_tap[1]
                                                                                v_630.set(v_630, true)
                                                                                hotkey_3 = tbl_6.antiaim.other.onshot.hotkey
                                                                                hotkey_3.override(hotkey_3)
                                                                                flag_6 = false
                                                                            end
                                                                            return
                                                                        end
                                                                        return
                                                                    end
                                                                    return
                                                                end
                                                            end
                                                            local function fn_77()
                                                                local v_4 = tbl_6.rage.aimbot.double_tap[1]
                                                                v_4.override(v_4)
                                                                local hotkey = tbl_6.antiaim.other.onshot.hotkey
                                                                hotkey.override(hotkey)
                                                            end
                                                            tmp_3 = tbl_28.checkbox
                                                            tmp_3.set_callback(tmp_3, function(a_2)
                                                                if a_2.value then
                                                                    return
                                                                end
                                                                fn_77()
                                                            end)
                                                            if cond_2 == tmp_1.BASE then
                                                                tbl_7.strict(tbl_28.checkbox)
                                                            else
                                                                defer(fn_77)
                                                                tmp_3 = tbl_28.checkbox
                                                                tmp_3.set_event(tmp_3, "setup_command", tmp_2)
                                                            end
                                                        end
                                                        do
                                                            local flag_7 = true
                                                            local tbl_29 = {}
                                                            tmp_2 = tbl_9.angles
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Air teleport")
                                                            tbl_29.checkbox = tmp_3.depend(tmp_3, tbl_12.ragebot)
                                                            tmp_2 = tbl_9.angles
                                                            tmp_3 = tmp_2.multiselect(tmp_2, "\011\012<dot>  \rWeapons", {[1] = "Awp", [2] = "Scout", [3] = "Taser"})
                                                            tbl_29.weapons = tmp_3.depend(tmp_3, tbl_29.checkbox, tbl_12.ragebot)
                                                            tmp_2 = tbl_9.angles
                                                            tmp_3 = tmp_2.combobox(tmp_2, "\011\012<dot>  \rAllow on cross", {[1] = "No", [2] = "Yes"})
                                                            tbl_29.allow_on_closs = tmp_3.depend(tmp_3, tbl_29.checkbox, tbl_12.ragebot)
                                                            tbl_7.new("air_teleport", tbl_29)
                                                            local tbl_30 = {weapon_awp = "Awp", weapon_ssg08 = "Scout", weapon_taser = "Taser"}
                                                            tmp_2 = tbl_29.checkbox
                                                            tmp_2.set_event(tmp_2, "setup_command", function(a_2)
                                                                if flag_7 and tbl_13.is_double_tap and tbl_13.charged then
                                                                    local local_player = tbl_13.local_player
                                                                    if local_player and tbl_13.is_valid and not tbl_13.on_ground then
                                                                        if a_2.in_jump == 1 and tbl_29.allow_on_closs:get() == "No" then
                                                                            return
                                                                        end
                                                                        local player_weapon = entity.get_player_weapon(local_player)
                                                                        if player_weapon then
                                                                            local v_4 = cond_14(player_weapon)
                                                                            if v_4 then
                                                                                local v_19 = tbl_30[v_4.console_name]
                                                                                if v_19 then
                                                                                    if tbl_29.weapons:get(v_19) then
                                                                                        local v_193 = fn_28(local_player, vector(client.eye_position()), 6)
                                                                                        local players = entity.get_players(true)
                                                                                        for _, v_194 in ipairs(players) do
                                                                                            if entity.is_alive(v_194) then
                                                                                                local v_630 = vector(entity.hitbox_position(v_194, 3))
                                                                                                local hit_entity, damage = client.trace_bullet(local_player, v_193.x, v_193.y, v_193.z, v_630.x, v_630.y, v_630.z)
                                                                                                if 10 < damage and hit_entity and hit_entity == v_194 and not overrided then
                                                                                                    a_2.discharge_pending = true
                                                                                                end
                                                                                            end
                                                                                        end
                                                                                        return
                                                                                    end
                                                                                    return
                                                                                end
                                                                                return
                                                                            end
                                                                            return
                                                                        end
                                                                        return
                                                                    end
                                                                    return
                                                                end
                                                            end)
                                                            tmp_2 = tbl_9.angles
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Jump Scout")
                                                            tmp_2 = tmp_3.depend(tmp_3, tbl_12.ragebot)
                                                            tbl_7.new("jump_scout", tmp_2)
                                                            tmp_3 = tmp_2
                                                            tmp_3.set_event(tmp_3, "setup_command", function(a_2)
                                                                if not flag_7 then
                                                                    local air_strafe = tbl_6.misc.air_strafe
                                                                    air_strafe.override(air_strafe)
                                                                end
                                                                flag_7 = true
                                                                local local_player = tbl_13.local_player
                                                                if local_player and tbl_13.is_valid then
                                                                    local player_weapon = entity.get_player_weapon(local_player)
                                                                    if player_weapon then
                                                                        local v_4 = cond_14(player_weapon)
                                                                        if v_4 then
                                                                            local console_name = v_4.console_name
                                                                            local val_26 = a_2.forwardmove + a_2.sidemove
                                                                            local cond_16 = a_2.in_jump == 1 or not tbl_13.on_ground
                                                                            local velocity = tbl_13.velocity
                                                                            local cond_17 = a_2.in_moveleft == 1 or a_2.in_moveright == 1 or a_2.in_forward == 1 or a_2.in_back == 1 or a_2.in_left == 1 or a_2.in_right == 1
                                                                            if (console_name == "weapon_ssg08" or console_name == "weapon_revolver") and cond_16 and not cond_17 and val_26 == 0 and velocity < 1.2 then
                                                                                flag_7 = false
                                                                                local air_strafe_2 = tbl_6.misc.air_strafe
                                                                                air_strafe_2.override(air_strafe_2, false)
                                                                                return
                                                                            end
                                                                            return
                                                                        end
                                                                        return
                                                                    end
                                                                    return
                                                                end
                                                            end)
                                                            local tbl_31 = {}
                                                            tmp_2 = tbl_9.angles
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Dormant aimbot", 0)
                                                            tbl_31.checkbox = tmp_3.depend(tmp_3, tbl_12.ragebot)
                                                            tmp_2 = tbl_9.angles
                                                            tmp_3 = tmp_2.slider(tmp_2, "\011\012<dot>  \rDamage", 1, 120, 20)
                                                            tbl_31.damage = tmp_3.depend(tmp_3, tbl_31.checkbox, tbl_12.ragebot)
                                                            tbl_7.new("dormant_aimbot", tbl_31)
                                                            local function fn_78(a_2, b)
                                                                local sqrt = math.sqrt(a_2.forwardmove * a_2.forwardmove + a_2.sidemove * a_2.sidemove)
                                                                if not (b <= 0) and not (sqrt <= 0) then
                                                                    if a_2.in_duck == 1 then
                                                                        b = b * 2.94117647
                                                                    end
                                                                    if not (sqrt <= b) then
                                                                        local val_26 = b / sqrt
                                                                        a_2.forwardmove = a_2.forwardmove * val_26
                                                                        a_2.sidemove = a_2.sidemove * val_26
                                                                        return
                                                                    end
                                                                    return
                                                                end
                                                            end
                                                            local weapon_recoil_scale = cvar.weapon_recoil_scale
                                                            local flag_8 = false
                                                            tmp_2 = function(a_2)
                                                                flag_8 = false
                                                                if tbl_31.checkbox.hotkey:get() then
                                                                    local local_player = tbl_13.local_player
                                                                    if local_player and tbl_13.is_valid then
                                                                        if a_2.in_jump ~= 1 and tbl_13.on_ground then
                                                                            local weapon = tbl_13.weapon
                                                                            if weapon then
                                                                                local weapon_info = tbl_13.weapon_info
                                                                                if weapon_info then
                                                                                    if weapon_info.bullets < 1 then
                                                                                        return
                                                                                    end
                                                                                    local cond_16 = weapon_info.weapon_type_int == 5
                                                                                    local flag_26 = false
                                                                                    if cond_16 or weapon_info.is_revolver then
                                                                                        local prop = entity.get_prop(local_player, "m_flNextAttack")
                                                                                        local prop_2 = entity.get_prop(weapon, "m_flNextPrimaryAttack")
                                                                                        local curtime = globals.curtime()
                                                                                        local cond_17 = curtime + 0.3 > prop and curtime + 0.3 > prop_2
                                                                                        flag_26 = cond_17
                                                                                    end
                                                                                    if flag_26 then
                                                                                        local v_4 = vector(client.eye_position())
                                                                                        local value = tbl_31.damage.value
                                                                                        local val_26 = nil
                                                                                        for i_4 = 1, globals.maxplayers() do
                                                                                            if not entity.is_enemy(i_4) then
                                                                                                break
                                                                                            end
                                                                                            if not entity.is_alive(i_4) then
                                                                                                break
                                                                                            end
                                                                                            if not entity.is_dormant(i_4) then
                                                                                                break
                                                                                            end
                                                                                            if plist.get(i_4, "Add to whitelist") then
                                                                                                break
                                                                                            end
                                                                                            local x1, y1, x2, y2, alpha = entity.get_bounding_box(i_4)
                                                                                            if x1 == 0 then
                                                                                                break
                                                                                            end
                                                                                            if not (0 < alpha) then
                                                                                                break
                                                                                            end
                                                                                            local val_27 = vector(entity.get_origin(i_4)) + vector(0, 0, 35) + vector(client.random_float(-7, 7), client.random_float(-7, 7), client.random_float(-10, 25))
                                                                                            local hit_entity, damage = client.trace_bullet(local_player, v_4.x, v_4.y, v_4.z, val_27.x, val_27.y, val_27.z, true)
                                                                                            if not (value <= damage) then
                                                                                                break
                                                                                            end
                                                                                            val_26 = {entity = i_4, damage = damage, angles = vector(v_4:to(val_27):angles())}
                                                                                        end
                                                                                        if val_26 then
                                                                                            if cond_16 and not tbl_13.is_scoped then
                                                                                                a_2.in_attack2 = 1
                                                                                            end
                                                                                            local v_19 = vtable_bind_2(weapon)
                                                                                            if v_19 and vtable_thunk_5(v_19) then
                                                                                                local v_193 = vtable_thunk_4(v_19)
                                                                                                if v_193 then
                                                                                                    local v_194 = fn_78
                                                                                                    local v_630 = a_2
                                                                                                    local cond_18 = tbl_13.is_scoped and weapon_info.max_player_speed_alt or weapon_info.max_player_speed
                                                                                                    v_194(v_630, cond_18 * 0.1)
                                                                                                    flag_8 = true
                                                                                                    if 1 / v_193 < 100 then
                                                                                                        return
                                                                                                    end
                                                                                                    local val_28 = vector(entity.get_prop(local_player, "m_aimPunchAngle")) * weapon_recoil_scale:get_float()
                                                                                                    local val_29 = val_26.angles - val_28
                                                                                                    a_2.pitch = val_29.x
                                                                                                    a_2.yaw = val_29.y
                                                                                                    a_2.in_attack = 1
                                                                                                    return
                                                                                                end
                                                                                                return
                                                                                            end
                                                                                            return
                                                                                        end
                                                                                        return
                                                                                    end
                                                                                    return
                                                                                end
                                                                                return
                                                                            end
                                                                            return
                                                                        end
                                                                        return
                                                                    end
                                                                    return
                                                                end
                                                            end
                                                            tmp_3 = function()
                                                                if not (tbl_31.checkbox.hotkey:get() and tbl_13.is_valid) then
                                                                    return
                                                                end
                                                                local n_36 = 205
                                                                local n_37 = 205
                                                                local n_38 = 205
                                                                local n_39 = 255
                                                                if flag_8 then
                                                                    n_39 = 255
                                                                    n_38 = 30
                                                                    n_37 = 222
                                                                    n_36 = 252
                                                                end
                                                                renderer.indicator(n_36, n_37, n_38, n_39, "DA")
                                                            end
                                                            if cond_2 == tmp_1.BASE then
                                                                tbl_7.strict(tbl_31.checkbox)
                                                            else
                                                                tmp_4 = tbl_31.checkbox
                                                                tmp_4.set_event(tmp_4, "paint", tmp_3)
                                                                tmp_5 = tbl_31.checkbox
                                                                tmp_5.set_event(tmp_5, "setup_command", tmp_2)
                                                            end
                                                        end
                                                        do
                                                            local tbl_32
                                                            tbl_32 = {}
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "AI Peek", 0)
                                                            tbl_32.checkbox = tmp_3.depend(tmp_3, tbl_12.ragebot)
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.combobox(tmp_2, "\011\012<dot>  \rTarget mode", {[1] = "Current threat", [2] = "Closest to crosshair"})
                                                            tbl_32.mode = tmp_3.depend(tmp_3, tbl_32.checkbox, tbl_12.ragebot)
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.multiselect(tmp_2, "\011\012<dot>  \rHitboxes", {[1] = "Head", [2] = "Chest", [3] = "Stomach", [4] = "Arms", [5] = "Legs"})
                                                            tbl_32.hitboxes = tmp_3.depend(tmp_3, tbl_32.checkbox, tbl_12.ragebot)
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.multiselect(tmp_2, "\011\012<dot>  \rWeapons\nai", {[1] = "Snipers", [2] = "Pistols"})
                                                            tbl_32.weapons = tmp_3.depend(tmp_3, tbl_32.checkbox, tbl_12.ragebot)
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.multiselect(tmp_2, "\011\012<dot>  \rFeatures", {[1] = "Force defensive", [2] = "Show simulation"})
                                                            tbl_32.features = tmp_3.depend(tmp_3, tbl_32.checkbox, tbl_12.ragebot)
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.slider(tmp_2, "\011\012<dot>  \rPeek distance", 10, 120, 50, true, "u")
                                                            tbl_32.simulation = tmp_3.depend(tmp_3, tbl_32.checkbox, tbl_12.ragebot)
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.slider(tmp_2, "\011\012<dot>  \rProcess limit", 0, 30, 3, true, "ms", 1, {[0] = "Off"})
                                                            tbl_32.rate_limit = tmp_3.depend(tmp_3, tbl_32.checkbox, tbl_12.ragebot)
                                                            tbl_7.new("ai_peek", tbl_32)
                                                            do
                                                                local tbl_33, tbl_34, tbl_35, val_9, n_5, val_10
                                                                do
                                                                    tbl_33 = {
                                                                        Head = {[1] = 0},
                                                                        Chest = {[1] = 4, [2] = 5, [3] = 6},
                                                                        Stomach = {[1] = 2, [2] = 3},
                                                                        Arms = {[1] = 13, [2] = 14, [3] = 15, [4] = 16, [5] = 17, [6] = 18},
                                                                        Legs = {[1] = 7, [2] = 8, [3] = 9, [4] = 10, [5] = 11, [6] = 12},
                                                                    }
                                                                    tbl_34 = {[1] = "Head", [2] = "Chest", [3] = "Stomach", [4] = "Arms", [5] = "Legs"}
                                                                    tbl_35 = {Snipers = 5, Pistols = 1}
                                                                    val_9 = nil
                                                                    n_5 = 0
                                                                    val_10 = nil
                                                                end
                                                                do
                                                                    local function fn_79()
                                                                        val_9 = nil
                                                                        n_5 = 0
                                                                    end
                                                                    local function fn_80()
                                                                        local v_4 = tbl_6.rage.aimbot.double_tap[1]
                                                                        v_4.override(v_4)
                                                                    end
                                                                    local function fn_81()
                                                                        return tbl_32.simulation.value
                                                                    end
                                                                    local function fn_82()
                                                                        return tbl_32.rate_limit.value * 0.01
                                                                    end
                                                                    local function fn_83()
                                                                        local min_damage = tbl_13.min_damage
                                                                        if min_damage then
                                                                            return min_damage
                                                                        end
                                                                        min_damage = tbl_6.rage.aimbot.minimum_damage.value
                                                                        return min_damage
                                                                    end
                                                                    local function fn_84(a_2)
                                                                        for k_2, v_4 in pairs(tbl_35) do
                                                                            if a_2.weapon_type_int ~= v_4 then
                                                                                break
                                                                            end
                                                                            if not tbl_32.weapons:get(k_2) then
                                                                                break
                                                                            end
                                                                            return true
                                                                        end
                                                                        return false
                                                                    end
                                                                    local function fn_85()
                                                                        local tbl_2 = {}
                                                                        for _, v_4 in ipairs(tbl_34) do
                                                                            if tbl_32.hitboxes:get(v_4) then
                                                                                local v_19 = tbl_33[v_4]
                                                                                for i_4 = 1, #v_19 do
                                                                                    tbl_2[#tbl_2 + 1] = v_19[i_4]
                                                                                end
                                                                            end
                                                                        end
                                                                        return tbl_2
                                                                    end
                                                                    local tbl_36 = {
                                                                        [0] = 1,
                                                                        [2] = 3,
                                                                        [3] = 3,
                                                                        [4] = 2,
                                                                        [5] = 2,
                                                                        [6] = 2,
                                                                        [7] = 7,
                                                                        [9] = 7,
                                                                        [11] = 7,
                                                                        [8] = 6,
                                                                        [10] = 6,
                                                                        [12] = 6,
                                                                        [13] = 5,
                                                                        [15] = 5,
                                                                        [16] = 5,
                                                                        [14] = 4,
                                                                        [17] = 4,
                                                                        [18] = 4,
                                                                    }
                                                                    local function fn_86(a_2)
                                                                        local v_4 = tbl_36[a_2]
                                                                        if v_4 then
                                                                            return v_4
                                                                        end
                                                                        v_4 = 0
                                                                        return v_4
                                                                    end
                                                                    local function fn_87(a_2)
                                                                        if a_2 ~= 1 then
                                                                            if a_2 ~= 3 then
                                                                                if a_2 ~= 6 then
                                                                                    if a_2 ~= 7 then
                                                                                        return 1
                                                                                    end
                                                                                    return 0.75
                                                                                end
                                                                                return 0.75
                                                                            end
                                                                            return 1.25
                                                                        end
                                                                        return 4
                                                                    end
                                                                    local function fn_88(a_2, b, c, d)
                                                                        local val_26 = b * fn_87(c)
                                                                        local cond_16 = entity.get_prop(a_2, "m_ArmorValue") or 0
                                                                        if not (0 < cond_16) then
                                                                            return val_26
                                                                        end
                                                                        if c ~= 1 then
                                                                            val_26 = val_26 * d * 0.5
                                                                        else
                                                                            if entity.get_prop(a_2, "m_bHasHelmet") ~= 1 then
                                                                                return val_26
                                                                            end
                                                                            val_26 = val_26 * d * 0.5
                                                                        end
                                                                        return val_26
                                                                    end
                                                                    local function fn_89(a_2, b, c, d, e)
                                                                        local damage = e.damage
                                                                        local armor_ratio = e.armor_ratio
                                                                        local range_modifier = e.range_modifier
                                                                        local min = math.min(e.range, (b - a_2):length())
                                                                        return fn_88(c, damage * math.pow(range_modifier, min * 0.002), d, armor_ratio)
                                                                    end
                                                                    local function fn_90(a_2, b, c, d, e)
                                                                        local tbl_2 = {}
                                                                        local cond_16 = entity.get_prop(b, "m_iHealth") or 100
                                                                        for i_4 = 1, #c do
                                                                            local v_4 = c[i_4]
                                                                            local v_19 = fn_86(v_4)
                                                                            local x, y, z = entity.hitbox_position(b, v_4)
                                                                            if x then
                                                                                local v_193 = vector(x, y, z)
                                                                                local v_194 = fn_89(a_2, v_193, b, v_19, d)
                                                                                if e <= v_194 or cond_16 <= v_194 then
                                                                                    tbl_2[#tbl_2 + 1] = {hitbox = v_4, pos = v_193}
                                                                                end
                                                                            end
                                                                        end
                                                                        return tbl_2
                                                                    end
                                                                    local function fn_91(a_2, b, c)
                                                                        local rad = math.rad(c)
                                                                        return vector(a_2.x + math.cos(rad) * b, a_2.y + math.sin(rad) * b, a_2.z)
                                                                    end
                                                                    local function fn_92(a_2, b)
                                                                        local trace_line = client.trace_line(b, a_2.x, a_2.y, a_2.z, a_2.x, a_2.y, a_2.z - 8192)
                                                                        if trace_line then
                                                                            return vector(a_2.x, a_2.y, a_2.z - 8192 * trace_line)
                                                                        end
                                                                        return a_2
                                                                    end
                                                                    local function fn_93(a_2)
                                                                        local cond_16 = a_2.in_forward == 0 and a_2.in_back == 0 and a_2.in_moveleft == 0
                                                                        if not cond_16 then
                                                                            return cond_16
                                                                        end
                                                                        cond_16 = a_2.in_moveright == 0
                                                                        return cond_16
                                                                    end
                                                                    local function fn_94(a_2, b, c)
                                                                        if a_2 and b and c then
                                                                            if c.bullets < 1 then
                                                                                return false
                                                                            end
                                                                            local curtime = globals.curtime()
                                                                            local cond_16 = entity.get_prop(a_2, "m_flNextAttack") or 0
                                                                            if not (curtime < cond_16) then
                                                                                local cond_17 = entity.get_prop(b, "m_flNextPrimaryAttack") or 0
                                                                                if not (curtime < cond_17) then
                                                                                    return true
                                                                                end
                                                                                return false
                                                                            end
                                                                            return false
                                                                        end
                                                                        return false
                                                                    end
                                                                    local function fn_95()
                                                                        if tbl_32.mode:get() ~= "Current threat" then
                                                                            local eye_position, eye_position_2 = client.eye_position()
                                                                            local pitch, yaw = client.camera_angles()
                                                                            if eye_position and yaw then
                                                                                local val_26 = nil
                                                                                local n_36 = 180
                                                                                for _, v_4 in ipairs(entity.get_players(true)) do
                                                                                    if entity.is_alive(v_4) and not entity.is_dormant(v_4) then
                                                                                        local origin, origin_2 = entity.get_origin(v_4)
                                                                                        if origin then
                                                                                            local abs = math.abs(fn_13(math.deg(math.atan2(origin_2 - eye_position_2, origin - eye_position)) - yaw))
                                                                                            if abs < n_36 then
                                                                                                n_36 = abs
                                                                                                val_26 = v_4
                                                                                            end
                                                                                        end
                                                                                    end
                                                                                end
                                                                                return val_26
                                                                            end
                                                                            return tbl_13.threat
                                                                        end
                                                                        return tbl_13.threat
                                                                    end
                                                                    local function fn_96(a_2, b, c, d, e)
                                                                        local cond_16 = entity.get_prop(c, "m_iHealth") or 100
                                                                        local min = math.min(e, cond_16)
                                                                        for i_4 = 1, #d do
                                                                            local v_4 = d[i_4]
                                                                            local pos = v_4.pos
                                                                            local hit_entity, damage = client.trace_bullet(a_2, b.x, b.y, b.z, pos.x, pos.y, pos.z, v_4.hitbox == 0)
                                                                            if hit_entity ~= c then
                                                                                break
                                                                            end
                                                                            if not damage then
                                                                                break
                                                                            end
                                                                            if not (0 < damage) then
                                                                                break
                                                                            end
                                                                            if not (min <= damage) then
                                                                                break
                                                                            end
                                                                            return true
                                                                        end
                                                                        return false
                                                                    end
                                                                    local function fn_97(a_2, b, c, d, e)
                                                                        local v_4 = vector(client.eye_position())
                                                                        local val_26 = v_4.z - vector(entity.get_origin(a_2)).z
                                                                        local v_19 = fn_90(v_4, b, c, d, e)
                                                                        if #v_19 ~= 0 then
                                                                            local v_193 = vector(entity.get_origin(b))
                                                                            local y = vector(val_10:to(v_193):angles()).y
                                                                            local v_194 = vector(val_10.x, val_10.y, val_10.z + val_26)
                                                                            local v_630 = fn_81()
                                                                            local n_36 = 8
                                                                            while n_36 <= v_630 do
                                                                                for _, v_631 in ipairs({[1] = -90, [2] = 90}) do
                                                                                    local v_632 = fn_91(val_10, n_36, y + v_631)
                                                                                    local v_633 = fn_92(vector(v_632.x, v_632.y, val_10.z + 18), a_2)
                                                                                    local v_634 = vector(v_633.x, v_633.y, v_633.z + val_26)
                                                                                    local trace_line = client.trace_line(a_2, v_194.x, v_194.y, v_194.z, v_634.x, v_634.y, v_634.z)
                                                                                    if not trace_line then
                                                                                        break
                                                                                    end
                                                                                    if not (0.99 < trace_line) then
                                                                                        break
                                                                                    end
                                                                                    if not fn_96(a_2, v_634, b, v_19, e) then
                                                                                        break
                                                                                    end
                                                                                    return v_633
                                                                                end
                                                                                n_36 = n_36 + 8
                                                                            end
                                                                            return
                                                                        end
                                                                    end
                                                                    local function fn_98(a_2)
                                                                        if val_10 ~= nil then
                                                                            return
                                                                        end
                                                                        val_10 = fn_92(vector(entity.get_origin(a_2)), a_2)
                                                                    end
                                                                    local function fn_99(a_2, b, c)
                                                                        local val_26 = c - vector(entity.get_origin(b))
                                                                        if val_26:length2d() < 5 then
                                                                            local v_4 = vector(entity.get_prop(b, "m_vecVelocity"))
                                                                            a_2.move_yaw = vector(v_4:angles()).y
                                                                            a_2.forwardmove = -v_4:length2d()
                                                                            a_2.sidemove = 0
                                                                            return true
                                                                        end
                                                                        a_2.move_yaw = vector(val_26:angles()).y
                                                                        a_2.forwardmove = 450
                                                                        a_2.sidemove = 0
                                                                        return false
                                                                    end
                                                                    local function fn_100(a_2)
                                                                        a_2.in_duck = 0
                                                                        a_2.in_jump = 0
                                                                        a_2.in_speed = 0
                                                                        a_2.in_forward = 1
                                                                        a_2.in_back = 0
                                                                        a_2.in_moveleft = 0
                                                                        a_2.in_moveright = 0
                                                                    end
                                                                    local function fn_101(a_2)
                                                                        if tbl_13.is_double_tap and tbl_13.charged then
                                                                            if tbl_13.on_ground and not (80 < tbl_13.velocity) then
                                                                                return fn_93(a_2)
                                                                            end
                                                                            return false
                                                                        end
                                                                        return false
                                                                    end
                                                                    local function fn_102(a_2, b, c, d)
                                                                        fn_98(b)
                                                                        local v_4 = fn_94(b, c, d)
                                                                        local v_19 = fn_85()
                                                                        if #v_19 ~= 0 then
                                                                            if val_9 == nil then
                                                                                local v_193 = fn_82()
                                                                                if 0 < v_193 then
                                                                                    if 0 < n_5 then
                                                                                        n_5 = n_5 - globals.frametime()
                                                                                        return
                                                                                    end
                                                                                    n_5 = v_193
                                                                                end
                                                                                if fn_101(a_2) then
                                                                                    local v_194 = fn_95()
                                                                                    if v_194 and entity.is_alive(v_194) and not entity.is_dormant(v_194) then
                                                                                        local v_630 = fn_83()
                                                                                        local cond_16 = entity.get_prop(v_194, "m_iHealth") or 100
                                                                                        if 100 <= v_630 then
                                                                                            v_630 = v_630 + cond_16 - 100
                                                                                        end
                                                                                        local v_631 = fn_97(b, v_194, v_19, d, v_630)
                                                                                        if v_631 then
                                                                                            val_9 = {
                                                                                                target = v_194,
                                                                                                dest = v_631,
                                                                                                wish_damage = v_630,
                                                                                                peek_time = 0,
                                                                                                retreat_ticks = 0,
                                                                                                retreating = false,
                                                                                            }
                                                                                        else
                                                                                            return
                                                                                        end
                                                                                    else
                                                                                        return
                                                                                    end
                                                                                else
                                                                                    return
                                                                                end
                                                                            end
                                                                            if entity.is_alive(val_9.target) then
                                                                                if val_9.retreating then
                                                                                    local v_632 = fn_99(a_2, b, val_10)
                                                                                    fn_100(a_2)
                                                                                    val_9.retreat_ticks = val_9.retreat_ticks + 1
                                                                                    if 3 <= val_9.retreat_ticks then
                                                                                        local v_633 = tbl_6.rage.aimbot.double_tap[1]
                                                                                        v_633.override(v_633, false)
                                                                                    end
                                                                                    if not (v_4 and v_632) then
                                                                                        return
                                                                                    end
                                                                                    fn_79()
                                                                                    fn_80()
                                                                                    return
                                                                                end
                                                                                local v_634 = fn_99(a_2, b, val_9.dest)
                                                                                fn_100(a_2)
                                                                                if tbl_32.features:get("Force defensive") then
                                                                                    a_2.force_defensive = true
                                                                                end
                                                                                if tbl_32.features:get("Show simulation") then
                                                                                    fn_29(val_9.dest, vector(entity.get_prop(b, "m_vecMins")), vector(entity.get_prop(b, "m_vecMaxs")), vector(), 255, 0, 0, 255, globals.tickinterval() * 2)
                                                                                end
                                                                                local val_26 = vector(client.eye_position()).z - vector(entity.get_origin(b)).z
                                                                                local v_635 = vector(val_9.dest.x, val_9.dest.y, val_9.dest.z + val_26)
                                                                                local v_636 = fn_90(v_635, val_9.target, v_19, d, val_9.wish_damage)
                                                                                if 0 < #v_636 and fn_96(b, v_635, val_9.target, v_636, val_9.wish_damage) then
                                                                                    val_9.peek_time = 0
                                                                                else
                                                                                    local val_27 = val_9.peek_time + globals.frametime()
                                                                                    val_9.peek_time = val_27
                                                                                end
                                                                                if not (v_634 or 0.1 < val_9.peek_time) then
                                                                                    return
                                                                                end
                                                                                val_9.retreating = true
                                                                                return
                                                                            end
                                                                            fn_79()
                                                                            fn_80()
                                                                            return
                                                                        end
                                                                    end
                                                                    tmp_2 = function(a_2)
                                                                        if tbl_32.checkbox.hotkey:get() then
                                                                            local local_player = tbl_13.local_player
                                                                            if local_player and tbl_13.is_valid then
                                                                                local player_weapon = entity.get_player_weapon(local_player)
                                                                                if player_weapon then
                                                                                    local v_4 = cond_14(player_weapon)
                                                                                    if v_4 and not v_4.is_revolver then
                                                                                        if fn_84(v_4) then
                                                                                            if v_4.weapon_type_int == 5 and not tbl_13.is_scoped then
                                                                                                return
                                                                                            end
                                                                                            fn_102(a_2, local_player, player_weapon, v_4)
                                                                                            return
                                                                                        end
                                                                                        return
                                                                                    end
                                                                                    return
                                                                                end
                                                                                return
                                                                            end
                                                                            fn_79()
                                                                            return
                                                                        end
                                                                        fn_79()
                                                                        fn_80()
                                                                        val_10 = nil
                                                                    end
                                                                    tmp_3 = function()
                                                                        if val_9 == nil then
                                                                            return
                                                                        end
                                                                        val_9.retreating = true
                                                                    end
                                                                    tmp_4 = function()
                                                                        if tbl_32.checkbox.hotkey:get() and tbl_13.is_valid then
                                                                            renderer.indicator(205, 205, 205, 255, "AI PEEK")
                                                                            return
                                                                        end
                                                                    end
                                                                    if cond_2 == tmp_1.BASE then
                                                                        tbl_7.strict(tbl_32.checkbox)
                                                                    else
                                                                        defer(fn_80)
                                                                        tmp_5 = tbl_32.checkbox
                                                                        tmp_5.set_event(tmp_5, "setup_command", tmp_2)
                                                                        tmp_6 = tbl_32.checkbox
                                                                        tmp_6.set_event(tmp_6, "aim_fire", tmp_3)
                                                                        tmp_7 = tbl_32.checkbox
                                                                        tmp_7.set_event(tmp_7, "paint", tmp_4)
                                                                        tmp_8 = tbl_32.checkbox
                                                                        tmp_8.set_callback(tmp_8, function(a_2)
                                                                            if a_2.value then
                                                                                return
                                                                            end
                                                                            fn_79()
                                                                            fn_80()
                                                                            val_10 = nil
                                                                        end)
                                                                    end
                                                                end
                                                            end
                                                        end
                                                        do
                                                            local tbl_37 = {}
                                                            tmp_2 = tbl_9.other
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Aim Tools")
                                                            tbl_37.checkbox = tmp_3.depend(tmp_3, tbl_12.ragebot)
                                                            tbl_37.weapons = {}
                                                            local tbl_38 = {}
                                                            local tbl_39 = {}
                                                            local tbl_40 = {}
                                                            tbl_38.new = function(a_2, b, c)
                                                                tbl_39[#tbl_39 + 1] = b
                                                                tbl_40[b] = c
                                                            end
                                                            tbl_38.get_current_weapon = function(a_2, b)
                                                                local player_weapon = entity.get_player_weapon(b)
                                                                if player_weapon == nil then
                                                                    return
                                                                end
                                                                local v_4 = cond_14(player_weapon)
                                                                if v_4 then
                                                                    local console_name = v_4.console_name
                                                                    for k_2, v_19 in pairs(tbl_40) do
                                                                        if not (v_19 ~= nil) then
                                                                            break
                                                                        end
                                                                        if not v_19(console_name) then
                                                                            break
                                                                        end
                                                                        return tbl_37.weapons[k_2]
                                                                    end
                                                                    return
                                                                end
                                                            end
                                                            tbl_38.init_menu = function()
                                                                local other = tbl_9.other
                                                                local combobox = other.combobox(other, "\011\012<dot>  \rWeapon", tbl_39)
                                                                tbl_37.weapon = combobox.depend(combobox, tbl_37.checkbox, tbl_12.ragebot)
                                                                for _, v_4 in ipairs(tbl_39) do
                                                                    local tbl_2 = {}
                                                                    local checkbox_2 = tbl_37.checkbox
                                                                    local ragebot = tbl_12.ragebot
                                                                    tbl_2[1] = {[1] = tbl_37.weapon, [2] = v_4}
                                                                    tbl_2[2] = checkbox_2
                                                                    tbl_2[3] = ragebot
                                                                    tbl_37.weapons[v_4] = {}
                                                                    local v_19 = tbl_37.weapons[v_4]
                                                                    local tbl_11 = {}
                                                                    local other_2 = tbl_9.other
                                                                    local slider = other_2.slider(other_2, "\011\012<dot>  \0075a5a5aFFBody Aim  \rMin Health\n" .. v_4, 0, 101, 0, true, "hp", 1, {[0] = "Off", [101] = "Lethal"})
                                                                    tbl_11.min_health = slider.depend(slider, unpack(tbl_2))
                                                                    local other_3 = tbl_9.other
                                                                    local slider_2 = other_3.slider(other_3, "\011\012<dot>  \0075a5a5aFFBody Aim  \rAfter Missed Shots\n" .. v_4, 0, 10, 0, true, "x", 1, {[0] = "Off"})
                                                                    tbl_11.after_missed_shots = slider_2.depend(slider_2, unpack(tbl_2))
                                                                    v_19.force_body_aim = tbl_11
                                                                    local v_193 = tbl_37.weapons[v_4]
                                                                    local tbl_112 = {}
                                                                    local other_4 = tbl_9.other
                                                                    local slider_3 = other_4.slider(other_4, "\011\012<dot>  \0075a5a5aFFSafe Points  \rMin Health\n" .. v_4, 0, 101, 0, true, "hp", 1, {[0] = "Off", [101] = "Lethal"})
                                                                    tbl_112.min_health = slider_3.depend(slider_3, unpack(tbl_2))
                                                                    local other_5 = tbl_9.other
                                                                    local slider_4 = other_5.slider(other_5, "\011\012<dot>  \0075a5a5aFFSafe Points  \rAfter Missed Shots\n" .. v_4, 0, 10, 0, true, "x", 1, {[0] = "Off"})
                                                                    tbl_112.after_missed_shots = slider_4.depend(slider_4, unpack(tbl_2))
                                                                    v_193.force_safe_points = tbl_112
                                                                end
                                                            end
                                                            tmp_2 = tbl_38
                                                            tmp_2.new(tmp_2, "Scout", function(a_2)
                                                                return a_2 == "weapon_ssg08"
                                                            end)
                                                            tmp_2 = tbl_38
                                                            tmp_2.new(tmp_2, "Awp", function(a_2)
                                                                return a_2 == "weapon_awp"
                                                            end)
                                                            tmp_2 = tbl_38
                                                            tmp_2.new(tmp_2, "Auto Snipers", function(a_2)
                                                                local cond_16 = a_2 == "weapon_g3sg1"
                                                                if cond_16 then
                                                                    return cond_16
                                                                end
                                                                cond_16 = a_2 == "weapon_scar20"
                                                                return cond_16
                                                            end)
                                                            tmp_2 = tbl_38
                                                            tmp_2.new(tmp_2, "Revolver", function(a_2)
                                                                return a_2 == "weapon_revolver"
                                                            end)
                                                            tmp_2 = tbl_38
                                                            tmp_2.new(tmp_2, "Desert Eagle", function(a_2)
                                                                return a_2 == "weapon_deagle"
                                                            end)
                                                            tmp_2 = tbl_38
                                                            tmp_2.init_menu(tmp_2)
                                                            tbl_7.new("animtools", tbl_37)
                                                            local tbl_41 = {}
                                                            local function fn_103(a_2)
                                                                local target = a_2.target
                                                                if tbl_41[target] == nil then
                                                                    tbl_41[target] = 0
                                                                end
                                                                tbl_41[target] = tbl_41[target] + 1
                                                            end
                                                            local function fn_104()
                                                                client.update_player_list()
                                                                local local_player = tbl_13.local_player
                                                                if local_player == nil then
                                                                    return
                                                                end
                                                                local threat = tbl_13.threat
                                                                if threat == nil then
                                                                    return
                                                                end
                                                                local prop = entity.get_prop(threat, "m_iHealth")
                                                                if prop then
                                                                    local v_4 = tbl_38
                                                                    local current_weapon = v_4.get_current_weapon(v_4, local_player)
                                                                    if current_weapon == nil then
                                                                        return
                                                                    end
                                                                    local cond_16 = tbl_41[threat] or 0
                                                                    local value = current_weapon.force_body_aim.min_health.value
                                                                    local value_2 = current_weapon.force_body_aim.after_missed_shots.value
                                                                    local value_3 = current_weapon.force_safe_points.min_health.value
                                                                    local value_4 = current_weapon.force_safe_points.after_missed_shots.value
                                                                    local flag_26 = false
                                                                    if value == 101 or value_3 == 101 then
                                                                        local v_19 = fn_28(local_player, vector(client.eye_position()), 10)
                                                                        local v_193 = vector(entity.hitbox_position(threat, 3))
                                                                        local hit_entity, damage = client.trace_bullet(local_player, v_19.x, v_19.y, v_19.z, v_193.x, v_193.y, v_193.z)
                                                                        if prop <= damage then
                                                                            flag_26 = true
                                                                        end
                                                                    end
                                                                    local cond_17 = value >= prop
                                                                    if value == 101 then
                                                                        cond_17 = flag_26
                                                                    end
                                                                    if 0 < value_2 then
                                                                        local cond_18 = cond_17 or cond_16 >= value_2
                                                                        cond_17 = cond_18
                                                                    end
                                                                    local set = plist.set
                                                                    local v_194 = threat
                                                                    local str = "Override prefer body aim"
                                                                    local cond_19 = cond_17 and "Force" or "-"
                                                                    set(v_194, str, cond_19)
                                                                    local cond_20 = value_3 >= prop
                                                                    if value_3 == 101 then
                                                                        cond_20 = flag_26
                                                                    end
                                                                    if 0 < value_4 then
                                                                        local cond_21 = cond_20 or cond_16 >= value_4
                                                                        cond_20 = cond_21
                                                                    end
                                                                    local set_2 = plist.set
                                                                    local v_630 = threat
                                                                    local str_2 = "Override safe point"
                                                                    local cond_22 = cond_20 and "On" or "-"
                                                                    set_2(v_630, str_2, cond_22)
                                                                    return
                                                                end
                                                            end
                                                            local function fn_105()
                                                                tbl_41 = {}
                                                                for i_4 = 1, 64 do
                                                                    plist.set(i_4, "Override safe point", "-")
                                                                    plist.set(i_4, "Override prefer body aim", "-")
                                                                end
                                                            end
                                                            tmp_2 = function()
                                                                defer(fn_105)
                                                                local checkbox_2 = tbl_37.checkbox
                                                                checkbox_2.set_event(checkbox_2, "aim_miss", fn_103)
                                                                local checkbox_3 = tbl_37.checkbox
                                                                checkbox_3.set_event(checkbox_3, "net_update_end", fn_104)
                                                                local checkbox_4 = tbl_37.checkbox
                                                                checkbox_4.set_event(checkbox_4, "level_init", fn_105)
                                                                local checkbox_5 = tbl_37.checkbox
                                                                checkbox_5.set_event(checkbox_5, "round_start", fn_105)
                                                                local checkbox_6 = tbl_37.checkbox
                                                                checkbox_6.set_callback(checkbox_6, function(a_2)
                                                                    if a_2.value then
                                                                        return
                                                                    end
                                                                    fn_105()
                                                                end)
                                                                client.register_esp_flag("BA", 250, 80, 80, function(a_2)
                                                                    local value = tbl_37.checkbox.value
                                                                    if not value then
                                                                        return value
                                                                    end
                                                                    value = plist.get(a_2, "Override prefer body aim") == "Force"
                                                                    return value
                                                                end)
                                                                client.register_esp_flag("SP", 250, 80, 80, function(a_2)
                                                                    local value = tbl_37.checkbox.value
                                                                    if not value then
                                                                        return value
                                                                    end
                                                                    value = plist.get(a_2, "Override safe point") == "On"
                                                                    return value
                                                                end)
                                                            end
                                                            if cond_2 == tmp_1.BASE then
                                                                tbl_7.strict(tbl_37.checkbox)
                                                            else
                                                                tmp_2()
                                                            end
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Clan tag")
                                                            tmp_2 = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                            tbl_7.new("clantag", tmp_2)
                                                            local tbl_42 = {
                                                                [1] = "",
                                                                [2] = "6",
                                                                [3] = "e7",
                                                                [4] = "ev4",
                                                                [5] = "eva7",
                                                                [6] = "eval2",
                                                                [7] = "evala5",
                                                                [8] = "evalat3",
                                                                [9] = "evalate$",
                                                                [10] = "evalate.7",
                                                                [11] = "evalate.c9",
                                                                [12] = "evalate.co#",
                                                                [13] = "evalate.com",
                                                                [14] = "evalate.com",
                                                                [15] = "evalate.com",
                                                                [16] = "evalate.com",
                                                                [17] = "evalate.com",
                                                                [18] = "evalate.co#",
                                                                [19] = "evalate.c9",
                                                                [20] = "evalate.7",
                                                                [21] = "evalate$",
                                                                [22] = "evalat3",
                                                                [23] = "evala5",
                                                                [24] = "eval2",
                                                                [25] = "eva7",
                                                                [26] = "ev4",
                                                                [27] = "e7",
                                                                [28] = "6",
                                                                [29] = "",
                                                            }
                                                            local val_11 = nil
                                                            local function fn_106(a_2)
                                                                if a_2 == val_11 then
                                                                    return
                                                                end
                                                                val_11 = a_2
                                                                client.set_clan_tag(a_2)
                                                            end
                                                            tmp_3 = function()
                                                                fn_106("")
                                                            end
                                                            defer(tmp_3)
                                                            tmp_4 = tmp_2
                                                            tmp_4.set_callback(tmp_4, tmp_3)
                                                            tmp_3 = tmp_2
                                                            tmp_3.set_event(tmp_3, "net_update_end", function()
                                                                local val_26 = client.real_latency() / globals.tickinterval()
                                                                local val_27 = globals.tickcount() + val_26
                                                                fn_106(tbl_42[math.floor(math.fmod(val_27 / 17, #tbl_42)) + 1])
                                                            end)
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Shared logo")
                                                            tbl_7.new("shared_logo", tmp_3, tbl_12.appearance)
                                                            local v_275 = panorama.loadstring("        let _set_icon = function(entity_index, icon) {\n            let xuid = GameStateAPI.GetPlayerXuidStringFromEntIndex(entity_index);\n            let context_panel = $.GetContextPanel();\n            let ctx = context_panel.FindChildTraverse('ScoreboardContainer').FindChildTraverse('Scoreboard') || context_panel.FindChildTraverse('id-eom-scoreboard-container').FindChildTraverse('Scoreboard')\n            if (ctx == null)\n                return;\n\n            ctx.FindChildrenWithClassTraverse('sb-row').forEach(function(e) {\n                if (e.m_xuid != xuid)\n                    return false;\n\n                e.Children().forEach(function(child) {\n                    let attribute = child.GetAttributeString('data-stat', '');\n                    if (attribute != 'rank')\n                        return false;\n\n                    var image = child.FindChildTraverse('image');\n                    if (!image || !image.IsValid())\n                        return false;\n\n                    image.SetImage(icon === null ? '' : icon)\n                    return true;\n                })\n            })\n\n            return xuid;\n        }\n\n        return {\n            set_icon: _set_icon\n        }\n    ", "CSGOHud")()
                                                            local tbl_43 = {
                                                                ["NL Pro"] = "https://raw.githubusercontent.com/kissprince/evalate-shared-logo/refs/heads/main/nl-evalate-pro.png",
                                                                ["NL Base"] = "https://raw.githubusercontent.com/kissprince/evalate-shared-logo/refs/heads/main/nl-evalate.png",
                                                                ["NL Recode"] = "https://raw.githubusercontent.com/kissprince/evalate-shared-logo/refs/heads/main/nl-evalate-recode.png",
                                                                ["GS Legacy"] = "https://raw.githubusercontent.com/kissprince/evalate-shared-logo/refs/heads/main/gs-evalate-legacy.png",
                                                                ["GS Base"] = "https://raw.githubusercontent.com/kissprince/evalate-shared-logo/refs/heads/main/gs-evalate.png",
                                                                ["GS Pro"] = "https://raw.githubusercontent.com/kissprince/evalate-shared-logo/refs/heads/main/gs-debug-pro.png",
                                                                ["GS Debug"] = "https://raw.githubusercontent.com/kissprince/evalate-shared-logo/refs/heads/main/gs-evalate-debug.png",
                                                            }
                                                            local function fn_107()
                                                                for i_4 = 1, 64 do
                                                                    v_275.set_icon(i_4)
                                                                end
                                                            end
                                                            defer(fn_107)
                                                            tmp_2 = tmp_3
                                                            tmp_2.set_event(tmp_2, "net_update_end", function()
                                                                if globals.tickcount() % 64 ~= 0 then
                                                                    return
                                                                end
                                                                if val_3 then
                                                                    local tbl_2 = {}
                                                                    for _, v_4 in ipairs(val_3) do
                                                                        tbl_2[v_4.secret] = string.format("%s %s", v_4.script_cheat, v_4.script_build)
                                                                    end
                                                                    for i_4 = 1, 64 do
                                                                        local v_19 = fn_32(i_4)
                                                                        if v_19 then
                                                                            local v_193 = tbl_2[fn_3(v_19)]
                                                                            if v_193 then
                                                                                local v_194 = tbl_43[v_193]
                                                                                if v_194 then
                                                                                    v_275.set_icon(i_4, v_194)
                                                                                end
                                                                            end
                                                                        end
                                                                    end
                                                                    return
                                                                end
                                                            end)
                                                            tmp_2 = tmp_3
                                                            tmp_2.set_callback(tmp_2, function(a_2)
                                                                if a_2.value then
                                                                    return
                                                                end
                                                                fn_107()
                                                            end)
                                                        end
                                                        do
                                                            local tbl_44 = {}
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Voice state")
                                                            tbl_44.checkbox = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.combobox(tmp_2, "\n voice state selected", {[1] = "Unmute", [2] = "Mute"})
                                                            tbl_44.state = tmp_3.depend(tmp_3, tbl_44.checkbox, tbl_12.appearance)
                                                            tbl_7.new("voice_state", tbl_44)
                                                            local tbl_45 = {}
                                                            local tbl_46 = {
                                                                mute = vtable_bind("client.dll", "GameClientExports001", 2, "void(__thiscall*)(void*, int idx)"),
                                                                unmute = vtable_bind("client.dll", "GameClientExports001", 3, "void(__thiscall*)(void*, int idx)"),
                                                                is_muted = vtable_bind("client.dll", "GameClientExports001", 1, "bool(__thiscall*)(void*, int idx)"),
                                                            }
                                                            local function fn_108()
                                                                local local_player = tbl_13.local_player
                                                                if local_player then
                                                                    for i_4 = 1, 64 do
                                                                        if local_player ~= i_4 then
                                                                            local player_name = entity.get_player_name(i_4)
                                                                            if player_name then
                                                                                local format = string.format("%s::%s", player_name, i_4)
                                                                                if tbl_44.state.value == "Unmute" and tbl_46.is_muted(i_4) == true and tbl_45[format] ~= "unmuted" then
                                                                                    tbl_46.unmute(i_4)
                                                                                    tbl_45[format] = "unmuted"
                                                                                end
                                                                                if tbl_44.state.value == "Mute" and tbl_46.is_muted(i_4) == false and tbl_45[format] ~= "muted" then
                                                                                    tbl_46.mute(i_4)
                                                                                    tbl_45[format] = "muted"
                                                                                end
                                                                            end
                                                                        end
                                                                    end
                                                                    return
                                                                end
                                                            end
                                                            tmp_2 = function()
                                                                for i_4 = 1, 64 do
                                                                    tbl_46.unmute(i_4)
                                                                end
                                                            end
                                                            tmp_3 = tbl_44.checkbox
                                                            tmp_3.set_callback(tmp_3, tmp_2)
                                                            tmp_3 = tbl_44.checkbox
                                                            tmp_3.set_event(tmp_3, "shutdown", tmp_2)
                                                            tmp_3 = tbl_44.checkbox
                                                            tmp_3.set_event(tmp_3, "level_init", tmp_2)
                                                            tmp_2 = tbl_44.state
                                                            tmp_2.set_callback(tmp_2, fn_108)
                                                            tmp_2 = tbl_44.checkbox
                                                            tmp_2.set_event(tmp_2, "net_update_end", function()
                                                                if globals.tickcount() % 64 ~= 0 then
                                                                    return
                                                                end
                                                                fn_108()
                                                            end)
                                                            local tbl_47 = {}
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Client-side nickname")
                                                            tbl_47.checkbox = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.textbox(tmp_2, "client-side nickname text")
                                                            tbl_47.text = tmp_3.depend(tmp_3, tbl_47.checkbox, tbl_12.appearance)
                                                            tbl_7.new("client_nickname", tbl_47)
                                                            local cast = ffi.cast("uintptr_t**", (function(a_2, b, c)
                                                                local new_7 = ffi.new("char[1024]")
                                                                local n_36 = 0
                                                                for k_2, _ in string.gmatch(b, "..%s?") do
                                                                    if k_2 ~= "? " and k_2 ~= "?? " then
                                                                        new_7[n_36] = tonumber("0x" .. k_2)
                                                                    else
                                                                        new_7[n_36] = 204
                                                                    end
                                                                    n_36 = n_36 + 1
                                                                end
                                                                local cast_2 = ffi.cast("uintptr_t", client.find_signature(a_2, ffi.string(new_7)))
                                                                if not (c and tonumber(cast_2) ~= 0) then
                                                                    return cast_2
                                                                end
                                                                cast_2 = ffi.cast("uintptr_t", tonumber(cast_2) + c)
                                                                return cast_2
                                                            end)("engine.dll", "A1 ? ? ? ? 0F 28 C1 F3 0F 5C 80 ? ? ? ? F3 0F 11 45 ? A1 ? ? ? ? 56 85 C0 75 04 33 F6 EB 26 80 78 14 00 74 F6 8B 4D 08 33 D2 E8 ? ? ? ? 8B F0 85 F6", 1))
                                                            tmp_2 = ffi.typeof("        struct {\n            int64_t         unknown;\n            int64_t         steamID64;\n            char            szName[128];\n            int             userId;\n            char            szSteamID[20];\n            char            pad_0x00A8[0x10];\n            unsigned long   iSteamID;\n            char            szFriendsName[128];\n            bool            fakeplayer;\n            bool            ishltv;\n            unsigned int    customfiles[4];\n            unsigned char   filesdownloaded;\n        }\n    ")
                                                            local vtable_thunk_6 = vtable_thunk(11, ffi.typeof("$*(__thiscall*)(void*, int, int*)", tmp_2))
                                                            local function fn_109(a_2)
                                                                local local_player = tbl_13.local_player
                                                                if local_player then
                                                                    local v_4 = cast[0][0]
                                                                    if v_4 then
                                                                        local v_19 = ffi.cast("void***", v_4 + 21184)[0]
                                                                        if v_19 then
                                                                            local v_193 = vtable_thunk_6(v_19, local_player - 1, nil)
                                                                            if v_193 then
                                                                                if ffi.string(v_193[0].szName) == a_2 then
                                                                                    return
                                                                                end
                                                                                v_193[0].szName = ffi.new("char[128]", a_2)
                                                                                return
                                                                            end
                                                                            return
                                                                        end
                                                                        return
                                                                    end
                                                                    return
                                                                end
                                                            end
                                                            local function fn_110()
                                                                fn_109(getname())
                                                            end
                                                            tmp_2 = function()
                                                                local text_2 = tbl_47.text
                                                                local get = text_2.get(text_2)
                                                                if tbl_47.checkbox.value and 0 < #get then
                                                                    fn_109(get)
                                                                else
                                                                    fn_110()
                                                                end
                                                            end
                                                            if cond_2 == tmp_1.BASE then
                                                                tbl_7.strict(tbl_47.checkbox)
                                                            else
                                                                defer(fn_110)
                                                                tmp_3 = tbl_47.checkbox
                                                                tmp_3.set_event(tmp_3, "net_update_end", tmp_2)
                                                                tmp_4 = tbl_47.checkbox
                                                                tmp_4.set_callback(tmp_4, function(a_2)
                                                                    if a_2.value then
                                                                        return
                                                                    end
                                                                    fn_110()
                                                                end)
                                                            end
                                                            local tbl_48 = {}
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Console color")
                                                            tbl_48.checkbox = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.color_picker(tmp_2, "console color picker", 56, 56, 56, 153)
                                                            tbl_48.color = tmp_3.depend(tmp_3, tbl_48.checkbox, tbl_12.appearance)
                                                            tbl_7.new("console_color", tbl_48)
                                                            local vtable_bind_8 = vtable_bind("engine.dll", "VEngineClient014", 11, "bool(__thiscall*)(void*)")
                                                            local tbl_49 = {}
                                                            local tbl_50 = {
                                                                [1] = "vgui_white",
                                                                [2] = "vgui/hud/800corner1",
                                                                [3] = "vgui/hud/800corner2",
                                                                [4] = "vgui/hud/800corner3",
                                                                [5] = "vgui/hud/800corner4",
                                                            }
                                                            local val_12 = nil
                                                            local function fn_111(a_2, b, c, d)
                                                                if not vtable_bind_8() then
                                                                    d = 255
                                                                    c = 255
                                                                    b = 255
                                                                    a_2 = 255
                                                                end
                                                                local val_26 = a_2 + b + c + d
                                                                if val_12 == val_26 then
                                                                    return
                                                                end
                                                                for _, v_4 in pairs(tbl_49) do
                                                                    local v_19 = v_4
                                                                    v_19.alpha_modulate(v_19, d)
                                                                    local v_193 = v_4
                                                                    v_193.color_modulate(v_193, a_2, b, c)
                                                                end
                                                                val_12 = val_26
                                                            end
                                                            tmp_2 = function()
                                                                fn_111(255, 255, 255, 255)
                                                            end
                                                            ;(function()
                                                                tbl_49 = {}
                                                                for _, v_4 in ipairs(tbl_50) do
                                                                    local material = materialsystem.find_material(v_4)
                                                                    if material == nil then
                                                                        local materials = materialsystem.find_materials(v_4)
                                                                        if materials then
                                                                            material = materials[1]
                                                                        end
                                                                    end
                                                                    if material ~= nil then
                                                                        tbl_49[v_4] = material
                                                                    end
                                                                end
                                                            end)()
                                                            defer(tmp_2)
                                                            tmp_3 = tbl_48.checkbox
                                                            tmp_3.set_callback(tmp_3, tmp_2)
                                                            tmp_2 = tbl_48.checkbox
                                                            tmp_2.set_event(tmp_2, "paint_ui", function()
                                                                local color = tbl_48.color
                                                                local get, get_2, get_3, get_4 = color.get(color)
                                                                fn_111(get, get_2, get_3, get_4)
                                                            end)
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Console filter")
                                                            local depend_3 = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                            tbl_7.new("console_filter", depend_3)
                                                            tmp_2 = cvar.con_filter_text
                                                            tmp_2.set_string(tmp_2, "[gamesense]")
                                                            local con_filter_enable = cvar.con_filter_enable
                                                            defer(function()
                                                                local con_filter_enable_2 = cvar.con_filter_enable
                                                                con_filter_enable_2.set_int(con_filter_enable_2, 0)
                                                            end)
                                                            tmp_2 = depend_3
                                                            tmp_2.set_event(tmp_2, "pre_render", function()
                                                                local cond_16 = depend_3.value and 1 or 0
                                                                if con_filter_enable:get_int() == cond_16 then
                                                                    return
                                                                end
                                                                local v_4 = con_filter_enable
                                                                v_4.set_int(v_4, cond_16)
                                                            end)
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Edge stop", 0)
                                                        end
                                                        do
                                                            local depend_4 = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                            tbl_7.new("edge_stop", depend_4)
                                                            local tbl_51 = {}
                                                            for i_2 = -16, 16, 8 do
                                                                for j = -16, 16, 8 do
                                                                    tbl_51[#tbl_51 + 1] = {[1] = i_2, [2] = j}
                                                                end
                                                            end
                                                            local val_13 = #tbl_51
                                                            local function fn_112(a_2, b, c, d)
                                                                local val_26 = nil
                                                                for i_4 = 1, val_13 do
                                                                    local val_27 = b + tbl_51[i_4][1]
                                                                    local val_28 = c + tbl_51[i_4][2]
                                                                    local trace_line = client.trace_line(a_2, val_27, val_28, d, val_27, val_28, d - 18)
                                                                    if trace_line < 1 then
                                                                        local val_29 = d - trace_line * 18
                                                                        if not val_26 or val_26 < val_29 then
                                                                            val_26 = val_29
                                                                        end
                                                                    end
                                                                end
                                                                if val_26 then
                                                                    return true, val_26
                                                                end
                                                                local n_36 = 0
                                                                local val_30 = nil
                                                                for i_5 = 1, val_13 do
                                                                    local val_31 = b + tbl_51[i_5][1]
                                                                    local val_32 = c + tbl_51[i_5][2]
                                                                    local trace_line_2 = client.trace_line(a_2, val_31, val_32, d + 18, val_31, val_32, d)
                                                                    if trace_line_2 < 1 then
                                                                        n_36 = n_36 + 1
                                                                        local val_33 = d + 18 - trace_line_2 * 18
                                                                        if not val_30 or val_30 < val_33 then
                                                                            val_30 = val_33
                                                                        end
                                                                    end
                                                                end
                                                                if 5 <= n_36 then
                                                                    return true, val_30
                                                                end
                                                                return false, d
                                                            end
                                                            local function fn_113(a_2, b, c, d, e, f, g, h, p9, p10)
                                                                if g then
                                                                    local sqrt = math.sqrt(e * e + f * f)
                                                                    if 0.01 < sqrt then
                                                                        local cond_16 = sqrt < 80 and 80 or sqrt
                                                                        local val_26 = math.max(0, sqrt - cond_16 * 5.2 * p10) / sqrt
                                                                        e = e * val_26
                                                                        f = f * val_26
                                                                    end
                                                                end
                                                                local sqrt_2 = math.sqrt(h * h + p9 * p9)
                                                                if 0.01 < sqrt_2 then
                                                                    local min = math.min(sqrt_2, 250)
                                                                    local val_27 = h / sqrt_2
                                                                    local val_28 = p9 / sqrt_2
                                                                    local val_29 = min - (e * val_27 + f * val_28)
                                                                    if 0 < val_29 then
                                                                        local val_30 = 5.5 * min * p10
                                                                        if val_29 < val_30 then
                                                                            val_30 = val_29
                                                                        end
                                                                        e = e + val_30 * val_27
                                                                        f = f + val_30 * val_28
                                                                    end
                                                                end
                                                                local val_31 = b + e * p10
                                                                local val_32 = c + f * p10
                                                                local ret, ret_2 = fn_112(a_2, val_31, val_32, d)
                                                                return e, f, val_31, val_32, ret_2, ret
                                                            end
                                                            tmp_2 = function(a_2)
                                                                if depend_4.hotkey:get() then
                                                                    local local_player = entity.get_local_player()
                                                                    if local_player then
                                                                        local prop = entity.get_prop(local_player, "m_fFlags")
                                                                        if bit.band(prop, 1) ~= 1 then
                                                                            return
                                                                        end
                                                                        local x, y, z = entity.get_origin(local_player)
                                                                        local prop_2, prop_2_2 = entity.get_prop(local_player, "m_vecVelocity")
                                                                        local pitch, yaw = client.camera_angles()
                                                                        local rad = math.rad(yaw)
                                                                        local cos = math.cos(rad)
                                                                        local sin = math.sin(rad)
                                                                        local val_26 = cos * a_2.forwardmove + sin * a_2.sidemove
                                                                        local val_27 = sin * a_2.forwardmove - cos * a_2.sidemove
                                                                        local tickinterval = globals.tickinterval()
                                                                        local v_4 = x
                                                                        local v_19 = y
                                                                        local v_193 = z
                                                                        local v_194 = prop_2
                                                                        local v_630 = prop_2_2
                                                                        local flag_26 = true
                                                                        local flag_27 = false
                                                                        for i_4 = 1, 8 do
                                                                            local ret, ret_2, ret_3, ret_4, ret_5, ret_6 = fn_113(local_player, v_4, v_19, v_193, v_194, v_630, flag_26, val_26, val_27, tickinterval)
                                                                            flag_26 = ret_6
                                                                            v_193 = ret_5
                                                                            v_19 = ret_4
                                                                            v_4 = ret_3
                                                                            v_630 = ret_2
                                                                            v_194 = ret
                                                                            if flag_26 then
                                                                                break
                                                                            end
                                                                            flag_27 = true
                                                                        end
                                                                        if flag_27 then
                                                                            if 20 < math.sqrt(prop_2 * prop_2 + prop_2_2 * prop_2_2) then
                                                                                local val_28 = prop_2 * cos + prop_2_2 * sin
                                                                                local val_29 = prop_2 * sin - prop_2_2 * cos
                                                                                local cond_16 = val_28 > 0 and -450 or val_28 < 0 and 450 or 0
                                                                                a_2.forwardmove = cond_16
                                                                                local cond_17 = val_29 > 0 and -450 or val_29 < 0 and 450 or 0
                                                                                a_2.sidemove = cond_17
                                                                            else
                                                                                a_2.forwardmove = 0
                                                                                a_2.sidemove = 0
                                                                            end
                                                                            return
                                                                        end
                                                                        return
                                                                    end
                                                                    return
                                                                end
                                                            end
                                                            if cond_2 == tmp_1.BASE then
                                                                tbl_7.strict(depend_4)
                                                            else
                                                                tmp_3 = depend_4
                                                                tmp_3.set_event(tmp_3, "setup_command", tmp_2)
                                                            end
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Fast ladder")
                                                            tmp_2 = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                            tbl_7.new("fast_ladder", tmp_2)
                                                            tmp_3 = tmp_2
                                                            tmp_3.set_event(tmp_3, "setup_command", function(a_2)
                                                                local local_player = tbl_13.local_player
                                                                if local_player and tbl_13.is_valid then
                                                                    if entity.get_prop(local_player, "m_MoveType") ~= 9 then
                                                                        return
                                                                    end
                                                                    if 0 < a_2.forwardmove then
                                                                        if a_2.pitch < 45 then
                                                                            a_2.pitch = 89
                                                                            a_2.in_moveright = 1
                                                                            a_2.in_moveleft = 0
                                                                            a_2.in_forward = 0
                                                                            a_2.in_back = 1
                                                                            if a_2.sidemove == 0 then
                                                                                a_2.yaw = a_2.yaw + 90
                                                                            end
                                                                            if a_2.sidemove < 0 then
                                                                                a_2.yaw = a_2.yaw + 150
                                                                            end
                                                                            if 0 < a_2.sidemove then
                                                                                a_2.yaw = a_2.yaw + 30
                                                                            end
                                                                        end
                                                                    else
                                                                        if not (a_2.forwardmove < 0) then
                                                                            return
                                                                        end
                                                                        a_2.pitch = 89
                                                                        a_2.in_moveleft = 1
                                                                        a_2.in_moveright = 0
                                                                        a_2.in_forward = 1
                                                                        a_2.in_back = 0
                                                                        if a_2.sidemove == 0 then
                                                                            a_2.yaw = a_2.yaw + 90
                                                                        end
                                                                        if 0 < a_2.sidemove then
                                                                            a_2.yaw = a_2.yaw + 150
                                                                        end
                                                                        if not (a_2.sidemove < 0) then
                                                                            return
                                                                        end
                                                                        a_2.yaw = a_2.yaw + 30
                                                                    end
                                                                    return
                                                                end
                                                            end)
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Hands in scope")
                                                            tmp_2 = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                            tbl_7.new("hands_in_scope", tmp_2)
                                                            local fov_cs_debug = cvar.fov_cs_debug
                                                            local function fn_114()
                                                                local v_4 = fov_cs_debug
                                                                v_4.set_int(v_4, 0)
                                                            end
                                                            defer(fn_114)
                                                            tmp_3 = tmp_2
                                                            tmp_3.set_event(tmp_3, "shutdown", fn_114)
                                                            tmp_3 = tmp_2
                                                            tmp_3.set_event(tmp_3, "paint_ui", function()
                                                                local v_4 = fov_cs_debug
                                                                v_4.set_int(v_4, 90)
                                                            end)
                                                            tmp_3 = tmp_2
                                                            tmp_3.set_callback(tmp_3, function(a_2)
                                                                if a_2.value then
                                                                    return
                                                                end
                                                                fn_114()
                                                            end)
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Drop grenades", 0)
                                                            local depend_5 = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                            tbl_7.new("drop_grenades", depend_5)
                                                            local tbl_52 = {
                                                                CMolotovGrenade = "weapon_molotov",
                                                                CIncendiaryGrenade = "weapon_incgrenade",
                                                                CHEGrenade = "weapon_hegrenade",
                                                                CSmokeGrenade = "weapon_smokegrenade",
                                                            }
                                                            local flag_9 = false
                                                            tmp_2 = function(a_2)
                                                                if depend_5.hotkey:get() then
                                                                    local local_player = tbl_13.local_player
                                                                    if local_player and tbl_13.is_valid then
                                                                        a_2.in_use = 1
                                                                        if not flag_9 then
                                                                            for i_4 = 0, 63 do
                                                                                local prop = entity.get_prop(local_player, "m_hMyWeapons", i_4)
                                                                                if prop then
                                                                                    local v_4 = tbl_52[entity.get_classname(prop)]
                                                                                    if v_4 then
                                                                                        client.delay_call(0.02, function()
                                                                                            client.exec("use " .. v_4 .. "; drop")
                                                                                        end)
                                                                                    end
                                                                                end
                                                                            end
                                                                        end
                                                                    else
                                                                        return
                                                                    end
                                                                end
                                                                local hotkey = depend_5.hotkey
                                                                flag_9 = hotkey.get(hotkey)
                                                            end
                                                            if cond_2 == tmp_1.BASE then
                                                                tbl_7.strict(depend_5)
                                                            else
                                                                tmp_3 = depend_5
                                                                tmp_3.set_event(tmp_3, "setup_command", tmp_2)
                                                            end
                                                            tmp_2 = tbl_9.fakelag
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Reveal enemy chat")
                                                            tmp_2 = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                            tbl_7.new("chat_revealer", tmp_2)
                                                            tmp_3 = function(a_2)
                                                                if entity.is_enemy(a_2.entity) and a_2.teamonly then
                                                                    client.delay_call(0.2, function()
                                                                        local player_resource = entity.get_player_resource()
                                                                        local prop = entity.get_prop(player_resource, "m_iTeam", a_2.entity)
                                                                        local prop_2 = entity.get_prop(a_2.entity, "m_szLastPlaceName")
                                                                        local is_alive = entity.is_alive(a_2.entity)
                                                                        local format = string.format
                                                                        local str = "Cstrike_Chat_%s_%s"
                                                                        local cond_16 = prop == 2 and "T" or "CT"
                                                                        local cond_17 = is_alive and "Loc" or "Dead"
                                                                        local v_4 = format(str, cond_16, cond_17)
                                                                        local v_19 = cond_10
                                                                        local cond_18 = prop_2 ~= "" and prop_2 or "UI_Unknown"
                                                                        local v_193 = v_19(cond_18)
                                                                        local v_194 = cond_10(v_4, {s1 = a_2.name, s2 = a_2.text, s3 = v_193})
                                                                        cond_5.print_player(a_2.entity, v_194)
                                                                    end)
                                                                    return
                                                                end
                                                            end
                                                            if cond_2 == tmp_1.BASE then
                                                                tbl_7.strict(tmp_2)
                                                            else
                                                                tmp_4 = tmp_2
                                                                tmp_4.set_event(tmp_4, "player_chat", tmp_3)
                                                            end
                                                            local tbl_53 = {}
                                                            tmp_2 = tbl_9.other
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Buy bot")
                                                            tbl_53.checkbox = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                            tmp_2 = tbl_9.other
                                                            tmp_3 = tmp_2.combobox(tmp_2, "\nBuy Bot Primary", {[1] = "None", [2] = "Awp", [3] = "Auto", [4] = "Scout"})
                                                            tbl_53.primary = tmp_3.depend(tmp_3, tbl_53.checkbox, tbl_12.appearance)
                                                            tmp_2 = tbl_9.other
                                                            tmp_3 = tmp_2.combobox(tmp_2, "\nBuy Bot Secondary", {[1] = "None", [2] = "Heavy Pistol", [3] = "Light Pistol", [4] = "P250", [5] = "Berettas"})
                                                            tbl_53.secondary = tmp_3.depend(tmp_3, tbl_53.checkbox, tbl_12.appearance)
                                                            tmp_2 = tbl_9.other
                                                            tmp_3 = tmp_2.multiselect(tmp_2, "\nBuy Bot Utility", {
                                                                [1] = "Kevlar + Helmet",
                                                                [2] = "Defuser",
                                                                [3] = "Zeus",
                                                                [4] = "Grenade",
                                                                [5] = "Molotov",
                                                                [6] = "Smoke",
                                                                [7] = "Flashbang",
                                                                [8] = "Decoy",
                                                            })
                                                            tbl_53.utility = tmp_3.depend(tmp_3, tbl_53.checkbox, tbl_12.appearance)
                                                            tbl_7.new("buy_bot", tbl_53)
                                                            local tbl_54 = {
                                                                Awp = "awp",
                                                                Auto = "scar20",
                                                                Scout = "ssg08",
                                                                P250 = "p250",
                                                                Berettas = "elite",
                                                                ["Heavy Pistol"] = "deagle",
                                                                ["Light Pistol"] = "tec9",
                                                                ["Kevlar + Helmet"] = "vesthelm",
                                                                Defuser = "defuser",
                                                                Zeus = "taser",
                                                                Grenade = "hegrenade",
                                                                Molotov = "molotov",
                                                                Smoke = "smokegrenade",
                                                                Flashbang = "flashbang",
                                                                Decoy = "decoy",
                                                            }
                                                            local function fn_115()
                                                                local local_player = tbl_13.local_player
                                                                local prop = entity.get_prop(local_player, "m_iAccount")
                                                                if local_player and prop and not (prop <= 800) then
                                                                    local primary = tbl_53.primary
                                                                    local get = primary.get(primary)
                                                                    local utility = tbl_53.utility
                                                                    local get_2 = utility.get(utility)
                                                                    local secondary = tbl_53.secondary
                                                                    local get_3 = secondary.get(secondary)
                                                                    local tbl_2 = {}
                                                                    if get ~= "None" then
                                                                        tbl_2[#tbl_2 + 1] = "buy " .. tbl_54[get]
                                                                    end
                                                                    if get_3 ~= "None" then
                                                                        tbl_2[#tbl_2 + 1] = "buy " .. tbl_54[get_3]
                                                                    end
                                                                    if 0 < #get_2 then
                                                                        for _, v_4 in ipairs(get_2) do
                                                                            tbl_2[#tbl_2 + 1] = "buy " .. tbl_54[v_4]
                                                                        end
                                                                    end
                                                                    if not (0 < #tbl_2) then
                                                                        return
                                                                    end
                                                                    local concat = table.concat(tbl_2, "; ")
                                                                    local function fn_162()
                                                                        client.exec(concat)
                                                                    end
                                                                    fn_162()
                                                                    client.delay_call(0.2, fn_162)
                                                                    return
                                                                end
                                                            end
                                                            tmp_2 = tbl_53.checkbox
                                                            tmp_2.set_callback(tmp_2, function(a_2)
                                                                if not a_2.value then
                                                                    return
                                                                end
                                                                fn_115()
                                                            end)
                                                            tmp_2 = tbl_53.checkbox
                                                            tmp_2.set_event(tmp_2, "player_spawn", function(a_2)
                                                                if tbl_13.local_player == client.userid_to_entindex(a_2.userid) then
                                                                    fn_115()
                                                                    return
                                                                end
                                                            end)
                                                        end
                                                        do
                                                            local tbl_55 = {}
                                                            tmp_2 = tbl_9.other
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Trashtalk")
                                                            tbl_55.checkbox = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                            tmp_2 = tbl_9.other
                                                            tmp_3 = tmp_2.multiselect(tmp_2, "\ntrashtalk events", {[1] = "On kill", [2] = "On death"})
                                                            tbl_55.events = tmp_3.depend(tmp_3, tbl_55.checkbox, tbl_12.appearance)
                                                            tmp_2 = tbl_9.other
                                                            tmp_3 = tmp_2.combobox(tmp_2, "\ntrashtalk style", {[1] = "Simple", [2] = "Russian", [3] = "English"})
                                                            tbl_55.style = tmp_3.depend(tmp_3, tbl_55.checkbox, tbl_12.appearance)
                                                            tbl_7.new("trash talk", tbl_55)
                                                            local tbl_56 = {
                                                                Simple = {on_kill = {[1] = "1"}, on_death = {}},
                                                                Russian = {
                                                                    on_kill = {
                                                                        [1] = "deported by ICE 🛂",
                                                                        [2] = "санкции вступили в силу",
                                                                        [3] = "★彡 𝓢𝓐𝓝𝓒𝓣𝓘𝓞𝓝𝓔𝓓 ★彡",
                                                                        [4] = "✪ 𝙄𝘾𝙀 𝘿𝙄𝘿 𝙏𝙃𝙄𝙎 ✪",
                                                                        [5] = "🇺🇸 𝙑𝙄𝙎𝘼 𝘿𝙀𝙉𝙄𝙀𝘿 🇺🇸",
                                                                        [6] = "★ 𝙙𝙚𝙥𝙤𝙧𝙩𝙚𝙙. 𝙨𝙖𝙣𝙘𝙩𝙞𝙤𝙣𝙚𝙙. 𝙤𝙬𝙣𝙚𝙙 𝙗𝙮 𝙚𝙫𝙖𝙡𝙖𝙩𝙚. ★",
                                                                        [7] = "(っ◔◡◔)っ ♥ trashed by evalate ♥",
                                                                        [8] = "ミ★ 𝓮𝓿𝓪𝓵𝓪𝓽𝓮 𝒌𝒊𝒍𝒍𝒆𝒅 𝒚𝒐𝒖. 𝒂𝒈𝒂𝒊𝒏. ★彡",
                                                                        [9] = "братан, ливни уже, не мучь клавиатуру",
                                                                        [10] = "обнял, поцеловал, убил, заскринил",
                                                                        [11] = {[1] = "это было заказное убийство", [2] = "спонсор: evalate.com"},
                                                                        [12] = "скиньте мне 500 баксов на дайсон",
                                                                        [13] = "НЕНЕНЕ ПАРНИ evalate на скит релизнулся это имба",
                                                                        [14] = "ez for gamesense & evalate.com",
                                                                        [15] = "Вы все тут десинкджойнеры",
                                                                        [16] = {[1] = "Сегодня у да бейби концерт", [2] = "Кто пойдёт со мной"},
                                                                        [17] = "ミ★ 𝘦𝘷𝘢𝘭𝘢𝘵𝘦 𝘬𝘪𝘭𝘭𝘦𝘥 𝘺𝘰𝘶. ★彡",
                                                                        [18] = "(っ◔◡◔)っ ♥ venomeнально ♥",
                                                                        [19] = "evalate.com/leaderboard",
                                                                        [20] = "я на первом месте чекай  evalate.com/leaderboard",
                                                                        [21] = "ты видел мои огромные яйца?!?!?!?!...",
                                                                        [22] = "вх рипнулось сори что убил",
                                                                        [23] = "вся консоль в твоих смертях",
                                                                        [24] = {[1] = "такой тупорылый", [2] = "я вахуе"},
                                                                        [25] = "ибо нехуй тебе тыркать по клавиатуре и надеется на удачу",
                                                                        [26] = "ха, обезьянка, убил тебя",
                                                                        [27] = {[1] = "иди диспутни свою хуйню", [2] = "не бустит тебя"},
                                                                        [28] = "тебе время для триал версии evalate выдать или что?",
                                                                        [29] = "♛ 𝐎𝐖𝐍𝐄𝐃 𝐁𝐘 𝐄𝐕𝐀𝐋𝐀𝐓𝐄 𝐋𝐔𝐎 ♛",
                                                                        [30] = {[1] = "моча твоя луа, гетни 𝒆𝒗𝒂𝒍𝒂𝒕𝒆", [2] = "если конечно денег хватит хахахаа)"},
                                                                        [31] = "у тебя лаги или ты по жизни такой медленный?",
                                                                        [32] = "Ты стреляешь как моя бабуля, а она слепая!",
                                                                        [33] = "во дебил умер опять",
                                                                        [34] = "ахахаха у тебя хоть циферок в сбере на евалейт хватит?",
                                                                        [35] = "братан я с беткой евалейта на скит бегаю, это такая имба...",
                                                                        [36] = "куда ты мусор пикаешь меня",
                                                                        [37] = "мне теперь руки помыть надо, кровь такой бездарности попала на меня",
                                                                        [38] = "это было заказное убийство",
                                                                        [39] = {
                                                                            [1] = "насколько надо играть с дерьмом, чтобы тебя даже скит тапал?",
                                                                            [2] = "с евалейтом у тебя такого не будет",
                                                                        },
                                                                    },
                                                                    on_death = {
                                                                        [1] = "★ 𝙫𝙥𝙣 𝙙𝙞𝙨𝙘𝙤𝙣𝙣𝙚𝙘𝙩𝙚𝙙 ★",
                                                                        [2] = "трамп твитнул в неподходящий момент, я читал ленту",
                                                                        [3] = "админы, гляньте логи, тут читак какой-то",
                                                                        [4] = "★彡 𝓛𝓤𝓒𝓚𝓨 𝓢𝓗𝓞𝓣 ★彡",
                                                                        [5] = "(╥﹏╥) ну как так-то…",
                                                                        [6] = {[1] = "все", [2] = "я наигрался бб", [3] = "поехал в масажку"},
                                                                        [7] = {[1] = "подсос ебаный", [2] = "а теперь думай, это я пишу или трештолк", [3] = "хуеглот блядь"},
                                                                        [8] = {[1] = "ну не не", [2] = "ну такой пидорас меня убил"},
                                                                        [9] = "ну фу блять",
                                                                        [10] = "ну ебанат блядь",
                                                                        [11] = "ну маму ебал ты как убил меня",
                                                                        [12] = "фу блядота с нлом убивает опять",
                                                                        [13] = "а тимейт как всегда на Б",
                                                                        [14] = "КАК ТЫ ТУТ ВЫСТРЕЛИЛ ДАУН",
                                                                        [15] = "это ты сколько кнопок прожал чтобы убить меня?",
                                                                        [16] = "это в сколько тиков?",
                                                                        [17] = "𝐞𝐛𝐚𝐧𝐚𝐭...",
                                                                        [18] = "потужно",
                                                                        [19] = "ты так кемперишь что пора уже палатку ставить",
                                                                        [20] = "урод",
                                                                        [21] = {[1] = "долбаеб фейк флик вжал и ходит", [2] = "ебаната кусок"},
                                                                        [22] = "чит еще не научился предиктить мувы такого долбаеба",
                                                                        [23] = {[1] = "тупой хуесос", [2] = "", [3] = "", [4] = "а теперь думай, это трештолк пишет или я"},
                                                                        [24] = "ебаный мусор нахуй ты пикаешь",
                                                                        [25] = {[1] = "легенда блядь", [2] = "харош"},
                                                                        [26] = {[1] = "сука ебать ты ахуенный", [2] = "прошу скинь свой конфиг"},
                                                                        [27] = {[1] = "НУ ВЫ ПОСМОТРИТЕ", [2] = "НУ ЕМУ ПОЕБАТЬ ЧТО Я 2 ЧАСА АНТИАИМКИ КРУТИЛ"},
                                                                    },
                                                                },
                                                                English = {
                                                                    on_kill = {
                                                                        [1] = "ミ★ 𝘦𝘷𝘢𝘭𝘢𝘵𝘦 𝘬𝘪𝘭𝘭𝘦𝘥 𝘺𝘰𝘶. ★彡",
                                                                        [2] = "evalate.com/leaderboard",
                                                                        [3] = "Bruh, you aiming or praying?",
                                                                        [4] = "Is your mouse broken or are you just that bad?",
                                                                        [5] = "Choose your excuse: 1.Lags | 2.New mouse | 3.Low FPS | 4.Low team | 5.Hacker | 6.Lucker | 7.Smurf | 8.Hitbox | 9.Tickrate",
                                                                        [6] = "ez",
                                                                        [7] = "𝒕𝒖𝒓𝒏 𝒆𝒗𝒆𝒓𝒚 𝒎𝒂𝒕𝒄𝒉 𝒊𝒏𝒕𝒐 𝒚𝒐𝒖𝒓 𝒉𝒊𝒈𝒉𝒍𝒊𝒈𝒉𝒕 𝒓𝒆𝒆𝒍 𝒘𝒊𝒕𝒉 𝒆𝒗𝒂𝒍𝒂𝒕𝒆",
                                                                        [8] = "♛ 𝐎𝐖𝐍𝐄𝐃 𝐁𝐘 𝐄𝐕𝐀𝐋𝐀𝐓𝐄 𝐋𝐔𝐎 ♛",
                                                                        [9] = "bruh, your aim is like a potato on a spin cycle",
                                                                        [10] = "you sure you're not playing with your feet?",
                                                                        [11] = "are you lagging, or just naturally slow?",
                                                                        [12] = "you aim like my grandma, and she's blind!",
                                                                    },
                                                                    on_death = {
                                                                        [1] = "my ragebot wasnt on",
                                                                        [2] = "mcdonalds resolver",
                                                                        [3] = {[1] = "hell nah", [2] = "fucking nigger", [3] = "killed me"},
                                                                    },
                                                                },
                                                            }
                                                            local function fn_116(a_2, b)
                                                                client.delay_call(a_2, function()
                                                                    client.exec("say " .. b)
                                                                end)
                                                            end
                                                            local function fn_117(a_2)
                                                                local n_36 = 3
                                                                if type(a_2) ~= "string" then
                                                                    for _, v_4 in ipairs(a_2) do
                                                                        fn_116(n_36, v_4)
                                                                        n_36 = n_36 + 3
                                                                    end
                                                                    return
                                                                end
                                                                return fn_116(n_36, a_2)
                                                            end
                                                            local function fn_118(a_2)
                                                                local v_4 = tbl_56[tbl_55.style.value]
                                                                if v_4 then
                                                                    local v_19 = v_4[a_2]
                                                                    if v_19 and not (#v_19 < 1) then
                                                                        local v_193 = v_19[client.random_int(1, #v_19)]
                                                                        if v_193 then
                                                                            fn_117(v_193)
                                                                            return
                                                                        end
                                                                        return
                                                                    end
                                                                    return
                                                                end
                                                            end
                                                            tmp_2 = tbl_55.checkbox
                                                            tmp_2.set_event(tmp_2, "player_death", function(a_2)
                                                                local userid_to_entindex = client.userid_to_entindex(a_2.attacker)
                                                                local userid_to_entindex_2 = client.userid_to_entindex(a_2.userid)
                                                                local local_player = tbl_13.local_player
                                                                if tbl_55.events:get("On death") and userid_to_entindex ~= local_player and userid_to_entindex_2 == local_player then
                                                                    fn_118("on_death")
                                                                end
                                                                if not (tbl_55.events:get("On kill") and userid_to_entindex == local_player and userid_to_entindex_2 ~= local_player) then
                                                                    return
                                                                end
                                                                fn_118("on_kill")
                                                            end)
                                                            local tbl_57 = {}
                                                            tmp_2 = tbl_9.other
                                                            tmp_3 = tmp_2.checkbox(tmp_2, "Anim. breaker")
                                                            tbl_57.checkbox = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                            tmp_2 = tbl_9.other
                                                            tmp_3 = tmp_2.combobox(tmp_2, "\nanim breaker air", {[1] = "None", [2] = "Static", [3] = "Walking"})
                                                            tbl_57.air = tmp_3.depend(tmp_3, tbl_57.checkbox, tbl_12.appearance)
                                                            tmp_2 = tbl_9.other
                                                            tmp_3 = tmp_2.combobox(tmp_2, "\nanim breaker groud", {[1] = "None", [2] = "Slide", [3] = "Shake", [4] = "Walking"})
                                                            tbl_57.ground = tmp_3.depend(tmp_3, tbl_57.checkbox, tbl_12.appearance)
                                                            tmp_2 = tbl_9.other
                                                            tmp_3 = tmp_2.multiselect(tmp_2, "\nanim breaker other", {[1] = "Flashed", [2] = "Move lean", [3] = "Landing pitch", [4] = "Static creeping"})
                                                            tbl_57.other = tmp_3.depend(tmp_3, tbl_57.checkbox, tbl_12.appearance)
                                                            tmp_2 = tbl_9.other
                                                            tmp_3 = tmp_2.slider(tmp_2, "\011\012<dot>  \rLean weight", 0, 100, 100, true, "%")
                                                            tbl_57.move_lean = tmp_3.depend(tmp_3, {[1] = tbl_57.other, [2] = "Move lean"}, tbl_57.checkbox, tbl_12.appearance)
                                                            tbl_7.new("breaker", tbl_57)
                                                            tmp_2 = tbl_57.checkbox
                                                            tmp_2.set_event(tmp_2, "pre_render", function()
                                                                local local_player = tbl_13.local_player
                                                                if local_player and tbl_13.is_valid then
                                                                    local v_4 = vtable_bind_2(local_player)
                                                                    if v_4 then
                                                                        local v_19 = fn_22(v_4)
                                                                        local v_193 = fn_21(v_4)
                                                                        local leg_movement = tbl_6.antiaim.other.leg_movement
                                                                        leg_movement.override(leg_movement)
                                                                        local value = tbl_57.air.value
                                                                        if value == "Static" then
                                                                            entity.set_prop(local_player, "m_flPoseParameter", 1, 6)
                                                                        end
                                                                        if value == "Walking" and not tbl_13.on_ground then
                                                                            v_19[6].weight = 1
                                                                            entity.set_prop(local_player, "m_flPoseParameter", 0, 7)
                                                                        end
                                                                        local value_2 = tbl_57.ground.value
                                                                        if value_2 == "Slide" then
                                                                            local leg_movement_2 = tbl_6.antiaim.other.leg_movement
                                                                            leg_movement_2.override(leg_movement_2, "Always slide")
                                                                            entity.set_prop(local_player, "m_flPoseParameter", 0, 0)
                                                                        end
                                                                        if value_2 == "Walking" then
                                                                            local leg_movement_3 = tbl_6.antiaim.other.leg_movement
                                                                            leg_movement_3.override(leg_movement_3, "Never slide")
                                                                            entity.set_prop(local_player, "m_flPoseParameter", 0, 7)
                                                                        end
                                                                        if value_2 == "Shake" then
                                                                            local leg_movement_4 = tbl_6.antiaim.other.leg_movement
                                                                            leg_movement_4.override(leg_movement_4, "Always slide")
                                                                            local set_prop = entity.set_prop
                                                                            local v_194 = local_player
                                                                            local str = "m_flPoseParameter"
                                                                            local cond_16 = globals.tickcount() % 4 > 1 and 0.5 or 0
                                                                            set_prop(v_194, str, cond_16, 0)
                                                                        end
                                                                        if tbl_57.other:get("Flashed") then
                                                                            v_19[0].sequence = 227
                                                                        end
                                                                        if tbl_57.other:get("Move lean") then
                                                                            v_19[12].weight = tbl_57.move_lean.value * 0.01
                                                                        end
                                                                        if tbl_57.other:get("Landing pitch") and v_193.hit_in_ground_animation and tbl_13.on_ground then
                                                                            entity.set_prop(local_player, "m_flPoseParameter", 0.5, 12)
                                                                        end
                                                                        if not tbl_57.other:get("Static creeping") then
                                                                            return
                                                                        end
                                                                        entity.set_prop(local_player, "m_flPoseParameter", 0, 8)
                                                                        return
                                                                    end
                                                                    return
                                                                end
                                                            end)
                                                            tmp_2 = tbl_57.checkbox
                                                            tmp_2.set_callback(tmp_2, function()
                                                                local leg_movement = tbl_6.antiaim.other.leg_movement
                                                                leg_movement.override(leg_movement)
                                                            end)
                                                        end
                                                        do
                                                            local tbl_58, tbl_59, tbl_60, tbl_61, fn_119, tbl_65
                                                            do
                                                                local flag_10 = true
                                                                local flag_11 = true
                                                                tbl_58 = {}
                                                                local v_359 = (function()
                                                                    local tbl_2 = {[1] = "CSGOHud", [2] = "CSGOMainMenu", [3] = "CSGOLoadingScreen"}
                                                                    local tbl_11 = {}
                                                                    local tbl_112 = {}
                                                                    local tbl_113 = {}
                                                                    local tbl_114 = {}
                                                                    for i_4 = 1, #tbl_2 do
                                                                        local loadstring = panorama.loadstring("        return {\n            new: function() {\n                let ctx = $.GetContextPanel();\n                let root = null, blur_layer = null, shadow_layer = null;\n                let shadow_pool = [], shadow_used = 0;\n                let blur_pool = [], blur_used = 0;\n\n                let make_layer = function() {\n                    let l = $.CreatePanel('Panel', root, '');\n                    l.style.width = '100%';\n                    l.style.height = '100%';\n                    return l;\n                };\n\n                // The host panel (especially the loading screen) can be destroyed by\n                // the game, which deletes root and its layers out from under us. Rebuild\n                // the hierarchy whenever that happens, and reset the pools so we never\n                // reference panels that were children of the deleted root.\n                let ensure = function() {\n                    if (root && root.IsValid()) return true;\n                    ctx = $.GetContextPanel();\n                    if (!ctx || !ctx.IsValid()) return false;\n                    root = $.CreatePanel('Panel', ctx, '');\n                    root.style.width = '100%';\n                    root.style.height = '100%';\n                    root.hittest = false;\n                    root.hittestchildren = false;\n                    blur_layer = make_layer();\n                    shadow_layer = make_layer();\n                    shadow_pool = []; shadow_used = 0;\n                    blur_pool = []; blur_used = 0;\n                    return true;\n                };\n\n                let blur_layout = `<root><styles><include src='file://{resources}/styles/csgostyles.css' /><include src='file://{resources}/styles/hud/hud.css' /></styles><CSGOBlurTarget style='-s2-mix-blend-mode:normal;'><CSGOBackbufferImagePanel class='full-width full-height' /></CSGOBlurTarget></root>`;\n\n                return {\n                    is_active: function() {\n                        if (!ensure()) return false;\n                        return ctx.actuallayoutwidth > 0 && ctx.actuallayoutheight > 0;\n                    },\n\n                    set_shadow: function(x, y, w, h, r, g, b, a, blur, spread, radius) {\n                        let p = shadow_pool[shadow_used];\n                        if (!p) {\n                            p = shadow_pool[shadow_used] = $.CreatePanel('Panel', shadow_layer, '');\n                            p.hittest = false;\n                            p._s = {};\n                        }\n                        let s = p._s;\n                        // contentwidth/height share the Lua renderer's pixel space, but Panorama\n                        // 'px' style units are scaled by uiscale and misbehave on non-16:9 aspects.\n                        // Position/size via percentages (geometric -> scale/aspect independent) so\n                        // the shadow lines up with the renderer on any resolution.\n                        let cw = ctx.contentwidth, ch = ctx.contentheight;\n                        if (cw <= 0 || ch <= 0) return;\n                        if (s.x!==x||s.y!==y||s.w!==w||s.h!==h||s.cw!==cw||s.ch!==ch||s.radius!==radius) {\n                            p.style.position = `${x/cw*100}% ${y/ch*100}% 0px`;\n                            p.style.width  = `${w/cw*100}%`;\n                            p.style.height = `${h/ch*100}%`;\n                            p.style.borderRadius = `${w>0?radius/w*100:0}% / ${h>0?radius/h*100:0}%`;\n                            s.x=x;s.y=y;s.w=w;s.h=h;s.cw=cw;s.ch=ch;s.radius=radius;\n                        }\n                        // boxShadow blur/spread can only be px (still uiscale-relative); positioning\n                        // above is what fixes the alignment, the glow just scales with the UI.\n                        if (s.r !== r || s.g !== g || s.b !== b || s.a !== a || s.blur !== blur || s.spread !== spread) {\n                            p.style.boxShadow = `0px 0px ${blur}px ${spread}px rgba(${r},${g},${b},${a/255})`;\n                            s.r = r; s.g = g; s.b = b; s.a = a; s.blur = blur; s.spread = spread;\n                        }\n                        if (!s.visible) { p.visible = true; s.visible = true; }\n                        shadow_used++;\n                    },\n\n                    set_blur: function(x, y, w, h, factor, alpha, radius) {\n                        let p = blur_pool[blur_used];\n                        if (!p) {\n                            p = blur_pool[blur_used] = $.CreatePanel('Panel', blur_layer, '');\n                            p.hittest = false;\n                            p.style.overflow = 'clip clip';\n                            p.BLoadLayoutFromString(blur_layout, false, false);\n                            p._s = {};\n                            p._t = p.GetChild(0);\n                        }\n                        let s = p._s, t = p._t;\n                        // contentwidth/height share the Lua renderer's pixel space, but Panorama\n                        // 'px' style units get multiplied by uiscale (and break on non-16:9). Place\n                        // everything in percentages so the blur stays pinned to the renderer on any\n                        // resolution / UI scale / aspect ratio. The backbuffer child (t) must cover\n                        // the whole screen, expressed as a percentage of the region panel (p).\n                        let cw = ctx.contentwidth, ch = ctx.contentheight;\n                        if (cw <= 0 || ch <= 0) return;\n                        if (s.x!==x||s.y!==y||s.w!==w||s.h!==h||s.cw!==cw||s.ch!==ch||s.radius!==radius) {\n                            p.style.position = `${x/cw*100}% ${y/ch*100}% 0px`;\n                            p.style.width  = `${w/cw*100}%`;\n                            p.style.height = `${h/ch*100}%`;\n                            p.style.borderRadius = `${w>0?radius/w*100:0}% / ${h>0?radius/h*100:0}%`;\n                            t.style.width  = `${w>0?cw/w*100:100}%`;\n                            t.style.height = `${h>0?ch/h*100:100}%`;\n                            t.style.position = `${w>0?-x/w*100:0}% ${h>0?-y/h*100:0}% 0px`;\n                            s.x=x;s.y=y;s.w=w;s.h=h;s.cw=cw;s.ch=ch;s.radius=radius;\n                        }\n                        if (s.factor !== factor) { t.style.blur = `fastgaussian(${factor},${factor},${factor})`; s.factor = factor; }\n                        if (s.alpha !== alpha) { t.style.opacity = alpha.toFixed(4); s.alpha = alpha; }\n                        if (!s.visible) { p.visible = true; s.visible = true; }\n                        blur_used++;\n                    },\n\n                    flush: function() {\n                        for (let i = shadow_used; i < shadow_pool.length; i++) {\n                            let p = shadow_pool[i];\n                            if (p._s.visible) { p.visible = false; p._s.visible = false; }\n                        }\n                        for (let i = blur_used; i < blur_pool.length; i++) {\n                            let p = blur_pool[i];\n                            if (p._s.visible) { p.visible = false; p._s.visible = false; }\n                        }\n                        shadow_used = 0;\n                        blur_used = 0;\n                    },\n\n                    release: function() {\n                        if (root && root.IsValid()) {\n                            root.RemoveAndDeleteChildren();\n                            root.DeleteAsync(0);\n                        }\n                        root = null;\n                    }\n                }\n            }\n        }\n    ", tbl_2[i_4])
                                                                        if loadstring then
                                                                            tbl_114[#tbl_114 + 1] = loadstring().new()
                                                                        end
                                                                    end
                                                                    tbl_11.shadow = function(a_2, b, c, d, e, f, g, h, p9, p10, p11)
                                                                        local cond_16 = p10 or 0
                                                                        local cond_17 = p11 or 0
                                                                        tbl_113[#tbl_113 + 1] = {
                                                                            x = a_2,
                                                                            y = b,
                                                                            w = c,
                                                                            h = d,
                                                                            r = e,
                                                                            g = f,
                                                                            b = g,
                                                                            a = h,
                                                                            blur = p9,
                                                                            spread = cond_16,
                                                                            radius = cond_17,
                                                                        }
                                                                    end
                                                                    tbl_11.blur = function(a_2, b, c, d, e, f, g)
                                                                        local cond_16 = f or 1
                                                                        local cond_17 = e or 2
                                                                        local cond_18 = g or 0
                                                                        tbl_112[#tbl_112 + 1] = {x = a_2, y = b, w = c, h = d, factor = cond_17, alpha = cond_16, radius = cond_18}
                                                                    end
                                                                    client.set_event_callback("shutdown", function()
                                                                        for i_5 = 1, #tbl_114 do
                                                                            tbl_114[i_5].release()
                                                                        end
                                                                    end)
                                                                    client.set_event_callback("pre_render", function()
                                                                        for i_5 = 1, #tbl_114 do
                                                                            local v_4 = tbl_114[i_5]
                                                                            if v_4.is_active() then
                                                                                for j_2 = 1, #tbl_113 do
                                                                                    local v_19 = tbl_113[j_2]
                                                                                    v_4.set_shadow(v_19.x, v_19.y, v_19.w, v_19.h, v_19.r, v_19.g, v_19.b, v_19.a, v_19.blur, v_19.spread, v_19.radius)
                                                                                end
                                                                                for j_3 = 1, #tbl_112 do
                                                                                    local v_193 = tbl_112[j_3]
                                                                                    v_4.set_blur(v_193.x, v_193.y, v_193.w, v_193.h, v_193.factor, v_193.alpha, v_193.radius)
                                                                                end
                                                                                v_4.flush()
                                                                            end
                                                                        end
                                                                        tbl_113 = {}
                                                                        tbl_112 = {}
                                                                    end)
                                                                    return tbl_11
                                                                end)()
                                                                tbl_58.blur = function(a_2, b, c, d, e, f)
                                                                    if not flag_10 then
                                                                        return
                                                                    end
                                                                    v_359.blur(a_2, b, c, d, 2.5, fn_10(e, 0, 1), f)
                                                                end
                                                                tbl_58.shadow = function(a_2, b, c, d, e, f, g, h, p9, p10, p11)
                                                                    if flag_11 then
                                                                        if not (h <= 0) then
                                                                            if not d or d < 2 then
                                                                                d = 2
                                                                            end
                                                                            if not p10 or p10 < 1 then
                                                                                p10 = 1
                                                                            end
                                                                            local cond_16 = d > 2
                                                                            local val_26 = p9 * 0.5
                                                                            local val_27 = p10 * 2
                                                                            local val_28 = val_26 * 1.05
                                                                            local val_29 = c - val_27
                                                                            local val_30 = d - val_27
                                                                            local val_31 = a_2 + p10
                                                                            local val_32 = a_2 + c - p10
                                                                            local val_33 = b + p10
                                                                            local val_34 = b + d - p10
                                                                            renderer.gradient(val_31, b, val_29, -val_28, e, f, g, h, e, f, g, 0, false)
                                                                            renderer.gradient(val_31, b + d, val_29, val_28, e, f, g, h, e, f, g, 0, false)
                                                                            if not cond_16 then
                                                                                if p11 then
                                                                                    renderer.rectangle(a_2 + 1, b, c - 2, d, e, f, g, h)
                                                                                end
                                                                            else
                                                                                renderer.gradient(a_2, val_33, -val_26, val_30, e, f, g, h, e, f, g, 0, true)
                                                                                renderer.gradient(a_2 + c, val_33, val_26, val_30, e, f, g, h, e, f, g, 0, true)
                                                                                if p11 then
                                                                                    renderer.rectangle(a_2, b, c, d, e, f, g, h)
                                                                                end
                                                                            end
                                                                            local n_36 = 1
                                                                            local cond_17 = val_26 > 1 and 1.9 / (val_26 - 1) or 0
                                                                            if cond_16 then
                                                                                for i_4 = 1, val_26, 2 do
                                                                                    local val_35 = h * n_36
                                                                                    local val_36 = p10 + i_4
                                                                                    renderer.circle_outline(val_32, val_34, e, f, g, val_35, val_36, 0, 0.25, 2)
                                                                                    renderer.circle_outline(val_31, val_34, e, f, g, val_35, val_36, 90, 0.25, 2)
                                                                                    renderer.circle_outline(val_31, val_33, e, f, g, val_35, val_36, 180, 0.25, 2)
                                                                                    renderer.circle_outline(val_32, val_33, e, f, g, val_35, val_36, 270, 0.25, 2)
                                                                                    n_36 = n_36 - cond_17
                                                                                end
                                                                            else
                                                                                for i_5 = 1, val_26, 2 do
                                                                                    local val_37 = h * n_36
                                                                                    local val_38 = p10 + i_5
                                                                                    renderer.circle_outline(val_31, val_33, e, f, g, val_37, val_38, 90, 0.5, 2)
                                                                                    renderer.circle_outline(val_32, val_33, e, f, g, val_37, val_38, 270, 0.5, 2)
                                                                                    n_36 = n_36 - cond_17
                                                                                end
                                                                            end
                                                                            return
                                                                        end
                                                                        return
                                                                    end
                                                                end
                                                                tbl_58.rect = function(a_2, b, c, d, e, f, g, h, p9)
                                                                    if p9 and p9 ~= 0 then
                                                                        local v_4 = p9
                                                                        local v_19 = p9
                                                                        local v_193 = p9
                                                                        local v_194 = p9
                                                                        if type(p9) == "table" then
                                                                            local cond_16 = p9[1] or 0
                                                                            v_4 = cond_16
                                                                            local cond_17 = p9[2] or 0
                                                                            v_19 = cond_17
                                                                            local cond_18 = p9[3] or 0
                                                                            v_193 = cond_18
                                                                            local cond_19 = p9[4] or 0
                                                                            v_194 = cond_19
                                                                        end
                                                                        renderer.circle(a_2 + v_4, b + v_4, e, f, g, h, v_4, 180, 0.25)
                                                                        renderer.circle(a_2 + c - v_19, b + v_19, e, f, g, h, v_19, 90, 0.25)
                                                                        renderer.circle(a_2 + v_193, b + d - v_193, e, f, g, h, v_193, 270, 0.25)
                                                                        renderer.circle(a_2 + c - v_194, b + d - v_194, e, f, g, h, v_194, 0, 0.25)
                                                                        renderer.rectangle(a_2 + v_4, b, c - v_4 - v_19, math.max(v_4, v_19), e, f, g, h)
                                                                        renderer.rectangle(a_2, b + math.max(v_4, v_19), c, d - math.max(v_4, v_19) - math.max(v_193, v_194), e, f, g, h)
                                                                        renderer.rectangle(a_2 + v_193, b + d - math.max(v_193, v_194), c - v_193 - v_194, math.max(v_193, v_194), e, f, g, h)
                                                                        return
                                                                    end
                                                                    return renderer.rectangle(a_2, b, c, d, e, f, g, h)
                                                                end
                                                                tbl_58.rect_outline = function(a_2, b, c, d, e, f, g, h, p9, p10)
                                                                    if p9 ~= 0 and p9 ~= nil then
                                                                        renderer.circle_outline(a_2 + p9, b + p9, e, f, g, h, p9, 180, 0.25, p10)
                                                                        renderer.circle_outline(a_2 + p9, b + d - p9, e, f, g, h, p9, 90, 0.25, p10)
                                                                        renderer.circle_outline(a_2 + c - p9, b + p9, e, f, g, h, p9, 270, 0.25, p10)
                                                                        renderer.circle_outline(a_2 + c - p9, b + d - p9, e, f, g, h, p9, 0, 0.25, p10)
                                                                        renderer.rectangle(a_2 + p9, b, c - p9 - p9, p10, e, f, g, h)
                                                                        renderer.rectangle(a_2, b + p9, p10, d - p9 - p9, e, f, g, h)
                                                                        renderer.rectangle(a_2 + p9, b + d - p10, c - p9 - p9, p10, e, f, g, h)
                                                                        renderer.rectangle(a_2 + c - p10, b + p9, p10, d - p9 - p9, e, f, g, h)
                                                                    else
                                                                        renderer.rectangle(a_2, b, c - p10, p10, e, f, g, h)
                                                                        renderer.rectangle(a_2, b + p10, p10, d - p10, e, f, g, h)
                                                                        renderer.rectangle(a_2 + c - p10, b, p10, d - p10, e, f, g, h)
                                                                        renderer.rectangle(a_2 + p10, b + d - p10, c - p10, p10, e, f, g, h)
                                                                    end
                                                                end
                                                                local text = renderer.text
                                                                renderer.text = function(a_2, b, c, d, e, f, g, h, p9)
                                                                    text(a_2, b, fn_10(c, 0, 255), fn_10(d, 0, 255), fn_10(e, 0, 255), fn_10(f, 0, 255), g, h, p9)
                                                                end
                                                                tbl_59 = {
                                                                    animate_colors = function(a_2, b, c, d, e)
                                                                        local v_4 = d[1]
                                                                        local v_19 = d[2]
                                                                        local v_193 = d[3]
                                                                        local v_194 = d[4]
                                                                        local v_630 = e[1]
                                                                        local v_631 = e[2]
                                                                        local v_632 = e[3]
                                                                        local v_633 = e[4]
                                                                        local val_26 = globals.realtime() % a_2 / a_2
                                                                        local tbl_2 = {}
                                                                        for i_4 = 1, c do
                                                                            local max = math.max(0, math.sin((i_4 / c * b - val_26) % 1 * math.pi))
                                                                            local v_634 = fn_8(v_4, v_630, max)
                                                                            local v_635 = fn_8(v_19, v_631, max)
                                                                            local v_636 = fn_8(v_193, v_632, max)
                                                                            local tbl_11 = {}
                                                                            local v_637 = fn_8(v_194, v_633, max)
                                                                            tbl_11[1] = v_634
                                                                            tbl_11[2] = v_635
                                                                            tbl_11[3] = v_636
                                                                            tbl_11[4] = v_637
                                                                            tbl_2[#tbl_2 + 1] = tbl_11
                                                                        end
                                                                        return tbl_2
                                                                    end,
                                                                    text_animate = function(a_2, b, c, d, e)
                                                                        local v_4 = d[1]
                                                                        local v_19 = d[2]
                                                                        local v_193 = d[3]
                                                                        local v_194 = d[4]
                                                                        local v_630 = e[1]
                                                                        local v_631 = e[2]
                                                                        local v_632 = e[3]
                                                                        local v_633 = e[4]
                                                                        local str = ""
                                                                        local val_26 = globals.realtime() % b / b
                                                                        for i_4 = 1, #a_2 do
                                                                            local max = math.max(0, math.sin((i_4 / #a_2 * c - val_26) % 1 * math.pi))
                                                                            local sub_2 = string.sub(a_2, i_4, i_4)
                                                                            local v_634 = fn_8(v_4, v_630, max)
                                                                            local v_635 = fn_8(v_19, v_631, max)
                                                                            local v_636 = fn_8(v_193, v_632, max)
                                                                            local v_637 = fn_8(v_194, v_633, max)
                                                                            str = str .. string.format("\007%02x%02x%02x%02x", v_634, v_635, v_636, v_637) .. sub_2
                                                                        end
                                                                        return str
                                                                    end,
                                                                    text = function(a_2, b, c)
                                                                        local v_4 = b[1]
                                                                        local v_19 = b[2]
                                                                        local v_193 = b[3]
                                                                        local v_194 = b[4]
                                                                        local v_630 = c[1]
                                                                        local v_631 = c[2]
                                                                        local v_632 = c[3]
                                                                        local v_633 = c[4]
                                                                        local str = ""
                                                                        for i_4 = 1, #a_2 do
                                                                            local val_26 = i_4 / #a_2
                                                                            local sub_2 = string.sub(a_2, i_4, i_4)
                                                                            local v_634 = fn_8(v_4, v_630, val_26)
                                                                            local v_635 = fn_8(v_19, v_631, val_26)
                                                                            local v_636 = fn_8(v_193, v_632, val_26)
                                                                            local v_637 = fn_8(v_194, v_633, val_26)
                                                                            str = str .. string.format("\007%02x%02x%02x%02x", v_634, v_635, v_636, v_637) .. sub_2
                                                                        end
                                                                        return str
                                                                    end,
                                                                }
                                                                tbl_60 = {radius = 12}
                                                                tbl_60.render_rect = function(a_2, b, c, d, e, f, g, h)
                                                                    local cond_16 = d or 24
                                                                    local radius = tbl_60.radius
                                                                    local val_26 = cond_16 - radius * 2
                                                                    tbl_58.blur(a_2, b, c, cond_16, h, radius)
                                                                    local val_27 = a_2 + radius
                                                                    local val_28 = c - radius * 2
                                                                    local val_29 = math.max(1, cond_16 / 24) - 1
                                                                    local floor = math.floor(2 + 24 * val_29)
                                                                    tbl_58.shadow(val_27, b + 12, val_28, floor, e, f, g, 40 * h, 40, 0, true)
                                                                    if not (0 < val_26) then
                                                                        renderer.circle(val_27, b + radius, 150, 150, 150, 40 * h, radius, 180, 0.5)
                                                                        renderer.circle(val_27 + val_28, b + radius, 150, 150, 150, 40 * h, radius, 0, 0.5)
                                                                        renderer.circle_outline(val_27, b + radius, 200, 200, 200, 20 * h, radius, 90, 0.5, 1)
                                                                        renderer.circle_outline(val_27 + val_28, b + radius, 200, 200, 200, 20 * h, radius, 270, 0.5, 1)
                                                                    else
                                                                        renderer.circle(val_27, b + radius, 150, 150, 150, 40 * h, radius, 180, 0.25)
                                                                        renderer.circle(val_27 + val_28, b + radius, 150, 150, 150, 40 * h, radius, 90, 0.25)
                                                                        renderer.circle(val_27, b + cond_16 - radius, 150, 150, 150, 40 * h, radius, 270, 0.25)
                                                                        renderer.circle(val_27 + val_28, b + cond_16 - radius, 150, 150, 150, 40 * h, radius, 0, 0.25)
                                                                        renderer.circle_outline(val_27, b + radius, 200, 200, 200, 20 * h, radius, 180, 0.25, 1)
                                                                        renderer.circle_outline(val_27 + val_28, b + radius, 200, 200, 200, 20 * h, radius, 270, 0.25, 1)
                                                                        renderer.circle_outline(val_27, b + cond_16 - radius, 200, 200, 200, 20 * h, radius, 90, 0.25, 1)
                                                                        renderer.circle_outline(val_27 + val_28, b + cond_16 - radius, 200, 200, 200, 20 * h, radius, 0, 0.25, 1)
                                                                        renderer.rectangle(val_27 - radius, b + radius, radius, val_26, 150, 150, 150, 40 * h)
                                                                        renderer.rectangle(val_27 + val_28, b + radius, radius, val_26, 150, 150, 150, 40 * h)
                                                                        renderer.rectangle(val_27 - radius, b + radius, 1, val_26, 150, 150, 150, 40 * h)
                                                                        renderer.rectangle(val_27 + val_28 + radius - 1, b + radius, 1, val_26, 150, 150, 150, 40 * h)
                                                                    end
                                                                    renderer.rectangle(val_27, b, val_28, cond_16, 150, 150, 150, 40 * h)
                                                                    renderer.rectangle(val_27, b + cond_16 - 1, val_28, 1, 200, 200, 200, 20 * h)
                                                                    renderer.rectangle(val_27, b, val_28, 1, 200, 200, 200, 20 * h)
                                                                end
                                                                tbl_61 = {w = 0, h = 11}
                                                                local tbl_62 = {}
                                                                for k, v_360 in pairs({
                                                                    e = {
                                                                        w = 7,
                                                                        h = 8,
                                                                        content = "<svg width=\"7\" height=\"8\" viewBox=\"0 0 7 8\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\"><path d=\"M2.1875 4.43652C2.14648 4.73275 2.12598 4.97656 2.12598 5.16797C2.12598 5.50977 2.22396 5.7832 2.41992 5.98828C2.62044 6.19336 2.88704 6.2959 3.21973 6.2959C3.53874 6.2959 3.85775 6.21842 4.17676 6.06348C4.50033 5.90853 4.87402 5.63737 5.29785 5.25L5.50293 5.43457C4.97884 6.06803 4.46842 6.51921 3.97168 6.78809C3.47493 7.05697 2.92578 7.19141 2.32422 7.19141C1.56315 7.19141 1.03678 7.00911 0.745117 6.64453C0.453451 6.27995 0.307617 5.8584 0.307617 5.37988C0.307617 4.63249 0.524089 3.88509 0.957031 3.1377C1.39453 2.3903 1.98698 1.79102 2.73438 1.33984C3.48633 0.888672 4.24056 0.663086 4.99707 0.663086C5.37988 0.663086 5.66927 0.754232 5.86523 0.936523C6.0612 1.11882 6.15918 1.34896 6.15918 1.62695C6.15918 1.95964 6.06348 2.2832 5.87207 2.59766C5.60775 3.02604 5.27507 3.3724 4.87402 3.63672C4.47298 3.89648 4.02409 4.09473 3.52734 4.23145C3.19466 4.32259 2.74805 4.39095 2.1875 4.43652ZM2.24902 4.08105C2.65007 4.02181 2.95996 3.94206 3.17871 3.8418C3.40202 3.73698 3.61849 3.57292 3.82812 3.34961C4.04232 3.12174 4.22689 2.83691 4.38184 2.49512C4.53678 2.14876 4.61426 1.8252 4.61426 1.52441C4.61426 1.39681 4.5778 1.29655 4.50488 1.22363C4.43652 1.15072 4.34766 1.11426 4.23828 1.11426C4.01953 1.11426 3.77344 1.26693 3.5 1.57227C2.9987 2.12826 2.58171 2.96452 2.24902 4.08105Z\" fill=\"white\"/></svg>",
                                                                    },
                                                                    v = {
                                                                        w = 7,
                                                                        h = 8,
                                                                        content = "<svg width=\"7\" height=\"8\" viewBox=\"0 0 7 8\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\"><path d=\"M1.92773 7.19141H1.68164C1.69531 6.81771 1.70215 6.53516 1.70215 6.34375C1.70215 5.82422 1.66113 5.07454 1.5791 4.09473C1.50163 3.11035 1.41276 2.4541 1.3125 2.12598C1.23503 1.88444 1.13249 1.70898 1.00488 1.59961C0.918294 1.52669 0.806641 1.49023 0.669922 1.49023C0.592448 1.49023 0.499023 1.49935 0.389648 1.51758V1.27148L2.66602 0.663086C3.12174 1.90723 3.34277 3.5 3.3291 5.44141C3.99902 4.80339 4.45931 4.28613 4.70996 3.88965C4.96517 3.49316 5.09277 3.16276 5.09277 2.89844C5.09277 2.6888 5.01302 2.47689 4.85352 2.2627C4.69857 2.04395 4.60059 1.889 4.55957 1.79785C4.52311 1.70671 4.50488 1.60645 4.50488 1.49707C4.50488 1.26009 4.58236 1.06185 4.7373 0.902344C4.89225 0.742839 5.08822 0.663086 5.3252 0.663086C5.57585 0.663086 5.76953 0.742839 5.90625 0.902344C6.09766 1.12565 6.19336 1.38997 6.19336 1.69531C6.19336 2.00977 6.13639 2.31966 6.02246 2.625C5.91309 2.92578 5.72168 3.28353 5.44824 3.69824C5.17936 4.1084 4.87858 4.4821 4.5459 4.81934C3.93522 5.43913 3.0625 6.22982 1.92773 7.19141Z\" fill=\"white\"/></svg>",
                                                                    },
                                                                    a = {
                                                                        w = 7,
                                                                        h = 8,
                                                                        content = "<svg width=\"7\" height=\"8\" viewBox=\"0 0 7 8\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\"><path d=\"M6.70605 0.758789L5.37988 5.30469L5.24316 5.8584C5.22949 5.92676 5.22266 5.97689 5.22266 6.00879C5.22266 6.06348 5.24089 6.11133 5.27734 6.15234C5.31836 6.19336 5.35938 6.21387 5.40039 6.21387C5.49609 6.21387 5.62826 6.14095 5.79688 5.99512C5.86523 5.93587 6.0293 5.72624 6.28906 5.36621L6.52832 5.48926C6.20475 6.08171 5.8584 6.51465 5.48926 6.78809C5.12467 7.05697 4.73047 7.19141 4.30664 7.19141C4.04688 7.19141 3.84863 7.12533 3.71191 6.99316C3.5752 6.85645 3.50684 6.68555 3.50684 6.48047C3.50684 6.30273 3.57975 5.97233 3.72559 5.48926L3.88965 4.93555C3.361 5.84245 2.85286 6.48503 2.36523 6.86328C2.08268 7.08203 1.7819 7.19141 1.46289 7.19141C1.04362 7.19141 0.74056 7.02051 0.553711 6.67871C0.366862 6.33236 0.273438 5.94271 0.273438 5.50977C0.273438 4.86719 0.469401 4.13118 0.861328 3.30176C1.25326 2.46777 1.76823 1.79785 2.40625 1.29199C2.93034 0.872721 3.42253 0.663086 3.88281 0.663086C4.13802 0.663086 4.3431 0.738281 4.49805 0.888672C4.65299 1.03451 4.76693 1.30339 4.83984 1.69531L5.08594 0.854492L6.70605 0.758789ZM4.51855 2.05762C4.51855 1.68848 4.46159 1.42188 4.34766 1.25781C4.26562 1.14388 4.15397 1.08691 4.0127 1.08691C3.87142 1.08691 3.72559 1.15527 3.5752 1.29199C3.26986 1.57454 2.93945 2.14876 2.58398 3.01465C2.23307 3.87598 2.05762 4.62109 2.05762 5.25C2.05762 5.49154 2.09635 5.66699 2.17383 5.77637C2.25586 5.88118 2.34473 5.93359 2.44043 5.93359C2.64551 5.93359 2.85286 5.8151 3.0625 5.57812C3.36328 5.24089 3.63444 4.82845 3.87598 4.34082C4.30436 3.48405 4.51855 2.72298 4.51855 2.05762Z\" fill=\"white\"/></svg>",
                                                                    },
                                                                    l = {
                                                                        w = 5,
                                                                        h = 11,
                                                                        content = "<svg width=\"5\" height=\"11\" viewBox=\"0 0 5 11\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\"><path d=\"M4.42969 0.518555L2.16699 8.21582C2.03483 8.67155 1.96875 8.95638 1.96875 9.07031C1.96875 9.12956 1.98698 9.17969 2.02344 9.2207C2.06445 9.26172 2.10775 9.28223 2.15332 9.28223C2.23535 9.28223 2.31283 9.25033 2.38574 9.18652C2.60449 9.00879 2.84831 8.70801 3.11719 8.28418L3.38379 8.40723C2.95085 9.09993 2.52474 9.5944 2.10547 9.89062C1.81836 10.0911 1.51302 10.1914 1.18945 10.1914C0.888672 10.1914 0.649414 10.1117 0.47168 9.95215C0.293945 9.78809 0.205078 9.59212 0.205078 9.36426C0.205078 9.19564 0.259766 8.92448 0.369141 8.55078L2.21484 2.24805C2.3151 1.90169 2.36523 1.67155 2.36523 1.55762C2.36523 1.44824 2.31738 1.36165 2.22168 1.29785C2.09408 1.20671 1.90039 1.16797 1.64062 1.18164L1.71582 0.921875L4.01953 0.518555H4.42969Z\" fill=\"white\"/></svg>",
                                                                    },
                                                                    t = {
                                                                        w = 5,
                                                                        h = 9,
                                                                        content = "<svg width=\"5\" height=\"9\" viewBox=\"0 0 5 9\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\"><path d=\"M4.0127 -0.00488281L3.46582 1.85449H4.36133L4.12207 2.64062H3.24023L2.09863 6.60547C2.02572 6.85156 1.98926 7.03841 1.98926 7.16602C1.98926 7.22526 2.00977 7.27767 2.05078 7.32324C2.0918 7.36426 2.13737 7.38477 2.1875 7.38477C2.26497 7.38477 2.34473 7.35286 2.42676 7.28906C2.63639 7.12956 2.88021 6.85156 3.1582 6.45508L3.39746 6.60547C3.08301 7.15234 2.73665 7.55339 2.3584 7.80859C1.98014 8.0638 1.60872 8.19141 1.24414 8.19141C0.934245 8.19141 0.692708 8.11393 0.519531 7.95898C0.350911 7.79948 0.266602 7.59896 0.266602 7.35742C0.266602 7.0931 0.325846 6.75358 0.444336 6.33887L1.52441 2.64062H0.594727L0.731445 2.13477C1.31478 1.92057 1.80697 1.66992 2.20801 1.38281C2.60905 1.0957 3.09212 0.633138 3.65723 -0.00488281H4.0127Z\" fill=\"white\"/></svg>",
                                                                    },
                                                                }) do
                                                                    tbl_62[k] = {w = v_360.w, h = v_360.h, svg = renderer.load_svg(v_360.content, v_360.w, v_360.h)}
                                                                end
                                                                local tbl_63 = {[1] = "e", [2] = "v", [3] = "a", [4] = "l", [5] = "a", [6] = "t", [7] = "e"}
                                                                for _, v_361 in ipairs(tbl_63) do
                                                                    tbl_61.w = tbl_61.w + tbl_62[v_361].w - 0.5
                                                                end
                                                                tbl_61.render = function(a_2, b, c, d, e, f)
                                                                    local floor = math.floor(b)
                                                                    local cond_16 = f and tbl_59.animate_colors(1.3, 0.5, #tbl_63, e, f) or {}
                                                                    local n_36 = 0
                                                                    if d == true then
                                                                        floor = floor - tbl_61.w / 2
                                                                    end
                                                                    for i_4, v_4 in ipairs(tbl_63) do
                                                                        local v_19 = tbl_62[v_4]
                                                                        local v_193 = e[1]
                                                                        local v_194 = e[2]
                                                                        local v_630 = e[3]
                                                                        local v_631 = e[4]
                                                                        if f then
                                                                            v_193 = cond_16[i_4][1]
                                                                            v_194 = cond_16[i_4][2]
                                                                            v_630 = cond_16[i_4][3]
                                                                            v_631 = cond_16[i_4][4]
                                                                        end
                                                                        renderer.texture(v_19.svg, floor + n_36, c - v_19.h, v_19.w, v_19.h, v_193, v_194, v_630, v_631)
                                                                        n_36 = n_36 + v_19.w - 0.4
                                                                    end
                                                                end
                                                                local tbl_64 = {}
                                                                local measure_text = renderer.measure_text
                                                                fn_119 = function(a_2, b)
                                                                    local cond_16 = a_2 or ""
                                                                    local val_26 = cond_16 .. "\000" .. b
                                                                    local v_4 = tbl_64[val_26]
                                                                    if not (not v_4 or v_4[1] == 0) then
                                                                        return v_4[1], v_4[2]
                                                                    end
                                                                    v_4 = {measure_text(a_2, b)}
                                                                    tbl_64[val_26] = v_4
                                                                    return v_4[1], v_4[2]
                                                                end
                                                                tbl_65 = {snap_distance = 8, disable_key = 16, _active = nil}
                                                                tbl_65.new = function(a_2, b, c, d, e, f)
                                                                    local cond_16 = f or {}
                                                                    local v_4 = cond_16
                                                                    local tbl_2 = {name = a_2, w = d, h = e}
                                                                    local cond_17 = v_4.anchor or {[1] = 0, [2] = 0}
                                                                    tbl_2.anchor = cond_17
                                                                    tbl_2.axis = v_4.axis
                                                                    tbl_2.range = v_4.range
                                                                    tbl_2.limit = v_4.limit
                                                                    tbl_2.snap = v_4.snap ~= false
                                                                    local cond_18 = v_4.rounding or 16
                                                                    tbl_2.rounding = cond_18
                                                                    tbl_2.on_drag_start = v_4.on_drag_start
                                                                    tbl_2.on_drag_end = v_4.on_drag_end
                                                                    tbl_2.rest_x = b
                                                                    tbl_2.rest_y = c
                                                                    tbl_2.lines = {}
                                                                    tbl_2.hover = false
                                                                    tbl_2.dragging = false
                                                                    tbl_2.active_snap_x = nil
                                                                    tbl_2.active_snap_y = nil
                                                                    tbl_2.grab_dx = 0
                                                                    tbl_2.grab_dy = 0
                                                                    tbl_2.anim_action = 0
                                                                    tbl_2.anim_drag = 0
                                                                    tbl_2._ref_px = cond_3.slider("MISC", "Miscellaneous", "drag." .. a_2 .. ".px", 0, 10000, math.floor(b / v_11.x * 10000))
                                                                    tbl_2._ref_py = cond_3.slider("MISC", "Miscellaneous", "drag." .. a_2 .. ".py", 0, 10000, math.floor(c / v_11.y * 10000))
                                                                    local new_7 = tbl_7.new
                                                                    local tbl_11 = {}
                                                                    local ref_py = tbl_2._ref_py
                                                                    tbl_11[1] = tbl_2._ref_px
                                                                    tbl_11[2] = ref_py
                                                                    new_7("drag" .. a_2, tbl_11)
                                                                    local function fn_162()
                                                                        local ref_px_2 = tbl_2._ref_px
                                                                        ref_px_2.set_visible(ref_px_2, false)
                                                                        local ref_py_3 = tbl_2._ref_py
                                                                        ref_py_3.set_visible(ref_py_3, false)
                                                                    end
                                                                    fn_162()
                                                                    local ref_px = tbl_2._ref_px
                                                                    ref_px.set_callback(ref_px, fn_162)
                                                                    local ref_py_2 = tbl_2._ref_py
                                                                    ref_py_2.set_callback(ref_py_2, fn_162)
                                                                    tbl_2._raw_anchor_pos = function(a_3)
                                                                        return a_3._ref_px.value / 10000 * v_11.x, a_3._ref_py.value / 10000 * v_11.y
                                                                    end
                                                                    tbl_2.set_anchor_pos = function(a_3, b_2, c_2)
                                                                        local ref_px_2 = a_3._ref_px
                                                                        ref_px_2.set(ref_px_2, math.floor(fn_10(b_2 / v_11.x, 0, 1) * 10000))
                                                                        local ref_py_3 = a_3._ref_py
                                                                        ref_py_3.set(ref_py_3, math.floor(fn_10(c_2 / v_11.y, 0, 1) * 10000))
                                                                    end
                                                                    tbl_2.set_bounds_pos = function(a_3, b_2, c_2)
                                                                        local v_19 = a_3
                                                                        v_19.set_anchor_pos(v_19, b_2 + a_3.w * a_3.anchor[1], c_2 + a_3.h * a_3.anchor[2])
                                                                    end
                                                                    tbl_2._apply_constraints = function(a_3, b_2, c_2)
                                                                        if a_3.axis ~= "x" then
                                                                            if a_3.axis == "y" then
                                                                                b_2 = a_3.rest_x - a_3.w * a_3.anchor[1]
                                                                            end
                                                                        else
                                                                            c_2 = a_3.rest_y - a_3.h * a_3.anchor[2]
                                                                        end
                                                                        if a_3.axis == "x" and a_3.range then
                                                                            b_2 = fn_10(b_2, a_3.range[1], a_3.range[2] - a_3.w)
                                                                        elseif a_3.axis == "y" and a_3.range then
                                                                            c_2 = fn_10(c_2, a_3.range[1], a_3.range[2] - a_3.h)
                                                                        end
                                                                        if not a_3.limit then
                                                                            return b_2, c_2
                                                                        end
                                                                        local limit = a_3.limit
                                                                        b_2 = fn_10(b_2, limit.x, limit.x + limit.w - a_3.w)
                                                                        c_2 = fn_10(c_2, limit.y, limit.y + limit.h - a_3.h)
                                                                        return b_2, c_2
                                                                    end
                                                                    tbl_2.get_bounds = function(a_3)
                                                                        local v_19 = a_3
                                                                        local raw_anchor_pos, raw_anchor_pos_2 = v_19._raw_anchor_pos(v_19)
                                                                        local v_193 = a_3
                                                                        local apply_constraints, apply_constraints_2 = v_193._apply_constraints(v_193, raw_anchor_pos - a_3.w * a_3.anchor[1], raw_anchor_pos_2 - a_3.h * a_3.anchor[2])
                                                                        return fn_11(apply_constraints), fn_11(apply_constraints_2), a_3.w, a_3.h
                                                                    end
                                                                    tbl_2.set_limit = function(a_3, b_2, c_2, d_2, e_2)
                                                                        a_3.limit = {x = b_2, y = c_2, w = d_2, h = e_2}
                                                                    end
                                                                    tbl_2.add_line = function(a_3, b_2, c_2)
                                                                        a_3.lines[#a_3.lines + 1] = {orientation = b_2, pos = c_2}
                                                                    end
                                                                    tbl_2.clear_lines = function(a_3)
                                                                        a_3.lines = {}
                                                                    end
                                                                    tbl_2.update = function(a_3, b_2)
                                                                        local cond_19 = b_2 or {}
                                                                        local v_19 = cond_19
                                                                        if v_19.w then
                                                                            a_3.w = v_19.w
                                                                        end
                                                                        if v_19.h then
                                                                            a_3.h = v_19.h
                                                                        end
                                                                        local mouse_x, mouse_y = ui.mouse_position()
                                                                        local is_menu_open = tbl_13.is_menu_open
                                                                        local key_state = client.key_state(1)
                                                                        local key_state_2 = client.key_state(tbl_65.disable_key)
                                                                        local raw_anchor_pos, raw_anchor_pos_2 = a_3._raw_anchor_pos(a_3)
                                                                        local val_26 = raw_anchor_pos - a_3.w * a_3.anchor[1]
                                                                        local val_27 = raw_anchor_pos_2 - a_3.h * a_3.anchor[2]
                                                                        local apply_constraints, apply_constraints_2 = a_3._apply_constraints(a_3, val_26, val_27)
                                                                        if 0.5 < math.abs(apply_constraints - val_26) or 0.5 < math.abs(apply_constraints_2 - val_27) then
                                                                            a_3.set_bounds_pos(a_3, apply_constraints, apply_constraints_2)
                                                                        end
                                                                        local bounds, bounds_2, bounds_3, bounds_4 = a_3.get_bounds(a_3)
                                                                        local flag_26 = false
                                                                        if is_menu_open then
                                                                            local menu_size, menu_size_2 = ui.menu_size()
                                                                            local menu_position, menu_position_2 = ui.menu_position()
                                                                            flag_26 = fn_12(mouse_x, mouse_y, menu_position, menu_position_2, menu_size, menu_size_2)
                                                                        end
                                                                        local cond_20 = is_menu_open and fn_12(mouse_x, mouse_y, bounds, bounds_2, bounds_3, bounds_4) and not flag_26
                                                                        a_3.hover = cond_20
                                                                        if not a_3.dragging and a_3.hover and key_state and tbl_65._active == nil then
                                                                            a_3.dragging = true
                                                                            tbl_65._active = a_3.name
                                                                            a_3.grab_dx = bounds - mouse_x
                                                                            a_3.grab_dy = bounds_2 - mouse_y
                                                                            if a_3.on_drag_start then
                                                                                a_3.on_drag_start(a_3)
                                                                            end
                                                                        end
                                                                        if a_3.dragging and (not key_state or not is_menu_open) then
                                                                            a_3.dragging = false
                                                                            a_3.active_snap_x = nil
                                                                            a_3.active_snap_y = nil
                                                                            if tbl_65._active == a_3.name then
                                                                                tbl_65._active = nil
                                                                            end
                                                                            if a_3.on_drag_end then
                                                                                a_3.on_drag_end(a_3)
                                                                            end
                                                                        end
                                                                        if a_3.dragging then
                                                                            local val_28 = mouse_x + a_3.grab_dx
                                                                            local val_29 = mouse_y + a_3.grab_dy
                                                                            a_3.active_snap_x = nil
                                                                            a_3.active_snap_y = nil
                                                                            if a_3.snap and not key_state_2 and 0 < #a_3.lines then
                                                                                local val_30 = tbl_65.snap_distance + 1
                                                                                local val_31 = tbl_65.snap_distance + 1
                                                                                local val_32 = nil
                                                                                local val_33 = nil
                                                                                local tbl_112 = {}
                                                                                local val_34 = a_3.w * 0.5
                                                                                local w = a_3.w
                                                                                tbl_112[1] = 0
                                                                                tbl_112[2] = val_34
                                                                                tbl_112[3] = w
                                                                                local tbl_113 = {}
                                                                                local val_35 = a_3.h * 0.5
                                                                                local h = a_3.h
                                                                                tbl_113[1] = 0
                                                                                tbl_113[2] = val_35
                                                                                tbl_113[3] = h
                                                                                for i_4 = 1, #a_3.lines do
                                                                                    local v_193 = a_3.lines[i_4]
                                                                                    if v_193.orientation == "v" and a_3.axis ~= "y" then
                                                                                        for j_2 = 1, 3 do
                                                                                            local abs = math.abs(val_28 + tbl_112[j_2] - v_193.pos)
                                                                                            if abs < val_30 then
                                                                                                val_30 = abs
                                                                                                val_32 = v_193.pos - tbl_112[j_2]
                                                                                                a_3.active_snap_x = v_193.pos
                                                                                            end
                                                                                        end
                                                                                    elseif v_193.orientation == "h" and a_3.axis ~= "x" then
                                                                                        for j_3 = 1, 3 do
                                                                                            local abs_2 = math.abs(val_29 + tbl_113[j_3] - v_193.pos)
                                                                                            if abs_2 < val_31 then
                                                                                                val_31 = abs_2
                                                                                                val_33 = v_193.pos - tbl_113[j_3]
                                                                                                a_3.active_snap_y = v_193.pos
                                                                                            end
                                                                                        end
                                                                                    end
                                                                                end
                                                                                if val_30 <= tbl_65.snap_distance then
                                                                                    val_28 = val_32
                                                                                end
                                                                                if val_31 <= tbl_65.snap_distance then
                                                                                    val_29 = val_33
                                                                                end
                                                                            end
                                                                            local apply_constraints_3, apply_constraints_2_2 = a_3._apply_constraints(a_3, val_28, val_29)
                                                                            local v_194 = fn_11(apply_constraints_3)
                                                                            local v_630 = fn_11(apply_constraints_2_2)
                                                                            a_3.set_bounds_pos(a_3, v_194, v_630)
                                                                            bounds_2 = v_630
                                                                            bounds = v_194
                                                                        end
                                                                        local v_631 = fn_10(globals.frametime() * 14, 0, 1)
                                                                        local cond_21 = (a_3.dragging or a_3.hover) and 1 or 0
                                                                        local cond_22 = a_3.dragging and 1 or 0
                                                                        a_3.anim_action = fn_8(a_3.anim_action, cond_21, v_631)
                                                                        a_3.anim_drag = fn_8(a_3.anim_drag, cond_22, v_631)
                                                                        if is_menu_open then
                                                                            local cond_23 = v_19.alpha or 1
                                                                            local cond_24 = v_19.rounding or a_3.rounding
                                                                            local floor = math.floor((20 + a_3.anim_action * 10) * cond_23)
                                                                            local floor_2 = math.floor(40 * a_3.anim_drag * cond_23)
                                                                            local floor_3 = math.floor(40 * a_3.anim_action * cond_23)
                                                                            local floor_4 = math.floor(255 * cond_23)
                                                                            if a_3.limit then
                                                                                local limit = a_3.limit
                                                                                tbl_58.rect_outline(limit.x, limit.y, limit.w, limit.h, 255, 255, 255, floor_3, 16, 1)
                                                                            end
                                                                            if a_3.axis == "y" then
                                                                                local cond_25 = a_3.range and a_3.range[1] or 0
                                                                                local cond_26 = a_3.range and a_3.range[2] or v_11.y
                                                                                renderer.rectangle(fn_11(a_3.rest_x), cond_25, 1, cond_26 - cond_25, 255, 255, 255, floor_3)
                                                                            elseif a_3.axis == "x" then
                                                                                local cond_27 = a_3.range and a_3.range[1] or 0
                                                                                local cond_28 = a_3.range and a_3.range[2] or v_11.x
                                                                                renderer.rectangle(cond_27, fn_11(a_3.rest_y), cond_28 - cond_27, 1, 255, 255, 255, floor_3)
                                                                            end
                                                                            for i_5 = 1, #a_3.lines do
                                                                                local v_632 = a_3.lines[i_5]
                                                                                if v_632.orientation ~= "v" then
                                                                                    renderer.rectangle(0, v_632.pos, v_11.x, 1, 255, 255, 255, floor_4)
                                                                                else
                                                                                    renderer.rectangle(v_632.pos, 0, 1, v_11.y, 255, 255, 255, floor_4)
                                                                                end
                                                                            end
                                                                            if 0 < floor then
                                                                                tbl_58.rect(bounds, bounds_2, bounds_3, bounds_4, 255, 255, 255, floor, cond_24)
                                                                            end
                                                                            if not (0 < floor_2) then
                                                                                return bounds, bounds_2, bounds_3, bounds_4
                                                                            end
                                                                            tbl_58.rect_outline(bounds, bounds_2, bounds_3, bounds_4, 255, 255, 255, floor_2, cond_24, 1)
                                                                            return bounds, bounds_2, bounds_3, bounds_4
                                                                        end
                                                                        return bounds, bounds_2, bounds_3, bounds_4
                                                                    end
                                                                    return tbl_2
                                                                end
                                                                client.set_event_callback("setup_command", function(a_2)
                                                                    if not tbl_65._active then
                                                                        return
                                                                    end
                                                                    a_2.in_attack = 0
                                                                end)
                                                                local tbl_66 = {}
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.label(tmp_2, "Accent color")
                                                                tbl_66.label = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.color_picker(tmp_2, "\n accent color picker", 255, 255, 255, 255)
                                                                tbl_66.color_picker = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.multiselect(tmp_2, "\n settings", {[1] = "Disable Blur", [2] = "Disable Shadows"})
                                                                tbl_66.settings = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                                tbl_7.space(tbl_9.angles, tbl_12.appearance)
                                                                tbl_7.new("settings", tbl_66)
                                                                local tbl_67 = {tbl_66.color_picker:get()}
                                                                accent = function()
                                                                    return unpack(tbl_67)
                                                                end
                                                                client.set_event_callback("paint_ui", function()
                                                                    tbl_67 = {tbl_66.color_picker:get()}
                                                                    cond_3.macros.accent = "\007" .. fn_17(unpack(tbl_67))
                                                                end)
                                                                tmp_2 = tbl_66.settings
                                                                tmp_2.set_callback(tmp_2, function(a_2)
                                                                    flag_10 = not a_2:get("Disable Blur")
                                                                    flag_11 = not a_2:get("Disable Shadows")
                                                                end, true)
                                                                tmp_2 = {}
                                                            end
                                                            do
                                                                local tbl_68 = {}
                                                                local n_6 = 0
                                                                local n_7 = 0
                                                                local flag_12 = false
                                                                local v_370 = setmetatable_2()
                                                                local v_371 = setmetatable_2()
                                                                tmp_3 = tbl_65.new
                                                                tmp_4 = v_11.x / 2
                                                                tmp_5 = v_11.y / 3
                                                                tmp_6 = {anchor = {[1] = 0.5, [2] = 0}, axis = "y"}
                                                                tmp_7 = {}
                                                                tmp_8 = v_11.y
                                                                tmp_7[1] = 0
                                                                tmp_7[2] = tmp_8
                                                                tmp_6.range = tmp_7
                                                                local v_378 = tmp_3("stack_indicators", tmp_4, tmp_5, 100, 44, tmp_6)
                                                                local tbl_69 = {}
                                                                tmp_3 = tbl_9.angles
                                                                tmp_4 = tmp_3.checkbox(tmp_3, "Stack")
                                                                tbl_69.checkbox = tmp_4.depend(tmp_4, tbl_12.appearance)
                                                                tmp_3 = tbl_9.angles
                                                                tmp_4 = tmp_3.multiselect(tmp_3, "\nstack indicators", {[1] = "Slow down", [2] = "Fake lag", [3] = "Exploit"})
                                                                tbl_69.indicators = tmp_4.depend(tmp_4, tbl_12.appearance, tbl_69.checkbox)
                                                                tbl_7.new("stack", tbl_69)
                                                                local val_14 = nil
                                                                val_14 = function()
                                                                    local cond_16 = tbl_69.checkbox.value and #tbl_69.indicators.value > 0
                                                                    local cond_17 = cond_16 and (tbl_13.is_valid and tbl_13.in_game or tbl_13.is_menu_open)
                                                                    local v_4 = v_370(cond_17)
                                                                    if 0 < v_4 then
                                                                        local max = math.max(v_371(n_6 + 8), 33)
                                                                        local max_2 = math.max(33 * n_7, 33)
                                                                        local v_19 = v_378
                                                                        local update, update_2, update_3 = v_19.update(v_19, {alpha = v_4, w = max, h = max_2})
                                                                        local val_26 = update + update_3 / 2
                                                                        local val_27 = update_2 + 4
                                                                        n_6 = 0
                                                                        local n_36 = 0
                                                                        for _, v_193 in ipairs(tbl_68) do
                                                                            v_193.paint(v_193, val_26, val_27, n_36, v_4)
                                                                            if 0 < v_193.alpha and n_6 < v_193.width then
                                                                                n_6 = v_193.width
                                                                            end
                                                                            n_36 = n_36 + v_193.alpha
                                                                        end
                                                                        n_7 = n_36
                                                                        return
                                                                    end
                                                                    if not (not cond_16 and flag_12) then
                                                                        return
                                                                    end
                                                                    client.unset_event_callback("paint_ui", val_14)
                                                                    flag_12 = false
                                                                end
                                                                tmp_3 = function()
                                                                    if not (tbl_69.checkbox.value and 0 < #tbl_69.indicators.value and not flag_12) then
                                                                        return
                                                                    end
                                                                    client.set_event_callback("paint_ui", val_14)
                                                                    flag_12 = true
                                                                end
                                                                tmp_4 = tbl_69.checkbox
                                                                tmp_4.set_callback(tmp_4, tmp_3, true)
                                                                tmp_4 = tbl_69.indicators
                                                                tmp_4.set_callback(tmp_4, tmp_3, true)
                                                                tmp_2.create = function(a_2, b, c)
                                                                    local tbl_2 = {name = b, width = 0, alpha = 0, anim_alpha = setmetatable_2(), paint = function() end}
                                                                    tbl_68[#tbl_68 + 1] = setmetatable(c, {__index = tbl_2})
                                                                end
                                                                local v_386 = setmetatable_2()
                                                                local person_running = tbl_15.person_running
                                                                local person_standing = tbl_15.person_standing
                                                                tmp_3 = tmp_2
                                                                tmp_3.create(tmp_3, "Slow down", {
                                                                    paint = function(a_2, b, c, d, e)
                                                                        local local_player = tbl_13.local_player
                                                                        local n_36 = 0
                                                                        if tbl_13.is_valid and local_player then
                                                                            local cond_16 = entity.get_prop(local_player, "m_flVelocityModifier") or 0
                                                                            n_36 = cond_16
                                                                        end
                                                                        local v_4 = v_386(n_36)
                                                                        local anim_alpha = a_2.anim_alpha
                                                                        local indicators = tbl_69.indicators
                                                                        local cond_17 = indicators.get(indicators, "Slow down") and (v_4 < 1 or tbl_13.is_menu_open)
                                                                        a_2.alpha = anim_alpha(cond_17)
                                                                        a_2.alpha = a_2.alpha * e
                                                                        if not (0 < a_2.alpha) then
                                                                            return
                                                                        end
                                                                        local v_19, v_193, v_194
                                                                        if not (0.7 <= v_4) then
                                                                            local val_26 = (0.7 - v_4) / 0.7
                                                                            v_19 = fn_8(213, 255, val_26)
                                                                            v_193 = fn_8(197, 0, val_26)
                                                                            v_194 = fn_8(84, 0, val_26)
                                                                        else
                                                                            local val_27 = (1 - v_4) / 0.3
                                                                            v_19 = fn_8(255, 213, val_27)
                                                                            v_193 = fn_8(255, 197, val_27)
                                                                            v_194 = fn_8(255, 84, val_27)
                                                                        end
                                                                        local radius = tbl_60.radius
                                                                        local val_28 = b - 60
                                                                        local val_29 = c + 32 * d
                                                                        tbl_60.render_rect(val_28, val_29, 120, nil, v_19, v_193, v_194, a_2.alpha)
                                                                        local w = person_running.w
                                                                        local h = person_running.h
                                                                        local val_30 = 120 - radius * 2 - w * 2 - 10
                                                                        local val_31 = val_28 + radius
                                                                        local val_32 = val_31 + w + 5
                                                                        local val_33 = val_29 + (24 - h) / 2
                                                                        local val_34 = val_29 + 11
                                                                        local v_630 = fn_10(255 * a_2.alpha, 0, 255)
                                                                        renderer.texture(person_running.texture, val_31, val_33, w, h, v_19, v_193, v_194, v_630)
                                                                        renderer.texture(person_standing.texture, val_32 + val_30 + 5, val_33, person_standing.w, person_standing.h, v_19, v_193, v_194, v_630)
                                                                        tbl_58.rect(val_32, val_34, val_30, 3, 255, 255, 255, 30 * a_2.alpha, 1)
                                                                        local val_35 = val_30 * (1 - v_4)
                                                                        if 0 < val_35 then
                                                                            tbl_58.rect(val_32, val_34, val_35, 3, v_19, v_193, v_194, v_630, 1)
                                                                        end
                                                                        a_2.width = 120
                                                                    end,
                                                                })
                                                                local n_8 = 0
                                                                local n_9 = 0
                                                                local tbl_70 = {}
                                                                for i_3 = 1, 14 do
                                                                    tbl_70[i_3] = 0
                                                                end
                                                                client.set_event_callback("setup_command", function()
                                                                    n_9 = globals.chokedcommands()
                                                                    if 3 < n_9 then
                                                                        n_8 = globals.realtime()
                                                                    end
                                                                    table.insert(tbl_70, math.max(n_9, 2))
                                                                    if not (14 < #tbl_70) then
                                                                        return
                                                                    end
                                                                    table.remove(tbl_70, 1)
                                                                end)
                                                                local branch = tbl_15.branch
                                                                tmp_3 = tmp_2
                                                                tmp_3.create(tmp_3, "Fake lag", {
                                                                    paint = function(a_2, b, c, d, e)
                                                                        local anim_alpha = a_2.anim_alpha
                                                                        local indicators = tbl_69.indicators
                                                                        local cond_16 = indicators.get(indicators, "Fake lag") and (n_8 + 2.5 > globals.realtime() or tbl_13.is_menu_open)
                                                                        a_2.alpha = anim_alpha(cond_16)
                                                                        a_2.alpha = a_2.alpha * e
                                                                        if not (0 < a_2.alpha) then
                                                                            return
                                                                        end
                                                                        local accent_2, accent_2_2, accent_3 = accent()
                                                                        local val_26 = "\007" .. fn_17(255, 255, 255, 255 * a_2.alpha) .. "FL"
                                                                        local v_4 = fn_119(nil, val_26)
                                                                        local val_27 = branch.w + 5
                                                                        local val_28 = v_4 + tbl_60.radius * 2 + val_27 + 35
                                                                        local val_29 = b - val_28 / 2
                                                                        local val_30 = c + 32 * d
                                                                        tbl_60.render_rect(val_29, val_30, val_28, nil, accent_2, accent_2_2, accent_3, a_2.alpha)
                                                                        local v_19 = fn_10(255 * a_2.alpha, 0, 255)
                                                                        renderer.texture(branch.texture, val_29 + tbl_60.radius, val_30 + (24 - branch.h) / 2, branch.w, branch.h, accent_2, accent_2_2, accent_3, v_19)
                                                                        renderer.text(val_29 + tbl_60.radius + val_27, val_30 + 5, 255, 255, 255, 0, nil, nil, val_26)
                                                                        for i_4, v_193 in ipairs(tbl_70) do
                                                                            local val_31 = 8 * (v_193 / 14)
                                                                            renderer.rectangle(val_29 + 13 + val_27 + v_4 + 5 + 2 * i_4, val_30 + 7 + 6 - val_31 / 2, 1, val_31, accent_2, accent_2_2, accent_3, v_19)
                                                                        end
                                                                        a_2.width = val_28
                                                                    end,
                                                                })
                                                                local dna = tbl_15.dna
                                                                tmp_3 = tmp_2
                                                                tmp_3.create(tmp_3, "Exploit", {
                                                                    paint = function(a_2, b, c, d, e)
                                                                        local cond_16 = tbl_13.is_double_tap or tbl_13.is_hide_shots
                                                                        local anim_alpha = a_2.anim_alpha
                                                                        local indicators = tbl_69.indicators
                                                                        local cond_17 = indicators.get(indicators, "Exploit") and (cond_16 or tbl_13.is_menu_open)
                                                                        a_2.alpha = anim_alpha(cond_17)
                                                                        a_2.alpha = a_2.alpha * e
                                                                        if 0 < a_2.alpha then
                                                                            local accent_2, accent_2_2, accent_3 = accent()
                                                                            local val_26 = "\007" .. fn_17(255, 255, 255, 255 * a_2.alpha) .. "EX"
                                                                            local v_4 = fn_119(nil, val_26)
                                                                            local val_27 = dna.w + 5
                                                                            local val_28 = v_4 + tbl_60.radius * 2 + val_27 + 15
                                                                            local val_29 = b - val_28 / 2
                                                                            local val_30 = c + 32 * d
                                                                            tbl_60.render_rect(val_29, val_30, val_28, nil, accent_2, accent_2_2, accent_3, a_2.alpha)
                                                                            local v_19 = fn_10(255 * a_2.alpha, 0, 255)
                                                                            renderer.texture(dna.texture, val_29 + tbl_60.radius, val_30 + (24 - dna.h) / 2, dna.w, dna.h, accent_2, accent_2_2, accent_3, v_19)
                                                                            renderer.text(val_29 + tbl_60.radius + val_27, val_30 + 5, 255, 255, 255, 0, nil, nil, val_26)
                                                                            local val_31 = val_29 + val_27 + v_4 + 23
                                                                            local val_32 = val_30 + 12
                                                                            renderer.circle_outline(val_31, val_32, 0, 0, 0, fn_10(25 * a_2.alpha, 0, 255), 5, 0, 1, 1.5)
                                                                            renderer.circle_outline(val_31, val_32, accent_2, accent_2_2, accent_3, v_19, 5, 0, tbl_13.charge, 1.5)
                                                                            a_2.width = val_28
                                                                            return
                                                                        end
                                                                    end,
                                                                })
                                                            end
                                                            do
                                                                local tbl_71 = {}
                                                                tmp_2 = function(a_2, b)
                                                                    tbl_71[#tbl_71 + 1] = {name = a_2, callback = b}
                                                                end
                                                                local function fn_120()
                                                                    local tbl_2 = {}
                                                                    for _, v_4 in ipairs(tbl_71) do
                                                                        local callback, callback_2 = v_4.callback()
                                                                        tbl_2[#tbl_2 + 1] = {name = v_4.name, value = callback_2, active = callback}
                                                                    end
                                                                    return tbl_2
                                                                end
                                                                tmp_2("Double tap", function()
                                                                    return tbl_13.is_double_tap
                                                                end)
                                                                tmp_2("On shot anti-aim", function()
                                                                    return tbl_13.is_hide_shots
                                                                end)
                                                                tmp_2("Min. damage", function()
                                                                    return tbl_13.is_min_damage, tbl_6.rage.aimbot.minimum_damage_override[2].value
                                                                end)
                                                                tmp_2("Slow motion", function()
                                                                    return tbl_13.is_slow_motion
                                                                end)
                                                                tmp_2("Force body aim", function()
                                                                    return tbl_13.is_force_body_aim
                                                                end)
                                                                tmp_2("Force safe points", function()
                                                                    return tbl_13.is_force_safe_point
                                                                end)
                                                                tmp_2("Freestanding", function()
                                                                    return tbl_13.is_freestanding
                                                                end)
                                                                tmp_2("Manual", function()
                                                                    local cond_16 = tbl_13.is_left_manual or tbl_13.is_right_manual
                                                                    local cond_17 = tbl_13.is_left_manual and "Left"
                                                                    if cond_17 then
                                                                        return cond_16, cond_17
                                                                    end
                                                                    cond_17 = "Right"
                                                                    return cond_16, cond_17
                                                                end)
                                                                tmp_2("Quick peek assist", function()
                                                                    local quick_peek_assist = tbl_6.rage.other.quick_peek_assist
                                                                    local value = quick_peek_assist.value
                                                                    if not value then
                                                                        return value
                                                                    end
                                                                    local hotkey = quick_peek_assist.hotkey
                                                                    value = hotkey.get(hotkey)
                                                                    return value
                                                                end)
                                                                tmp_2("Duck peek assist", function()
                                                                    local duck_peek_assist = tbl_6.rage.other.duck_peek_assist
                                                                    return duck_peek_assist.get(duck_peek_assist)
                                                                end)
                                                                tmp_2("Ping spike", function()
                                                                    local ping_spike = tbl_6.misc.ping_spike
                                                                    local value = ping_spike[1].value
                                                                    if not value then
                                                                        return value, ping_spike[2].value
                                                                    end
                                                                    local hotkey = ping_spike[1].hotkey
                                                                    value = hotkey.get(hotkey)
                                                                    return value, ping_spike[2].value
                                                                end)
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.checkbox(tmp_2, "Hotkeys")
                                                                local depend_6 = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                                tbl_7.new("hotkeys", depend_6)
                                                                local tbl_72 = {}
                                                                local function fn_121()
                                                                    local flag_26 = false
                                                                    local tbl_2 = {}
                                                                    for _, v_4 in ipairs(fn_120()) do
                                                                        local active = v_4.active
                                                                        local name = v_4.name
                                                                        local value = v_4.value
                                                                        if active then
                                                                            flag_26 = true
                                                                        end
                                                                        local cond_16 = tbl_72[name] or {name = name, value = value, alpha = 0, animate = setmetatable_2()}
                                                                        tbl_72[name] = cond_16
                                                                        if tbl_72[name].value ~= value then
                                                                            tbl_72[name].value = value
                                                                        end
                                                                        tbl_72[name].alpha = tbl_72[name].animate(active)
                                                                        if 0 < tbl_72[name].alpha then
                                                                            table.insert(tbl_2, 1, tbl_72[name])
                                                                        end
                                                                    end
                                                                    return flag_26, tbl_2
                                                                end
                                                                local n_10 = 124
                                                                local v_393 = setmetatable_2(n_10)
                                                                local v_394 = setmetatable_2(nil, 0.15, setmetatable_2.ease_in_out)
                                                                local v_395 = setmetatable_2()
                                                                local new_2 = tbl_65.new("hotkeys", 350, 300, n_10, 30)
                                                                local brackets = tbl_15.brackets
                                                                local val_15 = nil
                                                                val_15 = function()
                                                                    local ret, ret_2 = fn_121()
                                                                    local cond_16 = depend_6.value and (ret and tbl_13.in_game or tbl_13.is_menu_open)
                                                                    local v_4 = v_394(cond_16)
                                                                    if not cond_16 and not (0 < v_4) then
                                                                        if depend_6.value then
                                                                            return
                                                                        end
                                                                        client.unset_event_callback("paint_ui", val_15)
                                                                        return
                                                                    end
                                                                    local v_19 = new_2
                                                                    local update, update_2 = v_19.update(v_19, {alpha = v_4, w = n_10 + 8, h = 32})
                                                                    local val_26 = update + 4
                                                                    local val_27 = update_2 + 4
                                                                    local accent_2, accent_2_2, accent_3 = accent()
                                                                    local val_28 = "\007" .. fn_17(255, 255, 255, 255 * v_4) .. "Hotkeys"
                                                                    local w = brackets.w
                                                                    local val_29 = w + 3 + fn_119(nil, val_28)
                                                                    tbl_60.render_rect(val_26, val_27, n_10, nil, accent_2, accent_2_2, accent_3, v_4)
                                                                    local val_30 = val_26 + (n_10 - val_29) / 2
                                                                    renderer.texture(brackets.texture, val_30, val_27 + 6, brackets.w, brackets.h, accent_2, accent_2_2, accent_3, 255 * v_4)
                                                                    renderer.text(val_30 + w + 3, val_27 + 6, 255, 255, 255, 0, nil, nil, val_28)
                                                                    local n_36 = 0
                                                                    local v_193 = v_395(ret)
                                                                    for _, v_194 in ipairs(ret_2) do
                                                                        n_36 = n_36 + v_194.alpha
                                                                    end
                                                                    local n_37 = 0
                                                                    local n_38 = 0
                                                                    if 0 < v_193 then
                                                                        tbl_60.render_rect(val_26, val_27 + 30, n_10, 10 + 16 * n_36, accent_2, accent_2_2, accent_3, v_193 * v_4)
                                                                        for __4, v_630 in ipairs(ret_2) do
                                                                            local val_31 = v_630.alpha * v_4
                                                                            local val_32 = "\007" .. fn_17(255, 255, 255, 255 * val_31) .. v_630.name
                                                                            local v_631 = fn_17(255, 255, 255, 100 * val_31)
                                                                            local cond_17 = v_630.value or "active"
                                                                            local val_33 = "\007" .. v_631 .. cond_17
                                                                            local v_632 = fn_119(nil, val_32)
                                                                            local v_633 = fn_119(nil, val_33)
                                                                            local val_34 = val_27 + 36 + 16 * n_37
                                                                            local val_35 = v_632 + v_633 + 34
                                                                            renderer.text(val_26 + 12, val_34, 255, 255, 255, 0, nil, nil, val_32)
                                                                            renderer.text(val_26 + n_10 - v_633 - 12, val_34, 255, 255, 255, 0, nil, nil, val_33)
                                                                            if n_38 < val_35 and 124 < val_35 then
                                                                                n_38 = val_35
                                                                            end
                                                                            n_37 = n_37 + v_630.alpha
                                                                        end
                                                                    end
                                                                    n_10 = v_393(math.max(n_38, 124))
                                                                end
                                                                tmp_2 = depend_6
                                                                tmp_2.set_callback(tmp_2, function(a_2)
                                                                    if not a_2.value then
                                                                        return
                                                                    end
                                                                    client.set_event_callback("paint_ui", val_15)
                                                                end)
                                                                local tbl_73 = {}
                                                                local function fn_122(a_2, b, c)
                                                                    if a_2 then
                                                                        local val_26 = b * c * 4
                                                                        if type(a_2) ~= "string" then
                                                                            return ffi.string(a_2, val_26)
                                                                        end
                                                                        local cond_16 = #a_2 >= val_26
                                                                        if cond_16 then
                                                                            local v_4 = a_2
                                                                            cond_16 = v_4.sub(v_4, 1, val_26)
                                                                        end
                                                                        if cond_16 then
                                                                            return cond_16
                                                                        end
                                                                        cond_16 = nil
                                                                        return cond_16
                                                                    end
                                                                end
                                                                local function fn_123(a_2, b, c)
                                                                    local val_26 = b * c * 4
                                                                    local new_7 = ffi.new("uint8_t[?]", val_26)
                                                                    ffi.copy(new_7, a_2, val_26)
                                                                    local val_27 = (b - 1) * 0.5
                                                                    local val_28 = (c - 1) * 0.5
                                                                    local val_29 = (math.min(b, c) * 0.5 - 0.5) ^ 2
                                                                    for i_4 = 0, c - 1 do
                                                                        local val_30 = (i_4 - val_28) ^ 2
                                                                        for j_2 = 0, b - 1 do
                                                                            local val_31 = j_2 - val_27
                                                                            if val_29 < val_31 * val_31 + val_30 then
                                                                                new_7[(i_4 * b + j_2) * 4 + 3] = 0
                                                                            end
                                                                        end
                                                                    end
                                                                    return ffi.string(new_7, val_26)
                                                                end
                                                                local function fn_124(a_2)
                                                                    if a_2 then
                                                                        local steam_avatar = cond_6.get_steam_avatar(a_2)
                                                                        if steam_avatar then
                                                                            local width = steam_avatar.width
                                                                            local height = steam_avatar.height
                                                                            local v_4 = fn_122(steam_avatar.contents, width, height)
                                                                            if v_4 then
                                                                                local v_19 = tbl_73[a_2]
                                                                                if v_19 and v_19.rgba == v_4 then
                                                                                    return v_19.texture, width, height
                                                                                end
                                                                                local v_193 = fn_123(v_4, width, height)
                                                                                local load_rgba = renderer.load_rgba(v_193, width, height)
                                                                                tbl_73[a_2] = {rgba = v_4, texture = load_rgba}
                                                                                return load_rgba, width, height
                                                                            end
                                                                            return
                                                                        end
                                                                        return
                                                                    end
                                                                end
                                                                local function fn_125(a_2, b, c, d, e)
                                                                    local v_4 = fn_124(a_2)
                                                                    if v_4 then
                                                                        renderer.texture(v_4, b, c, d, d, 255, 255, 255, e, "f")
                                                                        return true
                                                                    end
                                                                    return false
                                                                end
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.checkbox(tmp_2, "Spectators")
                                                                local depend_7 = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                                tbl_7.new("spectators", depend_7)
                                                                local tbl_74 = {}
                                                                local function fn_126()
                                                                    local flag_26 = false
                                                                    local tbl_2 = {}
                                                                    local local_player = tbl_13.local_player
                                                                    if local_player then
                                                                        local prop = entity.get_prop(local_player, "m_hObserverTarget")
                                                                        for _, v_4 in ipairs(tbl_13.players) do
                                                                            local player_name = entity.get_player_name(v_4)
                                                                            if player_name then
                                                                                local val_26 = player_name .. v_4
                                                                                local prop_2 = entity.get_prop(v_4, "m_hObserverTarget")
                                                                                local cond_16 = tbl_13.is_valid and local_player or prop
                                                                                local cond_17 = prop_2 == cond_16
                                                                                if cond_17 then
                                                                                    flag_26 = true
                                                                                end
                                                                                local cond_18 = tbl_74[val_26] or {ent = v_4, name = player_name, alpha = 0, animate = setmetatable_2()}
                                                                                tbl_74[val_26] = cond_18
                                                                                tbl_74[val_26].alpha = tbl_74[val_26].animate(cond_17)
                                                                                if 0 < tbl_74[val_26].alpha then
                                                                                    table.insert(tbl_2, 1, tbl_74[val_26])
                                                                                end
                                                                            end
                                                                        end
                                                                        return flag_26, tbl_2
                                                                    end
                                                                    return flag_26, tbl_2
                                                                end
                                                                local n_11 = 124
                                                                local v_399 = setmetatable_2(n_11)
                                                                local v_400 = setmetatable_2(nil, 0.15, setmetatable_2.ease_in_out)
                                                                local v_401 = setmetatable_2()
                                                                local new_3 = tbl_65.new("spectators", 200, 300, n_11, 30)
                                                                local val_16 = nil
                                                                val_16 = function()
                                                                    local ret, ret_2 = fn_126()
                                                                    local cond_16 = depend_7.value and (ret and tbl_13.in_game or tbl_13.is_menu_open)
                                                                    local v_4 = v_400(cond_16)
                                                                    if not cond_16 and not (0 < v_4) then
                                                                        if depend_7.value then
                                                                            return
                                                                        end
                                                                        client.unset_event_callback("paint_ui", val_16)
                                                                        return
                                                                    end
                                                                    local v_19 = new_3
                                                                    local update, update_2 = v_19.update(v_19, {alpha = v_4, w = n_11 + 8, h = 32})
                                                                    local val_26 = update + 4
                                                                    local val_27 = update_2 + 4
                                                                    local accent_2, accent_2_2, accent_3 = accent()
                                                                    local val_28 = "\007" .. fn_17(255, 255, 255, 255 * v_4) .. "Spectators"
                                                                    local w = tbl_15.search.w
                                                                    local val_29 = w + 3 + fn_119(nil, val_28)
                                                                    tbl_60.render_rect(val_26, val_27, n_11, nil, accent_2, accent_2_2, accent_3, v_4)
                                                                    local val_30 = val_26 + (n_11 - val_29) / 2
                                                                    renderer.texture(tbl_15.search.texture, val_30, val_27 + 7, tbl_15.search.w, tbl_15.search.h, accent_2, accent_2_2, accent_3, 255 * v_4)
                                                                    renderer.text(val_30 + w + 3, val_27 + 6, 255, 255, 255, 0, nil, nil, val_28)
                                                                    local n_36 = 0
                                                                    local v_193 = v_401(ret)
                                                                    for _, v_194 in ipairs(ret_2) do
                                                                        n_36 = n_36 + v_194.alpha
                                                                    end
                                                                    local n_37 = 0
                                                                    local n_38 = 0
                                                                    if 0 < v_193 then
                                                                        tbl_60.render_rect(val_26, val_27 + 30, n_11, 10 + 16 * n_36, accent_2, accent_2_2, accent_3, v_193 * v_4)
                                                                        for __4, v_630 in ipairs(ret_2) do
                                                                            local val_31 = v_630.alpha * v_4
                                                                            local val_32 = "\007" .. fn_17(255, 255, 255, 255 * val_31) .. v_630.name
                                                                            local val_33 = val_27 + 36 + 16 * n_37
                                                                            local val_34 = fn_119(nil, val_32) + 24 + 4 + 12
                                                                            renderer.text(val_26 + 28, val_33, 255, 255, 255, 0, nil, nil, val_32)
                                                                            local v_631 = fn_10(255 * val_31, 0, 255)
                                                                            if not fn_125(entity.get_steam64(v_630.ent), val_26 + 12, val_33 + 1, 12, v_631) then
                                                                                renderer.texture(tbl_15.avatar.texture, val_26 + 12, val_33 + 1, tbl_15.avatar.w, tbl_15.avatar.h, 255, 255, 255, v_631)
                                                                            end
                                                                            if n_38 < val_34 and 124 < val_34 then
                                                                                n_38 = val_34
                                                                            end
                                                                            n_37 = n_37 + v_630.alpha
                                                                        end
                                                                    end
                                                                    n_11 = v_399(math.max(n_38, 124))
                                                                end
                                                                tmp_2 = depend_7
                                                                tmp_2.set_callback(tmp_2, function(a_2)
                                                                    if not a_2.value then
                                                                        return
                                                                    end
                                                                    client.set_event_callback("paint_ui", val_16)
                                                                end)
                                                            end
                                                            do
                                                                local tbl_75 = {}
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.checkbox(tmp_2, "Watermark")
                                                                tbl_75.checkbox = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.multiselect(tmp_2, "\n watermark items", {[1] = "Version", [2] = "Username", [3] = "Latency", [4] = "Frames", [5] = "Time"})
                                                                tbl_75.items = tmp_3.depend(tmp_3, tbl_75.checkbox, tbl_12.appearance)
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.combobox(tmp_2, "\011\012<dot>  \rPosition", {[1] = "Top Right", [2] = "Top Left", [3] = "Center Left", [4] = "Bottom Center"})
                                                                tbl_75.position = tmp_3.depend(tmp_3, tbl_75.checkbox, tbl_12.appearance)
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.combobox(tmp_2, "\011\012<dot>  \rUsername", {[1] = "Loader", [2] = "Steam", [3] = "Custom"})
                                                                tbl_75.username_source = tmp_3.depend(tmp_3, tbl_75.checkbox, tbl_12.appearance, {[1] = tbl_75.items, [2] = "Username"})
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.textbox(tmp_2, "\n username custom")
                                                                tbl_75.username_custom = tmp_3.depend(tmp_3, tbl_75.checkbox, tbl_12.appearance, {[1] = tbl_75.items, [2] = "Username"}, {[1] = tbl_75.username_source, [2] = "Custom"})
                                                                tbl_7.new("watermark", tbl_75)
                                                                local v_413 = setmetatable_2(nil, 0.15, setmetatable_2.ease_in_out)
                                                                local v_414 = setmetatable_2()
                                                                local v_415 = setmetatable_2()
                                                                local v_416 = setmetatable_2()
                                                                local n_12 = 0
                                                                local n_13 = 0
                                                                local function fn_127()
                                                                    local tbl_2 = {}
                                                                    local items = tbl_75.items
                                                                    if items.get(items, "Version") then
                                                                        tbl_2[#tbl_2 + 1] = {icon = tbl_15.code, text = cond_2}
                                                                    end
                                                                    local items_2 = tbl_75.items
                                                                    if items_2.get(items_2, "Username") then
                                                                        local cond_16 = tbl_75.username_source.value == "Steam" and getname()
                                                                        if not cond_16 then
                                                                            cond_16 = tbl_75.username_source.value == "Custom"
                                                                            if cond_16 then
                                                                                local username_custom = tbl_75.username_custom
                                                                                cond_16 = username_custom.get(username_custom)
                                                                            end
                                                                        end
                                                                        if not cond_16 then
                                                                            cond_16 = cond
                                                                        end
                                                                        tbl_2[#tbl_2 + 1] = {icon = tbl_15.person, text = cond_16}
                                                                    end
                                                                    local items_3 = tbl_75.items
                                                                    if items_3.get(items_3, "Latency") then
                                                                        if not tbl_13.is_loopback then
                                                                            tbl_2[#tbl_2 + 1] = {icon = tbl_15.satellite, text = string.format("%ims", client.latency() * 1000)}
                                                                        else
                                                                            tbl_2[#tbl_2 + 1] = {icon = tbl_15.server, text = "local"}
                                                                        end
                                                                    end
                                                                    local items_4 = tbl_75.items
                                                                    if items_4.get(items_4, "Frames") then
                                                                        local realtime = globals.realtime()
                                                                        if n_13 < realtime then
                                                                            n_12 = 1 / globals.frametime()
                                                                            n_13 = realtime + 0.3
                                                                        end
                                                                        tbl_2[#tbl_2 + 1] = {icon = tbl_15.frames, text = string.format("%ifps", n_12)}
                                                                    end
                                                                    local items_5 = tbl_75.items
                                                                    if not items_5.get(items_5, "Time") then
                                                                        return tbl_2
                                                                    end
                                                                    local system_time, system_time_2 = client.system_time()
                                                                    tbl_2[#tbl_2 + 1] = {icon = tbl_15.time, text = string.format("%02d:%02d", system_time, system_time_2)}
                                                                    return tbl_2
                                                                end
                                                                local val_17 = nil
                                                                val_17 = function()
                                                                    local value = tbl_75.checkbox.value
                                                                    local v_4 = v_413(value)
                                                                    local v_19 = v_416(value)
                                                                    if not value and not (0 < v_4) then
                                                                        if tbl_75.checkbox.value then
                                                                            return
                                                                        end
                                                                        client.unset_event_callback("paint_ui", val_17)
                                                                        return
                                                                    end
                                                                    local accent_2, accent_2_2, accent_3 = accent()
                                                                    local v_193 = fn_127()
                                                                    local floor = math.floor(tbl_61.w)
                                                                    local n_36 = 0
                                                                    for i_4, v_194 in ipairs(v_193) do
                                                                        if 1 < i_4 then
                                                                            n_36 = n_36 + 10
                                                                        end
                                                                        v_194.text_w = fn_119(nil, v_194.text)
                                                                        n_36 = n_36 + v_194.icon.w + 5 + v_194.text_w
                                                                    end
                                                                    local v_630 = v_414(#v_193 > 0)
                                                                    local floor_2 = math.floor(v_415(n_36))
                                                                    local val_26 = floor_2 + floor + tbl_60.radius * 2 * (2 - (1 - v_630)) + 5 * v_630
                                                                    local value_2 = tbl_75.position.value
                                                                    local val_27 = v_11.x - val_26 - 10
                                                                    local v_631 = fn_8(-10, 10, v_19)
                                                                    if value_2 == "Top Left" then
                                                                        v_631 = 10 * v_19
                                                                        val_27 = 10
                                                                    end
                                                                    if value_2 == "Center Left" then
                                                                        val_27 = fn_8(-val_26, 10, v_19)
                                                                        v_631 = v_11.y / 2 - tbl_60.radius
                                                                    end
                                                                    if value_2 == "Bottom Center" then
                                                                        val_27 = v_11.x / 2 - val_26 / 2
                                                                        v_631 = v_11.y - 44 * v_19
                                                                    end
                                                                    tbl_60.render_rect(val_27, v_631, floor + tbl_60.radius * 2, nil, accent_2, accent_2_2, accent_3, v_4)
                                                                    local v_632 = tbl_61
                                                                    v_632.render(v_632, val_27 + tbl_60.radius, v_631 + 17, false, {[1] = accent_2, [2] = accent_2_2, [3] = accent_3, [4] = 255 * v_4}, {[1] = accent_2, [2] = accent_2_2, [3] = accent_3, [4] = 50 * v_4})
                                                                    if 0 < v_630 then
                                                                        local val_28 = val_27 + floor + tbl_60.radius * 2 + 5
                                                                        tbl_60.render_rect(val_28, v_631, floor_2 + tbl_60.radius * 2, nil, accent_2, accent_2_2, accent_3, v_4)
                                                                        local v_633 = fn_10(255 * v_4, 0, 255)
                                                                        local val_29 = val_28 + tbl_60.radius
                                                                        for i_5, v_634 in ipairs(v_193) do
                                                                            if 1 < i_5 then
                                                                                val_29 = val_29 + 10
                                                                            end
                                                                            renderer.texture(v_634.icon.texture, val_29, v_631 + (24 - v_634.icon.h) / 2, v_634.icon.w, v_634.icon.h, accent_2, accent_2_2, accent_3, v_633)
                                                                            local val_30 = "\007" .. fn_17(255, 255, 255, 255 * v_4) .. v_634.text
                                                                            local val_31 = val_29 + v_634.icon.w + 5
                                                                            renderer.text(val_31, v_631 + 5, 255, 255, 255, 0, nil, nil, val_30)
                                                                            val_29 = val_31 + v_634.text_w
                                                                        end
                                                                    end
                                                                end
                                                                tmp_2 = tbl_75.checkbox
                                                                tmp_2.set_callback(tmp_2, function(a_2)
                                                                    if not a_2.value then
                                                                        return
                                                                    end
                                                                    client.set_event_callback("paint_ui", val_17)
                                                                end)
                                                                local function fn_128(...)
                                                                    for _, v_4 in ipairs({...}) do
                                                                        local v_19 = v_4
                                                                        for k_2, v_193 in v_19.gmatch(v_19, "\007(%x%x%x%x%x%x%x%x)([^\007]*)") do
                                                                            local ret, ret_2, ret_3 = fn_18(k_2)
                                                                            client.color_log(ret, ret_2, ret_3, v_193 .. "\000")
                                                                        end
                                                                    end
                                                                    client.color_log(255, 255, 255, "\n\000")
                                                                end
                                                                notifications = {}
                                                                local tbl_76 = {}
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.checkbox(tmp_2, "Notifications")
                                                                tbl_76.checkbox = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.multiselect(tmp_2, "\n notification display", {[1] = "Screen", [2] = "Console"})
                                                                tbl_76.display = tmp_3.depend(tmp_3, tbl_76.checkbox, tbl_12.appearance)
                                                                tbl_7.new("notifications", tbl_76)
                                                                tmp_2 = v_11.y / 1.7
                                                                local new_4 = tbl_65.new("notifications", v_11.x / 2, tmp_2 + 50, 200, 32, {
                                                                    anchor = {[1] = 0.5, [2] = 0.5},
                                                                    axis = "y",
                                                                    range = {[1] = tmp_2 - 16, [2] = tmp_2 + (v_11.y / 1.1 - tmp_2) + 16},
                                                                })
                                                                local tbl_77 = {}
                                                                notifications.center = function(a_2, b, c, d, e, f, g)
                                                                    local val_26 = f / 255
                                                                    local val_27 = fn_119(nil, g) + 11 + tbl_60.radius * 2
                                                                    local val_28 = a_2 - val_27 / 2
                                                                    tbl_60.render_rect(val_28, b, val_27, nil, c, d, e, val_26)
                                                                    local val_29 = val_28 + tbl_60.radius
                                                                    renderer.circle(val_29 + 2, b + 12, c, d, e, 75 * val_26, 4, 0, 1)
                                                                    renderer.circle(val_29 + 2, b + 12, c, d, e, 200 * val_26, 2, 0, 1)
                                                                    renderer.text(val_29 + 11, b + 5, 255, 255, 255, 0, nil, nil, g)
                                                                end
                                                                local tbl_78 = {}
                                                                notifications.screen = function(a_2, b)
                                                                    local tbl_2 = {func = a_2, alpha = 0, anim = setmetatable_2()}
                                                                    if b then
                                                                        table.insert(tbl_78, 1, tbl_2)
                                                                    elseif tbl_76.checkbox.value and tbl_76.display:get("Screen") then
                                                                        tbl_2.realtime = globals.realtime()
                                                                        table.insert(tbl_77, 1, tbl_2)
                                                                        return tbl_77[1]
                                                                    end
                                                                end
                                                                notifications.print = function(...)
                                                                    if tbl_76.checkbox.value and tbl_76.display:get("Console") then
                                                                        local accent_2, accent_2_2, accent_3 = accent()
                                                                        fn_128(" \007" .. fn_17(accent_2, accent_2_2, accent_3, 255) .. "evalate › ", ...)
                                                                        return
                                                                    end
                                                                end
                                                                local v_423 = setmetatable_2()
                                                                client.set_event_callback("paint_ui", function()
                                                                    local value = tbl_76.checkbox.value
                                                                    if value then
                                                                        local display = tbl_76.display
                                                                        value = display.get(display, "Screen")
                                                                    end
                                                                    if value then
                                                                        value = tbl_13.in_game or tbl_13.is_menu_open
                                                                    end
                                                                    local v_4 = v_423(value)
                                                                    if not value and not (0 < v_4) then
                                                                        return
                                                                    end
                                                                    new_4.rest_x = v_11.x / 2
                                                                    local v_19 = new_4
                                                                    local update, update_2, update_3, update_4 = v_19.update(v_19, {alpha = v_4})
                                                                    local val_26 = update + update_3 * 0.5
                                                                    local val_27 = update_2 + update_4 * 0.5 - 2
                                                                    local n_36 = 0
                                                                    if not (0 < #tbl_77) then
                                                                        for _, v_193 in ipairs(tbl_78) do
                                                                            if 0 < v_193.alpha then
                                                                                v_193.func(v_193, val_26, val_27 - 10 + 32 * n_36)
                                                                            end
                                                                            v_193.alpha = 255 * v_193.anim(tbl_13.is_menu_open) * v_4
                                                                            n_36 = n_36 + v_193.alpha / 255
                                                                        end
                                                                    else
                                                                        for i_4, v_194 in ipairs(tbl_77) do
                                                                            local cond_16 = globals.realtime() > v_194.realtime + 5
                                                                            if 0 < v_194.alpha then
                                                                                v_194.func(v_194, val_26, val_27 - 10 + 32 * n_36)
                                                                            end
                                                                            v_194.alpha = 255 * v_194.anim(not cond_16) * v_4
                                                                            n_36 = n_36 + v_194.alpha / 255
                                                                            if 6 < #tbl_77 then
                                                                                table.remove(tbl_77)
                                                                            end
                                                                            if cond_16 and not (0 < v_194.alpha) then
                                                                                table.remove(tbl_77, i_4)
                                                                            end
                                                                        end
                                                                    end
                                                                end)
                                                                local tbl_79 = {
                                                                    inactive = {[1] = 255, [2] = 255, [3] = 255},
                                                                    ["?"] = {[1] = 255, [2] = 93, [3] = 82, [4] = 255},
                                                                    death = {[1] = 140, [2] = 140, [3] = 140, [4] = 255},
                                                                    ["unregistered shot"] = {[1] = 140, [2] = 140, [3] = 140, [4] = 255},
                                                                    spread = {[1] = 237, [2] = 196, [3] = 119, [4] = 255},
                                                                    ["prediction error"] = {[1] = 122, [2] = 159, [3] = 250, [4] = 255},
                                                                }
                                                                notifications.build = function(a_2, b, c, d)
                                                                    if not c then
                                                                        c = 255
                                                                    end
                                                                    local val_26 = "\007" .. fn_17(tbl_79.inactive[1], tbl_79.inactive[2], tbl_79.inactive[3], c)
                                                                    local val_27 = val_26 .. a_2
                                                                    local accent_2, accent_2_2, accent_3 = accent()
                                                                    if b then
                                                                        local unpack_2, unpack_2_2, unpack_3 = unpack(b)
                                                                        accent_3 = unpack_3
                                                                        accent_2_2 = unpack_2_2
                                                                        accent_2 = unpack_2
                                                                    end
                                                                    local val_28 = "\007" .. fn_17(accent_2, accent_2_2, accent_3, c)
                                                                    for k_2, v_4 in pairs(d) do
                                                                        local v_19 = val_27
                                                                        val_27 = v_19.gsub(v_19, "{" .. k_2 .. "}", val_28 .. v_4 .. val_26)
                                                                    end
                                                                    return val_27
                                                                end
                                                                local tbl_80 = {
                                                                    [1] = "generic",
                                                                    [2] = "head",
                                                                    [3] = "chest",
                                                                    [4] = "stomach",
                                                                    [5] = "left arm",
                                                                    [6] = "right arm",
                                                                    [7] = "left leg",
                                                                    [8] = "right leg",
                                                                    [9] = "neck",
                                                                    [10] = "?",
                                                                    [11] = "gear",
                                                                }
                                                                local tbl_81 = {}
                                                                client.set_event_callback("aim_fire", function(a_2)
                                                                    tbl_81 = {}
                                                                    a_2.backtrack = globals.tickcount() - a_2.tick
                                                                    tbl_81[a_2.id] = a_2
                                                                end)
                                                                local function fn_129(a_2)
                                                                    local tbl_2 = {}
                                                                    local cond_16 = tbl_81[a_2.id] or {}
                                                                    local damage = cond_16.damage
                                                                    local floor = math.floor(a_2.hit_chance + 0.5)
                                                                    local backtrack = cond_16.backtrack
                                                                    local concat = table.concat
                                                                    local tbl_11 = {}
                                                                    local cond_17 = cond_16.teleported and "T" or ""
                                                                    local cond_18 = cond_16.interpolated and "I" or ""
                                                                    local cond_19 = cond_16.extrapolated and "E" or ""
                                                                    local cond_20 = cond_16.boosted and "B" or ""
                                                                    local cond_21 = cond_16.high_priority and "H" or ""
                                                                    tbl_11[1] = cond_17
                                                                    tbl_11[2] = cond_18
                                                                    tbl_11[3] = cond_19
                                                                    tbl_11[4] = cond_20
                                                                    tbl_11[5] = cond_21
                                                                    local v_4 = concat(tbl_11)
                                                                    local get = plist.get(a_2.target, "Force body yaw")
                                                                    local get_2 = plist.get(a_2.target, "Force body yaw value")
                                                                    if a_2.damage ~= damage then
                                                                        tbl_2[#tbl_2 + 1] = "dmg: {want_damage}"
                                                                    end
                                                                    if backtrack ~= nil and 0 < backtrack then
                                                                        tbl_2[#tbl_2 + 1] = "bt: {backtrack}t"
                                                                    end
                                                                    tbl_2[#tbl_2 + 1] = "hc: {hitchance}%"
                                                                    if 0 < #v_4 then
                                                                        tbl_2[#tbl_2 + 1] = "flags: {flags}"
                                                                    end
                                                                    if not get then
                                                                        return "› " .. table.concat(tbl_2, " · ") .. " ‹", {
                                                                            hitchance = floor,
                                                                            backtrack = backtrack,
                                                                            want_damage = damage,
                                                                            flags = v_4,
                                                                            body_yaw_value = get_2,
                                                                        }
                                                                    end
                                                                    tbl_2[#tbl_2 + 1] = "force desync: {body_yaw_value}"
                                                                    return "› " .. table.concat(tbl_2, " · ") .. " ‹", {
                                                                        hitchance = floor,
                                                                        backtrack = backtrack,
                                                                        want_damage = damage,
                                                                        flags = v_4,
                                                                        body_yaw_value = get_2,
                                                                    }
                                                                end
                                                                client.set_event_callback("aim_hit", function(a_2)
                                                                    local damage = a_2.damage
                                                                    local player_name = entity.get_player_name(a_2.target)
                                                                    local cond_16 = tbl_80[a_2.hitgroup + 1] or "?"
                                                                    local ret, ret_2 = fn_129(a_2)
                                                                    local build
                                                                    if entity.is_alive(a_2.target) then
                                                                        build = notifications.build("Hit {name} in {hitgroup} for {damage} damage " .. ret, nil, nil, {
                                                                            name = player_name,
                                                                            hitgroup = cond_16,
                                                                            damage = damage,
                                                                            flags = ret_2.flags,
                                                                            want_damage = ret_2.want_damage,
                                                                            hitchance = ret_2.hitchance,
                                                                            backtrack = ret_2.backtrack,
                                                                            body_yaw_value = ret_2.body_yaw_value,
                                                                        })
                                                                    else
                                                                        build = notifications.build("Killed {name} in {hitgroup} " .. ret, nil, nil, {
                                                                            name = player_name,
                                                                            hitgroup = cond_16,
                                                                            flags = ret_2.flags,
                                                                            want_damage = damage,
                                                                            hitchance = ret_2.hitchance,
                                                                            backtrack = ret_2.backtrack,
                                                                            body_yaw_value = ret_2.body_yaw_value,
                                                                        })
                                                                    end
                                                                    notifications.print(build)
                                                                    local tbl_2 = {icon = "", name = player_name, hitgroup = cond_16, damage = damage}
                                                                    local is_alive = entity.is_alive(a_2.target)
                                                                    notifications.screen(function(a_3, b, c)
                                                                        local build_2
                                                                        if is_alive then
                                                                            build_2 = notifications.build("Hit {name} in {hitgroup} for {damage} damage", nil, a_3.alpha, tbl_2)
                                                                        else
                                                                            build_2 = notifications.build("Killed {name} in {hitgroup}", nil, a_3.alpha, tbl_2)
                                                                        end
                                                                        local accent_2, accent_2_2, accent_3 = accent()
                                                                        notifications.center(b, c, accent_2, accent_2_2, accent_3, a_3.alpha, build_2)
                                                                    end)
                                                                end)
                                                                client.set_event_callback("aim_miss", function(a_2)
                                                                    local reason = a_2.reason
                                                                    local v_4 = tbl_79[reason]
                                                                    local player_name = entity.get_player_name(a_2.target)
                                                                    local cond_16 = tbl_80[a_2.hitgroup + 1] or "?"
                                                                    math.floor(a_2.hit_chance + 0.5)
                                                                    local ret, ret_2 = fn_129(a_2)
                                                                    local build = notifications.build("Missed in {name}'s {hitgroup} due to {reason} " .. ret, v_4, nil, {
                                                                        name = player_name,
                                                                        hitgroup = cond_16,
                                                                        reason = reason,
                                                                        flags = ret_2.flags,
                                                                        want_damage = ret_2.want_damage,
                                                                        hitchance = ret_2.hitchance,
                                                                        backtrack = ret_2.backtrack,
                                                                        body_yaw_value = ret_2.body_yaw_value,
                                                                    })
                                                                    notifications.print(build)
                                                                    local tbl_2 = {icon = "", name = player_name, hitgroup = cond_16, reason = reason}
                                                                    notifications.screen(function(a_3, b, c)
                                                                        local build_2 = notifications.build("Missed in {name}'s {hitgroup} due to {reason}", v_4, a_3.alpha, tbl_2)
                                                                        local accent_2, accent_2_2, accent_3 = accent()
                                                                        if v_4 then
                                                                            local unpack_2, unpack_2_2, unpack_3 = unpack(v_4)
                                                                            accent_3 = unpack_3
                                                                            accent_2_2 = unpack_2_2
                                                                            accent_2 = unpack_2
                                                                        end
                                                                        notifications.center(b, c, accent_2, accent_2_2, accent_3, a_3.alpha, build_2)
                                                                    end)
                                                                end)
                                                                client.set_event_callback("player_death", function(a_2)
                                                                    local local_player = tbl_13.local_player
                                                                    local userid_to_entindex = client.userid_to_entindex(a_2.userid)
                                                                    local userid_to_entindex_2 = client.userid_to_entindex(a_2.attacker)
                                                                    if userid_to_entindex == local_player then
                                                                        local player_name = entity.get_player_name(userid_to_entindex_2)
                                                                        local cond_16 = local_player == userid_to_entindex_2
                                                                        local build = notifications.build
                                                                        local cond_17 = cond_16 and "You're suicidal" or "Killed by {name}"
                                                                        local v_4 = build(cond_17, nil, nil, {name = player_name})
                                                                        notifications.print(v_4)
                                                                        local tbl_2 = {}
                                                                        local cond_18 = cond_16 and "" or ""
                                                                        tbl_2.icon = cond_18
                                                                        tbl_2.name = player_name
                                                                        notifications.screen(function(a_3, b, c)
                                                                            local build_2 = notifications.build
                                                                            local cond_19 = cond_16 and "You're suicidal" or "Killed by {name}"
                                                                            local v_19 = build_2(cond_19, nil, a_3.alpha, tbl_2)
                                                                            local accent_2, accent_2_2, accent_3 = accent()
                                                                            notifications.center(b, c, accent_2, accent_2_2, accent_3, a_3.alpha, v_19)
                                                                        end)
                                                                        return
                                                                    end
                                                                end)
                                                                client.set_event_callback("close_shot", function(a_2)
                                                                    local tbl_2 = {icon = "", name = entity.get_player_name(a_2.entity)}
                                                                    local build = notifications.build("Evaded {name}'s shot", nil, nil, tbl_2)
                                                                    notifications.print(build)
                                                                    notifications.screen(function(a_3, b, c)
                                                                        local build_2 = notifications.build("Evaded {name}'s shot", nil, a_3.alpha, tbl_2)
                                                                        local accent_2, accent_2_2, accent_3 = accent()
                                                                        notifications.center(b, c, accent_2, accent_2_2, accent_3, a_3.alpha, build_2)
                                                                    end)
                                                                end)
                                                                local tbl_82 = {taser = "Tased", knife = "Knifed", inferno = "Burned", hegrenade = "Naded"}
                                                                local tbl_83 = {taser = "Tased", knife = "Stabbed", inferno = "Burned", hegrenade = "Exploded"}
                                                                local tbl_84 = {}
                                                                local function fn_130(a_2)
                                                                    local userid_to_entindex = client.userid_to_entindex(a_2.userid)
                                                                    local player_name = entity.get_player_name(userid_to_entindex)
                                                                    local format = string.format("key:%s:%s", userid_to_entindex, player_name)
                                                                    local cond_16 = tbl_84[format] or {text = "", damage = 0, notify = notifications.screen(function() end)}
                                                                    tbl_84[format] = cond_16
                                                                    if tbl_84[format].notify == nil then
                                                                        return
                                                                    end
                                                                    tbl_84[format].damage = tbl_84[format].damage + a_2.dmg_health
                                                                    local build = notifications.build
                                                                    local cond_17 = a_2.health > 0 and "{name} was burned for {damage} hp" or "{name} burned out"
                                                                    local v_4 = build(cond_17, nil, nil, {name = player_name, damage = tbl_84[format].damage})
                                                                    if a_2.health <= 0 then
                                                                        tbl_84[format].damage = 0
                                                                    end
                                                                    tbl_84[format].text = v_4
                                                                    tbl_84[format].notify.realtime = globals.realtime()
                                                                    tbl_84[format].notify.func = function(a_3, b, c)
                                                                        if tbl_84[format] then
                                                                            local build_2 = notifications.build
                                                                            local cond_18 = a_2.health > 0 and "{name} was burned for {damage} hp" or "{name} burned out"
                                                                            local val_26 = nil
                                                                            local alpha = a_3.alpha
                                                                            local tbl_2 = {}
                                                                            local cond_19 = a_2.health > 0 and "" or ""
                                                                            tbl_2.icon = cond_19
                                                                            tbl_2.name = player_name
                                                                            tbl_2.damage = tbl_84[format].damage
                                                                            local v_19 = build_2(cond_18, val_26, alpha, tbl_2)
                                                                            local accent_2, accent_2_2, accent_3 = accent()
                                                                            notifications.center(b, c, accent_2, accent_2_2, accent_3, a_3.alpha, v_19)
                                                                            return
                                                                        end
                                                                        a_3.realtime = 0
                                                                    end
                                                                end
                                                                client.set_event_callback("paint_ui", function()
                                                                    local realtime = globals.realtime()
                                                                    for k_2, v_4 in pairs(tbl_84) do
                                                                        if v_4.notify ~= nil and v_4.notify.realtime + 5 < realtime then
                                                                            notifications.print(v_4.text)
                                                                            tbl_84[k_2] = nil
                                                                        end
                                                                    end
                                                                end)
                                                                client.set_event_callback("player_hurt", function(a_2)
                                                                    local local_player = tbl_13.local_player
                                                                    local userid_to_entindex = client.userid_to_entindex(a_2.userid)
                                                                    local userid_to_entindex_2 = client.userid_to_entindex(a_2.attacker)
                                                                    local v_4 = tbl_82[a_2.weapon]
                                                                    local v_19 = tbl_83[a_2.weapon]
                                                                    if v_19 ~= nil and v_4 ~= nil and local_player ~= nil and local_player == userid_to_entindex_2 then
                                                                        if a_2.weapon ~= "inferno" then
                                                                            local player_name = entity.get_player_name(userid_to_entindex)
                                                                            local dmg_health = a_2.dmg_health
                                                                            local build = notifications.build(v_19 .. " {name}", nil, nil, {name = player_name})
                                                                            local build_2 = notifications.build(v_4 .. " {name} for {damage} damage", nil, nil, {name = player_name, damage = dmg_health})
                                                                            local cond_16 = a_2.health > 0 and build_2 or build
                                                                            notifications.print(cond_16)
                                                                            notifications.screen(function(a_3, b, c)
                                                                                local build_3 = notifications.build(v_19 .. " {name}", nil, a_3.alpha, {name = player_name})
                                                                                local build_4 = notifications.build(v_4 .. " {name} for {damage} damage", nil, a_3.alpha, {name = player_name, damage = dmg_health})
                                                                                local cond_17 = a_2.health > 0 and build_4 or build_3
                                                                                local accent_2, accent_2_2, accent_3 = accent()
                                                                                notifications.center(b, c, accent_2, accent_2_2, accent_3, a_3.alpha, cond_17)
                                                                            end)
                                                                            return
                                                                        end
                                                                        return fn_130(a_2, userid_to_entindex, userid_to_entindex_2)
                                                                    end
                                                                end)
                                                                notifications.screen(function(a_2, b, c)
                                                                    local build = notifications.build("Welcome back, {name}!", nil, a_2.alpha, {name = "prince"})
                                                                    local accent_2, accent_2_2, accent_3 = accent()
                                                                    notifications.center(b, c, accent_2, accent_2_2, accent_3, a_2.alpha, build)
                                                                end)
                                                                notifications.screen(function(a_2, b, c)
                                                                    local v_4 = tbl_79["prediction error"]
                                                                    local build = notifications.build("Missed in {name}'s {hitgroup} due to {reason}", v_4, a_2.alpha, {name = "Zabolotny", hitgroup = "neck", reason = "prediction error"})
                                                                    local accent_2, accent_2_2, accent_3 = accent()
                                                                    if v_4 then
                                                                        local unpack_2, unpack_2_2, unpack_3 = unpack(v_4)
                                                                        accent_3 = unpack_3
                                                                        accent_2_2 = unpack_2_2
                                                                        accent_2 = unpack_2
                                                                    end
                                                                    notifications.center(b, c, accent_2, accent_2_2, accent_3, a_2.alpha, build)
                                                                end, true)
                                                                notifications.screen(function(a_2, b, c)
                                                                    local spread = tbl_79.spread
                                                                    local build = notifications.build("Missed in {name}'s {hitgroup} due to {reason}", spread, a_2.alpha, {name = "Connor", hitgroup = "stomach", reason = "spread"})
                                                                    local accent_2, accent_2_2, accent_3 = accent()
                                                                    if spread then
                                                                        local unpack_2, unpack_2_2, unpack_3 = unpack(spread)
                                                                        accent_3 = unpack_3
                                                                        accent_2_2 = unpack_2_2
                                                                        accent_2 = unpack_2
                                                                    end
                                                                    notifications.center(b, c, accent_2, accent_2_2, accent_3, a_2.alpha, build)
                                                                end, true)
                                                                notifications.screen(function(a_2, b, c)
                                                                    local build = notifications.build("Hit {name} in {hitgroup} for {damage} damage", nil, a_2.alpha, {name = "Trump", hitgroup = "right ear", damage = "11"})
                                                                    local accent_2, accent_2_2, accent_3 = accent()
                                                                    notifications.center(b, c, accent_2, accent_2_2, accent_3, a_2.alpha, build)
                                                                end, true)
                                                                notifications.screen(function(a_2, b, c)
                                                                    local v_4 = tbl_79["?"]
                                                                    local build = notifications.build("Missed in {name}'s {hitgroup} due to {reason}", v_4, a_2.alpha, {name = "prince", hitgroup = "head", reason = "?"})
                                                                    local accent_2, accent_2_2, accent_3 = accent()
                                                                    if v_4 then
                                                                        local unpack_2, unpack_2_2, unpack_3 = unpack(v_4)
                                                                        accent_3 = unpack_3
                                                                        accent_2_2 = unpack_2_2
                                                                        accent_2 = unpack_2
                                                                    end
                                                                    notifications.center(b, c, accent_2, accent_2_2, accent_3, a_2.alpha, build)
                                                                end, true)
                                                                client.set_event_callback("round_start", function()
                                                                    if not (tbl_76.checkbox.value and tbl_76.display:get("Console")) then
                                                                        return
                                                                    end
                                                                    client.color_log(255, 255, 255, "\n\000")
                                                                end)
                                                                tbl_7.space(tbl_9.angles, tbl_12.appearance)
                                                            end
                                                            do
                                                                local tbl_85 = {}
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.checkbox(tmp_2, "Arrows")
                                                                tbl_85.checkbox = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.combobox(tmp_2, "\n arrows style", {[1] = "Primed", [2] = "Delicate"})
                                                                tbl_85.style = tmp_3.depend(tmp_3, tbl_85.checkbox, tbl_12.appearance)
                                                                tbl_7.new("arrows", tbl_85)
                                                                tmp_2 = v_11.x / 2
                                                                local new_5 = tbl_65.new("arrows", tmp_2 + 20, v_11.y / 2, 18, 18, {
                                                                    anchor = {[1] = 0.5, [2] = 0.5},
                                                                    axis = "x",
                                                                    range = {[1] = tmp_2 - 9, [2] = tmp_2 + 100 + 9},
                                                                    rounding = 5,
                                                                })
                                                                local tbl_86 = {
                                                                    primed = {
                                                                        left = renderer.load_svg("<svg width=\"39\" height=\"45\" viewBox=\"0 0 39 45\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\"> <path d=\"M34.41 1.07819C36.8485 -0.329653 39.7081 2.09415 38.7188 4.73032L32.3794 21.6229C32.1244 22.3024 32.1244 23.0514 32.3794 23.731L38.7188 40.6235C39.7081 43.2597 36.8485 45.6835 34.41 44.2756L1.49996 25.275C-0.500042 24.1203 -0.500043 21.2335 1.49996 20.0788L34.41 1.07819Z\" fill=\"white\"/> </svg>", 10, 10),
                                                                        right = renderer.load_svg("<svg width=\"39\" height=\"45\" viewBox=\"0 0 39 45\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\"> <path d=\"M4.58032 44.3833C2.14187 45.7912 -0.717708 43.3674 0.271586 40.7312L6.61098 23.8387C6.866 23.1591 6.866 22.4101 6.61098 21.7306L0.271582 4.83803C-0.717712 2.20186 2.14186 -0.221952 4.58031 1.18589L37.4904 20.1865C39.4904 21.3412 39.4904 24.228 37.4904 25.3827L4.58032 44.3833Z\" fill=\"white\"/> </svg>", 10, 10),
                                                                    },
                                                                    delicate = {
                                                                        left = renderer.load_svg("<svg width=\"5\" height=\"10\" viewBox=\"0 0 5 10\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\"><path d=\"M5 0L2 0L0 4.5L0 5.5L2 10H5L3 5.5L3 5L3 4.5L5 0Z\" fill=\"white\"/></svg>", 5, 10),
                                                                        right = renderer.load_svg("<svg width=\"5\" height=\"10\" viewBox=\"0 0 5 10\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\"><path d=\"M0 10L3 10L5 5.5L5 4.5L3 -1.74846e-07L8.74228e-07 -4.37114e-07L2 4.5L2 5L2 5.5L0 10Z\" fill=\"white\"/></svg>", 5, 10),
                                                                    },
                                                                }
                                                                local v_429 = setmetatable_2()
                                                                local v_430 = setmetatable_2()
                                                                local val_18 = nil
                                                                val_18 = function()
                                                                    local cond_16 = tbl_85.checkbox.value and tbl_13.is_valid and tbl_13.in_game
                                                                    local v_4 = v_429(cond_16)
                                                                    if not cond_16 and not (0 < v_4) then
                                                                        if tbl_85.checkbox.value then
                                                                            return
                                                                        end
                                                                        client.unset_event_callback("paint_ui", val_18)
                                                                        return
                                                                    end
                                                                    local val_26 = v_11.x / 2
                                                                    local val_27 = v_11.y / 2 - 15 * v_430(tbl_13.is_scoped)
                                                                    new_5.rest_y = val_27
                                                                    local v_19 = new_5
                                                                    local update, _, update_3 = v_19.update(v_19, {alpha = v_4})
                                                                    local val_28 = update + update_3 * 0.5 - val_26
                                                                    local value = tbl_85.style.value
                                                                    local accent_2, accent_2_2, accent_3, accent_4 = accent()
                                                                    local cond_17 = tbl_13.is_left_manual and {[1] = accent_2, [2] = accent_2_2, [3] = accent_3, [4] = accent_4 * v_4} or {[1] = 0, [2] = 0, [3] = 0, [4] = 75 * v_4}
                                                                    local cond_18 = tbl_13.is_right_manual and {[1] = accent_2, [2] = accent_2_2, [3] = accent_3, [4] = accent_4 * v_4} or {[1] = 0, [2] = 0, [3] = 0, [4] = 75 * v_4}
                                                                    if value == "Primed" then
                                                                        renderer.texture(tbl_86.primed.left, val_26 - val_28 - 5, val_27 - 5, 10, 10, cond_17[1], cond_17[2], cond_17[3], cond_17[4])
                                                                        renderer.texture(tbl_86.primed.right, val_26 + val_28 - 5, val_27 - 5, 10, 10, cond_18[1], cond_18[2], cond_18[3], cond_18[4])
                                                                    end
                                                                    if value ~= "Delicate" then
                                                                        return
                                                                    end
                                                                    renderer.texture(tbl_86.delicate.left, val_26 - val_28 - 2.5, val_27 - 5, 5, 10, cond_17[1], cond_17[2], cond_17[3], cond_17[4])
                                                                    renderer.texture(tbl_86.delicate.right, val_26 + val_28 - 2.5, val_27 - 5, 5, 10, cond_18[1], cond_18[2], cond_18[3], cond_18[4])
                                                                end
                                                                tmp_2 = tbl_85.checkbox
                                                                tmp_2.set_callback(tmp_2, function(a_2)
                                                                    if not a_2.value then
                                                                        return
                                                                    end
                                                                    client.set_event_callback("paint_ui", val_18)
                                                                end)
                                                                local tbl_87 = {}
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.checkbox(tmp_2, "Damage")
                                                                tbl_87.checkbox = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.combobox(tmp_2, "\n damage font", {[1] = "Base", [2] = "Custom", [3] = "Pixel"})
                                                                tbl_87.font = tmp_3.depend(tmp_3, tbl_87.checkbox, tbl_12.appearance)
                                                                tbl_7.new("damage", tbl_87)
                                                                local font = cond_9.create_font("Arial", 9, 400, {[1] = 16, [2] = 128})
                                                                local new_6 = tbl_65.new("damage", v_11.x / 2 + 5, v_11.y / 2 - 15, 25, 14, {limit = {x = v_11.x / 2 - 50, y = v_11.y / 2 - 50, w = 100, h = 100}, rounding = 4})
                                                                local v_436 = setmetatable_2()
                                                                local v_437 = setmetatable_2(0, 0.1, setmetatable_2.ease_in_out)
                                                                local val_19 = nil
                                                                val_19 = function()
                                                                    local cond_16 = tbl_87.checkbox.value and tbl_13.is_valid and tbl_13.in_game
                                                                    local v_4 = v_436(cond_16)
                                                                    if not cond_16 and not (0 < v_4) then
                                                                        if tbl_87.checkbox.value then
                                                                            return
                                                                        end
                                                                        client.unset_event_callback("paint_ui", val_19)
                                                                        return
                                                                    end
                                                                    local value = tbl_87.font.value
                                                                    local cond_17 = tbl_13.is_min_damage and {[1] = 255, [2] = 255, [3] = 255, [4] = 255 * v_4} or {[1] = 255, [2] = 255, [3] = 255, [4] = 50 * v_4}
                                                                    local floor = math.floor(v_437(tbl_13.min_damage) + 0.5)
                                                                    local tostring_2 = tostring(floor)
                                                                    local val_26
                                                                    if value ~= "Base" then
                                                                        if value ~= "Pixel" then
                                                                            val_26 = cond_9.get_text_size(font, tostring_2) + 5
                                                                        else
                                                                            val_26 = fn_119("-", tostring_2) + 6
                                                                        end
                                                                    else
                                                                        val_26 = fn_119(nil, tostring_2) + 5
                                                                    end
                                                                    local v_19 = new_6
                                                                    local update, update_2 = v_19.update(v_19, {alpha = v_4, w = val_26})
                                                                    if value ~= "Base" then
                                                                        if value ~= "Pixel" then
                                                                            if value == "Custom" then
                                                                                cond_9.draw_text(update + 2, update_2 + 3, cond_17[1], cond_17[2], cond_17[3], cond_17[4], font, tostring_2)
                                                                            end
                                                                        else
                                                                            renderer.text(update + 1, update_2 + 2, cond_17[1], cond_17[2], cond_17[3], cond_17[4], "-", nil, tostring_2)
                                                                        end
                                                                    else
                                                                        renderer.text(update + 2, update_2 + 1, cond_17[1], cond_17[2], cond_17[3], cond_17[4], nil, nil, tostring_2)
                                                                    end
                                                                end
                                                                tmp_2 = tbl_87.checkbox
                                                                tmp_2.set_callback(tmp_2, function(a_2)
                                                                    if not a_2.value then
                                                                        return
                                                                    end
                                                                    client.set_event_callback("paint_ui", val_19)
                                                                end)
                                                                local font_holder = {}
                                                                font_holder.content = cond_9.create_font("Arial", 9, 400, {})
                                                                local tbl_88 = {}
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.checkbox(tmp_2, "Crosshair")
                                                                tbl_88.checkbox = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.combobox(tmp_2, "\ncrosshair style", {[1] = "Star", [2] = "Pixel"})
                                                                tbl_88.style = tmp_3.depend(tmp_3, tbl_12.appearance, tbl_88.checkbox)
                                                                tbl_7.new("crosshair", tbl_88)
                                                                tmp_2 = tbl_65.new
                                                                tmp_3 = v_11.x / 2
                                                                tmp_4 = v_11.y / 2 + 20
                                                                tmp_5 = {anchor = {[1] = 0.5, [2] = 0.5}, axis = "y"}
                                                                tmp_6 = {}
                                                                tmp_7 = v_11.y / 2 + 100
                                                                tmp_6[1] = v_11.y / 2
                                                                tmp_6[2] = tmp_7
                                                                tmp_5.range = tmp_6
                                                                tmp_5.rounding = 4
                                                                local v_449 = tmp_2("crosshair", tmp_3, tmp_4, 55, 18, tmp_5)
                                                                local tbl_89 = {}
                                                                tmp_2 = function(a_2, b)
                                                                    local tbl_2 = {data = {}}
                                                                    local cond_16 = b or 0
                                                                    tbl_2.offset = cond_16
                                                                    tbl_2.off = 0
                                                                    tbl_2.create = function(a_3, b_2)
                                                                        table.insert(a_3.data, setmetatable(b_2, {
                                                                            __index = {
                                                                                alpha = 0,
                                                                                anim = setmetatable_2(),
                                                                                get = function()
                                                                                    return true
                                                                                end,
                                                                                paint = function() end,
                                                                            },
                                                                        }))
                                                                    end
                                                                    tbl_89[a_2] = tbl_2
                                                                    return tbl_89[a_2]
                                                                end
                                                                local v_451 = setmetatable_2()
                                                                local v_452 = setmetatable_2()
                                                                local val_20 = nil
                                                                val_20 = function()
                                                                    local cond_16 = tbl_88.checkbox.value and tbl_13.is_valid and tbl_13.in_game
                                                                    local v_4 = v_451(cond_16)
                                                                    if not cond_16 and v_4 == 0 then
                                                                        if tbl_88.checkbox.value then
                                                                            return
                                                                        end
                                                                        client.unset_event_callback("paint_ui", val_20)
                                                                        return
                                                                    end
                                                                    local v_19 = v_449
                                                                    local update, update_2, update_3, update_4 = v_19.update(v_19, {alpha = v_4})
                                                                    local val_26 = update + update_3 / 2
                                                                    local val_27 = update_2 + update_4 / 2
                                                                    local value = tbl_88.style.value
                                                                    local v_193 = v_452
                                                                    local cond_17 = tbl_13.is_scoped and value ~= "Pixel"
                                                                    local val_28 = val_26 + 30 * v_193(cond_17)
                                                                    local v_194 = val_27
                                                                    for k_2, v_630 in pairs(tbl_89) do
                                                                        local n_36 = 0
                                                                        for _, v_631 in ipairs(v_630.data) do
                                                                            local cond_18 = v_631.get(v_631) and value == k_2
                                                                            v_631.alpha = fn_10(v_631.anim(cond_18) * v_4, 0, 1)
                                                                            if 0 < v_631.alpha then
                                                                                v_631.paint(v_631, val_28, v_194 + v_630.offset * n_36)
                                                                            end
                                                                            n_36 = n_36 + v_631.alpha
                                                                        end
                                                                    end
                                                                end
                                                                tmp_3 = tbl_88.checkbox
                                                                tmp_3.set_callback(tmp_3, function(a_2)
                                                                    if not a_2.value then
                                                                        return
                                                                    end
                                                                    client.set_event_callback("paint_ui", val_20)
                                                                end)
                                                                tmp_3 = tmp_2("Star", 10)
                                                                tmp_4 = tmp_3
                                                                tmp_4.create(tmp_4, {
                                                                    paint = function(a_2, b, c)
                                                                        local val_26 = c - 2
                                                                        local accent_2, accent_2_2, accent_3, accent_4 = accent()
                                                                        tbl_58.shadow(b - 18, val_26 + 2, 36, 3, accent_2, accent_2_2, accent_3, accent_4 * 0.2 * a_2.alpha, 15, 0, true)
                                                                        local v_4 = tbl_61
                                                                        local v_19 = v_4
                                                                        local render = v_4.render
                                                                        local tbl_2 = {}
                                                                        local val_27 = accent_4 * a_2.alpha
                                                                        tbl_2[1] = accent_2
                                                                        tbl_2[2] = accent_2_2
                                                                        tbl_2[3] = accent_3
                                                                        tbl_2[4] = val_27
                                                                        local tbl_11 = {}
                                                                        local val_28 = accent_4 * 0.3 * a_2.alpha
                                                                        tbl_11[1] = accent_2
                                                                        tbl_11[2] = accent_2_2
                                                                        tbl_11[3] = accent_3
                                                                        tbl_11[4] = val_28
                                                                        render(v_19, b, val_26 + 8, true, tbl_2, tbl_11)
                                                                        local val_29 = 45 * (fn_10(math.abs(tbl_13.body_yaw), 0, 58) / 58)
                                                                        if not (1 < val_29) then
                                                                            return
                                                                        end
                                                                        renderer.gradient(b - val_29 / 2 + 1, val_26 + 7, val_29 / 2, 1, accent_2, accent_2_2, accent_3, 0, accent_2, accent_2_2, accent_3, accent_4 * a_2.alpha, true)
                                                                        renderer.gradient(b, val_26 + 7, val_29 / 2, 1, accent_2, accent_2_2, accent_3, accent_4 * a_2.alpha, accent_2, accent_2_2, accent_3, 0, true)
                                                                    end,
                                                                })
                                                                tmp_4 = tmp_3
                                                                tmp_4.create(tmp_4, {
                                                                    get = function()
                                                                        return tbl_13.is_double_tap
                                                                    end,
                                                                    charge_anim = setmetatable_2(),
                                                                    paint = function(a_2, b, c)
                                                                        renderer.text(b - 6, c, 255, 255, 255, 255 * a_2.alpha, "-", nil, "DT")
                                                                        local charge_anim = a_2.charge_anim(tbl_13.charge)
                                                                        if not (0 < charge_anim) then
                                                                            return
                                                                        end
                                                                        local accent_2, accent_2_2, accent_3, accent_4 = accent()
                                                                        renderer.circle_outline(b + 10, c + 6, 0, 0, 0, accent_4 * 0.5 * a_2.alpha, 2.5, -180, 1, 1)
                                                                        renderer.circle_outline(b + 10, c + 6, accent_2, accent_2_2, accent_3, accent_4 * a_2.alpha, 2.5, -180, charge_anim, 1)
                                                                    end,
                                                                })
                                                                tmp_4 = tmp_3
                                                                tmp_4.create(tmp_4, {
                                                                    get = function()
                                                                        return tbl_13.is_hide_shots
                                                                    end,
                                                                    paint = function(a_2, b, c)
                                                                        local cond_16 = tbl_13.is_double_tap and 0.4 or 1
                                                                        renderer.text(b - 6, c, 255, 255, 255, 255 * cond_16 * a_2.alpha, "-", nil, "OS")
                                                                    end,
                                                                })
                                                                tmp_4 = tmp_3
                                                                tmp_4.create(tmp_4, {
                                                                    get = function()
                                                                        return tbl_13.is_min_damage
                                                                    end,
                                                                    paint = function(a_2, b, c)
                                                                        renderer.text(b - 9, c, 255, 255, 255, 255 * a_2.alpha, "-", nil, "DMG")
                                                                    end,
                                                                })
                                                            end
                                                            do
                                                                tmp_4 = tmp_3
                                                                tmp_4.create(tmp_4, {
                                                                    get = function()
                                                                        local cond_16 = tbl_13.is_freestanding or tbl_13.is_force_body_aim
                                                                        if cond_16 then
                                                                            return cond_16
                                                                        end
                                                                        cond_16 = tbl_13.is_force_safe_point
                                                                        return cond_16
                                                                    end,
                                                                    paint = function(a_2, b, c)
                                                                        local format = string.format
                                                                        local str = "\007%02x%02x%02x%02xSP  \007%02x%02x%02x%02xBA  \007%02x%02x%02x%02xFS"
                                                                        local n_36 = 255
                                                                        local n_37 = 255
                                                                        local n_38 = 255
                                                                        local cond_16 = tbl_13.is_force_safe_point and 255 * a_2.alpha or 102 * a_2.alpha
                                                                        local n_39 = 255
                                                                        local n_40 = 255
                                                                        local n_41 = 255
                                                                        local cond_17 = tbl_13.is_force_body_aim and 255 * a_2.alpha or 102 * a_2.alpha
                                                                        local n_42 = 255
                                                                        local n_43 = 255
                                                                        local n_44 = 255
                                                                        local cond_18 = tbl_13.is_freestanding and 255 * a_2.alpha or 102 * a_2.alpha
                                                                        local v_4 = format(str, n_36, n_37, n_38, cond_16, n_39, n_40, n_41, cond_17, n_42, n_43, n_44, cond_18)
                                                                        renderer.text(b - 18, c, 255, 255, 255, 255 * a_2.alpha, "-", nil, v_4)
                                                                    end,
                                                                })
                                                                tmp_3 = tmp_2("Pixel", 9)
                                                                tmp_2 = tmp_3
                                                                tmp_2.create(tmp_2, {
                                                                    paint = function(a_2, b, c)
                                                                        local val_26 = c - 3
                                                                        local accent_2, accent_2_2, accent_3 = accent()
                                                                        tbl_58.shadow(b, val_26 + 5, 30, 2, accent_2, accent_2_2, accent_3, 51 * a_2.alpha, 15, 0, true)
                                                                        local upper = string.upper(cond_2)
                                                                        local text_animate = tbl_59.text_animate
                                                                        local tbl_2 = {}
                                                                        local val_27 = 255 * a_2.alpha
                                                                        tbl_2[1] = accent_2
                                                                        tbl_2[2] = accent_2_2
                                                                        tbl_2[3] = accent_3
                                                                        tbl_2[4] = val_27
                                                                        local tbl_11 = {}
                                                                        local val_28 = 76.5 * a_2.alpha
                                                                        tbl_11[1] = accent_2
                                                                        tbl_11[2] = accent_2_2
                                                                        tbl_11[3] = accent_3
                                                                        tbl_11[4] = val_28
                                                                        local v_4 = text_animate("EVALATE", 1.3, 0.5, tbl_2, tbl_11)
                                                                        local val_29 = "\007" .. fn_17(accent_2, accent_2_2, accent_3, 255 * fn_8(tbl_13.pulse, 1, 0.2) * a_2.alpha) .. upper
                                                                        renderer.text(b, val_26, accent_2, accent_2_2, accent_3, 255 * a_2.alpha, "-", nil, v_4 .. val_29)
                                                                        local v_19 = fn_119("-", "EVALATE" .. upper)
                                                                        local val_30 = v_19 * (fn_10(math.abs(tbl_13.body_yaw), 0, 58) / 58)
                                                                        renderer.rectangle(b + 2, val_26 + 10, v_19, 1, accent_2, accent_2_2, accent_3, 50 * a_2.alpha)
                                                                        if not (1 < val_30) then
                                                                            return
                                                                        end
                                                                        renderer.rectangle(b + 2, val_26 + 10, val_30, 1, accent_2, accent_2_2, accent_3, 255 * a_2.alpha)
                                                                    end,
                                                                })
                                                                tmp_2 = tmp_3
                                                                tmp_2.create(tmp_2, {
                                                                    get = function()
                                                                        return tbl_13.is_double_tap
                                                                    end,
                                                                    charge_anim = setmetatable_2(),
                                                                    paint = function(a_2, b, c)
                                                                        local accent_2, accent_2_2, accent_3 = accent()
                                                                        local cond_16 = tbl_13.charged and 255 or 100
                                                                        renderer.text(b, c, accent_2, accent_2_2, accent_3, cond_16 * a_2.alpha, "-", nil, "DOUBLETAP")
                                                                    end,
                                                                })
                                                                tmp_2 = tmp_3
                                                                tmp_2.create(tmp_2, {
                                                                    get = function()
                                                                        return tbl_13.is_hide_shots
                                                                    end,
                                                                    paint = function(a_2, b, c)
                                                                        local accent_2, accent_2_2, accent_3, accent_4 = accent()
                                                                        local cond_16 = tbl_13.is_double_tap and 0.4 or 1
                                                                        renderer.text(b, c, accent_2, accent_2_2, accent_3, accent_4 * cond_16 * a_2.alpha, "-", nil, "HIDESHOTS")
                                                                    end,
                                                                })
                                                                tmp_2 = tmp_3
                                                                tmp_2.create(tmp_2, {
                                                                    get = function()
                                                                        return tbl_13.is_min_damage
                                                                    end,
                                                                    paint = function(a_2, b, c)
                                                                        local accent_2, accent_2_2, accent_3, accent_4 = accent()
                                                                        renderer.text(b, c, accent_2, accent_2_2, accent_3, accent_4 * a_2.alpha, "-", nil, "DAMAGE")
                                                                    end,
                                                                })
                                                                tmp_2 = tmp_3
                                                                tmp_2.create(tmp_2, {
                                                                    get = function()
                                                                        return tbl_13.is_freestanding
                                                                    end,
                                                                    paint = function(a_2, b, c)
                                                                        local accent_2, accent_2_2, accent_3, accent_4 = accent()
                                                                        renderer.text(b, c, accent_2, accent_2_2, accent_3, accent_4 * a_2.alpha, "-", nil, "FREESTAND")
                                                                    end,
                                                                })
                                                                tmp_2 = tmp_3
                                                                tmp_2.create(tmp_2, {
                                                                    get = function()
                                                                        return tbl_13.is_force_body_aim
                                                                    end,
                                                                    paint = function(a_2, b, c)
                                                                        local accent_2, accent_2_2, accent_3, accent_4 = accent()
                                                                        renderer.text(b, c, accent_2, accent_2_2, accent_3, accent_4 * a_2.alpha, "-", nil, "BODYAIM")
                                                                    end,
                                                                })
                                                                tmp_2 = tmp_3
                                                                tmp_2.create(tmp_2, {
                                                                    get = function()
                                                                        return tbl_13.is_force_safe_point
                                                                    end,
                                                                    paint = function(a_2, b, c)
                                                                        local accent_2, accent_2_2, accent_3, accent_4 = accent()
                                                                        renderer.text(b, c, accent_2, accent_2_2, accent_3, accent_4 * a_2.alpha, "-", nil, "SAFEPOINT")
                                                                    end,
                                                                })
                                                                local tbl_90 = {}
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.checkbox(tmp_2, "Scope lines")
                                                                tbl_90.checkbox = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.multiselect(tmp_2, "\n scope styling", {[1] = "Inverted", [2] = "T Style"})
                                                                tbl_90.color_style = tmp_3.depend(tmp_3, tbl_90.checkbox, tbl_12.appearance)
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.color_picker(tmp_2, "\n scope color", 255, 255, 255, 150)
                                                                tbl_90.color = tmp_3.depend(tmp_3, tbl_90.checkbox, tbl_12.appearance)
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.slider(tmp_2, "\011\012<dot>  \rGap", 0, 100, 5, true, "px")
                                                                tbl_90.offset = tmp_3.depend(tmp_3, tbl_90.checkbox, tbl_12.appearance)
                                                                tmp_2 = tbl_9.angles
                                                                tmp_3 = tmp_2.slider(tmp_2, "\011\012<dot>  \rSize", 0, 300, 55, true, "px")
                                                                tbl_90.length = tmp_3.depend(tmp_3, tbl_90.checkbox, tbl_12.appearance)
                                                                tbl_7.new("scope_lines", tbl_90)
                                                                local v_478 = setmetatable_2(nil, 0.15, setmetatable_2.ease_in_out)
                                                                local val_21 = nil
                                                                val_21 = function()
                                                                    local remove_scope_overlay = tbl_6.visuals.effects.remove_scope_overlay
                                                                    remove_scope_overlay.set(remove_scope_overlay, true)
                                                                    local cond_16 = tbl_90.checkbox.value and tbl_13.is_valid and tbl_13.is_scoped and tbl_13.in_game
                                                                    local v_4 = fn_10
                                                                    local v_19 = v_478
                                                                    local cond_17 = cond_16 and 1.1 or 0
                                                                    local v_193 = v_4(v_19(cond_17), 0, 1)
                                                                    if not cond_16 and not (0 < v_193) then
                                                                        if tbl_90.checkbox.value then
                                                                            return
                                                                        end
                                                                        client.unset_event_callback("paint_ui", val_21)
                                                                        return
                                                                    end
                                                                    local val_26 = v_11.x / 2
                                                                    local val_27 = v_11.y / 2
                                                                    local value = tbl_90.offset.value
                                                                    local value_2 = tbl_90.length.value
                                                                    local color_style = tbl_90.color_style
                                                                    local get = color_style.get(color_style, "T Style")
                                                                    local color_style_2 = tbl_90.color_style
                                                                    local get_2 = color_style_2.get(color_style_2, "Inverted")
                                                                    local color = tbl_90.color
                                                                    local get_3, get_2_2, get_3_2, get_4 = color.get(color)
                                                                    local cond_18 = get_2 and {[1] = get_3, [2] = get_2_2, [3] = get_3_2, [4] = get_4 * v_193} or {[1] = get_3, [2] = get_2_2, [3] = get_3_2, [4] = 0}
                                                                    local cond_19 = get_2 and {[1] = get_3, [2] = get_2_2, [3] = get_3_2, [4] = 0} or {[1] = get_3, [2] = get_2_2, [3] = get_3_2, [4] = get_4 * v_193}
                                                                    if not get then
                                                                        renderer.gradient(val_26, val_27 - value - value_2, 1, value_2, cond_18[1], cond_18[2], cond_18[3], cond_18[4], cond_19[1], cond_19[2], cond_19[3], cond_19[4], false)
                                                                    end
                                                                    renderer.gradient(val_26, val_27 + value, 1, value_2, cond_19[1], cond_19[2], cond_19[3], cond_19[4], cond_18[1], cond_18[2], cond_18[3], cond_18[4], false)
                                                                    renderer.gradient(val_26 + value, val_27, value_2, 1, cond_19[1], cond_19[2], cond_19[3], cond_19[4], cond_18[1], cond_18[2], cond_18[3], cond_18[4], true)
                                                                    renderer.gradient(val_26 - value - value_2, val_27, value_2, 1, cond_18[1], cond_18[2], cond_18[3], cond_18[4], cond_19[1], cond_19[2], cond_19[3], cond_19[4], true)
                                                                end
                                                                local function fn_131()
                                                                    local remove_scope_overlay = tbl_6.visuals.effects.remove_scope_overlay
                                                                    remove_scope_overlay.set(remove_scope_overlay, false)
                                                                end
                                                                tmp_2 = tbl_90.checkbox
                                                                tmp_2.set_callback(tmp_2, function(a_2)
                                                                    if a_2.value then
                                                                        client.set_event_callback("paint", fn_131)
                                                                        client.set_event_callback("paint_ui", val_21)
                                                                    else
                                                                        client.unset_event_callback("paint", fn_131)
                                                                        local remove_scope_overlay = tbl_6.visuals.effects.remove_scope_overlay
                                                                        remove_scope_overlay.set(remove_scope_overlay, true)
                                                                    end
                                                                end)
                                                                tbl_7.space(tbl_9.angles, tbl_12.appearance)
                                                            end
                                                        end
                                                    end
                                                    do
                                                        local tbl_91 = {}
                                                        tmp_2 = tbl_9.angles
                                                        tmp_3 = tmp_2.checkbox(tmp_2, "Viewmodel")
                                                        tbl_91.checkbox = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                        tmp_2 = tbl_9.angles
                                                        tmp_3 = tmp_2.slider(tmp_2, "\nfov", 0, 1500, 680, true, nil, 0.1)
                                                        tbl_91.fov = tmp_3.depend(tmp_3, tbl_91.checkbox, tbl_12.appearance)
                                                        tmp_2 = tbl_9.angles
                                                        tmp_3 = tmp_2.slider(tmp_2, "\nx", -100, 100, 25, true, nil, 0.1)
                                                        tbl_91.offset_x = tmp_3.depend(tmp_3, tbl_91.checkbox, tbl_12.appearance)
                                                        tmp_2 = tbl_9.angles
                                                        tmp_3 = tmp_2.slider(tmp_2, "\ny", -100, 100, 0, true, nil, 0.1)
                                                        tbl_91.offset_y = tmp_3.depend(tmp_3, tbl_91.checkbox, tbl_12.appearance)
                                                        tmp_2 = tbl_9.angles
                                                        tmp_3 = tmp_2.slider(tmp_2, "\nz", -100, 100, -20, true, nil, 0.1)
                                                        tbl_91.offset_z = tmp_3.depend(tmp_3, tbl_91.checkbox, tbl_12.appearance)
                                                        tmp_2 = tbl_9.angles
                                                        tmp_3 = tmp_2.button(tmp_2, "Reset")
                                                        tbl_91.reset = tmp_3.depend(tmp_3, tbl_91.checkbox, tbl_12.appearance)
                                                        tbl_7.new("viewmodel", tbl_91)
                                                        local tbl_92 = {[1] = "fov", [2] = "offset_x", [3] = "offset_y", [4] = "offset_z"}
                                                        tmp_2 = tbl_91.reset
                                                        tmp_2.set_callback(tmp_2, function()
                                                            for _, v_4 in ipairs(tbl_92) do
                                                                local v_19 = tbl_91[v_4]
                                                                v_19.reset(v_19)
                                                            end
                                                        end)
                                                        local tbl_93 = {
                                                            fov = cvar.viewmodel_fov,
                                                            offset_x = cvar.viewmodel_offset_x,
                                                            offset_y = cvar.viewmodel_offset_y,
                                                            offset_z = cvar.viewmodel_offset_z,
                                                        }
                                                        local tbl_94 = {}
                                                        tmp_2 = tbl_93.fov
                                                        tbl_94.fov = tmp_2.get_float(tmp_2)
                                                        tmp_2 = tbl_93.offset_x
                                                        tbl_94.offset_x = tmp_2.get_float(tmp_2)
                                                        tmp_2 = tbl_93.offset_y
                                                        tbl_94.offset_y = tmp_2.get_float(tmp_2)
                                                        tmp_2 = tbl_93.offset_z
                                                        tbl_94.offset_z = tmp_2.get_float(tmp_2)
                                                        local function fn_132()
                                                            local fov = tbl_93.fov
                                                            fov.set_raw_float(fov, tbl_94.fov)
                                                            local offset_x = tbl_93.offset_x
                                                            offset_x.set_raw_float(offset_x, tbl_94.offset_x)
                                                            local offset_y = tbl_93.offset_y
                                                            offset_y.set_raw_float(offset_y, tbl_94.offset_y)
                                                            local offset_z = tbl_93.offset_z
                                                            offset_z.set_raw_float(offset_z, tbl_94.offset_z)
                                                        end
                                                        local tbl_95 = {fov = tbl_94.fov, offset_x = tbl_94.offset_x, offset_y = tbl_94.offset_y}
                                                        tmp_2 = tbl_94.offset_z
                                                        tbl_95.offset_z = tmp_2
                                                        local fn_133
                                                        fn_133 = function()
                                                            local value = tbl_91.checkbox.value
                                                            local n_36 = 0
                                                            for _, v_4 in ipairs(tbl_92) do
                                                                local cond_16 = value and tbl_91[v_4].value * 0.1 or tbl_94[v_4]
                                                                tbl_95[v_4] = fn_9(tbl_95[v_4], cond_16, 10)
                                                                if cond_16 == tbl_95[v_4] and tbl_95[v_4] == tbl_93[v_4]:get_float() then
                                                                    n_36 = n_36 + 1
                                                                else
                                                                    local v_19 = tbl_93[v_4]
                                                                    v_19.set_raw_float(v_19, tbl_95[v_4])
                                                                end
                                                            end
                                                            if not (#tbl_92 <= n_36) then
                                                                return
                                                            end
                                                            if not value then
                                                                fn_132()
                                                            end
                                                            client.unset_event_callback("paint_ui", fn_133)
                                                        end
                                                        tmp_2 = function()
                                                            client.set_event_callback("paint_ui", fn_133)
                                                        end
                                                        tmp_3 = tbl_91.checkbox
                                                        tmp_3.set_callback(tmp_3, tmp_2)
                                                        tmp_3 = tbl_91.fov
                                                        tmp_3.set_callback(tmp_3, tmp_2)
                                                        tmp_3 = tbl_91.offset_x
                                                        tmp_3.set_callback(tmp_3, tmp_2)
                                                        tmp_3 = tbl_91.offset_y
                                                        tmp_3.set_callback(tmp_3, tmp_2)
                                                        tmp_3 = tbl_91.offset_z
                                                        tmp_3.set_callback(tmp_3, tmp_2)
                                                        client.set_event_callback("shutdown", fn_132)
                                                    end
                                                    do
                                                        local tbl_96 = {}
                                                        tmp_2 = tbl_9.angles
                                                        tmp_3 = tmp_2.checkbox(tmp_2, "Aspect ratio")
                                                        tbl_96.checkbox = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                        tmp_2 = tbl_9.angles
                                                        tmp_3 = tmp_2.slider(tmp_2, "\naspect ratio value", 50, 250, 140, true, nil, 0.01)
                                                        tmp_2 = tbl_12.appearance
                                                        tbl_96.slider = tmp_3.depend(tmp_3, tbl_96.checkbox, tmp_2)
                                                        tbl_7.new("aspect_ratio", tbl_96)
                                                        local r_aspectratio = cvar.r_aspectratio
                                                        local n_14 = 1.78
                                                        local function fn_134()
                                                            local v_4 = r_aspectratio
                                                            v_4.set_float(v_4, 0)
                                                        end
                                                        local fn_135
                                                        fn_135 = function()
                                                            local cond_16 = tbl_96.checkbox.value and tbl_96.slider.value * 0.01 or 1.78
                                                            n_14 = fn_9(n_14, cond_16, 12)
                                                            if cond_16 == n_14 then
                                                                if not tbl_96.checkbox.value then
                                                                    fn_134()
                                                                end
                                                                client.unset_event_callback("paint_ui", fn_135)
                                                            else
                                                                local v_4 = r_aspectratio
                                                                v_4.set_float(v_4, n_14)
                                                            end
                                                        end
                                                        tmp_2 = function()
                                                            client.set_event_callback("paint_ui", fn_135)
                                                        end
                                                        tmp_3 = tbl_96.slider
                                                        tmp_3.set_callback(tmp_3, tmp_2)
                                                        tmp_3 = tbl_96.checkbox
                                                        tmp_3.set_callback(tmp_3, tmp_2)
                                                        client.set_event_callback("shutdown", fn_134)
                                                        local tbl_97 = {}
                                                        tmp_2 = tbl_9.angles
                                                        tmp_3 = tmp_2.checkbox(tmp_2, "Animate zoom")
                                                        tbl_97.checkbox = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                        tmp_2 = tbl_9.angles
                                                        tmp_3 = tmp_2.slider(tmp_2, "\n animate zoom value", 1, 50, 10, true)
                                                        tbl_97.value = tmp_3.depend(tmp_3, tbl_97.checkbox, tbl_12.appearance)
                                                        tmp_2 = tbl_97
                                                        tbl_7.new("znimate_zoom", tmp_2)
                                                        local n_15 = 0
                                                        local function fn_136()
                                                            local zoom_fov = tbl_6.misc.zoom_fov
                                                            zoom_fov.override(zoom_fov)
                                                        end
                                                        local fn_137
                                                        fn_137 = function(a_2)
                                                            local value = tbl_97.checkbox.value
                                                            local cond_16 = value and tbl_13.is_valid and tbl_13.is_scoped
                                                            local cond_17 = cond_16 and tbl_97.value.value or 0
                                                            local zoom_fov = tbl_6.misc.zoom_fov
                                                            zoom_fov.override(zoom_fov, 0)
                                                            if n_15 ~= cond_17 then
                                                                n_15 = fn_9(n_15, cond_17, 13)
                                                            end
                                                            a_2.fov = a_2.fov - n_15
                                                            if not (not value and n_15 == cond_17) then
                                                                return
                                                            end
                                                            fn_136()
                                                            client.unset_event_callback("override_view", fn_137)
                                                        end
                                                        defer(fn_136)
                                                        tmp_2 = tbl_97.checkbox
                                                        tmp_2.set_callback(tmp_2, function()
                                                            client.set_event_callback("override_view", fn_137)
                                                        end)
                                                        local tbl_98 = {}
                                                        tmp_2 = tbl_9.angles
                                                        tmp_3 = tmp_2.checkbox(tmp_2, "Thirdperson distance")
                                                        tbl_98.checkbox = tmp_3.depend(tmp_3, tbl_12.appearance)
                                                        tmp_2 = tbl_9.angles
                                                        tmp_3 = 200
                                                        tmp_4 = tmp_2.slider(tmp_2, "\nThirdperson distance value", 30, tmp_3, 90)
                                                        tbl_98.slider = tmp_4.depend(tmp_4, tbl_98.checkbox, tbl_12.appearance)
                                                        tbl_7.new("thirdperson", tbl_98)
                                                        local cam_idealdist = cvar.cam_idealdist
                                                        tmp_2 = cam_idealdist
                                                        local int = tmp_2.get_int(tmp_2)
                                                        local v_524 = int
                                                        local function fn_138()
                                                            local cam_idealdist_2 = cvar.cam_idealdist
                                                            cam_idealdist_2.set_int(cam_idealdist_2, int)
                                                        end
                                                        local fn_139
                                                        fn_139 = function()
                                                            local cond_16 = tbl_98.checkbox.value and tbl_98.slider.value or int
                                                            v_524 = fn_9(v_524, cond_16, 12)
                                                            if cam_idealdist:get_float() == v_524 then
                                                                if not tbl_98.checkbox.value then
                                                                    fn_138()
                                                                    client.unset_event_callback("paint_ui", fn_139)
                                                                end
                                                            else
                                                                local v_4 = cam_idealdist
                                                                v_4.set_float(v_4, v_524)
                                                            end
                                                        end
                                                        tmp_2 = tbl_98.checkbox
                                                        tmp_2.set_callback(tmp_2, function()
                                                            client.set_event_callback("paint_ui", fn_139)
                                                        end)
                                                        client.set_event_callback("shutdown", fn_138)
                                                    end
                                                    do
                                                        local flag_13, flag_14, flag_15, flag_16, flag_17, flag_18
                                                        do
                                                            flag_13 = false
                                                            flag_14 = false
                                                            flag_15 = false
                                                            flag_16 = false
                                                            flag_17 = false
                                                            flag_18 = false
                                                        end
                                                        do
                                                            local tbl_99, tbl_100, tbl_101
                                                            tbl_99 = {}
                                                            tbl_100 = {}
                                                            tbl_101 = {}
                                                            tmp_2 = {
                                                                [1] = "Global",
                                                                [2] = "Stand",
                                                                [3] = "Run",
                                                                [4] = "Walk",
                                                                [5] = "Crouch",
                                                                [6] = "Creeping",
                                                                [7] = "Air",
                                                                [8] = "Air crouch",
                                                                [9] = "On use",
                                                            }
                                                            tmp_3 = {
                                                                [1] = "Stand",
                                                                [2] = "Run",
                                                                [3] = "Walk",
                                                                [4] = "Crouch",
                                                                [5] = "Creeping",
                                                                [6] = "Air",
                                                                [7] = "Air crouch",
                                                                [8] = "On peek",
                                                            }
                                                            tmp_4 = tbl_9.angles
                                                            tmp_5 = tmp_4.checkbox(tmp_4, "Allow on use")
                                                            tbl_99.allow_on_use = tmp_5.depend(tmp_5, tbl_12.angles)
                                                            tmp_4 = tbl_9.angles
                                                            tmp_5 = tmp_4.checkbox(tmp_4, "Avoid backstab")
                                                            tbl_99.avoid_backstab = tmp_5.depend(tmp_5, tbl_12.angles)
                                                            tmp_4 = tbl_9.angles
                                                            tmp_5 = tmp_4.checkbox(tmp_4, "Static Manual, Freestanding")
                                                            tbl_99.static_manual = tmp_5.depend(tmp_5, tbl_12.angles)
                                                            tbl_7.space(tbl_9.angles, tbl_12.angles)
                                                            tmp_4 = tbl_9.angles
                                                            tmp_5 = tmp_4.checkbox(tmp_4, "Disable defensive")
                                                            tbl_99.disable_defensive = tmp_5.depend(tmp_5, tbl_12.angles)
                                                            if cond_2 == tmp_1.BASE then
                                                                tbl_7.strict(tbl_99.disable_defensive)
                                                            end
                                                            tmp_4 = tbl_9.angles
                                                            tmp_5 = tmp_4.checkbox(tmp_4, "Fake duck on warmup")
                                                            tbl_99.fake_duck_on_warmup = tmp_5.depend(tmp_5, tbl_12.angles)
                                                            tmp_4 = tbl_99.fake_duck_on_warmup
                                                            tmp_4.set_enabled(tmp_4, false)
                                                            tmp_4 = tbl_9.angles
                                                            tmp_5 = tmp_4.label(tmp_4, "\011Disable defensive \renabled!")
                                                            tmp_5.depend(tmp_5, tbl_12.defensive, tbl_99.disable_defensive)
                                                            tmp_4 = tbl_9.angles
                                                            tmp_5 = tmp_4.button(tmp_4, "Disable")
                                                            tmp_4 = tmp_5.depend(tmp_5, tbl_12.defensive, tbl_99.disable_defensive)
                                                            tmp_4.set_callback(tmp_4, function()
                                                                tbl_4.click()
                                                                local disable_defensive = tbl_99.disable_defensive
                                                                disable_defensive.set(disable_defensive, false)
                                                            end)
                                                            tbl_7.space(tbl_9.angles, tbl_12.defensive, tbl_99.disable_defensive)
                                                            tbl_7.space(tbl_9.angles, tbl_12.angles)
                                                            tbl_99.fake_flick = {}
                                                            tmp_4 = tbl_99.fake_flick
                                                            tmp_5 = tbl_9.angles
                                                            tmp_6 = tmp_5.checkbox(tmp_5, "Fake flick", 0)
                                                            tmp_4.checkbox = tmp_6.depend(tmp_6, tbl_12.angles)
                                                            tmp_4 = tbl_99.fake_flick
                                                            tmp_5 = tbl_9.angles
                                                            tmp_6 = tmp_5.combobox(tmp_5, "\011\012<dot>  \rSide", {[1] = "Auto", [2] = "Left", [3] = "Right"})
                                                            tmp_4.side = tmp_6.depend(tmp_6, tbl_12.angles, tbl_99.fake_flick.checkbox)
                                                            tmp_4 = tbl_99.fake_flick
                                                            tmp_5 = tbl_9.angles
                                                            tmp_6 = tmp_5.combobox(tmp_5, "\011\012<dot>  \rDefault", {[1] = "Left", [2] = "Right"})
                                                            tmp_4.default_side = tmp_6.depend(tmp_6, tbl_12.angles, tbl_99.fake_flick.checkbox, {[1] = tbl_99.fake_flick.side, [2] = "Auto"})
                                                            tmp_4 = tbl_99.fake_flick
                                                            tmp_5 = tbl_9.angles
                                                            tmp_6 = tmp_5.slider(tmp_5, "\011\012<dot>  \rDuration", 1, 13, 1, true, "t", 1, {[1] = "Min", [13] = "Max"})
                                                            tmp_4.duration = tmp_6.depend(tmp_6, tbl_12.angles, tbl_99.fake_flick.checkbox)
                                                            if cond_2 == tmp_1.BASE then
                                                                tbl_7.strict(tbl_99.fake_flick.checkbox)
                                                            end
                                                            tbl_99.safe_head = {}
                                                            tmp_4 = tbl_99.safe_head
                                                            tmp_5 = tbl_9.angles
                                                            tmp_6 = tmp_5.checkbox(tmp_5, "Safe head")
                                                            tmp_4.checkbox = tmp_6.depend(tmp_6, tbl_12.angles)
                                                            tmp_4 = tbl_99.safe_head
                                                            tmp_5 = tbl_9.angles
                                                            tmp_6 = tmp_5.multiselect(tmp_5, "\011\012<dot>  \rStates", {[1] = "Air", [2] = "Stand", [3] = "Crouch"})
                                                            tmp_4.states = tmp_6.depend(tmp_6, tbl_12.angles, tbl_99.safe_head.checkbox)
                                                            tmp_4 = tbl_99.safe_head
                                                            tmp_5 = tbl_9.angles
                                                            tmp_6 = tmp_5.multiselect(tmp_5, "\011\012<dot>  \rAir options", {[1] = "Zeus", [2] = "Knife", [3] = "Other weapons too"})
                                                            tmp_4.air_options = tmp_6.depend(tmp_6, tbl_12.angles, tbl_99.safe_head.checkbox, {[1] = tbl_99.safe_head.states, [2] = "Air"})
                                                            tmp_4 = tbl_99.safe_head
                                                            tmp_5 = tbl_9.angles
                                                            tmp_6 = tmp_5.slider(tmp_5, "\011\012<dot>  \rHeight difference", 0, 100, 35, true, nil, 1, {[0] = "OFf"})
                                                            tmp_4.height_difference = tmp_6.depend(tmp_6, tbl_12.angles, tbl_99.safe_head.checkbox)
                                                            if cond_2 == tmp_1.BASE then
                                                                tbl_7.strict(tbl_99.safe_head.checkbox)
                                                            end
                                                            tbl_99.unsafe_yaw = {}
                                                            tmp_1 = tbl_99.unsafe_yaw
                                                            tmp_4 = tbl_9.angles
                                                            tmp_5 = tmp_4.checkbox(tmp_4, "Unsafe yaw")
                                                            tmp_1.checkbox = tmp_5.depend(tmp_5, tbl_12.angles)
                                                            tmp_1 = tbl_99.unsafe_yaw
                                                            tmp_4 = tbl_9.angles
                                                            tmp_5 = tmp_4.multiselect(tmp_4, "\011\012<dot>  \rEvents", {[1] = "Warmup", [2] = "No enemies"})
                                                            tmp_1.events = tmp_5.depend(tmp_5, tbl_12.angles, tbl_99.unsafe_yaw.checkbox)
                                                            tmp_1 = tbl_99.unsafe_yaw
                                                            tmp_4 = tbl_9.angles
                                                            tmp_5 = tmp_4.combobox(tmp_4, "\011\012<dot>  \rYaw", {[1] = "Spin", [2] = "Random"})
                                                            tmp_1.yaw = tmp_5.depend(tmp_5, tbl_12.angles, tbl_99.unsafe_yaw.checkbox, {
                                                                [1] = tbl_99.unsafe_yaw.events,
                                                                [2] = function(a_2)
                                                                    return #a_2:get() > 0
                                                                end,
                                                            })
                                                            tmp_1 = tbl_99.unsafe_yaw
                                                            tmp_4 = tbl_9.angles
                                                            tmp_5 = tmp_4.combobox(tmp_4, "\011\012<dot>  \rPitch", {[1] = "Zero", [2] = "Down"})
                                                            tmp_1.pitch = tmp_5.depend(tmp_5, tbl_12.angles, tbl_99.unsafe_yaw.checkbox, {
                                                                [1] = tbl_99.unsafe_yaw.events,
                                                                [2] = function(a_2)
                                                                    return #a_2:get() > 0
                                                                end,
                                                            })
                                                            tbl_7.space(tbl_9.angles, tbl_12.angles)
                                                            tmp_1 = tbl_9.angles
                                                            tmp_4 = tmp_1.hotkey(tmp_1, "Left", nil, 0)
                                                            tbl_99.manual_left = tmp_4.depend(tmp_4, tbl_12.angles)
                                                            tmp_1 = tbl_9.angles
                                                            tmp_4 = tmp_1.hotkey(tmp_1, "Right", nil, 0)
                                                            tbl_99.manual_right = tmp_4.depend(tmp_4, tbl_12.angles)
                                                            tmp_1 = tbl_9.angles
                                                            tmp_4 = tmp_1.hotkey(tmp_1, "Forward", nil, 0)
                                                            tbl_99.manual_forward = tmp_4.depend(tmp_4, tbl_12.angles)
                                                            tmp_1 = tbl_9.angles
                                                            tmp_4 = tmp_1.hotkey(tmp_1, "Backward", nil, 0)
                                                            tbl_99.manual_backward = tmp_4.depend(tmp_4, tbl_12.angles)
                                                            tmp_1 = tbl_99.manual_left
                                                            tmp_1.set(tmp_1, "Toggle")
                                                            tmp_1 = tbl_99.manual_right
                                                            tmp_1.set(tmp_1, "Toggle")
                                                            tmp_1 = tbl_99.manual_forward
                                                            tmp_1.set(tmp_1, "Toggle")
                                                            tmp_1 = tbl_99.manual_backward
                                                            tmp_1.set(tmp_1, "Toggle")
                                                            tbl_7.space(tbl_9.angles, tbl_12.angles)
                                                            tmp_1 = tbl_9.angles
                                                            tmp_4 = tmp_1.hotkey(tmp_1, "Edge yaw", nil, 0)
                                                            tbl_99.edge_yaw = tmp_4.depend(tmp_4, tbl_12.angles)
                                                            tmp_1 = tbl_9.angles
                                                            tmp_4 = tmp_1.hotkey(tmp_1, "Freestanding", nil, 0)
                                                            tbl_99.freestanding = tmp_4.depend(tmp_4, tbl_12.angles)
                                                            tbl_7.space(tbl_9.angles, tbl_12.angles)
                                                            tmp_1 = tbl_9.angles
                                                            tmp_4 = tmp_1.combobox(tmp_1, "View", {[1] = "At targets", [2] = "Local view"})
                                                            tbl_99.view = tmp_4.depend(tmp_4, tbl_12.angles)
                                                            tmp_1 = tbl_9.fakelag
                                                            tmp_4 = tmp_1.combobox(tmp_1, "State", tmp_2)
                                                            tbl_99.state = tmp_4.depend(tmp_4, tbl_12.builder)
                                                            tmp_1 = tbl_9.fakelag
                                                            tmp_4 = tmp_1.combobox(tmp_1, "State\ndefensive", tmp_3)
                                                            tbl_99.defensive_state = tmp_4.depend(tmp_4, tbl_12.defensive)
                                                            tbl_7.space(tbl_9.fakelag, tbl_12.builder_and_defensive)
                                                            tmp_1 = tbl_9.other
                                                            tmp_4 = tmp_1.button(tmp_1, "Copy")
                                                            tbl_99.export_state = tmp_4.depend(tmp_4, tbl_12.builder)
                                                            tmp_1 = tbl_9.other
                                                            tmp_4 = tmp_1.button(tmp_1, "Paste")
                                                            tbl_99.import_state = tmp_4.depend(tmp_4, tbl_12.builder)
                                                            tmp_1 = tbl_9.other
                                                            tmp_4 = tmp_1.button(tmp_1, "Reset")
                                                            tbl_99.reset_state = tmp_4.depend(tmp_4, tbl_12.builder)
                                                            tmp_1 = tbl_9.other
                                                            tmp_4 = tmp_1.button(tmp_1, "Copy")
                                                            tbl_99.defensive_export_state = tmp_4.depend(tmp_4, tbl_12.defensive)
                                                            tmp_1 = tbl_9.other
                                                            tmp_4 = tmp_1.button(tmp_1, "Paste")
                                                            tbl_99.defensive_import_state = tmp_4.depend(tmp_4, tbl_12.defensive)
                                                            tmp_1 = tbl_9.other
                                                            tmp_4 = tmp_1.button(tmp_1, "Reset")
                                                            tbl_99.defensive_reset_state = tmp_4.depend(tmp_4, tbl_12.defensive)
                                                            tmp_1 = tbl_9.other
                                                            tbl_99.message = tmp_1.label(tmp_1, "\n")
                                                            tmp_1 = tbl_99.message
                                                            tmp_1.set_visible(tmp_1, false)
                                                            tmp_1 = tbl_99.reset_state
                                                            tmp_1.set_callback(tmp_1, function()
                                                                local value = tbl_99.state.value
                                                                cond_3.traverse(tbl_100[value], function(a_2)
                                                                    pcall(a_2.reset, a_2)
                                                                    if a_2.type ~= "checkbox" then
                                                                        return
                                                                    end
                                                                    local v_4 = a_2
                                                                    v_4.set(v_4, false)
                                                                end)
                                                                tbl_4.click()
                                                                local message = tbl_99.message
                                                                message.set(message, "\011 " .. value .. " \rsuccessfully reset")
                                                                local message_2 = tbl_99.message
                                                                message_2.set_visible(message_2, true)
                                                                client.delay_call(2, function()
                                                                    local message_3 = tbl_99.message
                                                                    message_3.set_visible(message_3, false)
                                                                end)
                                                            end)
                                                            tmp_1 = tbl_99.export_state
                                                            tmp_1.set_callback(tmp_1, function()
                                                                local pcall_2, pcall_2_2 = pcall(function()
                                                                    local value = tbl_99.state.value
                                                                    local tbl_2 = {state = value, settings = tbl_17.package:save("antiaim", "states", value)}
                                                                    cond_11.set(("evalate[%s]>%s<"):format(value, cond_7.encode(json.stringify(tbl_2))))
                                                                    return value
                                                                end)
                                                                if pcall_2 then
                                                                    tbl_4.click()
                                                                    local message = tbl_99.message
                                                                    message.set(message, "\011 " .. pcall_2_2 .. " \rsuccessfully copied")
                                                                else
                                                                    tbl_4.click_error()
                                                                    local message_2 = tbl_99.message
                                                                    message_2.set(message_2, " Something went wrong...")
                                                                end
                                                                local message_3 = tbl_99.message
                                                                message_3.set_visible(message_3, true)
                                                                client.delay_call(2, function()
                                                                    local message_4 = tbl_99.message
                                                                    message_4.set_visible(message_4, false)
                                                                end)
                                                            end)
                                                            tmp_1 = tbl_99.import_state
                                                            tmp_1.set_callback(tmp_1, function()
                                                                local pcall_2, pcall_2_2, pcall_3 = pcall(function()
                                                                    local value = tbl_99.state.value
                                                                    local parse = json.parse(cond_7.decode(string.match(cond_11.get(), ">(.-)<")))
                                                                    if parse.settings.antiaim.states[parse.state].enable == nil then
                                                                        parse.settings.antiaim.states[parse.state].enable = true
                                                                    end
                                                                    local tbl_2 = {}
                                                                    local tbl_11 = {}
                                                                    local tbl_112 = {}
                                                                    tbl_112[value] = parse.settings.antiaim.states[parse.state]
                                                                    tbl_11.states = tbl_112
                                                                    tbl_2.antiaim = tbl_11
                                                                    local package = tbl_17.package
                                                                    package.load(package, tbl_2, "antiaim", "states", value)
                                                                    return parse.state, value
                                                                end)
                                                                if pcall_2 then
                                                                    tbl_4.click()
                                                                    local message = tbl_99.message
                                                                    message.set(message, "\011 " .. pcall_2_2 .. " \rimported to \011" .. pcall_3)
                                                                else
                                                                    tbl_4.click_error()
                                                                    local message_2 = tbl_99.message
                                                                    message_2.set(message_2, " Something went wrong...")
                                                                end
                                                                local message_3 = tbl_99.message
                                                                message_3.set_visible(message_3, true)
                                                                client.delay_call(2, function()
                                                                    local message_4 = tbl_99.message
                                                                    message_4.set_visible(message_4, false)
                                                                end)
                                                            end)
                                                            tmp_1 = tbl_99.defensive_reset_state
                                                            tmp_1.set_callback(tmp_1, function()
                                                                local value = tbl_99.defensive_state.value
                                                                cond_3.traverse(tbl_101[value], function(a_2)
                                                                    pcall(a_2.reset, a_2)
                                                                    if a_2.type ~= "checkbox" then
                                                                        return
                                                                    end
                                                                    local v_4 = a_2
                                                                    v_4.set(v_4, false)
                                                                end)
                                                                tbl_4.click()
                                                                local message = tbl_99.message
                                                                message.set(message, "\011 " .. value .. " \rsuccessfully reset")
                                                                local message_2 = tbl_99.message
                                                                message_2.set_visible(message_2, true)
                                                                client.delay_call(2, function()
                                                                    local message_3 = tbl_99.message
                                                                    message_3.set_visible(message_3, false)
                                                                end)
                                                            end)
                                                            tmp_1 = tbl_99.defensive_export_state
                                                            tmp_1.set_callback(tmp_1, function()
                                                                local pcall_2, pcall_2_2 = pcall(function()
                                                                    local value = tbl_99.defensive_state.value
                                                                    local tbl_2 = {state = value, settings = tbl_17.package:save("antiaim", "defensive_states", value)}
                                                                    cond_11.set(("evalate[%s]>%s<"):format(value, cond_7.encode(json.stringify(tbl_2))))
                                                                    return value
                                                                end)
                                                                if pcall_2 then
                                                                    tbl_4.click()
                                                                    local message = tbl_99.message
                                                                    message.set(message, "\011 " .. pcall_2_2 .. " \rsuccessfully copied")
                                                                else
                                                                    tbl_4.click_error()
                                                                    local message_2 = tbl_99.message
                                                                    message_2.set(message_2, " Something went wrong...")
                                                                end
                                                                local message_3 = tbl_99.message
                                                                message_3.set_visible(message_3, true)
                                                                client.delay_call(2, function()
                                                                    local message_4 = tbl_99.message
                                                                    message_4.set_visible(message_4, false)
                                                                end)
                                                            end)
                                                            tmp_1 = tbl_99.defensive_import_state
                                                            tmp_1.set_callback(tmp_1, function()
                                                                local pcall_2, pcall_2_2, pcall_3 = pcall(function()
                                                                    local value = tbl_99.defensive_state.value
                                                                    local parse = json.parse(cond_7.decode(string.match(cond_11.get(), ">(.-)<")))
                                                                    if parse.settings.antiaim.defensive_states[parse.state].enable == nil then
                                                                        parse.settings.antiaim.defensive_states[parse.state].enable = true
                                                                    end
                                                                    local tbl_2 = {}
                                                                    local tbl_11 = {}
                                                                    local tbl_112 = {}
                                                                    tbl_112[value] = parse.settings.antiaim.defensive_states[parse.state]
                                                                    tbl_11.defensive_states = tbl_112
                                                                    tbl_2.antiaim = tbl_11
                                                                    local package = tbl_17.package
                                                                    package.load(package, tbl_2, "antiaim", "defensive_states", value)
                                                                    return parse.state, value
                                                                end)
                                                                if pcall_2 then
                                                                    tbl_4.click()
                                                                    local message = tbl_99.message
                                                                    message.set(message, "\011 " .. pcall_2_2 .. " \rimported to \011" .. pcall_3)
                                                                else
                                                                    tbl_4.click_error()
                                                                    local message_2 = tbl_99.message
                                                                    message_2.set(message_2, " Something went wrong...")
                                                                end
                                                                local message_3 = tbl_99.message
                                                                message_3.set_visible(message_3, true)
                                                                client.delay_call(2, function()
                                                                    local message_4 = tbl_99.message
                                                                    message_4.set_visible(message_4, false)
                                                                end)
                                                            end)
                                                            tmp_1 = function(a_2)
                                                                local cond_16 = tbl_100[a_2] or {}
                                                                tbl_100[a_2] = cond_16
                                                                if a_2 ~= "Global" then
                                                                    local fakelag = tbl_9.fakelag
                                                                    tbl_100[a_2].enable = fakelag.checkbox(fakelag, "Enable\n" .. a_2)
                                                                end
                                                                local tbl_2 = {}
                                                                local fakelag_2 = tbl_9.fakelag
                                                                tbl_100[a_2]._offset_add_sides = fakelag_2.checkbox(fakelag_2, "Offset \012<hint>/ \rAdd sides\n" .. a_2)
                                                                local fakelag_3 = tbl_9.fakelag
                                                                tbl_100[a_2]._offset_add_random = fakelag_3.checkbox(fakelag_3, "Offset \012<hint>/ \rAdd random\n" .. a_2)
                                                                local v_4 = tbl_100[a_2]
                                                                local tbl_11 = {}
                                                                local angles = tbl_9.angles
                                                                tbl_11.offset = angles.slider(angles, "Offset\n" .. a_2, -180, 180, 0, true, "°")
                                                                local angles_2 = tbl_9.angles
                                                                tbl_11.add_left = angles_2.slider(angles_2, "\011\012<dot>  \rAdd left\nOffset" .. a_2, -180, 180, 0, true, "°")
                                                                local angles_3 = tbl_9.angles
                                                                tbl_11.add_right = angles_3.slider(angles_3, "\011\012<dot>  \rAdd right\nOffset" .. a_2, -180, 180, 0, true, "°")
                                                                local angles_4 = tbl_9.angles
                                                                tbl_11.add_random = angles_4.slider(angles_4, "\011\012<dot>  \rAdd random\nOffset" .. a_2, -180, 180, 0, true, "°")
                                                                v_4.offset = tbl_11
                                                                local angles_5 = tbl_9.angles
                                                                tbl_2[#tbl_2 + 1] = angles_5.label(angles_5, "\n")
                                                                local fakelag_4 = tbl_9.fakelag
                                                                tbl_100[a_2]._modifier_min_max = fakelag_4.checkbox(fakelag_4, "Modifier \012<hint>/ \rMin - Max\n" .. a_2)
                                                                local fakelag_5 = tbl_9.fakelag
                                                                tbl_100[a_2]._modifier_custom_ways = fakelag_5.checkbox(fakelag_5, "Modifier \012<hint>/ \rCustom ways\n" .. a_2)
                                                                local fakelag_6 = tbl_9.fakelag
                                                                tbl_100[a_2]._modifier_apply_delay = fakelag_6.checkbox(fakelag_6, "Modifier \012<hint>/ \rApply delay\n" .. a_2)
                                                                local v_19 = tbl_100[a_2]
                                                                local tbl_112 = {}
                                                                local angles_6 = tbl_9.angles
                                                                tbl_112.modifier = angles_6.combobox(angles_6, "Modifier\n" .. a_2, {
                                                                    [1] = "None",
                                                                    [2] = "Center",
                                                                    [3] = "Offset",
                                                                    [4] = "Random",
                                                                    [5] = "Ways",
                                                                    [6] = "Spin",
                                                                    [7] = "Sway",
                                                                })
                                                                local angles_7 = tbl_9.angles
                                                                tbl_112.ways_count = angles_7.slider(angles_7, "\011\012<dot>  \rWays\nModifier" .. a_2, 3, 7, 3)
                                                                local angles_8 = tbl_9.angles
                                                                tbl_112.speed = angles_8.slider(angles_8, "\011\012<dot>  \rSpeed\nModifier" .. a_2, 1, 100, 50, true, "%")
                                                                local angles_9 = tbl_9.angles
                                                                tbl_112.degree = angles_9.slider(angles_9, "\011\012<dot>  \rDegree\nModifier" .. a_2, -180, 180, 0, true, "°")
                                                                local angles_10 = tbl_9.angles
                                                                tbl_112.degree_min = angles_10.slider(angles_10, "\011\012<dot>  \rMin\nModifier" .. a_2, -180, 180, 0, true, "°")
                                                                local angles_11 = tbl_9.angles
                                                                tbl_112.degree_max = angles_11.slider(angles_11, "\011\012<dot>  \rMax\nModifier" .. a_2, -180, 180, 0, true, "°")
                                                                tbl_112.ways = {}
                                                                v_19.modifier = tbl_112
                                                                for i_4 = 1, 7 do
                                                                    local angles_12 = tbl_9.angles
                                                                    tbl_100[a_2].modifier.ways[i_4] = angles_12.slider(angles_12, "\011\012<dot>  \rWay " .. i_4 .. "\nModifier" .. a_2, -180, 180, 0, true, "°")
                                                                end
                                                                local angles_13 = tbl_9.angles
                                                                tbl_2[#tbl_2 + 1] = angles_13.label(angles_13, "\n")
                                                                local fakelag_7 = tbl_9.fakelag
                                                                tbl_100[a_2]._desync_freeze = fakelag_7.checkbox(fakelag_7, "Desync \012<hint>/ \rFreeze\n" .. a_2)
                                                                local v_193 = tbl_100[a_2]
                                                                local tbl_113 = {}
                                                                local angles_14 = tbl_9.angles
                                                                tbl_113.desync = angles_14.combobox(angles_14, "Desync\n" .. a_2, {[1] = "Off", [2] = "Jitter", [3] = "Static", [4] = "Inverted"})
                                                                local angles_15 = tbl_9.angles
                                                                tbl_113.state = angles_15.combobox(angles_15, "\011\012<dot>  \rState\nDesync" .. a_2, {[1] = "Always on", [2] = "Random", [3] = "Delay"})
                                                                local angles_16 = tbl_9.angles
                                                                tbl_113.delay = angles_16.slider(angles_16, "\011\012<dot>  \rDelay\nDesync" .. a_2, 1, 20, 6, true, "t")
                                                                local angles_17 = tbl_9.angles
                                                                tbl_113.chance = angles_17.slider(angles_17, "\011\012<dot>  \rFreeze chance\nDesync" .. a_2, 0, 100, 50, true, "%")
                                                                local angles_18 = tbl_9.angles
                                                                tbl_113.duration = angles_18.slider(angles_18, "\011\012<dot>  \rFreeze duration\nDesync" .. a_2, 1, 80, 10, true, "t")
                                                                v_193.desync = tbl_113
                                                                local angles_19 = tbl_9.angles
                                                                tbl_2[#tbl_2 + 1] = angles_19.label(angles_19, "\n")
                                                                local fakelag_8 = tbl_9.fakelag
                                                                tbl_100[a_2]._delay_min_max = fakelag_8.checkbox(fakelag_8, "Delay \012<hint>/ \rMin - Max\n" .. a_2)
                                                                local v_194 = tbl_100[a_2]
                                                                local tbl_114 = {}
                                                                local angles_20 = tbl_9.angles
                                                                tbl_114.delay = angles_20.combobox(angles_20, "Delay\n" .. a_2, {[1] = "Off", [2] = "Static", [3] = "Staged", [4] = "By sides", [5] = "Random"})
                                                                local angles_21 = tbl_9.angles
                                                                tbl_114.stages_count = angles_21.slider(angles_21, "\011\012<dot>  \rStages\nDelay" .. a_2, 2, 7, 3, true, "x")
                                                                tbl_114.stages = {}
                                                                local angles_22 = tbl_9.angles
                                                                tbl_114.static = angles_22.slider(angles_22, "\011\012<dot>  \rStatic\nDelay" .. a_2, 1, 16, 2, true, "t")
                                                                local angles_23 = tbl_9.angles
                                                                tbl_114.min = angles_23.slider(angles_23, "\011\012<dot>  \rMin\nDelay" .. a_2, 1, 16, 2, true, "t")
                                                                local angles_24 = tbl_9.angles
                                                                tbl_114.max = angles_24.slider(angles_24, "\011\012<dot>  \rMax\nDelay" .. a_2, 1, 16, 2, true, "t")
                                                                local angles_25 = tbl_9.angles
                                                                tbl_114.left = angles_25.slider(angles_25, "\011\012<dot>  \rLeft\nDelay" .. a_2, 1, 16, 2, true, "t")
                                                                local angles_26 = tbl_9.angles
                                                                tbl_114.right = angles_26.slider(angles_26, "\011\012<dot>  \rRight\nDelay" .. a_2, 1, 16, 2, true, "t")
                                                                local angles_27 = tbl_9.angles
                                                                tbl_114.left_min = angles_27.slider(angles_27, "\011\012<dot>  \rLeft min\nDelay" .. a_2, 1, 16, 2, true, "t")
                                                                local angles_28 = tbl_9.angles
                                                                tbl_114.left_max = angles_28.slider(angles_28, "\011\012<dot>  \rLeft max\nDelay" .. a_2, 1, 16, 2, true, "t")
                                                                local angles_29 = tbl_9.angles
                                                                tbl_114.right_min = angles_29.slider(angles_29, "\011\012<dot>  \rRight min\nDelay" .. a_2, 1, 16, 2, true, "t")
                                                                local angles_30 = tbl_9.angles
                                                                tbl_114.right_max = angles_30.slider(angles_30, "\011\012<dot>  \rRight max\nDelay" .. a_2, 1, 16, 2, true, "t")
                                                                v_194.delay = tbl_114
                                                                for i_5 = 1, 7 do
                                                                    local angles_31 = tbl_9.angles
                                                                    tbl_100[a_2].delay.stages[i_5] = angles_31.slider(angles_31, "\011\012<dot>  \rStage " .. i_5 .. "\nDelay" .. a_2, 1, 16, 2, 1, "t")
                                                                end
                                                                local angles_32 = tbl_9.angles
                                                                tbl_2[#tbl_2 + 1] = angles_32.label(angles_32, "\n")
                                                                local angles_33 = tbl_9.angles
                                                                tbl_100[a_2].force_disable = angles_33.multiselect(angles_33, "Force disable\n" .. a_2, {[1] = "Manual", [2] = "Freestand"})
                                                                local tbl_115 = {}
                                                                local builder = tbl_12.builder
                                                                tbl_115[1] = {[1] = tbl_99.state, [2] = a_2}
                                                                tbl_115[2] = builder
                                                                if a_2 ~= "Global" then
                                                                    local enable = tbl_100[a_2].enable
                                                                    enable.depend(enable, unpack(tbl_115))
                                                                end
                                                                tbl_115[#tbl_115 + 1] = tbl_100[a_2].enable
                                                                for i_6 = 1, #tbl_2 do
                                                                    local v_630 = tbl_2[i_6]
                                                                    v_630.depend(v_630, unpack(tbl_115))
                                                                end
                                                                local offset_add_sides = tbl_100[a_2]._offset_add_sides
                                                                offset_add_sides.depend(offset_add_sides, unpack(tbl_115))
                                                                local offset_add_random = tbl_100[a_2]._offset_add_random
                                                                offset_add_random.depend(offset_add_random, unpack(tbl_115))
                                                                local offset = tbl_100[a_2].offset.offset
                                                                offset.depend(offset, unpack(tbl_115))
                                                                local add_left = tbl_100[a_2].offset.add_left
                                                                add_left.depend(add_left, tbl_100[a_2]._offset_add_sides, unpack(tbl_115))
                                                                local add_right = tbl_100[a_2].offset.add_right
                                                                add_right.depend(add_right, tbl_100[a_2]._offset_add_sides, unpack(tbl_115))
                                                                local add_random = tbl_100[a_2].offset.add_random
                                                                add_random.depend(add_random, tbl_100[a_2]._offset_add_random, unpack(tbl_115))
                                                                local function fn_162()
                                                                    return function()
                                                                        local value = tbl_100[a_2].modifier.modifier.value
                                                                        local cond_17 = tbl_100[a_2]._modifier_custom_ways.value and value == "Ways"
                                                                        local val_26 = not cond_17
                                                                        if not val_26 then
                                                                            return val_26
                                                                        end
                                                                        val_26 = value ~= "None"
                                                                        return val_26
                                                                    end
                                                                end
                                                                local function fn_163(a_3)
                                                                    return function()
                                                                        local value = tbl_100[a_2].modifier.modifier.value
                                                                        if value ~= "None" then
                                                                            if value ~= "Static" then
                                                                                if value == "Ways" and tbl_100[a_2]._modifier_custom_ways.value then
                                                                                    return false
                                                                                end
                                                                                if a_3 then
                                                                                    return tbl_100[a_2]._modifier_min_max.value
                                                                                end
                                                                                return not tbl_100[a_2]._modifier_min_max.value
                                                                            end
                                                                            return not a_3
                                                                        end
                                                                        return false
                                                                    end
                                                                end
                                                                local modifier_min_max = tbl_100[a_2]._modifier_min_max
                                                                modifier_min_max.depend(modifier_min_max, {tbl_100[a_2].modifier.modifier, fn_162()}, {tbl_100[a_2]._modifier_custom_ways, fn_162()}, unpack(tbl_115))
                                                                local modifier_custom_ways = tbl_100[a_2]._modifier_custom_ways
                                                                modifier_custom_ways.depend(modifier_custom_ways, {[1] = tbl_100[a_2].modifier.modifier, [2] = "Ways"}, unpack(tbl_115))
                                                                local modifier_apply_delay = tbl_100[a_2]._modifier_apply_delay
                                                                modifier_apply_delay.depend(modifier_apply_delay, {[1] = tbl_100[a_2].modifier.modifier, [2] = "Center", [3] = "Offset"}, unpack(tbl_115))
                                                                local modifier = tbl_100[a_2].modifier.modifier
                                                                modifier.depend(modifier, unpack(tbl_115))
                                                                local degree = tbl_100[a_2].modifier.degree
                                                                degree.depend(degree, {tbl_100[a_2].modifier.modifier, fn_163()}, {tbl_100[a_2]._modifier_min_max, fn_163()}, {tbl_100[a_2]._modifier_custom_ways, fn_163()}, unpack(tbl_115))
                                                                local degree_min = tbl_100[a_2].modifier.degree_min
                                                                degree_min.depend(degree_min, {tbl_100[a_2].modifier.modifier, fn_163(true)}, {tbl_100[a_2]._modifier_min_max, fn_163(true)}, {tbl_100[a_2]._modifier_custom_ways, fn_163(true)}, unpack(tbl_115))
                                                                local degree_max = tbl_100[a_2].modifier.degree_max
                                                                degree_max.depend(degree_max, {tbl_100[a_2].modifier.modifier, fn_163(true)}, {tbl_100[a_2]._modifier_min_max, fn_163(true)}, {tbl_100[a_2]._modifier_custom_ways, fn_163(true)}, unpack(tbl_115))
                                                                local speed = tbl_100[a_2].modifier.speed
                                                                speed.depend(speed, {[1] = tbl_100[a_2].modifier.modifier, [2] = "Spin", [3] = "Sway"}, unpack(tbl_115))
                                                                local ways_count = tbl_100[a_2].modifier.ways_count
                                                                ways_count.depend(ways_count, {[1] = tbl_100[a_2].modifier.modifier, [2] = "Ways"}, unpack(tbl_115))
                                                                for k_2, v_631 in pairs(tbl_100[a_2].modifier.ways) do
                                                                    local v_632 = v_631
                                                                    v_632.depend(v_632, {
                                                                        [1] = tbl_100[a_2].modifier.ways_count,
                                                                        [2] = function(a_3)
                                                                            return k_2 <= a_3.value
                                                                        end,
                                                                    }, {[1] = tbl_100[a_2].modifier.modifier, [2] = "Ways"}, tbl_100[a_2]._modifier_custom_ways, unpack(tbl_115))
                                                                end
                                                                local desync_freeze = tbl_100[a_2]._desync_freeze
                                                                desync_freeze.depend(desync_freeze, {[1] = tbl_100[a_2].desync.desync, [2] = "Jitter"}, unpack(tbl_115))
                                                                local desync = tbl_100[a_2].desync.desync
                                                                desync.depend(desync, unpack(tbl_115))
                                                                local state = tbl_100[a_2].desync.state
                                                                state.depend(state, {[1] = tbl_100[a_2].desync.desync, [2] = "Off", [3] = true}, unpack(tbl_115))
                                                                local delay = tbl_100[a_2].desync.delay
                                                                delay.depend(delay, {[1] = tbl_100[a_2].desync.desync, [2] = "Off", [3] = true}, {[1] = tbl_100[a_2].desync.state, [2] = "Delay"}, unpack(tbl_115))
                                                                local chance = tbl_100[a_2].desync.chance
                                                                chance.depend(chance, {[1] = tbl_100[a_2].desync.desync, [2] = "Jitter"}, tbl_100[a_2]._desync_freeze, unpack(tbl_115))
                                                                local duration = tbl_100[a_2].desync.duration
                                                                duration.depend(duration, {[1] = tbl_100[a_2].desync.desync, [2] = "Jitter"}, tbl_100[a_2]._desync_freeze, unpack(tbl_115))
                                                                local delay_min_max = tbl_100[a_2]._delay_min_max
                                                                delay_min_max.depend(delay_min_max, {[1] = tbl_100[a_2].delay.delay, [2] = "By sides"}, unpack(tbl_115))
                                                                local delay_2 = tbl_100[a_2].delay.delay
                                                                delay_2.depend(delay_2, unpack(tbl_115))
                                                                local stages_count = tbl_100[a_2].delay.stages_count
                                                                stages_count.depend(stages_count, {[1] = tbl_100[a_2].delay.delay, [2] = "Staged"}, unpack(tbl_115))
                                                                for k_3, v_633 in pairs(tbl_100[a_2].delay.stages) do
                                                                    local v_634 = v_633
                                                                    v_634.depend(v_634, {
                                                                        [1] = tbl_100[a_2].delay.stages_count,
                                                                        [2] = function(a_3)
                                                                            return k_3 <= a_3.value
                                                                        end,
                                                                    }, {[1] = tbl_100[a_2].delay.delay, [2] = "Staged"}, unpack(tbl_115))
                                                                end
                                                                local static = tbl_100[a_2].delay.static
                                                                static.depend(static, {[1] = tbl_100[a_2].delay.delay, [2] = "Static"}, unpack(tbl_115))
                                                                local min = tbl_100[a_2].delay.min
                                                                min.depend(min, {[1] = tbl_100[a_2].delay.delay, [2] = "Random"}, unpack(tbl_115))
                                                                local max = tbl_100[a_2].delay.max
                                                                max.depend(max, {[1] = tbl_100[a_2].delay.delay, [2] = "Random"}, unpack(tbl_115))
                                                                local left = tbl_100[a_2].delay.left
                                                                left.depend(left, {[1] = tbl_100[a_2].delay.delay, [2] = "By sides"}, {[1] = tbl_100[a_2]._delay_min_max, [2] = false}, unpack(tbl_115))
                                                                local right = tbl_100[a_2].delay.right
                                                                right.depend(right, {[1] = tbl_100[a_2].delay.delay, [2] = "By sides"}, {[1] = tbl_100[a_2]._delay_min_max, [2] = false}, unpack(tbl_115))
                                                                local left_min = tbl_100[a_2].delay.left_min
                                                                left_min.depend(left_min, {[1] = tbl_100[a_2].delay.delay, [2] = "By sides"}, tbl_100[a_2]._delay_min_max, unpack(tbl_115))
                                                                local left_max = tbl_100[a_2].delay.left_max
                                                                left_max.depend(left_max, {[1] = tbl_100[a_2].delay.delay, [2] = "By sides"}, tbl_100[a_2]._delay_min_max, unpack(tbl_115))
                                                                local right_min = tbl_100[a_2].delay.right_min
                                                                right_min.depend(right_min, {[1] = tbl_100[a_2].delay.delay, [2] = "By sides"}, tbl_100[a_2]._delay_min_max, unpack(tbl_115))
                                                                local right_max = tbl_100[a_2].delay.right_max
                                                                right_max.depend(right_max, {[1] = tbl_100[a_2].delay.delay, [2] = "By sides"}, tbl_100[a_2]._delay_min_max, unpack(tbl_115))
                                                                local force_disable = tbl_100[a_2].force_disable
                                                                force_disable.depend(force_disable, unpack(tbl_115))
                                                            end
                                                            for __2, v_623 in ipairs(tmp_2) do
                                                                tmp_1(v_623)
                                                            end
                                                            tmp_1 = function(a_2)
                                                                local cond_16 = tbl_101[a_2] or {}
                                                                tbl_101[a_2] = cond_16
                                                                local fakelag = tbl_9.fakelag
                                                                tbl_101[a_2].enable = fakelag.checkbox(fakelag, "Enable\ndefensive" .. a_2)
                                                                local fakelag_2 = tbl_9.fakelag
                                                                tbl_101[a_2].exploits = fakelag_2.multiselect(fakelag_2, "\nforce break lc exploits defensive" .. a_2, {[1] = "Double tap", [2] = "Hide shots"})
                                                                local tbl_2 = {}
                                                                local function fn_162(a_3)
                                                                    local cond_17 = a_3 == 1 and "Off"
                                                                    if cond_17 then
                                                                        return cond_17
                                                                    end
                                                                    cond_17 = a_3 .. "t"
                                                                    return cond_17
                                                                end
                                                                local v_4 = tbl_101[a_2]
                                                                local tbl_11 = {}
                                                                local fakelag_3 = tbl_9.fakelag
                                                                tbl_11.min_max = fakelag_3.checkbox(fakelag_3, "Yaw \012<hint>/ \rMin - Max\n" .. a_2)
                                                                local angles = tbl_9.angles
                                                                tbl_11.yaw = angles.combobox(angles, "Yaw\n" .. a_2, {
                                                                    [1] = "None",
                                                                    [2] = "Swap",
                                                                    [3] = "Static",
                                                                    [4] = "Switch",
                                                                    [5] = "Random",
                                                                    [6] = "Ways",
                                                                    [7] = "Spin",
                                                                    [8] = "Sway",
                                                                    [9] = "Peek direction",
                                                                })
                                                                local angles_2 = tbl_9.angles
                                                                tbl_11.ways_count = angles_2.slider(angles_2, "\011\012<dot>  \rWays\nYaw" .. a_2, 3, 7, 3)
                                                                local angles_3 = tbl_9.angles
                                                                tbl_11.speed = angles_3.slider(angles_3, "\011\012<dot>  \rSpeed\nYaw" .. a_2, 1, 200, 100, true, "s", 0.01)
                                                                local angles_4 = tbl_9.angles
                                                                tbl_11.delay = angles_4.slider(angles_4, "\011\012<dot>  \rDelay\nYaw" .. a_2, 1, 20, 0, true, nil, 1, fn_162)
                                                                local angles_5 = tbl_9.angles
                                                                tbl_11.degree = angles_5.slider(angles_5, "\011\012<dot>  \rDegree\nYaw" .. a_2, -180, 180, 0, true, "°")
                                                                local angles_6 = tbl_9.angles
                                                                tbl_11.degree_min = angles_6.slider(angles_6, "\011\012<dot>  \rMin\nYaw" .. a_2, -180, 180, 0, true, "°")
                                                                local angles_7 = tbl_9.angles
                                                                tbl_11.degree_max = angles_7.slider(angles_7, "\011\012<dot>  \rMax\nYaw" .. a_2, -180, 180, 0, true, "°")
                                                                v_4.yaw = tbl_11
                                                                local angles_8 = tbl_9.angles
                                                                tbl_2[#tbl_2 + 1] = angles_8.label(angles_8, "\n")
                                                                local v_19 = tbl_101[a_2]
                                                                local tbl_112 = {}
                                                                local fakelag_4 = tbl_9.fakelag
                                                                tbl_112.min_max = fakelag_4.checkbox(fakelag_4, "Modifier \012<hint>/ \rMin - Max\n" .. a_2)
                                                                local fakelag_5 = tbl_9.fakelag
                                                                tbl_112.custom_ways = fakelag_5.checkbox(fakelag_5, "Modifier \012<hint>/ \rCustom ways\n" .. a_2)
                                                                local angles_9 = tbl_9.angles
                                                                tbl_112.modifier = angles_9.combobox(angles_9, "Modifier\n" .. a_2, {
                                                                    [1] = "None",
                                                                    [2] = "Swap",
                                                                    [3] = "Static",
                                                                    [4] = "Switch",
                                                                    [5] = "Random",
                                                                    [6] = "Ways",
                                                                    [7] = "Spin",
                                                                    [8] = "Sway",
                                                                    [9] = "Peek direction",
                                                                })
                                                                local angles_10 = tbl_9.angles
                                                                tbl_112.ways_count = angles_10.slider(angles_10, "\011\012<dot>  \rWays\nModifier" .. a_2, 3, 7, 3)
                                                                local angles_11 = tbl_9.angles
                                                                tbl_112.speed = angles_11.slider(angles_11, "\011\012<dot>  \rSpeed\nModifier" .. a_2, 1, 200, 100, true, "s", 0.01)
                                                                local angles_12 = tbl_9.angles
                                                                tbl_112.delay = angles_12.slider(angles_12, "\011\012<dot>  \rDelay\nModifier" .. a_2, 1, 20, 0, true, nil, 1, fn_162)
                                                                local angles_13 = tbl_9.angles
                                                                tbl_112.degree = angles_13.slider(angles_13, "\011\012<dot>  \rDegree\nModifier" .. a_2, -180, 180, 0, true, "°")
                                                                local angles_14 = tbl_9.angles
                                                                tbl_112.degree_min = angles_14.slider(angles_14, "\011\012<dot>  \rMin\nModifier" .. a_2, -180, 180, 0, true, "°")
                                                                local angles_15 = tbl_9.angles
                                                                tbl_112.degree_max = angles_15.slider(angles_15, "\011\012<dot>  \rMax\nModifier" .. a_2, -180, 180, 0, true, "°")
                                                                tbl_112.ways = {}
                                                                v_19.modifier = tbl_112
                                                                for i_4 = 1, 7 do
                                                                    local angles_16 = tbl_9.angles
                                                                    tbl_101[a_2].modifier.ways[i_4] = angles_16.slider(angles_16, "\011\012<dot>  \rWay " .. i_4 .. "\nModifier" .. a_2, -180, 180, 0, true, "°")
                                                                end
                                                                local angles_17 = tbl_9.angles
                                                                tbl_2[#tbl_2 + 1] = angles_17.label(angles_17, "\n")
                                                                local function fn_163(a_3)
                                                                    if a_3 ~= -89 then
                                                                        if a_3 ~= 89 then
                                                                            if a_3 ~= 0 then
                                                                                return a_3 .. "°"
                                                                            end
                                                                            return "Zero"
                                                                        end
                                                                        return "Down"
                                                                    end
                                                                    return "Up"
                                                                end
                                                                local v_193 = tbl_101[a_2]
                                                                local tbl_113 = {}
                                                                local fakelag_6 = tbl_9.fakelag
                                                                tbl_113.min_max = fakelag_6.checkbox(fakelag_6, "Pitch \012<hint>/ \rMin - Max\n" .. a_2)
                                                                local fakelag_7 = tbl_9.fakelag
                                                                tbl_113.custom_ways = fakelag_7.checkbox(fakelag_7, "Pitch \012<hint>/ \rCustom ways\n" .. a_2)
                                                                local angles_18 = tbl_9.angles
                                                                tbl_113.pitch = angles_18.combobox(angles_18, "Pitch\n" .. a_2, {
                                                                    [1] = "None",
                                                                    [2] = "Static",
                                                                    [3] = "Swap",
                                                                    [4] = "Switch",
                                                                    [5] = "Random",
                                                                    [6] = "Ways",
                                                                    [7] = "Spin",
                                                                    [8] = "Sway",
                                                                })
                                                                local angles_19 = tbl_9.angles
                                                                tbl_113.ways_count = angles_19.slider(angles_19, "\011\012<dot>  \rWays\nPitch" .. a_2, 3, 7, 3)
                                                                local angles_20 = tbl_9.angles
                                                                tbl_113.speed = angles_20.slider(angles_20, "\011\012<dot>  \rSpeed\nPitch" .. a_2, 1, 200, 100, true, "s", 0.01)
                                                                local angles_21 = tbl_9.angles
                                                                tbl_113.delay = angles_21.slider(angles_21, "\011\012<dot>  \rDelay\nPitch" .. a_2, 1, 20, 0, true, nil, 1, fn_162)
                                                                local angles_22 = tbl_9.angles
                                                                tbl_113.degree = angles_22.slider(angles_22, "\011\012<dot>  \rDegree\nPitch" .. a_2, -89, 89, 0, true, "°", 1, fn_163)
                                                                local angles_23 = tbl_9.angles
                                                                tbl_113.degree_min = angles_23.slider(angles_23, "\011\012<dot>  \rMin\nPitch" .. a_2, -89, 89, 0, true, "°", 1, fn_163)
                                                                local angles_24 = tbl_9.angles
                                                                tbl_113.degree_max = angles_24.slider(angles_24, "\011\012<dot>  \rMax\nPitch" .. a_2, -89, 89, 0, true, "°", 1, fn_163)
                                                                tbl_113.ways = {}
                                                                v_193.pitch = tbl_113
                                                                for i_5 = 1, 7 do
                                                                    local angles_25 = tbl_9.angles
                                                                    tbl_101[a_2].pitch.ways[i_5] = angles_25.slider(angles_25, "\011\012<dot>  \rWay " .. i_5 .. "\nPitch" .. a_2, -89, 89, 0, true, "°", 1, fn_163)
                                                                end
                                                                local angles_26 = tbl_9.angles
                                                                tbl_2[#tbl_2 + 1] = angles_26.label(angles_26, "\n")
                                                                local function fn_164(a_3)
                                                                    if a_3 ~= 13 then
                                                                        if a_3 ~= 1 then
                                                                            return a_3 .. "t"
                                                                        end
                                                                        return "Min"
                                                                    end
                                                                    return "Max"
                                                                end
                                                                local v_194 = tbl_101[a_2]
                                                                local tbl_114 = {}
                                                                local angles_27 = tbl_9.angles
                                                                tbl_114.duration = angles_27.combobox(angles_27, "Duration\n" .. a_2, {[1] = "Off", [2] = "Static", [3] = "Staged", [4] = "Random"})
                                                                local angles_28 = tbl_9.angles
                                                                tbl_114.stages_count = angles_28.slider(angles_28, "\011\012<dot>  \rStages\nDuration" .. a_2, 2, 7, 3, true, "x")
                                                                tbl_114.stages = {}
                                                                local angles_29 = tbl_9.angles
                                                                tbl_114.static = angles_29.slider(angles_29, "\011\012<dot>  \rStatic\nDuration" .. a_2, 1, 13, 1, true, "t", 1, fn_164)
                                                                local angles_30 = tbl_9.angles
                                                                tbl_114.min = angles_30.slider(angles_30, "\011\012<dot>  \rMin\nDuration" .. a_2, 1, 13, 1, true, "t", 1, fn_164)
                                                                local angles_31 = tbl_9.angles
                                                                tbl_114.max = angles_31.slider(angles_31, "\011\012<dot>  \rMax\nDuration" .. a_2, 1, 13, 1, true, "t", 1, fn_164)
                                                                v_194.duration = tbl_114
                                                                for i_6 = 1, 7 do
                                                                    local angles_32 = tbl_9.angles
                                                                    tbl_101[a_2].duration.stages[i_6] = angles_32.slider(angles_32, "\011\012<dot>  \rStage " .. i_6 .. "\nDuration" .. a_2, 1, 13, 1, true, "t", 1, fn_164)
                                                                end
                                                                local angles_33 = tbl_9.angles
                                                                tbl_2[#tbl_2 + 1] = angles_33.label(angles_33, "\n")
                                                                local angles_34 = tbl_9.angles
                                                                tbl_101[a_2].custom_tickbase = angles_34.slider(angles_34, "Custom tickbase", 0, 22, 0, true, "t", 1, {[0] = "Off"})
                                                                local tbl_115 = {}
                                                                local defensive = tbl_12.defensive
                                                                tbl_115[1] = {[1] = tbl_99.defensive_state, [2] = a_2}
                                                                tbl_115[2] = defensive
                                                                local enable = tbl_101[a_2].enable
                                                                enable.depend(enable, unpack(tbl_115))
                                                                tbl_115[#tbl_115 + 1] = tbl_101[a_2].enable
                                                                for i_7 = 1, #tbl_2 do
                                                                    local v_630 = tbl_2[i_7]
                                                                    v_630.depend(v_630, unpack(tbl_115))
                                                                end
                                                                local exploits = tbl_101[a_2].exploits
                                                                exploits.depend(exploits, unpack(tbl_115))
                                                                local function fn_165(a_3)
                                                                    local v_637 = tbl_101[a_2][a_3]
                                                                    return function()
                                                                        local value = v_637[a_3].value
                                                                        local cond_17 = v_637.custom_ways and v_637.custom_ways.value and value == "Ways"
                                                                        local cond_18 = not cond_17 and value ~= "None" and value ~= "Static"
                                                                        if not cond_18 then
                                                                            return cond_18
                                                                        end
                                                                        cond_18 = value ~= "Peek direction"
                                                                        return cond_18
                                                                    end
                                                                end
                                                                local function fn_166(a_3, b)
                                                                    local v_637 = tbl_101[a_2][a_3]
                                                                    return function()
                                                                        local value = v_637[a_3].value
                                                                        if value ~= "None" and value ~= "Peek direction" then
                                                                            if value ~= "Static" then
                                                                                if value == "Ways" and v_637.custom_ways and v_637.custom_ways.value then
                                                                                    return false
                                                                                end
                                                                                if b then
                                                                                    return v_637.min_max.value
                                                                                end
                                                                                return not v_637.min_max.value
                                                                            end
                                                                            return b == nil
                                                                        end
                                                                        return false
                                                                    end
                                                                end
                                                                local min_max = tbl_101[a_2].yaw.min_max
                                                                min_max.depend(min_max, {tbl_101[a_2].yaw.yaw, fn_165("yaw")}, unpack(tbl_115))
                                                                local yaw = tbl_101[a_2].yaw.yaw
                                                                yaw.depend(yaw, unpack(tbl_115))
                                                                local degree = tbl_101[a_2].yaw.degree
                                                                degree.depend(degree, {tbl_101[a_2].yaw.yaw, fn_166("yaw")}, {tbl_101[a_2].yaw.min_max, fn_166("yaw")}, unpack(tbl_115))
                                                                local degree_min = tbl_101[a_2].yaw.degree_min
                                                                degree_min.depend(degree_min, {tbl_101[a_2].yaw.yaw, fn_166("yaw", true)}, {tbl_101[a_2].yaw.min_max, fn_166("yaw", true)}, unpack(tbl_115))
                                                                local degree_max = tbl_101[a_2].yaw.degree_max
                                                                degree_max.depend(degree_max, {tbl_101[a_2].yaw.yaw, fn_166("yaw", true)}, {tbl_101[a_2].yaw.min_max, fn_166("yaw", true)}, unpack(tbl_115))
                                                                local speed = tbl_101[a_2].yaw.speed
                                                                speed.depend(speed, {[1] = tbl_101[a_2].yaw.yaw, [2] = "Spin", [3] = "Sway"}, unpack(tbl_115))
                                                                local delay = tbl_101[a_2].yaw.delay
                                                                delay.depend(delay, {[1] = tbl_101[a_2].yaw.yaw, [2] = "Switch"}, unpack(tbl_115))
                                                                local ways_count = tbl_101[a_2].yaw.ways_count
                                                                ways_count.depend(ways_count, {[1] = tbl_101[a_2].yaw.yaw, [2] = "Ways"}, unpack(tbl_115))
                                                                local min_max_2 = tbl_101[a_2].modifier.min_max
                                                                min_max_2.depend(min_max_2, {tbl_101[a_2].modifier.modifier, fn_165("modifier")}, {tbl_101[a_2].modifier.custom_ways, fn_165("modifier")}, unpack(tbl_115))
                                                                local custom_ways = tbl_101[a_2].modifier.custom_ways
                                                                custom_ways.depend(custom_ways, {[1] = tbl_101[a_2].modifier.modifier, [2] = "Ways"}, unpack(tbl_115))
                                                                local modifier = tbl_101[a_2].modifier.modifier
                                                                modifier.depend(modifier, unpack(tbl_115))
                                                                local degree_2 = tbl_101[a_2].modifier.degree
                                                                degree_2.depend(degree_2, {tbl_101[a_2].modifier.modifier, fn_166("modifier")}, {tbl_101[a_2].modifier.min_max, fn_166("modifier")}, {tbl_101[a_2].modifier.custom_ways, fn_166("modifier")}, unpack(tbl_115))
                                                                local degree_min_2 = tbl_101[a_2].modifier.degree_min
                                                                degree_min_2.depend(degree_min_2, {tbl_101[a_2].modifier.modifier, fn_166("modifier", true)}, {tbl_101[a_2].modifier.min_max, fn_166("modifier", true)}, {tbl_101[a_2].modifier.custom_ways, fn_166("modifier", true)}, unpack(tbl_115))
                                                                local degree_max_2 = tbl_101[a_2].modifier.degree_max
                                                                degree_max_2.depend(degree_max_2, {tbl_101[a_2].modifier.modifier, fn_166("modifier", true)}, {tbl_101[a_2].modifier.min_max, fn_166("modifier", true)}, {tbl_101[a_2].modifier.custom_ways, fn_166("modifier", true)}, unpack(tbl_115))
                                                                local speed_2 = tbl_101[a_2].modifier.speed
                                                                speed_2.depend(speed_2, {[1] = tbl_101[a_2].modifier.modifier, [2] = "Spin", [3] = "Sway"}, unpack(tbl_115))
                                                                local delay_2 = tbl_101[a_2].modifier.delay
                                                                delay_2.depend(delay_2, {[1] = tbl_101[a_2].modifier.modifier, [2] = "Switch"}, unpack(tbl_115))
                                                                local ways_count_2 = tbl_101[a_2].modifier.ways_count
                                                                ways_count_2.depend(ways_count_2, {[1] = tbl_101[a_2].modifier.modifier, [2] = "Ways"}, unpack(tbl_115))
                                                                for k_2, v_631 in pairs(tbl_101[a_2].modifier.ways) do
                                                                    local v_632 = v_631
                                                                    v_632.depend(v_632, {
                                                                        [1] = tbl_101[a_2].modifier.ways_count,
                                                                        [2] = function(a_3)
                                                                            return k_2 <= a_3.value
                                                                        end,
                                                                    }, {[1] = tbl_101[a_2].modifier.modifier, [2] = "Ways"}, tbl_101[a_2].modifier.custom_ways, unpack(tbl_115))
                                                                end
                                                                local min_max_3 = tbl_101[a_2].pitch.min_max
                                                                min_max_3.depend(min_max_3, {tbl_101[a_2].pitch.pitch, fn_165("pitch")}, {tbl_101[a_2].pitch.custom_ways, fn_165("pitch")}, unpack(tbl_115))
                                                                local custom_ways_2 = tbl_101[a_2].pitch.custom_ways
                                                                custom_ways_2.depend(custom_ways_2, {[1] = tbl_101[a_2].pitch.pitch, [2] = "Ways"}, unpack(tbl_115))
                                                                local pitch = tbl_101[a_2].pitch.pitch
                                                                pitch.depend(pitch, unpack(tbl_115))
                                                                local degree_3 = tbl_101[a_2].pitch.degree
                                                                degree_3.depend(degree_3, {tbl_101[a_2].pitch.pitch, fn_166("pitch")}, {tbl_101[a_2].pitch.min_max, fn_166("pitch")}, {tbl_101[a_2].pitch.custom_ways, fn_166("pitch")}, unpack(tbl_115))
                                                                local degree_min_3 = tbl_101[a_2].pitch.degree_min
                                                                degree_min_3.depend(degree_min_3, {tbl_101[a_2].pitch.pitch, fn_166("pitch", true)}, {tbl_101[a_2].pitch.min_max, fn_166("pitch", true)}, {tbl_101[a_2].pitch.custom_ways, fn_166("pitch", true)}, unpack(tbl_115))
                                                                local degree_max_3 = tbl_101[a_2].pitch.degree_max
                                                                degree_max_3.depend(degree_max_3, {tbl_101[a_2].pitch.pitch, fn_166("pitch", true)}, {tbl_101[a_2].pitch.min_max, fn_166("pitch", true)}, {tbl_101[a_2].pitch.custom_ways, fn_166("pitch", true)}, unpack(tbl_115))
                                                                local speed_3 = tbl_101[a_2].pitch.speed
                                                                speed_3.depend(speed_3, {[1] = tbl_101[a_2].pitch.pitch, [2] = "Spin", [3] = "Sway"}, unpack(tbl_115))
                                                                local delay_3 = tbl_101[a_2].pitch.delay
                                                                delay_3.depend(delay_3, {[1] = tbl_101[a_2].pitch.pitch, [2] = "Switch"}, unpack(tbl_115))
                                                                local ways_count_3 = tbl_101[a_2].pitch.ways_count
                                                                ways_count_3.depend(ways_count_3, {[1] = tbl_101[a_2].pitch.pitch, [2] = "Ways"}, unpack(tbl_115))
                                                                for k_3, v_633 in pairs(tbl_101[a_2].pitch.ways) do
                                                                    local v_634 = v_633
                                                                    v_634.depend(v_634, {
                                                                        [1] = tbl_101[a_2].pitch.ways_count,
                                                                        [2] = function(a_3)
                                                                            return k_3 <= a_3.value
                                                                        end,
                                                                    }, {[1] = tbl_101[a_2].pitch.pitch, [2] = "Ways"}, tbl_101[a_2].pitch.custom_ways, unpack(tbl_115))
                                                                end
                                                                local duration = tbl_101[a_2].duration.duration
                                                                duration.depend(duration, unpack(tbl_115))
                                                                local stages_count = tbl_101[a_2].duration.stages_count
                                                                stages_count.depend(stages_count, {[1] = tbl_101[a_2].duration.duration, [2] = "Staged"}, unpack(tbl_115))
                                                                for k_4, v_635 in pairs(tbl_101[a_2].duration.stages) do
                                                                    local v_636 = v_635
                                                                    v_636.depend(v_636, {
                                                                        [1] = tbl_101[a_2].duration.stages_count,
                                                                        [2] = function(a_3)
                                                                            return k_4 <= a_3.value
                                                                        end,
                                                                    }, {[1] = tbl_101[a_2].duration.duration, [2] = "Staged"}, unpack(tbl_115))
                                                                end
                                                                local static = tbl_101[a_2].duration.static
                                                                static.depend(static, {[1] = tbl_101[a_2].duration.duration, [2] = "Static"}, unpack(tbl_115))
                                                                local min = tbl_101[a_2].duration.min
                                                                min.depend(min, {[1] = tbl_101[a_2].duration.duration, [2] = "Random"}, unpack(tbl_115))
                                                                local max = tbl_101[a_2].duration.max
                                                                max.depend(max, {[1] = tbl_101[a_2].duration.duration, [2] = "Random"}, unpack(tbl_115))
                                                                local custom_tickbase = tbl_101[a_2].custom_tickbase
                                                                custom_tickbase.depend(custom_tickbase, unpack(tbl_115))
                                                                cond_3.traverse(tbl_101[a_2], function(a_3, b)
                                                                    if not (b[1] ~= "custom_tickbase" and b[1] ~= "enable" and b[1] ~= "exploits") then
                                                                        return
                                                                    end
                                                                    local v_637 = a_3
                                                                    v_637.depend(v_637, true, {[1] = tbl_99.disable_defensive, [2] = false})
                                                                end)
                                                            end
                                                            for __3, v_625 in ipairs(tmp_3) do
                                                                tmp_1(v_625)
                                                            end
                                                            do
                                                                local fn_140, fn_141, fn_142, tbl_102
                                                                do
                                                                    fn_140 = function(a_2, b, c)
                                                                        local val_26 = a_2 - 1
                                                                        local tbl_2 = {}
                                                                        for i_4 = 0, val_26 do
                                                                            tbl_2[#tbl_2 + 1] = fn_8(b, c, i_4 / val_26)
                                                                        end
                                                                        return tbl_2
                                                                    end
                                                                    fn_141 = function(a_2, b, c)
                                                                        local val_26 = globals.realtime() % a_2 / a_2
                                                                        return fn_8(b, c, math.abs(val_26 * 2 - 1))
                                                                    end
                                                                    fn_142 = function(a_2, b, c)
                                                                        return fn_8(b, c, globals.realtime() % a_2 / a_2)
                                                                    end
                                                                    tbl_102 = {}
                                                                    local val_22 = nil
                                                                    local tbl_103 = {}
                                                                    local function fn_143(a_2)
                                                                        local v_4 = tbl_103[a_2]
                                                                        local get, get_2, get_3 = ui.get(a_2)
                                                                        if v_4 == nil then
                                                                            tbl_103[a_2] = get
                                                                            return
                                                                        end
                                                                        if get_2 ~= 0 and get_2 ~= 3 and get_3 ~= nil then
                                                                            if v_4 == get then
                                                                                return
                                                                            end
                                                                            tbl_103[a_2] = get
                                                                            return get, get_2, get_3
                                                                        end
                                                                    end
                                                                    local function fn_144(a_2, b)
                                                                        local ret, ret_2 = fn_143(a_2)
                                                                        if ret == nil then
                                                                            return
                                                                        end
                                                                        if ret_2 ~= 1 then
                                                                            if ret_2 ~= 2 then
                                                                                return
                                                                            end
                                                                            if val_22 == b then
                                                                                val_22 = nil
                                                                                return
                                                                            end
                                                                            val_22 = b
                                                                            return
                                                                        end
                                                                        if ret then
                                                                            val_22 = b
                                                                            return
                                                                        end
                                                                        val_22 = nil
                                                                    end
                                                                    tbl_102.process = function()
                                                                        tbl_13.is_left_manual = val_22 == -90
                                                                        tbl_13.is_right_manual = val_22 == 90
                                                                        if fn_143(tbl_99.manual_backward.ref) == nil then
                                                                            fn_144(tbl_99.manual_left.ref, -90)
                                                                            fn_144(tbl_99.manual_right.ref, 90)
                                                                            fn_144(tbl_99.manual_forward.ref, 180)
                                                                            return
                                                                        end
                                                                        val_22 = nil
                                                                    end
                                                                    tbl_102.get_yaw = function()
                                                                        local cond_16 = flag_13 and nil
                                                                        if cond_16 then
                                                                            return cond_16
                                                                        end
                                                                        cond_16 = val_22
                                                                        return cond_16
                                                                    end
                                                                end
                                                                do
                                                                    local tbl_104
                                                                    tbl_104 = {names = {}, callbacks = {}}
                                                                    tmp_1 = function(a_2, b)
                                                                        table.insert(tbl_104.names, a_2)
                                                                        tbl_104.callbacks[a_2] = b
                                                                    end
                                                                    tmp_1("Global")
                                                                    tmp_1("On use", function()
                                                                        return flag_13
                                                                    end)
                                                                    tmp_1("Warmup", function()
                                                                        return tbl_13.is_warmup == true
                                                                    end)
                                                                    tmp_1("No exploit", function()
                                                                        local is_double_tap = tbl_13.is_double_tap
                                                                        if is_double_tap then
                                                                            return not is_double_tap
                                                                        end
                                                                        is_double_tap = tbl_13.is_hide_shots
                                                                        return not is_double_tap
                                                                    end)
                                                                    tmp_1("Stand", function(a_2)
                                                                        local cond_16 = tbl_13.velocity < 2
                                                                        if cond_16 then
                                                                            local cond_17 = a_2.in_jump == 1 or not tbl_13.on_ground
                                                                            cond_16 = not cond_17
                                                                        end
                                                                        if not cond_16 then
                                                                            return cond_16
                                                                        end
                                                                        cond_16 = tbl_13.duck_amount < 0.7
                                                                        return cond_16
                                                                    end)
                                                                    tmp_1("Air crouch", function(a_2)
                                                                        local cond_16 = tbl_13.duck_amount > 0.8
                                                                        if not cond_16 then
                                                                            return cond_16
                                                                        end
                                                                        cond_16 = a_2.in_jump == 1
                                                                        if cond_16 then
                                                                            return cond_16
                                                                        end
                                                                        cond_16 = not tbl_13.on_ground
                                                                        return cond_16
                                                                    end)
                                                                    tmp_1("Air", function(a_2)
                                                                        local cond_16 = tbl_13.duck_amount < 0.8
                                                                        if not cond_16 then
                                                                            return cond_16
                                                                        end
                                                                        cond_16 = a_2.in_jump == 1
                                                                        if cond_16 then
                                                                            return cond_16
                                                                        end
                                                                        cond_16 = not tbl_13.on_ground
                                                                        return cond_16
                                                                    end)
                                                                    tmp_1("Creeping", function(a_2)
                                                                        local cond_16 = tbl_13.duck_amount > 0.8
                                                                        if cond_16 then
                                                                            local cond_17 = a_2.in_jump == 1 or not tbl_13.on_ground
                                                                            cond_16 = not cond_17
                                                                        end
                                                                        if not cond_16 then
                                                                            return cond_16
                                                                        end
                                                                        cond_16 = tbl_13.velocity > 2
                                                                        return cond_16
                                                                    end)
                                                                    tmp_1("Crouch", function(a_2)
                                                                        local cond_16 = tbl_13.duck_amount > 0.8
                                                                        if cond_16 then
                                                                            local cond_17 = a_2.in_jump == 1 or not tbl_13.on_ground
                                                                            cond_16 = not cond_17
                                                                        end
                                                                        if not cond_16 then
                                                                            return cond_16
                                                                        end
                                                                        cond_16 = tbl_13.velocity < 2
                                                                        return cond_16
                                                                    end)
                                                                    tmp_1("Run", function(a_2)
                                                                        local cond_16 = tbl_13.velocity > 2
                                                                        if cond_16 then
                                                                            local cond_17 = a_2.in_jump == 1 or not tbl_13.on_ground
                                                                            cond_16 = not cond_17
                                                                        end
                                                                        if not cond_16 then
                                                                            return cond_16
                                                                        end
                                                                        cond_16 = not tbl_13.is_slow_motion
                                                                        return cond_16
                                                                    end)
                                                                    tmp_1("Walk", function(a_2)
                                                                        local is_slow_motion = tbl_13.is_slow_motion
                                                                        if not is_slow_motion then
                                                                            return is_slow_motion
                                                                        end
                                                                        local cond_16 = a_2.in_jump == 1 or not tbl_13.on_ground
                                                                        is_slow_motion = not cond_16
                                                                        return is_slow_motion
                                                                    end)
                                                                    do
                                                                        local tbl_105
                                                                        tbl_105 = {names = {}, callbacks = {}}
                                                                        tmp_1 = function(a_2, b)
                                                                            table.insert(tbl_105.names, a_2)
                                                                            tbl_105.callbacks[a_2] = b
                                                                        end
                                                                        tmp_1("On peek", function()
                                                                            return tbl_13.on_peek
                                                                        end)
                                                                        tmp_1("Manual", function()
                                                                            return flag_14
                                                                        end)
                                                                        tmp_1("Stand", function(a_2)
                                                                            local cond_16 = tbl_13.velocity < 2
                                                                            if cond_16 then
                                                                                local cond_17 = a_2.in_jump == 1 or not tbl_13.on_ground
                                                                                cond_16 = not cond_17
                                                                            end
                                                                            if not cond_16 then
                                                                                return cond_16
                                                                            end
                                                                            cond_16 = tbl_13.duck_amount < 0.7
                                                                            return cond_16
                                                                        end)
                                                                        tmp_1("Air crouch", function(a_2)
                                                                            local cond_16 = tbl_13.duck_amount > 0.8
                                                                            if not cond_16 then
                                                                                return cond_16
                                                                            end
                                                                            cond_16 = a_2.in_jump == 1
                                                                            if cond_16 then
                                                                                return cond_16
                                                                            end
                                                                            cond_16 = not tbl_13.on_ground
                                                                            return cond_16
                                                                        end)
                                                                        tmp_1("Air", function(a_2)
                                                                            local cond_16 = tbl_13.duck_amount < 0.8
                                                                            if not cond_16 then
                                                                                return cond_16
                                                                            end
                                                                            cond_16 = a_2.in_jump == 1
                                                                            if cond_16 then
                                                                                return cond_16
                                                                            end
                                                                            cond_16 = not tbl_13.on_ground
                                                                            return cond_16
                                                                        end)
                                                                        tmp_1("Creeping", function(a_2)
                                                                            local cond_16 = tbl_13.duck_amount > 0.8
                                                                            if cond_16 then
                                                                                local cond_17 = a_2.in_jump == 1 or not tbl_13.on_ground
                                                                                cond_16 = not cond_17
                                                                            end
                                                                            if not cond_16 then
                                                                                return cond_16
                                                                            end
                                                                            cond_16 = tbl_13.velocity > 2
                                                                            return cond_16
                                                                        end)
                                                                        tmp_1("Crouch", function(a_2)
                                                                            local cond_16 = tbl_13.duck_amount > 0.8
                                                                            if cond_16 then
                                                                                local cond_17 = a_2.in_jump == 1 or not tbl_13.on_ground
                                                                                cond_16 = not cond_17
                                                                            end
                                                                            if not cond_16 then
                                                                                return cond_16
                                                                            end
                                                                            cond_16 = tbl_13.velocity < 2
                                                                            return cond_16
                                                                        end)
                                                                        tmp_1("Run", function(a_2)
                                                                            local cond_16 = tbl_13.velocity > 2
                                                                            if cond_16 then
                                                                                local cond_17 = a_2.in_jump == 1 or not tbl_13.on_ground
                                                                                cond_16 = not cond_17
                                                                            end
                                                                            if not cond_16 then
                                                                                return cond_16
                                                                            end
                                                                            cond_16 = not tbl_13.is_slow_motion
                                                                            return cond_16
                                                                        end)
                                                                        tmp_1("Walk", function(a_2)
                                                                            local is_slow_motion = tbl_13.is_slow_motion
                                                                            if not is_slow_motion then
                                                                                return is_slow_motion
                                                                            end
                                                                            local cond_16 = a_2.in_jump == 1 or not tbl_13.on_ground
                                                                            is_slow_motion = not cond_16
                                                                            return is_slow_motion
                                                                        end)
                                                                        do
                                                                            local fn_146, tbl_106
                                                                            do
                                                                                local function fn_145()
                                                                                    local local_player = tbl_13.local_player
                                                                                    if local_player then
                                                                                        local player_weapon = entity.get_player_weapon(local_player)
                                                                                        if player_weapon then
                                                                                            if entity.get_classname(player_weapon) ~= "CC4" then
                                                                                                local v_4 = vector(client.camera_angles())
                                                                                                local v_19 = vector()
                                                                                                local init_from_angles = v_19.init_from_angles(v_19, v_4:unpack())
                                                                                                local v_193 = vector(client.eye_position())
                                                                                                local val_26 = v_193 + init_from_angles * 200
                                                                                                local fraction, hit_entity = client.trace_line(local_player, v_193.x, v_193.y, v_193.z, val_26.x, val_26.y, val_26.z)
                                                                                                if hit_entity and -1 < hit_entity then
                                                                                                    local lower = string.lower(entity.get_classname(hit_entity))
                                                                                                    local v_194 = lower
                                                                                                    if v_194.match(v_194, "weapon") then
                                                                                                        return true
                                                                                                    end
                                                                                                    local v_630 = lower
                                                                                                    if v_630.match(v_630, "deagle") then
                                                                                                        return true
                                                                                                    end
                                                                                                    local v_631 = lower
                                                                                                    if v_631.match(v_631, "door") or lower:match("button") then
                                                                                                        return true
                                                                                                    end
                                                                                                end
                                                                                                if entity.get_prop(local_player, "m_iTeamNum") ~= 3 then
                                                                                                    return false
                                                                                                end
                                                                                                local tbl_2 = {[1] = 1337}
                                                                                                local all = entity.get_all("CHostage")
                                                                                                if 0 < #all then
                                                                                                    for _, v_632 in ipairs(all) do
                                                                                                        local v_633 = vector(entity.get_prop(v_632, "m_vecOrigin"))
                                                                                                        if entity.get_prop(v_632, "m_nHostageState") ~= 3 then
                                                                                                            local v_634 = v_633
                                                                                                            tbl_2[#tbl_2 + 1] = v_634.dist(v_634, v_193)
                                                                                                        end
                                                                                                    end
                                                                                                end
                                                                                                local all_2 = entity.get_all("CPlantedC4")
                                                                                                if 0 < #all_2 then
                                                                                                    for __4, v_635 in ipairs(all_2) do
                                                                                                        local v_636 = vector(entity.get_prop(v_635, "m_vecOrigin"))
                                                                                                        tbl_2[#tbl_2 + 1] = v_636.dist(v_636, v_193)
                                                                                                    end
                                                                                                end
                                                                                                if math.min(unpack(tbl_2)) < 125 then
                                                                                                    return true
                                                                                                end
                                                                                                return false
                                                                                            end
                                                                                            return true
                                                                                        end
                                                                                        return
                                                                                    end
                                                                                end
                                                                                fn_146 = function(a_2)
                                                                                    local cond_16 = tbl_99.allow_on_use.value and not fn_145() and a_2.in_use == 1
                                                                                    flag_13 = cond_16
                                                                                    if not flag_13 then
                                                                                        return
                                                                                    end
                                                                                    a_2.in_use = 0
                                                                                end
                                                                                tbl_106 = {}
                                                                                local function fn_147()
                                                                                    local local_player = tbl_13.local_player
                                                                                    if local_player then
                                                                                        local players = entity.get_players(true)
                                                                                        local v_4 = vector(entity.get_origin(local_player))
                                                                                        local n_36 = 48400
                                                                                        local val_26 = nil
                                                                                        local val_27 = nil
                                                                                        for _, v_19 in ipairs(players) do
                                                                                            local player_weapon = entity.get_player_weapon(v_19)
                                                                                            if player_weapon and entity.get_classname(player_weapon) == "CKnife" then
                                                                                                local val_28 = vector(entity.get_origin(v_19)) - v_4
                                                                                                local v_193 = val_28
                                                                                                local lengthsqr = v_193.lengthsqr(v_193)
                                                                                                if lengthsqr < n_36 then
                                                                                                    val_27 = val_28
                                                                                                    val_26 = v_19
                                                                                                    n_36 = lengthsqr
                                                                                                end
                                                                                            end
                                                                                        end
                                                                                        return n_36, val_26, val_27
                                                                                    end
                                                                                end
                                                                                local val_23 = nil
                                                                                tbl_106.process = function()
                                                                                    if tbl_99.avoid_backstab.value then
                                                                                        local _, _, ret_3 = fn_147()
                                                                                        if ret_3 then
                                                                                            local v_4 = vector(client.camera_angles())
                                                                                            val_23 = vector(ret_3:angles()).y - v_4.y + 180
                                                                                            return
                                                                                        end
                                                                                        val_23 = nil
                                                                                        return
                                                                                    end
                                                                                    val_23 = nil
                                                                                end
                                                                                tbl_106.get_yaw = function()
                                                                                    local cond_16 = flag_13 and nil
                                                                                    if cond_16 then
                                                                                        return cond_16
                                                                                    end
                                                                                    cond_16 = val_23
                                                                                    return cond_16
                                                                                end
                                                                            end
                                                                            do
                                                                                local fn_148, fn_149, tbl_107
                                                                                do
                                                                                    fn_148 = function(a_2, b)
                                                                                        local freestanding = tbl_99.freestanding
                                                                                        local cond_16 = freestanding.get(freestanding) and not flag_13 and not tbl_100[b].force_disable:get("Freestand")
                                                                                        local freestanding_2 = tbl_6.antiaim.angles.freestanding
                                                                                        freestanding_2.override(freestanding_2, cond_16)
                                                                                        local hotkey = tbl_6.antiaim.angles.freestanding.hotkey
                                                                                        hotkey.override(hotkey, {[1] = "Always on", [2] = 0})
                                                                                    end
                                                                                    fn_149 = function()
                                                                                        local edge_yaw = tbl_6.antiaim.angles.edge_yaw
                                                                                        edge_yaw.override(edge_yaw, tbl_99.edge_yaw:get())
                                                                                    end
                                                                                    tbl_107 = {}
                                                                                    local flag_19 = false
                                                                                    local function fn_150(a_2, b, c)
                                                                                        if c ~= 0 then
                                                                                            if b and a_2 and not entity.is_dormant(b) then
                                                                                                local v_4 = vector(entity.get_origin(a_2))
                                                                                                local v_19 = vector(entity.get_origin(b))
                                                                                                local cond_16 = v_4.z ~= nil and v_19.z ~= nil
                                                                                                if not cond_16 then
                                                                                                    return cond_16
                                                                                                end
                                                                                                cond_16 = v_4.z - c > v_19.z
                                                                                                return cond_16
                                                                                            end
                                                                                            return
                                                                                        end
                                                                                        return true
                                                                                    end
                                                                                    tbl_107.process = function(a_2, b)
                                                                                        local local_player, player_weapon, classname, cond_16, air_options, cond_17, air_options_2, air_options_3, get, v_4
                                                                                        flag_19 = false
                                                                                        local_player = tbl_13.local_player
                                                                                        if not local_player then
                                                                                            goto L47
                                                                                        end
                                                                                        if not tbl_13.is_valid then
                                                                                            goto L47
                                                                                        end
                                                                                        if not tbl_99.safe_head.checkbox.value then
                                                                                            goto L47
                                                                                        end
                                                                                        if not tbl_13.threat then
                                                                                            goto L46
                                                                                        end
                                                                                        player_weapon = entity.get_player_weapon(local_player)
                                                                                        if not player_weapon then
                                                                                            goto L45
                                                                                        end
                                                                                        classname = entity.get_classname(player_weapon)
                                                                                        cond_16 = classname == "CKnife"
                                                                                        if not cond_16 then
                                                                                            goto L13
                                                                                        end
                                                                                        air_options = tbl_99.safe_head.air_options
                                                                                        cond_16 = air_options.get(air_options, "Knife")
                                                                                        ::L13::
                                                                                        cond_17 = classname == "CWeaponTaser"
                                                                                        if not cond_17 then
                                                                                            goto L17
                                                                                        end
                                                                                        air_options_2 = tbl_99.safe_head.air_options
                                                                                        cond_17 = air_options_2.get(air_options_2, "Zeus")
                                                                                        ::L17::
                                                                                        air_options_3 = tbl_99.safe_head.air_options
                                                                                        get = air_options_3.get(air_options_3, "Other Weapons Too")
                                                                                        if not get then
                                                                                            goto L21
                                                                                        end
                                                                                        get = classname ~= nil
                                                                                        ::L21::
                                                                                        v_4 = fn_150(local_player, tbl_13.threat, tbl_99.safe_head.height_difference.value)
                                                                                        if not tbl_99.safe_head.states:get("Air") then
                                                                                            goto L31
                                                                                        end
                                                                                        if not v_4 then
                                                                                            goto L25
                                                                                        end
                                                                                        if get then
                                                                                            goto L27
                                                                                        end
                                                                                        ::L25::
                                                                                        if cond_16 then
                                                                                            goto L27
                                                                                        end
                                                                                        if not cond_17 then
                                                                                            goto L31
                                                                                        end
                                                                                        ::L27::
                                                                                        if b.in_jump == 1 then
                                                                                            goto L29
                                                                                        end
                                                                                        if tbl_13.on_ground then
                                                                                            goto L31
                                                                                        end
                                                                                        ::L29::
                                                                                        flag_19 = true
                                                                                        do return end
                                                                                        ::L31::
                                                                                        if not tbl_99.safe_head.states:get("Stand") then
                                                                                            goto L38
                                                                                        end
                                                                                        if not v_4 then
                                                                                            goto L38
                                                                                        end
                                                                                        if not tbl_13.on_ground then
                                                                                            goto L38
                                                                                        end
                                                                                        if b.in_duck == 1 then
                                                                                            goto L38
                                                                                        end
                                                                                        if not (tbl_13.velocity < 2) then
                                                                                            goto L38
                                                                                        end
                                                                                        flag_19 = true
                                                                                        do return end
                                                                                        ::L38::
                                                                                        if not tbl_99.safe_head.states:get("Crouch") then
                                                                                            goto L44
                                                                                        end
                                                                                        if not v_4 then
                                                                                            goto L44
                                                                                        end
                                                                                        if not tbl_13.on_ground then
                                                                                            goto L44
                                                                                        end
                                                                                        if not (b.in_duck == 1) then
                                                                                            goto L44
                                                                                        end
                                                                                        flag_19 = true
                                                                                        do return end
                                                                                        ::L44::
                                                                                        do return end
                                                                                        ::L45::
                                                                                        do return end
                                                                                        ::L46::
                                                                                        do return end
                                                                                        ::L47::
                                                                                    end
                                                                                    tbl_107.is_work = function()
                                                                                        local cond_16 = flag_19 and not flag_14 and not flag_13
                                                                                        if not cond_16 then
                                                                                            return cond_16
                                                                                        end
                                                                                        cond_16 = not flag_18
                                                                                        return cond_16
                                                                                    end
                                                                                end
                                                                                do
                                                                                    local function fn_151(a_2, b, c)
                                                                                        if c == nil then
                                                                                            local v_4 = tbl_6.antiaim.angles[a_2]
                                                                                            v_4.set(v_4, b())
                                                                                        else
                                                                                            local v_19 = tbl_6.antiaim.angles[a_2][b]
                                                                                            v_19.set(v_19, c())
                                                                                        end
                                                                                    end
                                                                                    local n_16 = 1
                                                                                    local n_17 = 1
                                                                                    local flag_20 = false
                                                                                    local n_18 = 1
                                                                                    local n_19 = 0
                                                                                    local n_20 = 0
                                                                                    local n_21 = 1
                                                                                    local flag_21 = false
                                                                                    local n_22 = 0
                                                                                    local n_23 = 0
                                                                                    local val_24 = nil
                                                                                    local val_25 = nil
                                                                                    local function fn_152(a_2, b)
                                                                                        local chokedcommands = globals.chokedcommands()
                                                                                        local value = tbl_100[b].modifier.ways_count.value
                                                                                        if chokedcommands == 0 then
                                                                                            local n_36 = 0
                                                                                            local delay = tbl_100[b].delay
                                                                                            local value_2 = delay.delay.value
                                                                                            if value_2 ~= "Off" then
                                                                                                if value_2 == "Static" then
                                                                                                    n_36 = delay.static.value
                                                                                                end
                                                                                                if value_2 == "Staged" then
                                                                                                    if n_17 == 1 then
                                                                                                        if delay.stages_count.value <= n_18 then
                                                                                                            n_18 = 0
                                                                                                        end
                                                                                                        n_18 = n_18 + 1
                                                                                                    end
                                                                                                    n_36 = delay.stages[n_18].value
                                                                                                end
                                                                                                if value_2 == "By sides" then
                                                                                                    if tbl_100[b]._delay_min_max.value then
                                                                                                        if n_17 == 1 then
                                                                                                            if flag_20 then
                                                                                                                n_20 = math.random(delay.right_min.value, delay.right_max.value)
                                                                                                            else
                                                                                                                n_20 = math.random(delay.left_min.value, delay.left_max.value)
                                                                                                            end
                                                                                                        end
                                                                                                        n_36 = n_20
                                                                                                    else
                                                                                                        local cond_16 = flag_20 and delay.right.value or delay.left.value
                                                                                                        n_36 = cond_16
                                                                                                    end
                                                                                                end
                                                                                                if value_2 == "Random" then
                                                                                                    if n_17 == 1 then
                                                                                                        n_19 = math.random(delay.min.value, delay.max.value)
                                                                                                    end
                                                                                                    n_36 = n_19
                                                                                                end
                                                                                            end
                                                                                            if not tbl_100[b]._desync_freeze.value then
                                                                                                n_22 = 0
                                                                                                n_23 = 0
                                                                                            else
                                                                                                local desync = tbl_100[b].desync
                                                                                                if n_22 == 0 then
                                                                                                    if not (math.random(0, 100) < desync.chance.value) then
                                                                                                        n_23 = 0
                                                                                                    else
                                                                                                        n_23 = desync.duration.value
                                                                                                    end
                                                                                                end
                                                                                                if not (n_23 <= n_22) then
                                                                                                    n_22 = n_22 + 1
                                                                                                else
                                                                                                    n_22 = 0
                                                                                                end
                                                                                            end
                                                                                            if not (0 < n_22) then
                                                                                                if not (1 < n_36) then
                                                                                                    n_17 = 1
                                                                                                    flag_20 = not flag_20
                                                                                                elseif n_36 <= n_17 then
                                                                                                    n_17 = 1
                                                                                                    flag_20 = not flag_20
                                                                                                else
                                                                                                    n_17 = n_17 + 1
                                                                                                end
                                                                                            end
                                                                                            if value <= n_16 then
                                                                                                n_16 = 0
                                                                                            end
                                                                                            n_16 = n_16 + 1
                                                                                        end
                                                                                        local n_37 = 0
                                                                                        flag_16 = false
                                                                                        local unsafe_yaw = tbl_99.unsafe_yaw
                                                                                        if unsafe_yaw.checkbox.value and not flag_13 then
                                                                                            local events = unsafe_yaw.events
                                                                                            if events.get(events, "No enemies") then
                                                                                                local flag_26 = true
                                                                                                for _, v_4 in ipairs(tbl_13.players) do
                                                                                                    if not entity.is_enemy(v_4) then
                                                                                                        break
                                                                                                    end
                                                                                                    if not entity.is_alive(v_4) then
                                                                                                        break
                                                                                                    end
                                                                                                    flag_26 = false
                                                                                                end
                                                                                                flag_16 = flag_26
                                                                                            end
                                                                                            local events_2 = unsafe_yaw.events
                                                                                            if events_2.get(events_2, "Warmup") and tbl_13.is_warmup then
                                                                                                flag_16 = true
                                                                                            end
                                                                                            if flag_16 then
                                                                                                local value_3 = unsafe_yaw.yaw.value
                                                                                                if value_3 == "Spin" then
                                                                                                    n_37 = fn_142(1, -180, 180)
                                                                                                end
                                                                                                if value_3 == "Random" then
                                                                                                    n_37 = math.random(-180, 180)
                                                                                                end
                                                                                                local value_4 = unsafe_yaw.pitch.value
                                                                                                if true then
                                                                                                end
                                                                                            end
                                                                                        end
                                                                                        local force_disable = tbl_100[b].force_disable
                                                                                        local get = force_disable.get(force_disable, "Manual")
                                                                                        local v_19 = tbl_102
                                                                                        local yaw = v_19.get_yaw(v_19)
                                                                                        flag_14 = yaw ~= nil
                                                                                        local cond_17 = tbl_13.is_right_manual or tbl_13.is_left_manual
                                                                                        local cond_18 = tbl_99.static_manual.value and (flag_14 or flag_17)
                                                                                        if get then
                                                                                            yaw = nil
                                                                                            flag_14 = false
                                                                                            cond_17 = false
                                                                                        end
                                                                                        local v_193 = tbl_106
                                                                                        local yaw_2 = v_193.get_yaw(v_193)
                                                                                        flag_18 = yaw_2 ~= nil
                                                                                        local v_194 = tbl_107
                                                                                        flag_15 = v_194.is_work(v_194)
                                                                                        local freestanding = tbl_99.freestanding
                                                                                        flag_17 = freestanding.get(freestanding)
                                                                                        fn_151("yaw", 2, function()
                                                                                            if flag_16 then
                                                                                                return n_37
                                                                                            end
                                                                                            if flag_15 then
                                                                                                return 0
                                                                                            end
                                                                                            local offset = tbl_100[b].offset
                                                                                            local value_6 = offset.offset.value
                                                                                            if tbl_100[b]._offset_add_sides.value then
                                                                                                local value_7 = offset.add_right.value
                                                                                                local cond_19 = tbl_6.antiaim.angles.body_yaw[2].value > 0 and offset.add_left.value or value_7
                                                                                                value_6 = value_6 + cond_19
                                                                                            end
                                                                                            if tbl_100[b]._offset_add_random.value then
                                                                                                local value_8 = offset.add_random.value
                                                                                                value_6 = value_6 + math.random(-value_8, value_8)
                                                                                            end
                                                                                            local modifier = tbl_100[b].modifier
                                                                                            local value_9 = modifier.modifier.value
                                                                                            local value_10 = tbl_100[b]._modifier_min_max.value
                                                                                            local value_11 = tbl_100[b]._modifier_custom_ways.value
                                                                                            local value_12 = tbl_100[b]._modifier_apply_delay.value
                                                                                            local value_13 = modifier.speed.value
                                                                                            local value_14 = modifier.degree.value
                                                                                            local cond_20 = value_10 and modifier.degree_min.value or value_14
                                                                                            local cond_21 = value_10 and modifier.degree_max.value or -value_14
                                                                                            local ways = modifier.ways
                                                                                            local n_38 = 0
                                                                                            local cond_22 = globals.tickcount() % 4 >= 2
                                                                                            if value_12 then
                                                                                                cond_22 = flag_20
                                                                                            end
                                                                                            if value_9 == "Center" then
                                                                                                local cond_23 = cond_22 and cond_20 or cond_21
                                                                                                n_38 = cond_23
                                                                                            end
                                                                                            if value_9 == "Offset" then
                                                                                                if value_10 then
                                                                                                    local cond_24 = cond_22 and cond_20 or cond_21
                                                                                                    n_38 = cond_24
                                                                                                else
                                                                                                    local cond_25 = cond_22 and cond_20 or 0
                                                                                                    n_38 = cond_25
                                                                                                end
                                                                                            end
                                                                                            if value_9 == "Random" then
                                                                                                n_38 = math.random(cond_20, cond_21)
                                                                                            end
                                                                                            if value_9 == "Ways" then
                                                                                                if value_11 then
                                                                                                    local v_630 = ways[fn_10(n_16, 1, value)]
                                                                                                    if v_630 then
                                                                                                        n_38 = v_630.value
                                                                                                    end
                                                                                                else
                                                                                                    local v_631 = fn_140(value, cond_20, cond_21)[fn_10(n_16, 1, value)]
                                                                                                    if v_631 then
                                                                                                        n_38 = v_631
                                                                                                    end
                                                                                                end
                                                                                            end
                                                                                            if value_9 == "Spin" then
                                                                                                n_38 = fn_142(value_13 / 100, cond_20, cond_21)
                                                                                            end
                                                                                            if value_9 == "Sway" then
                                                                                                n_38 = fn_141(value_13 / 100, cond_20, cond_21)
                                                                                            end
                                                                                            if flag_18 then
                                                                                                return fn_13(value_6 + n_38 + yaw_2)
                                                                                            end
                                                                                            if tbl_13.is_defensive and val_24 ~= nil then
                                                                                                return fn_13(val_24)
                                                                                            end
                                                                                            if flag_13 then
                                                                                                return fn_13(value_6 + n_38 + 180)
                                                                                            end
                                                                                            if cond_17 and cond_18 then
                                                                                                local v_632 = fn_13
                                                                                                local v_633 = yaw
                                                                                                if v_633 then
                                                                                                    return v_632(value_6 + v_633)
                                                                                                end
                                                                                                v_633 = 0
                                                                                                return v_632(value_6 + v_633)
                                                                                            end
                                                                                            local v_634 = fn_13
                                                                                            local val_26 = value_6 + n_38
                                                                                            local v_635 = yaw
                                                                                            if v_635 then
                                                                                                return v_634(val_26 + v_635)
                                                                                            end
                                                                                            v_635 = 0
                                                                                            return v_634(val_26 + v_635)
                                                                                        end)
                                                                                        fn_151("yaw_base", function()
                                                                                            if flag_15 then
                                                                                                return "At targets"
                                                                                            end
                                                                                            if not flag_13 and not flag_14 and not flag_18 then
                                                                                                return tbl_99.view.value
                                                                                            end
                                                                                            return "Local view"
                                                                                        end)
                                                                                        fn_151("body_yaw", 2, function()
                                                                                            if not flag_16 then
                                                                                                if not flag_15 then
                                                                                                    if not cond_18 then
                                                                                                        local value_6 = tbl_100[b].desync.desync.value
                                                                                                        if value_6 == "Jitter" then
                                                                                                            local cond_19 = flag_20 and -1
                                                                                                            if cond_19 then
                                                                                                                return cond_19
                                                                                                            end
                                                                                                            cond_19 = 1
                                                                                                            return cond_19
                                                                                                        end
                                                                                                        if value_6 ~= "Static" then
                                                                                                            if value_6 ~= "Inverted" then
                                                                                                                return 0
                                                                                                            end
                                                                                                            return -1
                                                                                                        end
                                                                                                        return 1
                                                                                                    end
                                                                                                    return 1
                                                                                                end
                                                                                                return 0
                                                                                            end
                                                                                            return 0
                                                                                        end)
                                                                                        local desync_2 = tbl_100[b].desync
                                                                                        local value_5 = desync_2.state.value
                                                                                        if value_5 == "Delay" then
                                                                                            if desync_2.delay.value <= n_21 then
                                                                                                n_21 = 1
                                                                                                flag_21 = not flag_21
                                                                                            else
                                                                                                n_21 = n_21 + 1
                                                                                            end
                                                                                        end
                                                                                        fn_151("body_yaw", 1, function()
                                                                                            if value_5 == "Random" then
                                                                                                local cond_19 = math.random(0, 2) == 0 and "Static"
                                                                                                if cond_19 then
                                                                                                    return cond_19
                                                                                                end
                                                                                                cond_19 = "Off"
                                                                                                return cond_19
                                                                                            end
                                                                                            if value_5 == "Delay" then
                                                                                                local cond_20 = flag_21 and "Static"
                                                                                                if cond_20 then
                                                                                                    return cond_20
                                                                                                end
                                                                                                cond_20 = "Off"
                                                                                                return cond_20
                                                                                            end
                                                                                            return "Static"
                                                                                        end)
                                                                                    end
                                                                                    local flag_22 = false
                                                                                    local n_24 = 0
                                                                                    local n_25 = 1
                                                                                    local n_26 = 1
                                                                                    local n_27 = 1
                                                                                    local n_28 = 1
                                                                                    local flag_23 = false
                                                                                    local n_29 = 1
                                                                                    local flag_24 = false
                                                                                    local n_30 = 1
                                                                                    local flag_25 = false
                                                                                    local n_31 = 1
                                                                                    local n_32 = 1
                                                                                    local function fn_153()
                                                                                        local local_player = tbl_13.local_player
                                                                                        if local_player then
                                                                                            local v_4 = vector(client.eye_position())
                                                                                            local v_19 = vector(client.camera_angles())
                                                                                            local n_36 = 0
                                                                                            local n_37 = 0
                                                                                            for i_4 = -120, 120, 60 do
                                                                                                if i_4 ~= 0 then
                                                                                                    local v_193 = vector()
                                                                                                    local init_from_angles = v_193.init_from_angles(v_193, 0, v_19.y + 180 + i_4)
                                                                                                    local val_26 = v_4 + init_from_angles + init_from_angles * 10
                                                                                                    local val_27 = val_26 + init_from_angles * 1337
                                                                                                    local trace_line = client.trace_line(local_player, val_26.x, val_26.y, val_26.z, val_27.x, val_27.y, val_27.z)
                                                                                                    if 0 < i_4 then
                                                                                                        n_36 = n_36 + trace_line
                                                                                                    else
                                                                                                        n_37 = n_37 + trace_line
                                                                                                    end
                                                                                                end
                                                                                            end
                                                                                            if n_36 == n_37 then
                                                                                                return
                                                                                            end
                                                                                            return n_36 > n_37
                                                                                        end
                                                                                    end
                                                                                    local function fn_154(a_2, b)
                                                                                        local chokedcommands = globals.chokedcommands()
                                                                                        local defensive_ticks = tbl_13.defensive_ticks
                                                                                        local val_26 = nil
                                                                                        local fake_flick = tbl_99.fake_flick
                                                                                        local value = fake_flick.checkbox.value
                                                                                        if value then
                                                                                            local hotkey = fake_flick.checkbox.hotkey
                                                                                            value = hotkey.get(hotkey)
                                                                                        end
                                                                                        local v_4 = value
                                                                                        if v_4 then
                                                                                            local val_27 = nil
                                                                                            if defensive_ticks <= fake_flick.duration.value and defensive_ticks ~= 0 then
                                                                                                local value_2 = fake_flick.side.value
                                                                                                if value_2 ~= "Auto" then
                                                                                                    local cond_16 = value_2 == "Left" and -90 or 90
                                                                                                    val_27 = cond_16
                                                                                                else
                                                                                                    local v_19 = fn_153()
                                                                                                    if v_19 == nil then
                                                                                                        local cond_17 = fake_flick.default_side.value == "Left" and -90 or 90
                                                                                                        val_27 = cond_17
                                                                                                    else
                                                                                                        local cond_18 = v_19 and 90 or -90
                                                                                                        val_27 = cond_18
                                                                                                    end
                                                                                                end
                                                                                            end
                                                                                            if val_27 then
                                                                                                val_26 = val_27
                                                                                            end
                                                                                        end
                                                                                        if v_4 and not flag_18 and not flag_13 and not flag_15 and not flag_14 then
                                                                                            val_24 = val_26
                                                                                            val_25 = nil
                                                                                            a_2.force_defensive = true
                                                                                            return
                                                                                        end
                                                                                        if b and not a_2.discharge_pending and tbl_13.charged and not flag_18 and not flag_14 and not flag_13 and not flag_15 then
                                                                                            local value_3 = tbl_101[b].custom_tickbase.value
                                                                                            if 0 < value_3 then
                                                                                                a_2.force_defensive = a_2.command_number % value_3 == 0
                                                                                            else
                                                                                                a_2.force_defensive = true
                                                                                            end
                                                                                            if not tbl_99.disable_defensive.value then
                                                                                                local flag_26 = true
                                                                                                local duration = tbl_101[b].duration
                                                                                                local value_4 = duration.duration.value
                                                                                                if value_4 ~= "Off" then
                                                                                                    local val_28 = nil
                                                                                                    if value_4 == "Static" then
                                                                                                        val_28 = duration.static.value
                                                                                                    end
                                                                                                    if value_4 == "Staged" then
                                                                                                        if defensive_ticks == 1 then
                                                                                                            if duration.stages_count.value <= n_31 then
                                                                                                                n_31 = 0
                                                                                                            end
                                                                                                            n_31 = n_31 + 1
                                                                                                        end
                                                                                                        val_28 = duration.stages[n_31].value
                                                                                                    end
                                                                                                    if value_4 == "Random" then
                                                                                                        if defensive_ticks == 1 then
                                                                                                            n_32 = math.random(duration.min.value, duration.max.value)
                                                                                                        end
                                                                                                        val_28 = n_32
                                                                                                    end
                                                                                                    if val_28 ~= nil then
                                                                                                        local cond_19 = val_28 >= defensive_ticks and defensive_ticks ~= 0
                                                                                                        flag_26 = cond_19
                                                                                                    end
                                                                                                end
                                                                                                local val_29 = nil
                                                                                                local pitch = tbl_101[b].pitch
                                                                                                local value_5 = pitch.pitch.value
                                                                                                local value_6 = pitch.min_max.value
                                                                                                local value_7 = pitch.custom_ways.value
                                                                                                local value_8 = pitch.degree.value
                                                                                                local cond_20 = value_6 and pitch.degree_min.value or -value_8
                                                                                                local cond_21 = value_6 and pitch.degree_max.value or value_8
                                                                                                local value_9 = pitch.ways_count.value
                                                                                                local ways = pitch.ways
                                                                                                if value_5 == "Static" then
                                                                                                    val_29 = value_8
                                                                                                end
                                                                                                if value_5 == "Swap" then
                                                                                                    if defensive_ticks == 0 and n_24 ~= 0 then
                                                                                                        flag_22 = not flag_22
                                                                                                    end
                                                                                                    n_24 = defensive_ticks
                                                                                                    local cond_22 = flag_22 and cond_20 or cond_21
                                                                                                    val_29 = cond_22
                                                                                                end
                                                                                                if value_5 == "Switch" then
                                                                                                    local value_10 = pitch.delay.value
                                                                                                    if chokedcommands == 0 then
                                                                                                        if not (1 < value_10) then
                                                                                                            n_29 = 1
                                                                                                            flag_24 = not flag_24
                                                                                                        elseif value_10 <= n_29 then
                                                                                                            n_29 = 1
                                                                                                            flag_24 = not flag_24
                                                                                                        else
                                                                                                            n_29 = n_29 + 1
                                                                                                        end
                                                                                                    end
                                                                                                    local cond_23 = flag_24 and cond_20 or cond_21
                                                                                                    val_29 = cond_23
                                                                                                end
                                                                                                if value_5 == "Random" then
                                                                                                    val_29 = math.random(cond_20, cond_21)
                                                                                                end
                                                                                                if value_5 == "Spin" then
                                                                                                    val_29 = fn_142(pitch.speed.value / 100, cond_20, cond_21)
                                                                                                end
                                                                                                if value_5 == "Sway" then
                                                                                                    val_29 = fn_141(pitch.speed.value / 100, cond_20, cond_21)
                                                                                                end
                                                                                                if value_5 == "Ways" then
                                                                                                    if chokedcommands == 0 then
                                                                                                        if value_9 <= n_26 then
                                                                                                            n_26 = 0
                                                                                                        end
                                                                                                        n_26 = n_26 + 1
                                                                                                    end
                                                                                                    if value_7 then
                                                                                                        local v_193 = ways[fn_10(n_26, 1, value_9)]
                                                                                                        if v_193 then
                                                                                                            val_29 = v_193.value
                                                                                                        end
                                                                                                    else
                                                                                                        local v_194 = fn_140(value_9, cond_20, cond_21)
                                                                                                        local v_630 = fn_10(n_26, 1, value_9)
                                                                                                        if v_194[v_630] then
                                                                                                            val_29 = v_194[v_630]
                                                                                                        end
                                                                                                    end
                                                                                                end
                                                                                                if flag_26 and val_29 then
                                                                                                    val_25 = val_29
                                                                                                else
                                                                                                    val_25 = nil
                                                                                                end
                                                                                                local n_36 = 0
                                                                                                local yaw_2 = tbl_101[b].yaw
                                                                                                local value_11 = yaw_2.yaw.value
                                                                                                local value_12 = yaw_2.min_max.value
                                                                                                local value_13 = yaw_2.degree.value
                                                                                                local cond_24 = value_12 and yaw_2.degree_min.value or -value_13
                                                                                                local cond_25 = value_12 and yaw_2.degree_max.value or value_13
                                                                                                local value_14 = yaw_2.ways_count.value
                                                                                                if value_11 == "Static" then
                                                                                                    n_36 = value_13
                                                                                                end
                                                                                                if value_11 == "Peek direction" and tbl_13.peek_yaw then
                                                                                                    n_36 = tbl_13.peek_yaw
                                                                                                end
                                                                                                if value_11 == "Swap" then
                                                                                                    if defensive_ticks == 0 and n_24 ~= 0 then
                                                                                                        flag_22 = not flag_22
                                                                                                    end
                                                                                                    n_24 = defensive_ticks
                                                                                                    local cond_26 = flag_22 and cond_24 or cond_25
                                                                                                    n_36 = cond_26
                                                                                                end
                                                                                                if value_11 == "Switch" then
                                                                                                    local value_15 = yaw_2.delay.value
                                                                                                    if chokedcommands == 0 then
                                                                                                        if not (1 < value_15) then
                                                                                                            n_28 = 1
                                                                                                            flag_23 = not flag_23
                                                                                                        elseif value_15 <= n_28 then
                                                                                                            n_28 = 1
                                                                                                            flag_23 = not flag_23
                                                                                                        else
                                                                                                            n_28 = n_28 + 1
                                                                                                        end
                                                                                                    end
                                                                                                    local cond_27 = flag_23 and cond_24 or cond_25
                                                                                                    n_36 = cond_27
                                                                                                end
                                                                                                if value_11 == "Random" then
                                                                                                    n_36 = math.random(cond_24, cond_25)
                                                                                                end
                                                                                                if value_11 == "Spin" then
                                                                                                    n_36 = fn_142(yaw_2.speed.value / 100, cond_24, cond_25)
                                                                                                end
                                                                                                if value_11 == "Sway" then
                                                                                                    n_36 = fn_141(yaw_2.speed.value / 100, cond_24, cond_25)
                                                                                                end
                                                                                                if value_11 == "Ways" then
                                                                                                    if chokedcommands == 0 then
                                                                                                        if value_14 <= n_25 then
                                                                                                            n_25 = 0
                                                                                                        end
                                                                                                        n_25 = n_25 + 1
                                                                                                    end
                                                                                                    local v_631 = fn_140(value_14, cond_24, cond_25)
                                                                                                    local v_632 = fn_10(n_25, 1, value_14)
                                                                                                    if v_631[v_632] then
                                                                                                        n_36 = v_631[v_632]
                                                                                                    end
                                                                                                end
                                                                                                local modifier = tbl_101[b].modifier
                                                                                                local value_16 = modifier.modifier.value
                                                                                                local value_17 = modifier.min_max.value
                                                                                                local value_18 = modifier.custom_ways.value
                                                                                                local value_19 = modifier.degree.value
                                                                                                local cond_28 = value_17 and modifier.degree_min.value or -value_19
                                                                                                local cond_29 = value_17 and modifier.degree_max.value or value_19
                                                                                                local value_20 = modifier.ways_count.value
                                                                                                local ways_2 = modifier.ways
                                                                                                if value_16 == "Static" then
                                                                                                    n_36 = n_36 + value_19
                                                                                                end
                                                                                                if yaw == "Peek direction" and tbl_13.peek_yaw then
                                                                                                    n_36 = n_36 + tbl_13.peek_yaw - 0
                                                                                                end
                                                                                                if value_16 == "Swap" then
                                                                                                    if defensive_ticks == 0 and n_24 ~= 0 then
                                                                                                        flag_22 = not flag_22
                                                                                                    end
                                                                                                    n_24 = defensive_ticks
                                                                                                    local cond_30 = flag_22 and cond_28 or cond_29
                                                                                                    n_36 = n_36 + cond_30
                                                                                                end
                                                                                                if value_16 == "Switch" then
                                                                                                    local value_21 = modifier.delay.value
                                                                                                    if chokedcommands == 0 then
                                                                                                        if not (1 < value_21) then
                                                                                                            n_30 = 1
                                                                                                            flag_25 = not flag_25
                                                                                                        elseif value_21 <= n_30 then
                                                                                                            n_30 = 1
                                                                                                            flag_25 = not flag_25
                                                                                                        else
                                                                                                            n_30 = n_30 + 1
                                                                                                        end
                                                                                                    end
                                                                                                    local cond_31 = flag_25 and cond_28 or cond_29
                                                                                                    n_36 = n_36 + cond_31
                                                                                                end
                                                                                                if value_16 == "Random" then
                                                                                                    n_36 = n_36 + math.random(cond_28, cond_29)
                                                                                                end
                                                                                                if value_16 == "Spin" then
                                                                                                    n_36 = n_36 + fn_142(modifier.speed.value / 100, cond_28, cond_29)
                                                                                                end
                                                                                                if value_16 == "Sway" then
                                                                                                    n_36 = n_36 + fn_141(modifier.speed.value / 100, cond_28, cond_29)
                                                                                                end
                                                                                                if value_16 == "Ways" then
                                                                                                    if chokedcommands == 0 then
                                                                                                        if value_20 <= n_27 then
                                                                                                            n_27 = 0
                                                                                                        end
                                                                                                        n_27 = n_27 + 1
                                                                                                    end
                                                                                                    if value_18 then
                                                                                                        local v_633 = ways_2[fn_10(n_27, 1, value_20)]
                                                                                                        if v_633 then
                                                                                                            n_36 = n_36 + v_633.value
                                                                                                        end
                                                                                                    else
                                                                                                        local v_634 = fn_140(value_20, cond_28, cond_29)
                                                                                                        local v_635 = fn_10(n_27, 1, value_20)
                                                                                                        if v_634[v_635] then
                                                                                                            n_36 = n_36 + v_634[v_635]
                                                                                                        end
                                                                                                    end
                                                                                                end
                                                                                                if flag_26 and n_36 then
                                                                                                    val_24 = n_36
                                                                                                else
                                                                                                    val_24 = nil
                                                                                                end
                                                                                                return
                                                                                            end
                                                                                            val_24 = nil
                                                                                            val_25 = nil
                                                                                            return
                                                                                        end
                                                                                        val_24 = nil
                                                                                        val_25 = nil
                                                                                    end
                                                                                    client.set_event_callback("setup_command", function(a_2)
                                                                                        local str = "Global"
                                                                                        for _, v_4 in ipairs(tbl_104.names) do
                                                                                            local v_19 = tbl_104.callbacks[v_4]
                                                                                            if not v_19 then
                                                                                                break
                                                                                            end
                                                                                            if not tbl_100[v_4] then
                                                                                                break
                                                                                            end
                                                                                            if not tbl_100[v_4].enable then
                                                                                                break
                                                                                            end
                                                                                            if not tbl_100[v_4].enable.value then
                                                                                                break
                                                                                            end
                                                                                            if not v_19(a_2) then
                                                                                                break
                                                                                            end
                                                                                            str = v_4
                                                                                        end
                                                                                        local val_26 = nil
                                                                                        for __4, v_193 in ipairs(tbl_105.names) do
                                                                                            local v_194 = tbl_105.callbacks[v_193]
                                                                                            local cond_16 = tbl_101[v_193] and tbl_101[v_193].enable and tbl_101[v_193].enable.value
                                                                                            local cond_17 = v_194 and v_194(a_2)
                                                                                            if not cond_17 then
                                                                                                break
                                                                                            end
                                                                                            if not cond_16 then
                                                                                                break
                                                                                            end
                                                                                            local exploits = tbl_101[v_193].exploits
                                                                                            if exploits.get(exploits, "Double tap") and tbl_13.is_double_tap or exploits.get(exploits, "Hide shots") and tbl_13.is_hide_shots and not tbl_13.is_double_tap then
                                                                                                val_26 = v_193
                                                                                            end
                                                                                        end
                                                                                        fn_146(a_2)
                                                                                        fn_149()
                                                                                        fn_148(a_2, str)
                                                                                        local v_630 = tbl_102
                                                                                        v_630.process(v_630)
                                                                                        local v_631 = tbl_107
                                                                                        v_631.process(v_631, a_2)
                                                                                        local v_632 = tbl_106
                                                                                        v_632.process(v_632)
                                                                                        fn_154(a_2, val_26)
                                                                                        fn_152(a_2, str)
                                                                                    end)
                                                                                    tmp_1 = {states = tbl_100, elements = tbl_99, defensive_states = tbl_101}
                                                                                end
                                                                            end
                                                                        end
                                                                    end
                                                                end
                                                            end
                                                        end
                                                    end
                                                    do
                                                        local huge = math.huge
                                                        local tbl_108 = {kill = 1, miss = 2}
                                                        local n_33 = 0
                                                        local n_34 = 0
                                                        local n_35 = 0
                                                        local tbl_109 = {}
                                                        local tbl_110 = {}
                                                        local tbl_111 = {}
                                                        local function fn_155()
                                                            n_33 = 0
                                                            n_34 = 0
                                                            n_35 = 0
                                                            tbl_109 = {}
                                                            tbl_110 = {}
                                                            tbl_111 = {}
                                                        end
                                                        local function fn_156()
                                                            return tostring(getxuid())
                                                        end
                                                        local function fn_157()
                                                            local game_rules = entity.get_game_rules()
                                                            return entity.get_prop(game_rules, "m_bWarmupPeriod") == 1
                                                        end
                                                        local function fn_158()
                                                            local game_rules = entity.get_game_rules()
                                                            local prop = entity.get_prop(game_rules, "m_totalRoundsPlayed")
                                                            if prop == nil then
                                                                return
                                                            end
                                                            local curtime = globals.curtime()
                                                            local prop_2 = entity.get_prop(game_rules, "m_fRoundStartTime")
                                                            return prop, math.floor(curtime - prop_2)
                                                        end
                                                        local function fn_159()
                                                            if fn_25() then
                                                                return
                                                            end
                                                            local v_4 = fn_24()
                                                            local function fn_162(a_2)
                                                                return string.find(string.lower(v_4), a_2) ~= nil
                                                            end
                                                            local cond_16 = fn_162("hvh") or fn_162("unmatched.gg") or fn_162("vs team_")
                                                            if cond_16 then
                                                                return cond_16
                                                            end
                                                            cond_16 = fn_162("femboys")
                                                            return cond_16
                                                        end
                                                        local function fn_160()
                                                            local n_36 = 0
                                                            for i_4 = 1, 64 do
                                                                if entity.get_classname(i_4) == "CCSPlayer" and not fn_20(i_4) then
                                                                    n_36 = n_36 + 1
                                                                end
                                                            end
                                                            return n_36
                                                        end
                                                        local function fn_161()
                                                            local cond_16 = fn_159() and not fn_157()
                                                            if not cond_16 then
                                                                return cond_16
                                                            end
                                                            cond_16 = fn_160() >= 8
                                                            return cond_16
                                                        end
                                                        client.set_event_callback("player_death", function(a_2)
                                                            local local_player = entity.get_local_player()
                                                            local userid_to_entindex = client.userid_to_entindex(a_2.userid)
                                                            if local_player == client.userid_to_entindex(a_2.attacker) and local_player ~= userid_to_entindex then
                                                                if fn_161() then
                                                                    entity.get_player_name(userid_to_entindex)
                                                                    if fn_20(userid_to_entindex) then
                                                                        return
                                                                    end
                                                                    local v_4 = fn_32(userid_to_entindex)
                                                                    if v_4 == nil then
                                                                        return
                                                                    end
                                                                    if tbl_110[v_4] == nil then
                                                                        n_33 = n_33 + 1
                                                                        tbl_110[v_4] = true
                                                                        if a_2.headshot then
                                                                            n_35 = n_35 + 1
                                                                        end
                                                                        table.insert(tbl_109, {steam_id = v_4, reason = tbl_108.kill})
                                                                    else
                                                                        return
                                                                    end
                                                                else
                                                                    return
                                                                end
                                                            end
                                                        end)
                                                        client.set_event_callback("close_shot", function(a_2)
                                                            if fn_161() then
                                                                if fn_20(a_2.entity) then
                                                                    return
                                                                end
                                                                local v_4 = fn_32(a_2.entity)
                                                                if v_4 == nil then
                                                                    return
                                                                end
                                                                if tbl_111[v_4] == nil then
                                                                    n_34 = n_34 + 1
                                                                    tbl_111[v_4] = true
                                                                    table.insert(tbl_109, {steam_id = v_4, reason = tbl_108.miss})
                                                                    return
                                                                end
                                                                return
                                                            end
                                                        end)
                                                        client.set_event_callback("round_end", function()
                                                            if #tbl_109 < 1 then
                                                                return
                                                            end
                                                            local ret, ret_2 = fn_158()
                                                            local v_4 = fn_160()
                                                            local v_19 = fn_26()
                                                            fn_156()
                                                            fn_7("/leaderboard/update", fn_6({
                                                                kills = n_33,
                                                                headshots = n_35,
                                                                shots_evaded = n_34,
                                                                round = ret,
                                                                round_time = ret_2,
                                                                server_ip = v_19,
                                                                server_players = v_4,
                                                            }), function(a_2)
                                                                if a_2 and a_2.points_got then
                                                                    notifications.print(notifications.build("You got {points_got} points", nil, nil, {points_got = a_2.points_got}))
                                                                    notifications.screen(function(a_3, b, c)
                                                                        local build = notifications.build("You got {points_got} points", nil, a_3.alpha, {points_got = a_2.points_got})
                                                                        local accent_2, accent_2_2, accent_3 = accent()
                                                                        notifications.center(b, c, accent_2, accent_2_2, accent_3, a_3.alpha, build)
                                                                    end)
                                                                    local val_26 = nil
                                                                    if a_2.place < huge then
                                                                        val_26 = notifications.build("▲ You moved up to {place} place", nil, nil, {place = a_2.place})
                                                                    end
                                                                    if huge < a_2.place then
                                                                        val_26 = notifications.build("▼ You moved down to {place} place", nil, nil, {place = a_2.place})
                                                                    end
                                                                    if val_26 then
                                                                        notifications.print(val_26)
                                                                    end
                                                                    if huge < a_2.place or a_2.place < huge then
                                                                        notifications.screen(function(a_3, b, c)
                                                                            local val_27 = nil
                                                                            if a_2.place < huge then
                                                                                val_27 = notifications.build("▲ You moved up to {place} place", nil, a_3.alpha, {place = a_2.place})
                                                                            end
                                                                            if huge < a_2.place then
                                                                                val_27 = notifications.build("▼ You moved down to {place} place", nil, a_3.alpha, {place = a_2.place})
                                                                            end
                                                                            local accent_2, accent_2_2, accent_3 = accent()
                                                                            if not val_27 then
                                                                                return
                                                                            end
                                                                            notifications.center(b, c, accent_2, accent_2_2, accent_3, a_3.alpha, val_27)
                                                                        end)
                                                                    end
                                                                    huge = a_2.place
                                                                    local find = tbl_7.find("leaderboard")
                                                                    if find then
                                                                        local format = string.format("\011  \rLeaderboard: \011%s \rplace, \011%s \rpoints", a_2.place, a_2.points)
                                                                        local v_193 = find
                                                                        v_193.set(v_193, format)
                                                                    end
                                                                    local playvol = cvar.playvol
                                                                    playvol.invoke_callback(playvol, "training\\scoreregular", "0.3")
                                                                else
                                                                    print("Failed to parse leaderboard response: ", resp.body)
                                                                    fn_41("Failed to parse leaderboard response. More in console.")
                                                                end
                                                            end)
                                                            fn_155()
                                                        end)
                                                        tmp_2 = fn_6({})
                                                        cond_4.post(v_2 .. "/leaderboard/me", {json = tmp_2, headers = tbl}, function(a_2, b)
                                                            local pcall_2, pcall_2_2 = pcall(json.parse, b.body)
                                                            local find = tbl_7.find("leaderboard")
                                                            if pcall_2 and pcall_2_2.username ~= nil then
                                                                if pcall_2_2.place then
                                                                    huge = pcall_2_2.place
                                                                end
                                                                if not find then
                                                                    return
                                                                end
                                                                local format = string.format("\011  \rLeaderboard: \011%s \rplace, \011%s \rpoints", pcall_2_2.place, pcall_2_2.points)
                                                                if pcall_2_2.banned then
                                                                    format = string.format("\011  \rLeaderboard: \011Banned (%s)", pcall_2_2.reason)
                                                                end
                                                                local v_4 = find
                                                                v_4.set(v_4, format)
                                                                return
                                                            end
                                                            if find and pcall_2_2.message == "Account not found." then
                                                                return find:set("\011  \rLeaderboard: \011Just start playing!")
                                                            end
                                                            return error(string.format("Failed to parse /leaderboard/me response: %s", b.body))
                                                        end)
                                                        tbl_17.package = cond_3.setup({features = tbl_7.get_data(), antiaim = tmp_1}, true)
                                                        print(string.format("Load time is %ims", tbl_3:stop()))
                                                        return
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end
