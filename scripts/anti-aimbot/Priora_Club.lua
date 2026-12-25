-- preload custom avatar
local _custom_avatar_tex = nil
pcall(function()
    local data = readfile("avatar.png")
    client.color_log(150,150,150,"[avatar] readfile result: "..tostring(type(data)).." len="..(data and #data or 0).."\n")
    if data and #data > 0 then
        local ok, tex = pcall(images.load_png, data)
        client.color_log(150,150,150,"[avatar] load_png ok="..tostring(ok).."\n")
        if ok and tex then _custom_avatar_tex = tex end
    end
end)

-- vector5d(x,y,z,w,h)

local js = panorama.open()
local vector = require("vector")
local pui = require("gamesense/pui")
local clipboard = (function() local ok,m = pcall(require,"gamesense/clipboard") return ok and m or {get=function() return "" end, set=function() end} end)()
local ent = require("gamesense/entity")
local images = (function() local ok,m = pcall(require,"gamesense/images") return ok and m or {load_png=function() return nil end, get_steam_avatar=function() return nil end} end)()
local base64 = (function() local ok,m = pcall(require,"gamesense/base64") return ok and m or {encode=function(s) return s end, decode=function(s) return s end} end)()
local surface = (function() local ok,m = pcall(require,"gamesense/surface") return ok and m or {blur=function() end} end)()
local ffi = require("ffi")
local odyssey = false 

local prev_unload = rawget(_G, "PRIORACLUB_UNLOAD")
if type(prev_unload) == "function" then
    pcall(prev_unload)
end
_G.PRIORACLUB_UNLOAD = nil

local protect = {}
protect.key = 73

function protect.dec(hex)
    if not hex or hex == "" then
        return ""
    end
    local out = {}
    for i = 1, #hex, 2 do
        local byte = tonumber(hex:sub(i, i + 1), 16)
        if not byte then
            break
        end
        out[#out + 1] = string.char(bit.bxor(byte, protect.key))
    end
    return table.concat(out)
end

protect.guard = {items = {}, tripped = false}

function protect.guard:add(name, getter)
    local ok, fn = pcall(getter)
    if ok and type(fn) == "function" then
        local ok_dump, dump = pcall(string.dump, fn)
        if not ok_dump then
            return
        end
        self.items[#self.items + 1] = {
            name = name,
            getter = getter,
            kind = "function",
            dump = dump
        }
    end
end

protect.cb_lock = {locked = false, wrapped = setmetatable({}, {__mode = "k"})}

function protect.cb_lock:wrap(element)
    if not element or type(element.set_callback) ~= "function" then
        return
    end
    if self.wrapped[element] then
        return
    end
    local orig = element.set_callback
    self.wrapped[element] = orig
    element.set_callback = function(el, fn, ...)
        if self.locked then
            return
        end
        return orig(el, fn, ...)
    end
end

function protect.cb_lock:unwrap(element)
    local orig = self.wrapped[element]
    if orig then
        element.set_callback = orig
        self.wrapped[element] = nil
    end
end

function protect.cb_lock:lock()
    self.locked = true
end

function protect.guard:add_table(name, getter, schema)
    local ok, tbl = pcall(getter)
    if ok and type(tbl) == "table" then
        self.items[#self.items + 1] = {
            name = name,
            getter = getter,
            kind = "table",
            ref = tbl,
            schema = schema
        }
    end
end

function protect.guard:check()
    for _, item in ipairs(self.items) do
        if item.kind == "function" then
            local ok, fn = pcall(item.getter)
            if not ok or type(fn) ~= "function" then
                return false, item.name
            end
            if string.dump(fn) ~= item.dump then
                return false, item.name
            end
        elseif item.kind == "table" then
            local ok, tbl = pcall(item.getter)
            if not ok or type(tbl) ~= "table" or tbl ~= item.ref then
                return false, item.name
            end
            if item.schema then
                for _, rule in ipairs(item.schema) do
                    local key, t = rule[1], rule[2]
                    if type(tbl[key]) ~= t then
                        return false, item.name
                    end
                end
            end
        end
    end
    return true, nil
end


local function inition()
    client.ping = math.floor(client.latency() * 1000)

    math.random_string = function(...)
        local args = {...}
        if #args == 1 and type(args[1]) == "table" then
            args = args[1]
        end
        return args[math.random(1, #args)]
    end

    math.distance = function(x1, y1, z1, x2, y2, z2)
		return math.sqrt((x1 - x2) * (x1 - x2) + (y1 - y2) * (y1 - y2))
	end

    math.clamp = function(value, min, max)
        if min > max then 
            min, max = max, min 
        end

        return math.max(min, math.min(max, value))
    end

    math.invert = function(value, bool)
        return bool and -value or value
    end

    math.round = function(value)
        return math.floor(value + 0.5)
    end

    math.stay = function(value)
        local number = value 
        
        if value < 0 then 
            number = -value
        end

        return number
    end

    math.closest_ray_point = function(x, y, z)
		local delta_x = x - y
		local delta_y = z - y
		local length = delta_y:length()
		local delta = delta_y / length
		local dot = delta:dot(delta_x)

		if dot < 0 then
			return y
		elseif length < dot then
			return z
		end

		return y + delta * dot
	end

    string.up = function(input)
        return input:sub(1, 1):upper() .. input:sub(2)
    end

    string.interval = function(start_text, end_text, progress)
        progress = math.clamp(progress, 0, 1)

        local start_len = string.len(start_text)
        local end_len = string.len(end_text)

        local target_len = math.floor(start_len + (end_len - start_len) * progress)

        if target_len < 0 then
            return "" 
        elseif target_len <= start_len then
            return string.sub(start_text, 1, target_len)
        else
            local diff = target_len - start_len
            if diff <= 0 then
            return start_text
            end
            return start_text .. string.sub(end_text, start_len + 1, target_len)
        end
    end

    string.limit = function(text, num, replace)
        local tabl = {}
        local one = 1

        for iter in string.gmatch(text, ".[\x80-\xBF]*") do
            one, tabl[one] = one + 1, iter

            if num < one then
                tabl[one] = replace or "..."

                break
            end
        end

        return table.concat(tabl)
    end

    table.combo = function(t1, t2)
        local result = {}

        for _, v in ipairs(t1) do 
            table.insert(result, v) 
        end

        for _, v in ipairs(t2) do 
            table.insert(result, v) 
        end
        
        return result
    end

    table.tables = function(...)
        local result = {}
        for _, tbl in ipairs({...}) do
            if type(tbl) == "table" then
                for _, item in ipairs(tbl) do
                    table.insert(result, item)
                end
            end
        end

        return #result > 0 and unpack(result) or nil
    end

    table.find = function(arg, list)  -- @flag156
		for i = 1, #list do
			if list[i] == arg then
				return i
			end
		end
	end

    table.upper = function(tbl)
        local result = {}
        for i, v in ipairs(tbl) do
            result[i] = v:up()
        end
        return result
    end

    local animstates = ffi.typeof("struct { char pad0[0x18]; float anim_update_timer; char pad1[0xC]; float started_moving_time; float last_move_time; char pad2[0x10]; float last_lby_time; char pad3[0x8]; float run_amount; char pad4[0x10]; void* entity; void* active_weapon; void* last_active_weapon; float last_client_side_animation_update_time; int\t last_client_side_animation_update_framecount; float eye_timer; float eye_angles_y; float eye_angles_x; float goal_feet_yaw; float current_feet_yaw; float torso_yaw; float last_move_yaw; float lean_amount; char pad5[0x4]; float feet_cycle; float feet_yaw_rate; char pad6[0x4]; float duck_amount; float landing_duck_amount; char pad7[0x4]; float current_origin[3]; float last_origin[3]; float velocity_x; float velocity_y; char pad8[0x4]; float unknown_float1; char pad9[0x8]; float unknown_float2; float unknown_float3; float unknown; float m_velocity; float jump_fall_velocity; float clamped_velocity; float feet_speed_forwards_or_sideways; float feet_speed_unknown_forwards_or_sideways; float last_time_started_moving; float last_time_stopped_moving; bool on_ground; bool hit_in_ground_animation; char pad10[0x4]; float time_since_in_air; float last_origin_z; float head_from_ground_distance_standing; float stop_to_full_running_fraction; char pad11[0x4]; float magic_fraction; char pad12[0x3C]; float world_force; char pad13[0x1CA]; float min_yaw; float max_yaw; } **")
	local animlayers = ffi.typeof("struct { char pad_0x0000[0x18]; uint32_t sequence; float prev_cycle; float weight; float weight_delta_rate; float playback_rate; float cycle;void *entity;char pad_0x0038[0x4]; } **")
	local entity_list = vtable_bind("client.dll", "VClientEntityList003", 3, "void*(__thiscall*)(void*, int)")

    entity.get_velocity = function(ent)
        local vel = entity.get_prop(ent, "m_vecVelocity")

        return vector(vel):length2d()
    end
    
    entity.get_animstate = function(ent)
        local active = ent and entity_list(ent)

		if active then
			return ffi.cast(animstates, ffi.cast("char*", ffi.cast("void***", active)) + 39264)[0]
		end
    end

    entity.get_animlayer = function(ent, layer)
        local active = entity_list(ent)

		if active then
			return ffi.cast(animlayers, ffi.cast("char*", ffi.cast("void***", active)) + 10640)[0][layer or 0]
		end
    end

    local flags = {
        ['HIT'] = {11, 2048},
        ['RELOAD'] = {5, 32}
    }

    entity.flag = function(ent, fname)
        if not ent or not fname then 
            return false 
        end
    
        local flag_data = flags[fname]

        if flag_data == nil then 
            return false 
        end

        local esp_data = entity.get_esp_data(ent) or {}
    
        return bit.band(esp_data.flags or 0, bit.lshift(1, flag_data[1])) == flag_data[2]
    end

    entity.get_hp = function(ent)
        if not ent then 
            return 0 
        end

        return entity.get_prop(ent, "m_iHealth")
    end

    entity.weapon_switch = function(ent)
        if ent then 
            local next_attack = entity.get_prop(ent, 'm_flNextAttack') - globals.curtime()

            if next_attack / globals.tickinterval() > 16 then
                return true
            end
        end

        return false
    end

    entity.charging = function(ent)
        if not ent then return false end

        local weapon = entity.get_player_weapon(ent)
        if not weapon then return false end
        
        local next_primary_attack = entity.get_prop(weapon, "m_flNextPrimaryAttack") or 0
        local next_attack = entity.get_prop(ent, "m_flNextAttack") or 0
        local curtime = globals.curtime()
        
        if entity.is_reload(ent) then
            return false
        end
        
        local clip = entity.get_prop(weapon, "m_iClip1") or 0
        local next_shot_time = next_primary_attack - curtime

        if clip > 0 and next_shot_time > 0 then
            local sequence = entity.get_prop(weapon, "m_nSequence") or 0
            local weapon_name = entity.get_classname(weapon) or ""
            
            if weapon_name:match("pistol") then
                return sequence == 3 or sequence == 4
            else
                return true
            end
        end
        
        return false
    end

    entity.is_reload = function(ent)
        if not ent or not entity.is_alive(ent) then
            return false
        end
        
        local weapon = entity.get_player_weapon(ent)
        if not weapon then
            return false
        end
        
        local next_attack = entity.get_prop(ent, 'm_flNextAttack') or 0
        local next_primary = entity.get_prop(weapon, 'm_flNextPrimaryAttack') or 0
        local curtime = globals.curtime()
        
        return entity.get_prop(weapon, 'm_bInReload') == 1 or (next_attack > curtime and next_primary > curtime)
    end

    entity.in_air = function(ent)
        local flags = entity.get_prop(ent, "m_fFlags")
        if flags == nil then 
            return 
        end 

        return bit.band(flags, 1) == 0
    end

    entity.in_duck = function(ent)
        local flags = entity.get_prop(ent, "m_fFlags")
        if flags == nil then 
            return 
        end 

        return bit.band(flags, 4) == 4
    end
end 

local USER = (_G.PRIORA_LOGIN and _G.PRIORA_LOGIN ~= "") and _G.PRIORA_LOGIN or (odyssey and _USER_NAME or js.MyPersonaAPI.GetName())
local src = {client.screen_size()}
local db = {
    server = {
        user = USER,
        role = odyssey and ((USER == "evildealers") and "admin" or "user") or "source",
        version = {"Beta", "v1"},
    },
    name = "Priora.Club",
    src = {
        x = src[1],
        y = src[2]
    },
    states = {"global", "standing", "walking", "moving", "crouching", "crouching-moving", "air", "air-crouch", "hideshots", "fakelag"},
    hitgroups = {[0] = 'body', 'head', 'chest', 'stomach', 'left arm', 'right arm', 'left leg', 'right leg', 'neck', '?', 'gear'}
}

local refs = {  -- @flag157
    aa = {
        enabled = pui.reference("AA", "anti-aimbot angles", "Enabled"),
        angles = {
            pitch = {pui.reference("AA", "anti-aimbot angles", "Pitch")},
            yaw_base = {pui.reference("AA", "anti-aimbot angles", "Yaw base")},
            yaw = {pui.reference("AA", "anti-aimbot angles", "Yaw")},
            yaw_jitter = {pui.reference("AA", "anti-aimbot angles", "Yaw Jitter")},
            body_yaw = {pui.reference("AA", "anti-aimbot angles", "Body yaw")},
            body_free = {pui.reference("AA", "anti-aimbot angles", "Freestanding body yaw")},

            edge_yaw = pui.reference("AA", "anti-aimbot angles", "Edge yaw"),
            freestand = pui.reference("AA", "anti-aimbot angles", "Freestanding"),
            roll = {pui.reference("AA", "anti-aimbot angles", "Roll")},
        }, 
        fl = {
            enabled = {pui.reference("AA", "fake lag", "Enabled")},
            amount = {pui.reference("AA", "fake lag", "Amount")},
            variance = {pui.reference("AA", "fake lag", "Variance")},
            limit = {pui.reference("AA", "fake lag", "Limit")},
        },
        other = {
            slow = {pui.reference("AA", "other", "Slow motion")},
            legs = {pui.reference("AA", "other", "Leg movement")},
            osaa = {pui.reference("AA", "other", "On shot anti-aim")},
            peek = {pui.reference("AA", "other", "Fake peek")},
        }
    },
    rage = {
        enabled = pui.reference('RAGE', 'aimbot', 'Enabled'),
        dotap = {
            val = {pui.reference("RAGE", "aimbot", "Double tap")},
             lag = {pui.reference("RAGE", "Aimbot", "Double tap fake lag limit")}
        },
        damage = {
            val = {pui.reference('RAGE', 'aimbot', 'Minimum damage')},
            ovr = {pui.reference('RAGE', 'aimbot', 'Minimum damage override')},
        },

        log_misses = pui.reference("RAGE", "Other", "Log misses due to spread"),
        duck = {pui.reference("RAGE", "other", "Duck peek assist")},
        peek = {pui.reference("RAGE", "other", "Quick peek assist")},
        pbaim = {pui.reference('RAGE', 'aimbot', 'Prefer body aim')},
        baim = {pui.reference('RAGE', 'aimbot', 'Force body aim')},
        safe = {pui.reference('RAGE', 'aimbot', 'Force safe point')},
    },
    misc = {
        fov = pui.reference('misc', 'miscellaneous', 'Override FOV'),
        fovscope = pui.reference('misc', 'miscellaneous', 'Override zoom FOV'),
        scope_overlay = pui.reference('visuals', 'effects', 'remove scope overlay'),
        clantag = pui.reference("MISC", "Miscellaneous", "Clan tag spammer"),
        log_damage = pui.reference("MISC", "Miscellaneous", "Log damage dealt"),
        ping_spike = pui.reference("MISC", "Miscellaneous", "Ping spike"),
        settings = {
            maxshift = pui.reference("MISC", "Settings", "sv_maxusrcmdprocessticks2")
        }
    }
}

local hitchance_ref = ui.reference("RAGE", "Aimbot", "Minimum hit chance")
if hitchance_ref ~= nil then
    ui.set_visible(hitchance_ref, false)
end

local quick_stop_ref = {ui.reference("RAGE", "Aimbot", "Quick stop")}

local grenades_ref = ui.reference("Visuals", "Other ESP", "Grenades")

local events = {
    set = client.set_event_callback,
    unset = client.unset_event_callback,
    fire = client.fire_event
}

local event_handler_mt = {
    set = function(self, callback)
        if type(callback) == "function" and self.proxy[callback] == nil then
            local callback_index = #self.callbacks + 1
            self.proxy[callback], self.callbacks[callback_index] = callback_index, callback
        end
    end,
    
    unset = function(self, callback)
        local callback_index = self.proxy[callback]
        if callback_index == nil then return end
        
        table.remove(self.callbacks, callback_index)
        self.proxy[callback] = nil
        
        for cb, idx in pairs(self.proxy) do
            if callback_index < idx then
                self.proxy[cb] = idx - 1
            end
        end
    end,
    
    __call = function(self, enable, callback)
        if enable then
            self.set(self, callback)
        else
            self.unset(self, callback)
        end
    end,
    
    fire = function(self, ...)
        return self.hook(...)
    end,
    
    global_fire = function(self, ...)
        events.fire(self.event_name, ...)
    end,
    
    unhook = function(self)
        events.unset(self.event_name, self.hook)
    end
}

event_handler_mt.__index = event_handler_mt

local callback = setmetatable({}, {
    __index = function(registry, event_name)
        local handler = setmetatable({
            event_name = event_name,
            proxy = {},
            callbacks = {}
        }, event_handler_mt)
        
        function handler.hook(...)
            if _G.PRIORACLUB_ENABLED == false then
                return
            end

            local result
            
            for i = 1, #handler.callbacks do
                if handler.callbacks[i] then
                    local callback_result = handler.callbacks[i](...)
                    if callback_result ~= nil then
                        result = callback_result
                    end
                end
            end
            
            return result
        end
        
        events.set(handler.event_name, handler.hook)
        rawset(registry, event_name, handler)
        
        return handler
    end
})

local menu = {}
local kate = db.name .. "::data"
local data = database.read(kate)
local config_notify = {}

-- session stats (reset on script load)
local session = {
    kills  = 0,
    deaths = 0,
    start  = 0,  -- set on first frame
}

local DEFAULT_CFG_NAME = "defensive intave"
local DEFAULT_CFG_DATA = [[eyJhYSI6eyJidWlsZGVyIjpbeyJlbmFibGUiOmZhbHNlLCJtb2QiOiJPZmYiLCJ5YXdfbW9kZSI6MCwieWF3X2xlZnQiOjAsIm1vZF9kbSI6MCwiYm9keV9zbGlkZXIiOjAsImxhYmVsIjoiICIsImRlbGF5IjoxLCJyYW5kb20iOjAsImJvZHkiOiJPZmYiLCJ5YXdfcmlnaHQiOjAsIm9mZnNldCI6MH0seyJlbmFibGUiOnRydWUsIm1vZCI6IkNlbnRlciIsInlhd19tb2RlIjoxLCJ5YXdfbGVmdCI6LTM1LCJtb2RfZG0iOjUsImJvZHlfc2xpZGVyIjowLCJsYWJlbCI6IiAiLCJkZWxheSI6MiwicmFuZG9tIjo1LCJib2R5IjoiSml0dGVyIiwieWF3X3JpZ2h0Ijo0NSwib2Zmc2V0IjotOX0seyJlbmFibGUiOnRydWUsIm1vZCI6IkNlbnRlciIsInlhd19tb2RlIjowLCJ5YXdfbGVmdCI6NSwibW9kX2RtIjowLCJib2R5X3NsaWRlciI6MCwibGFiZWwiOiIgIiwiZGVsYXkiOjEsInJhbmRvbSI6MCwiYm9keSI6Ik9mZiIsInlhd19yaWdodCI6MjUsIm9mZnNldCI6MH0seyJlbmFibGUiOnRydWUsIm1vZCI6IkNlbnRlciIsInlhd19tb2RlIjoxLCJ5YXdfbGVmdCI6LTI4LCJtb2RfZG0iOjEwLCJib2R5X3NsaWRlciI6MCwibGFiZWwiOiIgIiwiZGVsYXkiOjEsInJhbmRvbSI6MjAsImJvZHkiOiJKaXR0ZXIiLCJ5YXdfcmlnaHQiOjMyLCJvZmZzZXQiOjB9LHsiZW5hYmxlIjp0cnVlLCJtb2QiOiJDZW50ZXIiLCJ5YXdfbW9kZSI6MSwieWF3X2xlZnQiOi0xMywibW9kX2RtIjoxMCwiYm9keV9zbGlkZXIiOjAsImxhYmVsIjoiICIsImRlbGF5IjoxLCJyYW5kb20iOjUsImJvZHkiOiJKaXR0ZXIiLCJ5YXdfcmlnaHQiOjEzLCJvZmZzZXQiOjB9LHsiZW5hYmxlIjp0cnVlLCJtb2QiOiJPZmZzZXQiLCJ5YXdfbW9kZSI6MSwieWF3X2xlZnQiOi0xOSwibW9kX2RtIjowLCJib2R5X3NsaWRlciI6MCwibGFiZWwiOiIgIiwiZGVsYXkiOjQsInJhbmRvbSI6NSwiYm9keSI6IkppdHRlciIsInlhd19yaWdodCI6NTAsIm9mZnNldCI6MH0seyJlbmFibGUiOnRydWUsIm1vZCI6IkNlbnRlciIsInlhd19tb2RlIjoxLCJ5YXdfbGVmdCI6LTI4LCJtb2RfZG0iOjAsImJvZHlfc2xpZGVyIjowLCJsYWJlbCI6IiAiLCJkZWxheSI6MywicmFuZG9tIjoxMywiYm9keSI6IkppdHRlciIsInlhd19yaWdodCI6MzAsIm9mZnNldCI6MH0seyJlbmFibGUiOnRydWUsIm1vZCI6IkNlbnRlciIsInlhd19tb2RlIjoxLCJ5YXdfbGVmdCI6LTIzLCJtb2RfZG0iOjcsImJvZHlfc2xpZGVyIjowLCJsYWJlbCI6IiAiLCJkZWxheSI6MiwicmFuZG9tIjoxMSwiYm9keSI6IkppdHRlciIsInlhd19yaWdodCI6MzcsIm9mZnNldCI6MH0seyJlbmFibGUiOnRydWUsIm1vZCI6IkNlbnRlciIsInlhd19tb2RlIjoxLCJ5YXdfbGVmdCI6LTI4LCJtb2RfZG0iOjksImJvZHlfc2xpZGVyIjowLCJsYWJlbCI6IiAiLCJkZWxheSI6MSwicmFuZG9tIjo0NSwiYm9keSI6IkppdHRlciIsInlhd19yaWdodCI6MzAsIm9mZnNldCI6MH1dLCJzZXR0aW5ncyI6eyJmcmVlc3RhbmRfYmluZCI6ZmFsc2UsImFudGlfYnJ1dGVfc3RhZ2VzIjo0LCJzZXR0aW5nc19jYXRlZ29yeSI6Ilx1MDAwYu6EoVxyIEdlbmVyYWwiLCJtYW51YWxfcmlnaHQiOmZhbHNlLCJkZWZlbnNpdmVfcGl0Y2giOiJSYW5kb20iLCJzYWZlX2hlYWQiOlsiS25pZmUgb24gQWlyICsgQyIsIlRhc2VyIG9uIEFpciArIEMiXSwiYW50aV9icnV0ZV9yYW5nZSI6MzUsImFudGlfYnJ1dGUiOmZhbHNlLCJtYW51YWxfcmVzZXQiOmZhbHNlLCJ0YXJnZXRzIjoiQXQgdGFyZ2V0cyIsImF2b2lkX3NsaWRlciI6MTc1LCJkZWZlbnNpdmVfYWEiOnRydWUsImxhYmVsIjoiICIsImZlYXR1cmVzIjpbIlNhZmUgaGVhZCIsIkF2b2lkIEJhY2tzdGFiIl0sImxhYmVsMSI6IiAiLCJhbnRpX2JydXRlX3RyaWdnZXJzIjp7fSwiZGlyZWN0aW9uIjpbIkZyZWVzdGFuZCIsIk1hbnVhbHMiXSwibW9kZSI6IlNldHRpbmdzIiwibWFudWFsX2ZvcndhcmQiOmZhbHNlLCJkZWZlbnNpdmVfeWF3IjoiUmFuZG9tIiwiY29uZGl0aW9uIjoiRnJlZXN0YW5kIiwibGFiZWwyIjoiICIsImRlZmVuc2l2ZV9tb2RlIjpbIkRvdWJsZSBUYXAiXSwiYW50aV9icnV0ZV9jb29sZG93biI6NiwiZGVmZW5zaXZlX3N0YXRlIjpbIkFpciJdLCJvdmVycmlkZV9zcGlubmVyIjpbIk5vIGVuZW1pZXMiXSwibWFudWFsX2xlZnQiOmZhbHNlfX0sIm1lbnUiOlt7ImNvbG9ycyI6eyJmaXJzdCI6IiMzQkQwQjZGRiJ9LCJjb25maWciOnsibGlzdCI6MSwibmFtZSI6ImludGF2ZSJ9fSx7ImhpdGNoYW5jZV9vdmVycmlkZSI6MCwicHJlZGljdF9pbmQiOnRydWUsIm92ZXJuaWdodF9vZmZfZHRfaHMiOnRydWUsImhpdGNoYW5jZV9kZWZhdWx0IjowLCJoaXRjaGFuY2VfaW5fYWlyIjpmYWxzZSwib3Zlcm5pZ2h0X2JvZHlfeWF3X2ZpeCI6dHJ1ZSwib3Zlcm5pZ2h0X3Vuc2FmZV9yZWNoYXJnZSI6dHJ1ZSwiaGl0Y2hhbmNlX292ZXJyaWRlX2tleSI6WzEsMCwifiJdLCJvdmVybmlnaHRfZml4X2F1dG9zdG9wIjp0cnVlLCJwcmVkaWN0IjpbMCwwLCJ+Il0sInByZWRpY3RfY29sb3IiOiIjRkZGRkZGRkYiLCJoaWRlc2hvdHNfZml4Ijp0cnVlLCJoaXRjaGFuY2VfaW5kaWNhdG9yIjp0cnVlLCJvdmVybmlnaHRfbGNfZml4Ijp0cnVlLCJoaXRjaGFuY2VfaW5fYWlyX3ZhbCI6NTB9LHsidGFiIjoiTWlzYyIsInZpc3VhbHMiOnsibWFuYWdtZW50Ijp7InR5cGUiOlsiVmVsb2NpdHkiLCJ+Il0sInZhbCI6dHJ1ZX0sInNjb3BlX3NwZWVkIjoxMiwidmlld21vZGVsIjp7ImZvdiI6NjgsInBpdGNoIjowLCJ2YWwiOmZhbHNlLCJ5IjowLCJpbl9zY29wZSI6ZmFsc2UsInJvbGwiOjAsIm9wdGlvbnMiOlsifiJdLCJ5YXciOjAsInoiOjAsIngiOjB9LCJhaW1ib3RfbG9ncyI6eyJoaXQiOiIjRDNBMEJCRkYiLCJub3RpZnkiOnRydWUsIm1pc3MiOiIjRTE1MDUwRkYiLCJzdHlsZSI6Ik1pbmltYWwiLCJ2YWwiOnRydWV9LCJzY29wZV9jb2xvciI6IiMwMDAwMDBGRiIsIndhdGVybWFyayI6eyJwb3NpdGlvbiI6IkJvdHRvbSIsInZhbCI6dHJ1ZSwidHlwZSI6IlRleHQiLCJjb2xvcnMiOnsic2Vjb25kIjoiIzhGQzIxNUZGIiwiZmlyc3QiOiIjM0JEMEI2RkYifSwic3R5bGUiOiJEZWZhdWx0In0sInRyYWNlciI6ZmFsc2UsImRhbWFnZSI6eyJ0eXBlIjoiU21hbGwiLCJtb2RlIjoiQWx3YXlzIiwidmFsIjp0cnVlfSwicG9pbnRlcnMiOnsidHlwZSI6IkRlZmF1bHQiLCJ2YWwiOmZhbHNlfSwiem9vbSI6eyJmb3YiOjIwLCJ2YWwiOmZhbHNlLCJzcGVlZCI6MTB9LCJ0cmFjZXJfY29sb3IiOiIjOTZEMjFFRkYiLCJzY29wZV9wb3NpdGlvbiI6MTkwLCJjdXN0b21fc2NvcGUiOmZhbHNlLCJzY29wZV9vZmZzZXQiOjE1LCJzcGVjbGlzdCI6ZmFsc2UsInRoaXJkcGVyc29uIjp7ImRpc3RhbmNlIjo1MCwiY29sbGlzaW9uIjpmYWxzZSwidmFsIjp0cnVlfSwiYXNwZWN0X3JhdGlvIjp7InZhbHVlIjoxMzAsInZhbCI6dHJ1ZX0sImNyb3NzaGFpciI6eyJ0eXBlIjoibW9kZXJuIiwiY29sb3JzIjp7InNlY29uZCI6IiM4RkMyMTVGRiIsImZpcnN0IjoiIzNCRDBCNkZGIn0sInZhbCI6ZmFsc2UsIm1vZGVybiI6eyJtYWluIjoiI0I5QkVGRkZGIiwic3RhdGUiOiIjQjlCRUZGRkYiLCJrZXkiOiIjQjlCRUZGRkYiLCJ0cmFpbCI6IiNCOUJFRkZGRiJ9fSwiYmluZGxpc3QiOmZhbHNlfSwibWlzYyI6eyJmYXN0X2ZhbGxfaCI6WzEsMCwifiJdLCJjbGFudGFnIjp0cnVlLCJ0cmFzaHRhbGsiOnsibW9kZSI6WyJPbiBraWxsIiwifiJdLCJ2YWwiOnRydWV9LCJkdWNrX3NwZWVkIjp0cnVlLCJidXlib3QiOnsibmFkZXMiOlsiU21va2UiLCJNb2xvdG92IiwiSEUiLCJ+Il0sInNlY29uZCI6IkRlYWdsZVwvUjgiLCJvdGhlciI6WyJLZXZsYXIiLCJIZWxtZXQiLCJEZWZ1c2UgS2l0IiwiVGFzZXIiLCJ+Il0sInByaW0iOiJTU0ctMDgiLCJ2YWwiOnRydWV9LCJicmVha2VyIjp7InN1Ym1vZGUiOlsifiJdLCJtb2RlIjoiT2ZmIiwidmFsIjpmYWxzZX0sImNoYXJnZV9maXgiOnRydWUsImZhc3RfZmFsbCI6ZmFsc2UsImZhc3RfbGFkZGVyIjp0cnVlLCJmaWx0ZXIiOnRydWV9fSx7ImZyZWVzdGFuZF9iaW5kIjpbMSw2LCJ+Il0sImFudGlfYnJ1dGVfc3RhZ2VzIjo0LCJzZXR0aW5nc19jYXRlZ29yeSI6Ilx1MDAwYu6EoVxyIEdlbmVyYWwiLCJtYW51YWxfcmlnaHQiOlsxLDAsIn4iXSwiZGVmZW5zaXZlX3BpdGNoIjoiUmFuZG9tIiwic2FmZV9oZWFkIjpbIktuaWZlIG9uIEFpciArIEMiLCJUYXNlciBvbiBBaXIgKyBDIiwifiJdLCJhbnRpX2JydXRlX3JhbmdlIjozNSwiYW50aV9icnV0ZSI6ZmFsc2UsIm1hbnVhbF9yZXNldCI6WzEsMCwifiJdLCJhdm9pZF9zbGlkZXIiOjE3NSwiYnVpbGRlciI6W3siZW5hYmxlIjpmYWxzZSwicmFuZG9tIjowLCJib2R5X3NsaWRlciI6MCwiYm9keSI6Ik9mZiIsIm1vZCI6Ik9mZiIsIm9mZnNldCI6MCwiZGVsYXkiOjEsIm1vZF9kbSI6MCwieWF3X2xlZnQiOjAsInlhd19yaWdodCI6MCwieWF3X21vZGUiOjB9LHsiZW5hYmxlIjp0cnVlLCJyYW5kb20iOjUsImJvZHlfc2xpZGVyIjowLCJib2R5IjoiSml0dGVyIiwibW9kIjoiQ2VudGVyIiwib2Zmc2V0IjotOSwiZGVsYXkiOjIsIm1vZF9kbSI6NSwieWF3X2xlZnQiOi0zNSwieWF3X3JpZ2h0Ijo0NSwieWF3X21vZGUiOjF9LHsiZW5hYmxlIjp0cnVlLCJyYW5kb20iOjAsImJvZHlfc2xpZGVyIjowLCJib2R5IjoiT2ZmIiwibW9kIjoiQ2VudGVyIiwib2Zmc2V0IjowLCJkZWxheSI6MSwibW9kX2RtIjowLCJ5YXdfbGVmdCI6NSwieWF3X3JpZ2h0IjoyNSwieWF3X21vZGUiOjB9LHsiZW5hYmxlIjp0cnVlLCJyYW5kb20iOjIwLCJib2R5X3NsaWRlciI6MCwiYm9keSI6IkppdHRlciIsIm1vZCI6IkNlbnRlciIsIm9mZnNldCI6MCwiZGVsYXkiOjEsIm1vZF9kbSI6MTAsInlhd19sZWZ0IjotMjgsInlhd19yaWdodCI6MzIsInlhd19tb2RlIjoxfSx7ImVuYWJsZSI6dHJ1ZSwicmFuZG9tIjo1LCJib2R5X3NsaWRlciI6MCwiYm9keSI6IkppdHRlciIsIm1vZCI6IkNlbnRlciIsIm9mZnNldCI6MCwiZGVsYXkiOjEsIm1vZF9kbSI6MTAsInlhd19sZWZ0IjotMTMsInlhd19yaWdodCI6MTMsInlhd19tb2RlIjoxfSx7ImVuYWJsZSI6dHJ1ZSwicmFuZG9tIjo1LCJib2R5X3NsaWRlciI6MCwiYm9keSI6IkppdHRlciIsIm1vZCI6Ik9mZnNldCIsIm9mZnNldCI6MCwiZGVsYXkiOjQsIm1vZF9kbSI6MCwieWF3X2xlZnQiOi0xOSwieWF3X3JpZ2h0Ijo1MCwieWF3X21vZGUiOjF9LHsiZW5hYmxlIjp0cnVlLCJyYW5kb20iOjEzLCJib2R5X3NsaWRlciI6MCwiYm9keSI6IkppdHRlciIsIm1vZCI6IkNlbnRlciIsIm9mZnNldCI6MCwiZGVsYXkiOjMsIm1vZF9kbSI6MCwieWF3X2xlZnQiOi0yOCwieWF3X3JpZ2h0IjozMCwieWF3X21vZGUiOjF9LHsiZW5hYmxlIjp0cnVlLCJyYW5kb20iOjExLCJib2R5X3NsaWRlciI6MCwiYm9keSI6IkppdHRlciIsIm1vZCI6IkNlbnRlciIsIm9mZnNldCI6MCwiZGVsYXkiOjIsIm1vZF9kbSI6NywieWF3X2xlZnQiOi0yMywieWF3X3JpZ2h0IjozNywieWF3X21vZGUiOjF9LHsiZW5hYmxlIjp0cnVlLCJyYW5kb20iOjQ1LCJib2R5X3NsaWRlciI6MCwiYm9keSI6IkppdHRlciIsIm1vZCI6IkNlbnRlciIsIm9mZnNldCI6MCwiZGVsYXkiOjEsIm1vZF9kbSI6OSwieWF3X2xlZnQiOi0yOCwieWF3X3JpZ2h0IjozMCwieWF3X21vZGUiOjF9XSwiZmVhdHVyZXMiOlsiU2FmZSBoZWFkIiwiQXZvaWQgQmFja3N0YWIiLCJ+Il0sImRlZmVuc2l2ZV95YXciOiJSYW5kb20iLCJhbnRpX2JydXRlX3RyaWdnZXJzIjpbIn4iXSwiZGlyZWN0aW9uIjpbIkZyZWVzdGFuZCIsIk1hbnVhbHMiLCJ+Il0sIm1vZGUiOiJTZXR0aW5ncyIsIm1hbnVhbF9mb3J3YXJkIjpbMSwzOCwifiJdLCJtYW51YWxfbGVmdCI6WzEsMCwifiJdLCJkZWZlbnNpdmVfYWEiOnRydWUsImRlZmVuc2l2ZV9zdGF0ZSI6WyJBaXIiLCJ+Il0sImNvbmRpdGlvbiI6IkZyZWVzdGFuZCIsImFudGlfYnJ1dGVfY29vbGRvd24iOjYsImRlZmVuc2l2ZV9tb2RlIjpbIkRvdWJsZSBUYXAiLCJ+Il0sIm92ZXJyaWRlX3NwaW5uZXIiOlsiTm8gZW5lbWllcyIsIn4iXSwidGFyZ2V0cyI6IkF0IHRhcmdldHMifV0sInNjaGVtYSI6MiwicG9zaXRpb25zIjp7InZlbG9jaXR5Ijp7InkiOjk0LCJ4Ijo5MDB9LCJjcm9zc2hhaXIiOnsieSI6NTY5LCJ4Ijo5MzV9LCJwb2ludGVzIjp7InkiOjUyOSwieCI6MTAxMH0sImFpbWJvdF9sb2dzIjp7InkiOjc5NSwieCI6ODQwfSwic3BlY2xpc3QiOnsieSI6MzIwLCJ4Ijo0MjB9LCJ3YXRlcm1hcmsiOnsieSI6MTA1OCwieCI6OTYwfSwiYmluZHMiOnsieSI6MzgxLCJ4Ijo0MTB9LCJkYW1hZ2UiOnsieSI6NTI0LCJ4Ijo5NzB9LCJkZWZlbnNpdmUiOnsieSI6NDAwLCJ4Ijo5MDB9fX0=]]

local DEFAULT_CFG_NAME = "evildealers main"
local DEFAULT_CFG_DATA = [[eyJhYSI6eyJidWlsZGVyIjpbeyJlbmFibGUiOmZhbHNlLCJtb2QiOiJPZmYiLCJ5YXdfbW9kZSI6MCwieWF3X2xlZnQiOjAsIm1vZF9kbSI6MCwiYm9keV9zbGlkZXIiOjAsImxhYmVsIjoiICIsImRlbGF5IjoxLCJyYW5kb20iOjAsImJvZHkiOiJPZmYiLCJ5YXdfcmlnaHQiOjAsIm9mZnNldCI6MH0seyJlbmFibGUiOnRydWUsIm1vZCI6IkNlbnRlciIsInlhd19tb2RlIjoxLCJ5YXdfbGVmdCI6LTM1LCJtb2RfZG0iOjUsImJvZHlfc2xpZGVyIjowLCJsYWJlbCI6IiAiLCJkZWxheSI6MiwicmFuZG9tIjo1LCJib2R5IjoiSml0dGVyIiwieWF3X3JpZ2h0Ijo0NSwib2Zmc2V0IjotOX0seyJlbmFibGUiOnRydWUsIm1vZCI6IkNlbnRlciIsInlhd19tb2RlIjowLCJ5YXdfbGVmdCI6NSwibW9kX2RtIjowLCJib2R5X3NsaWRlciI6MCwibGFiZWwiOiIgIiwiZGVsYXkiOjEsInJhbmRvbSI6MCwiYm9keSI6Ik9mZiIsInlhd19yaWdodCI6MjUsIm9mZnNldCI6MH0seyJlbmFibGUiOnRydWUsIm1vZCI6IkNlbnRlciIsInlhd19tb2RlIjoxLCJ5YXdfbGVmdCI6LTI4LCJtb2RfZG0iOjEwLCJib2R5X3NsaWRlciI6MCwibGFiZWwiOiIgIiwiZGVsYXkiOjEsInJhbmRvbSI6MjAsImJvZHkiOiJKaXR0ZXIiLCJ5YXdfcmlnaHQiOjMyLCJvZmZzZXQiOjB9LHsiZW5hYmxlIjp0cnVlLCJtb2QiOiJDZW50ZXIiLCJ5YXdfbW9kZSI6MSwieWF3X2xlZnQiOi0xMywibW9kX2RtIjoxMCwiYm9keV9zbGlkZXIiOjAsImxhYmVsIjoiICIsImRlbGF5IjoxLCJyYW5kb20iOjUsImJvZHkiOiJKaXR0ZXIiLCJ5YXdfcmlnaHQiOjEzLCJvZmZzZXQiOjB9LHsiZW5hYmxlIjp0cnVlLCJtb2QiOiJPZmZzZXQiLCJ5YXdfbW9kZSI6MSwieWF3X2xlZnQiOi0xOSwibW9kX2RtIjowLCJib2R5X3NsaWRlciI6MCwibGFiZWwiOiIgIiwiZGVsYXkiOjQsInJhbmRvbSI6NSwiYm9keSI6IkppdHRlciIsInlhd19yaWdodCI6NTAsIm9mZnNldCI6MH0seyJlbmFibGUiOnRydWUsIm1vZCI6IkNlbnRlciIsInlhd19tb2RlIjoxLCJ5YXdfbGVmdCI6LTI4LCJtb2RfZG0iOjAsImJvZHlfc2xpZGVyIjowLCJsYWJlbCI6IiAiLCJkZWxheSI6MywicmFuZG9tIjoxMywiYm9keSI6IkppdHRlciIsInlhd19yaWdodCI6MzAsIm9mZnNldCI6MH0seyJlbmFibGUiOnRydWUsIm1vZCI6IkNlbnRlciIsInlhd19tb2RlIjoxLCJ5YXdfbGVmdCI6LTIzLCJtb2RfZG0iOjcsImJvZHlfc2xpZGVyIjowLCJsYWJlbCI6IiAiLCJkZWxheSI6MiwicmFuZG9tIjoxMSwiYm9keSI6IkppdHRlciIsInlhd19yaWdodCI6MzcsIm9mZnNldCI6MH0seyJlbmFibGUiOnRydWUsIm1vZCI6IkNlbnRlciIsInlhd19tb2RlIjoxLCJ5YXdfbGVmdCI6LTI4LCJtb2RfZG0iOjksImJvZHlfc2xpZGVyIjowLCJsYWJlbCI6IiAiLCJkZWxheSI6MSwicmFuZG9tIjo0NSwiYm9keSI6IkppdHRlciIsInlhd19yaWdodCI6MzAsIm9mZnNldCI6MH1dLCJzZXR0aW5ncyI6eyJmcmVlc3RhbmRfYmluZCI6ZmFsc2UsImFudGlfYnJ1dGVfc3RhZ2VzIjo0LCJzZXR0aW5nc19jYXRlZ29yeSI6Ilx1MDAwYu6EoVxyIEdlbmVyYWwiLCJtYW51YWxfcmlnaHQiOmZhbHNlLCJkZWZlbnNpdmVfcGl0Y2giOiJEZWZhdWx0Iiwic2FmZV9oZWFkIjpbIktuaWZlIG9uIEFpciArIEMiXSwiYW50aV9icnV0ZV9yYW5nZSI6MzUsImFudGlfYnJ1dGUiOmZhbHNlLCJtYW51YWxfcmVzZXQiOmZhbHNlLCJ0YXJnZXRzIjoiQXQgdGFyZ2V0cyIsImF2b2lkX3NsaWRlciI6MTc1LCJkZWZlbnNpdmVfYWEiOmZhbHNlLCJsYWJlbCI6IiAiLCJmZWF0dXJlcyI6WyJBdm9pZCBCYWNrc3RhYiJdLCJsYWJlbDEiOiIgIiwiYW50aV9icnV0ZV90cmlnZ2VycyI6e30sImRpcmVjdGlvbiI6WyJGcmVlc3RhbmQiLCJNYW51YWxzIl0sIm1vZGUiOiJCdWlsZGVyIiwibWFudWFsX2ZvcndhcmQiOmZhbHNlLCJkZWZlbnNpdmVfeWF3IjoiRGVmYXVsdCIsImNvbmRpdGlvbiI6IkZyZWVzdGFuZCIsImxhYmVsMiI6IiAiLCJkZWZlbnNpdmVfbW9kZSI6e30sImFudGlfYnJ1dGVfY29vbGRvd24iOjYsImRlZmVuc2l2ZV9zdGF0ZSI6e30sIm92ZXJyaWRlX3NwaW5uZXIiOlsiTm8gZW5lbWllcyJdLCJtYW51YWxfbGVmdCI6ZmFsc2V9fSwibWVudSI6W3siY29sb3JzIjp7ImZpcnN0IjoiIzNCRDBCNkZGIn0sImNvbmZpZyI6eyJsaXN0IjoxLCJuYW1lIjoiY2VsZXN0aWFsZmFuZzIifX0seyJoaXRjaGFuY2Vfb3ZlcnJpZGUiOjAsInByZWRpY3RfaW5kIjpmYWxzZSwib3Zlcm5pZ2h0X29mZl9kdF9ocyI6dHJ1ZSwiaGl0Y2hhbmNlX2RlZmF1bHQiOjAsImhpdGNoYW5jZV9pbl9haXIiOmZhbHNlLCJvdmVybmlnaHRfYm9keV95YXdfZml4Ijp0cnVlLCJvdmVybmlnaHRfdW5zYWZlX3JlY2hhcmdlIjp0cnVlLCJoaXRjaGFuY2Vfb3ZlcnJpZGVfa2V5IjpbMSwwLCJ+Il0sIm92ZXJuaWdodF9maXhfYXV0b3N0b3AiOnRydWUsInByZWRpY3QiOlsxLDAsIn4iXSwicHJlZGljdF9jb2xvciI6IiNGRkZGRkZGRiIsImhpZGVzaG90c19maXgiOnRydWUsImhpdGNoYW5jZV9pbmRpY2F0b3IiOmZhbHNlLCJvdmVybmlnaHRfbGNfZml4Ijp0cnVlLCJoaXRjaGFuY2VfaW5fYWlyX3ZhbCI6NTB9LHsidGFiIjoiTWlzYyIsInZpc3VhbHMiOnsibWFuYWdtZW50Ijp7InR5cGUiOlsiVmVsb2NpdHkiLCJ+Il0sInZhbCI6dHJ1ZX0sImNyb3NzaGFpciI6eyJ0eXBlIjoibW9kZXJuIiwiY29sb3JzIjp7InNlY29uZCI6IiM4RkMyMTVGRiIsImZpcnN0IjoiIzNCRDBCNkZGIn0sInZhbCI6ZmFsc2UsIm1vZGVybiI6eyJtYWluIjoiI0I5QkVGRkZGIiwic3RhdGUiOiIjQjlCRUZGRkYiLCJrZXkiOiIjQjlCRUZGRkYiLCJ0cmFpbCI6IiNCOUJFRkZGRiJ9fSwidGhpcmRwZXJzb24iOnsiZGlzdGFuY2UiOjUwLCJjb2xsaXNpb24iOmZhbHNlLCJ2YWwiOnRydWV9LCJhaW1ib3RfbG9ncyI6eyJoaXQiOiIjRDNBMEJCRkYiLCJub3RpZnkiOnRydWUsIm1pc3MiOiIjRTE1MDUwRkYiLCJzdHlsZSI6Ik1pbmltYWwiLCJ2YWwiOnRydWV9LCJzcGVjbGlzdCI6ZmFsc2UsIndhdGVybWFyayI6eyJwb3NpdGlvbiI6IkJvdHRvbSIsInZhbCI6dHJ1ZSwidHlwZSI6IlRleHQiLCJjb2xvcnMiOnsic2Vjb25kIjoiIzhGQzIxNUZGIiwiZmlyc3QiOiIjM0JEMEI2RkYifSwic3R5bGUiOiJEZWZhdWx0In0sInpvb20iOnsiZm92IjoyMCwidmFsIjpmYWxzZSwic3BlZWQiOjEwfSwidmlld21vZGVsIjp7ImZvdiI6NjgsInBpdGNoIjowLCJ2YWwiOmZhbHNlLCJ5IjowLCJpbl9zY29wZSI6ZmFsc2UsInJvbGwiOjAsIm9wdGlvbnMiOlsifiJdLCJ5YXciOjAsInoiOjAsIngiOjB9LCJhc3BlY3RfcmF0aW8iOnsidmFsdWUiOjEzMCwidmFsIjp0cnVlfSwiZGFtYWdlIjp7InR5cGUiOiJTbWFsbCIsIm1vZGUiOiJBbHdheXMiLCJ2YWwiOnRydWV9LCJwb2ludGVycyI6eyJ0eXBlIjoiRGVmYXVsdCIsInZhbCI6ZmFsc2V9LCJiaW5kbGlzdCI6ZmFsc2V9LCJtaXNjIjp7ImZhc3RfZmFsbF9oIjpbMSwwLCJ+Il0sImNsYW50YWciOnRydWUsInRyYXNodGFsayI6eyJtb2RlIjpbIk9uIGtpbGwiLCJ+Il0sInZhbCI6ZmFsc2V9LCJkdWNrX3NwZWVkIjp0cnVlLCJidXlib3QiOnsibmFkZXMiOlsiU21va2UiLCJ+Il0sInNlY29uZCI6IkRlYWdsZVwvUjgiLCJvdGhlciI6WyJLZXZsYXIiLCJ+Il0sInByaW0iOiJTU0ctMDgiLCJ2YWwiOmZhbHNlfSwiYnJlYWtlciI6eyJzdWJtb2RlIjpbIn4iXSwibW9kZSI6Ik9mZiIsInZhbCI6ZmFsc2V9LCJjaGFyZ2VfZml4Ijp0cnVlLCJmYXN0X2ZhbGwiOmZhbHNlLCJmYXN0X2xhZGRlciI6dHJ1ZSwiZmlsdGVyIjp0cnVlfX0seyJmcmVlc3RhbmRfYmluZCI6WzEsMTgsIn4iXSwiYW50aV9icnV0ZV9zdGFnZXMiOjQsInNldHRpbmdzX2NhdGVnb3J5IjoiXHUwMDBi7oShXHIgR2VuZXJhbCIsIm1hbnVhbF9yaWdodCI6WzEsMCwifiJdLCJkZWZlbnNpdmVfcGl0Y2giOiJEZWZhdWx0Iiwic2FmZV9oZWFkIjpbIktuaWZlIG9uIEFpciArIEMiLCJ+Il0sImFudGlfYnJ1dGVfcmFuZ2UiOjM1LCJhbnRpX2JydXRlIjpmYWxzZSwibWFudWFsX3Jlc2V0IjpbMSwwLCJ+Il0sImF2b2lkX3NsaWRlciI6MTc1LCJidWlsZGVyIjpbeyJlbmFibGUiOmZhbHNlLCJyYW5kb20iOjAsImJvZHlfc2xpZGVyIjowLCJib2R5IjoiT2ZmIiwibW9kIjoiT2ZmIiwib2Zmc2V0IjowLCJkZWxheSI6MSwibW9kX2RtIjowLCJ5YXdfbGVmdCI6MCwieWF3X3JpZ2h0IjowLCJ5YXdfbW9kZSI6MH0seyJlbmFibGUiOnRydWUsInJhbmRvbSI6NSwiYm9keV9zbGlkZXIiOjAsImJvZHkiOiJKaXR0ZXIiLCJtb2QiOiJDZW50ZXIiLCJvZmZzZXQiOi05LCJkZWxheSI6MiwibW9kX2RtIjo1LCJ5YXdfbGVmdCI6LTM1LCJ5YXdfcmlnaHQiOjQ1LCJ5YXdfbW9kZSI6MX0seyJlbmFibGUiOnRydWUsInJhbmRvbSI6MCwiYm9keV9zbGlkZXIiOjAsImJvZHkiOiJPZmYiLCJtb2QiOiJDZW50ZXIiLCJvZmZzZXQiOjAsImRlbGF5IjoxLCJtb2RfZG0iOjAsInlhd19sZWZ0Ijo1LCJ5YXdfcmlnaHQiOjI1LCJ5YXdfbW9kZSI6MH0seyJlbmFibGUiOnRydWUsInJhbmRvbSI6MjAsImJvZHlfc2xpZGVyIjowLCJib2R5IjoiSml0dGVyIiwibW9kIjoiQ2VudGVyIiwib2Zmc2V0IjowLCJkZWxheSI6MSwibW9kX2RtIjoxMCwieWF3X2xlZnQiOi0yOCwieWF3X3JpZ2h0IjozMiwieWF3X21vZGUiOjF9LHsiZW5hYmxlIjp0cnVlLCJyYW5kb20iOjUsImJvZHlfc2xpZGVyIjowLCJib2R5IjoiSml0dGVyIiwibW9kIjoiQ2VudGVyIiwib2Zmc2V0IjowLCJkZWxheSI6MSwibW9kX2RtIjoxMCwieWF3X2xlZnQiOi0xMywieWF3X3JpZ2h0IjoxMywieWF3X21vZGUiOjF9LHsiZW5hYmxlIjp0cnVlLCJyYW5kb20iOjUsImJvZHlfc2xpZGVyIjowLCJib2R5IjoiSml0dGVyIiwibW9kIjoiT2Zmc2V0Iiwib2Zmc2V0IjowLCJkZWxheSI6NCwibW9kX2RtIjowLCJ5YXdfbGVmdCI6LTE5LCJ5YXdfcmlnaHQiOjUwLCJ5YXdfbW9kZSI6MX0seyJlbmFibGUiOnRydWUsInJhbmRvbSI6MTMsImJvZHlfc2xpZGVyIjowLCJib2R5IjoiSml0dGVyIiwibW9kIjoiQ2VudGVyIiwib2Zmc2V0IjowLCJkZWxheSI6MywibW9kX2RtIjowLCJ5YXdfbGVmdCI6LTI4LCJ5YXdfcmlnaHQiOjMwLCJ5YXdfbW9kZSI6MX0seyJlbmFibGUiOnRydWUsInJhbmRvbSI6MTEsImJvZHlfc2xpZGVyIjowLCJib2R5IjoiSml0dGVyIiwibW9kIjoiQ2VudGVyIiwib2Zmc2V0IjowLCJkZWxheSI6MiwibW9kX2RtIjo3LCJ5YXdfbGVmdCI6LTIzLCJ5YXdfcmlnaHQiOjM3LCJ5YXdfbW9kZSI6MX0seyJlbmFibGUiOnRydWUsInJhbmRvbSI6NDUsImJvZHlfc2xpZGVyIjowLCJib2R5IjoiSml0dGVyIiwibW9kIjoiQ2VudGVyIiwib2Zmc2V0IjowLCJkZWxheSI6MSwibW9kX2RtIjo5LCJ5YXdfbGVmdCI6LTI4LCJ5YXdfcmlnaHQiOjMwLCJ5YXdfbW9kZSI6MX1dLCJmZWF0dXJlcyI6WyJBdm9pZCBCYWNrc3RhYiIsIn4iXSwiZGVmZW5zaXZlX3lhdyI6IkRlZmF1bHQiLCJhbnRpX2JydXRlX3RyaWdnZXJzIjpbIn4iXSwiZGlyZWN0aW9uIjpbIkZyZWVzdGFuZCIsIk1hbnVhbHMiLCJ+Il0sIm1vZGUiOiJCdWlsZGVyIiwibWFudWFsX2ZvcndhcmQiOlsxLDM4LCJ+Il0sIm1hbnVhbF9sZWZ0IjpbMSwwLCJ+Il0sImRlZmVuc2l2ZV9hYSI6ZmFsc2UsImRlZmVuc2l2ZV9zdGF0ZSI6WyJ+Il0sImNvbmRpdGlvbiI6IkZyZWVzdGFuZCIsImFudGlfYnJ1dGVfY29vbGRvd24iOjYsImRlZmVuc2l2ZV9tb2RlIjpbIn4iXSwib3ZlcnJpZGVfc3Bpbm5lciI6WyJObyBlbmVtaWVzIiwifiJdLCJ0YXJnZXRzIjoiQXQgdGFyZ2V0cyJ9XSwic2NoZW1hIjoyLCJwb3NpdGlvbnMiOnsidmVsb2NpdHkiOnsieSI6OTQsIngiOjkwMH0sImNyb3NzaGFpciI6eyJ5Ijo1NjksIngiOjkzNX0sInBvaW50ZXMiOnsieSI6NTI5LCJ4IjoxMDEwfSwiYWltYm90X2xvZ3MiOnsieSI6Nzk1LCJ4Ijo4NDB9LCJzcGVjbGlzdCI6eyJ5IjozMjAsIngiOjQyMH0sIndhdGVybWFyayI6eyJ5IjoxMDU4LCJ4Ijo5NjB9LCJiaW5kcyI6eyJ5IjozODEsIngiOjQxMH0sImRhbWFnZSI6eyJ5Ijo1MjQsIngiOjk3MH0sImRlZmVuc2l2ZSI6eyJ5Ijo0MDAsIngiOjkwMH19fQ==]]


local function ensure_default_config()
    if type(data) ~= "table" then
        return
    end
    data.configs = data.configs or {}
    if data.configs[DEFAULT_CFG_NAME] ~= DEFAULT_CFG_DATA then
        data.configs[DEFAULT_CFG_NAME] = DEFAULT_CFG_DATA
        database.write(kate, data)
    end
end

_G.PRIORACLUB_ENABLED = true

local function guarded_event(fn, allow_when_disabled)
    return function(...)
        if _G.PRIORACLUB_ENABLED == false and not allow_when_disabled then
            return
        end
        return fn(...)
    end
end

if not data then 
    data = {
        configs = {},
        statx = {
            selfmiss = 0,
            playtime = 0,
            load = 1,
            kill = 0
        }
    }

    database.write(kate, data)
end 

if not data.statx.selfmiss then 
    data.statx.selfmiss = 0
end

if not data.statx.load then 
    data.statx.load = 0
end

if not data.statx.kill then 
    data.statx.kill = 0
end

if not data.statx.playtime then 
    data.statx.playtime = 0
end

ensure_default_config()

data.statx.load = data.statx.load + 1

local raw_print = _G.print

local function console_print(message)
    local text = tostring(message or ""):lower()

    if text:find("error", 1, true)
        or text:find("failed", 1, true)
        or text:find("invalid", 1, true)
        or text:find("not found", 1, true)
        or text:find("broken", 1, true)
        or text:find("missing", 1, true)
    then
        raw_print(message)
    end
end

defer(function()
    database.write(kate, data)
end)

-- Bullet tracer
local tracer_queue = {}

-- Custom scope
local scope_alpha = 0

game = {
    me = nil,
    cmd = nil,
    origin = nil,
    using = false,
    alive = false,
    target = nil,
    velocity = 0,
    movetype = 0,
    press_left = false,
    charged = false,
    scope = {
        open = false,
        anim = 0,
    }
}

local extra, animate = {}, {
    tbl = {},
    pulse = 0.0,

    string = function(self, name, text, speed)
        local speed = speed or 0.15

        if self.tbl[name] == nil then
            self.tbl[name] = {
                target_text = text,
                current_text = "",
                fraction = 0
            }
        end

        local state = self.tbl[name]

        if state.target_text ~= text then
            state.target_text = text
        end

        local diff = (state.current_text == state.target_text and -1) or (state.current_text ~= state.target_text and 1)

        if diff == 1 then
            state.fraction = math.min(1, state.fraction + globals.frametime() / speed)
        elseif diff == -1 then
            state.fraction = math.max(0, state.fraction - globals.frametime() / speed)
        end

        local animated_text = string.interval(state.current_text, state.target_text, state.fraction)
        
        if state.fraction >= 1 then
            state.current_text = state.target_text
        end

        return animated_text
    end,
    
    lerp = function(start, endd, speed, align, typed)
        if start == nil or endd == nil then
            return endd or start or 0
        end
        local fps = globals.frametime()
        local complete
        
        if typed and typed:find("near") then
            local step = (speed * 50) * fps

            if start < endd then
                complete = math.min(start + step, endd)
            else
                complete = math.max(start - step, endd)
            end
        else
            complete = start + (endd - start) * fps * (speed or 8)
        end
        
        return math.abs(endd - complete) < (align or 0.01) and endd or complete
    end,

    new_lerp = function(self, name, value, speed, floor)
        if self.tbl[name] == nil then
            self.tbl[name] = value
        end
            
        local animation = self.lerp(self.tbl[name], value, speed)
    
        self.tbl[name] = animation
    
        local toret = self.tbl[name]

        return floor and math.floor(toret) or toret
    end,

    get = function(name)
        return self.tbl[name]
    end 
}

inition()

local helper = {
    command = function(cmd)
        if game.alive then 
            local tick = entity.get_prop(game.me, 'm_nTickBase')
            local latency = client.latency()
            local shift = math.floor(tick - globals.tickcount() - 3 - toticks(latency) * .5 + .5 * (latency * 10))
    
            local wanted = -14 + (refs.rage.dotap.lag[1]:get() - 1) + 3
    
            game.charged = shift <= wanted
            game.using = cmd.in_use == 1
            game.cmd = cmd
        end
    end,

    net_update_end = function()
        if (globals.tickcount() % 2 == 0) then 
            return 
        end

        game.me = entity.get_local_player()
        game.alive = game.me ~= nil and entity.is_alive(game.me)
        game.press_left = client.key_state(0x01) == true

        if game.alive then 
            local vl = entity.get_prop(game.me, "m_vecVelocity")

            game.movetype = entity.get_prop(game.me, "m_MoveType")
            game.origin = entity.get_origin(game.me)
            game.target = client.current_threat()
            game.velocity = vector(vl):length2d()
            game.scope.open = entity.get_prop(game.me, "m_bIsScoped") == 1
        end
    end,

    playerdeath = function(e)
        local victim = client.userid_to_entindex(e.userid)
        local attacker = client.userid_to_entindex(e.attacker) 

        if attacker == game.me and victim ~= game.me then 
            data.statx.kill = data.statx.kill + 1
            session.kills = session.kills + 1
        end
        if victim == game.me then
            session.deaths = session.deaths + 1
        end
    end,

    render = function()
        animate.pulse = math.sin(globals.realtime() * 2) * 0.5 + 0.5
        data.statx.playtime = data.statx.playtime + 1
    end
}

callback.net_update_end:set(helper.net_update_end)
callback.player_death:set(helper.playerdeath)
callback.setup_command:set(helper.command)

local clr = {
    tbl = {},

    rgb = function(r, g, b, a)
        local color = {r = r, g = g, b = b, a = a or 255}
        
        setmetatable(color, {
            __index = {
                default = function(self)
                    return self.r, self.g, self.b, self.a
                end,

                hex = function(self, prefix)
                    return (prefix and "\a" or "") .. string.format("%02x%02x%02x", self.r, self.g, self.b)
                end,

                hexa = function(self, prefix)
                    return (prefix and "\a" or "") .. string.format("%02x%02x%02x%02x", self.r, self.g, self.b, self.a)
                end,

                alphen = function(self, number)
                    self.a = math.clamp(number, 0, 255)
                    return self
                end
            }
        })
        
        return color
    end, -- clr:lerp
    
    lerp = function(self, name, value, speed) 
        local target_color = { value.r or 255, value.g or 255, value.b or 255, value.a or 255 }
        
        if not self.tbl[name] then
            self.tbl[name] = { target_color[1], target_color[2], target_color[3], target_color[4]}
        end
        
        local result = {}
        
        for i = 1, 4 do
            result[i] = animate.lerp(self.tbl[name][i], target_color[i], speed)
            self.tbl[name][i] = result[i]
        end
        
        return self.rgb(result[1], result[2], result[3], result[4])
    end,

    gradient = function(self, text, color1, color2, speed)
        local result = {}
        local time = globals.curtime()
        
        for i = 1, #text do
            local iter = (i - 1)/(#text - 1) + time * (speed or 1)
            local progress = math.abs(math.cos(iter))
            
            local r = color1.r + (color2.r - color1.r) * progress
            local g = color1.g + (color2.g - color1.g) * progress
            local b = color1.b + (color2.b - color1.b) * progress
            local a = color1.a + (color2.a - color1.a) * progress
            
            table.insert(result, self.rgb(r, g, b, a):hexa(true))
            table.insert(result, text:sub(i, i))
        end
        
        return table.concat(result)
    end
}

local accent = {
    clr.rgb(59, 208, 182, 255),
    clr.rgb(143, 194, 21, 255)
}
local accent_wm = {
    clr.rgb(59, 208, 182, 255),
    clr.rgb(143, 194, 21, 255)
}

clr.white = clr.rgb(255, 255, 255)
clr.gray = clr.rgb(190, 190, 190)

local util = {
    format = {
        time = function(seconds)
            local total = tonumber(seconds) or 0
            local h = math.floor(total / 3600)
            local m = math.floor((total % 3600) / 60)
            local s = math.floor(total % 60)
            return string.format("%02d:%02d:%02d", h, m, s)
        end,
        yaw = function(angle)
            local a = (tonumber(angle) or 0) % 360
            if a > 180 then
                a = a - 360
            end
            return a
        end
    },
    state = {
        get = function()
            local lp = entity.get_local_player()
            if not lp or not entity.is_alive(lp) then
                return "idle"
            end

            local vx, vy = entity.get_prop(lp, "m_vecVelocity")
            local flags = entity.get_prop(lp, "m_fFlags")
            local velocity = math.sqrt((vx or 0) ^ 2 + (vy or 0) ^ 2)
            local groundcheck = bit.band(flags or 0, 1) == 1
            local jumpcheck = bit.band(flags or 0, 1) == 0 or (game.cmd and game.cmd.in_jump == 1)
            local ducked = (entity.get_prop(lp, "m_flDuckAmount") or 0) > 0.7
            local duckcheck = ducked or refs.rage.duck[1]:get()
            local slowwalk_key = refs.aa.other.slow[1]:get() and refs.aa.other.slow[1]:get_hotkey()
            local freestand = refs.aa.angles.freestand:get() and refs.aa.angles.freestand:get_hotkey()

            if groundcheck and freestand then
                return "freestand"
            elseif jumpcheck and duckcheck then
                return "air+c"
            elseif jumpcheck then
                return "air"
            elseif duckcheck and velocity > 10 then
                return "crouch+move"
            elseif duckcheck and velocity < 10 then
                return "crouch"
            elseif groundcheck and slowwalk_key and velocity > 10 then
                return "walk"
            elseif groundcheck and velocity > 5 then
                return "run"
            elseif groundcheck and velocity < 5 then
                return "stand"
            end

            return "global"
        end
    }
}

local render = {}
do
    local function rounded_rect(x, y, w, h, radius, r, g, b, a)
        local rad = math.min(radius or 0, math.floor(math.min(w, h) / 2))
        if rad <= 0 then
            renderer.rectangle(x, y, w, h, r, g, b, a)
            return
        end
        renderer.rectangle(x + rad, y, w - rad * 2, h, r, g, b, a)
        renderer.rectangle(x, y + rad, rad, h - rad * 2, r, g, b, a)
        renderer.rectangle(x + w - rad, y + rad, rad, h - rad * 2, r, g, b, a)
        renderer.circle(x + rad, y + rad, r, g, b, a, rad, 180, 0.25)
        renderer.circle(x + w - rad, y + rad, r, g, b, a, rad, 90, 0.25)
        renderer.circle(x + w - rad, y + h - rad, r, g, b, a, rad, 0, 0.25)
        renderer.circle(x + rad, y + h - rad, r, g, b, a, rad, 270, 0.25)
    end

    function render.rect(x, y, w, h, clr1, radius)
        local r1, g1, b1, a1 = unpack(clr1)
        rounded_rect(x, y, w, h, radius or 0, r1, g1, b1, a1)
    end

    function render.rectangle(x, y, w, h, r, g, b, a)
        renderer.rectangle(x, y, w, h, r, g, b, a)
    end

    function render.outline(x, y, w, h, clr1, radius, thickness)
        local r1, g1, b1, a1 = unpack(clr1)
        local t = thickness or 1
        render.rect(x, y, w, t, {r1, g1, b1, a1}, radius)
        render.rect(x, y + h - t, w, t, {r1, g1, b1, a1}, radius)
        render.rect(x, y, t, h, {r1, g1, b1, a1}, radius)
        render.rect(x + w - t, y, t, h, {r1, g1, b1, a1}, radius)
    end

    function render.gradient(x, y, w, h, clr1, clr2)
        local r1, g1, b1, a1 = unpack(clr1)
        local r2, g2, b2, a2 = unpack(clr2)
        if renderer.gradient then
            renderer.gradient(x, y, w, h, r1, g1, b1, a1, r2, g2, b2, a2, true)
        else
            renderer.rectangle(x, y, w, h, r1, g1, b1, a1)
        end
    end

    function render.text(x, y, r, g, b, a, font, text)
        renderer.text(x, y, r, g, b, a, font or "", 0, text or "")
    end

    function render.measures(flag, text)
        local f = flag or ""
        local t = text or ""
        local w, h = renderer.measure_text(f, t)
        return {w = w or 0, h = h or 0, text = t, flag = f}
    end

    function render.side_v(x, y, w, h, clr1, radius)
        render.rect(x, y, w, h, clr1, radius or 0)
    end

    function render.triangle(x1, y1, x2, y2, x3, y3, r, g, b, a)
        renderer.triangle(x1, y1, x2, y2, x3, y3, r, g, b, a)
    end

    function render.blur(x, y, w, h)
        if surface and surface.blur then
            surface.blur(x, y, w, h)
        elseif renderer.blur then
            renderer.blur(x, y, w, h)
        end
    end
end

local draggable = {
    items = {},
    active = nil,
    input_locked = false
}

function draggable:new(name, x, y, opts)
    local obj = {
        name = name,
        x = x or 0,
        y = y or 0,
        w = 0,
        h = 0,
        alpha = 1,
        round = opts and opts.round or 0,
        border = opts and opts.border or nil,
        align = opts and opts.align or nil
    }
    self.items[name] = obj
    return setmetatable(obj, {__index = self})
end

function draggable:release(w, h)
    self.w = w or self.w or 0
    self.h = h or self.h or 0

    if not pui.menu_open or self.resizing or self.input_locked then
        return
    end

    local screen_w, screen_h = client.screen_size()

    local mouse_x, mouse_y = ui.mouse_position()
    local in_box = mouse_x >= self.x and mouse_x <= self.x + self.w and mouse_y >= self.y and mouse_y <= self.y + self.h

    if game.press_left and in_box and (draggable.active == nil or draggable.active == self) then
        if draggable.active ~= self then
            draggable.active = self
            self.drag_dx = mouse_x - self.x
            self.drag_dy = mouse_y - self.y
        end
        self.x = mouse_x - (self.drag_dx or 0)
        self.y = mouse_y - (self.drag_dy or 0)
        if screen_w and screen_h then
            self.x = math.clamp(self.x, 0, screen_w - self.w)
            self.y = math.clamp(self.y, 0, screen_h - self.h)
        end
    elseif not game.press_left and draggable.active == self then
        draggable.active = nil
    end
end

function draggable:part()
    return
end

function draggable:is_dragging()
    return self.active ~= nil
end

function draggable:export()
    local out = {}
    for name, obj in pairs(self.items) do
        local entry = {x = obj.x, y = obj.y}
        if type(obj.user_w) == "number" then
            entry.w = obj.user_w
        end
        if type(obj.user_h) == "number" then
            entry.h = obj.user_h
        end
        out[name] = entry
    end
    return out
end

function draggable:import(positions)
    if type(positions) ~= "table" then
        return
    end
    for name, pos in pairs(positions) do
        local obj = self.items[name]
        if obj and type(pos) == "table" then
            if type(pos.x) == "number" then
                obj.x = pos.x
            end
            if type(pos.y) == "number" then
                obj.y = pos.y
            end
            if type(pos.w) == "number" then
                obj.user_w = pos.w
            end
            if type(pos.h) == "number" then
                obj.user_h = pos.h
            end
        end
    end
end

function draggable:lock_input()
    self.input_locked = true
end

function draggable:unlock_input()
    self.input_locked = false
end

local antiaim_enabled = true

local antiaim_cond = {"Global", "Stand", "Walk", "Run", "Air", "Air+C", "Crouch", "Crouch+Move", "Freestand"}

local group = {
    pui.group("AA", "anti-aimbot angles"),
    pui.group("AA", "Fake lag"),
    pui.group("AA", "Other")
}

local icon_map = {
    ["Ragebot"] = "",
    ["Anti-aim"] = "",
    ["Visuals"] = "",
    ["Misc"] = "",
    ["Configs"] = "",
    ["Crosshair indicator"] = "",
    ["Damage indicator"] = "",
    ["Animate zoom"] = "",
    ["Pointers"] = "",
    ["Managment"] = "",
    ["Watermark"] = "",
    ["Spectators"] = "",
    ["Binds"] = "",
    ["Logs"] = "",
    ["Aimbot logs"] = "",
    ["Spectator list"] = "",
    ["Force aspect ratio"] = "",
    ["Hit chance in air"] = "",
    ["Hitchance indicator"] = "",
    ["Hotkey list"] = "",
    ["Hideshots fix"] = "",
    ["Predict indicator"] = "",
    ["Predict"] = "",
    ["Unsafe charge"] = "",
    ["Unlock duck speed"] = "",
    ["Auto discharge fall"] = "",
    ["Fast ladder"] = "",
    ["Defensive fix"] = "",
    ["Fast shoot"] = "",
    ["Animation breaker"] = "",
    ["Automatic purchase"] = "",
    ["Clantag"] = "",
    ["Trashtalk"] = "",
    ["Console filter"] = "",
    ["Viewmodel"] = "",
    ["Thirdperson"] = "",
    ["Damage"] = "",
    ["Crosshair"] = "",
    ["Other"] = "",
    ["Home"] = "",
}

local function iconize_label(label) return label end

local option_icon_map = {
    ["General"] = "",
    ["Manuals"] = "",
    ["Safety"] = "",
    ["Defensive"] = "",
    
}

local function iconize_option(label) return label end

local function wrap_group_checkbox(g)
    local orig = g.checkbox
    if not orig then
        return
    end
    g.checkbox = function(self, label, ...)
        return orig(self, iconize_label(label), ...)
    end
end

local function wrap_group_label(g)
    local orig = g.label
    if not orig then
        return
    end
    g.label = function(self, label, ...)
        if type(label) ~= "string" then
            return orig(self, label, ...)
        end
        if label:gsub("%s+", "") == "" then
            return orig(self, label, ...)
        end
        return orig(self, iconize_label(label), ...)
    end
end

for i = 1, #group do
    wrap_group_checkbox(group[i])
    wrap_group_label(group[i])
end

local ifc = {
    hide = function(visible)
        pui.traverse(refs.aa, function(ac)
            ac:set_visible(visible)
        end)
    end,
    space = function(self, group)
        return group:label("\n")
    end,
    header = function(self, tbl, group, key, icon)
        tbl[#tbl + 1] = self:space(group)
        tbl[#tbl + 1] = group:label(iconize_label(key) .. (icon and "    \f<v>"..icon or ""))
        tbl[#tbl + 1] = self:space(group)
    end,
    hidden = function(parent, callback)
        parent = (parent.__type == "pui::element") and {parent} or parent
        
        local elements, enable = callback(parent[1])
        
        for _, element in ipairs(elements) do
            if element and element.depend then
                element:depend({parent[1], enable})
            end
        end
        
        elements.val = parent[1]
        elements.enabled = enable
        
        return elements
    end,
    init = function(self)
        local tabs = {
            menu = {"Home", "Anti-aim", "Other", "Configs"},
            home = {"Socials"},
            other = {"Visuals", "Misc"},
            aa_other = {"Settings", "Binds"},
            builder = {"Builder", "Defensive"}
        }

        pui.macros = {
            red = clr.rgb(180,0,0):hexa(true),
            gray = clr.rgb(70,70,70):hexa(true),
            yell = clr.rgb(182, 182, 101):hexa(true),
            hex1 = accent[1]:hex(),
            hex2 = accent[2]:hex(),
            v = accent[1]:hexa(true)
        }
        pui.macros.m = pui.macros.v.."\r"

        menu = { -- @flag153 @flag154
            tab_label = group[1]:label(" "),
            banner = group[1]:label("PrioraClub"),
            tab = group[1]:combobox("\nmenu-tab", tabs.menu),
            
            space = self:space(group[1]),

            home = {
                colors = {
                    first = group[1]:color_picker("\nmenu-first-clr", 59, 208, 182)
                },

                other = {
                    space = self:space(group[3]),

                    info = {},
                    discord_btn = group[3]:button("\f<v>\r Discord.gg"),

                    stats = {}
                }
            },
            configs = {
                list = group[1]:listbox("\nlist-config", {}),
                name = group[1]:textbox("\nname-config"),
                save = group[1]:button("\f<v>\r  Save"),
                load = group[1]:button("\f<v>\r  Load"),
                import = group[1]:button("\f<v>\r  Import from clipboard"),
                export = group[1]:button(" Export in clipboard"),
                delete = group[1]:button("\f<red>  Delete"),
            },
            other = {
                tab = group[1]:combobox("\ntab-other", tabs.other),
                space = self:space(group[1]),

                visuals = {
                    crosshair = self.hidden(group[1]:checkbox("Crosshair indicator"), function(val)
                        local style = group[1]:combobox("\ncrosshair-style", {"Default", "Modern"}):depend({val, true})
                        return {
                            style = style,
                            glow_color = group[1]:color_picker("\ncrosshair-crackedwings-color", 215, 114, 44, 255):depend({val, true}, {style, "Modern"}),
                            colors = {},
                            modern = {}
                        }
                    end),

                    custom_scope = self.hidden(group[1]:checkbox("Custom Scope"), function(val)
                        return {
                            color = group[1]:color_picker("\ncustom-scope-color", 185, 190, 255, 255):depend({val, true}),
                            invert = group[1]:checkbox("\nInvert"):depend({val, true}),
                            exclude = group[1]:multiselect("\nExclude", {"Left", "Right", "Top", "Bottom"}):depend({val, true}),
                            gap = group[1]:slider("\nScope gap", 0, 100, 10, true, "x"):depend({val, true}),
                            size = group[1]:slider("\nScope size", 5, 200, 20, true, "w"):depend({val, true})
                        }
                    end),

                    aimbot_logs = self.hidden(group[1]:checkbox("Aimbot logs"), function(val)
                        local notify = group[1]:checkbox("\vAimbot logs\r ~ notify output"):depend({val, true})
                        return {
                            notify = notify
                        }
                    end),

                    spectators = self.hidden(group[1]:checkbox("Spectator list"), function(val)
                        return {
                            header = group[1]:checkbox("\nHeader"):depend({val, true})
                        }
                    end),

                    quick_peek_marker = self.hidden(group[1]:checkbox("Custom quick peek"), function(val)
                        return {
                            color = group[1]:color_picker("\nQuick peek marker color", 190, 48, 118, 155):depend({val, true}),
                            radius = group[1]:slider("Marker radius", 12, 40, 24, true, "u"):depend({val, true})
                        }
                    end),

                    movement_dna = group[1]:checkbox("Enemy Movement DNA"),

                    
                    
                    
                    
                    zoom = self.hidden(group[1]:checkbox("Animate zoom"), function(val)
                        return {
                            fov = group[1]:slider("\nzoom-fov", 5, 50, 20, true, "+F"):depend({val, true}),
                            speed = group[1]:slider("\nzoom-speed", 10, 30, 10, true, "s", 0.1):depend({val, true})
                        }
                    end),
                    pointers = self.hidden(group[1]:checkbox("Pointers"), function(val) -- @flag155
                        return {
                            type = group[1]:combobox("\npointers-sett", {"Default", "TeamSkeet", "Small"}):depend({val, true}),
                            color = group[1]:color_picker("\npointers-color", 59, 208, 182, 255):depend({val, true}),
                            color2 = group[1]:color_picker("\npointers-color2", 143, 194, 21, 255):depend({val, true})
                        }
                    end),
                    tracer = group[1]:checkbox("Bullet tracers"),
                    tracer_color = group[1]:color_picker("\ntracer-color", 150, 210, 30, 255),
                    hitmarker = group[1]:checkbox("3D Hitmarker"),
                    hitmarker_color = group[1]:color_picker("\nhitmarker-color", 255, 255, 255, 255),
                    hitmarker_size = group[1]:slider("\nHitmarker size", 1, 15, 4, true, ""),
                    hitmarker_duration = group[1]:slider("Hitmarker duration", 1, 5, 3, true, "s"),
                    kill_particles = group[1]:checkbox("Kill particles"),
                    kill_particles_color = group[1]:color_picker("\nkill-particles-color", 235, 245, 255, 255),
                    kill_particles_amount = group[1]:slider("\nParticle amount", 6, 30, 18, true, ""),
                    kill_particles_duration = group[1]:slider("Particle duration", 1, 4, 2, true, "s"),
                    aspect_ratio = self.hidden(group[1]:checkbox("Force aspect ratio"), function(val)
                        return {
                            value = group[1]:slider("\nAspect ratio", 0, 200, 100, true, "%"):depend({val, true})
                        }
                    end),
                    
                    
                    space = self:space(group[1]),

                    managment = self.hidden(group[1]:checkbox("Managment"), function(val)
                        local modes = group[1]:multiselect("\nmanagment-sett", {"Velocity", "Defensive"}):depend({val, true})

                        return {
                            type = modes
                        }
                    end),
                    keybinds = self.hidden(group[1]:checkbox("Keybind list"), function(val)
                        local toggle_theme = group[1]:checkbox("Toggle theme"):depend({val, true})
                        return {
                            toggle_theme = toggle_theme
                        }
                    end),
                    watermark = self.hidden(group[1]:checkbox("Watermark"), function(val) -- flag@152
                        local mode = group[1]:combobox("\nwater-mode", {"Text"}):depend({val, true})
                        local style = group[1]:combobox("Text style", {"Modern", "Wings Modern", "Branded", "Default", "Alternative"}):depend({val, true}, {mode, "Text"})
                        local position = group[1]:combobox("Watermark Position", {"Left", "Right", "Bottom"}):depend({val, true}, {mode, "Text"}, {style, "Modern", "Wings Modern", "Default"})
                        local first = group[1]:color_picker("\nwm-first-clr", 185, 190, 255):depend({val, true}, {mode, "Text"}, {style, "Modern", "Wings Modern", "Branded", "Default"})
                        local second = group[1]:color_picker("\nwm-second-clr", 143, 194, 21):depend({val, true}, {mode, "Text"}, {style, "Modern", "Default"})
                        local alt_display = group[1]:multiselect("Alternative display", {
                            "Logo", "FPS", "Frametime variance", "Ping", "Speed", "K/D ratio", "Clock"
                        }):depend({val, true}, {mode, "Text"}, {style, "Alternative"})
                        local alt_position = group[1]:combobox("Alternative position", {
                            "Top-right", "Bottom-center"
                        }):depend({val, true}, {mode, "Text"}, {style, "Alternative"})

                        pcall(function()
                            alt_display:set({"Logo", "FPS", "Frametime variance", "Ping"})
                        end)

                        return {
                            type = mode,
                            style = style,
                            position = position,
                            alt_display = alt_display,
                            alt_position = alt_position,
                            colors = {first = first, second = second},
                        }
                    end),
                    viewmodel = self.hidden(group[1]:checkbox("Viewmodel"), function(val)
                        local options = group[1]:multiselect("\nvm-options", {"Follow Aimbot", "Fakeduck Animation", "Hide Sliders"}):depend({val, true})
                        local in_scope = group[1]:checkbox("Viewmodel in scope"):depend({val, true})
                        local fov = group[1]:slider("Viewmodel Fov", 0, 120, 68, true, "", 1):depend({val, true})
                        local x = group[1]:slider("\nViewmodel X", -100, 100, 0, true, "u", 0.1, {[0] = "center"}):depend({val, true})
                        local y = group[1]:slider("\nViewmodel Y", -100, 100, 0, true, "u", 0.1, {[0] = "center"}):depend({val, true})
                        local z = group[1]:slider("\nViewmodel Z", -100, 100, 0, true, "u", 0.1, {[0] = "center"}):depend({val, true})
                        local pitch = group[1]:slider("Viewmodel Pitch", -90, 90, 0, true, "", 1, {[0] = "off"}):depend({val, true})
                        local yaw = group[1]:slider("Viewmodel Yaw", -90, 90, 0, true, "", 1, {[0] = "off"}):depend({val, true})
                        local roll = group[1]:slider("Viewmodel Roll", -180, 180, 0, true, "", 1, {[0] = "off"}):depend({val, true})

                        return {
                            options = options,
                            in_scope = in_scope,
                            fov = fov,
                            x = x,
                            y = y,
                            z = z,
                            pitch = pitch,
                            yaw = yaw,
                            roll = roll
                        }
                    end),
                    thirdperson = self.hidden(group[1]:checkbox("Thirdperson"), function(val)
                        local distance = group[1]:slider("Thirdperson distance", 30, 200, 125, true, ""):depend({val, true})
                        return {
                            distance = distance,
                        }
                    end),
                    other = {}
                },
                misc = {
                    charge_fix = group[1]:checkbox("Unsafe charge"),
                    duck_speed = group[1]:checkbox("Unlock duck speed"),
                    fast_fall = group[1]:checkbox("Auto discharge fall", 0x0),

                    adaptive_resolver = self.hidden(group[2]:checkbox("Adaptive resolver"), function(val)
                        return {
                            strategy = group[2]:combobox("\nResolver strategy", {"Balanced", "Aggressive", "Jitter"}):depend({val, true}),
                            safe_after = group[2]:slider("Safe point after misses", 1, 4, 2, true, ""):depend({val, true}),
                            notifications = group[2]:checkbox("Resolver notifications"):depend({val, true})
                        }
                    end),

                    force_shot = self.hidden(group[2]:checkbox("Force shot"), function(val)
                        return {
                            key = group[2]:hotkey("\nForce shot bind"):depend({val, true}),
                            hitchance = group[2]:slider("Minimum hit chance", 0, 100, 60, true, "%"):depend({val, true}),
                            stop = group[2]:combobox("Stop", {"Full stop", "Early stop"}):depend({val, true})
                        }
                    end),

                    space = self:space(group[1]),

                    fast_ladder = group[1]:checkbox("Fast ladder"),
                    buybot = self.hidden(group[1]:checkbox("Automatic purchase"), function(val)
                        return {
                            prim = group[1]:combobox("\nprim-bb", {"-", "SSG-08", "AWP", "SCAR-20/G3SG1"}):depend({val, true}),
                            second = group[1]:combobox("\nsecond-bb", {"-", "Duals", "P250", "Five-7/Tec-9", "Deagle/R8"}):depend({val, true}),
                            nades = group[1]:multiselect("\nnades-bb", {"Smoke", "Molotov", "HE"}):depend({val, true}),
                            other = group[1]:multiselect("\nother-bb", {"Kevlar", "Helmet", "Defuse Kit", "Taser"}):depend({val, true})
                        }
                    end),

                    clantag = group[3]:checkbox("Clantag"),
                    trashtalk = self.hidden(group[3]:checkbox("Trashtalk"), function(val)
                        return {
                            mode = group[3]:multiselect("\ntrashtalk:mode", {"On kill", "On death"}):depend({val, true})
                        }
                    end),
                    filter = group[3]:checkbox("Console filter"), -- @flag102

                    breaker = self.hidden(group[2]:checkbox("Animation breaker"), function(val)
                        local mode = group[2]:combobox("\nbreaker:mode", {"Off", "Static", "Jitter", "Earthquake", "Moonwalk"})
                        local submode = group[2]:multiselect("\nbreaker:submode", {"Static legs in air", "Pitch zero land", "Moonwalk+"})

                        return {
                            mode = mode:depend({val, true}),
                            submode = submode:depend({val, true})
                        }
                    end)
                }
            },
            antiaim = antiaim_enabled and {
                mode = group[1]:combobox("Mode", {"Settings", "Builder"}),
                correction_enable = group[1]:checkbox("AA Correction"),
                correction_mode = group[1]:combobox("Correction Mode", {"Micro Jitter", "Desync Shift", "Jitter + Shift"}),
                correction_strength = group[1]:slider("Correction Strength", 1, 100, 60, true, "%", 1),
                correction_sep = group[1]:label(" "),
                settings_category = group[1]:combobox("Settings tab", {
                    "General",
                    "Manuals",
                }),
                label = group[1]:label(" "),
                label2 = group[1]:label(" "),
                condition = group[1]:combobox("Conditions", antiaim_cond),
                label1 = group[1]:label(" "),
                targets = group[1]:combobox("Yaw base", {"Local view", "At targets"}),
                override_spinner = group[1]:multiselect("Override spinner", {"Warmup", "No enemies"}),
                direction = group[1]:multiselect("Yaw directions", {"Freestand", "Manuals"}),
                freestand_bind = group[1]:hotkey("Freestand"),
                manual_left = group[1]:hotkey("Manual Left"),
                manual_right = group[1]:hotkey("Manual Right"),
                manual_forward = group[1]:hotkey("Manual Forward"),
                manual_reset = group[1]:hotkey("Manual Reset"),
             } or nil,
        }

        if antiaim_enabled and menu.antiaim then
            menu.antiaim.builder = {}
            for i, cond in ipairs(antiaim_cond) do
                local item = {
                    enable = group[1]:checkbox("Enable " .. cond),
                    yaw_mode = group[1]:slider("Yaw Mode", 0, 1, 0, true, "", 1, {[0] = "Offset", [1] = "L/R"}),
                    label = group[1]:label(" "),
                    offset = group[1]:slider("Offset", -180, 180, 0, true, "", 1),
                    yaw_left = group[1]:slider("Left", -180, 180, 0, true, "", 1),
                    yaw_right = group[1]:slider("Right", -180, 180, 0, true, "", 1),
                    mod = group[1]:combobox("Jitter Type", {"Off", "Offset", "Center", "Random", "Skitter", "Hybrid", "3-Way", "Pulse", "Wave", "Velocity", "Reactive", "Chaos", "Staircase", "Burst", "Asymmetric", "Exploit Sync"}),
                    mod_dm = group[1]:slider("Jitter Amount", -180, 180, 0, true, "", 1),
                    hybrid_pattern = group[1]:combobox("Hybrid Pattern", {"Offset + Center", "Center + Random", "Skitter + Random"}),
                    hybrid_primary = group[1]:slider("Hybrid Primary", 0, 180, 30, true, "°", 1),
                    hybrid_secondary = group[1]:slider("Hybrid Secondary", 0, 180, 58, true, "°", 1),
                    hybrid_switch = group[1]:slider("Hybrid Switch", 1, 8, 2, true, "t", 1),
                    three_left = group[1]:slider("3-Way Left", -180, 0, -58, true, "°", 1),
                    three_center = group[1]:slider("3-Way Center", -180, 180, 0, true, "°", 1),
                    three_right = group[1]:slider("3-Way Right", 0, 180, 58, true, "°", 1),
                    three_switch = group[1]:slider("3-Way Switch", 1, 8, 2, true, "t", 1),
                    three_random = group[1]:checkbox("3-Way Random order"),
                    pulse_base = group[1]:slider("Pulse Base", -180, 180, 0, true, "°", 1),
                    pulse_amount = group[1]:slider("Pulse Amount", 0, 180, 58, true, "°", 1),
                    pulse_hold = group[1]:slider("Pulse Hold", 1, 12, 4, true, "t", 1),
                    pulse_ticks = group[1]:slider("Pulse Length", 1, 4, 1, true, "t", 1),
                    pulse_double = group[1]:checkbox("Double pulse"),
                    wave_min = group[1]:slider("Wave Minimum", -180, 180, -58, true, "°", 1),
                    wave_max = group[1]:slider("Wave Maximum", -180, 180, 58, true, "°", 1),
                    wave_speed = group[1]:slider("Wave Speed", 1, 10, 3, true, "", 1),
                    wave_steps = group[1]:slider("Wave Steps", 3, 16, 8, true, "", 1),
                    wave_invert = group[1]:checkbox("Invert wave"),
                    velocity_stand = group[1]:slider("Standing Amount", 0, 180, 20, true, "°", 1),
                    velocity_move = group[1]:slider("Moving Amount", 0, 180, 45, true, "°", 1),
                    velocity_air = group[1]:slider("Air Amount", 0, 180, 70, true, "°", 1),
                    velocity_mult = group[1]:slider("Speed Multiplier", 0, 200, 100, true, "%", 1),
                    velocity_dynamic = group[1]:checkbox("Dynamic switch"),
                    reactive_default = group[1]:slider("Reactive Default", 0, 180, 24, true, "°", 1),
                    reactive_amount = group[1]:slider("Reactive Amount", 0, 180, 70, true, "°", 1),
                    reactive_time = group[1]:slider("Reaction Time", 1, 30, 8, true, "s", 0.1),
                    reactive_triggers = group[1]:multiselect("Reactive Triggers", {"Enemy shot", "Damage", "Near miss", "Ragebot miss", "Defensive"}),
                    reactive_invert = group[1]:checkbox("Invert on trigger"),
                    chaos_min = group[1]:slider("Chaos Minimum", -180, 0, -70, true, "°", 1),
                    chaos_max = group[1]:slider("Chaos Maximum", 0, 180, 70, true, "°", 1),
                    chaos_min_delay = group[1]:slider("Chaos Minimum Delay", 1, 8, 1, true, "t", 1),
                    chaos_max_delay = group[1]:slider("Chaos Maximum Delay", 1, 16, 5, true, "t", 1),
                    chaos_avoid = group[1]:checkbox("Avoid repeats"),
                    chaos_extreme = group[1]:slider("Extreme Chance", 0, 100, 20, true, "%", 1),
                    stair_start = group[1]:slider("Staircase Start", -180, 180, -60, true, "°", 1),
                    stair_end = group[1]:slider("Staircase End", -180, 180, 60, true, "°", 1),
                    stair_step = group[1]:slider("Staircase Step", 1, 90, 20, true, "°", 1),
                    stair_delay = group[1]:slider("Step Delay", 1, 8, 2, true, "t", 1),
                    stair_reverse = group[1]:checkbox("Reverse staircase"),
                    stair_random = group[1]:checkbox("Random direction"),
                    burst_amount = group[1]:slider("Burst Amount", 0, 180, 58, true, "°", 1),
                    burst_count = group[1]:slider("Burst Count", 1, 8, 4, true, "", 1),
                    burst_speed = group[1]:slider("Burst Speed", 1, 4, 1, true, "t", 1),
                    burst_hold_angle = group[1]:slider("Burst Hold Angle", -180, 180, 0, true, "°", 1),
                    burst_hold_time = group[1]:slider("Burst Hold Time", 1, 16, 6, true, "t", 1),
                    asym_left = group[1]:slider("Asymmetric Left", -180, 0, -35, true, "°", 1),
                    asym_right = group[1]:slider("Asymmetric Right", 0, 180, 70, true, "°", 1),
                    asym_left_hold = group[1]:slider("Left Hold", 1, 12, 5, true, "t", 1),
                    asym_right_hold = group[1]:slider("Right Hold", 1, 12, 2, true, "t", 1),
                    asym_random = group[1]:slider("Side Randomization", 0, 100, 10, true, "%", 1),
                    exploit_charging = group[1]:slider("Charging Amount", -180, 180, 18, true, "°", 1),
                    exploit_ready = group[1]:slider("Ready Amount", -180, 180, 50, true, "°", 1),
                    exploit_shift = group[1]:slider("Shift Amount", -180, 180, -70, true, "°", 1),
                    exploit_defensive = group[1]:slider("Defensive Amount", -180, 180, 90, true, "°", 1),
                    exploit_sync_choke = group[1]:checkbox("Sync choked commands"),
                    body = group[1]:combobox("Body Yaw", {"Off", "Static", "Jitter", "Opposite"}),
                    body_slider = group[1]:slider("Body Yaw Amount", -180, 180, 0, true, "", 1),
                    delay = group[1]:slider("Delay", 1, 10, 1, true, "t", 1, {[1] = "Disabled"}),
                    random = group[1]:slider("Randomization", 0, 100, 0, true, "%", 1, {[0] = "Disabled"}),
                }
                menu.antiaim.builder[i] = item

                local tab_cond = {menu.antiaim.condition, cond}
                local mode_builder = {menu.antiaim.mode, "Builder"}
                local tab_dep = {menu.tab, "Anti-aim"}
                local cond_check = {menu.antiaim.condition, function() return (i ~= 1) end}
                local cnd_en = {item.enable, function() return (i == 1) or item.enable:get() end}
                local offset = {item.yaw_mode, function() return item.yaw_mode:get() == 0 end}
                local lr = {item.yaw_mode, function() return item.yaw_mode:get() == 1 end}
                local regular_mod = {item.mod, function()
                    local value = item.mod:get()
                    return value == "Offset" or value == "Center" or value == "Random" or value == "Skitter"
                end}
                local hybrid_mod = {item.mod, "Hybrid"}
                local body = {item.body, function() return item.body:get() == "Static" end}
                local delay = {item.body, function() return item.body:get() == "Jitter" end}

                item.enable:depend(tab_cond, tab_dep, cond_check, mode_builder)
                item.yaw_mode:depend(tab_cond, tab_dep, cnd_en, mode_builder)
                item.label:depend(tab_cond, tab_dep, cnd_en, mode_builder)
                item.offset:depend(tab_cond, tab_dep, cnd_en, offset, mode_builder)
                item.yaw_left:depend(tab_cond, tab_dep, cnd_en, lr, mode_builder)
                item.yaw_right:depend(tab_cond, tab_dep, cnd_en, lr, mode_builder)
                item.mod:depend(tab_cond, tab_dep, cnd_en, mode_builder)
                item.mod_dm:depend(tab_cond, tab_dep, cnd_en, regular_mod, mode_builder)
                item.hybrid_pattern:depend(tab_cond, tab_dep, cnd_en, hybrid_mod, mode_builder)
                item.hybrid_primary:depend(tab_cond, tab_dep, cnd_en, hybrid_mod, mode_builder)
                item.hybrid_secondary:depend(tab_cond, tab_dep, cnd_en, hybrid_mod, mode_builder)
                item.hybrid_switch:depend(tab_cond, tab_dep, cnd_en, hybrid_mod, mode_builder)
                item.three_left:depend(tab_cond, tab_dep, cnd_en, {item.mod, "3-Way"}, mode_builder)
                item.three_center:depend(tab_cond, tab_dep, cnd_en, {item.mod, "3-Way"}, mode_builder)
                item.three_right:depend(tab_cond, tab_dep, cnd_en, {item.mod, "3-Way"}, mode_builder)
                item.three_switch:depend(tab_cond, tab_dep, cnd_en, {item.mod, "3-Way"}, mode_builder)
                item.three_random:depend(tab_cond, tab_dep, cnd_en, {item.mod, "3-Way"}, mode_builder)
                item.pulse_base:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Pulse"}, mode_builder)
                item.pulse_amount:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Pulse"}, mode_builder)
                item.pulse_hold:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Pulse"}, mode_builder)
                item.pulse_ticks:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Pulse"}, mode_builder)
                item.pulse_double:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Pulse"}, mode_builder)
                item.wave_min:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Wave"}, mode_builder)
                item.wave_max:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Wave"}, mode_builder)
                item.wave_speed:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Wave"}, mode_builder)
                item.wave_steps:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Wave"}, mode_builder)
                item.wave_invert:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Wave"}, mode_builder)
                item.velocity_stand:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Velocity"}, mode_builder)
                item.velocity_move:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Velocity"}, mode_builder)
                item.velocity_air:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Velocity"}, mode_builder)
                item.velocity_mult:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Velocity"}, mode_builder)
                item.velocity_dynamic:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Velocity"}, mode_builder)
                item.reactive_default:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Reactive"}, mode_builder)
                item.reactive_amount:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Reactive"}, mode_builder)
                item.reactive_time:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Reactive"}, mode_builder)
                item.reactive_triggers:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Reactive"}, mode_builder)
                item.reactive_invert:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Reactive"}, mode_builder)
                item.chaos_min:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Chaos"}, mode_builder)
                item.chaos_max:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Chaos"}, mode_builder)
                item.chaos_min_delay:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Chaos"}, mode_builder)
                item.chaos_max_delay:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Chaos"}, mode_builder)
                item.chaos_avoid:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Chaos"}, mode_builder)
                item.chaos_extreme:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Chaos"}, mode_builder)
                item.stair_start:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Staircase"}, mode_builder)
                item.stair_end:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Staircase"}, mode_builder)
                item.stair_step:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Staircase"}, mode_builder)
                item.stair_delay:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Staircase"}, mode_builder)
                item.stair_reverse:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Staircase"}, mode_builder)
                item.stair_random:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Staircase"}, mode_builder)
                item.burst_amount:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Burst"}, mode_builder)
                item.burst_count:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Burst"}, mode_builder)
                item.burst_speed:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Burst"}, mode_builder)
                item.burst_hold_angle:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Burst"}, mode_builder)
                item.burst_hold_time:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Burst"}, mode_builder)
                item.asym_left:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Asymmetric"}, mode_builder)
                item.asym_right:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Asymmetric"}, mode_builder)
                item.asym_left_hold:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Asymmetric"}, mode_builder)
                item.asym_right_hold:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Asymmetric"}, mode_builder)
                item.asym_random:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Asymmetric"}, mode_builder)
                item.exploit_charging:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Exploit Sync"}, mode_builder)
                item.exploit_ready:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Exploit Sync"}, mode_builder)
                item.exploit_shift:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Exploit Sync"}, mode_builder)
                item.exploit_defensive:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Exploit Sync"}, mode_builder)
                item.exploit_sync_choke:depend(tab_cond, tab_dep, cnd_en, {item.mod, "Exploit Sync"}, mode_builder)
                item.body:depend(tab_cond, tab_dep, cnd_en, mode_builder)
                item.body_slider:depend(tab_cond, tab_dep, cnd_en, body, mode_builder)
                item.delay:depend(tab_cond, tab_dep, cnd_en, delay, mode_builder)
                item.random:depend(tab_cond, tab_dep, cnd_en, mode_builder)
            end

            local tab_dep = {menu.tab, "Anti-aim"}
            local settings_dep = {menu.antiaim.mode, "Settings"}
            local settings_general = {menu.antiaim.settings_category, "General"}
            local settings_manuals = {menu.antiaim.settings_category, "Manuals"}

            -- AA Correction depends
            local corr_en = {menu.antiaim.correction_enable, true}
            menu.antiaim.correction_enable:depend(tab_dep)
            menu.antiaim.correction_mode:depend(tab_dep, corr_en)
            menu.antiaim.correction_strength:depend(tab_dep, corr_en)
            menu.antiaim.correction_sep:depend(tab_dep, corr_en)



            menu.antiaim.condition:depend(tab_dep, {menu.antiaim.mode, "Builder"})
            menu.antiaim.label:depend(tab_dep, {menu.antiaim.mode, "Builder"})
            menu.antiaim.label1:depend(tab_dep, {menu.antiaim.mode, "Builder"})
            menu.antiaim.settings_category:depend(tab_dep, settings_dep)
            menu.antiaim.label2:depend(tab_dep, settings_dep, settings_general)
            menu.antiaim.targets:depend(tab_dep, settings_dep, settings_general)
            menu.antiaim.override_spinner:depend(tab_dep, settings_dep, settings_general)
            menu.antiaim.direction:depend(tab_dep, settings_dep, settings_manuals)
            menu.antiaim.freestand_bind:depend(tab_dep, settings_dep, settings_manuals, {menu.antiaim.direction, "Freestand"})
            menu.antiaim.manual_left:depend(tab_dep, settings_dep, settings_manuals, {menu.antiaim.direction, "Manuals"})
            menu.antiaim.manual_right:depend(tab_dep, settings_dep, settings_manuals, {menu.antiaim.direction, "Manuals"})
            menu.antiaim.manual_forward:depend(tab_dep, settings_dep, settings_manuals, {menu.antiaim.direction, "Manuals"})
            menu.antiaim.manual_reset:depend(tab_dep, settings_dep, settings_manuals, {menu.antiaim.direction, "Manuals"})
         end


    pui.traverse({menu.other.visuals, menu.other.misc}, function(element, namet)
            element:depend({menu.other.tab, tabs.other[namet[1]]})
        end)


        if antiaim_enabled and menu.antiaim then
        pui.traverse({menu.home, menu.antiaim, menu.other, menu.configs}, function(element, namet)
            element:depend({menu.tab, tabs.menu[namet[1]]})
        end)
        else
            pui.traverse({menu.home, menu.other, menu.configs}, function(element, namet)
                element:depend({menu.tab, tabs.menu[namet[1]]})
            end)
        end

    end
}

ifc:init()
-- hitmarker sub-elements depend on hitmarker checkbox
if menu.other and menu.other.visuals then
    local tr = menu.other.visuals.tracer
    if tr and menu.other.visuals.tracer_color then menu.other.visuals.tracer_color:depend({tr, true}) end
    local hm = menu.other.visuals.hitmarker
    if hm and menu.other.visuals.hitmarker_color then menu.other.visuals.hitmarker_color:depend({hm, true}) end
    if hm and menu.other.visuals.hitmarker_size   then menu.other.visuals.hitmarker_size:depend({hm, true})   end
    if hm and menu.other.visuals.hitmarker_duration then menu.other.visuals.hitmarker_duration:depend({hm, true}) end
    local kp = menu.other.visuals.kill_particles
    if kp and menu.other.visuals.kill_particles_color then menu.other.visuals.kill_particles_color:depend({kp, true}) end
    if kp and menu.other.visuals.kill_particles_amount then menu.other.visuals.kill_particles_amount:depend({kp, true}) end
    if kp and menu.other.visuals.kill_particles_duration then menu.other.visuals.kill_particles_duration:depend({kp, true}) end
end


local defensive_aa = {
    enabled = antiaim_enabled and menu.antiaim and menu.antiaim.defensive_aa or nil,
    mode = antiaim_enabled and menu.antiaim and menu.antiaim.defensive_mode or nil,
    state = antiaim_enabled and menu.antiaim and menu.antiaim.defensive_state or nil,
    pitch = antiaim_enabled and menu.antiaim and menu.antiaim.defensive_pitch or nil,
    yaw = antiaim_enabled and menu.antiaim and menu.antiaim.defensive_yaw or nil
}


local antiaim_manual = nil
local yaw_direction = 0
local last_press_t_dir = 0
local to_jitter = false
local current_tickcount = 0
local defensive = {ticks = 0, active = false, mode = "idle", lagpeek = false}
local breaker = {
    defensive = 0,
    defensive_check = 0,
    cmd = 0,
    last_origin = nil,
    tp_samples = {},
    tp_sum = 0,
    tp_count = 0,
    tp_index = 1,
    tp_cap = 16
}

local anti_brute = {
    stage = 0,
    last_switch = 0
}

function anti_brute:enabled()
    return menu.antiaim and menu.antiaim.anti_brute and menu.antiaim.anti_brute:get()
end

function anti_brute:can_trigger()
    if not self:enabled() then
        return false
    end
    local cooldown = menu.antiaim.anti_brute_cooldown and menu.antiaim.anti_brute_cooldown:get() or 0
    return (globals.tickcount() - self.last_switch) >= cooldown
end

function anti_brute:trigger()
    if not self:can_trigger() then
        return
    end
    local stages = menu.antiaim.anti_brute_stages and menu.antiaim.anti_brute_stages:get() or 2
    stages = math.max(2, math.min(6, stages))
    self.last_switch = globals.tickcount()
    self.stage = (self.stage % stages) + 1
end

function anti_brute:trigger_miss()
    if menu.antiaim.anti_brute_triggers and menu.antiaim.anti_brute_triggers:get("On miss") then
        self:trigger()
    end
end

function anti_brute:trigger_damage()
    if menu.antiaim.anti_brute_triggers and menu.antiaim.anti_brute_triggers:get("On damage") then
        self:trigger()
    end
end

function anti_brute:get_offset()
    if not self:enabled() or self.stage == 0 then
        return 0
    end
    local range = menu.antiaim.anti_brute_range and menu.antiaim.anti_brute_range:get() or 0
    if range == 0 then
        return 0
    end
    local pattern = {1, -1, 0.5, -0.5, 1.5, -1.5}
    local idx = ((self.stage - 1) % #pattern) + 1
    return pattern[idx] * range
end

function anti_brute:reset()
    self.stage = 0
    self.last_switch = 0
end

local function breaker_reset()
    breaker.defensive = 0
    breaker.defensive_check = 0
    breaker.cmd = 0
    breaker.last_origin = nil
    breaker.tp_samples = {}
    breaker.tp_sum = 0
    breaker.tp_count = 0
    breaker.tp_index = 1
    defensive.ticks = 0
    defensive.active = false
    defensive.mode = "idle"
    defensive.lagpeek = false
    if anti_brute then
        anti_brute:reset()
    end
end

local function breaker_push_tp(value)
    local idx = breaker.tp_index
    local old = breaker.tp_samples[idx] or 0
    breaker.tp_samples[idx] = value
    breaker.tp_sum = breaker.tp_sum - old + value

    if breaker.tp_count < breaker.tp_cap then
        breaker.tp_count = breaker.tp_count + 1
    end

    breaker.tp_index = (idx % breaker.tp_cap) + 1
end

local function breaker_avg_tp()
    if breaker.tp_count <= 0 then
        return 0
    end
    return breaker.tp_sum / breaker.tp_count
end

local state_to_index = {
    ["Global"] = 1,
    ["Stand"] = 2,
    ["Walk"] = 3,
    ["Run"] = 4,
    ["Air"] = 5,
    ["Air+C"] = 6,
    ["Crouch"] = 7,
    ["Crouch+Move"] = 8,
    ["Freestand"] = 9
}

local function normalize_yaw(angle)
    angle = angle % 360
    if angle > 180 then
        angle = angle - 360
    end
    return angle
end

local function get_local_body_yaw()
    local lp = entity.get_local_player()
    if not lp then
        return 0
    end
    local animstate = entity.get_animstate(lp)
    if not animstate then
        return 0
    end
    local eye_yaw = animstate.eye_angles_y or 0
    local goal_feet = animstate.goal_feet_yaw or 0
    return normalize_yaw(eye_yaw - goal_feet)
end

local function clamp_yaw(value)
    return math.max(-180, math.min(180, tonumber(value) or 0))
end

local function random_between(min_value, max_value)
    local min_v = math.floor(math.min(min_value, max_value))
    local max_v = math.floor(math.max(min_value, max_value))
    if min_v == max_v then
        return min_v
    end
    return math.random(min_v, max_v)
end

local function player_state(cmd)
    local lp = entity.get_local_player()
    if lp == nil then
        return "Global"
    end

    local vx, vy = entity.get_prop(lp, "m_vecVelocity")
    local flags = entity.get_prop(lp, "m_fFlags")
    local velocity = math.sqrt((vx or 0) ^ 2 + (vy or 0) ^ 2)
    local groundcheck = bit.band(flags or 0, 1) == 1
    local jumpcheck = bit.band(flags or 0, 1) == 0 or cmd.in_jump == 1
    local ducked = (entity.get_prop(lp, "m_flDuckAmount") or 0) > 0.7
    local duckcheck = ducked or refs.rage.duck[1]:get()
    local slowwalk_key = refs.aa.other.slow[1]:get() and refs.aa.other.slow[1]:get_hotkey()
    local freestand = refs.aa.angles.freestand:get() and refs.aa.angles.freestand:get_hotkey()

    if groundcheck and freestand then
        return "Freestand"
    elseif jumpcheck and duckcheck then
        return "Air+C"
    elseif jumpcheck then
        return "Air"
    elseif duckcheck and velocity > 10 then
        return "Crouch+Move"
    elseif duckcheck and velocity < 10 then
        return "Crouch"
    elseif groundcheck and slowwalk_key and velocity > 10 then
        return "Walk"
    elseif groundcheck and velocity > 5 then
        return "Run"
    elseif groundcheck and velocity < 5 then
        return "Stand"
    end

    return "Global"
end

local function randomize_value(original_value, percent)
    local value = tonumber(original_value) or 0
    local pct = math.max(0, tonumber(percent) or 0)
    local spread = math.abs(value) * pct * 0.01
    local min_range = value - spread
    local max_range = value + spread
    return random_between(min_range, max_range)
end

local defensive_exploit = {
    shift = false,
    defensive_tk = 0
}

local defensive_lp = {
    packets = 0,
    choking = 1
}

local defensive_3_way = {90, 180, -90, 180, 90}
local defensive_5_way = {90, 135, 180, 225, 270}
local defensive_get_client_entity = vtable_bind("client.dll", "VClientEntityList003", 3, "void*(__thiscall*)(void*, int)")

local function defensive_real_latency()
    if client.real_latency then
        local ok, value = pcall(client.real_latency)
        if ok and type(value) == "number" then
            return value
        end
    end
    local value = client.latency and client.latency() or 0
    return (type(value) == "number" and value * 0.5) or 0
end

local function defensive_update_shift(cmd)
    local lp = entity.get_local_player()
    if not lp then
        return
    end
    local tickcount = globals.tickcount()
    local tickbase = entity.get_prop(lp, "m_nTickBase") or 0
    defensive_exploit.shift = tickcount > tickbase

    if cmd and cmd.chokedcommands == 0 then
        defensive_lp.packets = defensive_lp.packets + 1
        defensive_lp.choking = defensive_lp.choking * -1
    end
end

local function defensive_update_defensive_tk()
    local lp = entity.get_local_player()
    if not lp or not entity.is_alive(lp) then
        return
    end
    if not defensive_get_client_entity then
        return
    end
    local ent_ptr = defensive_get_client_entity(lp)
    if not ent_ptr then
        return
    end
    local old_simtime = ffi.cast("float*", ffi.cast("uintptr_t", ent_ptr) + 0x26C)[0]
    local simtime = entity.get_prop(lp, "m_flSimulationTime")
    if old_simtime == nil or simtime == nil then
        return
    end
    local delta = old_simtime - simtime
    if delta > 0 then
        local latency = defensive_real_latency()
        defensive_exploit.defensive_tk = globals.tickcount() + toticks(delta - latency)
    end
end

local function defensive_get_statement(lp)
    if entity.in_air(lp) then
        return "Air"
    end

    local ducked = (entity.get_prop(lp, "m_flDuckAmount") or 0) > 0.7
    if ducked then
        return "Crouched"
    end

    local vx, vy = entity.get_prop(lp, "m_vecVelocity")
    local velocity = math.sqrt((vx or 0) ^ 2 + (vy or 0) ^ 2)
    if velocity > (1.1 * 3.3) then
        local slowwalk = refs.aa.other.slow[1]:get() and refs.aa.other.slow[1]:get_hotkey()
        if slowwalk then
            return "Slow Walk"
        end
        return "Moving"
    end

    return "Standing"
end

local function defensive_hotkey_active(ref)
    if ref == nil then
        return false
    end
    if type(ref) == "table" then
        if ref.get_hotkey or ref.get then
            -- ok
        elseif ref[1] then
            ref = ref[1]
        end
    end
    if ref and ref.get_hotkey then
        return ref:get_hotkey()
    end
    if ref and ref.get then
        return ref:get()
    end
    return false
end

local defensive_modes = {
    ["On Shot Anti Aim"] = function()
        return defensive_hotkey_active(refs.aa.other.osaa[1])
    end,
    ["Double Tap"] = function()
        return defensive_hotkey_active(refs.rage.dotap.val[1])
    end
}

local function defensive_apply(cmd)
    if not (defensive_aa and defensive_aa.enabled and defensive_aa.enabled.get and defensive_aa.enabled:get()) then
        return nil
    end
    if not (defensive_aa.mode and defensive_aa.state and defensive_aa.pitch and defensive_aa.yaw) then
        return nil
    end

    local lp = entity.get_local_player()
    if lp == nil then
        return nil
    end

    local work_on_mode = false
    for _, mode in next, defensive_aa.mode:get() do
        if defensive_modes[mode] and defensive_modes[mode]() then
            work_on_mode = true
            break
        end
    end

    if not work_on_mode then
        return nil
    end

    local lp_state = defensive_get_statement(lp)
    local should_work = false
    local on_peek = false
    local selected_states = defensive_aa.state:get() or {}
    if #selected_states > 0 then
        for _, condition in next, selected_states do
            if condition == "On Peek" then
                should_work = true
                on_peek = true
                break
            elseif condition == lp_state then
                should_work = true
                break
            end
        end
    end

    if not should_work then
        return nil
    end

    local weapon = entity.get_player_weapon(lp)
    if weapon == nil then
        return nil
    end

    local wpn_class = entity.get_classname(weapon) or ""
    if wpn_class == "CWeaponRevolver" then
        return nil
    end

    if not on_peek then
        cmd.force_defensive = true
    end

    local freestanding = menu.antiaim.direction:get("Freestand") and menu.antiaim.freestand_bind:get()
    local manual_yaw = yaw_direction ~= 0 and yaw_direction or nil
    local should_flick = false
    local should_ignore = freestanding or (manual_yaw ~= nil and not should_flick)

    local pitch_value, pitch_mode = 0, "Default"
    do
        local val = defensive_aa.pitch:get()
        if val == "Zero" then
            pitch_value, pitch_mode = 0, "Custom"
        elseif val == "Up" then
            pitch_value, pitch_mode = 0, "Up"
        elseif val == "Up Switch" then
            pitch_value, pitch_mode = client.random_float(45, 60) * -1, "Custom"
        elseif val == "Down Switch" then
            pitch_value, pitch_mode = client.random_float(45, 60), "Custom"
        elseif val == "Random" then
            pitch_value, pitch_mode = client.random_float(-89, 89), "Custom"
        end

        if manual_yaw ~= nil and should_flick then
            pitch_value, pitch_mode = client.random_float(-5, 10), "Custom"
        end
    end

    local yaw_value, yaw_mode = 0, "180"
    do
        local val = defensive_aa.yaw:get()
        if val == "Sideways" then
            yaw_value = defensive_lp.choking * 90 + client.random_float(-30, 30)
        elseif val == "Forward" then
            yaw_value = defensive_lp.choking * 180 + client.random_float(-30, 30)
        elseif val == "Spinbot" then
            yaw_value = -180 + (globals.tickcount() % 9) * 40 + client.random_float(-30, 30)
        elseif val == "3-Way" then
            yaw_value = defensive_3_way[defensive_lp.packets % 5 + 1] + client.random_float(-15, 15)
        elseif val == "5-Way" then
            yaw_value = defensive_5_way[defensive_lp.packets % 5 + 1] + client.random_float(-15, 15)
        elseif val == "Random" then
            yaw_value = clamp_yaw(normalize_yaw(math.random(-180, 180)))
        end

        if manual_yaw ~= nil and should_flick then
            local manual_map = {
                [-90] = 90,
                [90] = -90,
                [180] = 0
            }
            yaw_value = (manual_map[manual_yaw] or 0) + client.random_float(0, 10)
        end
    end

    if should_ignore then
        return nil
    end

    return {
        pitch_mode = pitch_mode,
        pitch_value = pitch_value,
        yaw_mode = yaw_mode,
        yaw_value = yaw_value,
        body_yaw = should_flick and "Static" or nil,
        body_yaw_offset = should_flick and 180 or nil
    }
end

local function desyncside()
    if not entity.get_local_player() or not entity.is_alive(entity.get_local_player()) then
        return 1
    end
    local bodyyaw = (entity.get_prop(entity.get_local_player(), "m_flPoseParameter", 11) or 0) * 120 - 60
    return bodyyaw > 0 and -1 or 1
end

local function run_direction()
    antiaim_manual = nil

    if menu.antiaim.direction:get("Freestand") and menu.antiaim.freestand_bind:get() then
        refs.aa.angles.freestand.hotkey:override({"Always on", 0})
        refs.aa.angles.freestand:override(true)
    else
        refs.aa.angles.freestand:override(false)
    end

    if yaw_direction ~= 0 then
        refs.aa.angles.freestand:override(false)
    end

    if menu.antiaim.direction:get("Manuals") and menu.antiaim.manual_right:get() and last_press_t_dir + 0.2 < globals.curtime() then
        yaw_direction = yaw_direction == 90 and 0 or 90
        last_press_t_dir = globals.curtime()
    elseif menu.antiaim.direction:get("Manuals") and menu.antiaim.manual_left:get() and last_press_t_dir + 0.2 < globals.curtime() then
        yaw_direction = yaw_direction == -90 and 0 or -90
        last_press_t_dir = globals.curtime()
    elseif menu.antiaim.direction:get("Manuals") and menu.antiaim.manual_forward:get() and last_press_t_dir + 0.2 < globals.curtime() then
        yaw_direction = yaw_direction == 180 and 0 or 180
        last_press_t_dir = globals.curtime()
    elseif last_press_t_dir > globals.curtime() then
        last_press_t_dir = globals.curtime()
    end

    if not menu.antiaim.direction:get("Manuals") or (menu.antiaim.manual_reset:get() and last_press_t_dir + 0.2 < globals.curtime()) then
        yaw_direction = 0
        last_press_t_dir = 0
    end

    if yaw_direction ~= 0 then
        if yaw_direction == -90 then
            antiaim_manual = {deg = -90, name = "left"}
        elseif yaw_direction == 90 then
            antiaim_manual = {deg = 90, name = "right"}
        elseif yaw_direction == 180 then
            antiaim_manual = {deg = 180, name = "forward"}
        end
    end
end

local function anti_knife_dist(x1, y1, z1, x2, y2, z2)
    return math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2 + (z2 - z1) ^ 2)
end

local function are_enemies_dead()
    local me = entity.get_local_player()
    if not me then
        return false
    end

    local my_team = entity.get_prop(me, "m_iTeamNum")
    local player_resource = entity.get_player_resource()
    if not player_resource then
        return false
    end

    for i = 1, globals.maxplayers() do
        local is_connected = entity.get_prop(player_resource, "m_bConnected", i)
        if is_connected ~= 1 then
            goto continue
        end

        local player_team = entity.get_prop(player_resource, "m_iTeam", i)
        if i == me or player_team == my_team then
            goto continue
        end

        local is_alive = entity.get_prop(player_resource, "m_bAlive", i)
        if is_alive == 1 then
            return false
        end

        ::continue::
    end

    return true
end

_G.PRIORA_ADV_JITTER = {
    states = {},
    triggers = {}
}

function priora_jitter_trigger(name)
    _G.PRIORA_ADV_JITTER.triggers[name] = globals.curtime()
end

function priora_jitter_state(index, mode)
    local key = tostring(index or 1) .. "|" .. tostring(mode or "")
    local state = _G.PRIORA_ADV_JITTER.states[key]
    if not state then
        state = {value = 0, last_value = 999, next_tick = 0, direction = 1, phase = -1}
        _G.PRIORA_ADV_JITTER.states[key] = state
    end
    return state
end

function priora_is_advanced_jitter(mode)
    return mode == "Hybrid" or mode == "3-Way" or mode == "Pulse" or mode == "Wave"
        or mode == "Velocity" or mode == "Reactive" or mode == "Chaos"
        or mode == "Staircase" or mode == "Burst" or mode == "Asymmetric"
        or mode == "Exploit Sync"
end

function priora_hybrid_jitter_value(builder, anchor, cmd)
    local pattern = builder.hybrid_pattern and builder.hybrid_pattern:get() or "Offset + Center"
    local primary = builder.hybrid_primary and builder.hybrid_primary:get() or 30
    local secondary = builder.hybrid_secondary and builder.hybrid_secondary:get() or 58
    local switch_ticks = math.max(1, builder.hybrid_switch and builder.hybrid_switch:get() or 2)
    local seed = cmd and cmd.command_number or globals.tickcount()
    local phase = math.floor(seed / switch_ticks) % 4
    local offset = 0

    if pattern == "Center + Random" then
        offset = phase % 2 == 0 and (phase == 0 and primary or -primary) or random_between(-secondary, secondary)
    elseif pattern == "Skitter + Random" then
        local sequence = {-primary, 0, primary}
        offset = phase < 3 and sequence[phase + 1] or random_between(-secondary, secondary)
    else
        local sequence = {primary, -primary, secondary, -secondary}
        offset = sequence[phase + 1]
    end

    if builder.random then offset = randomize_value(offset, builder.random:get()) end
    return clamp_yaw(normalize_yaw(anchor + offset))
end

function priora_reactive_is_active(builder)
    local selected = builder.reactive_triggers
    if not selected then return false end
    if selected:get("Defensive") and defensive and defensive.active then return true end
    local duration = builder.reactive_time and builder.reactive_time:get() or 0.8
    local now = globals.curtime()
    for _, name in ipairs({"Enemy shot", "Damage", "Near miss", "Ragebot miss"}) do
        if selected:get(name) and now - (_G.PRIORA_ADV_JITTER.triggers[name] or -999) <= duration then
            return true
        end
    end
    return false
end

function priora_advanced_jitter_value(builder, anchor, cmd, index, mode)
    if mode == "Hybrid" then return priora_hybrid_jitter_value(builder, anchor, cmd) end

    local tick = globals.tickcount()
    local seed = cmd and cmd.command_number or tick
    local state = priora_jitter_state(index, mode)
    local offset = 0

    if mode == "3-Way" then
        local switch = math.max(1, builder.three_switch:get())
        local phase = math.floor(seed / switch) % 3
        if builder.three_random:get() and phase ~= state.phase then
            state.phase = phase
            state.value = ({builder.three_left:get(), builder.three_center:get(), builder.three_right:get()})[math.random(1, 3)]
        elseif not builder.three_random:get() then
            state.value = ({builder.three_left:get(), builder.three_center:get(), builder.three_right:get()})[phase + 1]
        end
        offset = state.value

    elseif mode == "Pulse" then
        local hold = math.max(1, builder.pulse_hold:get())
        local pulse_ticks = math.max(1, builder.pulse_ticks:get())
        local pulses = builder.pulse_double:get() and 4 or 2
        local cycle = hold + pulse_ticks * pulses
        local phase = seed % cycle
        offset = builder.pulse_base:get()
        if phase >= hold then
            local pulse = math.floor((phase - hold) / pulse_ticks)
            offset = offset + (pulse % 2 == 0 and builder.pulse_amount:get() or -builder.pulse_amount:get())
        end

    elseif mode == "Wave" then
        local minimum, maximum = builder.wave_min:get(), builder.wave_max:get()
        local steps = math.max(3, builder.wave_steps:get())
        local speed = math.max(1, builder.wave_speed:get())
        local phase = (math.floor(seed / speed) % steps) / (steps - 1)
        local wave = (1 - math.cos(phase * math.pi * 2)) * 0.5
        if builder.wave_invert:get() then wave = 1 - wave end
        offset = minimum + (maximum - minimum) * wave

    elseif mode == "Velocity" then
        local lp = entity.get_local_player()
        local vx, vy = 0, 0
        if lp then vx, vy = entity.get_prop(lp, "m_vecVelocity") end
        local flags = lp and entity.get_prop(lp, "m_fFlags") or 1
        local speed = math.sqrt((vx or 0) * (vx or 0) + (vy or 0) * (vy or 0))
        local amount
        if bit.band(flags or 1, 1) == 0 then
            amount = builder.velocity_air:get()
        elseif speed > 35 then
            amount = builder.velocity_move:get()
        else
            amount = builder.velocity_stand:get()
        end
        amount = amount * ((builder.velocity_mult:get() or 100) / 100)
        local sign = builder.velocity_dynamic:get() and (math.floor(seed / 2) % 2 == 0 and 1 or -1) or (desyncside() == -1 and -1 or 1)
        offset = amount * sign

    elseif mode == "Reactive" then
        local active = priora_reactive_is_active(builder)
        local amount = active and builder.reactive_amount:get() or builder.reactive_default:get()
        local sign = math.floor(seed / 2) % 2 == 0 and 1 or -1
        if active and builder.reactive_invert:get() then sign = -sign end
        offset = amount * sign

    elseif mode == "Chaos" then
        if tick >= (state.next_tick or 0) then
            local minimum, maximum = builder.chaos_min:get(), builder.chaos_max:get()
            local min_delay = math.max(1, builder.chaos_min_delay:get())
            local max_delay = math.max(min_delay, builder.chaos_max_delay:get())
            local extreme = builder.chaos_extreme:get() or 0
            local value
            if math.random(1, 100) <= extreme then
                value = math.random(0, 1) == 0 and minimum or maximum
            else
                value = random_between(minimum, maximum)
            end
            if builder.chaos_avoid:get() and math.abs(value - (state.last_value or 999)) < 12 then
                value = value >= 0 and minimum or maximum
            end
            state.last_value, state.value = value, value
            state.next_tick = tick + math.random(min_delay, max_delay)
        end
        offset = state.value or 0

    elseif mode == "Staircase" then
        local start_value, end_value = builder.stair_start:get(), builder.stair_end:get()
        local step = math.max(1, builder.stair_step:get())
        local delay = math.max(1, builder.stair_delay:get())
        local span = math.max(1, math.floor(math.abs(end_value - start_value) / step))
        local raw = math.floor(seed / delay)
        local cycle = builder.stair_reverse:get() and span * 2 or span + 1
        local phase = raw % math.max(1, cycle)
        local direction = end_value >= start_value and 1 or -1
        if builder.stair_random:get() and raw ~= state.phase then
            state.phase = raw
            if phase == 0 then state.direction = math.random(0, 1) == 0 and -1 or 1 end
            direction = direction * (state.direction or 1)
        end
        if builder.stair_reverse:get() and phase > span then phase = span * 2 - phase end
        offset = start_value + direction * math.min(span, phase) * step

    elseif mode == "Burst" then
        local amount = builder.burst_amount:get()
        local count = math.max(1, builder.burst_count:get())
        local speed = math.max(1, builder.burst_speed:get())
        local hold = math.max(1, builder.burst_hold_time:get())
        local burst_len = count * speed
        local phase = seed % (burst_len + hold)
        if phase < burst_len then
            offset = math.floor(phase / speed) % 2 == 0 and amount or -amount
        else
            offset = builder.burst_hold_angle:get()
        end

    elseif mode == "Asymmetric" then
        local left_hold = math.max(1, builder.asym_left_hold:get())
        local right_hold = math.max(1, builder.asym_right_hold:get())
        local phase = seed % (left_hold + right_hold)
        offset = phase < left_hold and builder.asym_left:get() or builder.asym_right:get()
        offset = randomize_value(offset, builder.asym_random:get())

    elseif mode == "Exploit Sync" then
        if defensive and defensive.active then
            offset = builder.exploit_defensive:get()
        elseif builder.exploit_sync_choke:get() and cmd and (cmd.chokedcommands or 0) > 0 then
            offset = builder.exploit_shift:get()
        elseif game and game.charged then
            offset = builder.exploit_ready:get()
        else
            offset = builder.exploit_charging:get()
        end
        if not builder.exploit_sync_choke:get() and math.floor(seed / 2) % 2 == 1 then offset = -offset end
    end

    if builder.random and mode ~= "Asymmetric" and mode ~= "Chaos" then
        offset = randomize_value(offset, builder.random:get())
    end
    return clamp_yaw(normalize_yaw(anchor + offset))
end

local function aa_setup(cmd)
    if not (menu.antiaim and menu.antiaim.builder) then
        return
    end

    local lp = entity.get_local_player()
    if lp == nil then
        return
    end

    local state_name = player_state(cmd)
    local idx = state_to_index[state_name] or 1
    local builder = menu.antiaim.builder

    if idx > 1 and builder[idx].enable and not builder[idx].enable:get() then
        idx = 1
    end

    local b = builder[idx]

    run_direction()
    cmd.force_defensive = false
    local defensive_override = defensive_apply(cmd)

    refs.aa.enabled:override(true)
    refs.aa.angles.roll[1]:override(0)
    refs.aa.angles.pitch[1]:override("Default")

    if yaw_direction ~= 0 then
        refs.aa.angles.yaw_base[1]:override("Local view")
    else
        refs.aa.angles.yaw_base[1]:override(menu.antiaim.targets:get())
    end

    refs.aa.angles.body_free[1]:override(false)
    refs.aa.angles.yaw[1]:override("180")

    local delay_time = b.delay:get()
    local delay_active = b.body:get() == "Jitter" and (delay_time and delay_time > 1)
    if delay_active then
        if globals.tickcount() > current_tickcount + delay_time then
            if cmd and cmd.chokedcommands == 0 then
                to_jitter = not to_jitter
                current_tickcount = globals.tickcount()
            end
        elseif globals.tickcount() < current_tickcount then
            current_tickcount = globals.tickcount()
        end
    else
        to_jitter = false
        current_tickcount = globals.tickcount()
    end

    local yaw_amount = 0
    local yaw_offset = b.offset:get()
    local yaw_left = b.yaw_left:get()
    local yaw_right = b.yaw_right:get()
    local yawjitter = clamp_yaw(randomize_value(b.mod_dm:get(), b.random:get()))
    local function is_inverted()
        local by = get_local_body_yaw()
        if by == 0 then
            return desyncside() == -1
        end
        return by < 0
    end
    if delay_active then
        refs.aa.angles.body_yaw[1]:override("Static")
        refs.aa.angles.body_yaw[2]:override(to_jitter and 1 or -1)
        refs.aa.angles.yaw_jitter[1]:override("Off")
        refs.aa.angles.yaw_jitter[2]:override(0)

        local yaw_l, yaw_r
        if b.yaw_mode:get() == 1 then
            yaw_l = clamp_yaw(randomize_value(b.yaw_left:get(), b.random:get()))
            yaw_r = clamp_yaw(randomize_value(b.yaw_right:get(), b.random:get()))
        else
            yaw_l = clamp_yaw(b.offset:get())
            yaw_r = clamp_yaw(b.offset:get())
        end

        local mode = b.mod:get()
        local inverted = is_inverted()
        local cmd_seed = cmd.command_number or globals.tickcount()
        local dynamic_sign = ((globals.tickcount() + cmd_seed) % 2 == 0) and -1 or 1
        local anchor = inverted and yaw_r or yaw_l
        local swing = math.max(2, math.abs(yawjitter) * 0.5)

        if priora_is_advanced_jitter(mode) then
            yaw_amount = priora_advanced_jitter_value(b, anchor, cmd, idx, mode)
        elseif mode == "Center" then
            yaw_amount = anchor + dynamic_sign * swing
        elseif mode == "Offset" then
            yaw_amount = anchor + dynamic_sign * math.max(1, math.abs(yawjitter) * 0.25)
        elseif mode == "Random" then
            local spread = math.max(6, math.abs(yawjitter) + 8)
            yaw_amount = random_between(anchor - spread, anchor + spread)
        elseif mode == "Skitter" then
            local phase = (globals.tickcount() + cmd_seed) % 4
            local pattern = {-1, 0, 1, 0}
            yaw_amount = anchor + pattern[phase + 1] * math.max(4, math.abs(yawjitter) * 0.65)
        else
            yaw_amount = inverted and randomize_value(yaw_right, b.random:get()) or randomize_value(yaw_left, b.random:get())
        end
    else
        refs.aa.angles.body_yaw[1]:override(b.body:get())
        refs.aa.angles.body_yaw[2]:override(b.body:get() == "Jitter" and 1 or b.body_slider:get())
        local mode = b.mod:get()
        if priora_is_advanced_jitter(mode) then
            refs.aa.angles.yaw_jitter[1]:override("Off")
            refs.aa.angles.yaw_jitter[2]:override(0)

            local inverted = is_inverted()
            local anchor
            if b.yaw_mode:get() == 1 then
                anchor = inverted and randomize_value(yaw_right, b.random:get()) or randomize_value(yaw_left, b.random:get())
            else
                anchor = randomize_value(yaw_offset, b.random:get())
            end
            yaw_amount = priora_advanced_jitter_value(b, anchor, cmd, idx, mode)
        else
            refs.aa.angles.yaw_jitter[1]:override(mode)
            refs.aa.angles.yaw_jitter[2]:override(math.clamp(yawjitter, -180, 180))
            if b.yaw_mode:get() == 1 then
                local inverted = is_inverted()
                yaw_amount = inverted and randomize_value(yaw_right, b.random:get()) or randomize_value(yaw_left, b.random:get())
            else
                yaw_amount = yaw_offset
            end
        end
    end

    yaw_amount = clamp_yaw(normalize_yaw(yaw_amount))

    local final_yaw = yaw_direction == 0 and clamp_yaw(yaw_amount) or yaw_direction
    local brute_offset = anti_brute:get_offset()
    if brute_offset ~= 0 and yaw_direction == 0 then
        final_yaw = clamp_yaw(normalize_yaw(final_yaw + brute_offset))
    end
    if defensive_override then
        if defensive_override.body_yaw ~= nil then
            refs.aa.angles.body_yaw[1]:override(defensive_override.body_yaw)
            refs.aa.angles.body_yaw[2]:override(defensive_override.body_yaw_offset or 0)
        end
        if defensive_override.yaw_value ~= nil then
            final_yaw = clamp_yaw(normalize_yaw(defensive_override.yaw_value))
        end
    end
    refs.aa.angles.yaw[1]:override("180")
    refs.aa.angles.yaw[2]:override(final_yaw)
    if defensive_override then
        local pmode = defensive_override.pitch_mode
        if pmode == "Custom" then
            refs.aa.angles.pitch[1]:override("Custom")
            refs.aa.angles.pitch[2]:override(math.clamp(defensive_override.pitch_value or 0, -89, 89))
        elseif pmode and pmode ~= "Default" then
            refs.aa.angles.pitch[1]:override(pmode)
        elseif pmode == "Default" then
            refs.aa.angles.pitch[1]:override("Default")
        end
    end

    if menu.antiaim.features ~= nil and menu.antiaim.features:get("Safe head") then
        local flags = entity.get_prop(lp, "m_fFlags") or 0
        local jumpcheck = bit.band(flags, 1) == 0 or cmd.in_jump == 1
        local ducked = (entity.get_prop(lp, "m_flDuckAmount") or 0) > 0.7
        local lp_weapon = entity.get_player_weapon(lp)
        if lp_weapon ~= nil then
            if menu.antiaim.safe_head and menu.antiaim.safe_head:get("Knife on Air + C") and jumpcheck and ducked and entity.get_classname(lp_weapon) == "CKnife" then
                refs.aa.angles.pitch[1]:override("Down")
                refs.aa.angles.yaw_jitter[1]:override("Off")
                refs.aa.angles.yaw[1]:override("180")
                refs.aa.angles.yaw[2]:override(14)
                refs.aa.angles.body_yaw[1]:override("Off")
            end
            if menu.antiaim.safe_head and menu.antiaim.safe_head:get("Taser on Air + C") and jumpcheck and ducked and entity.get_classname(lp_weapon) == "CWeaponTaser" then
                refs.aa.angles.pitch[1]:override("Down")
                refs.aa.angles.yaw_jitter[1]:override("Off")
                refs.aa.angles.yaw[1]:override("180")
                refs.aa.angles.yaw[2]:override(14)
                refs.aa.angles.body_yaw[1]:override("Off")
            end
        end
    end

    if menu.antiaim.override_spinner then
        local selection = menu.antiaim.override_spinner:get() or {}
        local selected = {}
        for i = 1, #selection do
            selected[selection[i]] = true
        end

        local rules = entity.get_game_rules()
        local warmup_active = rules and entity.get_prop(rules, "m_bWarmupPeriod") == 1
        local should_spin = (warmup_active and selected["Warmup"]) or (are_enemies_dead() and selected["No enemies"])

        if should_spin then
            refs.aa.angles.pitch[1]:override("Custom")
            refs.aa.angles.pitch[2]:override(0)
            refs.aa.angles.yaw[1]:override("Spin")
            refs.aa.angles.yaw[2]:override(100)
            refs.aa.angles.yaw_jitter[1]:override("Off")
            refs.aa.angles.yaw_jitter[2]:override(0)
            refs.aa.angles.body_yaw[1]:override("Static")
            refs.aa.angles.body_yaw[2]:override(1)
            refs.aa.angles.body_free[1]:override(false)
            refs.aa.angles.edge_yaw:override(false)
        end
    end

    if menu.antiaim.features ~= nil and menu.antiaim.features:get("Avoid Backstab") then
        local players = entity.get_players(true)
        local lp_x, lp_y, lp_z = entity.get_prop(lp, "m_vecOrigin")
        for i = 1, #players do
            local weapon = entity.get_player_weapon(players[i])
            if weapon and entity.get_classname(weapon) == "CKnife" then
                local ex, ey, ez = entity.get_prop(players[i], "m_vecOrigin")
                if anti_knife_dist(lp_x, lp_y, lp_z, ex, ey, ez) <= (menu.antiaim.avoid_slider and menu.antiaim.avoid_slider:get() or 0) then
                    refs.aa.angles.yaw[2]:override(180)
                    refs.aa.angles.yaw_base[1]:override("At targets")
                end
            end
        end
    end
end

callback.setup_command:set(defensive_update_shift)
callback.setup_command:set(aa_setup)
callback.weapon_fire:set(function(event)
    local shooter = event and client.userid_to_entindex(event.userid) or nil
    if shooter and entity.is_enemy(shooter) then priora_jitter_trigger("Enemy shot") end
end)
callback.player_hurt:set(function(event)
    local victim = event and client.userid_to_entindex(event.userid) or nil
    if victim and victim == entity.get_local_player() then priora_jitter_trigger("Damage") end
end)
callback.bullet_impact:set(function(event)
    local shooter = event and client.userid_to_entindex(event.userid) or nil
    local lp = entity.get_local_player()
    if shooter and lp and entity.is_enemy(shooter) then
        local x, y, z = entity.get_prop(lp, "m_vecOrigin")
        if x and event.x then
            local dx, dy, dz = event.x - x, event.y - y, event.z - z
            if dx * dx + dy * dy + dz * dz <= 32400 then priora_jitter_trigger("Near miss") end
        end
    end
end)
callback.round_start:set(function()
    _G.PRIORA_ADV_JITTER.states = {}
    _G.PRIORA_ADV_JITTER.triggers = {}
end)

-- AA Correction: post-process override поверх builder/settings не трогая значения меню
local aa_correction_tick = 0
local aa_correction_side = 1
callback.setup_command:set(function(cmd)
    if not (menu.antiaim and menu.antiaim.correction_enable and menu.antiaim.correction_enable:get()) then
        return
    end
    if not (refs.aa and refs.aa.enabled and refs.aa.enabled:get()) then
        return
    end
    local lp = entity.get_local_player()
    if not lp or not entity.is_alive(lp) then return end

    local mode = menu.antiaim.correction_mode and menu.antiaim.correction_mode:get() or "Micro Jitter"
    local strength = menu.antiaim.correction_strength and menu.antiaim.correction_strength:get() or 60
    local t = globals.tickcount()

    -- Micro Jitter: до��авляет небольшое смещение которое resolver воспринимает как баг паттерна
    if mode == "Micro Jitter" then
        local shift = math.floor((strength / 100) * 29)
        local sign = (t % 2 == 0) and 1 or -1
        local cur = refs.aa.angles.yaw[2]:get() or 0
        refs.aa.angles.yaw[2]:override(clamp_yaw(normalize_yaw(cur + sign * shift)))

    -- Desync Shift: принудительно инвертирует десинк сторо��у каждые N тиков
    elseif mode == "Desync Shift" then
        local interval = math.max(1, math.floor((1 - strength / 100) * 8) + 1)
        if t - aa_correction_tick >= interval then
            aa_correction_side = -aa_correction_side
            aa_correction_tick = t
        end
        local cur_body = refs.aa.angles.body_yaw[2]:get() or 0
        refs.aa.angles.body_yaw[2]:override(math.clamp(cur_body * aa_correction_side, -58, 58))

    -- Jitter + Shift: комбинация обоих — максимально ломает resolver
    elseif mode == "Jitter + Shift" then
        local shift = math.floor((strength / 100) * 22)
        local sign = (t % 2 == 0) and 1 or -1
        local cur = refs.aa.angles.yaw[2]:get() or 0
        refs.aa.angles.yaw[2]:override(clamp_yaw(normalize_yaw(cur + sign * shift)))

        local interval = math.max(1, math.floor((1 - strength / 100) * 6) + 1)
        if t - aa_correction_tick >= interval then
            aa_correction_side = -aa_correction_side
            aa_correction_tick = t
        end
        local cur_body = refs.aa.angles.body_yaw[2]:get() or 0
        refs.aa.angles.body_yaw[2]:override(math.clamp(cur_body * aa_correction_side, -58, 58))
    end
end)
callback.predict_command:set(function(cmd)
    if not cmd or cmd.command_number ~= breaker.cmd then
        return
    end

    local lp = entity.get_local_player()
    if not lp or not entity.is_alive(lp) then
        breaker.defensive = 0
        breaker.defensive_check = 0
        breaker.cmd = 0
        defensive.ticks = 0
        defensive.active = false
        defensive.mode = "idle"
        return
    end

    local tickbase = entity.get_prop(lp, "m_nTickBase") or 0
    if breaker.defensive_check == 0 then
        breaker.defensive_check = tickbase
    end
    breaker.defensive = math.abs(tickbase - breaker.defensive_check)
    breaker.defensive_check = math.max(tickbase, breaker.defensive_check)
    breaker.cmd = 0

    defensive.ticks = breaker.defensive
    defensive.active = breaker.defensive >= 4
    defensive.mode = defensive.active and "defensive" or "idle"
end)
callback.run_command:set(function(cmd)
    if not cmd then
        return
    end

    local lp = entity.get_local_player()
    if lp and entity.is_alive(lp) and cmd.chokedcommands == 0 then
        local ox, oy, oz = entity.get_prop(lp, "m_vecOrigin")
        if ox and oy then
            if breaker.last_origin then
                local dx = ox - breaker.last_origin[1]
                local dy = oy - breaker.last_origin[2]
                breaker_push_tp(dx * dx + dy * dy)
            end
            breaker.last_origin = {ox, oy, oz or 0}
        end
    end

    breaker.cmd = cmd.command_number or 0
end)
callback.net_update_end:set(function()
    defensive_update_defensive_tk()
end)
callback.bullet_impact:set(function(e)
    if not (menu.other.visuals.tracer and menu.other.visuals.tracer:get()) then return end
    if client.userid_to_entindex(e.userid) ~= entity.get_local_player() then return end
    local lx, ly, lz = client.eye_position()
    tracer_queue[globals.tickcount()] = {lx, ly, lz, e.x, e.y, e.z, globals.curtime() + 1.5}
end)

callback.round_start:set(function()
    tracer_queue = {}
end)

callback.round_start:set(function()
    breaker_reset()
end)
callback.player_connect_full:set(function(event)
    local ent = event and client.userid_to_entindex(event.userid)
    if ent and ent == entity.get_local_player() then
        breaker_reset()
    end
end)
local last_track = 0
local tracked = 0

callback.player_hurt:set(function(event)
	if client.userid_to_entindex(event.userid) == game.me then
		last_track = globals.tickcount()
        if anti_brute then
            anti_brute:trigger_damage()
        end
	end
end)

callback.bullet_impact:set(function(event)
    if not game.alive or tracked == globals.tickcount() then
        return
    end

    local attacker = client.userid_to_entindex(event.userid)

    if not attacker or not entity.is_enemy(attacker) or entity.is_dormant(attacker) then
        return
    end

    local bullet = vector(event.x, event.y, event.z)
    local attack_v = vector(entity.get_origin(attacker))

    attack_v.z = attack_v.z + 64

    local distance = {}
    local players = entity.get_players()

    for i = 1, #players do
        local player = players[i]

        if not entity.is_enemy(player) then
            local vec3d = vector(entity.hitbox_position(player, 0))
            local to2d = math.closest_ray_point(vec3d, attack_v, bullet)

            distance[player == game.me and 0 or #distance + 1] = vec3d:dist(to2d)
        end
    end

    if distance[0] and (#distance == 0 or distance[0] < math.min(unpack(distance))) and distance[0] < 80 then
        data.statx.selfmiss = data.statx.selfmiss + 1
        tracked = globals.tickcount()
        if anti_brute then
            anti_brute:trigger_miss()
        end
    end
end)

extra.charge_fix = {
    work = function(self)
        local enable = refs.rage.dotap.val[1]:get() and refs.rage.dotap.val[1]:get_hotkey()

        if enable and not game.charged and entity.in_air(game.me) then 
            refs.rage.enabled:set(false)
        else
            refs.rage.enabled:set(true)
        end
    end,

    release = function(self)
        menu.other.misc.charge_fix:set_event("setup_command", guarded_event(self.work))
        menu.other.misc.charge_fix:set_callback(function(check)
            if check.value == false then 
                refs.rage.enabled:set(true)
            end
        end)
    end
}

extra.unlock_duck = {
    check = true,

    work = function(self, cmd)
        local speed = 1.01

        if game.velocity > 3.2 then
            return
        end

        if entity.in_duck(game.me) or refs.rage.duck[1]:get() then
            speed = speed * 2.94117647
        end
    
        self.check = self.check or false
    
        if self.check then
            cmd.sidemove = cmd.sidemove + speed
        else
            cmd.sidemove = cmd.sidemove - speed
        end

        self.check = not self.check
    end,

    release = function(self)
        menu.other.misc.duck_speed:set_event("setup_command", guarded_event(function(cmd) 
            self:work(cmd) 
        end))
    end
}

extra.fast_ladder = {
    work = function(self, cmd)
        local me = entity.get_local_player()
        if not me then
            return
        end
        local pitch = select(1, client.camera_angles())
        if entity.get_prop(me, "m_MoveType") == 9 then
            if cmd.in_jump == 1 then
                return
            end
            local key_w = client.key_state(0x57)
            local key_s = client.key_state(0x53)
            local key_a = client.key_state(0x41)
            local key_d = client.key_state(0x44)
            local forwardmove = (key_w and 1 or 0) + (key_s and -1 or 0)
            local sidemove = (key_d and 1 or 0) + (key_a and -1 or 0)
            cmd.yaw = math.floor(cmd.yaw + 0.5)
            cmd.roll = 0
            if forwardmove == 0 then
                if sidemove ~= 0 then
                    cmd.pitch = 89
                    cmd.yaw = cmd.yaw + 180
                    if sidemove < 0 then
                        cmd.in_moveleft = 0
                        cmd.in_moveright = 1
                    end
                    if sidemove > 0 then
                        cmd.in_moveleft = 1
                        cmd.in_moveright = 0
                    end
                end
            end
            if forwardmove > 0 then
                if pitch < 45 then
                    cmd.pitch = 89
                    cmd.in_moveright = 1
                    cmd.in_moveleft = 0
                    cmd.in_forward = 0
                    cmd.in_back = 1
                    if sidemove == 0 then
                        cmd.yaw = cmd.yaw + 90
                    end
                    if sidemove < 0 then
                        cmd.yaw = cmd.yaw + 150
                    end
                    if sidemove > 0 then
                        cmd.yaw = cmd.yaw + 30
                    end
                end
            end
            if forwardmove < 0 then
                cmd.pitch = 89
                cmd.in_moveleft = 1
                cmd.in_moveright = 0
                cmd.in_forward = 1
                cmd.in_back = 0
                if sidemove == 0 then
                    cmd.yaw = cmd.yaw + 90
                end
                if sidemove > 0 then
                    cmd.yaw = cmd.yaw + 150
                end
                if sidemove < 0 then
                    cmd.yaw = cmd.yaw + 30
                end
            end
        end
    end,

    release = function(self)
        menu.other.misc.fast_ladder:set_event("setup_command", guarded_event(function(cmd)
            self:work(cmd)
        end))
    end
}

extra.hideshots_fix = {
    apply = function(self, enabled)
        if refs.aa.fl.enabled[1] and refs.aa.fl.enabled[1].override then
            if enabled then
                refs.aa.fl.enabled[1]:override(false)
            else
                refs.aa.fl.enabled[1]:override()
            end
        end
    end,
    work = function(self)
        if not (menu.ragebot and menu.ragebot.hideshots_fix and menu.ragebot.hideshots_fix:get()) then
            self:apply(false)
            return
        end

        local is_fake_duck = refs.rage.duck[1]:get() and refs.rage.duck[1]:get_hotkey()
        local is_double_tap = refs.rage.dotap.val[1]:get() and refs.rage.dotap.val[1]:get_hotkey()
        local is_onshot = refs.aa.other.osaa[1]:get() and refs.aa.other.osaa[1]:get_hotkey()

        local should_update = is_onshot and not is_double_tap and not is_fake_duck
        self:apply(should_update)
    end,
    release = function(self)
        if menu.ragebot then
        menu.ragebot.hideshots_fix:set_event("setup_command", guarded_event(function()
            self:work()
        end))
        menu.ragebot.hideshots_fix:set_event("paint_ui", guarded_event(function()
            self:apply(false)
        end))
        menu.ragebot.hideshots_fix:set_event("shutdown", guarded_event(function()
            self:apply(false)
        end, true))
        end
    end
}

extra.hitchance = {
    work = function(self)
        if not hitchance_ref then
            return
        end

        local lp = game.me or entity.get_local_player()
        if not lp or not entity.is_alive(lp) then
            return
        end

        if menu.ragebot then
        ui.set(hitchance_ref, menu.ragebot.hitchance_default:get())

        local flags = entity.get_prop(lp, "m_fFlags") or 0
        local in_air = bit.band(flags, 1) == 0
        if menu.ragebot.hitchance_in_air:get() and in_air then
            ui.set(hitchance_ref, menu.ragebot.hitchance_in_air_val:get())
        end

        if menu.ragebot.hitchance_override_key:get() then
            ui.set(hitchance_ref, menu.ragebot.hitchance_override:get())
        end
        end -- menu.ragebot
    end,

    release = function(self)
        if hitchance_ref ~= nil then
            if menu.ragebot then
            menu.ragebot.hitchance_default:set_event("setup_command", guarded_event(function()
                self:work()
            end))
            menu.ragebot.hitchance_default:set_event("shutdown", guarded_event(function()
                ui.set_visible(hitchance_ref, true)
            end, true))
            end
        end
    end
}

extra.ragebot_prioraclub = {
    lc_positions = {},
    lc_flag = false,
    lc_tickbase_max = 0,

    dt_forced = false,
    dt_prev = nil,

    recharge_override = false,
    recharge_prev = nil,

    autostop_forced = false,
    autostop_prev = nil,
    autostop_until = 0,

    body_target = nil,
    body_keys = {
        enable = {"Force body yaw", "Force Body Yaw"},
        value = {"Force body yaw value", "Force Body Yaw Value", "force body yaw value"}
    },

    plist_ready = function(self)
        return plist ~= nil and type(plist.set) == "function"
    end,

    plist_set = function(self, player, keys, value)
        if not player or not self:plist_ready() then
            return
        end
        for i = 1, #keys do
            pcall(plist.set, player, keys[i], value)
        end
    end,

    read_rage_enabled = function(self)
        if refs.rage.enabled and refs.rage.enabled.get then
            return refs.rage.enabled:get()
        end
        local ok, value = pcall(function()
            return refs.rage.enabled()
        end)
        return ok and value == true
    end,

    write_rage_enabled = function(self, state)
        if refs.rage.enabled and refs.rage.enabled.set then
            refs.rage.enabled:set(state == true)
        end
    end,

    prioraclub_reset_body_fix = function(self)
        if self.body_target then
            self:plist_set(self.body_target, self.body_keys.enable, false)
            self:plist_set(self.body_target, self.body_keys.value, 0)
            self.body_target = nil
        end
    end,

    prioraclub_get_local_velocity = function(self, lp)
        local vx, vy = entity.get_prop(lp, "m_vecVelocity")
        return math.sqrt((vx or 0) * (vx or 0) + (vy or 0) * (vy or 0))
    end,

    prioraclub_get_closest_enemy_distance = function(self, lp)
        local lx, ly, lz = entity.get_prop(lp, "m_vecOrigin")
        if not lx then
            return 9999
        end

        local closest = 9999
        for _, enemy in ipairs(entity.get_players(true) or {}) do
            if entity.is_alive(enemy) then
                local ex, ey = entity.get_prop(enemy, "m_vecOrigin")
                if ex then
                    local dx, dy = ex - lx, ey - ly
                    local dist = math.sqrt(dx * dx + dy * dy)
                    if dist < closest then
                        closest = dist
                    end
                end
            end
        end
        return closest
    end,

    prioraclub_track_lc = function(self, cmd, lp)
        if not lp or not entity.is_alive(lp) then
            self.lc_positions = {}
            self.lc_flag = false
            return false, 0
        end

        local now = vector(entity.get_origin(lp))
        local time_window = math.max(2, math.floor((1 / globals.tickinterval()) + 0.5))

        if cmd.chokedcommands == 0 then
            self.lc_positions[#self.lc_positions + 1] = now

            if #self.lc_positions >= time_window then
                local oldest = self.lc_positions[1]
                self.lc_flag = oldest ~= nil and (now - oldest):lengthsqr() > 4096
            end
        end

        while #self.lc_positions > time_window do
            table.remove(self.lc_positions, 1)
        end

        local tickbase = entity.get_prop(lp, "m_nTickBase") or 0
        if math.abs(tickbase - self.lc_tickbase_max) > 64 then
            self.lc_tickbase_max = tickbase
        end
        if tickbase > self.lc_tickbase_max then
            self.lc_tickbase_max = tickbase
        end

        local defensive_left = 0
        if self.lc_tickbase_max > tickbase then
            defensive_left = math.min(14, math.max(0, self.lc_tickbase_max - tickbase - 1))
        end

        return self.lc_flag, defensive_left
    end,

    prioraclub_apply_body_yaw_fix = function(self)
        if not (self.ref.body_yaw_fix and self.ref.body_yaw_fix:get()) then
            self:prioraclub_reset_body_fix()
            return
        end

        if not self:plist_ready() then
            return
        end

        local target = client.current_threat()
        if not target or not entity.is_enemy(target) or not entity.is_alive(target) then
            self:prioraclub_reset_body_fix()
            return
        end

        if self.body_target and self.body_target ~= target then
            self:plist_set(self.body_target, self.body_keys.enable, false)
            self:plist_set(self.body_target, self.body_keys.value, 0)
        end

        local animstate = entity.get_animstate(target)
        local pitch, eye_yaw = entity.get_prop(target, "m_angEyeAngles")
        if not animstate or eye_yaw == nil then
            return
        end

        local goal_feet = animstate.goal_feet_yaw or eye_yaw
        local body_yaw = math.clamp(math.floor(normalize_yaw(eye_yaw - goal_feet)), -58, 58)

        self:plist_set(target, self.body_keys.enable, true)
        self:plist_set(target, self.body_keys.value, body_yaw)
        self.body_target = target
    end,

    prioraclub_apply_lagcomp_fix = function(self, cmd, lp)
        if not (self.ref.lc_fix ~= nil and self.ref.lc_fix:get()) then
            return
        end

        local lc, defensive_left = self:prioraclub_track_lc(cmd, lp)
        if lc or defensive_left > 0 then
            cmd.force_defensive = true
        end
    end,

    prioraclub_apply_off_dt_hs = function(self)
        if not (self.ref.off_dt_hs ~= nil and self.ref.off_dt_hs:get()) then
            if self.dt_forced then
                refs.rage.dotap.val[1]:set(self.dt_prev == true)
                self.dt_forced = false
                self.dt_prev = nil
            end
            return
        end

        local hs_active = refs.aa.other.osaa[1]:get() and refs.aa.other.osaa[1]:get_hotkey()
        if hs_active then
            if not self.dt_forced then
                self.dt_prev = refs.rage.dotap.val[1]:get()
                refs.rage.dotap.val[1]:set(false)
                self.dt_forced = true
            end
        elseif self.dt_forced then
            refs.rage.dotap.val[1]:set(self.dt_prev == true)
            self.dt_forced = false
            self.dt_prev = nil
        end
    end,

    prioraclub_apply_unsafe_recharge = function(self, lp)
        if not (self.ref.unsafe_recharge ~= nil and self.ref.unsafe_recharge:get()) then
            if self.recharge_override then
                self:write_rage_enabled(self.recharge_prev == true)
                self.recharge_override = false
                self.recharge_prev = nil
            end
            return
        end

        if not lp or not entity.is_alive(lp) then
            return
        end

        local dt_active = refs.rage.dotap.val[1]:get() and refs.rage.dotap.val[1]:get_hotkey()
        local hs_active = refs.aa.other.osaa[1]:get() and refs.aa.other.osaa[1]:get_hotkey()
        local duck_active = refs.rage.duck[1]:get() and refs.rage.duck[1]:get_hotkey()

        local should_disable = (dt_active or hs_active) and not game.charged and not duck_active

        if should_disable then
            if not self.recharge_override then
                self.recharge_prev = self:read_rage_enabled()
                self:write_rage_enabled(false)
                self.recharge_override = true
            end
        elseif self.recharge_override then
            self:write_rage_enabled(self.recharge_prev == true)
            self.recharge_override = false
            self.recharge_prev = nil
        end
    end,

    prioraclub_apply_fix_autostop = function(self, lp)
        local quick_stop = quick_stop_ref and quick_stop_ref[1]
        if quick_stop == nil then
            return
        end

        if not (self.ref.fix_autostop ~= nil and self.ref.fix_autostop:get()) then
            if self.autostop_forced then
                ui.set(quick_stop, self.autostop_prev == true)
                self.autostop_forced = false
                self.autostop_prev = nil
            end
            return
        end

        if not lp or not entity.is_alive(lp) then
            return
        end

        local velocity = self:prioraclub_get_local_velocity(lp)
        local distance = self:prioraclub_get_closest_enemy_distance(lp)

        if distance < 350 and velocity > 30 then
            self.autostop_until = globals.curtime() + 0.5
        end

        local need_force = globals.curtime() < self.autostop_until and velocity > 8
        if need_force then
            if not self.autostop_forced then
                self.autostop_prev = ui.get(quick_stop)
                self.autostop_forced = true
            end
            ui.set(quick_stop, true)
        elseif self.autostop_forced then
            ui.set(quick_stop, self.autostop_prev == true)
            self.autostop_forced = false
            self.autostop_prev = nil
        end
    end,

    on_setup_command = function(self, cmd)
        local lp = entity.get_local_player()
        self:prioraclub_apply_lagcomp_fix(cmd, lp)
        self:prioraclub_apply_off_dt_hs()
        self:prioraclub_apply_unsafe_recharge(lp)
        self:prioraclub_apply_fix_autostop(lp)
    end,

    on_net_update_end = function(self)
        self:prioraclub_apply_body_yaw_fix()
    end,

    on_shutdown = function(self)
        self:prioraclub_reset_body_fix()
        if self.dt_forced then
            refs.rage.dotap.val[1]:set(self.dt_prev == true)
            self.dt_forced = false
            self.dt_prev = nil
        end
        if self.recharge_override then
            self:write_rage_enabled(self.recharge_prev == true)
            self.recharge_override = false
            self.recharge_prev = nil
        end
        local quick_stop = quick_stop_ref and quick_stop_ref[1]
        if quick_stop and self.autostop_forced then
            ui.set(quick_stop, self.autostop_prev == true)
            self.autostop_forced = false
            self.autostop_prev = nil
        end
    end,

    release = function(self)
        self.ref = {
            body_yaw_fix = (menu.ragebot and menu.ragebot.prioraclub_body_yaw_fix),
            lc_fix = (menu.ragebot and menu.ragebot.prioraclub_lc_fix),
            off_dt_hs = (menu.ragebot and menu.ragebot.prioraclub_off_dt_hs),
            unsafe_recharge = (menu.ragebot and menu.ragebot.prioraclub_unsafe_recharge),
            fix_autostop = (menu.ragebot and menu.ragebot.prioraclub_fix_autostop)
        }
    end
}


extra.ragebot_helpers = {
    work = function(self, cmd)
        -- Auto peek helper removed
        -- Resolver helper removed
    end,

    release = function(self)
        -- only helpers left are disabled/removed
    end
}

extra.auto_buy = {
    commands = {
        ["-"] = "",
        ["AWP"] = "buy awp",
        ["SCAR-20/G3SG1"] = "buy scar20",
        ["SSG-08"] = "buy ssg08",
        ["Five-7/Tec-9"] = "buy tec9",
        ["P250"] = "buy p250",
        ["Deagle/R8"] = "buy deagle",
        ["Duals"] = "buy elite",
        ["HE"] = "buy hegrenade",
        ["Molotov"] = "buy molotov",
        ["Smoke"] = "buy smokegrenade",
        ["Kevlar"] = "buy vest",
        ["Helmet"] = "buy vesthelm",
        ["Taser"] = "buy taser",
        ["Defuse Kit"] = "buy defuser"
    },

    work = function(self)
        local ref = self.ref

        for _, item in ipairs({ref.prim, ref.second}) do
            local cmd = self.commands[item:get()]
            if cmd and cmd ~= "" then
                client.exec(cmd)
            end
        end

        for _, group in ipairs({ref.nades, ref.other}) do
            for _, name in ipairs(group:get()) do
                local cmd = self.commands[name]
                if cmd and cmd ~= "" then
                    client.exec(cmd)
                end
            end
        end
    end,

    release = function(self)
        self.ref = menu.other.misc.buybot

        self.ref.val:set_event("round_prestart", guarded_event(function()
            if self.ref.val:get() then
                self:work()
            end
        end))
    end
}

extra.animate_zoom = {
    ref = menu.other.visuals.zoom,
    value = 0,

    work = function(self, player) -- fov / speed
        self.value = animate.lerp(self.value, game.scope.open and 1 or 0, self.ref.speed:get())
        local fov = refs.misc.fov:get() - self.ref.fov:get() * self.value

        if self.value > 0 then 
            player.fov = fov
        end
    end,

    release = function(self)
        self.ref.val:set_event("override_view", guarded_event(function(player)
            self:work(player)
        end))
        self.ref.val:set_callback(function(check)
            refs.misc.fovscope:set_enabled(not check.value)

            if check.value then 
                refs.misc.fovscope:override(0)
            else 
                refs.misc.fovscope:override()
            end
        end)
    end
}

extra.aspect_ratio = {
    last = nil,

    apply = function(self, mult)
        local screen_w, screen_h = client.screen_size()
        if not screen_w or not screen_h then
            return
        end

        local aspectratio_value = 0
        if mult and mult ~= 1 then
            aspectratio_value = (screen_w * mult) / screen_h
        end

        if self.last == aspectratio_value then
            return
        end

        self.last = aspectratio_value
        client.set_cvar("r_aspectratio", aspectratio_value)
    end,

    work = function(self)
        if not menu.other.visuals.aspect_ratio.val:get() then
            self:apply(1)
            return
        end

        local value = menu.other.visuals.aspect_ratio.value:get()
        local mult = 2 - (value * 0.01)
        self:apply(mult)
    end,

    release = function(self)
        menu.other.visuals.aspect_ratio.val:set_event("paint_ui", guarded_event(function()
            self:work()
        end))
        menu.other.visuals.aspect_ratio.val:set_event("shutdown", guarded_event(function()
            self:apply(1)
        end, true))
        menu.other.visuals.aspect_ratio.val:set_callback(function(check)
            if not check.value then
                self:apply(1)
            else
                self:work()
            end
        end, true)
        if menu.other.visuals.aspect_ratio.value and menu.other.visuals.aspect_ratio.value.set_callback then
            menu.other.visuals.aspect_ratio.value:set_callback(function()
                self:work()
            end, true)
        end
    end
}

extra.thirdperson = {
    apply = function(self)
        local ref = menu.other.visuals.thirdperson
        if not ref or not ref.val then
            return
        end

        if not ref.val:get() then
            return
        end

        local dist = ref.distance and ref.distance:get() or 125
        cvar.c_mindistance:set_int(dist)
        cvar.c_maxdistance:set_int(dist)
    end,

    reset = function(self)
    end,

    release = function(self)
        if not (menu.other.visuals and menu.other.visuals.thirdperson and menu.other.visuals.thirdperson.val) then
            return
        end

        menu.other.visuals.thirdperson.val:set_event("paint_ui", guarded_event(function()
            self:apply()
        end))
        menu.other.visuals.thirdperson.val:set_event("shutdown", guarded_event(function()
            self:reset()
        end, true))
        menu.other.visuals.thirdperson.val:set_callback(function(check)
            if not check.value then
                self:reset()
            else
                self:apply()
            end
        end, true)

        if menu.other.visuals.thirdperson.distance and menu.other.visuals.thirdperson.distance.set_callback then
            menu.other.visuals.thirdperson.distance:set_callback(function()
                self:apply()
            end, true)
        end
    end
}

extra.fast_fall = {
    work = function(self, cmd)
        if not menu.other.misc.fast_fall:get_hotkey() then return end
        if game.charged and game.target and entity.flag(game.target, "HIT") then
            cmd.discharge_pending = true
            cmd.in_jump = 0
            cmd.in_duck = 1
            cmd.sidemove = 0
        end
    end,

    release = function(self)
        menu.other.misc.fast_fall:set_event("setup_command", guarded_event(function(cmd)
            self:work(cmd)
        end))
        menu.other.misc.fast_fall:set_callback(function(check)
            if check.value then 
                menu.other.misc.charge_fix:set_enabled(false)
                menu.other.misc.charge_fix:override(true)
            else
                menu.other.misc.charge_fix:set_enabled(true)
                menu.other.misc.charge_fix:override()
            end
        end)
    end
}

extra.clantag = {
    enable = false,
    list = {
        "",
        "p",
        "pr",
        "pri",
        "prio",
        "prior",
        "priora",
        "prioraс",
        "prioraсl",
        "prioraсlu",
        "prioraсlub",
        "prioraсlub",
        "prioraсlub",
        "prioraсlu",
        "prioraсl",
        "prioraсl",
        "prioraс",
        "priora",
        "prior",
        "prio",
        "pri",
        "pr",
        "p",
        "",
        "",
    }, last = 0,

    work = function()
        local current = math.floor(globals.curtime() * 3) % #extra.clantag.list + 1
    
        if current == extra.clantag.last then
            return
        end

        extra.clantag.last = current

        client.set_clan_tag(extra.clantag.list[current])
        refs.misc.clantag:override(false)
        refs.misc.clantag:set_enabled(false)
    end,

    release = function(self)
        menu.other.misc.clantag:set_event("net_update_end", guarded_event(self.work))
        menu.other.misc.clantag:set_callback(function(check)
            if not check.value then 
                client.set_clan_tag()
                refs.misc.clantag:set_enabled(true)
                refs.misc.clantag:override()
            end
        end, true)
    end
}

extra.trashtalk = {
    phrases = {
        ["kill"] = {
            "ангельские хорни -> discord.gg/cpg3GxwUXq",
            "три��уны в колизее",
            "адские пытки",
            "��оантропическое расстройство",
            "god wish i had PRIORACLUB $$$",
            "я еду в тотенхэм",
            "hood2hood ◣◢",
            "𝙮𝙤𝙪𝙩𝙪𝙗𝙚.𝙘𝙤𝙢/@𝙚𝙫𝙞𝙡𝙙𝙚𝙖𝙡𝙚𝙧𝙨",
            ".::КеМеРоВо::.",
            "салют",
            "ꊐꏿꅓꂅ10 ꉣꂅꉸꊐꌗꏿꅓꁲ",
            "$ STAY BURGERGODZ $",
            "Стаки, кс����ати, это хорошо",
            "kiss me thru the phone",
            "Wʜᴇɴ I ᴀᴜᴛᴏ ᴡᴀʟʟ, ᴀʟʟ ᴅᴏɢs ᴀʀᴇ sɪʟᴇɴᴛ",
            "【﻿нищееб】",
            "This dogs dont have chance against prioraclub",
            "go beg for update from ur lua dev, trash like you belongs nowhere",
        }
    },
    send = function(self, mode, entit)
        local phrases_list = self.phrases[mode]
        if not phrases_list or #phrases_list == 0 then
            return
        end
        
        local phrase = math.random_string(phrases_list)
        local target_name = entity.get_player_name(entit) or "target"
        local formated = phrase:gsub("%%", target_name)
        
        client.exec("say " .. formated)
    end,

    work = function(e)
        local mode = menu.other.misc.trashtalk.mode
        local victim = client.userid_to_entindex(e.userid)
        local attacker = client.userid_to_entindex(e.attacker) 

        if mode:get("On kill") and attacker == game.me and victim ~= game.me then 
            extra.trashtalk:send("kill", victim)
        end
    end,

    release = function(self)
        menu.other.misc.trashtalk.val:set_event("player_death", guarded_event(function(e)
            self.work(e)
        end))
    end
}

extra.breaker = { -- @flag102
    ref = menu.other.misc.breaker,

    work = function(self)
        local movement = refs.aa.other.legs[1]
        local animation = {
            Static = function()
                movement:override("Always slide")
                entity.set_prop(game.me, "m_flPoseParameter", 0, 0)
            end,

            Jitter = function()
                movement:override("Always slide")

                entity.set_prop(game.me, "m_flPoseParameter", 1, globals.tickcount() % 4 > 1 and 0.5 or 1)

                if globals.tickcount() % 4 > 1 then
                    entity.set_prop(game.me, "m_flPoseParameter", 0, 0)
                end
            end,

            Moonwalk = function(add)
                movement:override("Never slide")
                entity.set_prop(game.me, "m_flPoseParameter", 0, 7)

                local left = entity.get_animlayer(game.me, 6)
                local right = entity.get_animlayer(game.me, 4)

                left.weight = 1
                right.weight = 0

                if add:get("Moonwalk+") then 
                    local cycle = globals.realtime() * 0.7 % 2

                    if cycle > 1 then
                        cycle = 1 - (cycle - 1)
                    end

                    left.cycle = cycle
                end
            end,

            Earthquake = function()
                local anim = entity.get_animlayer(game.me, 12)

                anim.weight = client.random_float(0, 2.5)
            end
        }

        if game.alive then 
            local add = self.ref.submode

            if self.ref.mode.value ~= "Off" then 
                animation[self.ref.mode.value](add)
            end

            if add:get("Static legs in air") then 
                entity.set_prop(game.me, "m_flPoseParameter", 1, 6)
            end

            local animstate = entity.get_animstate(game.me)
            if add:get("Pitch zero land") and animstate.hit_in_ground_animation then 
                entity.set_prop(game.me, "m_flPoseParameter", 0.5, 12)
            end
        end
    end,

    release = function(self)
        self.ref.val:set_event("pre_render", guarded_event(function()
            self:work()
        end))
    end
}

extra.filter = {
    work = function(check)
        cvar.con_filter_enable:set_int(check.value and 2 or 0)
        cvar.con_filter_text:set_string(check.value and "PrioraClub" or "")
    end,

    release = function(self)
        menu.other.misc.filter:set_callback(self.work, true)
    end
}



for tab, func in next, extra do
    func:release()
end

local function update_visual_color_visibility()
    local show_watermark = menu.other.visuals.watermark.val:get()
    local style = menu.other.visuals.watermark.style and menu.other.visuals.watermark.style:get() or nil
    local show_colors = show_watermark and style ~= "Alternative"
    menu.other.visuals.watermark.colors.first:set_visible(show_colors)
    menu.other.visuals.watermark.colors.second:set_visible(show_colors and style ~= "Wings Modern" and style ~= "Branded")
end

local function update_menu_tab_label()
    -- tab_label is now empty, banner handles the display
end

local function update_menu_color_labels()
    local mr, mg, mb, ma = unpack({menu.home.colors.first:get()})

    pui.macros.hex1 = clr.rgb(mr, mg, mb, ma):hex()
    pui.macros.hex2 = pui.macros.hex1
    pui.macros.v = clr.rgb(mr, mg, mb, ma):hexa(true)
    pui.macros.m = pui.macros.v .. "\r"

    update_menu_tab_label()
end


menu.other.visuals.crosshair.val:set_callback(function(check)
    update_visual_color_visibility()
end, true)
if menu.other.visuals.crosshair.type and menu.other.visuals.crosshair.type.set_callback then
    menu.other.visuals.crosshair.type:set_callback(function()
        update_visual_color_visibility()
    end, true)
end


local function sanitize_watermark_text(text)
    if not text then return nil end
    text = tostring(text)
    text = text:gsub("\a%x%x%x%x%x%x%x%x", "")
               :gsub("\a%x%x%x%x%x%x", "")
    text = text:gsub("%s+", " " ):gsub("^%s+", ""):gsub("%s+$", "")
    return text
end
menu.other.visuals.watermark.val:set_callback(function(check)
    update_visual_color_visibility()
end, true)

menu.home.colors.first:set_callback(function()
    update_menu_color_labels()
end, true)

local viewmodel_options = {false, false, false}
local viewmodel_shot = {time = 0, pitch = 0, yaw = 0}
local viewmodel_vec = vector(0, 0, 0)

local vm_set_abs_angles = nil
local vm_entity_list = nil
local vm_get_client_entity = nil
local vm_weaponsystem_raw = nil
local vm_get_weapon_info = nil

do
    local ok = pcall(function()
        vm_set_abs_angles = ffi.cast("void(__thiscall*)(void*, const Vector*)", client.find_signature("client.dll", "\x55\x8B\xEC\x83\xE4\xF8\x83\xEC\x64\x53\x56\x57\x8B\xF1"))
        vm_entity_list = ffi.cast("void***", client.create_interface("client.dll", "VClientEntityList003"))
        vm_get_client_entity = ffi.cast("uintptr_t (__thiscall*)(void*, int)", vm_entity_list[0][3])
    end)

    if not ok then
        vm_set_abs_angles = nil
        vm_entity_list = nil
        vm_get_client_entity = nil
    end

    local ok_scope = pcall(function()
        if not vtable_thunk then
            return
        end
        local ccsweaponinfo_t = [[
            struct {
                char __pad_0x0000[0x1cd];
                bool hide_vm_scope;
            }
        ]]
        local match = client.find_signature("client_panorama.dll", "\x8B\x35\xCC\xCC\xCC\xCC\xFF\x10\x0F\xB7\xC0")
        if not match then
            return
        end
        vm_weaponsystem_raw = ffi.cast("void****", ffi.cast("char*", match) + 2)[0]
        vm_get_weapon_info = vtable_thunk(2, ccsweaponinfo_t .. "*(__thiscall*)(void*, unsigned int)")
    end)

    if not ok_scope then
        vm_weaponsystem_raw = nil
        vm_get_weapon_info = nil
    end
end

local function viewmodel_enabled()
    return menu.other.visuals.viewmodel and menu.other.visuals.viewmodel.val:get()
end

local function update_viewmodel_visibility()
    if not viewmodel_enabled() then
        return
    end

    local show = not viewmodel_options[3]
    local vm = menu.other.visuals.viewmodel
    local controls = {vm.in_scope, vm.fov, vm.x, vm.y, vm.z, vm.pitch, vm.yaw, vm.roll}
    for _, element in ipairs(controls) do
        if element and element.set_visible then
            element:set_visible(show)
        end
    end
end

local function update_viewmodel_options()
    local vm = menu.other.visuals.viewmodel
    viewmodel_options[1] = vm.options:get("Follow Aimbot")
    viewmodel_options[2] = vm.options:get("Fakeduck Animation")
    viewmodel_options[3] = vm.options:get("Hide Sliders")
    update_viewmodel_visibility()
end

local function update_viewmodel_cvars()
    if not viewmodel_enabled() then
        return
    end

    cvar.viewmodel_fov:set_raw_float(menu.other.visuals.viewmodel.fov:get())
    cvar.viewmodel_offset_x:set_raw_float(menu.other.visuals.viewmodel.x:get() / 10)
    cvar.viewmodel_offset_y:set_raw_float(menu.other.visuals.viewmodel.y:get() / 10)
    cvar.viewmodel_offset_z:set_raw_float(menu.other.visuals.viewmodel.z:get() / 10)
end

local function viewmodel_aim_fire(event)
    if not (viewmodel_enabled() and viewmodel_options[1]) then
        return
    end

    local lp = entity.get_local_player()
    if not lp or not entity.is_alive(lp) then
        return
    end

    local pitch, yaw = (vector(client.eye_position())):to(vector(event.x, event.y, event.z)):angles()
    viewmodel_shot.time = globals.curtime()
    viewmodel_shot.pitch = pitch
    viewmodel_shot.yaw = yaw
end

local function viewmodel_override_view()
    if not viewmodel_enabled() then
        return
    end
    if not (vm_set_abs_angles and vm_entity_list and vm_get_client_entity) then
        return
    end

    local pitch, yaw = client.camera_angles()
    if viewmodel_shot.time ~= 0 and math.abs(globals.curtime() - viewmodel_shot.time) > 0.5 then
        viewmodel_shot.time = 0
    end

    viewmodel_vec.x = viewmodel_shot.time ~= 0 and viewmodel_shot.pitch or pitch - menu.other.visuals.viewmodel.pitch:get()
    viewmodel_vec.y = viewmodel_shot.time ~= 0 and viewmodel_shot.yaw or yaw - menu.other.visuals.viewmodel.yaw:get()
    viewmodel_vec.z = -menu.other.visuals.viewmodel.roll:get()

    for _, index in pairs(entity.get_all("CPredictedViewModel")) do
        if not entity.is_dormant(index) then
            vm_set_abs_angles(ffi.cast("int*", vm_get_client_entity(vm_entity_list, index)), viewmodel_vec)
        end
    end
end

local function viewmodel_paint()
    if not (viewmodel_enabled() and viewmodel_options[2]) then
        return
    end

    local lp = entity.get_local_player()
    if not lp or not entity.is_alive(lp) then
        return
    end

    local duck_active = false
    if refs.rage.duck then
        if refs.rage.duck.get then
            duck_active = refs.rage.duck:get()
        elseif refs.rage.duck[1] and refs.rage.duck[1].get then
            duck_active = refs.rage.duck[1]:get()
        end
    end

    local offset = duck_active and (entity.get_prop(lp, "m_vecViewOffset[2]") - 48) * 0.5 or 0
    cvar.viewmodel_offset_z:set_raw_float(menu.other.visuals.viewmodel.z:get() / 10 - offset)
end

local function viewmodel_in_scope()
    if not viewmodel_enabled() then
        return
    end
    if not (vm_weaponsystem_raw and vm_get_weapon_info) then
        return
    end

    local lp = entity.get_local_player()
    local weapon = lp and entity.get_player_weapon(lp) or nil
    if not weapon then
        return
    end

    local w_id = entity.get_prop(weapon, "m_iItemDefinitionIndex")
    if not w_id then
        return
    end

    local res = vm_get_weapon_info(vm_weaponsystem_raw, w_id)
    if res then
        res.hide_vm_scope = not menu.other.visuals.viewmodel.in_scope:get()
    end
end

if menu.other.visuals.viewmodel.options and menu.other.visuals.viewmodel.options.set_callback then
    menu.other.visuals.viewmodel.options:set_callback(update_viewmodel_options, true)
end

if menu.other.visuals.viewmodel.val and menu.other.visuals.viewmodel.val.set_callback then
    menu.other.visuals.viewmodel.val:set_callback(function()
        update_viewmodel_options()
        update_viewmodel_cvars()
    end, true)
end

menu.other.visuals.viewmodel.fov:set_callback(update_viewmodel_cvars)
menu.other.visuals.viewmodel.x:set_callback(update_viewmodel_cvars)
menu.other.visuals.viewmodel.y:set_callback(update_viewmodel_cvars)
menu.other.visuals.viewmodel.z:set_callback(update_viewmodel_cvars, true)



local function safe_svg(svg, w, h)
    if renderer.load_svg then
        return renderer.load_svg(svg, w, h)
    end
    return nil
end

local hitgroup_names = {"generic", "head", "chest", "stomach", "left arm", "right arm", "left leg", "right leg", "neck", "?", "gear"}

local aimbot_logs = {
    notify_data = {},
    fire_data = {},
    hitgroup = hitgroup_names,
    notify_cfg = {
        max_items = 5,
        lifetime = 3.5,
        corner_radius = 8,
        bg_color = {0, 0, 0, 200},
        padding = {left = 10, right = 10, text = 6},
        icon_size = 16,
        step = 30
    },
    icons = {
        success = safe_svg([[<svg width="24" height="24" viewBox="0 0 24 24" fill="#ffffff"xmlns="http://www.w3.org/2000/svg "><path fill-rule="evenodd" clip-rule="evenodd" d="M22 12C22 17.5228 17.5228 22 12 22C6.47715 22 2 17.5228 2 12C2 6.47715 6.47715 2 12 2C17.5228 2 22 6.47715 22 12ZM16.0303 8.96967C16.3232 9.26256 16.3232 9.73744 16.0303 10.0303L11.0303 15.0303C10.7374 15.3232 10.2626 15.3232 9.96967 15.0303L7.96967 13.0303C7.67678 12.7374 7.67678 12.2626 7.96967 11.9697C8.26256 11.6768 8.73744 11.6768 9.03033 11.9697L10.5 13.4393L12.7348 11.2045L14.9697 8.96967C15.2626 8.67678 15.7374 8.67678 16.0303 8.96967Z" fill="#ffffff"/></svg>]], 16, 16),
        failed = safe_svg([[<svg width="24" height="24" viewBox="0 0 24 24" fill="#ffffff" xmlns="http://www.w3.org/2000/svg "><path fill-rule="evenodd" clip-rule="evenodd" d="M22 12C22 17.5228 17.5228 22 12 22C6.47715 22 2 17.5228 2 12C2 6.47715 6.47715 2 12 2C17.5228 2 22 6.47715 22 12ZM8.96963 8.96965C9.26252 8.67676 9.73739 8.67676 10.0303 8.96965L12 10.9393L13.9696 8.96967C14.2625 8.67678 14.7374 8.67678 15.0303 8.96967C15.3232 9.26256 15.3232 9.73744 15.0303 10.0303L13.0606 12L15.0303 13.9696C15.3232 14.2625 15.3232 14.7374 15.0303 15.0303C14.7374 15.3232 14.2625 15.3232 13.9696 15.0303L12 13.0607L10.0303 15.0303C9.73742 15.3232 9.26254 15.3232 8.96965 15.0303C8.67676 14.7374 8.67676 14.2625 8.96965 13.9697L10.9393 12L8.96963 10.0303C8.67673 9.73742 8.67673 9.26254 8.96963 8.96965Z" fill="#ffffff"/></svg>]], 16, 16),
        info = safe_svg([[<svg width="24" height="24" viewBox="0 0 24 24" fill="#ffffff" xmlns="http://www.w3.org/2000/svg "><path fill-rule="evenodd" clip-rule="evenodd" d="M22 12C22 17.5228 17.5228 22 12 22C6.47715 22 2 17.5228 2 12C2 6.47715 6.47715 2 12 2C17.5228 2 22 6.47715 22 12ZM12 17.75C12.4142 17.75 12.75 17.4142 12.75 17V11C12.75 10.5858 12.4142 10.25 12 10.25C11.5858 10.25 11.25 10.5858 11.25 11V17C11.25 17.4142 11.5858 17.75 12 17.75ZM12 7C12.5523 7 13 7.44772 13 8C13 8.55228 12.5523 9 12 9C11.4477 9 11 8.55228 11 8C11 7.44772 11.4477 7 12 7Z" fill="#ffffff"/></svg>]], 16, 16)
    }
}

aimbot_logs.anchor = draggable:new("aimbot_logs", db.src.x / 2 - 120, db.src.y * 0.75 - 15)

local function aimbot_logs_enabled()
    return menu.other.visuals.aimbot_logs and menu.other.visuals.aimbot_logs.val:get()
end

local function aimbot_logs_notify_enabled()
    return menu.other.visuals.aimbot_logs and menu.other.visuals.aimbot_logs.val:get()
end

local function aimbot_logs_print(text)
    client.color_log(255, 255, 255, "[\0")
    client.color_log(211, 160, 187, "prioraclub\0")
    client.color_log(255, 255, 255, "] \0")
    client.color_log(255, 255, 255, text)
    client.color_log(255, 255, 255, "\n")
end

local function aimbot_logs_color(kind)
    local logs = menu.other.visuals.aimbot_logs
    if not logs then
        return {255, 255, 255, 255}
    end
    if kind == "hit" then
        return {211, 160, 187, 255}
    end
    return {225, 80, 80, 255}
end

local function aimbot_logs_push(text, kind)
    if not aimbot_logs_notify_enabled() then
        return
    end
    local clr = aimbot_logs_color(kind == "hit" and "hit" or "miss")
    local notif_type = (kind == "hit") and "success" or "failed"
    table.insert(aimbot_logs.notify_data, 1, {
        text = tostring(text or ""),
        color = clr,
        type = notif_type,
        time = globals.curtime(),
        opacity = 0,
        scale = 0,
        width = 0,
        height = 0
    })
    if #aimbot_logs.notify_data > aimbot_logs.notify_cfg.max_items then
        table.remove(aimbot_logs.notify_data)
    end
end

local function aimbot_logs_aim_fire(c)
    if not aimbot_logs_enabled() then
        return
    end
    aimbot_logs.fire_data.damage = c.damage
    aimbot_logs.fire_data.hitgroup = aimbot_logs.hitgroup[c.hitgroup + 1] or "?"
    aimbot_logs.fire_data.hitchance = math.floor(c.hit_chance or 0)
end

local function aimbot_logs_aim_hit(c)
    if not aimbot_logs_enabled() then
        return
    end
    local target = entity.get_player_name(c.target) or "?"
    local hitgroup = aimbot_logs.hitgroup[c.hitgroup + 1] or "?"
    local damage = tostring(c.damage or 0)
    local fired_hitgroup = aimbot_logs.fire_data.hitgroup or "?"
    local fired_damage = tostring(aimbot_logs.fire_data.damage or 0)
    local hitchance = tostring(aimbot_logs.fire_data.hitchance or 0)
    local history = tostring(globals.tickcount() - (c.tick or globals.tickcount()))

    aimbot_logs_print(string.format(
        "Hit %s in the %s(%s) for %s(%s) damage [ hitchance: %s%% | history: %s ]",
        target, hitgroup, fired_hitgroup, damage, fired_damage, hitchance, history
    ))

    aimbot_logs_push(string.format("Hit %s in the %s for %s damage", target, hitgroup, damage), "hit")
end

local function aimbot_logs_aim_miss(c)
    if not aimbot_logs_enabled() then
        return
    end
    local target = entity.get_player_name(c.target) or "?"
    local hitgroup = aimbot_logs.hitgroup[c.hitgroup + 1] or "?"
    local reason = c.reason or "?"
    local damage = tostring(aimbot_logs.fire_data.damage or 0)
    local hitchance = tostring(aimbot_logs.fire_data.hitchance or 0)
    local history = tostring(globals.tickcount() - (c.tick or globals.tickcount()))

    aimbot_logs_print(string.format(
        "Missed shot due to %s at %s in the %s for %s damage [ hitchance: %s%% | history: %s ]",
        reason, target, hitgroup, damage, hitchance, history
    ))

    aimbot_logs_push(string.format("Missed shot due to %s at %s in the %s for %s damage", reason, target, hitgroup, damage), "miss")
end

function draw_emberlash_log_card(x, y, w, h, alpha, r, g, b, side)
    -- Exact Emberlash watermark base: 4px dark card + inset curved accent strip.
    render.rect(x, y, w, h, {25, 25, 25, math.floor(150 * alpha)}, 4)

    local strip_x = x + 4
    local strip_w = w - 8
    local rounding = 4
    local thickness = 2
    local accent_a = math.floor(255 * alpha)

    if side == "up" then
        local arc_y = y + 9
        local line_y = y + 5
        renderer.rectangle(strip_x + rounding, line_y, strip_w - rounding * 2, thickness,
            r, g, b, accent_a)
        renderer.circle_outline(strip_x + rounding, arc_y, r, g, b, accent_a,
            rounding, 180, 0.25, thickness)
        renderer.circle_outline(strip_x + strip_w - rounding, arc_y, r, g, b, accent_a,
            rounding, 270, 0.25, thickness)
    else
        local arc_y = y + h - 9
        local line_y = y + h - 7
        renderer.rectangle(strip_x + rounding, line_y, strip_w - rounding * 2, thickness,
            r, g, b, accent_a)
        renderer.circle_outline(strip_x + rounding, arc_y, r, g, b, accent_a,
            rounding, 90, 0.25, thickness)
        renderer.circle_outline(strip_x + strip_w - rounding, arc_y, r, g, b, accent_a,
            rounding, 0, 0.25, thickness)
    end
end

local function render_log_notifications(logs, style)
    if not logs or not logs.notify_data then return end
    local screen_x, screen_y = client.screen_size()
    if not screen_x or not screen_y then return end

    local lifetime = logs.notify_cfg and logs.notify_cfg.lifetime or 3.5
    local now = globals.curtime()
    local h = 28
    local row_gap = 8
    local base_y = screen_y * 0.82

    for i = 1, #logs.notify_data do
        local item = logs.notify_data[i]
        if not item.slide then item.slide = h + row_gap end
        if not item.opacity then item.opacity = 0 end
        local dying = (now - item.time) > (lifetime - 0.5)
        item.slide = animate.lerp(item.slide, 0, 16)
        item.opacity = animate.lerp(item.opacity, dying and 0 or 1, dying and 5 or 20)
    end

    local offset_y = 0
    for i = #logs.notify_data, 1, -1 do
        local item = logs.notify_data[i]
        if (item.opacity or 0) < 0.02 then goto skip end

        local alpha = math.clamp(item.opacity, 0, 1)
        local a = math.floor(255 * alpha)
        local is_miss = item.type == "failed"

        local hi_r, hi_g, hi_b = 159, 202, 43
        if menu.home and menu.home.colors and menu.home.colors.first then
            hi_r, hi_g, hi_b = menu.home.colors.first:get()
        end
        if is_miss then hi_r, hi_g, hi_b = 220, 50, 50 end

        local full_text = item.text
        local tw = renderer.measure_text("", full_text) or 0

        local right_w = tw + 20
        local right_x = screen_x * 0.5 - right_w * 0.5
        local y = base_y - offset_y - (item.slide or 0)

        draw_emberlash_log_card(right_x, y, right_w, h, alpha, hi_r, hi_g, hi_b, "up")

        local ty = y + 9
        local cx = right_x + 10
        if is_miss then
            local pre, shot, mid0, reason, mid1, nick, mid2, hitbox, for_part, dmg, dmg_rest =
                full_text:match("^(Missed )(shot)( due to )(.-)( at )(%S+)( in the )(%S+)( for )(%S+)( .+)$")
            if pre then
                local draw_x = cx
                local function draw_part(text, cr, cg, cb)
                    local width = renderer.measure_text("", text) or 0
                    renderer.text(draw_x, ty, cr, cg, cb, a, "", 0, text)
                    draw_x = draw_x + width
                end
                draw_part(pre, 235, 235, 235)
                draw_part(shot, hi_r, hi_g, hi_b)
                draw_part(mid0, 235, 235, 235)
                draw_part(reason, hi_r, hi_g, hi_b)
                draw_part(mid1, 235, 235, 235)
                draw_part(nick, hi_r, hi_g, hi_b)
                draw_part(mid2, 235, 235, 235)
                draw_part(hitbox, hi_r, hi_g, hi_b)
                draw_part(for_part, 235, 235, 235)
                draw_part(dmg, hi_r, hi_g, hi_b)
                draw_part(dmg_rest, 235, 235, 235)
            else
                renderer.text(cx, ty, 235, 235, 235, a, "", 0, full_text)
            end
        else
            local pre, nick, mid, hitbox, for_part, dmg, dmg_rest =
                full_text:match("^(Hit )(%S+)( in the )(%S+)( for )(%S+)( .+)$")
            if pre then
                local draw_x = cx
                local function draw_part(text, cr, cg, cb)
                    local width = renderer.measure_text("", text) or 0
                    renderer.text(draw_x, ty, cr, cg, cb, a, "", 0, text)
                    draw_x = draw_x + width
                end
                draw_part(pre, 235, 235, 235)
                draw_part(nick, hi_r, hi_g, hi_b)
                draw_part(mid, 235, 235, 235)
                draw_part(hitbox, hi_r, hi_g, hi_b)
                draw_part(for_part, 235, 235, 235)
                draw_part(dmg, hi_r, hi_g, hi_b)
                draw_part(dmg_rest, 235, 235, 235)
            else
                renderer.text(cx, ty, 235, 235, 235, a, "", 0, full_text)
            end
        end

        offset_y = offset_y + h + row_gap
        ::skip::
    end

    local i = 1
    while i <= #logs.notify_data do
        if now - logs.notify_data[i].time > (lifetime + 0.6) then
            table.remove(logs.notify_data, i)
        else
            i = i + 1
        end
    end
end

_G.PRIORA_ADAPTIVE_RESOLVER = {
    players = {},
    active = {},
    was_enabled = false,
    last_strategy = nil
}

function priora_resolver_enabled()
    local ref = menu.other and menu.other.misc and menu.other.misc.adaptive_resolver
    return ref and ref.val and ref.val:get() or false
end

function priora_resolver_set(player, key, value)
    if not player or not plist or type(plist.set) ~= "function" then return false end
    local ok = pcall(plist.set, player, key, value)
    return ok
end

function priora_resolver_override(player, enabled, yaw)
    priora_resolver_set(player, "Force body yaw", enabled == true)
    priora_resolver_set(player, "Force Body Yaw", enabled == true)
    priora_resolver_set(player, "Force body yaw value", enabled and yaw or 0)
    priora_resolver_set(player, "Force Body Yaw Value", enabled and yaw or 0)
    if enabled then
        _G.PRIORA_ADAPTIVE_RESOLVER.active[player] = true
    else
        _G.PRIORA_ADAPTIVE_RESOLVER.active[player] = nil
    end
end

function priora_resolver_safety(player, enabled)
    local value = enabled and "On" or "-"
    priora_resolver_set(player, "Override safe point", value)
    priora_resolver_set(player, "Override Safe Point", value)
    priora_resolver_set(player, "Override prefer body aim", value)
    priora_resolver_set(player, "Override Prefer Body Aim", value)
end

function priora_resolver_player(player)
    local resolver = _G.PRIORA_ADAPTIVE_RESOLVER
    local data = resolver.players[player]
    if not data then
        data = {
            stage = 1,
            misses = 0,
            resolver_misses = 0,
            hits = 0,
            last_eye_yaw = nil,
            last_delta = 0,
            jitter_score = 0,
            successful_stage = nil,
            lock_until = 0,
            last_seen = globals.curtime(),
            applied_yaw = 0
        }
        resolver.players[player] = data
    end
    return data
end

function priora_resolver_angles(strategy)
    if strategy == "Aggressive" then
        return {58, -58, 35, -35, 20, -20, 0}
    elseif strategy == "Jitter" then
        return {58, -58, 48, -48, 28, -28, 0}
    end
    return {0, 58, -58, 35, -35, 20, -20}
end

function priora_resolver_clear_player(player)
    if not player then return end
    priora_resolver_override(player, false, 0)
    priora_resolver_safety(player, false)
    _G.PRIORA_ADAPTIVE_RESOLVER.players[player] = nil
end

function priora_resolver_reset(clear_history)
    local resolver = _G.PRIORA_ADAPTIVE_RESOLVER
    for player in pairs(resolver.active) do
        priora_resolver_override(player, false, 0)
        priora_resolver_safety(player, false)
    end
    resolver.active = {}
    if clear_history then resolver.players = {} end
end

function priora_resolver_log(text)
    local ref = menu.other and menu.other.misc and menu.other.misc.adaptive_resolver
    if ref and ref.notifications and ref.notifications:get() then
        client.color_log(159, 166, 205, "[prioraclub resolver] " .. tostring(text) .. "\n")
    end
end

function priora_resolver_apply()
    local resolver = _G.PRIORA_ADAPTIVE_RESOLVER
    local enabled = priora_resolver_enabled()
    if not enabled then
        if resolver.was_enabled then priora_resolver_reset(false) end
        resolver.was_enabled = false
        return
    end
    resolver.was_enabled = true

    local local_player = entity.get_local_player()
    if not local_player or not entity.is_alive(local_player) then
        priora_resolver_reset(false)
        return
    end

    local ref = menu.other.misc.adaptive_resolver
    local strategy = ref.strategy and ref.strategy:get() or "Balanced"
    if resolver.last_strategy and resolver.last_strategy ~= strategy then
        priora_resolver_reset(true)
    end
    resolver.last_strategy = strategy
    local angles = priora_resolver_angles(strategy)
    local now = globals.curtime()

    for _, player in ipairs(entity.get_players(true) or {}) do
        if entity.is_alive(player) and not entity.is_dormant(player) then
            local data = priora_resolver_player(player)
            data.last_seen = now

            local _, eye_yaw = entity.get_prop(player, "m_angEyeAngles")
            local vx, vy = entity.get_prop(player, "m_vecVelocity")
            local speed = math.sqrt((vx or 0) * (vx or 0) + (vy or 0) * (vy or 0))
            local animstate = entity.get_animstate(player)
            local goal_feet = animstate and animstate.goal_feet_yaw or eye_yaw

            if eye_yaw ~= nil then
                if data.last_eye_yaw ~= nil then
                    local delta = normalize_yaw(eye_yaw - data.last_eye_yaw)
                    data.last_delta = delta
                    if math.abs(delta) > 32 then
                        data.jitter_score = math.min(6, data.jitter_score + 1)
                    else
                        data.jitter_score = math.max(0, data.jitter_score - 0.18)
                    end
                end
                data.last_eye_yaw = eye_yaw
            end

            local selected_stage = data.stage
            if data.successful_stage and now < (data.lock_until or 0) then
                selected_stage = data.successful_stage
            end
            selected_stage = math.clamp(selected_stage or 1, 1, #angles)
            local yaw = angles[selected_stage] or 0

            -- Moving targets expose a more reliable feet/eye delta.
            if speed > 85 and eye_yaw ~= nil and goal_feet ~= nil and data.resolver_misses == 0 then
                yaw = math.clamp(math.floor(normalize_yaw(eye_yaw - goal_feet)), -58, 58)
            elseif data.jitter_score >= 2 and math.abs(yaw) > 0 then
                -- Resolve opposite to the most recent large jitter transition.
                yaw = data.last_delta > 0 and -math.abs(yaw) or math.abs(yaw)
            end

            data.applied_yaw = math.clamp(math.floor(yaw), -58, 58)
            priora_resolver_override(player, true, data.applied_yaw)

            local safe_after = ref.safe_after and ref.safe_after:get() or 2
            priora_resolver_safety(player, data.resolver_misses >= safe_after)
        else
            priora_resolver_clear_player(player)
        end
    end

    for player, data in pairs(resolver.players) do
        if now - (data.last_seen or now) > 8 then
            priora_resolver_clear_player(player)
        end
    end
end

function priora_resolver_on_miss(event)
    if not priora_resolver_enabled() or not event or not event.target then return end
    local reason = tostring(event.reason or ""):lower()
    if not reason:find("resolver", 1, true) then return end

    local ref = menu.other.misc.adaptive_resolver
    local strategy = ref.strategy and ref.strategy:get() or "Balanced"
    local angles = priora_resolver_angles(strategy)
    local data = priora_resolver_player(event.target)
    data.misses = data.misses + 1
    data.resolver_misses = data.resolver_misses + 1
    data.successful_stage = nil
    data.lock_until = 0
    data.stage = data.stage % #angles + 1

    priora_resolver_log(string.format("%s: resolver miss, stage %d/%d, yaw %d",
        entity.get_player_name(event.target) or "enemy", data.stage, #angles,
        angles[data.stage] or 0))
end

function priora_resolver_on_hit(event)
    if not priora_resolver_enabled() or not event or not event.target then return end
    local data = priora_resolver_player(event.target)
    data.hits = data.hits + 1
    data.resolver_misses = math.max(0, data.resolver_misses - 1)
    data.successful_stage = data.stage
    data.lock_until = globals.curtime() + 6
    priora_resolver_safety(event.target, false)

    priora_resolver_log(string.format("%s: locked stage %d at yaw %d",
        entity.get_player_name(event.target) or "enemy", data.stage, data.applied_yaw or 0))
end

function priora_resolver_on_death(event)
    if not event then return end
    local player = client.userid_to_entindex(event.userid)
    if player and player > 0 then priora_resolver_clear_player(player) end
end

_G.PRIORA_FORCE_SHOT = {
    was_active = false,
    saved_hitchance = nil,
    saved_quick_stop = nil,
    quick_stop_forced = false
}

function priora_force_shot_active()
    local ref = menu.other and menu.other.misc and menu.other.misc.force_shot
    if not ref or not ref.val or not ref.val:get() then return false end
    return ref.key and ref.key:get() or false
end

function priora_force_shot_restore()
    local state = _G.PRIORA_FORCE_SHOT
    if hitchance_ref ~= nil and state.saved_hitchance ~= nil then
        pcall(ui.set, hitchance_ref, state.saved_hitchance)
    end
    local quick_stop = quick_stop_ref and quick_stop_ref[1]
    if quick_stop and state.quick_stop_forced and state.saved_quick_stop ~= nil then
        pcall(ui.set, quick_stop, state.saved_quick_stop == true)
    end
    state.saved_hitchance = nil
    state.saved_quick_stop = nil
    state.quick_stop_forced = false
    state.was_active = false
end

function priora_force_shot_counter_strafe(cmd, strength, stop_speed)
    local lp = entity.get_local_player()
    if not lp then return end
    local vx, vy = entity.get_prop(lp, "m_vecVelocity")
    vx, vy = vx or 0, vy or 0
    local speed = math.sqrt(vx * vx + vy * vy)

    if speed <= (stop_speed or 5) then
        cmd.forwardmove = 0
        cmd.sidemove = 0
        return
    end

    local _, camera_yaw = client.camera_angles()
    local view_yaw = cmd.yaw or camera_yaw or 0
    local radians = math.rad(view_yaw)
    local forward_component = (vx * math.cos(radians) + vy * math.sin(radians)) / speed
    local side_component = (vx * math.sin(radians) - vy * math.cos(radians)) / speed
    cmd.forwardmove = -forward_component * strength
    cmd.sidemove = side_component * strength
end

function priora_force_shot_update(cmd)
    local state = _G.PRIORA_FORCE_SHOT
    local active = priora_force_shot_active()
    local lp = entity.get_local_player()

    if not active or not lp or not entity.is_alive(lp) then
        if state.was_active then priora_force_shot_restore() end
        return
    end

    local ref = menu.other.misc.force_shot
    if not state.was_active then
        if hitchance_ref ~= nil then
            local ok, value = pcall(ui.get, hitchance_ref)
            if ok then state.saved_hitchance = value end
        end
        local quick_stop = quick_stop_ref and quick_stop_ref[1]
        if quick_stop then
            local ok, value = pcall(ui.get, quick_stop)
            if ok then state.saved_quick_stop = value end
        end
        state.was_active = true
    end

    if hitchance_ref ~= nil then
        pcall(ui.set, hitchance_ref, ref.hitchance and ref.hitchance:get() or 60)
    end

    local quick_stop = quick_stop_ref and quick_stop_ref[1]
    if quick_stop then
        pcall(ui.set, quick_stop, true)
        state.quick_stop_forced = true
    end

    local target = client.current_threat()
    if not target or not entity.is_alive(target) then return end

    local stop_mode = ref.stop and ref.stop:get() or "Full stop"
    if stop_mode == "Full stop" then
        -- Maximum counter-strafe immediately after Ragebot acquires a threat.
        priora_force_shot_counter_strafe(cmd, 450, 5)
    else
        -- Starts braking earlier but keeps a small amount of movement until accuracy is ready.
        priora_force_shot_counter_strafe(cmd, 245, 24)
    end
end

callback.aim_fire:set(function(event)
    viewmodel_aim_fire(event)
    aimbot_logs_aim_fire(event)
end)
callback.override_view:set(viewmodel_override_view)
callback.run_command:set(viewmodel_in_scope)
callback.aim_hit:set(function(event)
    aimbot_logs_aim_hit(event)
    priora_resolver_on_hit(event)
end)
callback.aim_miss:set(function(event)
    aimbot_logs_aim_miss(event)
    priora_resolver_on_miss(event)
    priora_jitter_trigger("Ragebot miss")
end)
callback.setup_command:set(function(cmd)
    if extra.ragebot_prioraclub then
        extra.ragebot_prioraclub:on_setup_command(cmd)
    end
    priora_force_shot_update(cmd)
end)
callback.net_update_end:set(function()
    if extra.ragebot_prioraclub then
        extra.ragebot_prioraclub:on_net_update_end()
    end
    priora_resolver_apply()
    priora_movement_dna_update()
end)
callback.round_start:set(function()
    priora_resolver_reset(true)
    priora_movement_dna_reset()
end)
callback.player_death:set(priora_resolver_on_death)
callback.player_death:set(priora_movement_dna_on_death)
callback.shutdown:set(function()
    priora_resolver_reset(true)
    priora_force_shot_restore()
    priora_quick_peek_restore_native()
    priora_movement_dna_reset()
end)

local r, g, b, a = 59, 208, 182, 255
local rs, gs, bs, as = 143, 194, 21, 255
local wr, wg, wb, wa = unpack({menu.other.visuals.watermark.colors.first:get()})
local wrs, wgs, wbs, was = unpack({menu.other.visuals.watermark.colors.second:get()})
local mr, mg, mb, ma = unpack({menu.home.colors.first:get()})

local function complete_menu()
    if not pui.menu_open then 
        return 
    end

    ifc.hide(false)
    -- update session start time
    if session.start == 0 then
        session.start = globals.realtime()
    end

    -- update stats labels every 10 ticks
    if globals.tickcount() % 10 == 0 then
        local st = menu.home.other.stats
        if st then
            local kd = session.deaths > 0 and string.format("%.2f", session.kills / session.deaths) or string.format("%.2f", session.kills)
            local playtime_sec = math.floor(globals.realtime() - (session.start > 0 and session.start or globals.realtime()))
            local h = math.floor(playtime_sec / 3600)
            local m = math.floor((playtime_sec % 3600) / 60)
            local s = playtime_sec % 60
            local pt = string.format("%02d:%02d:%02d", h, m, s)
            local gray = "\f<gray>"
            local acc  = "\f<v>"
            if st.row1 and st.row1.set then
                st.row1:set(acc .. "\r Kills " .. gray .. tostring(session.kills) .. "   " .. acc .. "\r Deaths " .. gray .. tostring(session.deaths))
            end
            if st.row2 and st.row2.set then
                st.row2:set(acc .. "\r K/D " .. gray .. kd .. "   " .. acc .. "\r Time " .. gray .. pt)
            end
            if st.row3 and st.row3.set then
                st.row3:set(acc .. "\r Loads " .. gray .. tostring(data.statx.load or 0) .. "   " .. acc .. "\r Misses " .. gray .. tostring(data.statx.selfmiss or 0))
            end
        end
    end

    if globals.tickcount() % 5 == 0 then
        -- animated gradient banner
        if menu.banner then
            local banner_text = "\a9FCA2BFFPRIORA YAW"
            local sub = "\f<gray>" .. db.server.user .. " / " .. db.server.version[1]
            if menu.banner.set then
                menu.banner:set(banner_text .. "  " .. sub)
            end
        end
        wr, wg, wb, wa = unpack({menu.other.visuals.watermark.colors.first:get()})
        wrs, wgs, wbs, was = unpack({menu.other.visuals.watermark.colors.second:get()})
        mr, mg, mb, ma = unpack({menu.home.colors.first:get()})

        accent_wm[1] = clr.rgb(wr, wg, wb, wa)
        accent_wm[2] = clr.rgb(wrs, wgs, wbs, was)
        pui.macros.hex1 = clr.rgb(mr, mg, mb, ma):hex()
        pui.macros.hex2 = pui.macros.hex1
        pui.macros.v = clr.rgb(mr, mg, mb, ma):hexa(true)
        pui.macros.m = pui.macros.v .. "\r"
    end
end

callback.paint_ui:set(complete_menu)

function render.rect_outline(x, y, w, h, clr1, clr2, alpha, blur)
    local r1, g1, b1, a1 = unpack(clr1)
    local r2, g2, b2, a2 = unpack(clr2)

    if blur and alpha > 0.5 and game.alive then 
        render.blur(x, y, w, h)
    end 

    local roundess = 4
    local glow = 0

    if glow ~= 0 then 
        render:glow(x, y, w, h, glow * 2, {r, g, b, alpha * 60}, roundess, 1)
    end

    render.rect(x, y, w, h, {r1, g1, b1, a1 * alpha}, roundess)
    render.outline(x, y, w, h, {r2, g2, b2, a2 * alpha}, roundess, 1)
end

local paint = {}

-- Soft outline glow ported from crackedwings' screen indicator shadow.
function draw_crackedwings_crosshair_glow(cx, y, text, r, g, b, alpha)
    local tw, th = renderer.measure_text("b", text)
    local x = cx - (tw or 0) * 0.5
    local base_y = y + math.floor((th or 10) * 0.5)
    local width = 10

    for k = 0, width do
        local strength = k / width
        local a = math.floor(50 * alpha * strength * strength)
        if a > 5 then
            local expand = width - k + 1
            render.outline(
                x - expand,
                base_y - expand,
                (tw or 0) + expand * 2,
                1 + expand * 2,
                {r, g, b, a},
                expand,
                1
            )
        end
    end
end

paint.crosshair = draggable:new("crosshair", db.src.x / 2 - 25, db.src.y / 2 + 45, {
    border = {
        db.src.x / 2, db.src.y / 2 + 8, 1, db.src.y / 6, true
    },
    round = 4
})

paint.crosshair.setting = menu.other.visuals.crosshair
paint.crosshair.keys = {}

paint.crosshair.update = function()
    return game.alive and paint.crosshair.setting.val:get()
end

paint.crosshair.paint = function(self)
    self:release(50, 13)
    self:part()

    local def = antiaim_enabled and defensive or {active = false}
    local exploit = not entity.weapon_switch(game.me) and (game.charged and (def.active and "defensive" or "ready") or "charging") or "waiting"
    paint.crosshair.keys = {
        {
            name = "DT",
            mult = " " .. exploit,
            active = refs.rage.dotap.val[1]:get() and refs.rage.dotap.val[1]:get_hotkey(),
            clr = function()
                return clr.rgb(0, 255, 0)
            end
        }, {
            name = "PEEK",
            mult = " " .. (game.charged and "ideal" or ""),
            active = refs.rage.peek[1]:get() and refs.rage.peek[1]:get_hotkey(),
            clr = clr.rgb(255, 199, 102)
        }, {
            name = "OSAA",
            mult = " " .. (game.charged and (def.active and "tick" or "hide") or ""),
            active = refs.aa.other.osaa[1]:get() and refs.aa.other.osaa[1]:get_hotkey(),
            clr = game.charged and clr.rgb(rs, gs, bs) or clr.rgb(255, 100, 100)
        }, {
            name = "SP",
            active = refs.rage.safe[1]:get()
        }, {
            name = "BA",
            active = refs.rage.baim[1]:get()
        }, {
            name = "MD",
            active = refs.rage.damage.ovr[1]:get() and refs.rage.damage.ovr[1]:get_hotkey()
        }
    }
end

function crosshair_gradient_text(text, highlight, base, speed)
    if not text or text == "" then
        return ""
    end

    local chars = {}
    for ch in string.gmatch(text, ".[\x80-\xBF]*") do
        chars[#chars + 1] = ch
    end

    local len = #chars
    if len == 0 then
        return ""
    end

    local hr, hg, hb, ha = highlight[1] or 255, highlight[2] or 255, highlight[3] or 255, highlight[4] or 255
    local br, bg, bb, ba = base[1] or 0, base[2] or 0, base[3] or 0, base[4] or 255
    -- Continuous sine wave: unlike modulo-based sweeping, this has no visible
    -- reset point and keeps the whole title smoothly flowing forever.
    local phase = globals.realtime() * (speed or 1) * 2.4
    local out = {}

    for i = 1, len do
        local t = (math.sin(phase - (i - 1) * 0.72) + 1) * 0.5
        t = t * t * (3 - 2 * t)
        local r = br + (hr - br) * t
        local g = bg + (hg - bg) * t
        local b = bb + (hb - bb) * t
        local a = ba + (ha - ba) * t

        r = math.clamp(math.floor(r + 0.5), 0, 255)
        g = math.clamp(math.floor(g + 0.5), 0, 255)
        b = math.clamp(math.floor(b + 0.5), 0, 255)
        a = math.clamp(math.floor(a + 0.5), 0, 255)
        out[#out + 1] = string.format("\a%02x%02x%02x%02x%s", r, g, b, a, chars[i])
    end

    return table.concat(out)
end

paint.crosshair.part = function(self)
    local alpha = self.alpha
    local alphaa = math.floor(alpha * 255)
    local sw, sh = client.screen_size()
    if not sw or not sh then return end

    local cx = sw / 2
    local cy = sh / 2
    local crosshair_style = self.setting.style and self.setting.style:get() or "Default"

    -- Full crackedwings layout: its own title, state and bind stack.
    if crosshair_style == "Modern" then
        local title = "prioraclub"
        local title_w = renderer.measure_text("b", title)
        self.cracked_shift = animate.lerp(self.cracked_shift or 0, game.scope.open and 30 or 0, 12)
        local shift = self.cracked_shift or 0
        local base_x = cx - (title_w or 0) * 0.5 + shift
        local base_y = cy + 25

        local glow_r, glow_g, glow_b, glow_a = 215, 114, 44, 255
        if self.setting.glow_color then
            glow_r, glow_g, glow_b, glow_a = self.setting.glow_color:get()
        end
        local color_alpha = alpha * ((glow_a or 255) / 255)
        draw_crackedwings_crosshair_glow(base_x + (title_w or 0) * 0.5, base_y, title, glow_r, glow_g, glow_b, color_alpha)
        local animated_title = crosshair_gradient_text(title, {glow_r, glow_g, glow_b, math.floor(alphaa * ((glow_a or 255) / 255))}, {255, 255, 255, alphaa}, 1)
        renderer.text(base_x, base_y, 255, 255, 255, alphaa, "b", 0, animated_title)

        local dir_text = "dynamic"
        if antiaim_manual then
            if antiaim_manual.name == "left" then
                dir_text = "left"
            elseif antiaim_manual.name == "right" then
                dir_text = "right"
            elseif antiaim_manual.name == "forward" then
                dir_text = "forward"
            end
        end

        local state_w = renderer.measure_text("", dir_text)
        renderer.text(cx - (state_w or 0) * 0.5 + shift, base_y + 12,
            255, 255, 255, math.floor(200 * alpha), "", 0, dir_text)

        local add_y = 25
        local visible_binds = 0
        for _, bind in ipairs(paint.crosshair.keys) do
            local bind_alpha = animate:new_lerp("cross.cracked." .. bind.name, bind.active and 1 or 0, 20) * alpha
            if bind_alpha > 0.02 then
                local bind_text = string.lower(bind.name)
                local bind_w = renderer.measure_text("", bind_text)
                renderer.text(cx - (bind_w or 0) * 0.5 + shift, base_y + add_y,
                    255, 255, 255, math.floor(255 * bind_alpha), "", 0, bind_text)
                add_y = add_y + 12 * bind_alpha
                visible_binds = visible_binds + 1
            end
        end

        self:release(math.max(70, (title_w or 0) + 20), 38 + visible_binds * 12)
        return
    end

    -- Original PRIORA YAW indicator.
    self.modern_shift = animate.lerp(self.modern_shift or 0, game.scope.open and 30 or 0, 12)
    local base_x = cx + (self.modern_shift or 0)
    local base_y = cy + 28

    renderer.text(base_x, base_y, 215, 114, 44, alphaa, "c", 0, "PRIORA YAW")

    local dir_text = "DYNAMIC"
    local dir_r, dir_g, dir_b = 209, 139, 230
    if antiaim_manual then
        if antiaim_manual.name == "left" then
            dir_text = "LEFT"
        elseif antiaim_manual.name == "right" then
            dir_text = "RIGHT"
        elseif antiaim_manual.name == "forward" then
            dir_text = "FORWARD"
        end
    end
    renderer.text(base_x, base_y + 12, dir_r, dir_g, dir_b, alphaa, "c", 0, dir_text)

    local dt_active = refs.rage.dotap.val[1]:get() and refs.rage.dotap.val[1]:get_hotkey()
    if dt_active == true then
        renderer.text(base_x, base_y + 24, 10, 245, 5, alphaa, "c", 0, "DT")
    end
end
paint.crosshair.binds = function(active, x, y, settings)
    local max = settings.max or nil
    local flag = settings.flag or nil
    local zoom = settings.zoom or nil
    local mult = settings.mult or nil
    local offset = 0
    local count = 0

    for _, bind in ipairs(paint.crosshair.keys) do
        local pressed = animate:new_lerp("cross.bind." .. bind.name, (bind.active and 1 or 0), 20) * active 
        local clra, multip = clr.white, ""

        if bind.clr then 
            if type(bind.clr) == "function" then
                clra = clr:lerp("cross.bind." .. bind.name, bind.clr(), 12)
            else
                clra = clr:lerp("cross.bind." .. bind.name, bind.clr, 12)
            end
        end

        if mult then 
            multip = animate:string("cross.mult." .. bind.name, bind.mult or "", 0.1)
        end

        local color = clra:alphen(255 * pressed):hexa(true)
        local text = mult and (bind.name .. color .. multip) or bind.name
        local name = render.measures(flag, mult and text:lower() or text)
        if max then 
            render.text(x + offset, y, clra.r, clra.g, clra.b, (100 + (155 * pressed)) * active, name.flag, name.text)

            offset = offset + name.w + settings.offset.x

            if count == max - 1 then
                y = y + settings.offset.y
                offset = 4
            end
        else
            local x = zoom and x + (name.w/2*(zoom)) or x
            local clr = mult and clr.white or clra

            render.text(x, y + offset, clr.r, clr.g, clr.b, 255 * pressed, name.flag, name.text)

            offset = offset + settings.offset.y * pressed
        end
        
        count = count + 1
    end
end

paint.arrows = draggable:new("pointes", db.src.x / 2 + 50, db.src.y / 2 - 11, {
    border = {
        db.src.x / 2 + 0, db.src.y / 2 - 11, 200, 1, true
    },
    round = 4
})

paint.arrows.update = function()
    return menu.other.visuals.pointers.val.value
end

paint.arrows.modes = {
    Default = function(left, right, scope, offset)
        if left > 0.1 then 
            render.text(db.src.x/2 + offset - 20, db.src.y/2 - 18 - (scope*20), r, g, b, left * 255, "", "<")
        end
    
        if right > 0.1 then 
            render.text(db.src.x/2 - offset + 2, db.src.y/2 - 18 - (scope*20), r, g, b, right * 255, "", ">")
        end
    end,

    TeamSkeet = function(left, right, scope, offset)
        local show_all = left > 0.1 or right > 0.1
        local alpha = math.max(left, right)
        local ap = 45
        
        if show_all then 
            local xl = db.src.x/2 + offset
            local yl = db.src.y/2 - 11 - (scope*20)

            local ra = right > 0.1 and right * 255 or ap * alpha
            local la = left > 0.1 and left * 255 or ap * alpha
            
            render.rectangle(xl, yl, 2, 20, rs, gs, bs, ra)
            render.triangle(xl - 2, yl, xl - 16, yl + 10, xl - 2, yl + 20, r, g, b, la)
    
            local xr = db.src.x/2 - offset
            local yr = db.src.y/2 - 11 - (scope*20)
            
            render.rectangle(xr, yr, 2, 20, rs, gs, bs, la)
            render.triangle(xr + 4, yr, xr + 18, yr + 10, xr + 4, yr + 20, r, g, b, ra)
        end
    end,

    Small = function(left, right, scope, offset)
        if left > 0.1 then 
            render.text(db.src.x/2 + offset - 12, db.src.y/2 - 9 - (scope*15), r, g, b, left * 255, "", "<")
        end
    
        if right > 0.1 then
            render.text(db.src.x/2 - offset + 6, db.src.y/2 - 9 - (scope*15), r, g, b, right * 255, "", ">")
        end
    end
}

paint.arrows.paint = function(self)  -- @flag155
    local x = self.x
    if not antiaim_enabled then
        return
    end
    local manual = antiaim_manual

    self:release(20, 20)

    local left = animate:new_lerp("pointers.left", (manual and manual.deg == -90 or pui.menu_open) and 1 or 0, 20) * self.alpha
    local right = animate:new_lerp("pointers.right", (manual and manual.deg == 90 or pui.menu_open) and 1 or 0, 20) * self.alpha
    local offset = db.src.x / 2 - x
    local scope = game.scope.anim

    local pr, pg, pb = r, g, b
    if menu.other.visuals.pointers.color then
        local c = {menu.other.visuals.pointers.color:get()}
        pr, pg, pb = c[1] or r, c[2] or g, c[3] or b
    end

    local pr2, pg2, pb2 = rs, gs, bs
    if menu.other.visuals.pointers.color2 then
        local c = {menu.other.visuals.pointers.color2:get()}
        pr2, pg2, pb2 = c[1] or rs, c[2] or gs, c[3] or bs
    end

    local _r, _g, _b = r, g, b
    local _rs, _gs, _bs = rs, gs, bs
    r, g, b = pr, pg, pb
    rs, gs, bs = pr2, pg2, pb2
    paint.arrows.modes[menu.other.visuals.pointers.type.value](left, right, scope, offset)
    r, g, b = _r, _g, _b
    rs, gs, bs = _rs, _gs, _bs
end

function draw_management_alternative(self, x, y, label, value, value_color, alpha)
    local value_text = tostring(value)
    local label_text = "- " .. string.upper(label)
    local vw, vh = renderer.measure_text("", value_text)
    local lw, lh = renderer.measure_text("", label_text)
    local gap = 5
    local width = vw + lw + gap + 15
    local height = 20

    self:release(width, height)

    -- Same centered gradient shadow and subtle outline as Alternative watermark.
    local grad_x = x - 10
    local grad_w = width + 20
    local center = math.floor(0.5 + grad_w * 0.5)
    local edge_a = math.floor(30 * alpha)
    local center_a = math.floor(160 * alpha)
    renderer.gradient(grad_x, y, center, height, 0, 0, 0, edge_a, 0, 0, 0, center_a, true)
    renderer.gradient(grad_x + center, y, grad_w - center, height, 0, 0, 0, center_a, 0, 0, 0, edge_a, true)

    local outline_a = math.floor(50 * alpha)
    local function outline(py)
        renderer.gradient(grad_x, py, center, 1, 0, 0, 0, 0, 0, 0, 0, outline_a, true)
        renderer.gradient(grad_x + center, py, grad_w - center, 1, 0, 0, 0, outline_a, 0, 0, 0, 0, true)
    end
    outline(y)
    outline(y + height - 1)

    local text_y = y + height / 2 - 6
    renderer.text(x + 5, text_y, value_color[1], value_color[2], value_color[3], math.floor(255 * alpha), "", 0, value_text)
    renderer.text(x + 5 + vw + gap, text_y, 194, 194, 194, math.floor(255 * alpha), "", 0, label_text)
end

paint.velocity = draggable:new("velocity", db.src.x / 2 - 55, 300, {
    align = {
        {
            db.src.x / 2, 0, 1, db.src.y
        }
    }
})

paint.velocity.update = function()
    return menu.other.visuals.managment.val.value and menu.other.visuals.managment.type:get("Velocity")
end

paint.velocity.paint = function(self)
    local x, y = self.x, self.y

    local modifier = pui.menu_open and animate.pulse or entity.get_prop(game.me, "m_flVelocityModifier")
    self.pre_alpha = animate.lerp(self.pre_alpha, modifier and (game.alive and modifier ~= 1 or pui.menu_open) and 1 or 0, 20)

    if self.pre_alpha > 0.1 then
        local alpha  = self.pre_alpha * self.alpha
        local vel_pct = math.floor((modifier or 0) * 100)
        local label  = "velocity"
        local value  = tostring(vel_pct) .. "%"

        draw_management_alternative(self, x, y, label, value, {146, 183, 51}, alpha)
    end
end

paint.defensive = draggable:new("defensive", db.src.x / 2 - 60, 400, {
    align = {
        {
            db.src.x / 2, 0, 1, db.src.y
        }
    }
})
paint.defensive.value = 0

paint.defensive.update = function()
    return menu.other.visuals.managment.val:get() and menu.other.visuals.managment.type:get("Defensive")
end

paint.defensive.paint = function(self)
    local x, y = self.x, self.y

    self.value = animate.lerp(self.value, math.min(defensive.ticks / 16, 1), 25)
    self.pre_alpha = animate.lerp(self.pre_alpha, self.value and (game.alive and self.value ~= 0 or pui.menu_open) and 1 or 0, 20)

    if self.pre_alpha > 0.1 then
        local alpha   = self.pre_alpha * self.alpha
        local def_pct = math.floor((self.value or 0) * 100)
        local label   = "defensive"
        local value   = tostring(def_pct) .. "%"

        draw_management_alternative(self, x, y, label, value, {183, 121, 51}, alpha)
    end
end




local function kb_ref_active(ref)
    if not ref then return false end
    local ok, active = pcall(function()
        local enabled = ref.get and ref:get() or false
        if ref.get_hotkey then
            return enabled and ref:get_hotkey()
        end
        return enabled == true
    end)
    return ok and active == true
end

local function kb_manual_active(name)
    if not antiaim_enabled or not menu.antiaim then return false end
    local ref = menu.antiaim[name]
    if not ref or not ref.get then return false end
    local ok, active = pcall(ref.get, ref)
    return ok and active == true
end

local KB_BINDS = {
    {label = "Double tap",      get_active = function() return kb_ref_active(refs.rage.dotap.val[1]) end},
    {label = "Hide shots",      get_active = function() return kb_ref_active(refs.aa.other.osaa[1]) end},
    {label = "Quick peek",      get_active = function() return kb_ref_active(refs.rage.peek[1]) end},
    {label = "Minimum Damage", get_active = function() return kb_ref_active(refs.rage.damage.ovr[1]) end},
    {label = "Force safe-point",get_active = function() return kb_ref_active(refs.rage.safe[1]) end},
    {label = "Force baim",      get_active = function() return kb_ref_active(refs.rage.baim[1]) end},
    {label = "Fake-duck",       get_active = function() return kb_ref_active(refs.rage.duck[1]) end},
    {label = "Slow motion",     get_active = function() return kb_ref_active(refs.aa.other.slow[1]) end},
    {label = "Fake peek",       get_active = function() return kb_ref_active(refs.aa.other.peek[1]) end},
    {label = "Freestanding",    get_active = function() return kb_ref_active(refs.aa.angles.freestand) end},
    {label = "Ping spike",      get_active = function() return kb_ref_active(refs.misc.ping_spike) end},
    {label = "Manual left",     get_active = function() return kb_manual_active("manual_left") end},
    {label = "Manual right",    get_active = function() return kb_manual_active("manual_right") end},
    {label = "Manual forward",  get_active = function() return kb_manual_active("manual_forward") end},
}

local kb_row_state = {}
local kb_state = {
    alpha = 0,
    held_w = 0,
    header_alpha = 0,
}

local KB = {
    pad_x = 10,
    row_h = 26,
    gap_y = 6,
    header_h = 30,
    min_w = 130,
    left_w = 0,
    radius = 10,
}

local function kb_lerp(a, b, factor)
    a = a or b or 0
    b = b or a
    local ft = math.max(globals.frametime(), 0)
    local t = 1 - math.pow(1 - math.clamp(factor or 0.18, 0, 0.99), ft * 60)
    return a + (b - a) * t
end

local function kb_text_w(text)
    local w = renderer.measure_text("b", tostring(text or ""))
    return w or 0
end

local function kb_draw_toggle(x, y, w, h, t, a255, light_theme)
    local cap_w, cap_h = 17, 8
    local cap_x = x + math.floor((w - cap_w) / 2)
    local cap_y = y + math.floor((h - cap_h) / 2)
    local cap_r = math.floor(cap_h / 2)
    local bg = light_theme and 60 or 220
    local slider = light_theme and 220 or 60

    render.rect(cap_x, cap_y, cap_w, cap_h, {bg, bg, bg, a255}, cap_r)

    local dot_r = cap_r - 2
    local dot_x = cap_x + cap_r + math.floor(t * (cap_w - cap_r * 2))
    local dot_y = cap_y + math.floor(cap_h / 2)
    local dot_alpha = math.floor(140 + (240 - 140) * t)
    renderer.circle(dot_x, dot_y, slider, slider, slider,
        math.floor(a255 * dot_alpha / 255), dot_r, 0, 1)
end

local function kb_draw_gray_glow(x, y, w, h, radius, alpha)
    local glow = math.clamp(alpha or 0, 0, 1)
    render.rect(x - 3, y - 3, w + 6, h + 6, {105, 105, 105, math.floor(10 * glow)}, radius + 3)
    render.rect(x - 2, y - 2, w + 4, h + 4, {115, 115, 115, math.floor(16 * glow)}, radius + 2)
    render.rect(x - 1, y - 1, w + 2, h + 2, {130, 130, 130, math.floor(24 * glow)}, radius + 1)
end

function kb_alt_background(x, y, w, h, alpha, strength)
    local center = math.floor(0.5 + w * 0.5)
    local edge_a = math.floor(30 * alpha)
    local center_a = math.floor((strength or 160) * alpha)
    renderer.gradient(x, y, center, h, 0, 0, 0, edge_a, 0, 0, 0, center_a, true)
    renderer.gradient(x + center, y, w - center, h, 0, 0, 0, center_a, 0, 0, 0, edge_a, true)

    local outline_a = math.floor(50 * alpha)
    local function line(py)
        renderer.gradient(x, py, center, 1, 0, 0, 0, 0, 0, 0, 0, outline_a, true)
        renderer.gradient(x + center, py, w - center, 1, 0, 0, 0, outline_a, 0, 0, 0, 0, true)
    end
    line(y)
    line(y + h - 1)
end

local function kb_draw_header(x, y, w, h, accent, alpha)
    local a255 = math.floor(255 * alpha)
    if a255 <= 0 then return end

    local ar, ag, ab = accent[1] or 185, accent[2] or 190, accent[3] or 255
    priora_spec_draw_bg(x, y, w, h, 10, alpha)

    local title = "Keybinds"
    local title_w = renderer.measure_text("b", title) or 0
    local left_edge = x + KB.pad_x + 5
    local right_edge = x + w - KB.pad_x
    local title_x = left_edge + math.floor(((right_edge - left_edge) - title_w) / 2 + 0.5)
    local text_h = select(2, renderer.measure_text("b", "0")) or 12
    local text_y = y + math.floor((h - text_h) / 2) - 3

    if _G.PRIORA_KB_LIST_ICON then
        local icon_y = y + math.floor((h - 14) / 2)
        renderer.texture(_G.PRIORA_KB_LIST_ICON, x + KB.pad_x, icon_y, 14, 14,
            ar, ag, ab, a255, "f")
    end
    renderer.text(title_x, text_y, 215, 218, 224, a255, "b", 0, title)
end

local function kb_draw_row(x, y, w, label, slider_t, alpha, light_theme)
    local a255 = math.floor(255 * alpha)
    if a255 <= 0 then return end

    local ar, ag, ab = 159, 166, 205
    if menu.home and menu.home.colors and menu.home.colors.first then
        ar, ag, ab = menu.home.colors.first:get()
    end
    local accent = {ar, ag, ab}

    priora_spec_draw_bg(x, y, w, KB.row_h, 10, alpha)
    priora_spec_draw_inner_corner(x + 2, y + 3, 5, KB.row_h - 4,
        10, "right", accent, a255)

    local text_h = select(2, renderer.measure_text("b", "0")) or 12
    local text_y = y + math.floor((KB.row_h - text_h) / 2)
    renderer.text(x + KB.pad_x + 8, text_y, 215, 218, 224, a255, "b", 0, label)

    local state = slider_t > 0.5 and "ON" or "OFF"
    local state_w = renderer.measure_text("b", state) or 0
    renderer.text(x + w - state_w - KB.pad_x, text_y,
        ar, ag, ab, math.floor(a255 * math.max(0.35, slider_t)), "b", 0, state)
end

paint.binds = draggable:new("binds", 300, 360, {})
paint.binds.items = {}
paint.binds.opacity = 0

paint.binds.update = function(self)
    local setting = menu.other.visuals.keybinds
    local enabled = setting and setting.val and setting.val:get() or false
    self.opacity = kb_lerp(self.opacity or 0, enabled and 1 or 0, 0.18)
    return enabled or self.opacity > 0.01
end

paint.binds.paint = function(self)
    local setting = menu.other.visuals.keybinds
    local enabled = setting and setting.val and setting.val:get() or false
    local menu_open = ui.is_menu_open()
    local light_theme = setting and setting.toggle_theme and setting.toggle_theme:get() or false
    local master_alpha = math.clamp(self.opacity or 0, 0, 1)

    local bind_info = {}
    for i, bind in ipairs(KB_BINDS) do
        local ok, show = pcall(bind.get_active)
        bind_info[i] = {
            show = enabled and ok and show == true,
            label = bind.label or "?"
        }
    end

    for i = 1, #KB_BINDS do
        local bi = bind_info[i]
        local st = kb_row_state[i]
        if bi.show then
            if not st then
                kb_row_state[i] = {
                    alpha = 0,
                    slider = 0,
                    y_offset = -KB.row_h,
                    cur_y = nil,
                    phase = "appear",
                    label = bi.label,
                }
            else
                st.label = bi.label
                if st.phase == "wait_slider" or st.phase == "disappear" then
                    st.phase = "appear"
                end
            end
        elseif st and (st.phase == "appear" or st.phase == "active") then
            st.phase = "wait_slider"
        end
    end

    local visible_rows = {}
    for i = 1, #KB_BINDS do
        local st = kb_row_state[i]
        if st then visible_rows[#visible_rows + 1] = {idx = i, st = st} end
    end

    local has_active = false
    for _, row in ipairs(visible_rows) do
        if row.st.phase == "appear" or row.st.phase == "active" then
            has_active = true
            break
        end
    end

    local show_widget = enabled and (has_active or menu_open)
    kb_state.alpha = kb_lerp(kb_state.alpha, show_widget and master_alpha or 0, 0.18)

    local content_w = KB.min_w
    for _, st in pairs(kb_row_state) do
        content_w = math.max(content_w, kb_text_w(st.label) + 56)
    end
    content_w = math.max(content_w, kb_text_w("Keybinds") + 48)
    if kb_state.held_w == 0 then kb_state.held_w = content_w end
    kb_state.held_w = kb_lerp(kb_state.held_w, content_w, 0.2)
    local w = math.floor(kb_state.held_w + 0.5)

    local rows_count = #visible_rows
    local content_h = rows_count * KB.row_h + math.max(0, rows_count - 1) * KB.gap_y
    local total_h = KB.header_h + (rows_count > 0 and KB.gap_y or 0) + content_h
    self:release(w, total_h)

    local x, y = self.x, self.y
    local all_gone = true
    local to_remove = {}
    local row_idx = 0

    for _, row in ipairs(visible_rows) do
        local idx, st = row.idx, row.st
        local target_y = y + KB.header_h + KB.gap_y + row_idx * (KB.row_h + KB.gap_y)
        row_idx = row_idx + 1

        if not st.cur_y then st.cur_y = target_y end
        st.cur_y = kb_lerp(st.cur_y, target_y, 0.3)

        if st.phase == "appear" then
            st.y_offset = kb_lerp(st.y_offset or -KB.row_h, 0, 0.22)
            st.slider = kb_lerp(st.slider, 1, 0.12)
            st.alpha = kb_lerp(st.alpha, kb_state.alpha, 0.18)
            if math.abs(st.y_offset or 0) < 0.5 then
                st.y_offset = 0
                st.phase = "active"
            end
            all_gone = false
        elseif st.phase == "active" then
            st.y_offset = 0
            st.slider = kb_lerp(st.slider, 1, 0.12)
            st.alpha = kb_lerp(st.alpha, kb_state.alpha, 0.18)
            all_gone = false
        elseif st.phase == "wait_slider" then
            st.slider = kb_lerp(st.slider, 0, 0.12)
            st.alpha = kb_lerp(st.alpha, kb_state.alpha, 0.18)
            if st.slider < 0.04 then
                st.slider = 0
                st.phase = "disappear"
            end
            all_gone = false
        elseif st.phase == "disappear" then
            st.y_offset = kb_lerp(st.y_offset or 0, -KB.row_h, 0.22)
            st.alpha = kb_lerp(st.alpha, 0, 0.18)
            if st.alpha < 0.01 then
                to_remove[#to_remove + 1] = idx
            else
                all_gone = false
            end
        end

        if (st.alpha or 0) > 0.01 then
            local ry = math.floor(st.cur_y + (st.y_offset or 0) + 0.5)
            kb_draw_row(x, ry, w, st.label, st.slider,
                math.clamp(st.alpha * master_alpha, 0, 1), light_theme)
        end
    end

    for _, idx in ipairs(to_remove) do kb_row_state[idx] = nil end

    local header_target = show_widget and master_alpha or (all_gone and 0 or kb_state.header_alpha)
    kb_state.header_alpha = kb_lerp(kb_state.header_alpha, header_target, 0.18)

    if kb_state.header_alpha > 0.01 then
        local ar, ag, ab, aa = 185, 190, 255, 255
        if menu.home and menu.home.colors and menu.home.colors.first then
            ar, ag, ab, aa = menu.home.colors.first:get()
        end
        kb_draw_header(x, y, w, KB.header_h, {ar, ag, ab, aa},
            math.clamp(kb_state.header_alpha * master_alpha, 0, 1))
    end
end



_G.PRIORA_SPEC = {
    headless_name_limit = 16,
    full_name_limit = 32,
    row_h = 26,
    pad_x = 10,
    gap_y = 6,
    av_size = 18,
    tri_w = 3,
    tri_gap = 5,
    min_w = 130,
    header_h = 30,
    header_compact_w = 160,
    right_gap = 3
}
_G.PRIORA_SPEC_STATE = {alpha = 0, header_alpha = 0, rows = {}}
_G.PRIORA_SPEC_AVATARS = _G.PRIORA_SPEC_AVATARS or {}
_G.PRIORA_SPEC_VISIBLE_ICON = nil
_G.PRIORA_KB_LIST_ICON = nil
pcall(function()
    _G.PRIORA_SPEC_VISIBLE_ICON = renderer.load_png(base64.decode("iVBORw0KGgoAAAANSUhEUgAAAA4AAAAOCAYAAAAfSC3RAAAACXBIWXMAAAsTAAALEwEAmpwYAAAAlElEQVR4nNXRXQpBURTFccU0XF/XpMRYGAQT8TkKYgAIr5jCTzdbTsoDT6xatc9a/Wufc0ql/xQq6GGKPXaYoFt076A2Nu46Yxi+RLZG/go1cUqgatJlCXxEIwUXnhpGNkA/5lHSz78FZylYjzXEWlnS1XCN7lCcX++ZY5XAo/ADWqL17mXL6GCMbbiYi6z8wc/+km51AhQKQZUdiwAAAABJRU5ErkJggg=="), 14, 14)
end)
pcall(function()
    _G.PRIORA_KB_LIST_ICON = renderer.load_png(base64.decode("iVBORw0KGgoAAAANSUhEUgAAAA4AAAAOCAYAAAAfSC3RAAAACXBIWXMAAAsTAAALEwEAmpwYAAAAeUlEQVR4nNXRsQnCUBSF4YALaGWKjKCQSruAU2ihtSM4QEBs7F0gZJg4kN1noYU8bppXxR9OcYsfDvcUxf+BE3pU2OISZB2JnQ87PMS0kbhEg9n3XiSZj1W944UaZzyTDDjkivtILHOrdrnPOf7MscEtyRWrkTWnzBvD8QlWqQB7iwAAAABJRU5ErkJggg=="), 14, 14)
end)

function priora_spec_clip_text(text, limit)
    text = tostring(text or "")
    if limit and limit > 0 and #text > limit then
        return text:sub(1, limit)
    end
    return text
end

function priora_create_rounded_avatar(img, radius)
    if not img or img.type ~= "rgba" then return nil end
    local w, h = img.width, img.height
    radius = math.min(radius or math.floor(math.min(w, h) * 0.25), math.floor(math.min(w, h) / 2))
    local size = #img.contents
    local src = ffi.cast("uint8_t*", ffi.cast("const char*", img.contents))
    local dst = ffi.new("uint8_t[?]", size)
    ffi.copy(dst, src, size)

    for py = 0, h - 1 do
        for px = 0, w - 1 do
            local keep = true
            local cx, cy = nil, nil
            if px < radius and py < radius then
                cx, cy = radius, radius
            elseif px >= w - radius and py < radius then
                cx, cy = w - radius - 1, radius
            elseif px < radius and py >= h - radius then
                cx, cy = radius, h - radius - 1
            elseif px >= w - radius and py >= h - radius then
                cx, cy = w - radius - 1, h - radius - 1
            end
            if cx then
                local dx, dy = px - cx, py - cy
                keep = dx * dx + dy * dy <= radius * radius
            end
            if not keep then
                dst[(py * w + px) * 4 + 3] = 0
            end
        end
    end
    return renderer.load_rgba(ffi.string(dst, size), w, h)
end

function priora_get_spec_avatar(steam64)
    if not steam64 then return nil end
    if _G.PRIORA_SPEC_AVATARS[steam64] ~= nil then
        return _G.PRIORA_SPEC_AVATARS[steam64] or nil
    end
    local raw = images.get_steam_avatar(steam64)
    if raw then
        local ok, texture = pcall(priora_create_rounded_avatar, raw, _G.PRIORA_SPEC.av_size)
        if ok and texture then
            _G.PRIORA_SPEC_AVATARS[steam64] = texture
            return texture
        end
    end
    _G.PRIORA_SPEC_AVATARS[steam64] = false
    return nil
end

function priora_get_spectators()
    local result = {}
    local lp = entity.get_local_player()
    if lp and entity.is_alive(lp) then
        for i = 1, globals.maxplayers() do
            if entity.get_classname(i) == "CCSPlayer" then
                local obs_mode = entity.get_prop(i, "m_iObserverMode")
                local obs_target = entity.get_prop(i, "m_hObserverTarget")
                if obs_target ~= nil and obs_target <= 64 and not entity.is_alive(i)
                    and (obs_mode == 4 or obs_mode == 5) and obs_target == lp and i ~= lp
                then
                    local steam64 = entity.get_steam64(i)
                    result[#result + 1] = {
                        name = entity.get_player_name(i) or "unknown",
                        steam64 = steam64,
                        avatar = priora_get_spec_avatar(steam64),
                        mode = obs_mode,
                        placeholder = false
                    }
                end
            end
        end
    end

    if #result == 0 and ui.is_menu_open() then
        local preview_name = "burgergodz"
        local steam64 = nil
        if lp then
            local ok, name = pcall(entity.get_player_name, lp)
            if ok and name and name ~= "" then preview_name = name end
            steam64 = entity.get_steam64(lp)
        end
        result[1] = {
            name = preview_name,
            steam64 = steam64,
            avatar = priora_get_spec_avatar(steam64),
            mode = 4,
            placeholder = true
        }
    end
    return result
end

function priora_spec_draw_bg(x, y, w, h, radius, alpha)
    radius = radius or math.floor(h / 2)
    if w <= 0 or h <= 0 then return end
    if renderer.blur then
        pcall(renderer.blur, x, y, w, h, math.floor(255 * alpha), 8)
    end
    render.rect(x, y, w, h, {10, 10, 10, math.floor(150 * alpha)}, radius)
end

function priora_spec_draw_inner_corner(x, y, w, h, radius, side, accent, alpha)
    local r, g, b = accent[1], accent[2], accent[3]
    radius = math.min(radius or math.floor(h / 2), math.floor(h / 2))
    if radius <= 0 or w <= 0 or h <= 0 then return end
    for i = 0, radius * 2 - 1 do
        local dy = i - radius + 0.5
        local abs_dy = math.abs(dy)
        if abs_dy <= radius then
            local inset = radius - math.sqrt(math.max(0, radius * radius - dy * dy))
            local line_alpha = alpha * (1 - abs_dy / radius)
            local line_w = w - inset
            local base_x = side == "left" and x + inset or x + (w - line_w)
            if line_w > 0 then
                renderer.rectangle(base_x, y + i, line_w, 1, r, g, b, line_alpha)
            end
        end
    end
end

function priora_spec_draw_header(x, y, w, h, title, accent, text_color, alpha)
    local cfg = _G.PRIORA_SPEC
    local a255 = math.floor(255 * alpha)
    if a255 <= 0 then return end
    priora_spec_draw_bg(x, y, w, h, 10, alpha)
    local title_w = renderer.measure_text("b", title) or 0
    local left_edge = x + cfg.pad_x + 5
    local right_edge = x + w - cfg.pad_x
    local title_x = left_edge
    if right_edge > left_edge then
        title_x = left_edge + math.floor(((right_edge - left_edge) - title_w) / 2 + 0.5)
    end
    local text_h = select(2, renderer.measure_text("b", "0")) or 12
    local ty = y + math.floor((h - text_h) / 2) - 3
    if _G.PRIORA_SPEC_VISIBLE_ICON then
        local iy = y + math.floor((h - 14) / 2)
        renderer.texture(_G.PRIORA_SPEC_VISIBLE_ICON, x + cfg.pad_x, iy, 14, 14,
            accent[1], accent[2], accent[3], a255, "f")
    end
    renderer.text(title_x, ty, text_color[1], text_color[2], text_color[3], a255, "b", 0, title)
end

function priora_spec_draw_row(x, y, w, entry, accent, text_color, alpha, name_limit)
    local cfg = _G.PRIORA_SPEC
    local a255 = math.floor(255 * alpha)
    if a255 <= 0 then return end
    local pad, avatar_size = cfg.pad_x, cfg.av_size
    priora_spec_draw_bg(x, y, w, cfg.row_h, 10, alpha)
    priora_spec_draw_inner_corner(x + 2, y + 3, 5, cfg.row_h - 4, 10, "right", accent, a255)

    local text_x = x + pad + cfg.tri_w + cfg.tri_gap
    local text_h = select(2, renderer.measure_text("b", "0")) or 12
    -- Optical vertical centering for Gamesense renderer.text.
    local ty = y + math.floor((cfg.row_h - text_h) / 2)
    local max_text_w = math.max(0, w - pad - cfg.tri_w - cfg.tri_gap - avatar_size - pad * 2)
    local shown_name = priora_spec_clip_text(entry.name, name_limit)
    renderer.text(text_x, ty, text_color[1], text_color[2], text_color[3], a255, "b", max_text_w, shown_name)

    local avatar_x = x + w - pad - avatar_size
    local avatar_y = y + math.floor((cfg.row_h - avatar_size) / 2)
    if entry.avatar then
        renderer.texture(entry.avatar, avatar_x, avatar_y, avatar_size, avatar_size, 255, 255, 255, a255, "f")
    else
        renderer.circle(avatar_x + avatar_size / 2, avatar_y + avatar_size / 2,
            30, 30, 30, a255, avatar_size / 2, 0, 1)
    end
end

paint.spectators = draggable:new("spectators", db.src.x - 163, math.floor(db.src.y * 0.5 - 58), {})
paint.spectators.opacity = 0

paint.spectators.update = function(self)
    local setting = menu.other.visuals.spectators
    local enabled = setting and setting.val and setting.val:get() or false
    self.opacity = kb_lerp(self.opacity or 0, enabled and 1 or 0, 0.18)
    return enabled or self.opacity > 0.01
end

paint.spectators.paint = function(self)
    local cfg = _G.PRIORA_SPEC
    local state = _G.PRIORA_SPEC_STATE
    local setting = menu.other.visuals.spectators
    local enabled = setting and setting.val and setting.val:get() or false
    local lp = entity.get_local_player()

    if not lp and not ui.is_menu_open() then
        state.alpha, state.header_alpha, state.rows = 0, 0, {}
        return
    end

    local sw, sh = client.screen_size()
    local header_enabled = setting.header and setting.header:get() or false
    local name_limit = header_enabled and cfg.headless_name_limit or cfg.full_name_limit
    local specs = enabled and priora_get_spectators() or {}
    local count = #specs

    local content_w = cfg.min_w
    for _, spec in ipairs(specs) do
        local shown = priora_spec_clip_text(spec.name, name_limit)
        local name_w = renderer.measure_text("b", shown) or 0
        content_w = math.max(content_w, name_w + cfg.pad_x + cfg.tri_w + cfg.tri_gap + cfg.av_size + cfg.pad_x * 2 + 4)
    end
    if header_enabled then
        content_w = math.max(content_w, (renderer.measure_text("b", "Spectators") or 0) + cfg.pad_x * 2 + 4)
    end
    local row_w = content_w

    local base_x, base_y
    local total_h
    if not header_enabled then
        total_h = count * cfg.row_h + math.max(0, count - 1) * cfg.gap_y
        base_x = sw - cfg.right_gap - row_w
        base_y = math.floor(sh * 0.5 - total_h * 0.5 - 10)
    else
        total_h = cfg.header_h + cfg.gap_y + count * cfg.row_h + math.max(0, count - 1) * cfg.gap_y
        base_x, base_y = self.x, self.y
    end
    base_x = math.clamp(base_x, 0, math.max(0, sw - row_w))
    base_y = math.clamp(base_y, 0, math.max(0, sh - math.max(total_h, 1)))
    self:release(row_w, math.max(total_h, cfg.header_h))

    local ar, ag, ab = 159, 166, 205
    if menu.home and menu.home.colors and menu.home.colors.first then
        ar, ag, ab = menu.home.colors.first:get()
    end
    local accent = {ar, ag, ab}
    local text_color = {215, 218, 224}
    local row_step = cfg.row_h + cfg.gap_y

    local function row_key(entry)
        return tostring(entry.steam64 or "") .. "|" .. tostring(entry.name or "") .. "|"
            .. tostring(entry.mode or 0) .. "|" .. tostring(entry.placeholder and 1 or 0)
    end
    local function row_width(entry)
        local shown = priora_spec_clip_text(entry.name, name_limit)
        return (renderer.measure_text("b", shown) or 0) + cfg.pad_x + cfg.tri_w + cfg.tri_gap
            + cfg.av_size + cfg.pad_x * 2 + 4
    end

    local seen = {}
    for i, entry in ipairs(specs) do
        local key = row_key(entry)
        local target_y = base_y + (header_enabled and cfg.header_h + cfg.gap_y or 0) + (i - 1) * row_step
        local target_w = header_enabled and row_w or row_width(entry)
        seen[key] = true
        local row = state.rows[key]
        if not row then
            row = {alpha = 0, y_offset = header_enabled and -cfg.row_h or 0,
                cur_y = target_y, w = target_w, removing = false, entry = entry}
            state.rows[key] = row
        else
            row.removing = false
            row.entry = entry
        end
        row.cur_y = kb_lerp(row.cur_y, target_y, 0.25)
        row.w = kb_lerp(row.w, target_w, 0.22)
    end
    for key, row in pairs(state.rows) do
        if not seen[key] then row.removing = true end
    end

    local any_active = count > 0
    state.alpha = kb_lerp(state.alpha, any_active and (self.opacity or 0) or 0, 0.18)
    local has_removing = false
    for _, row in pairs(state.rows) do
        if row.removing and (row.alpha or 0) > 0.01 then has_removing = true; break end
    end
    if header_enabled then
        state.header_alpha = kb_lerp(state.header_alpha, (any_active or has_removing) and (self.opacity or 0) or 0, 0.18)
    else
        state.header_alpha = kb_lerp(state.header_alpha, 0, 0.18)
    end

    if state.alpha < 0.01 and state.header_alpha < 0.01 and not any_active and not has_removing then
        state.rows = {}
        return
    end

    local header_bottom = base_y + (header_enabled and cfg.header_h or 0)
    local render_list = {}
    for key, row in pairs(state.rows) do render_list[#render_list + 1] = {key = key, row = row} end
    table.sort(render_list, function(a, b) return (a.row.cur_y or 0) < (b.row.cur_y or 0) end)

    local to_remove = {}
    for _, data in ipairs(render_list) do
        local key, row = data.key, data.row
        if row.removing then
            if header_enabled then row.y_offset = kb_lerp(row.y_offset or 0, -cfg.row_h, 0.22) end
            row.alpha = kb_lerp(row.alpha or 0, 0, 0.18)
            if row.alpha < 0.01 then to_remove[#to_remove + 1] = key end
        else
            if header_enabled then
                row.y_offset = kb_lerp(row.y_offset or 0, 0, 0.22)
                if (row.y_offset or 0) > -0.5 then row.y_offset = 0 end
            end
            row.alpha = kb_lerp(row.alpha or 0, state.alpha, 0.18)
        end

        local draw_y = math.floor(row.cur_y + (row.y_offset or 0) + 0.5)
        local draw_w = math.floor(row.w + 0.5)
        local clip_alpha = 1
        if header_enabled then
            local overlap = header_bottom - draw_y
            if overlap > 0 then clip_alpha = math.clamp(1 - overlap / (cfg.row_h * 0.6), 0, 1) end
        end
        local final_alpha = (row.alpha or 0) * clip_alpha
        if final_alpha > 0.01 and row.entry then
            local row_x = header_enabled and base_x or (sw - cfg.right_gap - draw_w - 2)
            priora_spec_draw_row(row_x, draw_y, draw_w, row.entry, accent, text_color,
                final_alpha, name_limit)
        end
    end
    for _, key in ipairs(to_remove) do state.rows[key] = nil end

    if header_enabled and state.header_alpha > 0.01 then
        priora_spec_draw_header(base_x, base_y, row_w, cfg.header_h, "Spectators",
            accent, text_color, state.header_alpha)
    end
end

paint.watermark = draggable:new("watermark", 15, 15, {
    align = {
        {
            db.src.x / 2, 0, 1, db.src.y
        },
        {
            0, db.src.y - 30, db.src.x, 1
        }
    }
})
paint.watermark.setting = menu.other.visuals.watermark

paint.watermark.update = function(self)
    local enabled = self.setting.val:get()
    local target = enabled and 1 or 0
    self.opacity = animate.lerp(self.opacity or 0, target, 12)
    return enabled or (self.opacity and self.opacity > 0.01)
end

-- ============================================================

local render_melancholia_watermark
do
-- ============================================================
--  WATERMARK  (coldlash.lua — verbatim port)
-- ============================================================

local cl_ico_raw = {
    user           = "iVBORw0KGgoAAAANSUhEUgAAAA4AAAAOCAYAAAAfSC3RAAAACXBIWXMAAAsTAAALEwEAmpwYAAAAiklEQVQokc3MuwkCQRQF0NlcEz+JmYmWYw+ikRagLYiBNYioDViEBvZhFUcGBlzYYZ1E8MKFx5t3JoS/CIaYpw5K0RQvn8R5UgKvmrmUwEcG3kvgPgN3JbCLWw3FufMV1j4YxYafB2OscUhdxV0b6OOEJzaYpW7T7oheDp6xQJV5q7CMNznYAG03b4+Q1OBQ6PO6AAAAAElFTkSuQmCC",
    fps            = "iVBORw0KGgoAAAANSUhEUgAAAA4AAAAOCAYAAAAfSC3RAAAACXBIWXMAAAsTAAALEwEAmpwYAAAAcElEQVR4nOWSMQqAMAxFCw6Cg1OX4iC4O4gXcPAq7YUcpKd9EqiYoYMZnPwQyM/P275zXwsYgQnoLNDMo0MHA7ADG9BUwFWBWQenChYLmFUgTwFIZYIFjMpHC5iUT38HfamTTAv0yssut9v715Wr6QJiYqmSoSEP8wAAAABJRU5ErkJggg==",
    ping           = "iVBORw0KGgoAAAANSUhEUgAAAA4AAAAOCAYAAAAfSC3RAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsMAAA7DAcdvqGQAAAAnSURBVDhPY2CgNfgPBejiBAF9NCIrHoQacSkeJBpxKcDFHkCN5AAAGeXvESXzHlEAAAAASUVORK5CYII=",
    loss           = "iVBORw0KGgoAAAANSUhEUgAAAA4AAAAOCAYAAAAfSC3RAAAACXBIWXMAAAsTAAALEwEAmpwYAAAA10lEQVR4nK3SPUoDQBiE4eQU/pAqRSCdhYqNIDba5QJ6BS9gZ6+dhQfwCCnS6QC0kngDhZSCrY8MfpFVCCbgwMCw+72ws7udzn8L43gVoI8tTMvJ/UXDXZzi0ZduGjA5esBJZufQGu791HUDJre6CxNwUgsfuMVOnWBaTt6tvcxEk4C9OuIRNnGFiwZMvsQGjmu213Y8xKzpuF2ed5zVTPf3BQ3wiheMcF4e1Vr2Botud4j1epKncnLWhn+9Yzqn21n5+bvTEp9gD294x/5SUAMfxCtBy+gT/N9u6lmkdZEAAAAASUVORK5CYII=",
    clock          = "iVBORw0KGgoAAAANSUhEUgAAAA4AAAAOCAYAAAAfSC3RAAAACXBIWXMAAAsTAAALEwEAmpwYAAAAzElEQVR4nK2SQQ6CMBBFWekxRG9hDLpy7QrW4plYWMGQeBj1AHoUdPnMT4ak1gYX2uQnzHReO/NpkvxrASvgCFyAM9AAyyFgDJyADnDA1uQs16omBgq6AROL15J9p7bXxtrershyleTFqdVkPqiZ9sFhlQ9a7gDUfuIKlBGwCXI7mfYN3ABPoBgCZbmLGFYYnFtcq12/ILPBpxE4B+bADHgAi7BA/0mWpxFY0F0mhnv9AxCsm+VeaVJ7uknOjz7AoG3NrOcmCXxv75f1AuUNNMS82KlpAAAAAElFTkSuQmCC",
    sqrt           = "iVBORw0KGgoAAAANSUhEUgAAAA4AAAAOCAYAAAAfSC3RAAAACXBIWXMAAAsTAAALEwEAmpwYAAAAmUlEQVR4nM3QMQ4BQRQG4G01NgoaHdFqtEq1zgE0XIALqFxA4wYah3AHN9CQaEgUIj7ZZIolWUYh8SeTTF7mS/43SfKXQRujcIYox6AyDp4ziIEz3NBBBWkMquGEZdGDJnrovswXuKBeBDe5/uMwa+GK+btKKRpY4xzuKxyzvWJ2qmKPLe6YfkQ53A+VdyhFw4An2Wd9hX6eB259snjhlCxcAAAAAElFTkSuQmCC",
}

local cl_tex = {}

local function cl_load_tex(name, data, w, h)
    if not data or data == "" then return end
    local ok, t = pcall(renderer.load_png, base64.decode(data), w, h)
    if ok and t then cl_tex[name] = t end
end

local cl_tex_loaded = false
local function cl_ensure_tex()
    if cl_tex_loaded then return end
    cl_tex_loaded = true
    cl_load_tex("user",  cl_ico_raw.user,  14, 14)
    cl_load_tex("fps",   cl_ico_raw.fps,   14, 14)
    cl_load_tex("ping",  cl_ico_raw.ping,  14, 14)
    cl_load_tex("loss",  cl_ico_raw.loss,  14, 14)
    cl_load_tex("clock", cl_ico_raw.clock, 14, 14)
    cl_load_tex("sqrt",  cl_ico_raw.sqrt,  14, 14)
end

-- avatar (loaded once, same as coldlash init_avatar)
local cl_got_avatar = false
local cl_av_tex = nil

local function cl_init_avatar()
    if cl_got_avatar then return end
    local lp = entity.get_local_player()
    if not lp then return end
    local s64 = entity.get_steam64(lp)
    if not s64 then return end
    local raw = images.get_steam_avatar(s64)
    if raw then
        local ok, t = pcall(renderer.load_rgba, raw.contents, raw.width, raw.height)
        if ok and t then
            cl_got_avatar = true
            cl_av_tex = t
        end
    end
end

-- verbatim coldlash helpers
local function cl_clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local function cl_lerp(a, b, t)
    t = cl_clamp(t or 0, 0, 1)
    return a + (b - a) * t
end

local function cl_text_w(text)
    local w = renderer.measure_text("b", tostring(text or ""))
    return w
end

local function cl_render_text(x, y, r, g, b, a, text)
    renderer.text(x, y, r, g, b, a, "b", 0, text)
end

-- render_rec: verbatim from coldlash
local function cl_render_rec(x, y, w, h, radius, color)
    radius = math.min(w/2, h/2, radius)
    local r, g, b, a = color[1], color[2], color[3], color[4]
    renderer.rectangle(x, y + radius, w, h - radius*2, r, g, b, a)
    renderer.rectangle(x + radius, y, w - radius*2, radius, r, g, b, a)
    renderer.rectangle(x + radius, y + h - radius, w - radius*2, radius, r, g, b, a)
    if renderer.circle then
        renderer.circle(x + radius,     y + radius,     r, g, b, a, radius,  180, 0.25)
        renderer.circle(x - radius + w, y + radius,     r, g, b, a, radius,   90, 0.25)
        renderer.circle(x - radius + w, y - radius + h, r, g, b, a, radius,    0, 0.25)
        renderer.circle(x + radius,     y - radius + h, r, g, b, a, radius,  -90, 0.25)
    end
end

-- draw_bg: verbatim from coldlash (blur optional)
local function cl_draw_bg(x, y, w, h, rad)
    rad = rad ~= nil and rad or math.floor(h / 2)
    if w <= 0 or h <= 0 then return end
    if renderer.blur then
        for i = 0, rad - 1 do
            local dy    = rad - i - 0.5
            local inset = math.floor(rad - math.sqrt(math.max(0, rad * rad - dy * dy)))
            local lw    = w - inset * 2
            if lw > 0 then
                renderer.blur(x + inset, y + i,          lw, 1, 255, 8)
                renderer.blur(x + inset, y + h - 1 - i,  lw, 1, 255, 8)
            end
        end
        renderer.blur(x, y + rad, w, h - rad * 2, 255, 8)
    end
    cl_render_rec(x, y, w, h, rad, {10, 10, 10, 150})
end

local function cl_draw_avatar(t, x, y, sz, a)
    if not t or a <= 0 then return end
    renderer.texture(t, x, y, sz, sz, 255, 255, 255, a, "f")
end

-- watermark_cache: verbatim from coldlash
local cl_wm_cache = {
    uname = "unknown",
    time_str = "00:00",
    ping = 0,
    ping_spike = 0,
    fps = 0,
    loss = 0,
    var = 0,
    timeout = {
        active = false,
        start = nil,
        grace_start = nil,
        duration = 0.0,
    },
    last_update = 0,
}

-- get_ping: verbatim
local function cl_get_ping()
    local ping = math.floor(client.latency() * 1000)
    local ping_spike = 0
    return ping, ping_spike
end

-- get_var: uses ffi if available, else 0
local function cl_get_var()
    if not ffi then return 0 end
    local ok, nci = pcall(function()
        return net_channel and net_channel.native_GetNetChannelInfo and net_channel.native_GetNetChannelInfo()
    end)
    if not ok or not nci then return 0 end
    local ft     = ffi.new("float[1]")
    local ft_dev = ffi.new("float[1]")
    local fs_dev = ffi.new("float[1]")
    local ok2 = pcall(net_channel.get_remote_framerate, nci, ft, ft_dev, fs_dev)
    if not ok2 then return 0 end
    return math.floor(ft_dev[0] * 1000)
end

-- get_loss: uses ffi if available, else 0
local function cl_get_loss()
    if not ffi then return 0 end
    local ok, netchan = pcall(function()
        return net_channel and net_channel.native_GetNetChannelInfo and net_channel.native_GetNetChannelInfo()
    end)
    if not ok or not netchan then return 0 end
    local incoming, outgoing = 0.0, 0.0
    if net_channel and net_channel.native_GetAvgLoss then
        pcall(function()
            outgoing = net_channel.native_GetAvgLoss(netchan, 0) or 0.0
            incoming = net_channel.native_GetAvgLoss(netchan, 1) or 0.0
        end)
    end
    return math.floor((incoming + outgoing) * 100)
end

-- is_timeout / get_timeout: verbatim
local function cl_is_timeout()
    local ack      = globals.commandack()
    local last_out = globals.lastoutgoingcommand()
    local choke    = globals.chokedcommands()
    local frozen   = globals.servertickcount()
    local desync   = (last_out - ack) > 48
    local score    = 0
    if desync       then score = score + 1 end
    if frozen == 0  then score = score + 2 end
    if choke > 20   then score = score + 1 end
    return score >= 3
end

local function cl_get_timeout()
    local now = globals.realtime()
    if cl_is_timeout() then
        if not cl_wm_cache.timeout.grace_start then
            cl_wm_cache.timeout.grace_start = now
        end
        if now - cl_wm_cache.timeout.grace_start > 0.5 then
            if not cl_wm_cache.timeout.active then
                cl_wm_cache.timeout.active = true
                cl_wm_cache.timeout.start  = now
            end
            cl_wm_cache.timeout.duration = now - cl_wm_cache.timeout.start
        end
    else
        cl_wm_cache.timeout.active      = false
        cl_wm_cache.timeout.start       = nil
        cl_wm_cache.timeout.duration    = 0.0
        cl_wm_cache.timeout.grace_start = nil
    end
    return cl_wm_cache.timeout.duration or 0.0
end

-- ORDER / state: verbatim from coldlash
local cl_ORDER = {
    "branding",
    "username",
    "clock",
    "fps",
    "ping",
    "var",
    "loss",
    "timeout",
}

local cl_state = {
    master_alpha          = 0.0,
    held_w                = 0.0,
    shrink_start          = nil,
    SHRINK_DELAY          = 5.0,
    last_vis_count        = 0,
    last_t                = nil,
    order                 = {},
    blocks                = {},
    order_items           = {},
    loss_hide_timer       = nil,
    loss_force_hidden     = false,
    timeout_hide_timer    = nil,
    timeout_force_hidden  = false,
    HIDE_DELAY            = 5.0,
    releasing             = false,
    release_start         = nil,
    prev_block_visible    = nil,
    last_branding_text    = nil,
}

for i = 1, #cl_ORDER do cl_state.order[i] = cl_ORDER[i] end

-- get_block_enabled: all blocks always on (no coldlash menu in prioraclub)
local function cl_get_block_enabled(block_id)
    return true
end

-- make_block: verbatim
local function cl_make_block(def)
    return {
        id              = def.id,
        visible_fn      = def.visible_fn,
        value_fn        = def.value_fn,
        measure_fn      = def.measure_fn,
        render_fn       = def.render_fn,
        no_shrink_delay = def.no_shrink_delay or false,
        alpha           = 0.0,
        width           = 0.0,
        target_w        = 0.0,
        held_target_w   = 0.0,
        block_shrink_start = nil,
        visible         = false,
    }
end

-- update_metrics: verbatim
local function cl_update_metrics()
    local now = globals.realtime()
    if now - cl_wm_cache.last_update < 0.5 then return end
    cl_wm_cache.last_update = now
    cl_wm_cache.var  = cl_get_var()
    cl_wm_cache.ping, cl_wm_cache.ping_spike = cl_get_ping()
    cl_wm_cache.loss = cl_get_loss()
    local raw_fps = 1 / globals.frametime()
    cl_wm_cache.fps = cl_clamp(cl_wm_cache.fps * 0.7 + raw_fps * 0.3, 0, 6107)
end

-- build_context: verbatim with prioraclub-compatible username + accent
local function cl_build_context(self)
    cl_update_metrics()

    local uname = tostring(db and db.server and db.server.user or "user")

    local h_val, ffi_val = client.system_time()
    local time_str = string.format("%02d:%02d", h_val, ffi_val)

    cl_wm_cache.timeout.duration = cl_get_timeout()
    cl_wm_cache.uname    = uname
    cl_wm_cache.time_str = time_str

    -- accent from prioraclub menu colour picker (same field as before)
    local ar, ag, ab = 159, 166, 205
    local wm = self and self.setting
    if wm and wm.colors and wm.colors.first and wm.colors.first.get then
        ar, ag, ab = wm.colors.first:get()
    end

    return {
        uname      = cl_wm_cache.uname,
        time_str   = cl_wm_cache.time_str,
        ping       = cl_wm_cache.ping,
        ping_spike = cl_wm_cache.ping_spike,
        fps        = math.floor(cl_wm_cache.fps + 0.5),
        loss       = cl_wm_cache.loss,
        timeout    = cl_wm_cache.timeout.duration,
        var        = cl_wm_cache.var,
        menu_open  = ui.is_menu_open(),
        branding   = "coldlash",
        tc         = {215, 218, 224},
        lc         = {185, 188, 195},
        accent     = {ar, ag, ab},
    }
end

-- init_blocks: verbatim from coldlash
local cl_blocks_inited = false
local function cl_init_blocks()
    if cl_blocks_inited then return end
    cl_blocks_inited = true
    cl_state.blocks = {
        avatar = cl_make_block({
            id = "avatar",
            visible_fn = function(ctx)
                return cl_get_block_enabled("avatar")
            end,
            measure_fn = function(ctx)
                local AV   = 20
                local BGAP = 4
                return AV + BGAP
            end,
            render_fn = function(ctx, x, y, w, h, alpha)
                if alpha <= 0.01 then return end
                local AV   = 20
                local ay   = y + math.floor((h - AV) / 2)
                local a255 = math.floor(255 * alpha)
                local av_t = cl_av_tex
                cl_draw_avatar(av_t, x - 6, ay, AV, a255)
            end,
        }),
        branding = cl_make_block({
            id = "branding",
            no_shrink_delay = true,
            visible_fn = function(ctx)
                return true
            end,
            measure_fn = function(ctx)
                return cl_text_w(ctx.branding) + 12
            end,
            render_fn = function(ctx, x, y, w, h, alpha)
                local a255 = math.floor(alpha * 255)
                local ty = y + math.floor((h - renderer.measure_text("b", "0")) / 2) - 3
                cl_render_text(x, ty, ctx.accent[1], ctx.accent[2], ctx.accent[3], a255, ctx.branding)
            end,
        }),
        username = cl_make_block({
            id = "username",
            visible_fn = function(ctx)
                return cl_get_block_enabled("username")
            end,
            measure_fn = function(ctx)
                local ICO = 14; local IGAP = 4; local BGAP = 12
                return ICO + IGAP + cl_text_w(ctx.uname) + BGAP
            end,
            render_fn = function(ctx, x, y, w, h, alpha)
                if alpha <= 0.01 then return end
                local ICO = 14; local IGAP = 4
                local a255 = math.floor(255 * alpha)
                local ay   = y + math.floor((h - ICO) / 2)
                local ty   = y + math.floor((h - renderer.measure_text("b", "0")) / 2) - 3
                if cl_tex.user then
                    renderer.texture(cl_tex.user, x, ay, ICO, ICO, 210, 210, 210, a255, "b", "f")
                end
                cl_render_text(x + ICO + IGAP, ty, 210, 210, 210, a255, ctx.uname)
            end,
        }),
        clock = cl_make_block({
            id = "clock",
            visible_fn = function(ctx)
                return cl_get_block_enabled("clock")
            end,
            measure_fn = function(ctx)
                local ICO = 14; local IGAP = 4; local BGAP = 12
                return ICO + IGAP + cl_text_w(ctx.time_str) + BGAP
            end,
            render_fn = function(ctx, x, y, w, h, alpha)
                if alpha <= 0.01 then return end
                local ICO = 14; local IGAP = 4
                local a255 = math.floor(255 * alpha)
                local ay   = y + math.floor((h - ICO) / 2)
                local ty   = y + math.floor((h - renderer.measure_text("b", "0")) / 2) - 3
                if cl_tex.clock then
                    renderer.texture(cl_tex.clock, x, ay, ICO, ICO, 210, 210, 210, a255, "b", "f")
                end
                cl_render_text(x + ICO + IGAP, ty, 210, 210, 210, a255, ctx.time_str)
            end,
        }),
        fps = cl_make_block({
            id = "fps",
            visible_fn = function(ctx)
                return cl_get_block_enabled("fps")
            end,
            measure_fn = function(ctx)
                local ICO = 14; local IGAP = 4; local LGAP = 3; local BGAP = 12
                return ICO + IGAP + cl_text_w(tostring(ctx.fps)) + LGAP + cl_text_w("fps") + BGAP
            end,
            render_fn = function(ctx, x, y, w, h, alpha)
                if alpha <= 0.01 then return end
                local ICO = 14; local IGAP = 4; local BGAP = 12
                local a255 = math.floor(255 * alpha)
                local ay   = y + math.floor((h - ICO) / 2)
                local ty   = y + math.floor((h - renderer.measure_text("b", "0")) / 2) - 3
                if cl_tex.fps then
                    renderer.texture(cl_tex.fps, x, ay, ICO, ICO, 210, 210, 210, a255, "f")
                end
                cl_render_text(x + ICO + IGAP, ty, 210, 210, 210, a255, tostring(ctx.fps))
                cl_render_text(x + w - BGAP - cl_text_w("fps"), ty, 210, 210, 210, a255, "fps")
            end,
        }),
        ping = cl_make_block({
            id = "ping",
            visible_fn = function(ctx)
                return cl_get_block_enabled("ping")
            end,
            measure_fn = function(ctx)
                local ICO = 13; local IGAP = 4; local BGAP = 12
                return ICO + IGAP + cl_text_w(tostring(ctx.ping)) + cl_text_w("ms") + BGAP
            end,
            render_fn = function(ctx, x, y, w, h, alpha)
                if alpha <= 0.01 then return end
                local ICO = 13; local IGAP = 4; local BGAP = 12
                local a255 = math.floor(255 * alpha)
                local ay   = y + math.floor((h - ICO) / 2)
                local ty   = y + math.floor((h - renderer.measure_text("b", "0")) / 2) - 3
                if cl_tex.ping then
                    renderer.texture(cl_tex.ping, x, ay, ICO, ICO, 210, 210, 210, a255, "f")
                end
                cl_render_text(x + ICO + IGAP, ty, 210, 210, 210, a255, tostring(ctx.ping))
                cl_render_text(x + w - BGAP - cl_text_w("ms"), ty, 210, 210, 210, a255, "ms")
            end,
        }),
        loss = cl_make_block({
            id = "loss",
            visible_fn = function(ctx)
                if not cl_get_block_enabled("loss") then
                    cl_state.loss_hide_timer = nil
                    cl_state.loss_was_bad = false
                    return false
                end
                if ctx.loss > 0 then
                    cl_state.loss_was_bad = true
                    cl_state.loss_hide_timer = nil
                    return true
                end
                if ctx.menu_open then return true end
                if not cl_state.loss_was_bad then return false end
                if cl_state.loss_hide_timer == nil then
                    cl_state.loss_hide_timer = globals.realtime()
                end
                if (globals.realtime() - cl_state.loss_hide_timer) < cl_state.HIDE_DELAY then
                    return true
                end
                cl_state.loss_was_bad = false
                return false
            end,
            measure_fn = function(ctx)
                local ICO = 15; local IGAP = 4; local LGAP = 3; local BGAP = 12
                local val = tostring(ctx.loss) .. "%"
                return ICO + IGAP + cl_text_w(val) + LGAP + cl_text_w("LOSS") + BGAP
            end,
            render_fn = function(ctx, x, y, w, h, alpha)
                if alpha <= 0.01 then return end
                local ICO = 14; local IGAP = 4; local BGAP = 12
                local a255 = math.floor(255 * alpha)
                local ay   = y + math.floor((h - ICO) / 2)
                local ty   = y + math.floor((h - renderer.measure_text("b", "0")) / 2) - 3
                local val  = tostring(ctx.loss) .. "%"
                local ls_r, ls_g, ls_b = 210, 210, 210
                if ctx.loss > 0 then ls_r, ls_g, ls_b = 220, 60, 60 end
                if cl_tex.loss then
                    renderer.texture(cl_tex.loss, x, ay, ICO, ICO, 210, 210, 210, a255, "f")
                end
                cl_render_text(x + ICO + IGAP, ty, ls_r, ls_g, ls_b, a255, val)
                cl_render_text(x + w - BGAP - cl_text_w("LOSS"), ty, ls_r, ls_g, ls_b, a255, "LOSS")
            end,
        }),
        timeout = cl_make_block({
            id = "timeout",
            visible_fn = function(ctx)
                return cl_get_block_enabled("timeout")
            end,
            measure_fn = function(ctx)
                local BGAP = 12
                return cl_text_w("ColdLash Exclusive") + BGAP
            end,
            render_fn = function(ctx, x, y, w, h, alpha)
                if alpha <= 0.01 then return end
                local a255 = math.floor(255 * alpha)
                local ty   = y + math.floor((h - renderer.measure_text("b", "0")) / 2) - 3
                cl_render_text(x, ty, ctx.accent[1], ctx.accent[2], ctx.accent[3], a255, "ColdLash Exclusive")
            end,
        }),
        var = cl_make_block({
            id = "var",
            visible_fn = function(ctx)
                if not cl_get_block_enabled("var") then
                    cl_state.var_hide_timer = nil
                    cl_state.var_was_bad = false
                    return false
                end
                if ctx.var and ctx.var >= 3 then
                    cl_state.var_was_bad = true
                    cl_state.var_hide_timer = nil
                    return true
                end
                if ctx.menu_open then return true end
                if not cl_state.var_was_bad then return false end
                if cl_state.var_hide_timer == nil then
                    cl_state.var_hide_timer = globals.realtime()
                end
                if (globals.realtime() - cl_state.var_hide_timer) < cl_state.HIDE_DELAY then
                    return true
                end
                cl_state.var_was_bad = false
                return true
            end,
            measure_fn = function(ctx)
                local ICO = 16; local IGAP = 4; local LGAP = 3; local BGAP = 12
                local val = string.format("%.0f", ctx.var)
                return ICO + IGAP + cl_text_w(val) + LGAP + cl_text_w("VAR") + BGAP
            end,
            render_fn = function(ctx, x, y, w, h, alpha)
                if alpha <= 0.01 then return end
                local ICO = 16; local IGAP = 4; local BGAP = 12
                local a255 = math.floor(255 * alpha)
                local ay   = y + math.floor((h - ICO) / 2)
                local ty   = y + math.floor((h - renderer.measure_text("b", "0")) / 2) - 3
                local val  = string.format("%.0f", ctx.var)
                local var_r, var_g, var_b = 210, 210, 210
                if ctx.var >= 5 then
                    var_r, var_g, var_b = 220, 60, 60
                elseif ctx.var >= 3 then
                    var_r, var_g, var_b = 220, 180, 60
                end
                if cl_tex.sqrt then
                    renderer.texture(cl_tex.sqrt, x, ay, ICO, ICO, 210, 210, 210, a255, "f")
                end
                cl_render_text(x + ICO + IGAP, ty, var_r, var_g, var_b, a255, val)
                cl_render_text(x + w - BGAP - cl_text_w("VAR"), ty, var_r, var_g, var_b, a255, "VAR")
            end,
        }),
    }
    for id, block in pairs(cl_state.blocks) do
        block.alpha              = 0.0
        block.width              = 0.0
        block.target_w           = 0.0
        block.held_target_w      = 0.0
        block.block_shrink_start = nil
        block.visible            = false
    end
end

-- draw_watermark: verbatim from coldlash, wrapped as render_melancholia_watermark
render_melancholia_watermark = function(self, alpha)
    if not alpha or alpha <= 0 then return end

    cl_ensure_tex()
    cl_init_blocks()
    cl_init_avatar()

    -- master_alpha driven by prioraclub opacity system (passed as alpha)
    cl_state.master_alpha = cl_lerp(cl_state.master_alpha, alpha > 0.01 and 1.0 or 0.0, 0.18)
    if cl_state.master_alpha < 0.01 then return end

    local sw, sh = client.screen_size()
    local now = client.timestamp() / 1000.0
    local dt  = 0.016
    if cl_state.last_t ~= nil then
        dt = now - cl_state.last_t
        if dt <= 0 then dt = 0.016 end
        if dt > 0.1 then dt = 0.1 end
    end
    cl_state.last_t = now

    local ctx = cl_build_context(self)

    local branding_changed = cl_state.last_branding_text ~= nil and cl_state.last_branding_text ~= ctx.branding
    cl_state.last_branding_text = ctx.branding

    local H   = 36
    local PAD = 10
    local GAP = 0

    local total_dynamic_w    = 0
    local block_measure_cache = {}

    for id, block in pairs(cl_state.blocks) do
        local visible = block.visible_fn(ctx) and cl_state.master_alpha > 0.01
        block.visible = visible

        local target = 0.0
        if visible then
            local full_w = block.measure_fn(ctx)
            block_measure_cache[id] = full_w
            target = full_w * cl_state.master_alpha
        else
            block_measure_cache[id] = block_measure_cache[id] or 0
            target = 0.0
        end

        block.alpha = cl_lerp(block.alpha, visible and cl_state.master_alpha or 0.0, math.min(12.0 * dt, 1))

        if not visible then
            block.held_target_w    = 0.0
            block.block_shrink_start = nil
        elseif block.no_shrink_delay then
            block.held_target_w    = target
            block.block_shrink_start = nil
        else
            if target >= (block.held_target_w or 0.0) then
                block.held_target_w    = target
                block.block_shrink_start = nil
            elseif not block.block_shrink_start then
                block.block_shrink_start = now
            elseif (now - block.block_shrink_start) >= cl_state.SHRINK_DELAY then
                block.held_target_w    = target
                block.block_shrink_start = nil
            end
        end

        block.target_w = block.held_target_w or 0.0
        block.width    = cl_lerp(block.width, block.target_w, math.min(14.0 * dt, 1))
        if block.width < 0.5 then block.width = 0.0 end

        total_dynamic_w = total_dynamic_w + block.width
    end

    local avatar_block = cl_state.blocks.avatar
    local avatar_w     = avatar_block.width

    local total_w = PAD * 2 + avatar_w
    for _, id in ipairs(cl_state.order) do
        local block = cl_state.blocks[id]
        if block then total_w = total_w + GAP + block.width end
    end
    total_w = math.max(math.floor(total_w + 0.5), PAD * 2)

    local any_newly_hidden = false
    if cl_state.prev_block_visible then
        for id, block in pairs(cl_state.blocks) do
            if cl_state.prev_block_visible[id] == true and not block.visible then
                any_newly_hidden = true
            end
        end
    end
    if not cl_state.prev_block_visible then cl_state.prev_block_visible = {} end
    for id, block in pairs(cl_state.blocks) do
        cl_state.prev_block_visible[id] = block.visible
    end

    local menu_vis_count = 0
    if cl_get_block_enabled("avatar")   then menu_vis_count = menu_vis_count + 1 end
    if cl_get_block_enabled("username") then menu_vis_count = menu_vis_count + 1 end
    if cl_get_block_enabled("clock")    then menu_vis_count = menu_vis_count + 1 end
    if cl_get_block_enabled("fps")      then menu_vis_count = menu_vis_count + 1 end
    if cl_get_block_enabled("ping")     then menu_vis_count = menu_vis_count + 1 end
    if cl_get_block_enabled("var")      then menu_vis_count = menu_vis_count + 1 end
    if cl_get_block_enabled("loss")     then menu_vis_count = menu_vis_count + 1 end
    if true                             then menu_vis_count = menu_vis_count + 1 end
    local toggle_detected = cl_state.last_vis_count ~= menu_vis_count
    if toggle_detected then cl_state.last_vis_count = menu_vis_count end

    if toggle_detected or any_newly_hidden or branding_changed then
        cl_state.releasing     = true
        cl_state.release_start = now
        cl_state.shrink_start  = nil
    end

    if cl_state.releasing then
        if total_w > cl_state.held_w + 2 then
            cl_state.releasing     = false
            cl_state.release_start = nil
            cl_state.held_w        = total_w
            cl_state.shrink_start  = nil
        else
            cl_state.held_w = total_w
            if cl_state.release_start and (now - cl_state.release_start) > 1.0 then
                cl_state.releasing     = false
                cl_state.release_start = nil
            end
        end
    else
        if total_w >= cl_state.held_w then
            cl_state.held_w       = total_w
            cl_state.shrink_start = nil
        elseif cl_state.shrink_start == nil then
            cl_state.shrink_start = now
        end
        if cl_state.shrink_start ~= nil and (now - cl_state.shrink_start) >= cl_state.SHRINK_DELAY then
            cl_state.shrink_start  = nil
            cl_state.releasing     = true
            cl_state.release_start = now
        end
    end

    total_w = cl_state.held_w

    -- position: use prioraclub setting if available, else default "Top right"
    local pos = self.setting and self.setting.position and self.setting.position:get() or "Right"
    local x, y
    if pos == "Bottom" then
        x = math.floor((sw - total_w) * 0.5)
        y = sh - H - 5
    else
        x = sw - 10 - total_w
        y = 10
    end

    self:release(total_w, H)

    local bg_alpha = math.floor(150 * cl_state.master_alpha)
    if bg_alpha > 0 then
        cl_draw_bg(x, y, total_w - 15, H)
    end

    local cursor = x + total_w - PAD

    if avatar_block.width > 0.5 then
        local w  = avatar_block.width
        local bx = cursor - w
        avatar_block.render_fn(ctx, bx, y, w, H, avatar_block.alpha)
        cursor = bx
    end

    for _, id in ipairs(cl_state.order) do
        local block = cl_state.blocks[id]
        if block and block.width > 0.5 then
            local w  = block.width
            local bx = cursor - w
            block.render_fn(ctx, bx, y, w, H, block.alpha)
            cursor = bx - GAP
        else
            cursor = cursor - GAP
        end
    end
end

end -- watermark do block

local alt_wm_fps, alt_wm_var, alt_wm_ping = 0, 0, 0
local alt_wm_last_update = 0

local function alt_wm_section(color_value, flags, text, shift_x, shift_y)
    return {
        color = color_value,
        flags = flags or "",
        text = tostring(text or ""),
        shift_x = shift_x or 0,
        shift_y = shift_y or 0
    }
end

local function alt_wm_metric_color(value, good_limit, warning_limit, lower_is_better)
    local red = {139, 31, 31, 255}
    local green = {146, 183, 51, 255}
    local orange = {183, 121, 51, 255}
    if lower_is_better then
        if value < good_limit then return green end
        if value < warning_limit then return orange end
        return red
    end
    if value < good_limit then return red end
    if value < warning_limit then return orange end
    return green
end

local function alt_wm_draw_shadow(x, y, w, h, alpha)
    local center = math.floor(0.5 + w * 0.5)
    local edge_a = math.floor(30 * alpha)
    local center_a = math.floor(160 * alpha)
    renderer.gradient(x, y, center, h, 0, 0, 0, edge_a, 0, 0, 0, center_a, true)
    renderer.gradient(x + center, y, w - center, h, 0, 0, 0, center_a, 0, 0, 0, edge_a, true)
end

local function alt_wm_draw_outline(x, y, w, h, alpha)
    local center = math.floor(0.5 + w * 0.5)
    local center_a = math.floor(50 * alpha)
    local function line(py)
        renderer.gradient(x, py, center, 1, 0, 0, 0, 0, 0, 0, 0, center_a, true)
        renderer.gradient(x + center, py, w - center, 1, 0, 0, 0, center_a, 0, 0, 0, 0, true)
    end
    line(y)
    line(y + h - 1)
end

local function alt_wm_kd()
    if session then
        local kills = tonumber(session.kills) or 0
        local deaths = tonumber(session.deaths) or 0
        return deaths > 0 and kills / deaths or kills
    end
    return nil
end

local function alt_wm_speed()
    local lp = entity.get_local_player()
    if not lp then return 0 end
    local vx, vy = entity.get_prop(lp, "m_vecVelocity")
    return math.floor(math.sqrt((vx or 0) ^ 2 + (vy or 0) ^ 2))
end

local function render_alternative_watermark(self, alpha)
    if not alpha or alpha <= 0.01 then return end

    local now = globals.realtime()
    if now - alt_wm_last_update > 0.5 then
        local frametime = globals.frametime()
        alt_wm_fps = frametime > 0 and math.floor(0.5 + 1 / frametime) or 0
        alt_wm_var = math.floor(0.5 + ((globalvars and globalvars.absoluteframestarttimestddev or 0) * 1000))
        alt_wm_ping = math.floor(0.5 + client.latency() * 1000)
        alt_wm_last_update = now
    end

    local display = self.setting.alt_display
    local function enabled(name)
        return display and display.get and display:get(name)
    end

    local ar, ag, ab = 185, 190, 255
    if self.setting.colors and self.setting.colors.first then
        ar, ag, ab = self.setting.colors.first:get()
    end
    local white = {194, 194, 194, 255}
    local accent = {ar, ag, ab, 255}
    local list = {}

    if enabled("Logo") then
        list[#list + 1] = {
            alt_wm_section({159, 202, 43, 255}, "", "gamesense")
        }
    end
    if enabled("FPS") then
        list[#list + 1] = {
            alt_wm_section(alt_wm_metric_color(alt_wm_fps, 60, 120, false), "", alt_wm_fps),
            alt_wm_section(white, "-", "FPS", 1, 2)
        }
    end
    if enabled("Frametime variance") then
        list[#list + 1] = {
            alt_wm_section(alt_wm_metric_color(alt_wm_var, 2, 3, true), "", alt_wm_var),
            alt_wm_section(white, "-", "VAR", 1, 2)
        }
    end
    if enabled("Ping") then
        list[#list + 1] = {
            alt_wm_section(alt_wm_metric_color(alt_wm_ping, 40, 100, true), "", alt_wm_ping),
            alt_wm_section(white, "-", "PING", 1, 2)
        }
    end
    if enabled("Speed") then
        list[#list + 1] = {
            alt_wm_section(white, "", alt_wm_speed()),
            alt_wm_section(white, "-", "SPEED", 1, 2)
        }
    end
    if enabled("K/D ratio") then
        local kd = alt_wm_kd()
        if kd ~= nil then
            local kd_color = kd > 2 and {146, 183, 51, 255} or ((kd > 0 and kd < 1) and {139, 31, 31, 255} or {183, 121, 51, 255})
            list[#list + 1] = {
                alt_wm_section(kd_color, "", string.format("%.1f", kd)),
                alt_wm_section(white, "-", "K/D", 1, 2)
            }
        end
    end
    if enabled("Clock") then
        local h, m, sec = client.system_time()
        list[#list + 1] = {alt_wm_section(white, "", string.format("%02d:%02d:%02d", h, m, sec))}
    end

    local measures, total_width, max_height = {}, 0, 0
    for i = 1, #list do
        measures[i] = {}
        for j = 1, #list[i] do
            local section = list[i][j]
            local tw, th = renderer.measure_text(section.flags, section.text)
            measures[i][j] = {x = tw or 0, y = th or 0}
            total_width = total_width + (tw or 0) + section.shift_x
            max_height = math.max(max_height, th or 0)
        end
        if i ~= #list then total_width = total_width + 12 end
    end

    local height = 20
    local width = total_width + 15
    local sw, sh = client.screen_size()
    local x, y = sw - width - 5, 5
    local position = self.setting.alt_position and self.setting.alt_position:get() or "Top-right"
    if position == "Bottom-center" then
        x = (sw - width) / 2
        y = sh - height - 5
    end

    self.x, self.y = x, y
    self:release(width, height)

    local grad_x = x - 10
    local grad_w = width + 20
    alt_wm_draw_shadow(grad_x, y, grad_w, height, alpha)
    alt_wm_draw_outline(grad_x, y, grad_w, height, alpha)

    local draw_x = x + 5
    local draw_y = y + height / 2
    local offset = 0
    for i = 1, #list do
        for j = 1, #list[i] do
            local section = list[i][j]
            local size = measures[i][j]
            local c = section.color
            renderer.text(draw_x + offset + section.shift_x, draw_y - 6 + section.shift_y,
                c[1], c[2], c[3], math.floor((c[4] or 255) * alpha), section.flags, 0, section.text)
            offset = offset + size.x
        end
        offset = offset + 12
    end
end

local function resolve_watermark_position(self, w, h, default_x, default_y, draggable_position)
    local sw, sh = client.screen_size()
    local pos = self.setting.position and self.setting.position:get() or "Custom"
    local x, y = default_x or self.x, default_y or self.y
    if pos == "Left" then
        x, y = 5, math.floor((sh - h) * 0.5)
    elseif pos == "Right" then
        x, y = sw - w - 5, 5
    elseif pos == "Bottom" then
        x, y = math.floor((sw - w) * 0.5), sh - h - 5
    elseif draggable_position then
        x, y = self.x, self.y
    end
    self:release(w, h)
    return x, y
end

paint.watermark.text = function(self, a, base_alpha)
    local base = base_alpha or (self.alpha or 1)
    local alpha = base * (1 - (a or 0))
    local style = self.setting.style and self.setting.style:get() or "Default"
    local screen_x, screen_y = client.screen_size()

    local function hsv_to_rgb(h, s, v)
        local c = v * s
        local x = c * (1 - math.abs((h / 60) % 2 - 1))
        local m = v - c
        local r, g, b = 0, 0, 0
        if h < 60 then r, g, b = c, x, 0
        elseif h < 120 then r, g, b = x, c, 0
        elseif h < 180 then r, g, b = 0, c, x
        elseif h < 240 then r, g, b = 0, x, c
        elseif h < 300 then r, g, b = x, 0, c
        else r, g, b = c, 0, x end
        return (r + m) * 255, (g + m) * 255, (b + m) * 255
    end

    local function utf8_chars(str)
        local chars = {}
        local i = 1
        local len = #str
        while i <= len do
            local c = str:byte(i)
            local char_len = 1
            if c and c >= 0xF0 then
                char_len = 4
            elseif c and c >= 0xE0 then
                char_len = 3
            elseif c and c >= 0xC0 then
                char_len = 2
            end
            table.insert(chars, str:sub(i, i + char_len - 1))
            i = i + char_len
        end
        return chars
    end

    local function rainbow_text(text, speed, saturation, dir)
        local result = {}
        local t = globals.curtime() * (speed or 1)
        local chars = utf8_chars(text)
        local len = #chars
        if len == 0 then
            return ""
        end
        for i = 1, len do
            local idx = dir == "Left" and (len - i) or (i - 1)
            local hue = (t * 50 + (idx / len) * 360) % 360
            local r, g, b = hsv_to_rgb(hue, (saturation or 0.9), 1)
            table.insert(result, clr.rgb(r, g, b, 255):hexa(true))
            table.insert(result, chars[i])
        end
        return table.concat(result)
    end

    local function parse_watermark_text(text)
        if not text or text == "" then
            return {prefix = "", body = "", postfix = ""}
        end
        local tmp = text
        tmp = tmp:gsub("prefix=", "\nP:"):gsub("body=", "\nB:"):gsub("postfix=", "\nS:")
        local parts = {prefix = "", body = "", postfix = ""}
        local has_tag = false
        for line in tmp:gmatch("[^\n]+") do
            local tag = line:sub(1, 2)
            if tag == "P:" then
                parts.prefix = line:sub(3):gsub("^%s+", "")
                has_tag = true
            elseif tag == "B:" then
                parts.body = line:sub(3):gsub("^%s+", "")
                has_tag = true
            elseif tag == "S:" then
                parts.postfix = line:sub(3):gsub("^%s+", "")
                has_tag = true
            elseif not has_tag then
                parts.body = line
            end
        end
        parts.has_markers = has_tag
        return parts
    end

    local function gradient_text(text, color1, color2, speed, dir)
        local result = {}
        local time = globals.curtime() * (speed or 1)
        local chars = utf8_chars(text)
        local len = #chars
        if len == 0 then
            return ""
        end
        for i = 1, len do
            local t = (i - 1) / math.max(1, len - 1)
            if dir == "Left" then
                t = 1 - t
            end
            local phase = math.abs(math.cos((t + time) * math.pi))
            local r = color1.r + (color2.r - color1.r) * phase
            local g = color1.g + (color2.g - color1.g) * phase
            local b = color1.b + (color2.b - color1.b) * phase
            table.insert(result, clr.rgb(r, g, b, 255):hexa(true))
            table.insert(result, chars[i])
        end
        return table.concat(result)
    end

    if style == "Branded" then
        local first = {self.setting.colors.first:get()}
        local accent_r = first[1] or 185
        local accent_g = first[2] or 190
        local accent_b = first[3] or 255
        local draw_alpha = math.max(0, math.min(255, math.floor((first[4] or 255) * alpha + 0.5)))
        local white_code = ("\a%02x%02x%02x%02x"):format(255, 255, 255, draw_alpha)
        local accent_code = ("\a%02x%02x%02x%02x"):format(accent_r, accent_g, accent_b, draw_alpha)
        local user = sanitize_watermark_text(db.server.user or "user") or "user"
        local build = sanitize_watermark_text(db.server.version[1] or "Beta") or "Beta"
        local text1 = "PRIORA" .. accent_code .. ".CLUB"
        local text2 = "USER - " .. string.upper(user) .. " [" .. accent_code .. string.upper(build) .. white_code .. "]"
        local _, line_h = renderer.measure_text("-", text2)
        local avatar_size = 36
        local base_x = 11
        local base_y = math.floor(screen_y * 0.5 - avatar_size * 0.5)
        local text_x = base_x + avatar_size + 5

        local lp = entity.get_local_player()
        if lp then
            local steam = entity.get_steam64(lp)
            local avatar = steam and images.get_steam_avatar(steam) or nil
            if avatar then
                local texture = renderer.load_rgba(avatar.contents, avatar.width, avatar.height)
                renderer.texture(_custom_avatar_tex or texture, base_x, base_y, avatar_size, avatar_size,
                    255, 255, 255, draw_alpha, "f")
            end
        end

        renderer.text(text_x, math.floor(screen_y * 0.5 - line_h - 1), 255, 255, 255, draw_alpha, "-", 0, text1)
        renderer.text(text_x, math.floor(screen_y * 0.5 + 2), 255, 255, 255, draw_alpha, "-", 0, text2)
        local text1_w = renderer.measure_text("-", "PRIORA.CLUB")
        local text2_w = renderer.measure_text("-", "USER - " .. string.upper(user) .. " [" .. string.upper(build) .. "]")
        self:release(avatar_size + 5 + math.max(text1_w, text2_w), avatar_size)
        return
    end

    if style == "Wings Modern" then
        local first = {self.setting.colors.first:get()}
        local prefix = "P R I O R A"
        local animated = " C L U B"
        local plain_text = prefix .. animated
        local highlight_fraction = (globals.realtime() / 2 % 1.2 * 2) - 1.2
        local output = prefix
        local draw_alpha = math.max(0, math.min(255, math.floor(255 * alpha + 0.5)))

        for idx = 1, #animated do
            local character_fraction = idx / #animated
            local r1, g1, b1 = 255, 255, 255
            local delta = character_fraction - highlight_fraction
            if delta >= 0 and delta <= 1.4 then
                if delta > 0.7 then
                    delta = 1.4 - delta
                end
                r1 = r1 + (55 - r1) * delta / 0.8
                g1 = g1 + (55 - g1) * delta / 0.8
                b1 = b1 + (55 - b1) * delta / 0.8
            end
            output = output .. ("\a%02x%02x%02x%02x%s"):format(
                math.max(0, math.min(255, math.floor(r1 + 0.5))),
                math.max(0, math.min(255, math.floor(g1 + 0.5))),
                math.max(0, math.min(255, math.floor(b1 + 0.5))),
                draw_alpha,
                animated:sub(idx, idx)
            )
        end

        local beta_text = "[ B E T A ]"
        local text_w, text_h = renderer.measure_text("", plain_text)
        local beta_w, beta_h = renderer.measure_text("", beta_text)
        local beta_gap = 2
        local block_w = math.max(text_w, beta_w)
        local block_h = beta_h + beta_gap + text_h
        local pos = self.setting.position and self.setting.position:get() or "Right"
        local x, y = self.x, self.y
        if pos == "Left" then
            x, y = 20, math.floor((screen_y - block_h) * 0.5)
        elseif pos == "Right" then
            x, y = screen_x - block_w - 20, math.floor((screen_y - block_h) * 0.5)
        elseif pos == "Bottom" then
            x, y = math.floor((screen_x - block_w) * 0.5), screen_y - block_h - 20
        end

        local beta_x = x + math.floor((block_w - beta_w) * 0.5)
        local text_x = x + math.floor((block_w - text_w) * 0.5)
        local beta_y = y
        local text_y = y + beta_h + beta_gap

        self:release(block_w, block_h)
        renderer.text(
            beta_x, beta_y,
            first[1] or 255, first[2] or 255, first[3] or 255,
            math.floor((first[4] or 255) * alpha + 0.5),
            "", 0, beta_text
        )
        renderer.text(
            text_x, text_y,
            first[1] or 255, first[2] or 255, first[3] or 255,
            math.floor((first[4] or 255) * alpha + 0.5),
            "", 0, output
        )
        return
    end

    if style == "Modern" then
        local lp = entity.get_local_player()
        local user = sanitize_watermark_text(db.server.user or "user") or "user"
        local build = sanitize_watermark_text(db.server.version[1] or "Beta Acces") or "Beta Acces"

        local text1 = "PRIORA.CLUB.LUA"
        local text2 = "user - " .. user .. "   [" .. build .. "]"
        local avatar_size = 32
        local text1_w, text1_h = renderer.measure_text("", text1)
        local text2_w, text2_h = renderer.measure_text("", text2)
        local text_start_offset = 39
        local block_w = text_start_offset + math.max(text1_w, text2_w)
        local block_h = math.max(avatar_size, text1_h + text2_h + 6)
        local base_x, base_y = resolve_watermark_position(self, block_w, block_h, 11, screen_y * 0.5 - 16, false)

        if lp then
            local steam = entity.get_steam64(lp)
            local avatar = steam and images.get_steam_avatar(steam) or nil
            if avatar then
                local texture = renderer.load_rgba(avatar.contents, avatar.width, avatar.height)
                renderer.texture(_custom_avatar_tex or texture, base_x, base_y, avatar_size, avatar_size, 255, 255, 255, 255 * alpha, "f")
            end
        end

        renderer.text(base_x + text_start_offset, base_y + 4, 255, 255, 255, 255 * alpha, "", 0, text1)
        renderer.text(base_x + text_start_offset, base_y + 18, 255, 255, 255, 255 * alpha, "", 0, text2)
        return
    end

    local font_flag = "c-"
    local text = db.name:upper()
    local tw, th = renderer.measure_text(font_flag, text)
    local x, y = resolve_watermark_position(self, tw, th, self.x, self.y, true)
    render.text(x, y, 255, 255, 255, 255 * alpha, font_flag, text)
end

paint.watermark.paint = function(self)
    local alpha = self.opacity or 1
    local mode = self.setting.type and self.setting.type:get() or "Text"
    if mode == "Widget" then
        render_melancholia_watermark(self, alpha)
        return
    end

    local style = self.setting.style and self.setting.style:get() or "Default"
    if style == "Alternative" then
        render_alternative_watermark(self, alpha)
    else
        self:text(0, alpha)
    end
end



-- ============================================================
-- 3D HITMARKER
-- ============================================================
local hm_bullet_impact = {}
local hm_queue = {}
kill_particle_queue = {}

callback.bullet_impact:set(function(e)
    if client.userid_to_entindex(e.userid) ~= entity.get_local_player() then return end
    table.insert(hm_bullet_impact, {e.x, e.y, e.z, globals.realtime()})
end)

callback.player_hurt:set(function(e)
    if not (menu.other.visuals.hitmarker and menu.other.visuals.hitmarker:get()) then return end
    local attacker = client.userid_to_entindex(e.attacker)
    if attacker ~= entity.get_local_player() then return end
    local victim = client.userid_to_entindex(e.userid)
    local duration = menu.other.visuals.hitmarker_duration:get()
    local vx, vy, vz = entity.get_prop(victim, "m_vecOrigin")
    if not vx then return end

    local best_dist = 100
    local bx, by, bz = vx, vy, (vz or 0) + 50
    for i = 1, #hm_bullet_impact do
        local bi = hm_bullet_impact[i]
        if bi[4] + duration >= math.floor(globals.realtime()) then
            local dx = vx - bi[1]
            local dy = vy - bi[2]
            local dz = (vz or 0) - bi[3]
            local dist = math.sqrt(dx*dx + dy*dy + dz*dz)
            if dist < best_dist then
                best_dist = dist
                bx, by, bz = bi[1], bi[2], bi[3]
            end
        end
    end
    table.insert(hm_queue, {bx, by, bz, globals.realtime()})
    hm_bullet_impact = {}
end)

callback.round_start:set(function()
    hm_bullet_impact = {}
    hm_queue = {}
    kill_particle_queue = {}
end)

local function render_hitmarker()
    if not (menu.other.visuals.hitmarker and menu.other.visuals.hitmarker:get()) then return end
    local now = globals.realtime()
    local duration = menu.other.visuals.hitmarker_duration:get()
    local size = menu.other.visuals.hitmarker_size:get()
    local cr, cg, cb, ca = menu.other.visuals.hitmarker_color:get()

    local i = 1
    while i <= #hm_queue do
        local hm = hm_queue[i]
        local age = now - hm[4]
        if age > duration then
            table.remove(hm_queue, i)
        else
            local x, y = renderer.world_to_screen(hm[1], hm[2], hm[3])
            if x and y then
                local fade = 1 - (age / duration)
                local a = math.floor(ca * fade)
                local s = size
                renderer.line(x - s*2, y - s*2, x - s, y - s, cr, cg, cb, a)
                renderer.line(x - s*2, y + s*2, x - s, y + s, cr, cg, cb, a)
                renderer.line(x + s*2, y + s*2, x + s, y + s, cr, cg, cb, a)
                renderer.line(x + s*2, y - s*2, x + s, y - s, cr, cg, cb, a)
            end
            i = i + 1
        end
    end
end

-- World-space bubbles spawned around an enemy killed by the local player.
callback.player_death:set(function(e)
    if not (menu.other.visuals.kill_particles and menu.other.visuals.kill_particles:get()) then return end
    local attacker = client.userid_to_entindex(e.attacker)
    local victim = client.userid_to_entindex(e.userid)
    local local_player = entity.get_local_player()
    if not attacker or attacker ~= local_player or not victim or victim == local_player then return end

    local vx, vy, vz = entity.get_prop(victim, "m_vecOrigin")
    if not vx then return end

    local now = globals.realtime()
    local amount = menu.other.visuals.kill_particles_amount:get()
    local duration = menu.other.visuals.kill_particles_duration:get()

    -- Save the victim's death pose. Particles are distributed over the model,
    -- instead of spawning as one cloud above the origin.
    local model_points = {}
    for hitbox = 0, 18 do
        local hx, hy, hz = entity.hitbox_position(victim, hitbox)
        if hx then
            model_points[#model_points + 1] = {hx, hy, hz}
        end
    end
    if #model_points == 0 then
        model_points[1] = {vx, vy, (vz or 0) + 42}
    end

    local lx, ly, lz = entity.get_prop(local_player, "m_vecOrigin")
    local kill_distance = 0
    if lx then
        local dx, dy, dz = vx - lx, vy - ly, (vz or 0) - (lz or 0)
        kill_distance = math.sqrt(dx * dx + dy * dy + dz * dz)
    end
    -- Start shrinking shortly after close range. Using 280 instead of 700
    -- prevents the screen-space circles from covering a distant player model.
    local distance_lod = kill_distance > 0 and math.max(0.12, math.min(1, 280 / kill_distance)) or 1
    -- Particle size is locked at kill time: full size nearby, progressively
    -- smaller at long range, without changing when the local player walks closer.
    local effect_scale = distance_lod

    -- More particles around the whole silhouette, while keeping a safe queue cap.
    amount = math.min(60, math.max(10, math.floor(amount * 1.75 * (0.45 + 0.55 * distance_lod) + 0.5)))
    local max_particles = 96
    for i = 1, amount do
        if #kill_particle_queue >= max_particles then break end
        local point = model_points[((i - 1) % #model_points) + 1]
        local angle = math.random() * math.pi * 2
        local spread = 1.5 + math.random() * 4.0
        kill_particle_queue[#kill_particle_queue + 1] = {
            x = point[1] + math.cos(angle) * spread,
            y = point[2] + math.sin(angle) * spread,
            z = point[3] + (math.random() - 0.5) * 5,
            vx = (math.random() - 0.5) * 3,
            vy = (math.random() - 0.5) * 3,
            vz = 3 + math.random() * 7,
            size = math.random(3, 6),
            scale = effect_scale,
            born = now + math.random() * 0.14,
            life = duration * (0.82 + math.random() * 0.18),
            phase = math.random() * math.pi * 2
        }
    end
end)

function render_kill_particles()
    if not (menu.other.visuals.kill_particles and menu.other.visuals.kill_particles:get()) then
        kill_particle_queue = {}
        return
    end

    local now = globals.realtime()
    local cr, cg, cb, ca = menu.other.visuals.kill_particles_color:get()
    local i = 1
    while i <= #kill_particle_queue do
        local p = kill_particle_queue[i]
        local age = now - p.born
        if age > p.life then
            table.remove(kill_particle_queue, i)
        elseif age < 0 then
            i = i + 1
        else
            local progress = age / p.life
            local drift = math.sin(age * 4 + p.phase) * 1.2
            local wx = p.x + p.vx * age + drift
            local wy = p.y + p.vy * age - drift * 0.5
            local wz = p.z + p.vz * age + 2 * math.sin(progress * math.pi)
            local sx, sy = renderer.world_to_screen(wx, wy, wz)
            if sx and sy then
                local appear = math.min(1, age / 0.12)
                local fade = 1 - math.max(0, (progress - 0.55) / 0.45)
                local alpha = math.floor(ca * appear * fade)
                local pulse = 1 + math.sin(age * 7 + p.phase) * 0.12

                -- Keep the size captured at the moment of death. This prevents
                -- particles from suddenly becoming tiny when walking toward them.
                local size_lod = p.scale or 1
                local radius = math.max(1, math.floor(p.size * pulse * size_lod + 0.5))
                local glow_large = math.max(1, math.floor(7 * size_lod + 0.5))
                local glow_medium = math.max(1, math.floor(4 * size_lod + 0.5))
                local glow_small = math.max(1, math.floor(2 * size_lod + 0.5))

                renderer.circle(sx, sy, cr, cg, cb, math.floor(alpha * 0.10), radius + glow_large, 0, 1)
                renderer.circle(sx, sy, cr, cg, cb, math.floor(alpha * 0.20), radius + glow_medium, 0, 1)
                renderer.circle(sx, sy, cr, cg, cb, math.floor(alpha * 0.42), radius + glow_small, 0, 1)
                renderer.circle(sx, sy, math.min(255, cr + 18), math.min(255, cg + 18), math.min(255, cb + 18), alpha, radius, 0, 1)
                renderer.circle(sx - radius * 0.30, sy - radius * 0.30, 255, 255, 255,
                    math.floor(alpha * 0.70), math.max(1, math.floor(radius * 0.30)), 0, 1)
            end
            i = i + 1
        end
    end
end

_G.PRIORA_MOVEMENT_DNA = {
    players = {},
    enabled = false
}

function priora_movement_dna_reset()
    _G.PRIORA_MOVEMENT_DNA.players = {}
end

function priora_movement_dna_player(player)
    local state = _G.PRIORA_MOVEMENT_DNA.players[player]
    if not state then
        state = {
            first_seen = globals.curtime(),
            last_seen = globals.curtime(),
            sample_weight = 0,
            crouch_score = 0,
            left_score = 0,
            right_score = 0,
            anchor = nil,
            away = false,
            away_time = 0,
            max_distance = 0,
            peeks = 0,
            repeeks = 0,
            wide_peeks = 0,
            short_peeks = 0,
            last_peek = 0,
            last_repeek = 0,
            return_time_total = 0,
            return_samples = 0
        }
        _G.PRIORA_MOVEMENT_DNA.players[player] = state
    end
    return state
end

function priora_movement_dna_update()
    local menu_ref = menu.other and menu.other.visuals and menu.other.visuals.movement_dna
    local enabled = menu_ref and menu_ref:get() or false
    local dna = _G.PRIORA_MOVEMENT_DNA
    if not enabled then
        if dna.enabled then priora_movement_dna_reset() end
        dna.enabled = false
        return
    end
    dna.enabled = true

    local lp = entity.get_local_player()
    if not lp or not entity.is_alive(lp) then return end
    local lx, ly = entity.get_prop(lp, "m_vecOrigin")
    local now = globals.curtime()
    local seen = {}

    for _, player in ipairs(entity.get_players(true) or {}) do
        if entity.is_alive(player) and not entity.is_dormant(player) then
            local x, y, z = entity.get_prop(player, "m_vecOrigin")
            if x then
                seen[player] = true
                local state = priora_movement_dna_player(player)
                state.last_seen = now

                local vx, vy = entity.get_prop(player, "m_vecVelocity")
                vx, vy = vx or 0, vy or 0
                local speed = math.sqrt(vx * vx + vy * vy)
                local duck = entity.get_prop(player, "m_flDuckAmount") or 0

                -- Exponential sampling keeps the prediction adaptive instead of
                -- permanently locking to the first behavior seen in the round.
                state.sample_weight = state.sample_weight * 0.985 + 1
                state.crouch_score = state.crouch_score * 0.985 + (duck > 0.58 and 1 or 0)
                state.left_score = state.left_score * 0.985
                state.right_score = state.right_score * 0.985

                if lx and speed > 18 then
                    local tx, ty = lx - x, ly - y
                    local target_len = math.sqrt(tx * tx + ty * ty)
                    if target_len > 1 then
                        tx, ty = tx / target_len, ty / target_len
                        local lateral = vx * (-ty) + vy * tx
                        if lateral > 16 then
                            state.left_score = state.left_score + 1
                        elseif lateral < -16 then
                            state.right_score = state.right_score + 1
                        end
                    end
                end

                if not state.anchor then state.anchor = {x, y, z} end
                local dx, dy = x - state.anchor[1], y - state.anchor[2]
                local distance = math.sqrt(dx * dx + dy * dy)

                if not state.away and distance > 42 then
                    state.away = true
                    state.away_time = now
                    state.max_distance = distance
                elseif state.away then
                    state.max_distance = math.max(state.max_distance, distance)
                    local elapsed = now - state.away_time
                    if distance < 18 and elapsed > 0.15 then
                        state.peeks = state.peeks + 1
                        state.return_time_total = state.return_time_total + elapsed
                        state.return_samples = state.return_samples + 1

                        if state.last_peek > 0 and now - state.last_peek < 6 then
                            state.repeeks = state.repeeks + 1
                            state.last_repeek = now
                        end
                        state.last_peek = now

                        if state.max_distance >= 72 then
                            state.wide_peeks = state.wide_peeks + 1
                        else
                            state.short_peeks = state.short_peeks + 1
                        end

                        state.anchor = {x, y, z}
                        state.away = false
                        state.away_time = 0
                        state.max_distance = 0
                    elseif elapsed > 5 then
                        -- The player rotated away instead of completing a peek;
                        -- use the new position as the next behavioral anchor.
                        state.anchor = {x, y, z}
                        state.away = false
                        state.away_time = 0
                        state.max_distance = 0
                    end
                elseif speed < 9 then
                    state.anchor[1] = state.anchor[1] + (x - state.anchor[1]) * 0.04
                    state.anchor[2] = state.anchor[2] + (y - state.anchor[2]) * 0.04
                    state.anchor[3] = z
                end
            end
        end
    end

    for player, state in pairs(dna.players) do
        if not seen[player] and now - (state.last_seen or now) > 8 then
            dna.players[player] = nil
        end
    end
end

function priora_movement_dna_tags(player)
    local state = _G.PRIORA_MOVEMENT_DNA.players[player]
    if not state or globals.curtime() - state.first_seen < 1.2 then return {} end

    local tags = {}
    if state.repeeks > 0 and globals.curtime() - state.last_repeek < 12 then
        tags[#tags + 1] = "RE-PEEK"
    end

    local side_total = state.left_score + state.right_score
    if side_total > 7 then
        if state.left_score / side_total >= 0.62 then
            tags[#tags + 1] = "LEFT BIAS"
        elseif state.right_score / side_total >= 0.62 then
            tags[#tags + 1] = "RIGHT BIAS"
        end
    end

    if state.sample_weight > 20 and state.crouch_score / state.sample_weight >= 0.27 then
        tags[#tags + 1] = "CROUCH"
    end

    if state.peeks > 0 then
        if state.wide_peeks / state.peeks >= 0.50 then
            tags[#tags + 1] = "WIDE"
        elseif state.short_peeks / state.peeks >= 0.65 then
            tags[#tags + 1] = "SHORT"
        end
    elseif state.away and state.max_distance >= 72 then
        tags[#tags + 1] = "WIDE"
    end

    return tags
end

function render_enemy_movement_dna()
    local menu_ref = menu.other and menu.other.visuals and menu.other.visuals.movement_dna
    if not menu_ref or not menu_ref:get() then return end

    for _, player in ipairs(entity.get_players(true) or {}) do
        if entity.is_alive(player) and not entity.is_dormant(player) then
            local tags = priora_movement_dna_tags(player)
            if #tags > 0 then
                local x1, y1, x2, y2, alpha = entity.get_bounding_box(player)
                if x1 and y1 and x2 and alpha and alpha > 0.02 then
                    local text = table.concat(tags, "  ")
                    renderer.text((x1 + x2) * 0.5, y1 - 11,
                        235, 42, 42, math.floor(255 * alpha), "bc", 0, text)
                end
            end
        end
    end
end

function priora_movement_dna_on_death(event)
    if not event then return end
    local player = client.userid_to_entindex(event.userid)
    if player and player > 0 then
        _G.PRIORA_MOVEMENT_DNA.players[player] = nil
    end
end

_G.PRIORA_QUICK_PEEK_MARKER = {
    origin = nil,
    was_active = false,
    alpha = 0,
    scale = 0,
    native_scanned = false,
    native_entries = {},
    native_hidden = false
}

function priora_quick_peek_is_active()
    local peek = refs.rage and refs.rage.peek and refs.rage.peek[1]
    if not peek then return false end
    local ok, active = pcall(function()
        return peek:get() and peek:get_hotkey()
    end)
    return ok and active == true
end

function priora_quick_peek_scan_native_color()
    local state = _G.PRIORA_QUICK_PEEK_MARKER
    if state.native_scanned then return end
    state.native_scanned = true
    state.native_entries = {}

    local ok, native_refs = pcall(function()
        return {ui.reference("RAGE", "Other", "Quick peek assist")}
    end)
    if not ok or type(native_refs) ~= "table" then return end

    for _, ref in ipairs(native_refs) do
        local values = {pcall(ui.get, ref)}
        if values[1] then
            if type(values[2]) == "number" and type(values[3]) == "number"
                and type(values[4]) == "number" and type(values[5]) == "number"
            then
                state.native_entries[#state.native_entries + 1] = {
                    ref = ref,
                    kind = "color",
                    value = {values[2], values[3], values[4], values[5]}
                }
            elseif type(values[2]) == "table" then
                state.native_entries[#state.native_entries + 1] = {
                    ref = ref,
                    kind = "options",
                    value = values[2]
                }
            end
        end
    end
end

function priora_quick_peek_hide_native()
    local state = _G.PRIORA_QUICK_PEEK_MARKER
    priora_quick_peek_scan_native_color()


    for _, entry in ipairs(state.native_entries or {}) do
        if entry.kind == "color" then
            if not state.native_hidden then
                local ok, r, g, b, a = pcall(ui.get, entry.ref)
                if ok then entry.value = {r, g, b, a} end
            end
            -- The native glow ignores alpha on some GameSense builds, so RGB
            -- must also be zeroed to make the stock marker completely invisible.
            pcall(ui.set, entry.ref, 0, 0, 0, 0)
        elseif entry.kind == "options" then
            if not state.native_hidden then
                local ok, current = pcall(ui.get, entry.ref)
                if ok and type(current) == "table" then entry.value = current end
            end
            local filtered = {}
            for _, option in ipairs(entry.value or {}) do
                local lower = tostring(option):lower()
                if not lower:find("visual", 1, true)
                    and not lower:find("indicator", 1, true)
                    and not lower:find("draw", 1, true)
                then
                    filtered[#filtered + 1] = option
                end
            end
            pcall(ui.set, entry.ref, filtered)
        end
    end
    state.native_hidden = true
end

function priora_quick_peek_restore_native()
    local state = _G.PRIORA_QUICK_PEEK_MARKER
    if state.native_hidden then
        for _, entry in ipairs(state.native_entries or {}) do
            if entry.kind == "color" and entry.value then
                pcall(ui.set, entry.ref, entry.value[1], entry.value[2], entry.value[3], entry.value[4])
            elseif entry.kind == "options" and entry.value then
                pcall(ui.set, entry.ref, entry.value)
            end
        end
    end
    state.native_hidden = false
end

function render_custom_quick_peek()
    local setting = menu.other and menu.other.visuals and menu.other.visuals.quick_peek_marker
    local enabled = setting and setting.val and setting.val:get() or false
    local state = _G.PRIORA_QUICK_PEEK_MARKER

    if not enabled then
        priora_quick_peek_restore_native()
        state.alpha = kb_lerp(state.alpha or 0, 0, 0.22)
        state.scale = kb_lerp(state.scale or 0, 0, 0.22)
        state.origin = nil
        state.was_active = false
        return
    end

    priora_quick_peek_hide_native()

    local lp = entity.get_local_player()
    local active = lp and entity.is_alive(lp) and priora_quick_peek_is_active() or false
    if active and not state.was_active then
        local x, y, z = entity.get_prop(lp, "m_vecOrigin")
        if x then state.origin = {x, y, z} end
    end
    state.was_active = active

    state.alpha = kb_lerp(state.alpha or 0, active and 1 or 0, 0.22)
    state.scale = kb_lerp(state.scale or 0, active and 1 or 0, 0.20)
    if state.alpha <= 0.01 or not state.origin then
        if not active and state.alpha <= 0.01 then state.origin = nil end
        return
    end

    local r, g, b, a = setting.color:get()
    local radius = (setting.radius and setting.radius:get() or 24) * (0.72 + state.scale * 0.28)
    local alpha = math.floor((a or 155) * state.alpha)
    local fill_alpha = math.floor(alpha * 0.52)
    local outline_alpha = math.floor(math.min(255, alpha * 1.35))
    local ox, oy, oz = state.origin[1], state.origin[2], state.origin[3] + 2.5
    local cx, cy = renderer.world_to_screen(ox, oy, oz)
    if not cx or not cy then return end

    local segments = 52
    for i = 0, segments - 1 do
        local angle1 = (i / segments) * math.pi * 2
        local angle2 = ((i + 1) / segments) * math.pi * 2
        local wx1, wy1 = ox + math.cos(angle1) * radius, oy + math.sin(angle1) * radius
        local wx2, wy2 = ox + math.cos(angle2) * radius, oy + math.sin(angle2) * radius
        local x1, y1 = renderer.world_to_screen(wx1, wy1, oz)
        local x2, y2 = renderer.world_to_screen(wx2, wy2, oz)
        if x1 and y1 and x2 and y2 then
            renderer.triangle(cx, cy, x1, y1, x2, y2, r, g, b, fill_alpha)
            renderer.line(x1, y1, x2, y2, r, g, b, outline_alpha)
        end
    end
end

function render_custom_scope()
    local scope = menu.other.visuals.custom_scope
    local enabled = scope and scope.val and scope.val:get() or false
    if not enabled then
        refs.misc.scope_overlay:override()
        scope_alpha = animate.lerp(scope_alpha or 0, 0, 4)
        return
    end

    local me = entity.get_local_player()
    if not me or not entity.is_alive(me) then return end

    local weapon = entity.get_player_weapon(me)
    if weapon == nil then return end

    -- Same override order and value as Emberlash.
    refs.misc.scope_overlay:override(false)

    local scope_level = entity.get_prop(weapon, "m_zoomLevel")
    local scoped = entity.get_prop(me, "m_bIsScoped") == 1
    local resume_zoom = entity.get_prop(me, "m_bResumeZoom") == 1
    local active = scope_level ~= nil and scope_level > 0 and scoped and not resume_zoom

    scope_alpha = animate.lerp(scope_alpha or 0, active and 255 or 0, 4)
    local alpha = math.floor(scope_alpha + 0.5)
    if alpha <= 0 then return end

    local x, y = client.screen_size()
    x, y = x / 2, y / 2

    local r, g, b, color_alpha = scope.color:get()
    alpha = math.floor(alpha * ((color_alpha or 255) / 255))
    local gap = scope.gap:get()
    local length = scope.size:get()
    local inverted = scope.invert:get()

    if not scope.exclude:get("Left") then
        renderer.gradient(x - gap, y, -length * (alpha / 255), 1,
            r, g, b, inverted and 0 or alpha, r, g, b, inverted and alpha or 0, true)
    end
    if not scope.exclude:get("Right") then
        renderer.gradient(x + gap, y, length * (alpha / 255), 1,
            r, g, b, inverted and 0 or alpha, r, g, b, inverted and alpha or 0, true)
    end
    if not scope.exclude:get("Top") then
        renderer.gradient(x, y - gap, 1, -length * (alpha / 255),
            r, g, b, inverted and 0 or alpha, r, g, b, inverted and alpha or 0, false)
    end
    if not scope.exclude:get("Bottom") then
        renderer.gradient(x, y + gap, 1, length * (alpha / 255),
            r, g, b, inverted and 0 or alpha, r, g, b, inverted and alpha or 0, false)
    end
end
-- ============================================================

local function render_hud()
    local function draw_pill(x, y, w, h, r, g, b, a)
        local radius = math.floor(h / 2)
        renderer.rectangle(x + radius, y, w - radius * 2, h, r, g, b, a)
        renderer.circle(x + radius, y + radius, r, g, b, a, radius, 180, 0.25)
        renderer.circle(x + w - radius, y + radius, r, g, b, a, radius, 0, 0.25)
    end
    -- config notifications storage
    config_notify = config_notify or {}
    for _, item in pairs(paint) do
        if type(item) == "table" and item.update and item.paint then
            local ok, show = pcall(item.update, item)
            if ok and show then
                item.alpha = item.alpha or 1
                item:paint()
            end
        end
    end

    if menu.ragebot and menu.ragebot.predict_ind and menu.ragebot.predict_ind:get() and menu.ragebot.predict:get() then
        local r, g, b, a = (menu.ragebot and menu.ragebot.predict_color and menu.ragebot.predict_color:get() or {255,255,255,255})
        renderer.indicator(r, g, b, a, "PREDICT")
    end
    if menu.ragebot and menu.ragebot.hitchance_indicator and menu.ragebot.hitchance_indicator:get() and menu.ragebot.hitchance_override_key:get() then
        renderer.indicator(255, 255, 255, 255, "HC OVR")
    end
    if priora_force_shot_active() then
        local fr, fg, fb, fa = 159, 166, 205, 255
        if menu.home and menu.home.colors and menu.home.colors.first then
            fr, fg, fb, fa = menu.home.colors.first:get()
        end
        renderer.indicator(fr, fg, fb, fa or 255, "FORCE SHOT")
    end

    -- Bullet tracers
    if menu.other.visuals.tracer and menu.other.visuals.tracer:get() then
        local tr, tg, tb, ta = menu.other.visuals.tracer_color:get()
        for tick, data in pairs(tracer_queue) do
            if globals.curtime() <= data[7] then
                local x1, y1 = renderer.world_to_screen(data[1], data[2], data[3])
                local x2, y2 = renderer.world_to_screen(data[4], data[5], data[6])
                if x1 and x2 and y1 and y2 then
                    local age = 1 - math.clamp((globals.curtime() - (data[7] - 1.5)) / 1.5, 0, 1)
                    renderer.line(x1, y1, x2, y2, tr, tg, tb, math.floor(ta * age))
                end
            else
                tracer_queue[tick] = nil
            end
        end
    end

    render_hitmarker()
    render_kill_particles()

    if aimbot_logs_notify_enabled() then
        render_log_notifications(aimbot_logs, "Minimal")
    end

    if config_notify and #config_notify > 0 then
        local screen_x, screen_y = client.screen_size()
        local now = globals.realtime()
        local i = 1
        while i <= #config_notify do
            local note = config_notify[i]
            local age = now - note.time
            -- instant appear
            if not note.alpha then note.alpha = 255 end
            -- fade out after 0.7s over 0.3s
            if age > 0.7 then
                note.alpha = note.alpha - globals.frametime() * 255 / 0.3
                if note.alpha < 0 then note.alpha = 0 end
            end

            if note.alpha > 2 then
                local text = tostring(note.text or "")
                local tw, th = renderer.measure_text("b", text)
                local pad = 12
                local w = tw + pad * 2
                local h = 22
                local x = screen_x / 2 - w / 2
                local y = screen_y * 0.45 - (i - 1) * (h + 4)
                local a = math.floor(note.alpha)
                local ga = math.floor(a * 0.15)
                render.rect(x - 4, y - 4, w + 8, h + 8, {20, 20, 20, ga}, 6)
                render.rect(x - 2, y - 2, w + 4, h + 4, {20, 20, 20, ga * 2}, 5)
                render.rect(x, y, w, h, {28, 28, 28, a}, 4)
                renderer.text(screen_x / 2, y + (h - th) / 2, 235, 235, 235, a, "bc", 0, text)
            end

            if note.alpha <= 2 then
                table.remove(config_notify, i)
            else
                i = i + 1
            end
        end
    end

end

local config = {
    schema = 2,
    update = {
        work = function(self)
            local info = menu.configs.list()
            local names = self.names or {}

            if info == nil then
                return nil
            end

            local selected = names[info + 1]
            if not selected or selected == "-" then
                return nil
            end

            if menu.configs.name.set then
                menu.configs.name:set(selected)
            elseif menu.configs.name.set_text then
                menu.configs.name:set_text(selected)
            end

            return selected
        end,
        run = function(self)
            self.updating = true
            local names = {}
            local display_names = {}
            local configs = data.configs or {}

            local has_configs = next(configs) ~= nil

            if has_configs then
                for k, v in pairs(configs) do
                    table.insert(names, k)
                end
                table.sort(names, function(a, b)
                    return tostring(a):lower() < tostring(b):lower()
                end)
                self.names = names
                for i = 1, #names do
                    local name = tostring(names[i])
                    if name:lower() == DEFAULT_CFG_NAME then
                        display_names[i] = "\aFF3333FF" .. name .. "\aFFFFFFFF"
                    else
                        display_names[i] = name
                    end
                end
            else
                self.names = {}
                display_names = {}
                if menu.configs.name.set then
                    menu.configs.name:set("")
                elseif menu.configs.name.set_text then
                    menu.configs.name:set_text("")
                end
            end

            menu.configs.list:update(has_configs and display_names or {"-"})

            if has_configs then
                self:work()
            end
            self.updating = false
        end
    }
}

function config:clone_value(value)
    if type(value) ~= "table" then
        return value
    end

    local copy = {}
    for k, v in pairs(value) do
        copy[k] = self:clone_value(v)
    end
    return copy
end

function config:prune_payload(payload, schema)
    if type(payload) ~= "table" or type(schema) ~= "table" then
        return nil
    end

    local out = {}
    for k, v in pairs(payload) do
        if schema[k] ~= nil then
            if type(v) == "table" and type(schema[k]) == "table" then
                out[k] = self:prune_payload(v, schema[k])
            elseif type(v) == "number" or type(v) == "string" or type(v) == "boolean" then
                out[k] = v
            end
        end
    end
    return out
end

function config:merge_payload(schema, payload)
    if type(schema) ~= "table" then
        return schema
    end
    if type(payload) ~= "table" then
        return self:clone_value(schema)
    end

    local out = {}
    for k, v in pairs(schema) do
        if type(v) == "table" then
            out[k] = self:merge_payload(v, payload[k])
        else
            local pv = payload[k]
            if type(pv) == type(v) and pv ~= nil then
                out[k] = pv
            else
                out[k] = v
            end
        end
    end
    return out
end

function config:element_get(element)
    if type(element) ~= "table" or type(element.get) ~= "function" then
        return nil, false
    end
    local ok, value = pcall(element.get, element)
    if not ok then
        return nil, false
    end
    return self:clone_value(value), true
end

function config:element_set(element, value)
    if type(element) == "table" and type(element.set) == "function" then
        local ok = pcall(element.set, element, value)
        if ok then
            return true
        end

        if type(value) == "table" and #value > 0 and #value <= 4 then
            local ok_unpack = pcall(function()
                element:set(unpack(value))
            end)
            if ok_unpack then
                return true
            end
        end

        return false
    end
    if type(element) == "table" and type(element.set_text) == "function" then
        return pcall(element.set_text, element, tostring(value or ""))
    end
    return false
end

function config:collect_antiaim()
    local out = {settings = {}, builder = {}}
    if not (menu and menu.antiaim) then
        return out
    end

    for key, element in pairs(menu.antiaim) do
        if key ~= "builder" then
            if type(element) == "table" and type(element.get) == "function" and type(element.set) == "function" then
                local value, ok = self:element_get(element)
                if ok then
                    out.settings[key] = value
                end
            end
        end
    end

    for i, row in ipairs(menu.antiaim.builder or {}) do
        out.builder[i] = {}
        for key, element in pairs(row) do
            if type(element) == "table" and type(element.get) == "function" and type(element.set) == "function" then
                local value, ok = self:element_get(element)
                if ok then
                    out.builder[i][key] = value
                end
            end
        end
    end

    return out
end

function config:apply_antiaim(snapshot)
    if type(snapshot) ~= "table" or not (menu and menu.antiaim) then
        return
    end

    if type(snapshot.settings) == "table" then
        for key, value in pairs(snapshot.settings) do
            self:element_set(menu.antiaim[key], value)
        end
    end

    if type(snapshot.builder) == "table" and menu.antiaim.builder then
        for i, row in pairs(snapshot.builder) do
            local current = menu.antiaim.builder[i]
            if type(current) == "table" and type(row) == "table" then
                for key, value in pairs(row) do
                    self:element_set(current[key], value)
                end
            end
        end
    end
end

function config:migrate_pack(data_pack)
    if type(data_pack) ~= "table" then
        return nil
    end

    local migrated = {
        schema = tonumber(data_pack.schema) or 1,
        menu = data_pack.menu,
        positions = data_pack.positions,
        aa = data_pack.aa
    }

    if migrated.schema < 2 then
        migrated.schema = 2
        if migrated.aa == nil and type(data_pack.antiaim) == "table" then
            migrated.aa = data_pack.antiaim
        end
    end

    return migrated
end

do
    local config_targets = {menu.home, menu.other}

    if menu.ragebot then
        table.insert(config_targets, 2, menu.ragebot)
    end

    if antiaim_enabled and menu.antiaim then
        table.insert(config_targets, menu.antiaim)
    end

    config.last = pui.setup(config_targets)
end

function config:export(msg)
    local data_pack = {
        schema = self.schema,
        menu = self.last:save(),
        positions = draggable:export(),
        aa = self:collect_antiaim()
    }

    if not json or not json.stringify then
        console_print("Config export failed: json library not found.")
        return ""
    end

    local encrypted = base64.encode(json.stringify(data_pack))

    if msg then
        console_print("Config successfully exported!")
    end

    return encrypted
end

function config:import(encrypted, message)
    if not json or not json.parse then
        console_print("Config import failed: json library not found.")
        return false
    end

    local encoded = tostring(encrypted or ""):gsub("%s+", "")
    local decoded = base64.decode(encoded)
    if type(decoded) ~= "string" or decoded == "" then
        console_print("Config data invalid, try other!")
        return false
    end

    local success, parsed_pack = pcall(json.parse, decoded)
    if not success or type(parsed_pack) ~= "table" then
        console_print("Config data invalid, try other!")
        return false
    end

    local data_pack = self:migrate_pack(parsed_pack)
    if not data_pack then
        console_print("Config data invalid, try other!")
        return false
    end

    local menu_payload = data_pack.menu
    if type(menu_payload) ~= "table" and type(parsed_pack) == "table" then
        menu_payload = parsed_pack
    end
    if type(menu_payload) ~= "table" then
        console_print("Config data invalid, try other!")
        return false
    end

    if menu_payload then
        local ok = pcall(function()
            self.last:load(menu_payload)
        end)
        if not ok then
            local schema = self.last:save()
            local merged = self:merge_payload(schema, menu_payload)
            local ok_merged = merged and pcall(function()
                self.last:load(merged)
            end) or false
            if not ok_merged then
                local pruned = self:prune_payload(menu_payload, schema)
                local ok_pruned = pruned and pcall(function()
                    self.last:load(pruned)
                end) or false
                if not ok_pruned then
                    console_print("Config import failed: menu payload broken.")
                    return false
                end
            end
        end
    end
    if data_pack and data_pack.positions then
        draggable:import(data_pack.positions)
    end
    if data_pack and data_pack.aa then
        self:apply_antiaim(data_pack.aa)
    end

    client.delay_call(0, function()
        pcall(function()
            self.last:load(menu_payload)
        end)
        if data_pack and data_pack.aa then
            pcall(function()
                self:apply_antiaim(data_pack.aa)
            end)
        end
    end)

    if message then
        console_print("Config successfully imported!")
    end
    return true
end

function config:delete()
    local name = tostring(menu.configs.name() or "")

    if name:match("%w") == nil then
        self.update:work()
        name = tostring(menu.configs.name() or "")

        if name:match("%w") == nil then
            console_print("Please, select config for delete!")
            return false
        end
    end

    if name:lower() == DEFAULT_CFG_NAME then
        console_print("Config " .. name .. " is protected!")
        return false
    end

    local configs = data.configs or {}

    if configs[name] then
        configs[name] = nil
        data.configs = configs

        database.write(kate, data)
        console_print("Config "..name.." succsesfully deleted!")
        if not self.update_pending then
            self.update_pending = true
            client.delay_call(0, function()
                self.update_pending = false
                self.update:run()
            end)
        end
        return true
    else
        console_print("Config "..name.." not found!")
        return false
    end
end

function config:load()
    local name = tostring(menu.configs.name() or "")

    if name:match("%w") == nil then
        console_print("Please, select config for load!")
        return false
    end

    local configs = data.configs or {}
    local packed = configs[name]
    if not packed then
        console_print("Config "..name.." not found!")
        return false
    end

    local loaded = self:import(packed, false)
    if loaded then
        console_print("Config "..name.." succsesfully loaded!")
    else
        console_print("Config "..name.." load failed!")
    end
    return loaded
end

function config:save()
    local name = tostring(menu.configs.name() or "")

    if name:match("%w") == nil then
        console_print("Please, type other name for config")
        return false
    end

    if name:lower() == DEFAULT_CFG_NAME then
        console_print("Config " .. name .. " is protected!")
        return false
    end

    local exported = self:export()
    if exported == "" then
        console_print("Config save failed: export error.")
        return false
    end

    local configs = data.configs or {}
    configs[name] = exported

    data.configs = configs
    database.write(kate, data)
    console_print("Config "..name.." succsesfully saved!")
    return true
end

function config:press(func, ...)
    local success, result = pcall(self[func], self, ...)

    if not success then
        console_print("broken data value, [debug: " ..result.."]")
        return false
    end

    if not self.update_pending then
        self.update_pending = true
        client.delay_call(0, function()
            self.update_pending = false
            self.update:run()
        end)
    end

    return result ~= false
end

menu.configs.list:set_callback(function()
    if config.update.updating then
        return
    end
    config.update:work()
end)

menu.configs.export:set_callback(function()
    local crypted = config:export(true)
    if crypted ~= "" then
        clipboard.set(crypted)
        client.color_log(59, 208, 182, "[prioraclub] Config exported to clipboard.")
        table.insert(config_notify, {text = "Config exported to clipboard", time = globals.realtime(), beta = 0, add_y = 0})
    end
end)

menu.configs.import:set_callback(function()
    if config:press("import", clipboard.get(), true) then
        client.color_log(59, 208, 182, "[prioraclub] Config imported.")
        table.insert(config_notify, {text = "Config imported", time = globals.realtime(), beta = 0, add_y = 0})
    else
        client.color_log(200, 80, 80, "[prioraclub] Config import failed.")
        table.insert(config_notify, {text = "Config import failed", time = globals.realtime(), beta = 0, add_y = 0})
    end
end)

menu.configs.load:set_callback(function()
    if config:press("load") then
        client.color_log(59, 208, 182, "[prioraclub] Config loaded.")
    else
        client.color_log(200, 80, 80, "[prioraclub] Config load failed.")
        table.insert(config_notify, {text = "Config load failed", time = globals.realtime(), beta = 0, add_y = 0})
    end
end)

menu.configs.save:set_callback(function()
    if config:press("save") then
        client.color_log(59, 208, 182, "[prioraclub] Config saved.")
    else
        client.color_log(200, 80, 80, "[prioraclub] Config save failed.")
        table.insert(config_notify, {text = "Config save failed", time = globals.realtime(), beta = 0, add_y = 0})
    end
end)

menu.configs.delete:set_callback(function()
    if config:press("delete") then
        client.color_log(200, 80, 80, "[prioraclub] Config deleted.")
        table.insert(config_notify, {text = "Config deleted", time = globals.realtime(), beta = 0, add_y = 0})
    else
        client.color_log(200, 80, 80, "[prioraclub] Config delete failed.")
        table.insert(config_notify, {text = "Config delete failed", time = globals.realtime(), beta = 0, add_y = 0})
    end
end)

-- delay init to ensure UI is fully loaded
client.delay_call(0.1, function()
    config.update:run()

if menu.home.other.discord_btn then
    menu.home.other.discord_btn:set_callback(function()
        local invite = "https://discord.gg/8z32339y94"
        local ok, result = pcall(function()
            return panorama.open("CSGOHud").SteamOverlayAPI.OpenExternalBrowserURL(invite)
        end)
        if not ok or result == false then
            client.color_log(230, 80, 80, "[prioraclub] Discord link open failed: " .. tostring(result))
        end
        clipboard.set(invite)
        client.color_log(59, 208, 182, "[prioraclub] " .. invite)
        table.insert(config_notify, {text = "discord.gg/8z32339y94 - link copied!", time = globals.realtime()})
    end)
end
    -- restore positions after load
    if data and data.positions then
        draggable:import(data.positions)
    end
    -- hide cloud again after config load

end)



-- Load preset from cloud

-- Upload preset to cloud

-- Delete preset from cloud

-- sync list selection to name textbox
-- ============================================================




-- Death trashtalk
local death_phrases = {
    ")))",
    "game frozen now?",
    "stop hunting me",
    "i was just lighting a cigarette",
    "dog suka",
    "skeet makes me sad",
    "lag? or just bad?",
    "nice resolver bro",
    "my grandma plays better",
    "delete ur paste",
    "PrioraClub > ur cheat",
    "ez pz lemon squeezy",
    "u got lucky",
    "skill issue",
    "touch grass",
    "uninstall csgo",
    "nice wallhack bro",
    "reported",
    "how much did that cost",
    "ur aim is like ur dad - missing",
    "i was afk",
}

local death_trash_last = 0

local function on_death_trashtalk(e)
    if not (menu.other.misc.trashtalk and menu.other.misc.trashtalk.val and menu.other.misc.trashtalk.val:get()) then return end
    if not menu.other.misc.trashtalk.mode:get("On death") then return end
    local victim = client.userid_to_entindex(e.userid)
    if victim ~= entity.get_local_player() then return end
    local now = globals.curtime()
    if now - death_trash_last < 3 then return end
    death_trash_last = now
    local phrase = death_phrases[math.random(1, #death_phrases)]
    client.delay_call(0.5, function()
        client.exec("say " .. phrase)
    end)
end

menu.other.misc.trashtalk.val:set_event("player_death", guarded_event(on_death_trashtalk))

callback.paint:set(function()
    helper.render()
    viewmodel_paint()
    render_custom_quick_peek()
    render_custom_scope()
    render_enemy_movement_dna()
    render_hud()
end)

local function block_mouse_input()
    if pui.menu_open or draggable:is_dragging() or is_menu_interaction_active() then
        return true
    end
end

local menu_bind_lock = {active = false}
local function restore_mouse_binds()
    pcall(client.exec, "bind mouse1 +attack; bind mouse2 +attack2")
    menu_bind_lock.active = false
    if draggable and draggable.input_locked then
        draggable:unlock_input()
    end
end

callback.paint_ui:set(function()
    local scope = menu.other.visuals.custom_scope
    if scope and scope.val and scope.val:get() then
        -- Emberlash toggles the native reference from paint_ui before drawing.
        refs.misc.scope_overlay:override(true)
    end

    if not pui.menu_open then
        if menu_bind_lock.active then
            restore_mouse_binds()
        end
        return
    end

    if not menu_bind_lock.active then
        client.exec("bind mouse1 \"\"; bind mouse2 \"\"")
        menu_bind_lock.active = true
    end
end)

client.delay_call(0, function()
    client.set_event_callback("mouse_input", block_mouse_input)
end)

_G.PRIORACLUB_UNLOAD = function()
    -- save draggable positions before unload
    pcall(function()
        if data then
            data.positions = draggable:export()
            database.write(kate, data)
        end
    end)
    _G.PRIORACLUB_ENABLED = false
    restore_mouse_binds()
    if extra and extra.ragebot_prioraclub and extra.ragebot_prioraclub.on_shutdown then
        pcall(function()
            extra.ragebot_prioraclub:on_shutdown()
        end)
    end
    if extra and extra.hideshots_fix and extra.hideshots_fix.apply then
        pcall(function()
            extra.hideshots_fix:apply(false)
        end)
    end
    if hitchance_ref ~= nil then
        pcall(function()
            ui.set_visible(hitchance_ref, true)
        end)
    end
    if extra and extra.aspect_ratio and extra.aspect_ratio.apply then
        pcall(function()
            extra.aspect_ratio:apply(1)
        end)
    end
    if extra and extra.thirdperson and extra.thirdperson.reset then
        pcall(function()
            extra.thirdperson:reset()
        end)
    end
    if refs and refs.misc and refs.misc.scope_overlay then
        refs.misc.scope_overlay:override()
    end
    if extra and extra.clantag then
        pcall(function()
            client.set_clan_tag()
            if refs and refs.misc and refs.misc.clantag then
                refs.misc.clantag:set_enabled(true)
                refs.misc.clantag:override()
            end
        end)
    end
    local events_to_unhook = {
        "aim_fire",
        "aim_hit",
        "aim_miss",
        "override_view",
        "paint",
        "paint_ui",
        "predict_command",
        "setup_command",
        "run_command",
        "net_update_end",
        "round_start",
        "player_connect_full",
        "player_death",
        "key_down",
        "player_hurt",
        "bullet_impact",
        "shutdown"
    }

    for i = 1, #events_to_unhook do
        local name = events_to_unhook[i]
        local handler = rawget(callback, name)
        if handler and handler.unhook then
            pcall(handler.unhook, handler)
        end
    end

    pcall(client.unset_event_callback, "mouse_input", block_mouse_input)
end

-- Trash Talk System Integration
local phrases = {
    "1",
    "Ну привет пидар",
    "эммм ну ты бот",
    "пв)",
    "хор",
    "ну что тут говорить",
    "ХАХАХАХАХХАХАХАХАХАХ",
    "куда ты так летишь бот",
    "ватафак",
    "ано",
    "what(что) are you(ты) doing(делаешь) dog(собака)??",
    "что",
    "крутая игра",
    "эмммм.... привет",
    "Диссоциативное расстройство",
    "адские пытки",
    "детские тр��вмы",
    "LEGENDS NEVER DIE",
    "ебать я тя сфоткал в хед бомжа ебаного",
    "слᴇдовᴀтᴇль по дᴇлᴀм нᴇсовᴇᴘᴇшᴇнно ��ᴇтних",
    "ʏ кого ᴇсть нᴀстᴖойки нᴀ ᴀɪᴍ ᴛᴏᴏʟs скиньтᴇ в лс пожᴀлʏйстᴀ",
    "устрашающая игра",
    "host_timescale 0.1",
    "slowmo retard",
    "вот это вантап Oo",
    "школьный повор педофил (◣◢)",
    "u sell that hs???",
    "refund your spirtware nn $",
    "rifk7 bastard",
    "я ᴇбᴀᴧ ᴛʙᴏю ʍᴀᴛь [◣◢]",
    "спи нахуй пидо��аска)",
    "zukrass$$$",
    "phantom yaw boosted",
    "outlaw boost",
    "(◣◢)",
    "AWpKINGNeededSmoke $ ",
    "крутой кастом резик скачал на скит",
    "лабубушечка",
    "demon and angel ",
    "desyncdemon ◣◢",
    "пту",
    "дискотека",
    "demon inside me is the sk33thook",
    "rich school boyZ",
    "до конца скидок осталось всег�� пару ч��сов",
    "следователь по делам несоверешнно летних",
    "скачать аватарку умный человек в очках",
    "мусульманки приватное",
    "пророк мухаммад саллаллаху алейхи вассалам",
    "у кого есть настройки на aim tools скиньте в лс пожалуйста",
    "крч добавьте картинки сме��ные в менюшку",
    "behehe mode:",
    "как дела?",
    "слив ангелвингс",
    "как пофиксить hardware mismatch",
    "стильный ник - сильная игра",
    "сер��ей",
    "MAXSENSE[BETA] RELEASED",
    "♚ ＴＯＲＥＴＴＯＧＡ��Ｇ ��",
    "vk/avtopodborkazakhstan",
    "хахах просто легкий пидорас",
    "электрик пидарас",
    "хуем па ребрам тебе"
}

local trash_talk_enabled = true
local last_trash_time = 0
local trash_delay = 2.0

local function get_random_phrase()
    return phrases[math.random(1, #phrases)]
end

local function can_send_trash()
    if not trash_talk_enabled then
        return false
    end
    
    local current_time = globals.curtime()
    if current_time - last_trash_time < trash_delay then
        return false
    end
    
    return true
end

local function send_trash_message(message)
    if can_send_trash() and message and message ~= "" then
        client.execute("say " .. message)
        last_trash_time = globals.curtime()
    end
end

local function on_player_death(event)
    local attacker = event.userid
    local victim = event.userid_attacker
    
    if attacker == victim then
        return
    end
    
    local local_player = ent.get_local_player()
    if not local_player then
        return
    end
    
    local local_userid = ent.get_prop(local_player, "m_iUserID") or -1
    
    if attacker == local_userid then
        local victim_name = ent.get_prop(victim, "m_iName") or "someone"
        local message = get_random_phrase()
        if message ~= "" then
            send_trash_message(message)
        end
    end
end

local function on_key_down(event)
    if event.key == 84 then -- T key for manual trash talk
        local message = get_random_phrase()
        send_trash_message(message)
    end
end

-- Register event callbacks
callback.player_death:set(on_player_death)
callback.key_down:set(on_key_down)

-- Cleanup function
local function cleanup_trash_talk()
    if callback.player_death then
        callback.player_death:unset(on_player_death)
    end
    if callback.key_down then
        callback.key_down:unset(on_key_down)
    end
end

-- Register cleanup
if callback.shutdown then
    callback.shutdown:set(restore_mouse_binds)
    callback.shutdown:set(function()
        if extra.ragebot_prioraclub then
            extra.ragebot_prioraclub:on_shutdown()
        end
        cleanup_trash_talk()
    end)
end
