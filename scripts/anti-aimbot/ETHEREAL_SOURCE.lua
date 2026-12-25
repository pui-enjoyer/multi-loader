--@privs->130

if not LPH_OBFUSCATED then -- Если не в лоадере лоадим
	function LPH_NO_VIRTUALIZE(...) -- Без обфки
		return ...
	end

	function LPH_JIT(...) -- Оптимизация1
		return ...
	end

	function LPH_JIT_MAX(...) -- Оптимизация(еще сильнее)
		return ...
	end

	function LPH_ENCSTR(...)
		return ...
	end

	function LPH_ENCNUM(...)
		return ...
	end

	function LPH_CRASH(...)
		return ...
	end
end

local js = panorama.open()
local vector = require("vector")
local pui = require("gamesense/pui")
local clipboard = require("gamesense/clipboard")
local ent = require("gamesense/entity")
local aa_funcs = require("gamesense/antiaim_funcs")
local images = require('gamesense/images')
local trace = require('gamesense/trace')
local base64 = require('gamesense/base64')
local ffi = require("ffi")

local refs = {}

local var_8_77 = {
  87,101,108,99,111,109,101,
  32,                         
  98,97,99,107,               
  44,32,                      
  104,97,107,107,97,105
}

local function var_0_19(arg_3_0, arg_3_1)
  local tmp_s = {}
  for i = 1, #var_8_77 do
    tmp_s[#tmp_s + 1] = string.char(var_8_77[i])
  end
  local assembled = table.concat(tmp_s, "")
  local out_var = assembled
  print(out_var)
end

var_0_19()


LPH_NO_VIRTUALIZE(function()
    refs = {
        aa = {
            enabled = pui.reference("AA", "anti-aimbot angles", "Enabled"),
            angles = {
                pitch = {pui.reference("AA", "anti-aimbot angles", "Pitch")},
                yaw_base = {pui.reference("AA", "anti-aimbot angles", "Yaw base")},
                yaw = {pui.reference("AA", "anti-aimbot angles", "Yaw")},
                yaw_jitter = {pui.reference("AA", "anti-aimbot angles", "Yaw Jitter")},
                body_yaw = {pui.reference("AA", "anti-aimbot angles", "Body yaw")},
                body_free = {pui.reference("AA", "anti-aimbot angles", "Freestanding body yaw")},

                edge = pui.reference("AA", "anti-aimbot angles", "Edge yaw"),
                freestand = pui.reference("AA", "anti-aimbot angles", "Freestanding"),
                roll = {pui.reference("AA", "anti-aimbot angles", "Roll")},
            }, 

            fl = {
                enable = {pui.reference("AA", "fake lag", "enabled")}, -- @render.fakelags
                amount = {pui.reference("AA", "fake lag", "amount")},
                variance = {pui.reference("AA", "fake lag", "variance")},
                limit = {pui.reference("AA", "fake lag", "limit")},
            },

            other = {
                slow = {pui.reference("AA", "other", "Slow motion")},
                legs = {pui.reference("AA", "other", "Leg movement")},
                osaa = {pui.reference("AA", "other", "On shot anti-aim")},
                peek = {pui.reference("AA", "other", "Fake peek")},
            }
        },
        rage = {
            weapon = pui.reference("RAGE", "Weapon type", "Weapon type"),
            enabled = pui.reference('RAGE', 'aimbot', 'Enabled'),
            dotap = {
                val = {pui.reference("RAGE", "aimbot", "Double tap")},
                lag = {pui.reference("RAGE", "Aimbot", "Double tap fake lag limit")}
            },
            damage = {
                val = {pui.reference('RAGE', 'aimbot', 'Minimum damage')},
                ovr = {pui.reference('RAGE', 'aimbot', 'Minimum damage override')},
            },

            hc = {pui.reference("RAGE", "Aimbot", "Minimum hit chance")},
            log_misses = pui.reference("RAGE", "Other", "Log misses due to spread"),
            duck = {pui.reference("RAGE", "other", "Duck peek assist")},
            peek = {pui.reference("RAGE", "other", "Quick peek assist")},
            pbaim = {pui.reference('RAGE', 'aimbot', 'Prefer body aim')},
            baim = {pui.reference('RAGE', 'aimbot', 'Force body aim')},
            safe = {pui.reference('RAGE', 'aimbot', 'Force safe point')},
        }, -- @flag ref
        vis = {
            name = {pui.reference('visuals', 'Player ESP', 'Name')},
        },
        misc = {
            fov = pui.reference('misc', 'miscellaneous', 'Override FOV'),
            fovscope = pui.reference('misc', 'miscellaneous', 'Override zoom FOV'),
            clantag = pui.reference("MISC", "Miscellaneous", "Clan tag spammer"),
            log_damage = pui.reference("MISC", "Miscellaneous", "Log damage dealt"),
            ping_spike = pui.reference("MISC", "Miscellaneous", "Ping spike"),
            thirdperson = pui.reference("Visuals", "Effects", "Force third person (alive)"),
            settings = {
                maxshift = pui.reference("MISC", "Settings", "sv_maxusrcmdprocessticks2")
            }
        }
    }

    -- Переменные от луа (кастомки)
    client.open_link = panorama.open().SteamOverlayAPI.OpenExternalBrowserURL

    math.random_string = function(...)
        local args = {...}
        if #args == 1 and type(args[1]) == "table" then
            args = args[1]
        end
        return args[math.random(1, #args)]
    end

    math.interpolate = function(enda, start, multiple)
        return enda + (start - enda) * multiple
    end

    math.clamp = function(value, min, max)
        return math.max(min, math.min(max, value))
    end

    math.yaw = function(yaw)
        yaw = yaw % 360 
        yaw = (yaw + 360) % 360
        if (yaw > 180)  then
            yaw = yaw - 360
        end
        return yaw
    end

    math.pitch = function(val)
        return math.clamp(val, -89, 89)
    end

    math.lerp = function(end_val, start_val, multiple)
        local delta_time = globals.frametime() or 0.015
        local mult = math.clamp(delta_time * multiple, 0, 1)
        local value = end_val + (start_val - end_val) * mult
        
        if math.abs(end_val - start_val) < 0.01 then
            value = start_val
        end
        
        return value
    end

    math.sign = function(x)
        return x > 0 and 1 or x < 0 and -1 or 0
    end

    math.addp = function(number, inc, max)
        local final = number + inc
        
        if final > max then
            final = 1
        end
        
        return final
    end

    math.hovered = function(x, y, w, h)
        local mouseX, mouseY = ui.mouse_position()
        return mouseX >= x and mouseX <= x + w and mouseY >= y and mouseY <= y + h
    end

    math.bindtype = function(type)
        local binds = {
            [0] = "Always on",
            [1] = "On hotkey",
            [2] = "Toggle",
            [3] = "Off hotkey"
        }

        return binds[type]
    end

    math.calendar = {
        hours = function() local hours, minutes = client.system_time() return hours end,
        minutes = function() local hours, minutes = client.system_time() return minutes end,
    }

    table.insertAll = function(parent, tableS)
        for _, element in ipairs(tableS) do
            table.insert(parent, element)
        end
    end

    table.contains = function(tbl, value)
        for _, v in ipairs(tbl) do
            if v == value then
                return true
            end
        end
        return false
    end

    entity.weapon = function(ent)
        local weapon = entity.get_player_weapon(ent)
        local name = entity.get_classname(weapon)

        return {
            weapon = weapon,
            name = name or "not weapon"
        }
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

    entity.get_hp = function(ent)
        if not ent then 
            return 0 
        end

        return entity.get_prop(ent, "m_iHealth")
    end

    entity.distance = function(ent, toent)
        if (ent == nil or toent == nil) then return 0 end

        local origin = {
            vector(entity.get_origin(ent)), 
            vector(entity.get_origin(toent))
        }

        return origin[2]:dist2d(origin[1])
    end
end)()

-- Утилки (Бинды... Эвенты, Таймер, Анимации, Цвет) лолл этого ни в одной луа нет , xdd
local int = math.floor -- ало дада джвав
local event_registry = {}

function event(event_name, callback, data)
    local callback_func

    if type(data) == 'function' then
        callback_func = data
    elseif type(data) == 'table' then
        callback_func = function(...)
            local args = {...}
            for _, expression in ipairs(data) do
                if type(expression) == 'function' then
                    expression(unpack(args))
                end
            end
        end
    end

    return {
        hook = function(self)
            local reg = event_registry[callback]
            if not reg then
                event_registry[callback] = {
                    event_name = event_name,
                    callback_func = callback_func,
                    hooked = true
                }
                client.set_event_callback(event_name, callback_func)
            elseif not reg.hooked then
                reg.hooked = true
                client.set_event_callback(event_name, callback_func)
            end
            return self
        end,

        unhook = function(self, func)
            local reg = event_registry[callback]
            if reg and reg.hooked then
                if (func) then func() end
                client.unset_event_callback(event_name, reg.callback_func)
                reg.hooked = false
            end
            return self
        end,

        set = function(self, element, func)
            element:set_callback(function(parent)
                if parent.value then
                    self:hook()
                else
                    self:unhook()
                    if (func) then func() end
                end
            end)
            return self
        end
    }
end

local timers = {}

local timerutil = {
    new = function()
        local timer = {
            lastMS = globals.curtime(),
            
            reset = function(self)
                self.lastMS = globals.curtime()
            end,
            
            passed = function(self, timeMs)
                return (globals.curtime() - self.lastMS) * 1000 > timeMs
            end,
            
            get = function(self)
                return (globals.curtime() - self.lastMS) * 1000
            end,
            
            set = function(self, timeMs)
                self.lastMS = globals.curtime() - (timeMs / 1000)
            end
        }
        
        -- Аддаем таймерр
        table.insert(timers, timer)
        
        return timer
    end,
    
    resets = function()
        for _, timer in ipairs(timers) do
            timer:reset()
        end
    end
}

local Easing = {
    LINEAR = function(x) return x end,
    BOTH_SINE = function(x) return -(math.cos(math.pi * x) - 1) / 2 end,
    BOTH_CIRC = function(x) return x < 0.5 and (1 - math.sqrt(1 - math.pow(2 * x, 2))) / 2 or (math.sqrt(1 - math.pow(-2 * x + 2, 2)) + 1) / 2 end,
    BOTH_CUBIC = function(x) return x < 0.5 and 4 * x * x * x or 1 - math.pow(-2 * x + 2, 3) / 2 end,
    EASE_IN_OUT_QUART = function(x) return x < 0.5 and 8 * x * x * x * x or 1 - math.pow(-2 * x + 2, 4) / 2 end,
    EASE_OUT_BACK = function(x) return 1 + 2.70158 * math.pow(x - 1, 3) + 1.70158 * math.pow(x - 1, 2) end,
    SUPER_EASE_OUT_BACK = function(x) return 1 + 3.70158 * math.pow(x - 1, 3) + 2.70158 * math.pow(x - 1, 2) end,
    EASE_OUT_CIRC = function(x) return math.sqrt(1 - math.pow(x - 1, 2)) end,
    SMOOTH_STEP = function(x) return -2 * math.pow(x, 3) + (3 * math.pow(x, 2)) end
}

local animate = {
    new = function()
        local timer = timerutil.new()
        return {
            speed = 200, size = 1,
            forward = false,
            easing = Easing.LINEAR,
            timer = timer,
            
            setSpeed = function(self, speed)
                self.speed = speed
                return self
            end,
            
            setSize = function(self, size)
                self.size = size
                return self
            end,
            
            setEasing = function(self, easing)
                self.easing = easing
                return self
            end,
            
            setForward = function(self, forward)
                if self.forward ~= forward then
                    self.forward = forward
                    local currentTime = self.timer:get()
                    self.timer:set((self.size - math.min(self.size, currentTime)) * 1000)
                end
                return self
            end,
            
            finish = function(self)
                self.timer:set(self.speed)
                return self
            end,
            
            finished = function(self, forward)
                if forward == nil then
                    return self.timer:passed(self.speed) and self.forward
                else
                    return self.timer:passed(self.speed) and (forward and self.forward or not self.forward)
                end
            end,
            
            get = function(self)
                if self.forward then
                    if self.timer:passed(self.speed) then
                        return self.size
                    end
                    local progress = self.timer:get() / self.speed
                    return self.easing(progress) * self.size
                else
                    if self.timer:passed(self.speed) then
                        return 0.0
                    end
                    local progress = self.timer:get() / self.speed
                    return (1 - self.easing(progress)) * self.size
                end
            end,
            
            getBool = function(self)
                return self:get() > 0.05
            end,
            
            getM = function(self)
                return math.max(0, math.min(self:get(), self.size))
            end,
            
            reversed = function(self)
                return 1 - self:get()
            end,
            
            reset = function(self)
                self.timer:reset()
            end
        }
    end
}

local infanimation = {
    new = function()
        local animation = animate.new():setSize(0):setSpeed(0):setForward(false):setEasing(Easing.LINEAR)
        local output = 0
        local endpoint = 0
        local easing = Easing.LINEAR

        return {
            animate = function(self, destination, ms)
                ms = math.max(1, ms)
                output = endpoint - animation:get()
                endpoint = destination
                
                if output ~= (endpoint - destination) then
                    animation = animate.new():setSize(endpoint - output):setSpeed(ms):setForward(false):setEasing(easing)
                end
                
                return self
            end,

            finished = function(self)
                return output == endpoint or animation:finished() or animation:finished(false)
            end,

            get = function(self)
                return endpoint - animation:get()
            end,

            setEasing = function(self, easing_func)
                easing = easing_func
                animation:setEasing(easing_func)
                return self
            end
        }
    end
}

-- Для кейбиндов (25.09.25)
local Bind = {
    new = function(name)
        return {
            name = name, 
            conditions = {},
            number_func = nil,
            value = false, color = nil,
            anim = animate.new():setSpeed(300):setEasing(Easing.BOTH_CUBIC),
            animsec = animate.new():setSpeed(450):setEasing(Easing.BOTH_CUBIC),
            
            short = function(self)
                local name = self.name
                
                if name:find(" ") then
                    local words = {}

                    for word in name:gmatch("%S+") do
                        table.insert(words, word:sub(1, 1))
                    end

                    return table.concat(words)
                end

                if #name < 5 then
                    return name
                end
                
                local uppers = {}
                for i = 1, #name do
                    local char = name:sub(i, i)
                    if char:match("%u") or char:match("[А-Я]") then
                        table.insert(uppers, char)
                    end
                end
                
                if #uppers >= 2 then
                    return table.concat(uppers)
                end
                
                -- Делим
                local half = math.floor(#name / 2)
                
                -- Соеденяем
                local first_char = name:sub(1, half):sub(1, 1)
                local second_char = name:sub(half + 1):sub(1, 1)
                
                return first_char .. second_char
            end,

            ref = function(self, ...) 
                self.conditions = {...} 
                return self 
            end,
            
            value = function(self, val) 
                if type(val) == "function" then
                    self.number_func = val
                else
                    self.number = val 
                end
                return self 
            end,
            
            update = function(self)
                self.value = false
                
                for _, condition in ipairs(self.conditions) do
                    if type(condition) == "function" then
                        if condition() then
                            self.value = true
                            break
                        end
                    else
                        local element, need_hotkey = condition[1], condition[2]
                        
                        if element then
                            if need_hotkey then
                                if element:get() and element:get_hotkey() then
                                    self.value = true
                                    break
                                end
                            else
                                if element:get() then
                                    self.value = true
                                    break
                                end
                            end
                        end
                    end
                end
                
                if self.number_func then
                    self.number = self.number_func()
                end
                
                self.anim:setForward(self.value)
                self.animsec:setForward(self.anim:finished())
                return self
            end
        }
    end
}

local color = { }

local color_mt = {
    __index = {
        getR = function(self) return self.r end,
        getG = function(self) return self.g end,
        getB = function(self) return self.b end,
        getA = function(self) return self.a end,
        
        super = function(self)
            return self.r, self.g, self.b, self.a
        end,

        rgb = function(self)
            return {self.r, self.g, self.b, self.a}
        end,
        
        hex = function(self)
            return string.format("%02x%02x%02x%02x", self.r, self.g, self.b, self.a)
        end,
        
        alphen = function(self, value)
            return color.new(self.r, self.g, self.b, (self.a * value))
        end,
        
        alpha = function(self, alpha)
            if type(alpha) == "number" and alpha <= 1 then
                return color.new(self.r, self.g, self.b, (alpha * 255))
            else
                return color.new(self.r, self.g, self.b, alpha)
            end
        end,
        
        brighter = function(self, FACTOR)
            return color.new(math.min(255, self.r + FACTOR), math.min(255, self.g + FACTOR), math.min(255, self.b + FACTOR), self.a)
        end,
        
        darker = function(self, FACTOR)
            return color.new(math.max(0, self.r - FACTOR), math.max(0, self.g - FACTOR), math.max(0, self.b - FACTOR), self.a)
        end,

        pref = function(self)
            return "\a" .. self:hex()
        end,
        
        move = function(self, color2, amount)
            amount = math.clamp(amount, 0, 1)
            return color.new(
                math.interpolate(self.r, color2.r, amount), math.interpolate(self.g, color2.g, amount),
                math.interpolate(self.b, color2.b, amount), math.interpolate(self.a, color2.a, amount))
        end,

        set = function(self, r, g, b, a) -- themes
            self.r = r; self.g = g; self.b = b; self.a = a
        end
    }
}

function color.new(r, g, b, a)
    a = a or 255
    local obj = {
        r = math.clamp(r, 0, 255),
        g = math.clamp(g, 0, 255),
        b = math.clamp(b, 0, 255),
        a = math.clamp(a, 0, 255)
    }
    setmetatable(obj, color_mt)
    return obj
end

-- Цвета
color.gray = color.new(103, 107, 110)
color.white = color.new(255, 255, 255)
color.black = color.new(0, 0, 0)
color.red = color.new(255, 0, 0)
color.green = color.new(0, 255, 0)

color.accent = color.new(127, 145, 222)
color.accent2 = color.new(94, 103, 219)
color.accent3 = color.new(94, 103, 219)
color.accent4 = color.new(127, 145, 222)

color.back = color.new(11, 13, 17)

local font = {
    new = function()
        local obj = {
            font = "",
            textF = "",
            width = 0,
            colors = {},
            for_console = false
        }
        
        setmetatable(obj, {
            __index = {
                get = function(self, font_type)
                    local fonts = {
                        [1] = "",
                        [2] = "b",
                        [3] = "-"
                    }

                    self.font = fonts[font_type]
                    return self
                end,
                
                flags = function(self, flags)
                    self.font = self.font .. flags
                    return self
                end,
                
                text = function(self, text)
                    self.textF = text or ""
                    self.width = renderer.measure_text(self.font, self.textF)
                    return self
                end,
                
                add = function(self, number)
                    self.width = self.width + (number or 0)
                    return self
                end,

                colored = function(self, ...)
                    if not self.textF or #self.textF == 0 then
                        return self
                    end
                    
                    local colors = {...}
                    if #colors == 0 then return self end
                    if #colors == 1 then table.insert(colors, colors[1]) end
                    
                    local colored_text = ""
                    local text_length = #self.textF
                    self.colors = {}
                    
                    for i = 1, text_length do
                        local char = self.textF:sub(i, i)
                        local amount = (i - 1) / (text_length - 1)
                        if text_length == 1 then amount = 0.5 end
                        
                        local segment = amount * (#colors - 1)
                        local color_index = math.floor(segment) + 1
                        local local_amount = segment - math.floor(segment)
                        
                        local color1 = colors[color_index]
                        local color2 = colors[math.min(color_index + 1, #colors)]
                        
                        local interp_color = color1:move(color2, local_amount)
                        local hex_color = interp_color:hex()
                        
                        self.colors[i] = interp_color
                        
                        colored_text = colored_text .. "\a" .. hex_color .. char
                    end
                    
                    self.textF = colored_text
                    return self
                end,

                console = function(self)
                    self.for_console = true
                    return self
                end,

                render = function(self, x, y, color)
                    if self.for_console and #self.colors > 0 then
                        local clean_text = self.textF:gsub("\a........", "")
                        
                        for i = 1, #clean_text do
                            local char = clean_text:sub(i, i)
                            local char_color = self.colors[i]
                            
                            if char_color then
                                local r, g, b = char_color:super()
                                client.color_log(r, g, b, char .. "\0")
                            end
                        end
                        self.for_console = false
                    else
                        local r, g, b, a = color.r, color.g, color.b, color.a
                        renderer.text(x, y, r, g, b, a, self.font, nil, self.textF)
                    end
                    return self
                end
            }
        })
        
        return obj
    end,

    render = function(x, y, color, object) 
        local r, g, b, a = color.r, color.g, color.b, color.a
        renderer.text(x, y, r, g, b, a, object.font, nil, object.textF)
    end
}

-- Датабаза
local dbname = "ethereal->data"
local data = database.read(dbname)

if not data then 
    data = {
        configs = {},
        laung = "ru", -- @flag:launguage
        load = 1,
        kills = 0,
    }

    database.write(dbname, data)
end

-- Заполнение даты
if not data.load then 
    data.load = 0
end

data.load = data.load + 1

if not data.laung then 
    data.laung = "ru"
end

if not data.kills then 
    data.kills = 0
end

data.kills = data.kills + 1

defer(function()
    database.write(dbname, data)
end)

local menu = {}

local themes = {
    ["Красный - Red"] = {
        color.new(247, 69, 0),
        color.new(85, 1, 25),
        color.new(85, 0, 54),
        color.new(247, 69, 0)
    },
    ["Ночной - Nightly"] = {
        color.new(79, 81, 98),
        color.new(59, 62, 79),
        color.new(59, 62, 79),
        color.new(79, 81, 98)
    },
    ["Синий - Client"] = {
        color.new(127, 145, 222),
        color.new(94, 103, 219),
        color.new(94, 103, 219),
        color.new(127, 145, 222)
    },
    ["Фиолетовый - Purple"] = {
        color.new(170, 130, 255),
        color.new(110, 70, 180),
        color.new(80, 40, 150),
        color.new(170, 130, 255)
    },
    ["Карамельный - Caramel"] = {
        color.new(191, 175, 208),
        color.new(210, 146, 64),
        color.new(191, 175, 208),
        color.new(201, 24, 100)
    },
    ["Изумрудный - Emerald"] = {
        color.new(80, 200, 170),
        color.new(30, 130, 110),
        color.new(0, 100, 80),
        color.new(80, 200, 170)
    },
    ["Песочный - Sandy"] = {
        color.new(210, 190, 150),
        color.new(180, 160, 120),
        color.new(80, 60, 20),
        color.new(210, 190, 150)
    },
    ["Радужный - Rainbow"] = {
        color.new(255, 0, 0),
        color.new(0, 255, 0),
        color.new(0, 0, 255),
        color.new(255, 255, 0)
    }
}

-- Утилкка интерполяции
math.interpolate_color = function(color1, color2, amount)
    amount = math.clamp(amount, 0, 1)
    return color.new( math.interpolate(color1.r, color2.r, amount), math.interpolate(color1.g, color2.g, amount), math.interpolate(color1.b, color2.b, amount), math.interpolate(color1.a, color2.a, amount) )
end

local info = {
    -- Инфа про юзера
    name = _USER_NAME or "lordbrixton",
    game = js.MyPersonaAPI.GetName(),
    load = data.load,
    role = "user",

    -- Кондиции (литвина)
    states = {"global", "standing", "walking", "moving", "crouching", "crouching-moving", "air", "air-crouch", "hideshots"},

    me = nil, target = nil,
    alive = false,

    scoped = nil,
    velocity = 0,
    charged = false,

    in_game = false,
    cmd = nil
}

-- Небольшая отсылка)
if (info.name == "lordbrixton") then 
    info.game = "ебырь релоада"
end

info.debug = info.role == "admin"

-- Ставим чтобы было видно 
refs.misc.settings.maxshift:set_visible(info.debug)

-- Тиковая функция и приколюхи
local tickfunc = event("setup_command", "tick", {function(cmd)
    if (globals.tickcount() % 2 == 0) then 
        return 
    end

    info.me = entity.get_local_player()
    info.alive = info.me ~= nil and entity.is_alive(info.me)
    info.target = client.current_threat()
    info.scoped = entity.get_prop(info.me, "m_bIsScoped") == 1
    info.game = js.MyPersonaAPI.GetName()
    info.in_game = true

    if (info.alive) then 
        local velocity = entity.get_prop(info.me, "m_vecVelocity")
    
        info.velocity = velocity and vector(velocity):length2d() or 0
        info.forwardmove = cmd.forwardmove
        info.sidemove = cmd.sidemove

        local tick = entity.get_prop(info.me, 'm_nTickBase')
        local latency = client.latency()
        local shift = math.floor(tick - globals.tickcount() - 3 - toticks(latency) * .5 + .5 * (latency * 10))
    
        local wanted = -14 + (refs.rage.dotap.lag[1]:get() - 1) + 3
    
        info.charged = shift <= wanted
    end
end}).hook()

-- Макросы
pui.macros.a1 = "\a7e90dbFF" -- Первый акцент
pui.macros.a2 = "\a5e67dbFF" -- Второй акцент
pui.macros.s = "\a404242FF•  \r" -- Поднастройка
pui.macros.gray = "\a444444FF"

-- Геттер группы
local function group(number)
    if number == 1 then 
        return pui.group("AA", "anti-aimbot angles")
    elseif number == 2 then 
        return pui.group("AA", "Fake lag")
    else
        return pui.group("AA", "Other")
    end
end

-- Слова для языков
local lwords = {
    ["ru"] = { -- @flag:lang'
        ["menu.lang"] = "Язык",
        ["menu.tab"] = "Вкладка",
        ["menu.cat"] = "Категория",
        ["menu.tabaa"] = {"Настройки", "Бинды"},
        ["menu.tabs"] = {"Главная", "Сражение", "Визуалы", "Остальное"},
        ["menu.cataa"] = {"Классические", "Дефенсививы"},
        ["menu.combats"] = {"Утилки", "Анти-Аимы"},
        ["menu.themes"] = "Темы",
        ["menu.firstclr"] = "Первый цвет",
        ["menu.twoclr"] = "Второй цвет",
        ["menu.threeclr"] = "Третий цвет",
        ["menu.fourclr"] = "Четвертый цвет",
        ["menu.speedgradient"] = "Скорость градиента",
        ["menu.hello"] = "Приветствуем",
        ["menu.ingame"] = "В игры вы",
        ["menu.loadcount"] = "Кол-во запусков",
        ["menu.kills"] = "Вы сделали убийств",
        ["menu.cfg.load"] = "Загрузить",
        ["menu.cfg.save"] = "Сохранить",
        ["menu.cfg.export"] = "Экспортировать",
        ["menu.cfg.import"] = "Импортировать",
        ["menu.cfg.delete"] = "Удалить",
        ["menu.rage.recharge"] = "Речардж фикс",
        ["menu.rage.autozeus"] = "Авто-зевс",
        ["menu.rage.predict"] = "Предикт (выкл. интерполяции)",
        ["menu.rage.extrapolate"] = "Увеличивать экстраполяцию",
        ["menu.rage.extandlag"] = "Расширенные фейк-лаги",
        ["menu.rage.aipeek"] = "Автo-Пик",
        ["menu.rage.aipeek.tp"] = "Телепортировать",
        ["menu.rage.aipeek.hide"] = "Не показывать бинд",
        ["menu.rage.aipeek.dynamic"] = "Динамическая позиция",
        ["menu.rage.aipeek.paint"] = "Линии",
        ["menu.rage.aipeek.paint.1"] = "Дамаг к линии",
        ["menu.rage.grenade"] = "Предсказывать гранаты",
        ["menu.rage.grenade1"] = "Брать смок при молике",
        ["menu.rage.grenade2"] = "Кидать смок",
        ["menu.rage.grenade3"] = "Помощник",
        ["menu.aa.edgeyaw"] = "Эдж яв",
        ["menu.aa.freestand"] = "Фристенд",
        ["menu.aa.static"] = "Статический",
        ["menu.aa.manuals"] = "Мануалы",
        ["menu.aa.left"] = "Левый",
        ["menu.aa.right"] = "Правый",
        ["menu.aa.leftright"] = "Левый/правый угол",
        ["menu.aa.label1"] = "Ротация yaw",
        ["menu.aa.label2"] = "Тело",
        ["menu.aa.label3"] = "Настройки",
        ["menu.aa.def.sens"] = "Чувствительность",
        ["menu.aa.def.work"] = "Работать при...",
        ["menu.aa.def.work.1"] = "Всегда",
        ["menu.aa.def.work.2"] = "Мануале",
        ["menu.aa.def.work.3"] = "Бинд",
        ["menu.aa.def.label"] = "Ротация \f<a1>x - y",
        ["menu.vis.interface"] = "Интерфейс",
        ["menu.vis.des"] = "Дизайн",
        ["menu.vis.des.glow"] = "Прозрачность/сила свечения",
        ["menu.vis.des.el1"] = "Обводка",
        ["menu.vis.des.el2"] = "Размытие",
        ["menu.vis.des.el3"] = "Свечение",
        ["menu.vis.elm.water"] = "Ватермарка",
        ["menu.vis.elm.island"] = "Островок",
        ["menu.vis.elm.notify"] = "Уведомления",
        ["menu.vis.elm.binds"] = "Хоткеи",
        ["menu.vis.elm.spectators"] = "Спектаторы",
        ["menu.vis.elm.dmg"] = "Дамаг индикатор",
        ["menu.vis.elm.cross"] = "Индикатор",
        ["menu.vis.elm.cross.1"] = "Сокращать бинды индикатора",
        ["menu.vis.elm.cross.2"] = "Показывать версию к индикатору",
        ["menu.vis.elm.cross.3"] = "Переливание индикатора",
        ["menu.vis.elm.arrows"] = "Стрелки мануала",
        ["menu.vis.wat.1"] = "Имя",
        ["menu.vis.wat.2"] = "Пинг",
        ["menu.vis.wat.3"] = "Время",
        ["menu.vis.wat.4"] = "Кадр/с",
        ["menu.vis.logging"] = "Логирование",
        ["menu.vis.logging.1"] = "Уведомление",
        ["menu.vis.logging.2"] = "Консоль",
        ["menu.vis.animzoom"] = "Анимация прицеливания",
        ["menu.vis.animleg"] = "Анимация ног",
        ["menu.vis.animleg.1"] = "Джерк",
        ["menu.vis.animleg.2"] = "Кенгуру",
        ["menu.vis.animleg.3"] = "Статические в воздухе",
        ["menu.vis.menuopen"] = "Заход в меню",
        ["menu.vis.menuopen.1"] = "Затемнение",
        ["menu.vis.esp"] = "Расширенное ЕСП",
        ["menu.vis.animpos"] = "Анимация позиции",
        ["menu.vis.visualworld"] = "Визуализация мира",
        ["menu.vis.visualfl"] = "Визуализация фейклагов",
        ["menu.vis.visualfl.1"] = "Анимация",
        ["menu.vis.visualfl.2"] = "Скрывать",
        ["menu.vis.freecamera"] = "Свободная камера",
        ["menu.misc.sayanswer"] = "Отвечать на \f<a1>вопрос\r что за \f<a1>луа",
        ["menu.misc.clantag"] = "Клантег",
        ["menu.misc.clantag.1"] = "Анимация",
        ["menu.misc.clantag.2"] = "Простой",
        ["menu.misc.tt"] = "Трештолк",
        ["menu.misc.tt.1"] = "Килл",
        ["menu.misc.tt.2"] = "При смерти",
        ["menu.misc.autor8"] = "Авто !r8",
        ["menu.misc.buybot"] = "Авто закупка",
        ["menu.misc.opt"] = "Оптимизация",
        ["menu.dev"] = "Здесь функции для \f<a1>разработчиков"
    },
    ["en"] = {
        ["menu.lang"] = "Launguage",
        ["menu.tab"] = "Tab",
        ["menu.cat"] = "Category",
        ["menu.tabaa"] = {"Settings", "Binds"},
        ["menu.tabs"] = {"Home", "Combat", "Visuals", "Other"},
        ["menu.cataa"] = {"Classic", "Defensive"},
        ["menu.combats"] = {"Utils", "Anti-Aim"},
        ["menu.themes"] = "Themes",
        ["menu.firstclr"] = "First color",
        ["menu.twoclr"] = "Second color",
        ["menu.threeclr"] = "Three color",
        ["menu.fourclr"] = "Four color",
        ["menu.speedgradient"] = "Speed gradient",
        ["menu.hello"] = "Good day of time, mr. cracker aka",
        ["menu.ingame"] = "In game you",
        ["menu.loadcount"] = "This load",
        ["menu.kills"] = "You have kills",
        ["menu.cfg.load"] = "Load",
        ["menu.cfg.save"] = "Save",
        ["menu.cfg.export"] = "Export to clipboard",
        ["menu.cfg.import"] = "Import in clipboard",
        ["menu.cfg.delete"] = "Delete",
        ["menu.rage.recharge"] = "Recharge fix",
        ["menu.rage.autozeus"] = "Auto-zeus",
        ["menu.rage.predict"] = "Predict (off interpolate)",
        ["menu.rage.extrapolate"] = "Increase extrapolate",
        ["menu.rage.extandlag"] = "Extend fake-lag",
        ["menu.rage.aipeek"] = "Peek Assist",
        ["menu.rage.aipeek.tp"] = "Teleporting",
        ["menu.rage.aipeek.paint"] = "Line",
        ["menu.rage.aipeek.paint.1"] = "Damage of line",
        ["menu.rage.aipeek.dynamic"] = "Dynamic position",
        ["menu.rage.aipeek.hide"] = "Hide bind",
        ["menu.rage.grenade"] = "Grenade utils",
        ["menu.rage.grenade1"] = "Take smoke on molotov",
        ["menu.rage.grenade2"] = "Auto-throw",
        ["menu.rage.grenade3"] = "Helper",
        ["menu.aa.edgeyaw"] = "Edge yaw",
        ["menu.aa.freestand"] = "Freestand",
        ["menu.aa.static"] = "Static",
        ["menu.aa.manuals"] = "Manuals",
        ["menu.aa.left"] = "Left",
        ["menu.aa.right"] = "Right",
        ["menu.aa.leftright"] = "Left/Right degree",
        ["menu.aa.label1"] = "Degree \f<a1>x",
        ["menu.aa.label2"] = "Body",
        ["menu.aa.label3"] = "Settings",
        ["menu.aa.def.sens"] = "Sensitivity",
        ["menu.aa.def.work"] = "Work on...",
        ["menu.aa.def.work.1"] = "Always",
        ["menu.aa.def.work.2"] = "Manual",
        ["menu.aa.def.work.3"] = "Bind",
        ["menu.aa.def.label"] = "Rotation \f<a1>x - y",
        ["menu.vis.interface"] = "Interface",
        ["menu.vis.des"] = "Design",
        ["menu.vis.des.glow"] = "Alpha/power glow",
        ["menu.vis.des.el1"] = "Outline",
        ["menu.vis.des.el2"] = "Blur",
        ["menu.vis.des.el3"] = "Glow",
        ["menu.vis.elm.water"] = "Watermark",
        ["menu.vis.elm.island"] = "Dynamic island",
        ["menu.vis.elm.notify"] = "Alerts",
        ["menu.vis.elm.binds"] = "Binds",
        ["menu.vis.elm.spectators"] = "Spectators",
        ["menu.vis.elm.dmg"] = "Damage indicator",
        ["menu.vis.elm.cross"] = "Text indicator",
        ["menu.vis.elm.cross.1"] = "Shorten name indicator",
        ["menu.vis.elm.cross.2"] = "Show version in indicator",
        ["menu.vis.elm.cross.3"] = "Gradient indicator",
        ["menu.vis.elm.arrows"] = "Arrows manual",
        ["menu.vis.wat.1"] = "Name",
        ["menu.vis.wat.2"] = "Ping",
        ["menu.vis.wat.3"] = "Time",
        ["menu.vis.wat.4"] = "Fps",
        ["menu.vis.logging"] = "Logging",
        ["menu.vis.logging.1"] = "Alert",
        ["menu.vis.logging.2"] = "Console",
        ["menu.vis.animzoom"] = "Animated zoom",
        ["menu.vis.animleg"] = "Animation legs",
        ["menu.vis.animleg.1"] = "Jitter",
        ["menu.vis.animleg.2"] = "Kangaroo",
        ["menu.vis.animleg.3"] = "Static in air",
        ["menu.vis.menuopen"] = "Opening menu",
        ["menu.vis.menuopen.1"] = "Background",
        ["menu.vis.esp"] = "Extend ESP",
        ["menu.vis.animpos"] = "Animated position",
        ["menu.vis.visualworld"] = "Visualize world",
        ["menu.vis.visualfl"] = "Visualize fake-lag",
        ["menu.vis.visualfl.1"] = "Animated",
        ["menu.vis.visualfl.2"] = "Hidden",
        ["menu.vis.freecamera"] = "Free camera",
        ["menu.misc.sayanswer"] = "Answer the \f<a1>question\r what is \f<a1>lua",
        ["menu.misc.clantag"] = "Clantag",
        ["menu.misc.clantag.1"] = "Animated",
        ["menu.misc.clantag.2"] = "Solid",
        ["menu.misc.tt"] = "Trashtalk",
        ["menu.misc.tt.1"] = "Kill",
        ["menu.misc.tt.2"] = "On death",
        ["menu.misc.autor8"] = "Auto !r8",
        ["menu.misc.buybot"] = "Buy Bot",
        ["menu.misc.opt"] = "Optimization",
        ["menu.dev"] = "Possible features \f<a1>developers\r here."
    }
}

-- Геттер слова от языка
local function lang(word)
    return data.laung and lwords[data.laung][word] or "? - " ..word
end

client.ru = function()
    return data.laung == "ru"
end

math.day = function()
    local days = client.ru() and {"Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"} or 
        {"Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"}

    local unix = client.unix_time()
    local from = math.floor(unix / 86400)
    local edx = ((4 + from) % 7)

    return days[edx]
end

local alert = {}

local gui = {
    space = function(group)
        return group:label("\n")
    end,

    hidden = function(parent, callback, hide)
        parent = (parent.__type == "pui::element") and {parent} or parent
        
        local elements, enable = callback(parent[1])
        
        for key, element in pairs(elements) do
            if element.depend then
                element:depend(hide)
            end
        end

        parent[1]:depend(hide)
        
        elements.value = parent[1]
        elements.state = enable
        
        return elements
    end,

    load = function(self)
        
        -- Таблица тем
        local theme = {}

        for name, _ in pairs(themes) do
            table.insert(theme, name)
        end

        -- Табы
        local tabs = lang("menu.tabs")
        local combats = lang("menu.combats")
        local aatabs = lang("menu.tabaa")
        local cataa = lang("menu.cataa")

        -- Меню
        menu = {
            self.space(group(1)),

            title = group(1):label("\b7e90db\bffffff[E T H E R E A L]"),
            tab = group(1):combobox("\ntab", tabs),
            
            self.space(group(1)),
            self.space(group(2)),

            home = {
                themes = {
                    title = group(2):label(lang("menu.themes")), -- @flag:lang
                    mode = group(2):combobox("\nmode", theme),

                    self.space(group(2)),

                    first = group(2):label(lang("menu.firstclr"), {127, 145, 222}),
                    second = group(2):label(lang("menu.twoclr"), {94, 103, 219}),
                    three = group(2):label(lang("menu.threeclr"), {94, 103, 219}),
                    four = group(2):label(lang("menu.fourclr"), {127, 145, 222}),

                    self.space(group(2)),

                    speed = group(2):slider(lang("menu.speedgradient"), 1, 10, 5) -- get_circle
                },

                other = {
                    -- Делаем в конце nil, false, чтобы при лоаде конфига язык не менялся

                    launguage = self.hidden(group(3):combobox(lang("menu.lang"), {"Русский", "English"}, nil, false), function(val)
                        return {
                            info = group(3):label("Для смены языка перезапустите \f<a1>скрипт"):depend({val, function() 
                                return val.value ~= (client.ru() and "Русский" or "English")
                            end}),
                            info1 = group(3):label("For change launguage reload \f<a1>script"):depend({val, function() 
                                return val.value ~= (client.ru() and "Русский" or "English")
                            end}),

                            reload = info.debug and group(3):button("\f<a1>", function() 
                                client.reload_active_scripts()
                            end):depend({val, function() 
                                return val.value ~= (client.ru() and "Русский" or "English")
                            end}) or nil
                        }
                    end),

                    self.space(group(3)),

                    name = group(3):label(lang("menu.hello")..", \f<a1>" .. info.name),
                    game = group(3):label(lang("menu.ingame")..": \f<a1>" .. info.game),
                    load = group(3):label(lang("menu.loadcount")..": \f<a1>" .. data.load),
                    kills = group(3):label(lang("menu.kills")..": \f<a1>" .. data.kills),

                    self.space(group(3))
                },

                config = {
                    load = group(1):button("\f<a1>"..lang("menu.cfg.load")),
                    list = group(1):listbox("Configs", {}),
                    name = group(1):textbox("нейм1337конфига"),

                    save = group(1):button(lang("menu.cfg.save")),
                    export = group(1):button(lang("menu.cfg.export")),
                    import = group(1):button(lang("menu.cfg.import")),
                    delete = group(1):button(color.red:darker(66):pref() .. lang("menu.cfg.delete")),
                }
            },

            combat = { 
                tab = group(2):combobox(lang("menu.tab"), combats),

                utils = { -- @flag 11
                    recharge = group(1):checkbox(lang("menu.rage.recharge")), 
                    
                    autotaser = group(1):checkbox(lang("menu.rage.autozeus")),
                    
                    predict = group(1):checkbox(lang("menu.rage.predict")),

                    extrapolate = group(1):checkbox(lang("menu.rage.extrapolate"), 0x0), -- Бинд

                    self.space(group(2)),

                    extandlag = self.hidden(group(2):checkbox(lang("menu.rage.extandlag")), function(val)
                        return {
                            slider = group(2):slider("\nexploitlag", 16, 32, 18, true, "t"):depend({val, true}),
                        }
                    end),

                    aipeek = self.hidden(group(2):checkbox(lang("menu.rage.aipeek"), 0x0), function(val) -- autopeek
                        return {
                            hide = group(2):checkbox("\f<s>"..lang("menu.rage.aipeek.hide")):depend({val, true}),
                            dynamic = group(2):checkbox("\f<s>"..lang("menu.rage.aipeek.dynamic")):depend({val, true}),
                            teleport = group(2):checkbox("\f<s>"..lang("menu.rage.aipeek.tp")):depend({val, true}),
                            paint = group(2):checkbox("\f<s>"..lang("menu.rage.aipeek.paint")):depend({val, true}),
                            paintdmg = group(2):checkbox("\f<s>"..lang("menu.rage.aipeek.paint.1")):depend({val, true})
                        }
                    end),

                    nospread = self.hidden(group(3):checkbox("Компенсировать разброс"), function(val)
                        return {
                            --info = group(3):label("\f<s>"..color.new(110,110,110):pref().."Работает только на SSG-08"):depend({val, true})
                        }
                    end),

                    grenadehelper = self.hidden(group(3):checkbox(lang("menu.rage.grenade")), function(val)
                        local smoking = group(3):checkbox(lang("menu.rage.grenade1")):depend({val, true}) -- Мог бы поднастройки через self.hidden но так то похуй вообще

                        return {
                            smoking = smoking,
                            autosmoke = group(3):checkbox("\f<s>"..lang("menu.rage.grenade2")):depend({val, true}, {smoking, true}),

                            helper = group(3):checkbox(lang("menu.rage.grenade3")):depend({val, true})
                        }
                    end),
                },

                aa = {
                    tab = group(1):combobox(lang("menu.cat").."\ntabaa", cataa),
                    base = group(3):combobox(client.ru() and "Ротация" or "Rotation", {"At targets", "Local view"}),
                    state = group(1):combobox("\ncondition", info.states),

                    tab2 = group(2):combobox("\ntabbindaa", aatabs),
                    self.space(group(1)),

                    settings = {
                        self.space(group(2)),

                        values = group(2):multiselect("\naasettings", {"Safe head", "Anti-backstab"}),

                        self.space(group(2)),

                        exploit = info.debug and self.hidden(group(2):checkbox("[debug] Расширенный угол°"), function(val)
                            return {
                                degree = group(2):slider("\ndegree-expl0it", -45, 45, -20, true, "°x"):depend({val, true})
                            }
                        end) or nil
                    },

                    binds = { -- @flag 7
                        self.space(group(2)),

                        edge = group(2):checkbox(lang("menu.aa.edgeyaw"), 0x0),
                        free = self.hidden(group(2):checkbox(lang("menu.aa.freestand"), 0x0), function(val)
                            return {
                                static = group(2):checkbox("\f<s>"..lang("menu.aa.static")):depend({val, true})
                            }
                        end),

                        self.space(group(2)),

                        manuals = self.hidden(group(2):checkbox(lang("menu.aa.manuals")), function(val)
                            return {
                                left = group(2):label(lang("menu.aa.left"), 0x0):depend({val, true}),
                                right = group(2):label(lang("menu.aa.right"), 0x0):depend({val, true})
                            }
                        end)
                    },

                    classic = {},
                    defensive = {},

                    self.space(group(3)),

                    export = group(3):button(client.ru()and"Скопировать настройки"or"Export settings"), -- menu.combat.aa.export
                    import = group(3):button(client.ru()and"Импортировать настройки"or"Import settings")
                }
            }, -- @flag 4
            
            visuals = { 
                interface = self.hidden(group(1):checkbox(lang("menu.vis.interface")), function(val)
                    local d1 = group(3):multiselect(lang("menu.vis.des"), {lang("menu.vis.des.el1"), lang("menu.vis.des.el2"), lang("menu.vis.des.el3")})

                    local d2 = group(3):slider(lang("menu.vis.des.glow"), 1, 10, 5, true, "", 0.1):depend({d1, lang("menu.vis.des.el3")})

                    local d3 = group(3):slider("\nstrngth", 1, 10, 5, true, "x", 0.1):depend({d1, lang("menu.vis.des.el3")})

                    local elements = group(1):multiselect("\nelements", {
                        lang("menu.vis.elm.water"), lang("menu.vis.elm.island"), lang("menu.vis.elm.notify"), lang("menu.vis.elm.binds"), 
                        lang("menu.vis.elm.spectators"), lang("menu.vis.elm.dmg"), lang("menu.vis.elm.cross")}):depend({val, true}) -- , lang("menu.vis.elm.arrows")

                    return { 
                        elements = elements,

                        water = group(1):multiselect("\nwateritems", {
                            lang("menu.vis.wat.1"), lang("menu.vis.wat.2"), lang("menu.vis.wat.3"), lang("menu.vis.wat.4")}):depend({val, true}, {elements, lang("menu.vis.elm.water")}),

                        shortenind = group(1):checkbox("\f<s>"..lang("menu.vis.elm.cross.1")):depend({val, true}, {elements, lang("menu.vis.elm.cross")}),
                        versionind = group(1):checkbox("\f<s>"..lang("menu.vis.elm.cross.2")):depend({val, true}, {elements, lang("menu.vis.elm.cross")}),
                        gradientind = group(1):checkbox("\f<s>"..lang("menu.vis.elm.cross.3")):depend({val, true}, {elements, lang("menu.vis.elm.cross")}),

                        design = d1:depend({val, true}),
                        glowalpha = d2:depend({val, true}),
                        glowstrength = d3:depend({val, true}),

                        space = group(1):label("\nspacevisuals@reloadeded"):depend({val, true})
                    }
                end),

                logging = self.hidden(group(1):checkbox(lang("menu.vis.logging")), function(val) -- @flag 12
                    local combat = group(1):multiselect("\nnotifycombat", {"Hit", "Miss"})

                    return {
                        combat = combat:depend({val, true}),
                        mode = group(1):multiselect("\nnotifytypes", {lang("menu.vis.logging.1"), lang("menu.vis.logging.2")}):depend({val, true})
                    }
                end),

                animate = self.hidden(group(1):checkbox(lang("menu.vis.animzoom")), function(val) -- @flag 1 (первая фунция в луа ваууу)
                    return {
                        zoom = group(1):slider("\nstreng", 5, 30, 15, true, "x", 0.1):depend({val, true})
                    }
                end),

                legbreaker = self.hidden(group(1):checkbox(lang("menu.vis.animleg")), function(val)
                    return {
                        mode = group(1):combobox("\nlegbreak", {lang("menu.vis.animleg.1"), lang("menu.vis.animleg.2")}):depend({val, true}),
                        static = group(1):checkbox("\f<s>"..lang("menu.vis.animleg.3")):depend({val, true})
                    }
                end),

                menubeaty = self.hidden(group(1):checkbox(lang("menu.vis.menuopen")), function(val) -- @flag menubeaty
                    return {
                        back = group(1):checkbox("\f<s>"..lang("menu.vis.menuopen.1")):depend({val, true}),
                        zoom = group(1):slider("\nfovopenmenu", 10, 60, 35, true, "x"):depend({val, true})
                    }
                end),

                esp = self.hidden(group(2):checkbox(lang("menu.vis.esp")), function(val)
                    local font = group(2):combobox("\nfontesp", {"Bold", "Pixel"}):depend({val, true})
                        
                    return {
                        font = font
                    }
                end),

                animatepos = self.hidden(group(2):checkbox(lang("menu.vis.animpos")), function(val)
                    return {
                        speed = group(2):slider("\nspeedanimpos", 15, 25, 20, true, "x", 0.1):depend({val, true})
                    }
                end),

                particles = self.hidden(group(2):checkbox(lang("menu.vis.visualworld")), function(val)
                    return { }
                end), -- Мб элементы будут
                
                fakelag = self.hidden(group(2):checkbox(lang("menu.vis.visualfl")), function(val)
                    return {
                        anim = group(2):checkbox("\f<s>"..lang("menu.vis.visualfl.1")):depend({val, true}),
                        hide = group(2):checkbox("\f<s>"..lang("menu.vis.visualfl.2")):depend({val, true})
                    }
                end),

                freecam = self.hidden(group(2):checkbox(lang("menu.vis.freecamera"), 0x0), function(val)
                    return { 
                        speed = group(2):slider("\nspeedfreecam", 4, 12, 8, true, "x", 0.1):depend({val, true})
                    }
                end),
            },

            other = { 
                sayanswer = group(1):checkbox(lang("menu.misc.sayanswer")), -- @flag misccc

                clantag = self.hidden(group(1):checkbox(lang("menu.misc.clantag")), function(val)
                    return { 
                        mode = group(1):combobox("\nmodeclantag", {lang("menu.misc.clantag.1"), lang("menu.misc.clantag.2")}):depend({val, true})
                    }
                end),

                trashtalk = self.hidden(group(1):checkbox(lang("menu.misc.tt")), function(val)
                    local modes = group(1):multiselect("\ntrashtalk", {lang("menu.misc.tt.1"), lang("menu.misc.tt.2")}):depend({val, true})

                    return { 
                        events = modes
                    }
                end),

                autorevolver = group(1):checkbox(lang("menu.misc.autor8")),

                buybot = self.hidden(group(1):checkbox(lang("menu.misc.buybot")), function(val)
                    return { 
                        prim = group(1):combobox("\nguns-bb", {"-", "SSG-08", "AWP", "SCAR-20/G3SG1"}):depend({val, true}),
                        second = group(1):combobox("\nsecond-bb", {"-", "Duals", "P250", "Five-7/Tec-9", "Deagle/R8"}):depend({val, true}),
                        nades = group(1):multiselect("\nnades-bb", {"Smoke", "Molotov", "HE"}):depend({val, true}),
                        other = group(1):multiselect("\nother-bb", {"Kevlar", "Helmet", "Defuse Kit", "Taser"}):depend({val, true})
                    }
                end),

                dev = info.debug and { -- @flag 6
                    header = group(2):label("Функции для \f<a1>разработчиков"),

                    showmenu = group(2):checkbox("Показывать меню анти-аимов"),
                    dontpackets = group(2):checkbox("Задерживать пакеты"),
                    force_defensive = group(2):checkbox("Форсить force_defensive", 0x0),

                    mousedrag = group(2):checkbox("Мышка у драгабл-элементов")
                } or group(2):label(lang("menu.dev")),

                optimization = self.hidden(group(1):checkbox(lang("menu.misc.opt")), function(val)
                    return { 
                        debug = info.debug and group(2):checkbox("Вывод оптимизации"):depend({val, true}) or nil
                    }
                end),

                spacedebug = self.space(group(2)),
                warmupsett = group(2):button("Warmup settings"),

                socials = {
                    voone = group(3):button("\f<a1>Owner "..color.red:darker(60):pref().."YT\r @voone", function() client.open_link("https://www.youtube.com/@vooneHvH") end),

                    reload = group(3):button("\f<a1>Coder "..color.red:darker(40):pref().."YT\r @rel0ad", function() 
                        client.open_link("https://www.youtube.com/@reloadhvh") 
                    end), -- это я который оставляю коменты в луахе))

                    discord = group(3):button(color.new(86,98,246):pref().."Discord\r Ethereal", function() client.open_link("https://discord.gg/rc3mr7rBW6") end),
                }
            }
        } -- @flag 4

        -- Анти-аимы (классик - дефы)
        for _, state in ipairs(info.states) do
            menu.combat.aa.classic[state] = {}

            local ref = menu.combat.aa.classic[state]

            pui.macros.r = "\ncls" .. state

            if state ~= "global" then 
                ref.enable = group(1):checkbox("Enabled \f<a1>" .. state)
                ref.enspace = self.space(group(1))
            end

            ref.headangs = group(1):label("\f<a1>\r  −  "..lang("menu.aa.label1"))
            ref.spaceangs = self.space(group(1))

            -- Яв -- @flag 5
            ref.yaw = self.hidden(group(1):combobox("\nyaw\f<r>", {"Off", "Offset", "Center", "Skitter", "Random"}), function(val)
                local random = group(1):checkbox("\nrandomly\f<r>"):depend({val, "Off", true})

                return {
                    randomll = random,
                    yaw = group(1):slider("\nyawval\f<r>", -100, 100, 0, true, "°"):depend({val, "Off", true}),
                    random = group(1):slider("\nrandyawval\f<r>", 0, 100, 0, true, "°"):depend({random, true}, {val, "Off", true}),
                }
            end)


            ref.spaceyaw = self.space(group(1))
            ref.headbody = group(1):label("\f<a1>\r  −  "..lang("menu.aa.label2"))

            ref.body = self.hidden(group(1):combobox("\nbody\f<r>", {"Off", "Jitter", "Static", "Opposite"}), function(val)
                return {
                    body = group(1):slider("\nbodyval\f<r>", -60, 60, 0, true, "°"):depend({val, "Off", true})
                }
            end)

            ref.spacebody = self.space(group(1))

            ref.headsett = group(1):label("\f<a1>\r  −  "..lang("menu.aa.label3"))
            ref.spacesett = self.space(group(1))


            ref.settings = group(1):multiselect("\nsettings\f<r>", {"Delay", "Ext. angles"})


            ref.delay = self.hidden(group(1):combobox("\ndelay\f<r>", {"Default", "Upgrade"}), function(val)
                return {
                    delay = group(1):slider("\ndelayval\f<r>", 1, 16, 4, true, "x"):depend({val, "Default"}),

                    ms = group(1):slider("\ndelayms\f<r>", 1, 600, 100, true, "ms"):depend({val, "Upgrade"}),
                    random = group(1):slider("\ndelayrandom\f<r>", 0, 100, 37, true, "%"):depend({val, "Upgrade"})
                }
            end, {ref.settings, "Delay"})

            ref.angles = self.hidden(group(1):label("\nangles\f<r>"), function(val)
                return {
                    left = group(1):slider(lang("menu.aa.leftright").."\f<r>", -100, 100, 0, true, "°"),
                    right = group(1):slider("\nangr\f<r>", -100, 100, 0, true, "°"),
                }
            end, {ref.settings, "Ext. angles"})


            -- Визибл (красота)
            pui.traverse(ref, function(arc, name)
                local arr = {{menu.combat.aa.state, state}}

                if name[1] ~= "enable" and state ~= "global" then
                    arr = {{menu.combat.aa.state, state}, {ref.enable, true}}
                end

                arc:depend(unpack(arr))
            end)
        end

        -- Анти-аим дефенсив
        for _, state in ipairs(info.states) do
            menu.combat.aa.defensive[state] = {}

            local ref = menu.combat.aa.defensive[state]

            pui.macros.r = "\ndef" .. state

            ref.enable = group(1):checkbox("Defensive \f<a1>" .. state)
            
            if state ~= "global" then 
                ref.warning = group(1):label("Enable \f<a1>state\r in \f<a1>classic\r!")
                ref.refclick = group(1):button("Включить можно \f<a1>здесь")
            end

            ref.enspace = self.space(group(1))

            ref.headangs = group(1):label("\f<a1>\r  −  "..lang("menu.aa.def.label"))
            ref.spaceangs = self.space(group(1))

            -- Яв
            ref.yaw = self.hidden(group(1):combobox("\nyaw\f<r>", {"Static", "Spin", "Tick", "Way", "Manual", "Universal"}), function(val)
                local res = {
                    yaw = group(1):slider("\nyaw:val\f<r>", -180, 180, 0, true, "°"):depend({val, "Way", true}, {val, "Manual", true}),
                    yawspin = group(1):slider("\nyaw:val:spin\f<r>", -180, 180, 0, true, "°"):depend({val, "Spin", "Tick"}),

                    expand = group(1):slider("\nyaw:expand\f<r>", 3, 7, 5, true, "-w"):depend({val, "Way"}),

                    speed = group(1):slider("\nyaw:speed\f<r>", -50, 50, 0, true, "t", 0.1):depend({val, "Spin", "Tick", "Way"})
                }

                local ways = client.ru() and "\f<s>".."Направления" or "\f<s>".."Ways"

                for way = 1, 7 do
                    if (way == 1) then 
                        res.waylab = group(1):label(ways):depend({val, "Way"})
                        res.wayrandom = group(1):checkbox("\nyaw:way:rand\f<r>"):depend({val, "Way"})
                    end

                    res["way_" .. way] = group(1):slider("\nyaw:way\f<r>" .. way, -180, 180, 0, true, "°"):depend({val, "Way"}, {res.expand, way, 7}, {res.wayrandom, function(val)  
                        return way == 1 and true or not val.value
                    end})
                end

                local prefix = ways .. "\f<gray> "
                res.expand:set_callback(function(val)
                    res.waylab:set(prefix .. "(" .. val.value..")")
                end)

                res.wayrandom:set_callback(function(val)
                    res.waylab:set(prefix .. (val.value and "(Random)" or "(" .. res.expand.value..")"))
                    res.expand:set_visible(not val.value)
                end)

                return res
            end)

            ref.yawpitch = self.space(group(1))

            ref.pitch = self.hidden(group(1):combobox("\npitch\f<r>", {"Static", "Spin", "Tick", "Way", "Universal"}), function(val)
                local res = {
                    pitch = group(1):slider("\npitch:val\f<r>", -90, 90, 0, true, "°"):depend({val, "Way", true}),
                    pitchspin = group(1):slider("\npitch:val:spin\f<r>", -90, 90, 0, true, "°"):depend({val, "Spin", "Tick"}),

                    expand = group(1):slider("\npitch:expand\f<r>", 3, 7, 5, true, "-w"):depend({val, "Way"}),

                    speed = group(1):slider("\npitch:speed\f<r>", -50, 50, 0, true, "t", 0.1):depend({val, "Spin", "Tick", "Way"})
                }

                local ways = client.ru() and "\f<s>".."Направления" or "\f<s>".."Ways"

                for way = 1, 7 do
                    if (way == 1) then 
                        res.waylab = group(1):label(ways):depend({val, "Way"})
                        res.wayrandom = group(1):checkbox("\npitch:way:rand\f<r>"):depend({val, "Way"})
                    end

                    res["way_" .. way] = group(1):slider("\npitch:way\f<r>" .. way, -90, 90, 0, true, "°"):depend({val, "Way"}, {res.expand, way, 7}, {res.wayrandom, function(val)  
                        return way == 1 and true or not val.value
                    end})
                end

                local prefix = ways .. "\f<gray> "
                res.expand:set_callback(function(val)
                    res.waylab:set(prefix .. "(" .. val.value..")")
                end)

                res.wayrandom:set_callback(function(val)
                    res.waylab:set(prefix .. (val.value and "(Random)" or "(" .. res.expand.value..")"))
                    res.expand:set_visible(not val.value)
                end)

                return res
            end)

            ref.endspace = self.space(group(1))

            ref.headsett = group(1):label("\f<a1>\r  −  "..lang("menu.aa.label3"))
            ref.spacesett = self.space(group(1))

            ref.sens = group(1):slider(lang("menu.aa.def.sens").."\f<r>", 1, 100, 50, true, "%")

            ref.spacesens = self.space(group(1))

            ref.work = self.hidden(group(1):multiselect(lang("menu.aa.def.work").."\f<r>", {lang("menu.aa.def.work.1"), lang("menu.aa.def.work.2"), lang("menu.aa.def.work.3")}), function(val)
                return {
                    bind = group(1):label("Клавиша\f<r>", 0x0):depend({val, function()
                        return val:get(lang("menu.aa.def.work.3")) and not val:get(lang("menu.aa.def.work.1"))
                    end})
                }
            end)

            -- Визибл (красота)
            local classic = menu.combat.aa.classic[state]

            pui.traverse(ref, function(arc, name)
                local arr = {{menu.combat.aa.state, state}}

                if not (name[1] == "enable" or name[1] == "warning" or name[1] == "refclick") then
                    if state == "global" then 
                        arr = {{menu.combat.aa.state, state}, {ref.enable, true}}
                    else
                        arr = {{menu.combat.aa.state, state}, {ref.enable, true}, {classic.enable, true}}
                    end
                end

                if state ~= "global" then 
                    ref.enable:depend({classic.enable, true})
                    ref.warning:depend({classic.enable, false})
                    ref.refclick:depend({classic.enable, false}):set_callback(function()
                        menu.combat.aa.tab:set(cataa[1])
                    end)
                end

                arc:depend(unpack(arr))
            end)
        end

        -- Сетаем функции для кнопок аашек
        local aasetts = {
            [cataa[1]] = {"classic", menu.combat.aa.classic},
            [cataa[2]] = {"defensive", menu.combat.aa.defensive},
        }

        menu.combat.aa.export:set_callback(function()
            local ltype = aasetts[menu.combat.aa.tab.value]

            local state = menu.combat.aa.state.value

            local config = pui.setup({ltype[2][state]})

            local data = config:save()
			local encrypted = "(" .. state .. "->" .. ltype[1] .. ")::" .. base64.encode(json.stringify(data))

            clipboard.set(encrypted)

            local msg = client.ru() and "Скопировали настройки для " .. state or "Exporting settings for " .. state

            alert.combo(msg, "success")
        end)

        menu.combat.aa.import:set_callback(function()
            local ltype = aasetts[menu.combat.aa.tab.value]

            local state = menu.combat.aa.state.value

            local config = pui.setup({ltype[2][state]})

            local encrypted = clipboard.get()
            local dcp = encrypted:find("::")
            
            if not dcp then
                alert.combo("config not for anti-aim", "error")  -- Не стал переводить
                return
            end
            
            local decoded = base64.decode(encrypted:sub(dcp + 2))
            
            local success, data = pcall(json.parse, decoded)
            if not success then
                alert.combo("error on importing settings anti-aim", "error") -- Не стал переводить
                return
            end
            
            config:load(data)

            local msg = client.ru() and "Применили настройки для " .. state or "Applied settings for " .. state

            alert.combo(msg, "success")
        end)

        -- Депенды
        pui.traverse({menu.combat.aa.settings, menu.combat.aa.binds}, function(element, name)
            element:depend({menu.combat.aa.tab2, aatabs[name[1]]})
        end)

        pui.traverse({menu.home, menu.combat, menu.visuals, menu.other}, function(element, name)
            element:depend({menu.tab, tabs[name[1]]})
        end)

        pui.traverse({menu.combat.utils, menu.combat.aa}, function(element, name)
            element:depend({menu.combat.tab, combats[name[1]]})
        end)

        pui.traverse({menu.combat.aa.classic, menu.combat.aa.defensive}, function(element, name)
            element:depend({menu.combat.aa.tab, cataa[name[1]]})
        end)
    end
}

gui:load() -- Лоадаем чтобы создалось все

local gradient = {}

LPH_JIT_MAX(function()
    gradient = {
        anim = infanimation.new(),
        
        get_circle = function(self, alpha, c1, c2, c3, c4)
            self.anim:animate(globals.realtime() / (3+menu.home.themes.speed:get()), 50)
            local angle = self.anim:get() * 360
            
            return {
                self:get(angle, alpha, {c1, c2, c3, c4}),
                self:get(angle + 90, alpha, {c1, c2, c3, c4}),
                self:get(angle + 180, alpha, {c1, c2, c3, c4}), 
                self:get(angle + 270, alpha, {c1, c2, c3, c4})
            }
        end,
        
        get = function(self, angle, alpha, colors)
            angle = angle % 360
            
            local normalized_angle = angle >= 180 and 360 - angle or angle
            local position = normalized_angle / 180
            
            local segment_count = #colors - 1
            local segment = math.min(math.floor(position * segment_count), segment_count - 1)
            local fraction = position * segment_count - segment
            
            local color1 = colors[segment + 1]
            local color2 = colors[segment + 2]
            
            return math.interpolate_color(color1, color2, fraction):alpha(alpha)
        end
    }
end)()

-- Супер утилка для рендера (такого еще хвх плееры не хавали)
local round = {}
local screen_w, screen_h = client.screen_size()
local blurAnim, outlAnim, glowAnim = animate.new():setEasing(Easing.BOTH_SINE):setSpeed(300),
    animate.new():setEasing(Easing.BOTH_SINE):setSpeed(300), 
    animate.new():setEasing(Easing.BOTH_SINE):setSpeed(300)

LPH_JIT_MAX(function()
    round.w = screen_w; round.h = screen_h

    round.quad = function(x, y, w, h, roundlu, roundru, roundld, roundrd, color)
        local r, g, b, a = color.r, color.g, color.b, color.a
        
        if roundlu > 0 then renderer.circle(x + roundlu, y + roundlu, r, g, b, a, roundlu, 180, 0.25) end

        renderer.rectangle(x + roundlu, y, w - roundlu - roundru, math.max(roundlu, roundru), r, g, b, a)

        if roundru > 0 then renderer.circle(x + w - roundru, y + roundru, r, g, b, a, roundru, 90, 0.25) end

        renderer.rectangle(x, y + math.max(roundlu, roundru), w, h - math.max(roundlu, roundru) - math.max(roundld, roundrd), r, g, b, a)
        
        if roundld > 0 then renderer.circle(x + roundld, y + h - roundld, r, g, b, a, roundld, 270, 0.25) end
        
        renderer.rectangle(x + roundld, y + h - math.max(roundld, roundrd), w - roundld - roundrd, math.max(roundld, roundrd), r, g, b, a)
        
        if roundrd > 0 then renderer.circle(x + w - roundrd, y + h - roundrd, r, g, b, a, roundrd, 0, 0.25) end
    end

    round.draw = function(x, y, w, h, rounding, color)
        if (type(rounding) == "number") then
            round.quad(x, y, w, h, rounding, rounding, rounding, rounding, color)
        elseif (type(rounding) == "table") then
            round.quad(x, y, w, h, rounding[1] or 0, rounding[2] or 0, rounding[3] or 0, rounding[4] or 0, color)
        end
    end

    round.gradient = function(x, y, w, h, color, color1, vertical) 
        local r, g, b, a = color:super()
        local rs, gs, bs, as = color1:super()

        return renderer.gradient(x, y, w, h, r, g, b, a, rs, gs, bs, as, not vertical)
    end

    round.gradient_outline = function(x, y, w, h, alpha, thickness, rounding, vertical)
        local colors = gradient:get_circle(alpha, color.accent, color.accent2, color.accent3, color.accent4)

        local r1, g1, b1, a1 = colors[1]:super()
        local r2, g2, b2, a2 = colors[2]:super()
        local r3, g3, b3, a3 = colors[3]:super()
        local r4, g4, b4, a4 = colors[4]:super()
        
        renderer.gradient(x + rounding, y, w - rounding * 2, thickness, r1, g1, b1, a1, r2, g2, b2, a2, vertical) -- Верхний;
        renderer.gradient(x + w - thickness, y + rounding, thickness, h - rounding * 2, r2, g2, b2, a2, r1, g1, b1, a1, not vertical) -- Правый;
        renderer.gradient(x + rounding, y + h - thickness, w - rounding * 2, thickness, r2, g2, b2, a2, r1, g1, b1, a1, vertical) -- Нижний;
        renderer.gradient(x, y + rounding, thickness, h - rounding * 2, r1, g1, b1, a1, r2, g2, b2, a2, not vertical) -- Левый;
        
        if rounding and rounding > 0 then
            for i = 0, thickness do
                renderer.circle_outline(x + rounding, y + rounding, r1, g1, b1, a1, rounding, 180, 0.25, thickness) -- Левый верхний;
                renderer.circle_outline(x + w - rounding, y + rounding, r2, g2, b2, a2, rounding, 270, 0.25, thickness) -- Правый верхний;
                renderer.circle_outline(x + rounding, y + h - rounding, r2, g2, b2, a2, rounding, 90, 0.25, thickness) -- Левый нижний;
                renderer.circle_outline(x + w - rounding, y + h - rounding, r1, g1, b1, a1, rounding, 0, 0.25, thickness) -- Правый нижний;
            end
        end
    end

    round.blur = function(x, y, w, h, color, roundes, alpha)
        if color then 
            local alp = alpha and (alpha * 255 - (145 * blurAnim:get())) or color.a
            round.draw(x, y, w, h, roundes or 4, color:alpha(alp))
        end

        local should_blur = blurAnim:getBool() and (alpha == nil or alpha > 0.5)

        if should_blur then 
            renderer.blur(x, y, w, h, 0, 0) 
        end
    end

    round.side = function(x, y, w, h, side, rounding, color, alpha, right) -- @flag 3
        local radR = side < 2 and radius or 0
        local aalpha = alpha * 255 - (200 * blurAnim:get())

        if (alpha > 0.5) then 
            round.blur(right and x + side or x, y, right and w or side, h)
        end

        if right then
            if (aalpha > 0.1) then 
                round.draw(x + side, y, w, h, {0, rounding, 0, rounding}, color:alpha(aalpha))
            end

            if (color.a > 0.1) then 
                round.draw(x, y, side, h, {rounding, radR, rounding, radR}, color)
            end
        else
            if (aalpha > 0.1) then 
                round.draw(x, y, side, h, {rounding, 0, rounding, 0}, color:alpha(aalpha))
            end

            if (color.a > 0.1) then 
                round.draw(x + side, y, w, h, {radR, rounding, radR, rounding}, color)
            end
        end
    end

    round.outline = function(x, y, w, h, color, thickness, round)
        local r, g, b, a = color.r, color.g, color.b, color.a

        if a > 0.1 then 
            if thickness == 0 then
                renderer.rectangle(x, y, w - round, round, r, g, b, a)
                renderer.rectangle(x, y + round, round, h - round, r, g, b, a)
                renderer.rectangle(x + w - round, y, round, h - round, r, g, b, a)
                renderer.rectangle(x + round, y + h - round, w - round, round, r, g, b, a)
            else
                renderer.circle_outline(x + thickness, y + thickness, r, g, b, a, thickness, 180, 0.25, round)
                renderer.rectangle(x + thickness, y, w - thickness - thickness, round, r, g, b, a)
                renderer.circle_outline(x + w - thickness, y + thickness, r, g, b, a, thickness, 270, 0.25, round)
                renderer.rectangle(x, y + thickness, round, h - thickness - thickness, r, g, b, a)
                renderer.circle_outline(x + thickness, y + h - thickness, r, g, b, a, thickness, 90, 0.25, round)
                renderer.rectangle(x + thickness, y + h - round, w - thickness - thickness, round, r, g, b, a)
                renderer.circle_outline(x + w - thickness, y + h - thickness, r, g, b, a, thickness, 0, 0.25, round)
                renderer.rectangle(x + w - round, y + thickness, round, h - thickness - thickness, r, g, b, a)
            end
        end
    end

    local glovcache = function(x, y, w, h, radius, thickness, color)
        radius = math.min(w/2, h/2, radius)
        local r, g, b, a = unpack(color)

        if radius == 1 then
            renderer.rectangle(x, y, w, thickness, r, g, b, a); renderer.rectangle(x, y + h - thickness, w , thickness, r, g, b, a)
        else
            renderer.rectangle(x + radius, y, w - radius*2, thickness, r, g, b, a); renderer.rectangle(x + radius, y + h - thickness, w - radius*2, thickness, r, g, b, a)
            renderer.rectangle(x, y + radius, thickness, h - radius*2, r, g, b, a); renderer.rectangle(x + w - thickness, y + radius, thickness, h - radius*2, r, g, b, a)
            renderer.circle_outline(x + radius, y + radius, r, g, b, a, radius, 180, 0.25, thickness); renderer.circle_outline(x + radius, y + h - radius, r, g, b, a, radius, 90, 0.25, thickness)
            renderer.circle_outline(x + w - radius, y + radius, r, g, b, a, radius, -90, 0.25, thickness); renderer.circle_outline(x + w - radius, y + h - radius, r, g, b, a, radius, 0, 0.25, thickness)
        end
    end

    round.gradient_glowout = function(x, y, w, h, alpha, round, multiple, thickness, vertical)
        local colors = gradient:get_circle(alpha, color.accent, color.accent2, color.accent3, color.accent4)
        local r1, g1, b1, a1 = colors[1]:super()
        local r2, g2, b2, a2 = colors[2]:super()
        
        local offset = 1
        local mult = multiple
        
        if (alpha > 0.05) then
            for k = 0, mult do
                local current_alpha1 = a1 * (k/mult)^2
                local current_alpha2 = a2 * (k/mult)^2
                
                if current_alpha1 > 5 and current_alpha2 > 5 then
                    local X = x - (mult - k + offset) * thickness
                    local Y = y - (mult - k + offset) * thickness
                    local W = w + (mult - k + offset) * thickness * 2
                    local H = h + (mult - k + offset) * thickness * 2
                    local radius = round + thickness * (mult - k + offset)
                    
                    renderer.gradient(X + radius, Y, W - radius * 2, thickness, r1, g1, b1, current_alpha1, r2, g2, b2, current_alpha2, vertical) -- Верхний
                    renderer.gradient(X + W - thickness, Y + radius, thickness, H - radius * 2, r2, g2, b2, current_alpha2, r1, g1, b1, current_alpha1, not vertical) -- Правый
                    renderer.gradient(X + radius, Y + H - thickness, W - radius * 2, thickness, r2, g2, b2, current_alpha2, r1, g1, b1, current_alpha1, vertical) -- Нижний
                    renderer.gradient(X, Y + radius, thickness, H - radius * 2, r1, g1, b1, current_alpha1, r2, g2, b2, current_alpha2, not vertical) -- Левый
                    
                    if radius > 1 then
                        renderer.circle_outline(X + radius, Y + radius, r1, g1, b1, current_alpha1, radius - 1, 180, 0.25, thickness) -- Левый верхний
                        renderer.circle_outline(X + W - radius, Y + radius, r2, g2, b2, current_alpha2, radius - 1, 270, 0.25, thickness) -- Правый верхний
                        renderer.circle_outline(X + radius, Y + H - radius, r2, g2, b2, current_alpha2, radius - 1, 90, 0.25, thickness) -- Левый нижний
                        renderer.circle_outline(X + W - radius, Y + H - radius, r1, g1, b1, current_alpha1, radius - 1, 0, 0.25, thickness) -- Правый нижний
                    end
                end
            end
        end
    end

    round.glow = function(x, y, w, h, color, round, multiple, thickness)
        local r, g, b, a = color.r, color.g, color.b, color.a * glowAnim:get()
        local offset = 1
        local mult = multiple
        
        if (a > 0.1) then
            for k = 0, mult do
                local current_alpha = a * (k/mult)^2
                if current_alpha > 5 then
                    local accent = {r, g, b, current_alpha}
                    local X = x - (mult - k + offset) * thickness
                    local Y = y - (mult - k + offset) * thickness
                    local W = w + (mult - k + offset) * thickness * 2
                    local H = h + (mult - k + offset) * thickness * 2
                    local radius = round + thickness * (mult - k + offset)
                    
                    glovcache(X, Y, W, H, radius, thickness, accent)
                end
            end
        end
    end

    round.circle_outline = function(x, y, color, radius, degrees, percentage, thickness)
        local r, g, b, a = color.r, color.g, color.b, color.a
        renderer.circle_outline(x, y, r, g, b, a, radius, degrees or 360, percentage or 1, thickness or 5)
    end

    round.circle = function(x, y, color, radius, degrees, percentage)
        local r, g, b, a = color.r, color.g, color.b, color.a
        renderer.circle(x, y, r, g, b, a, radius, degrees or 360, percentage or 1)
    end

    round.texture = function(texture, x, y, size, color, flag, radius, clrback)
        local r, g, b, a = color.r, color.g, color.b, color.a

        renderer.texture(texture, x, y, size, size, r, g, b, a, flag or "f")

        if (radius and radius ~= 0) then 
            local off = 1
            local offX = size + off

            round.circle(x + offX, y - off, clrback, radius, 270, 0.25)
            round.circle(x + offX, y + offX, clrback, radius, 180, 0.25)
            round.circle(x - off, y - off, clrback, radius, 0, 0.25)
            round.circle(x - off, y + offX, clrback, radius, 90, 0.25)
        end
    end

    round.line = function(x, y, x1, y1, color, dashed)
        local r, g, b, a = color.r, color.g, color.b, color.a
        dashed = dashed or 1
        
        if dashed == 1 then
            renderer.line(x, y, x1, y1, r, g, b, a)
        else
            local dx = x1 - x
            local dy = y1 - y
            local distance = math.sqrt(dx * dx + dy * dy)
            local dash_length = 4 * dashed
            local gap_length = 4 * dashed
            local total_length = dash_length + gap_length
            local segments = math.floor(distance / total_length)
            
            for i = 0, segments do
                local progress = i / segments
                local seg_start_x = x + dx * progress
                local seg_start_y = y + dy * progress
                local seg_end_x = x + dx * (progress + dash_length / distance)
                local seg_end_y = y + dy * (progress + dash_length / distance)
                
                renderer.line(seg_start_x, seg_start_y, seg_end_x, seg_end_y, r, g, b, a)
            end
        end
    end
end)()

-- Инициализация тем 
menu.home.themes.mode:set_callback(function()
    local ref = menu.home.themes

    ref.first:set_color(themes[ref.mode:get()][1]:rgb())
    ref.second:set_color(themes[ref.mode:get()][2]:rgb())
    ref.three:set_color(themes[ref.mode:get()][3]:rgb())
    ref.four:set_color(themes[ref.mode:get()][4]:rgb())
end)

menu.home.themes.first.color:set_callback(function(val)
    color.accent:set(menu.home.themes.first:get_color())
end)

menu.home.themes.second.color:set_callback(function(val)
    color.accent2:set(menu.home.themes.second:get_color())
end)

menu.home.themes.three.color:set_callback(function(val)
    color.accent3:set(menu.home.themes.three:get_color())
end)

menu.home.themes.four.color:set_callback(function(val)
    color.accent4:set(menu.home.themes.four:get_color())
end)

-- Инициализация языков
menu.home.other.launguage.value:set_callback(function(val)
    data.laung = val.value == "English" and "en" or "ru"
end)

--print("язык: " .. data.laung)
-- Ставим чтобы не забагалось
menu.home.other.launguage.value:set(client.ru() and "Русский" or "English")

local state = {
    get = function()
        local state, velocity = "global", info.velocity
        local menu = menu.combat.aa.classic

        if menu["standing"].enable() and velocity <= 0  then
            state = "standing"
        end

        if menu["moving"].enable() and velocity > 1.0 then 
            state = "moving"
        end
        
        if entity.in_air(info.me) then 
            if entity.in_duck(info.me) then 
                if menu["air-crouch"].enable() then 
                    state = "air-crouch"
                end
            else
                if menu["air"].enable() then 
                    state = "air"
                end
            end
        elseif menu["crouching-moving"].enable() and entity.in_duck(info.me) and velocity > 1.5 then 
            state = "crouching-moving"
        elseif menu["walking"].enable() and (refs.aa.other.slow[1]:get() and refs.aa.other.slow[1]:get_hotkey()) and velocity > 1 then 
            state = "walking"
        elseif menu["crouching"].enable() and entity.in_duck(info.me) or refs.rage.duck[1]:get() then 
            state = "crouching"
        end

        local os = refs.aa.other.osaa[1]:get() and refs.aa.other.osaa[1]:get_hotkey()

        if menu["hideshots"].enable() and os and not refs.rage.duck[1]:get() then 
            state = "hideshots"
        end

        return state
    end
}

-- Утилка для худа & драгабл система

local draggable = {}

draggable = {
    active = nil,
    elements = {},
    
    new = function(name, x, y)
        local element = {
            name = name,
            x = x, y = y,
            width = 0, height = 0,
            dragging = false,
            offset_x = 0, offset_y = 0,
            hover = animate.new():setEasing(Easing.SUPER_EASE_OUT_BACK):setSpeed(400)
        }
        
        table.insert(draggable.elements, element)
        return element
    end,

    export = function(self)
        local positions = {}
        for _, element in ipairs(self.elements) do
            positions[element.name] = {
                x = element.x,
                y = element.y
            }
        end
        return positions
    end,

    import = function(self, positions)
        for _, element in ipairs(self.elements) do
            if positions[element.name] then
                element.x = positions[element.name].x
                element.y = positions[element.name].y
            end
        end
    end,

    x = infanimation.new():setEasing(Easing.BOTH_SINE),
    y = infanimation.new():setEasing(Easing.BOTH_SINE),
    alpha = animate.new():setSpeed(500):setEasing(Easing.BOTH_SINE),
    press = animate.new():setSpeed(250):setEasing(Easing.BOTH_SINE),

    update = function(self, element, width, height, alpha, withoutpos)
        local mouseX, mouseY = ui.mouse_position()
        local left, right = client.key_state(0x01), client.key_state(0x02)
        local openmenu = pui.menu_open
    
        if not openmenu then
            element.dragging = false
            self.active = nil
            return element.x, element.y
        end
        
        local hover = math.hovered(element.x, element.y, width, height)

        -- Дальше рендерим всячесть
        element.hover:setForward(element.dragging)
        self.alpha:setForward(not left and ((info.debug and menu.other.dev.mousedrag:get()) and (hover or element.dragging)))

        -- Ррендер мышки!
        if (self.alpha:getBool()) then 
            local rot = -45*self.alpha:get()
            local base = renderer.load_svg("<svg width=\"60\" height=\"60\" viewBox=\"0 0 450 415\"><g transform=\"rotate("..rot.." 107.5 207.5)\"><path fill=\"#fff\" d=\"M 353.852 415.743 L 308.579 415.743 C 278.567 415.743 254.251 390.936 254.251 360.341 L 254.251 277.233 L 309.151 277.233 L 309.151 295.703 C 309.151 305.902 316.69 314.165 326.701 314.165 L 335.749 314.165 C 345.758 314.165 353.86 305.893 353.86 295.703 L 353.86 277.233 L 408.752 277.233 L 408.752 360.341 C 408.752 390.936 383.854 415.743 353.852 415.743 Z M 353.852 258.762 C 353.852 248.563 345.74 240.292 335.739 240.292 L 335.739 185.464 C 335.739 185.464 323.858 184.889 353.288 184.889 C 382.719 184.889 408.752 204.508 408.752 240.292 C 408.752 258.66 408.752 265.283 408.752 267.414 L 353.852 267.414 L 353.852 258.762 Z M 327.346 178.636 C 327.346 160.786 319.106 150.847 302.611 150.847 C 285.162 150.847 271.809 163.668 262.562 189.299 L 260.663 194.551 C 249.844 224.516 233.985 239.505 213.111 239.505 C 204.682 239.505 196.815 236.226 189.503 229.686 C 182.19 223.145 178.539 216.106 178.539 208.574 C 178.539 204.851 180.247 202.98 183.68 202.98 C 185.997 202.98 188.386 205.954 190.847 211.891 C 195.316 222.859 202.783 228.342 213.229 228.342 C 221.141 228.342 227.609 225.739 232.649 220.516 C 237.69 215.291 243.422 205.269 249.836 190.419 L 253.978 181.055 C 266.141 153.339 282.527 139.482 303.11 139.482 C 326.701 139.482 338.492 153.211 338.492 178.636 L 327.346 178.636 Z M 344.795 263.375 L 344.795 291.071 C 344.795 298.722 338.718 304.921 331.216 304.921 C 323.713 304.921 317.636 298.722 317.636 291.071 L 317.636 263.375 C 317.636 255.724 323.713 249.518 331.216 249.518 C 338.718 249.518 344.795 255.724 344.795 263.375 Z\"/></g></svg>", 60, 60)
            local button = renderer.load_svg("<svg width=\"60\" height=\"60\" viewBox=\"0 0 450 415\"><g transform=\"rotate("..rot.." 107.5 207.5)\"><path fill=\"#fff\" d=\"M 309.143 184.889 C 338.564 184.889 327.246 185.464 327.246 185.464 L 327.246 240.292 C 317.245 240.292 309.143 248.563 309.143 258.762 L 309.143 267.422 L 254.241 267.422 C 254.241 265.292 254.241 258.67 254.241 240.302 C 254.241 204.508 279.712 184.889 309.143 184.889 Z\"/></g></svg>", 60, 60)

            self.x:animate(mouseX + (60 * self.alpha:reversed()), 40)
            self.y:animate(mouseY + (60 * self.alpha:reversed()), 40)
            self.press:setForward(left or (globals.tickcount() % 32 > 16))
        
            local p, s = self.press:get(), 12

            round.texture(base, self.x:get() - 15, self.y:get() - 10, 60, color.white:alpha(self.alpha:get()))
            round.texture(button, self.x:get()-15 + s*p / 2, self.y:get()-10 + s*p / 4.5, 60 - (s*p), color.white:alpha(self.alpha:get()))
        end
    
        local positions = {
            {0, 20, round.w, 2, nil, "up"}, {0, round.h - 20, round.w, 2, nil, "down"}, 

            {20, 0, 2, round.h, "width"}, {round.w - 20, 0, 2, round.h, "width"},

            {round.w / 2, 0, 2, round.h, nil, "center"}, {round.w / 4, 0, 2, round.h, nil, "center"},
            {round.w / 1.5, 0, 2, round.h, nil, "center"},

            {0, round.h / 4, round.w, 2, nil, "center"}, {0, round.h / 1.5, round.w, 2, nil, "center"}, 
        }
        
        -- Рендер линий
        if openmenu and not withoutpos then
            for _, pos in ipairs(positions) do
                local px, py, pw, ph = pos[1], pos[2], pos[3], pos[4], pos[5], pos[6]
                local line = 0
                
                if element.hover:getBool() then
                    local dist_x = math.min(math.abs(element.x - px), math.abs(element.x + width - (px + pw))) * 2
                    local dist_y = math.min(math.abs(element.y - py), math.abs(element.y + height - (py + ph))) * 2
                    local distance = math.min(dist_x, dist_y)
                    
                    local distco = width + 10
                    if distance <= distco then
                        line = 1.0 - (distance / distco)
                    end
                end
                
                if line > 0 then
                    round.draw(px, py, pw, ph, 0, color.white:alpha(line * element.hover:getM()))
                end
            end
        end
    
        -- Рендер X
        if (element.hover:getBool()) then
            local white = color.white:alpha(element.hover:get())
            local font = font.new():get(1):flags("c")
    
            local padd = 4
            round.draw(element.x - padd, element.y - padd, width + padd * 2, height + padd * 2, 6, white:alpha(0.2 *alpha* element.hover:get()))
    
            --round.draw(0, 0, round.w, round.h, 0, color.black:alpha(element.hover:get() * 0.4))
            --round.blur(0, 0, round.w, round.h)
        end
    
        -- Логика драга
        if left and hover and not element.dragging and self.active == nil then
            element.dragging = true
            element.offset_x = mouseX - element.x
            element.offset_y = mouseY - element.y
            self.active = element.name
        end
        
        if element.dragging and left then
            element.x = mouseX - element.offset_x
            element.y = mouseY - element.offset_y
            
            if not withoutpos then for _, pos in ipairs(positions) do
                local px, py, pw, ph, mode, align = pos[1], pos[2], pos[3], pos[4], pos[5], pos[6]
                local magnet_radius = 10
                
                if not mode or mode == "width" then
                    if math.abs(element.x - px) <= magnet_radius then
                        element.x = px
                    elseif math.abs(element.x + width - (px + pw)) <= magnet_radius then
                        element.x = px + pw - width
                    elseif align == "center" and math.abs(element.x + width/2 - (px + pw/2)) <= magnet_radius then
                        element.x = px + pw/2 - width/2
                    end
                end
                
                if not mode or mode == "height" then
                    if align == "up" then
                        if math.abs(element.y - py) <= magnet_radius then
                            element.y = py
                        end
                    elseif align == "down" then
                        if math.abs(element.y + height - (py + ph)) <= magnet_radius then
                            element.y = py + ph - height
                        end
                    elseif align == "center" then
                        if math.abs(element.y + height/2 - (py + ph/2)) <= magnet_radius then
                            element.y = py + ph/2 - height/2
                        end
                    else
                        if math.abs(element.y - py) <= magnet_radius then
                            element.y = py
                        elseif math.abs(element.y + height - (py + ph)) <= magnet_radius then
                            element.y = py + ph - height
                        end
                    end
                end
            end end
            
            element.x = math.clamp(element.x, 0, round.w - width)
            element.y = math.clamp(element.y, 0, round.h - height)
        end
        
        if not (left or right) then
            element.dragging = false
    
            if self.active == element.name then
                self.active = nil
            end
        end
        
        return element.x, element.y
    end
}

local interfaceUI = {
    new = function()
        return {
            name = ":element:",
            x = 0, y = 0,
            show = animate.new():setSpeed(350):setEasing(Easing.BOTH_SINE),
            drag = nil,
            
            name = function(self, name) self.name = name return self end,

            pos = function(self, x, y) self.x = x self.y = y return self end,

            dragging = function(self) self.drag = draggable.new(self.name, self.x, self.y) return self end,

            update = function(self, width, height, withoutpos) 
                if self.drag then 
                    self.x, self.y = draggable:update(self.drag, width, height, self.show:get(), withoutpos) 
                end 
                
                if not self.show:finished() then -- Если анимация активна
                    local off = 250
                    
                    -- Справа / Вниз
                    if self.x > round.w - off then
                        self.x = self.x + (round.w - self.x) * self.show:reversed()
                    end
                    
                    if self.y > round.h - off then
                        self.y = self.y + (round.h - self.y) * self.show:reversed()
                    end

                    -- Слева / Вверх
                    if self.x < off then
                        self.x = self.x - (self.x + width) * self.show:reversed()
                    end
                    
                    if self.y < off then
                        self.y = self.y - (self.y + height) * self.show:reversed()
                    end
                end
            end,

            render = function() return self end,

            rect = function(x, y, w, h, roundess, alpha)
                local glows = menu.visuals.interface.glowalpha:get() * 0.1
                local glowstr = menu.visuals.interface.glowstrength:get()

                if (outlAnim:getBool()) then 
                    round.gradient_outline(x, y, w, h, alpha*outlAnim:get(), 1, roundess, true) 
                end
                
                if (glowAnim:getBool()) then
                    round.gradient_glowout(x, y, w, h, alpha * glows * glowAnim:get(), roundess - 2, 5 + glowstr, 1, true)
                end

                -- Old стайл

                --round.outline(x, y, w, h, color.accent:alpha(alpha * outlAnim:get()), roundess, 1)
                --round.glow(x, y, w, h, color.accent:alpha(alpha * glows), roundess, 5 + glowstr, 1) -- ширина || тикнесс
            end
        }
    end
}

-- Анти аимы
local antiaim = { 
    yaw = 0, mod = 0, des = 0,

    stop = false,

    switch = 0, side = 0,

    cmd = nil,

    data = { classic = {}, defensive = {} },

    update = function() return end 
}

-- Основные функции
local rage, visuals, other 

-- Разные таймера для удобства
local shotTimer, killTimer = timerutil.new(), timerutil.new()

shotevent = event("aim_fire", "util.shot", {function(event)
    shotTimer:reset()

    local target = entity.get_player_name(event.target)
    local hp = math.max(0, entity.get_prop(event.target, 'm_iHealth'))

    if (hp == 0) then
        killTimer:reset()
        data.kills = data.kills + 1
    end
end}).hook() -- Хукаем, чтобы сразу вызывать

rage = { -- @flag 11
    gh = {
        menu = menu.combat.utils.grenadehelper.value,

        event = event("paint", "rage.gh", {function(cmd)
        end})
    },

    aipeek = {
        menu = menu.combat.utils.aipeek.value,

        can = function(weapon)
            local attack = entity.get_prop(info.me, 'm_flNextAttack')
            local nextp = entity.get_prop(weapon, 'm_flNextPrimaryAttack')
        
            if math.max(0, attack or 0, nextp or 0) > globals.curtime() or entity.get_prop(weapon, 'm_iClip1') <= 0 then
                return false
            end
        
            return true
        end,

        move = function(cmd, position)
            local yaw = vector(vector(entity.get_origin(info.me)):to(position):angles()).y

            cmd.in_forward = 1
            cmd.in_back = 0
            cmd.in_moveleft = 0
            cmd.in_moveright = 0
            cmd.in_speed = 0
            cmd.forwardmove = 800
            cmd.sidemove = 0

            cmd.move_yaw = yaw
        end,

        old = nil,
        vector = nil,
        postarget = nil,
        returning = false,
        teleported = false,
        retshot = false,
        damage = 0,

        hitboxes = function(self, target)
            local hitboxes = {}

            for i = 0, 17, 4 do
                local x, y, z = entity.hitbox_position(target, i)
                
                if x and y and z then
                    local predicted_pos = self:predict(vector(x, y, z), target)

                    table.insert(hitboxes, predicted_pos)
                end
            end

            return hitboxes
        end,

        predict = function(self, pos, target)
            if not target then 
                return nil 
            end
            
            local vel_x, vel_y, vel_z = entity.get_prop(target, "m_vecVelocity")
            
            if vel_x then
                -- Если тип пытается байтить, смещаем его позицию на +10 тиков
                pos = pos + vector(vel_x, vel_y, vel_z):scaled(globals.tickinterval() * 10)
            end

            return pos
        end,

        damaged = function(self, from_pos, target)
            local hitboxes = self:hitboxes(target)
            
            for _, hitbox_pos in ipairs(hitboxes) do
                local entindex, damage = client.trace_bullet(info.me, from_pos.x, from_pos.y, from_pos.z, hitbox_pos.x, hitbox_pos.y, hitbox_pos.z, false)
                
                if entindex == target and damage > 10 then
                    self.damage = damage
                    return true
                end
            end
            
            return false
        end,

        work = function(self, target)
            local origin = self.old
            local step = 360 / 3

            if not self.old or not target then 
                self.vector = nil
                return 
            end
            
            self.postarget = self:predict(vector(entity.get_origin(target)), target)

            local peekdist = 90
            local height = vector(0, 0, entity.get_prop(info.me, 'm_vecViewOffset[2]') or 32)

            for angle = 0, 360, step do
                local angle_rad = math.rad(angle)
            
                local dir = vector(math.cos(angle_rad), math.sin(angle_rad), 0)

                local start_eyes = origin + height
                local end_eyes = origin + dir:scaled(peekdist) + height
                
                local fraction = client.trace_line(info.me, start_eyes.x, start_eyes.y, start_eyes.z, end_eyes.x, end_eyes.y, end_eyes.z)

                if fraction >= 0.8 then
                    local check_pos = origin + dir:scaled(fraction * peekdist)
                    
                    local eye_pos = check_pos + height
                    
                    if self:damaged(eye_pos, target) then
                        self.vector = check_pos
                        self.retshot = false
                        return
                    end
                end
            end
            
            self.retshot = true
            self.vector = nil
        end,

        event = event("setup_command", "rage.autopeek", {function(cmd)
            local parent = menu.combat.utils.aipeek
            local self, bind = rage.aipeek, parent.value:get_hotkey()
            
            local target = info.target
        
            if not info.me or not entity.is_alive(info.me) then 
                return 
            end
        
            local weapon = entity.get_player_weapon(info.me)
            local can_shoot = self.can(weapon)
            local valid_target = target and entity.is_alive(target)
        
            -- Начальная позиция 
            if bind and not self.old then
                self.old = vector(entity.get_origin(info.me))
            end
        
            -- Деактивация
            if not bind then 
                self.old = nil
                self.vector = nil
                self.returning = false
                self.teleported = false
                return
            end
        
            if parent.dynamic:get() and not self.retshot then 
                self.old = vector(entity.get_origin(info.me))
            end
        
            local check = (bind and can_shoot and valid_target)
        
            if check then
                self:work(target)
            end
        
            -- Если нашли позицию
            if self.vector and not self.returning then
                local eye_pos = self.vector + vector(0, 0, entity.get_prop(info.me, 'm_vecViewOffset[2]'))
                local target_visible = self:damaged(eye_pos, target)
                
                if not target_visible then
                    self.returning = true
                    self.vector = self.old 
                    self.teleported = false
                else
                    -- Пикаем
                    self.move(cmd, self.vector)
                end
            end
        
            -- Если нет чека то возвращаемся
            if (not check or self.retshot) and not self.returning then
                self.returning = true
                self.vector = self.old 
                self.teleported = false 
            end

            -- Логика возврата
            if self.returning then
                if self.vector then 
                    self.move(cmd, self.vector)
                end
        
                -- Bre$k l$$$$$c
                if parent.teleport:get() and not self.teleported and not self.retshot then
                    cmd.discharge_pending = true
                    self.teleported = true
                end
            end
        end}),
    
        eventpaint = event("paint", "render.autopeek", {function()
            local parent = menu.combat.utils.aipeek
            local self, bind = rage.aipeek, parent.value:get_hotkey()

            if not (parent.paint:get() and bind) then 
                return end
    
            if (self.postarget) then
                local x2, y2 = renderer.world_to_screen(self.postarget.x, self.postarget.y, self.postarget.z + 50)
                    
                if x2 and y2 then 
                    --round.circle(x2, y2, color.white, 10, 360, 1)
                end 
            end
    
            if self.vector and self.old then 
                local origin = self.old
                local peek = self.vector
    
                local x, y = renderer.world_to_screen(origin.x, origin.y, origin.z)
                local x1, y1 = renderer.world_to_screen(peek.x, peek.y, peek.z)

                if (self.postarget) then
                    local x2, y2 = renderer.world_to_screen(self.postarget.x, self.postarget.y, self.postarget.z)
        
                    if (parent.paintdmg:get()) then
                        local font = font.new():get(1):flags("cb"):text("-"..self.damage.."-")

                        font:render(x2 or 0, (y2 or 0) - 5, color.white)
                    end

                    if (x1 and y1 and x2 and y2) then
                        round.line(x1, y1, x2, y2, self.returning and color.blue or color.red)
                    end
                end
    
                if x and y and x1 and y1 then 
                    round.line(x, y, x1, y1, self.returning and color.yellow or color.green)
                end
            end
        end}):set(menu.combat.utils.aipeek.value),
    },

    -- Забей хуй просто чек бокс будет, тк в ските на все оружия одни и тоже меню ставится
    nospread = { 
        menu = menu.combat.utils.nospread.value,

        timer = timerutil.new(),
    
        event = event("setup_command", "rage.nospread", {function(cmd)
            if not info.me or not entity.is_alive(info.me) then
                return
            end
        
            local self = rage.nospread
            local x, y, z = entity.get_origin(info.me)
            
            local vel_z = entity.get_prop(info.me, "m_vecVelocity[2]") or 0
            
            local trace_fraction = client.trace_line(info.me, x, y, z, x, y, z - 1000)
            local ground_z = z - (trace_fraction * 1000)
            local falldistance = z - ground_z
            
            local ratio = math.abs(vel_z) / math.max(falldistance, 1)
            
            local ticknes = entity.in_air(info.me) and falldistance >= 40 and falldistance <= 100 and vel_z > 0 and ratio >= 1.0 and ratio <= 1.4
        
            if ticknes then 
                self.timer:reset()
            end
        
            -- Как гетать рефку для скаута
            local hc = refs.rage.hc[1] -- [3] или ["Scout"]
        
            if (not self.timer:passed(50)) then
                -- hc:override(3)
            else
                -- hc:override(70)
            end
        end})
    },

    extandlag = {
        menu = menu.combat.utils.extandlag.value,

        unhook = function()
            refs.misc.settings.maxshift:set(16)
        end,

        event = event("setup_command", "rage.fakelags", {function(cmd)
            local value = menu.combat.utils.extandlag.slider
            local shift = refs.misc.settings.maxshift

            shift:set_callback(function(val)
                refs.aa.fl.limit[1]:override(val.value - 1)
            end)

            -- Дальше идет фикс миссов
            
            if (not shotTimer:passed(100)) then -- Всегда сетает ну да ладно мб исправлю
                shift:override(16)
            else
                shift:override(value:get() + 1)
            end
        end})
    },

    predict = {
        -- unhookuble = true,
        menu = menu.combat.utils.predict,

        unhook = function()
            cvar.cl_interpolate:set_int(1)
            cvar.cl_interp_ratio:set_int(2) 
        end,

        event = event("setup_command", "rage.predict", {function(cmd)
            if (globals.tickcount() % 6 ~= 0) then return end

            cvar.cl_interpolate:set_int(0)
            cvar.cl_interp_ratio:set_int(1)
        end})
    },

    extrapolate = {
        menu = menu.combat.utils.extrapolate,
        unhook = function()
            cvar.cl_extrapolate_amount:set_raw_float(0.25)
        end,

        event = event("setup_command", "rage.extrapolate", {function(cmd)
            if (globals.tickcount() % 6 ~= 0) then return end

            if (rage.extrapolate.menu:get_hotkey()) then      -- Можно было через утилку но это всего лишь 2 строки так что похй
                cvar.cl_extrapolate_amount:set_raw_float(0.7)
            else
                cvar.cl_extrapolate_amount:set_raw_float(0.25)
            end
        end})
    },

    recharge = {
        menu = menu.combat.utils.recharge,
        unhook = function() refs.rage.enabled:set(true) end,

        event = event("setup_command", "rage.recharge", {function(cmd)
            if (not info.alive or not info.target) then return end

            local weapon = refs.rage.weapon:get()
            local b = not (not weapon:find("Zeus") and not info.charged and entity.in_air(info.me))

            refs.rage.enabled:override(b)
        end})
    },

    autotaser = {
        menu = menu.combat.utils.autotaser,
        event = event("setup_command", "rage.ataser", {function(cmd)
            if (not info.alive or not info.target) then return end

            local distance = entity.distance(info.me, info.target)

            if (distance <= 260 and entity.in_air(info.me)) then 
                client.exec("slot11") -- Берем зевс
            end
        end})
    }
}

for name, module in pairs(rage) do
    if module.event and module.menu then
        module.event:set(module.menu, module.unhook and module.unhook or nil)
    end
end

local ui_elements = {}
local menuAnim = animate.new():setSpeed(250):setEasing(Easing.EASE_OUT_CIRC)

local paintevent = event("paint", "render", {function()
    menuAnim:setForward(pui.menu_open)
end}).hook()

local menuevent = event("override_view", "fov.menubeatufer", {function(view) 
    if (menuAnim:getBool()) then 
        view.fov = refs.misc.fov:get() - menu.visuals.menubeaty.zoom:get() * menuAnim:get()
    end
end}):set(menu.visuals.menubeaty.value)

visuals = {
    freecam = {
        stoper = event("setup_command", "render.freecamera.ctx", {function(cmd)
            cmd.forwardmove = 0
            cmd.sidemove = 0
            cmd.in_jump = 0
            cmd.in_duck = 0
        end}),
    
        menu = menu.visuals.freecam.value,
        offAnim = animate.new():setSpeed(200):setEasing(Easing.BOTH_SINE),
        
        pos = nil,
        start_pos = nil,
    
        x = infanimation.new():setEasing(Easing.BOTH_CUBIC),
        y = infanimation.new():setEasing(Easing.BOTH_CUBIC),
        z = infanimation.new():setEasing(Easing.BOTH_CUBIC),

        unhook = function()
            visuals.freecam.stoper.unhook()
        end,
        
        event = event("override_view", "render.freecamera", {function(view)
            local parent = menu.visuals.freecam
            local self = visuals.freecam
    
            if (not info.me) then 
                return 
            end
    
            local bind, anim = parent.value:get_hotkey(), self.offAnim
            
            anim:setForward(bind)
    
            if anim:getBool() then 
                local eye = vector(client.eye_position())
    
                if not self.pos then
                    self.pos = vector(eye.x, eye.y, eye.z)
                    self.start_pos = self.pos
                end
                
                local angles = vector(client.camera_angles())
                
                local forward = 0
                local right = 0
                local up = 0
                
                if client.key_state(0x57) then forward = forward + 1 end
                if client.key_state(0x53) then forward = forward - 1 end
                if client.key_state(0x41) then right = right + 1 end
                if client.key_state(0x44) then right = right - 1 end
                if client.key_state(0x20) then up = up + 1 end
                if client.key_state(0x10) then up = up - 1 end
                
                local yaw_rad = math.rad(angles.y)
                local pitch_rad = math.rad(angles.x)
                
                local forward_dir = vector(math.cos(pitch_rad) * math.cos(yaw_rad), math.cos(pitch_rad) * math.sin(yaw_rad), -math.sin(pitch_rad))
                local right_dir = vector(-math.sin(yaw_rad), math.cos(yaw_rad), 0)
                local up_dir = vector(0, 0, 1)
                
                if (anim:finished()) then 
                    self.pos = self.pos + (forward_dir * forward + right_dir * right + up_dir * up) * parent.speed:get()
                else 
                    self.pos = self.start_pos:lerp(eye, anim:get())
                end
    
                self.x:animate(self.pos.x, 21)
                self.y:animate(self.pos.y, 21)
                self.z:animate(self.pos.z, 21)
    
                view.x = self.x:get()
                view.y = self.y:get()
                view.z = self.z:get()
    
                self.stoper.hook()
            else
                self.pos = nil
                self.start_pos = nil
                self.stoper.unhook()
            end
        end})
    },

    zoom = {
        anim = animate.new():setSpeed(240):setEasing(Easing.EASE_OUT_CIRC), -- @flag 1 @flag 2
        menu = menu.visuals.animate.value,

        event = event("override_view", "animate.zoom", {function(view) -- @flag menubeaty
            local ref = menu.visuals.animate

            visuals.zoom.anim:setForward(info.scoped and ref.value:get())

            if not (menu.visuals.menubeaty.value:get() and menuAnim:getBool()) then
                view.fov = refs.misc.fov:get() - visuals.zoom.anim:get() * ref.zoom:get()
            end
        end})
    },

    menubeaty = { -- @flag menubeaty
        menu = menu.visuals.menubeaty.value,
        opened = false,
        timer = timerutil.new(),
            
        event = event("paint", "render.menubeatufer", {function()
            local parent, self = menu.visuals.menubeaty, visuals.menubeaty
            
            if menuAnim:getBool() and not self.opened then
                self.timer:reset()
                self.opened = true
            end

            -- Фон
            if (menuAnim:getBool() and parent.back:get()) then
                round.draw(0, 0, round.w, round.h, 0, color.new(10, 10, 10):alpha(menuAnim:get() * 0.6))
            end

            if not menuAnim:getBool() then
                self.opened = false
            end
        end})
    },

    fakelag = {
        menu = menu.visuals.fakelag.value,
        timer = timerutil.new(),
        pos = nil, 
        x = infanimation.new():setEasing(Easing.BOTH_CUBIC),
        y = infanimation.new():setEasing(Easing.BOTH_CUBIC),
        ready = animate.new():setEasing(Easing.BOTH_CUBIC):setSpeed(500),

        event = event("paint", "render.fakelags", {function()
            local parent = menu.visuals.fakelag
            local self = visuals.fakelag

            if (not info.me) then 
                return end

            local origin = vector(entity.get_origin(info.me))
            local limit = refs.aa.fl.limit[1]:get()
            local ms = (limit / (1 / globals.tickinterval())) * 1000 -- Перевод в тики

            if (self.timer:passed(ms)) then 
                self.pos = origin
                
                self.timer:reset()
            end

            if (not self.pos) then 
                return end

            local x, y = renderer.world_to_screen(self.pos.x, self.pos.y, self.pos.z + 40)
            local xr, yr = renderer.world_to_screen(origin.x, origin.y, origin.z + 40)

            if x and y and xr and yr then -- Рендер
                local sped = parent.anim:get() and 20 or 0

                self.x:animate(x, sped)
                self.y:animate(y, sped)
                self.ready:setForward(info.velocity > 1 and not info.charged) -- Мы двигаемся и у нас нет эксплоита

                local colors = gradient:get_circle(1, color.accent, color.accent2, color.accent3, color.accent4)

                local clr, alpha = colors[1]:move(color.red, self.ready:reversed()),
                    parent.hide:get() and self.ready:get() or 1

                round.line(xr, yr, self.x:get(), self.y:get(), clr:alpha(alpha))

                if (info.debug) then  -- Только для дебага текст :3
                    local damage = math.abs(100 - math.floor(info.velocity / 2))
                    local text = font.new():get(2):flags("c")

                    text:text("-" .. damage .. " dmg"):render(self.x:get(), self.y:get() - 7, color.white:alpha(alpha))
                    text:text(ms .. "ms (" ..limit.."fl)"):render(self.x:get(), self.y:get() + 7, color.white:alpha(alpha))
                end
            end
        end})
    },

    position = {
        x = infanimation.new():setEasing(Easing.BOTH_CUBIC),
        y = infanimation.new():setEasing(Easing.BOTH_CUBIC),
        z = infanimation.new():setEasing(Easing.BOTH_CUBIC),
        
        update = function(self, view, speed)
            local freecam = menu.visuals.freecam.value:get() and menu.visuals.freecam.value:get_hotkey()

            if (not entity.is_alive(info.me) or freecam) then 
                return end

            local cam_ang = vector(client.camera_angles())
            local dist = refs.misc.thirdperson:get_hotkey() and cvar.cam_idealdist:get_float() or 0
                
            local yaw_rad = math.rad(cam_ang.y)
            local pitch_rad = math.rad(cam_ang.x)
            local direction = vector(math.cos(pitch_rad) * math.cos(yaw_rad), math.cos(pitch_rad) * math.sin(yaw_rad), -math.sin(pitch_rad))
                
            local lengthsqr = math.sqrt(direction.x ^ 2 + direction.y ^ 2 + direction.z ^ 2)
            direction.x = direction.x / lengthsqr; direction.y = direction.y / lengthsqr; direction.z = direction.z / lengthsqr
                
            local eye = vector(client.eye_position())
            local new_eye = vector(eye.x, eye.y, eye.z)
                
            local target = vector(new_eye.x - direction.x * dist, new_eye.y - direction.y * dist, new_eye.z - direction.z * dist)
            local fraction, idx = 1, -1
            fraction, idx = client.trace_line(idx, new_eye.x, new_eye.y, new_eye.z, target.x, target.y, target.z)
                
            local traced_dist = dist
            if fraction < 1 and idx == 0 then
                traced_dist = dist * fraction - 12.5
            end
                
            local target_x = new_eye.x - direction.x * traced_dist
            local target_y = new_eye.y - direction.y * traced_dist
            local target_z = new_eye.z - direction.z * traced_dist
            
            self.x:animate(target_x, speed)
            self.y:animate(target_y, speed)
            self.z:animate(target_z, speed + 5)
        
            view.x = self.x:get()
            view.y = self.y:get()

            -- Фикс фейкдака
            if (not (refs.rage.duck[1]:get() and not entity.in_air(info.me))) then 
                view.z = self.z:get()
            end
        end,

        menu = menu.visuals.animatepos.value,

        event = event("override_view", "animate.pos", {function(view)
            visuals.position:update(view, menu.visuals.animatepos.speed:get())
        end})
    },

    particles = {
        particle = {
            new = function(x, y, z, lifetime)
                return {
                    points = {{x = x, y = y, z = z}},
                    lifetime = lifetime or 1000,
                    max_lifetime = lifetime or 1000,
                    creation_time = globals.curtime(),
                    last_point_time = globals.curtime(),
                    hide = animate.new():setEasing(Easing.LINEAR):setSpeed(500),
                    
                    update = function(self, speed)
                        if globals.curtime() - self.last_point_time > speed then
                            local last_point = self.points[#self.points]
                            local random_dir = math.random(1, 3)
                            local distance = math.random(20, 50)
                            
                            local new_point = {x = last_point.x, y = last_point.y, z = last_point.z}
                            
                            if random_dir == 1 then
                                new_point.x = new_point.x + distance
                            elseif random_dir == 2 then
                                new_point.y = new_point.y + distance
                            else
                                new_point.z = new_point.z + distance
                            end
                            
                            table.insert(self.points, new_point)
                            self.last_point_time = globals.curtime()
                        end
                        
                        self.lifetime = self.max_lifetime - ((globals.curtime() - self.creation_time) * 1000)
                        return self.lifetime > 0
                    end,
                    
                    render = function(self)
                        self.hide:setForward(self.lifetime < 500)

                        local colors = gradient:get_circle(alpha, color.accent, color.accent2, color.accent3, color.accent4)

                        local alpha = self.hide:reversed()
                        if alpha < 0.1 then return end
                        
                        for i = 1, #self.points do
                            local point = self.points[i]
                            local screen_x, screen_y = renderer.world_to_screen(point.x, point.y, point.z)
                            local size = 4
                            
                            if screen_x and screen_y then
                                local point_size = size * (1.0 - (i-1) / #self.points)
                                local point_color = i > #self.points / 2 and colors[1] or colors[2]
                                round.draw(screen_x - size / 2, screen_y - size / 2, size, size, size / 2, point_color:alpha(alpha))

                                if i > 1 then
                                    local prev_point = self.points[i-1]
                                    local prev_screen_x, prev_screen_y = renderer.world_to_screen(prev_point.x, prev_point.y, prev_point.z)
                                    
                                    if prev_screen_x and prev_screen_y then
                                        round.line(prev_screen_x, prev_screen_y, screen_x, screen_y, point_color:alpha(alpha))

                                        -- Фон
                                        for offset = 1, 2 do
                                            round.line(prev_screen_x - offset, prev_screen_y - offset, screen_x - offset, screen_y - offset, point_color:alpha(alpha * 0.2))
                                            round.line(prev_screen_x + offset, prev_screen_y + offset, screen_x + offset, screen_y + offset, point_color:alpha(alpha * 0.2))
                                        end
                                    end
                                end
                            end
                        end
                    end
                }
            end
        },
    
        list = {},
        spawner = timerutil.new(),
        menu = menu.visuals.particles.value,
        
        spawn = function(x, y, z, lifetime)
            visuals.particles.list[#visuals.particles.list + 1] = 
                visuals.particles.particle.new(x, y, z, lifetime)
        end,
    
        event = event("paint", "particles", {function()
            local manager = visuals.particles

            if (manager.spawner:passed(500)) then 
                local eye = vector(client.eye_position())
                local random = math.random(-300, 300)
                local pos = vector(eye.x + random, eye.y + math.max(random, 0), eye.z + random)
    
                manager.spawn(pos.x, pos.y, pos.z, math.random(1000, 5000))
                manager.spawner:reset()
            end
            
            local i = 1
            while i <= #manager.list do
                local particle = manager.list[i]
                
                if particle.lifetime <= 0 then
                    for j = i, #manager.list - 1 do
                        manager.list[j] = manager.list[j + 1]
                    end
                    manager.list[#manager.list] = nil
                else
                    particle:update(0.5)
                    particle:render()
                    i = i + 1
                end
            end
        end})
    }, 

    esp = {
        menu = menu.visuals.esp.value,
        unhook = function() refs.vis.name[1]:set(true) end,
    
        event = event("paint", "render.esp", {function()
            local menu = menu.visuals.esp
            local flag = menu.font:get() == "Bold" and 2 or 3
            local font = font.new():get(flag):flags("c") -- @flag ref
            local r, g, b, a = refs.vis.name[1]:get_color()
    
            for player = 1, globals.maxplayers() do
                if player ~= info.me and entity.is_enemy(player) and entity.is_alive(player) then
                    local name = entity.get_player_name(player)
                    local x1, y1, x2, y2, alpha = entity.get_bounding_box(player)
                    local data = entity.get_esp_data(player)
                    
                    if alpha > 0 then
                        local width = x2 - x1
                        local height = y2 - y1

                        font:text(name):render(x1 + width / 2, y1 - 7, color.new(r, g, b, a * data.alpha))
                    end
                end
            end

            refs.vis.name[1]:override(false)
        end})
    },

    legbreaker = {
        menu = menu.visuals.legbreaker.value,

        event = event("pre_render", "animate.leg", {function()
            if (not info.alive) then 
                return end

            local parent = menu.visuals.legbreaker
            local mode = parent.mode:get()

            if (parent.static:get()) then
                entity.set_prop(info.me, "m_flPoseParameter", 1, 6) 
            end

            if (mode == lang("menu.vis.animleg.1")) then 
                refs.aa.other.legs[1]:override("Always slide")

                if globals.tickcount() % 4 > 1 then
					entity.set_prop(info.me, "m_flPoseParameter", 0, 0)
				end
            end

            if (mode == lang("menu.vis.animleg.2")) then
                refs.aa.other.legs[1]:override("Never slide")

                entity.set_prop(info.me, "m_flPoseParameter", math.random(0, 10) / 10, 6)
                entity.set_prop(info.me, "m_flPoseParameter", math.random(0, 10) / 10, 3)
                entity.set_prop(info.me, "m_flPoseParameter", math.random(0, 10) / 10, 10)
                entity.set_prop(info.me, "m_flPoseParameter", math.random(0, 10) / 10, 9)
            end
        end})
    },

    interface = {
        menu = menu.visuals.interface.value,

        keybinds = interfaceUI.new():name(lang("menu.vis.elm.binds")):pos(1090, 440):dragging(),
        speclist = interfaceUI.new():name(lang("menu.vis.elm.spectators")):pos(1150, 540):dragging(),
        watermark = interfaceUI.new():name(lang("menu.vis.elm.water")):pos(20, 20):dragging(),
        notify = interfaceUI.new():name(lang("menu.vis.elm.notify")):pos(round.w / 2.105, round.h / 1.4):dragging(),
        damage = interfaceUI.new():name(lang("menu.vis.elm.dmg")):pos(round.w / 2 + 10, round.h / 2 + 10):dragging(),
        cross = interfaceUI.new():name(lang("menu.vis.elm.cross")):pos(round.w / 2 - 44, round.h / 2 + 40):dragging(),
        arrows = interfaceUI.new():name(lang("menu.vis.elm.arrows")):pos(round.w / 2 + 10, round.h / 2):dragging(),
        island = interfaceUI.new():name(lang("menu.vis.elm.island")):pos(1455, 1455):dragging(),

        circle = infanimation.new(), 
        
        event = event("paint", "hud", {LPH_JIT_MAX(function()
            menuAnim:setForward(pui.menu_open)
        
            -- Анимки для элементов
            local des = menu.visuals.interface.design
        
            outlAnim:setForward(des:get(lang("menu.vis.des.el1")))
            blurAnim:setForward(des:get(lang("menu.vis.des.el2")))
            glowAnim:setForward(des:get(lang("menu.vis.des.el3")))
        
            -- Для градиента :3
            local circl = visuals.interface.circle
            circl:animate(globals.curtime(), 50)
        
            -- Рендеррим элементы;
            for _, element in ipairs(ui_elements) do
                element.show:setForward(menu.visuals.interface.elements:get(element.name))
        
                if element.show:getBool() then 
                    element:render()
                end
            end
        end)})
    }
}

local hud = visuals.interface

-- Ватермарк
hud.watermark.elements = {
    [lang("menu.vis.wat.1")] = {  -- Имя
        anim = animate.new():setSpeed(300):setEasing(Easing.BOTH_CUBIC),

        render = function(self, x, y, alpha)
            local font = font.new():get(1)
            local white = color.white:alpha(alpha)

            if (info.me) then
                local steam = entity.get_steam64(info.me)
                local avatar = images.get_steam_avatar(steam)

                if not (steam == nil or avatar == nil) then
                    local texture = renderer.load_rgba(avatar.contents, avatar.width, avatar.height)
                    round.texture(texture, x, y - 1, 14, white, "f", 3, color.back:alpha(alpha))
                end
            end

            font:text(info.name):render(x + 19, y, white)
        end,

        width = function(self) return font.new():get(1):text(info.name).width + 19 end
    },

    [lang("menu.vis.wat.3")] = {  -- Время
        anim = animate.new():setSpeed(300):setEasing(Easing.BOTH_CUBIC),

        render = function(self, x, y, alpha)
            local hours, minutes = client.system_time()
            local time, day = string.format("%02d:%02d", hours, minutes), font.new():get(1):text(math.day())
            local font = font.new():get(1)
        
            local white = color.white:alpha(alpha)

            -- День
            day:render(x, y, white:darker(100))

            -- Время
            font:text(time):render(x + day.width + 2, y, white)
        end,

        width = function(self) return 2 + font.new():get(1):text(math.day()..string.format("%02d:%02d", math.calendar.hours(), math.calendar.minutes())).width end
    },

    [lang("menu.vis.wat.4")] = {
        anim = animate.new():setSpeed(300):setEasing(Easing.BOTH_CUBIC),

        render = function(self, x, y, alpha)
            local font = font.new():get(1)
        
            local white = color.white:alpha(alpha)
            
            -- Обновляем фпс
            if (globals.curtime() % 1 > 0.95) then 
                self.fps = int(1 / globals.frametime() + 0.5)
            end

            font:text("fps:"):render(x, y, white:darker(100))

            local fps = int(self.fpsa:get())

            font:text(fps):render(x + 18, y, white)

            -- Ставим анимку
            self.fpsa:animate(self.fps, 80)
        end,

        width = function(self) return 18 + font.new():get(1):text(int(self.fpsa:get())).width end
    },

    [lang("menu.vis.wat.2")] = {  -- Пинг
        anim = animate.new():setSpeed(300):setEasing(Easing.BOTH_CUBIC),

        render = function(self, x, y, alpha)
            local real = int(client.latency() * 1000)
            local font = font.new():get(1)
        
            local white = color.white:alpha(alpha)

            local pings = { 75, 150, 300, 450, 600, 5000 }
            local size = 11;

            for i = 0, 2 do
                local bar = math.clamp(alpha * 3 - i, 0, 1)
                
                round.draw(x + 4 * i, y + 18 - size, 3, size - 6, 1, white:alphen((real <= pings[5-i*2] and globals.curtime() % 6 <= 5) and 0.5 + 0.5 * bar or 0.5))
                size = size + 3;
            end

            font:text(real .. "ms"):render(x + 15, y, white)
        end,

        width = function(self) return font.new():get(1):text(math.floor(client.latency() * 1000) .. "ms").width + 15 end
    }
}

hud.watermark.width = 10
hud.watermark.fps = 400
hud.watermark.fpsa = infanimation.new()
hud.watermark.render = function(self) -- @flag 8
    local back, white = color.back:alpha(self.show:get()),
        color.white:alpha(self.show:get())

    local x, y = self.x, self.y

    local h = 26

    local title = font.new():get(1):text("Ethereal")
    local modes = menu.visuals.interface.water:get()

    round.side(x, y, self.width - 53, h, title.width + 12, 4, back, self.show:get()) -- 53
    self.rect(x, y, self.width, h, 4, self.show:get())

    font.render(x + 6, y + 7, white, title)

    local offX = title.width + 18

    for name, element in pairs(self.elements) do
        element.anim:setForward(table.contains(modes, name))
        
        if element.anim:getBool() then
            element.render(self, x + offX, y + 7, self.show:get() * element.anim:get())

            offX = offX + (element.width(self) + 6) * element.anim:get()
        end
    end

    self.width = offX
    self:update(self.width, h)
end

local keeys = {
    Bind.new("DoubleTap"):ref({refs.rage.dotap.val[1], true}),
    Bind.new("HideShots"):ref({refs.aa.other.osaa[1], true}),
    Bind.new("Freestand"):ref({refs.aa.angles.freestand, true}),
    
    Bind.new("Minimum damage"):ref({refs.rage.damage.ovr[1], true}):value(function() 
        return refs.rage.damage.ovr[2]:get() 
    end),

    Bind.new("Defensive"):ref(function()
        local data = antiaim.data.defensive

        return data.enable ~= nil and data.enable:get() and data.work.value:get(lang("menu.aa.def.work.3")) and data.work.bind:get_hotkey()
    end),

    Bind.new("Manual"):ref(function()
        local manual = antiaim.manuals:get() 

        return manual and manual.deg
    end):value(function() 
        local manual = antiaim.manuals:get()

        if manual and manual.name then
            return manual.name:sub(1,1):upper() .. manual.name:sub(2)
        end

        return nil
    end),

    Bind.new("Peek-Assist"):ref(function()
        local parent = menu.combat.utils.aipeek

        return parent.value:get() and parent.value:get_hotkey() and not parent.hide:get()
    end),

    Bind.new("SPoint"):ref({refs.rage.safe[1], false}):value("Fast"),
    Bind.new("Body"):ref({refs.rage.baim[1], false}):value("Prefer"),
    Bind.new("EdgeYaw"):ref({menu.combat.aa.binds.edge, true}),

    Bind.new("ФорсДефенсив"):ref(function()
        local rf = info.debug and menu.other.dev.force_defensive or nil

        return info.debug and (rf:get() and rf:get_hotkey())
    end),

    Bind.new("FreeCamera"):ref({menu.visuals.freecam.value, true}),

    Bind.new(client.ru() and "Экстраполяция" or "Extrapolate"):ref({menu.combat.utils.extrapolate, true})
}

-- Бинды
hud.keybinds.hide = animate.new():setEasing(Easing.BOTH_SINE):setSpeed(200)
hud.keybinds.onewidth = animate.new():setEasing(Easing.BOTH_SINE):setSpeed(350)
hud.keybinds.width = infanimation.new():setEasing(Easing.BOTH_SINE)
hud.keybinds.was=false

hud.keybinds.render = function(self)
    local alpha = self.show:get() * self.hide:reversed()
    local active = {}
    
    local back, white = color.back:alpha(alpha), 
        color.white:alpha(alpha)

    local title = font.new():get(1):text(lang("menu.vis.elm.binds"))

    local x, y = self.x, self.y
    local w, h = title.width + 33, 23
    local wfinal = int(math.interpolate(w, self.width:get(), self.onewidth:get()))
    
    -- Подсказка
    if (menuAnim:getBool()) then
        local text, anim = client.ru() and "ПКМ - выкл/вкл. одну длину" or "RMB - off/on. one width", menuAnim:get()
        
        local short,shorten = font.new():get(1):flags("c"):text(text), white:alphen(anim)

        font.render(x + wfinal / 2, y - 10 * alpha, shorten, short)
        -- round.draw(x, y, int(self.width:get()), h, 4, back:alphen(0.5 * anim * self.onewidth:reversed()))

        local press = client.key_state(0x02) and math.hovered(x, y, wfinal, h)
    
        if press and not self.was then
            self.onewidth:setForward(not self.onewidth:getBool())
        end
        
        self.was = press
    end

    -- Головка
    local icon = renderer.load_svg("<svg width=\"17\" height=\"17\" viewBox=\"0 0 22 22\" fill=\"none\"><path fill-rule=\"evenodd\" clip-rule=\"evenodd\" fill=\"#fff\" d=\"M22 10L22 9.93418C22.0001 9.04769 22.0001 8.28387 21.9179 7.67221C21.8297 7.0167 21.631 6.38835 21.1213 5.87869C20.6117 5.36902 19.9833 5.17028 19.3278 5.08215C18.7161 4.99991 17.9523 4.99995 17.0658 5L17 5.00001L6.93418 5C6.04769 4.99995 5.28388 4.99991 4.67222 5.08215C4.0167 5.17028 3.38835 5.36902 2.87869 5.87868C2.36902 6.38835 2.17028 7.0167 2.08215 7.67221C1.99991 8.28387 1.99995 9.04769 2 9.93418V9.9342V14.0658V14.0658C1.99995 14.9523 1.99991 15.7161 2.08215 16.3278C2.17028 16.9833 2.36902 17.6117 2.87869 18.1213C3.38835 18.631 4.0167 18.8297 4.67222 18.9179C5.28388 19.0001 6.04769 19.0001 6.93418 19H17.0658C17.9523 19.0001 18.7161 19.0001 19.3278 18.9179C19.9833 18.8297 20.6117 18.631 21.1213 18.1213C21.631 17.6117 21.8297 16.9833 21.9179 16.3278C22.0001 15.7161 22.0001 14.9523 22 14.0658L22 10ZM14 15C14.5523 15 15 14.5523 15 14C15 13.4477 14.5523 13 14 13H10C9.44772 13 9 13.4477 9 14C9 14.5523 9.44772 15 10 15H14ZM17.5 9C18.0523 9 18.5 9.44772 18.5 10V10.01C18.5 10.5623 18.0523 11.01 17.5 11.01C16.9477 11.01 16.5 10.5623 16.5 10.01V10C16.5 9.44772 16.9477 9 17.5 9ZM15 9.99C15 9.43772 14.5523 8.99 14 8.99C13.4477 8.99 13 9.43772 13 9.99V10C13 10.5523 13.4477 11 14 11C14.5523 11 15 10.5523 15 10V9.99ZM17.5 12.99C18.0523 12.99 18.5 13.4377 18.5 13.99V14C18.5 14.5523 18.0523 15 17.5 15C16.9477 15 16.5 14.5523 16.5 14V13.99C16.5 13.4377 16.9477 12.99 17.5 12.99ZM7.5 14C7.5 13.4477 7.05229 13 6.5 13C5.94772 13 5.5 13.4477 5.5 14V14.01C5.5 14.5623 5.94772 15.01 6.5 15.01C7.05229 15.01 7.5 14.5623 7.5 14.01V14ZM10 9C10.5523 9 11 9.44772 11 10V10.01C11 10.5623 10.5523 11.01 10 11.01C9.44772 11.01 9 10.5623 9 10.01V10C9 9.44772 9.44772 9 10 9ZM7.5 10C7.5 9.44772 7.05229 9 6.5 9C5.94772 9 5.5 9.44772 5.5 10V10.01C5.5 10.5623 5.94772 11.01 6.5 11.01C7.05229 11.01 7.5 10.5623 7.5 10.01V10Z\"/></svg>", 
        16, 16)

    round.draw(x, y, wfinal, h, 4, back)
    self.rect(x, y, wfinal, h, 4, alpha)

    round.texture(icon, x + 4, y + 3, 16, white)

    local cw = math.max(wfinal/2 - 5, title.width + 2 - (client.ru() and 8 or 0))

    font.render(x + cw, y + 5, white, title)

    local offset = y + h + 2

    for _, bind in ipairs(keeys) do
        bind:update()
        
        if bind.anim:getBool() then
            table.insert(active, bind)
            
            local name = font.new():get(1):text(bind.name)
            local animate = alpha * bind.anim:get()
            local back, white = back:alpha(animate), white:alpha(animate)
            local Y, H, W = offset - 20 * bind.anim:reversed(), h - 1, int(math.interpolate(name.width + 11, self.width:get() - 26, self.onewidth:get()))

            round.side(x, Y, W + 1, H, 26, 4, back, animate, true); 
            self.rect(x, Y, W + 27, H, 4, animate)
            name:render(x + 32, Y + 5, white, name)

            --if true then -- Тумблер
                local anim = bind.animsec:get()

                round.draw(x + 5, Y + 6, 16, 10, 4, back:move(white, anim))

                if (anim < 1) then 
                    round.outline(x + 5, Y + 6, 16, 10, white, 4, 1)
                end

                round.draw(x + 7 + (6 * anim), Y + 8, 6, 6, 3, white:move(back, anim))
            --end

            if bind.number then -- Головка #2
                local value = font.new():get(1):text(bind.number)
                round.blur(x + W + 30, Y, value.width + 10, H, back:alpha(0.5 * animate), 4, animate * 0.75); 
                self.rect(x + W + 30, Y, value.width + 10, H, 4, animate)

                value:render(x + W + 35, Y + 5, white, value)
            end

            w = math.max(w, name.width + 37)
            self.width:animate(w, 30)

            offset = offset + H * animate + 2
        end
    end

    self.hide:setForward(#active == 0 and not pui.menu_open)
    self:update(wfinal, h)
end

-- Спеклист
hud.speclist.list = {}
hud.speclist.hide = animate.new():setEasing(Easing.BOTH_SINE):setSpeed(200)
hud.keybinds.onewidth = animate.new():setEasing(Easing.BOTH_SINE):setSpeed(350)
hud.keybinds.width = infanimation.new():setEasing(Easing.BOTH_SINE)
hud.keybinds.was=false

hud.speclist.render = function(self)
    local alpha = self.show:get() * self.hide:reversed()
    
    local back, white = color.back:alpha(alpha), 
        color.white:alpha(alpha)
    local x, y = self.x, self.y
    local w, h = 55, 23; 
    
    local title = font.new():get(1):text(client.ru() and "Наблюдатели" or "Spectators")

    round.draw(x, y, title.width + 10, h, 4, back); 
    self.rect(x, y, title.width + 10, h, 4, alpha)

    font.render(x + 5, y + 5, white, title)

    local offset = y + h + 2

    -- Сборка инфы кто спекает
    local target = entity.get_prop(info.me, "m_hObserverTarget")
    local obs_mode = entity.get_prop(info.me, "m_iObserverMode")
    local ent = (target and (obs_mode == 4 or obs_mode == 5)) and target or info.me

    -- Чтобы не заполнялось одним и тем же типом
    for i = #self.list, 1, -1 do
        self.list[i] = nil
    end

    for player = 1, globals.maxplayers() do
        if not entity.is_alive(player) and player ~= info.me then
            local target = entity.get_prop(player, "m_hObserverTarget")
            local mode = entity.get_prop(player, "m_iObserverMode")
            
            local is_spectating_me = target and target == ent and (mode == 4 or mode == 5)
            
            if is_spectating_me then
                self.list[#self.list + 1] = {
                    player = player,
                    name = entity.get_player_name(player),
                    spectate = is_spectating_me, 
                    show = animate.new():setSpeed(200):setEasing(Easing.BOTH_CUBIC)
                }
            end
        end
    end

    -- Рендер
    for _, spec in ipairs(self.list) do
        spec.show:setForward(spec.spectate)

        if (spec.show:getBool()) then 
            local name = font.new():get(1):text(spec.name)
            local animate = alpha * spec.show:get()
            local back, white = back:alpha(animate), white:alpha(animate)
            local X, H = x - 10 * spec.show:reversed(), h - 1

            round.side(X, offset, name.width + 11, H, 22, 4, back, animate, true); 
            self.rect(X, offset, name.width + 33, H, 4, animate)
            name:render(X + 28, offset + 5, white, name)

            -- Парт с аватаркой
            local steam = entity.get_steam64(spec.player)
            local avatar = images.get_steam_avatar(steam)

            if not (steam == nil or avatar == nil) then
                local texture = renderer.load_rgba(avatar.contents, avatar.width, avatar.height)
                round.texture(texture, X + 4, offset + 4, 14, white, "f", 3, back)
            end

            offset = offset + H * animate + 2
        end
    end

    self.hide:setForward(#self.list == 0 and not pui.menu_open)
    self:update(title.width + 10, h)
end

-- Уведомления
hud.notify.list = {}

hud.notify.create = function(message, type)
    local notification = {
        message = message,
        type = type or "info",
        creation_time = globals.curtime(),
        lifetime = 3400,
        anim = animate.new():setSpeed(300):setEasing(Easing.BOTH_CUBIC),
        animY = 0
    }

    table.insert(hud.notify.list, notification)
    
    return notification
end

hud.notify.logic = function(self)
    for i = #self.list, 1, -1 do
        local notify = self.list[i]
        local alive = (globals.curtime() - notify.creation_time) * 1000

        if alive > notify.lifetime then
            notify.anim:setForward(false)
            
            if notify.anim:finished(false) then
                table.remove(self.list, i)
            end
        else
            notify.anim:setForward(true)
        end
    end
end

hud.notify.smallicons = function(type, x, y, alpha)
    if (type == "info") then 
        round.draw(x, y, 14, 14, 6, color.new(43, 114, 201):alpha(alpha))
        round.draw(x + 5, y + 3, 4, 4, 1, color.new(255, 255,255):alpha(alpha))
        round.draw(x + 5, y + 8, 4, 7, 1, color.new(255, 255,255):alpha(alpha))
    end

    if (type == "success") then 
        round.draw(x, y, 14, 14, 6, color.green:darker(120):alpha(alpha))
        
        for offset = 0, 1 do
            round.line(x + 3 + offset, y + 7, x + 7 + offset, y + 11, color.new(255, 255, 255):alpha(alpha), 1)
            round.line(x + 7 - offset, y + 11, x + 10 - offset, y + 3, color.new(255, 255, 255):alpha(alpha), 1)
        end
    end

    if (type == "error") then 
        round.draw(x, y, 14, 14, 6, color.red:darker(120):alpha(alpha))
        
        for offset = 0, 1 do
            round.line(x + 3 + offset, y + 3, x + 9 + offset, y + 11, color.new(255, 255, 255):alpha(alpha), 1)
            round.line(x + 3 + offset, y + 11, x + 9 + offset, y + 3, color.new(255, 255, 255):alpha(alpha), 1)
        end
    end
end

--[[ типы нотифаек
 * success
 * error
 * info
]]

hud.notify.indexp = 1
hud.notify.timerp = timerutil.new()
hud.notify.preview = animate.new():setEasing(Easing.BOTH_CUBIC):setSpeed(300)
hud.notify.render = function(self)
    self:logic()

    local spacing = 27
    local padd, height = 12, 24
    local origX, origY = self.x + 38, self.y

    -- Рендер основы
    for i, notify in ipairs(self.list) do
        local alpha = notify.anim:get() * self.show:get() * self.preview:reversed()
        local back, white = color.back:alpha(alpha), 
            color.white:alpha(alpha)

        notify.animY = math.lerp(notify.animY, (i - 1) * spacing * alpha, 20)

        if alpha > 0.1 then
            local font = font.new():get(1):flags("c"):text(notify.message)

            local x, y = origX - font.width / 2 - padd / 2, 
                origY + (12 * alpha) + notify.animY

            --round.side(x, y - height / 2, font.width + padd, height, height, 4, back, alpha, true)

            round.blur(x, y - height / 2, font.width + padd + height, height, back:alpha(0.5 * alpha), 4, alpha); 

            self.rect(x, y - height / 2, font.width + padd + height, height, 4, alpha)
            self.smallicons(notify.type, x + 5, y - 7, alpha)

            font:render(origX + height, y, white)
        end
    end

    -- превью -- @flag 12
    local types = { "info", "success", "error" }

    self.preview:setForward(#self.list == 0)

    local alpha = self.preview:get() * self.show:get() * menuAnim:get()
    local offst = math.min(self.timerp:get() / 300, 1)

    if alpha > 0.1 then 
        if (self.timerp:passed(3500)) then
            self.indexp = math.addp(self.indexp, 1, 3)
            self.timerp:reset()
        end
        
        local font = font.new():get(1):flags("c"):text(client.ru() and "Я - Пример уведомления!" or "Example - Alert")
        local x, y = origX - font.width / 2 - padd / 2, 
            origY + (12 * alpha)

        local back, white = color.back:alpha(alpha), 
            color.white:alpha(alpha)

        --round.side(x, y - height / 2, font.width + padd, height, height, 4, back, alpha, true)

        round.blur(x, y - height / 2, font.width + padd + height, height, back:alpha(0.5 * alpha), 4, alpha); 

        self.rect(x, y - height / 2, font.width + padd + height, height, 4, alpha)
        self.smallicons(types[self.indexp], x + 5, y - 7 - ((1-offst) * 10), offst * alpha)

        font:render(origX + height, y, white)
    end

    self:update(100, height)
end

-- Дамаг
hud.damage.alpha = animate.new():setEasing(Easing.BOTH_SINE):setSpeed(250)
hud.damage.anim = infanimation.new():setEasing(Easing.BOTH_SINE)
hud.damage.get = function(self)
    local ref = refs.rage
    local damage = ref.damage.val[1]:get()

    if ref.damage.ovr[1]:get_hotkey() then 
        damage = ref.damage.ovr[2]:get()
    end

    self.alpha:setForward(not ref.damage.ovr[1]:get_hotkey())
    self.anim:animate(damage, 25)

    return math.floor(self.anim:get() + 0.1)
end

hud.damage.render = function(self)
    local x, y = self.x, self.y

    local white = color.white:alpha(self.show:get() - self.alpha:get() * 0.5)
    local damage = font.new():get(1):text(self:get())

    damage:render(x - 1, y - 3, white)
    self:update(damage.width - 2, 7, true)
end

-- Индикатор (прицельный и нет)
hud.cross.charge = animate.new():setSpeed(200):setEasing(Easing.BOTH_SINE)
hud.cross.centered = animate.new():setSpeed(350):setEasing(Easing.BOTH_SINE)
hud.cross.scope = animate.new():setSpeed(300):setEasing(Easing.BOTH_CUBIC)

hud.cross.render = function(self)
    local w, padd = 80, 5
    local x, y, alpha = self.x + w / 2 + padd, self.y + 3 + padd, self.show:get()
    local parent = menu.visuals.interface

    -- Вызываем с начала, чтобы не перекрывался текст (iq bypass)
    self:update(w + padd * 2-2, 25)

    local colors = gradient:get_circle(alpha, color.accent, color.accent2, color.accent3, color.accent4)

    -- Текст
    local prefix = parent.versionind:get() and (info.debug and " debug" or " stable") or ""
    local title = parent.gradientind:get() and "Etherealing" .. prefix or "Ethe"..colors[1]:pref().."Realing" .. colors[2]:pref() .. prefix

    local white = color.white:alpha(self.show:get())
    local text = font.new():get(2):flags("c"):text(title)

    if (parent.gradientind:get()) then
        text:colored(colors[1], colors[2], colors[3], colors[4])
    end

    local offX = self.scope:get() * (10 + text.width / 2)

    text:render(x +offX, y - 3, white)

    -- Размытие
    round.blur(x - text.width/2 + offX, y - 8, text.width, 13, nil, nil, self.show:get())

    -- Ставим анимки
    self.charge:setForward(not info.charged)
    self.centered:setForward(entity.is_alive(info.me) and x == round.w / 2 + 1 and y < round.h * 0.65 and y > round.h * 0.45 and self.show:finished()) -- В центре и не слишком низко
    self.scope:setForward(self.centered:finished() and info.scoped)

    -- Текст стейтов
    if (self.centered:getBool()) then
        local state = "- "..state.get().." -"

        local text = font.new():get(2):flags("c"):text(state)

        local offX = self.scope:get() * (10 + text.width / 2)

        text:render(x + offX, y + 10 * self.centered:get(), white:alphen(self.centered:get()))

        -- Бинды
        local offset = y + 18 * self.centered:get()

        for _, bind in ipairs(keeys) do
            bind:update()
            
            -- Ставим цвет для дтшки
            if bind.name:find("ouble") then 
                bind.color = color.white:move(color.red:darker(100), self.charge:get())
            end

            -- Основа
            if bind.anim:getBool() then
                local orig = (parent.shortenind:get() and bind:short() or bind.name) .. (bind.number and " ("..bind.number..")" or "")
                local name = font.new():get(2):flags("c"):text(orig:lower()) -- short

                local animate = alpha * bind.anim:get() * self.centered:get()

                local bindcolor = bind.color and bind.color or color.white
                local white = bindcolor:alpha(animate)

                local X = x - 8 * bind.anim:reversed() + self.scope:get() * (10 + name.width / 2)

                name:render(X, offset + 5, white)


                offset = offset + 12 * animate
            end
        end
    end
end

-- Дайнамик айленд (ios styleeeed) @flag островок 
local island = hud.island

island.alive = animate.new():setEasing(Easing.SUPER_EASE_OUT_BACK):setSpeed(500)
island.width = infanimation.new():setEasing(Easing.BOTH_SINE)
island.alpha = animate.new():setEasing(Easing.BOTH_SINE):setSpeed(300)
island.timer = timerutil.new()
island.text = nil
island.icon = nil
island.ms = -1

island.push = function(self, text, ms, icon)
    self.text = text
    self.icon = icon
    self.timer:reset()
    self.ms = ms or 2
    self.alpha:setForward(false)
end

island.render = function(self)
    local display = info.game
    
    if self.text and not self.timer:passed((self.ms or 2) * 1000) then
        display = self.text
        self.alpha:setForward(true)
    else
        self.alpha:setForward(true)
        self.text = nil
        self.icon = "avatar"
    end

    local title = font.new():get(1):flags("c"):text(display)
    local alpha, alive = self.show:get() * self.alive:getM(), entity.is_alive(info.me)
    local back, white = color.back:alpha(alpha), color.white:alpha(alpha)

    self.alive:setForward(alive)

    if (alpha < 0.1) then return end 

    local offText = self.icon and 18 or 0

    local mathwidth = title.width + 14 + offText
    local hudpos = cvar.cl_hud_playercount_pos:get_int()
    local x, y = round.w / 2, (hudpos == 1 and 20 or round.h - 35)-- * alpha * self.alive:get()

    local width = math.floor(self.width:get())

    -- Основа
    local alpha_val = self.alpha:get() * alpha
    
    round.draw(x - width / 2, y - 5, width, 24, 9, back)
    self.rect(x - width / 2, y - 5, width, 24, 9, alpha)
    title:render(x + offText / 2, y + 7, white:alpha(alpha_val))

    self.width:animate(mathwidth, 30)

    -- Иконка
    if self.icon then
        if self.icon == "avatar" and info.me and alive then
            -- Аватарка
            local steam = entity.get_steam64(info.me)
            local avatar = images.get_steam_avatar(steam)
            
            if (avatar) then
                local texture = renderer.load_rgba(avatar.contents, avatar.width, avatar.height)
                round.texture(texture, x - width / 2 + 5 * alpha_val, y, 14, white:alpha(alpha_val), "f", 4, back:alpha(alpha_val))
            end
        else
            -- (success/error/info)
            hud.notify.smallicons(self.icon, x - width / 2 + 5 * alpha_val, y, alpha_val)
        end
    end

    local off = 15

    -- Левая часть
    local time = font.new():get(1):text(string.format("%02d:%02d", math.calendar.hours(), math.calendar.minutes()))
    time:render(x - width/2 - time.width - off, y + 1, white:alpha(alpha * 255))

    -- Правая часть
    local ping = font.new():get(1):text(math.floor(client.latency() * 1000) .. " ms")
    ping:render(x + width/2 + off, y + 1, white:alpha(alpha * 255))
end

hud.arrows.left = animate.new():setEasing(Easing.BOTH_SINE):setSpeed(300)
hud.arrows.right = animate.new():setEasing(Easing.BOTH_SINE):setSpeed(300)

hud.arrows.render = function(self)
    local x, y = self.x, self.y
    local manual = antiaim.manuals:get()

    -- Ставим анимации
    self.left:setForward(manual and manual.deg == 90)
    self.right:setForward(manual and manual.deg == -90)

    -- Основа
    -- ,.-__-.,
end


-- Добавляем виджеты
table.insertAll(ui_elements, {hud.keybinds, hud.speclist, hud.watermark, hud.notify, hud.damage, hud.island, hud.cross})


-- привет! научишь хвх?
local welcomer = client.ru() and "Приветствуем, " .. info.name .. ", это " .. data.load .. " запуск" or 
    "Hello, " .. info.name .. ", this " .. data.load .. " load"

island:push(welcomer, 8, "success")


alert = {
    new = function(msg, type)
        hud.notify.create(msg, type or "info")

        -- Синхронизируем с островком
        island:push(msg, 3, type)
    end,

    console = function(parts)
        local colors = gradient:get_circle(1, color.accent, color.accent2, color.accent3, color.accent4)
        local r, g, b = colors[1]:super() -- color.accent:super()

        local rock = font.new():text("Ethereal -> "):colored(colors[1], colors[2], colors[3], colors[4]):console()

        rock:render()

        for _, part in ipairs(parts) do
            if part ~= nil then
                if type(part[1]) == "table" then
                    for _, p in ipairs(part) do
                        local text = p[1] or ""
                        local r, g, b

                        if p[2] then 
                            r, g, b = color.accent:super()
                        else
                            r, g, b = color.white:super()
                        end

                        client.color_log(r, g, b, text .. "\0")
                    end
                else
                    local text = part[1] or ""
                    local r, g, b

                    if part[2] then 
                        r, g, b = color.accent:super()
                    else
                        r, g, b = color.white:super()
                    end

                    client.color_log(r, g, b, text .. "\0")
                end
            end
        end
        client.color_log(255, 255, 255, "\n")
    end
}

alert.combo = function(msg, type) 
    alert.new(msg, type)
    alert.console({{msg}})
end

-- Остальные функции (логи, еще чето...)
local hitboxes = {[0] = 'body', 'head', 'chest', 'stomach', 'left arm', 'right arm', 'left leg', 'right leg', 'neck', '?', 'gear'}

visuals.loggaim = {
    menu = menu.visuals.logging.value,
        
    event = event("aim_hit", "logging.hit", {function(event)
        local menu = menu.visuals.logging

        if (not menu.combat:get("Hit")) then return end

        local target = entity.get_player_name(event.target)
        local hitbox = hitboxes[event.hitgroup] or "body"
        local hp = math.max(0, entity.get_prop(event.target, 'm_iHealth'))
        local bt = globals.tickcount() - event.tick
        local hc = math.floor(event.hit_chance)
        local killed = hp == 0

        if (menu.mode:get(lang("menu.vis.logging.1"))) then 
            alert.new((killed and "Killed " or "Hit ") 
                .. target .. (not killed and " to " .. hitbox .. " for " .. event.damage or ""), killed and "success" or "info")
        end

        if (menu.mode:get(lang("menu.vis.logging.2"))) then 
            alert.console({
                {killed and "killed " or "hit "}, {target, true}, 
                not killed and { {" to "}, {hitbox, true}, {" for "}, {event.damage, true} } or nil, {" ("},
                not killed and {hp.."hp, ", true} or {""}, 
                {bt.."bt, ", true}, {hc.."% hc", true}, {")"}
            })
        end
    end})
}

visuals.loggmiss = {
    menu = menu.visuals.logging.value,
        
    event = event("aim_miss", "logging.miss", {function(event)
        local menu = menu.visuals.logging

        if (not menu.combat:get("Miss")) then return end

        local target = entity.get_player_name(event.target)
        local hitbox = hitboxes[event.hitgroup] or "body"
        local hp = math.max(0, entity.get_prop(event.target, 'm_iHealth'))
        local bt = globals.tickcount() - event.tick
        local hc = math.floor(event.hit_chance)
        local reason = event.reason

        if (menu.mode:get(lang("menu.vis.logging.1"))) then 
            alert.new("Missed " .. target .. " in " .. hitbox .. " due to " .. reason, "error")
        end

        if (menu.mode:get(lang("menu.vis.logging.2"))) then 
            alert.console({
                {"missed "}, {target, true}, {" in "}, {hitbox, true}, {" due to "}, {reason, true}, {" ("},
                {hp.."hp, ", true}, 
                {bt.."bt, ", true}, 
                {hc.."% hc", true}, {")"}
            })
        end
    end})
}

for name, module in pairs(visuals) do
    if module.event and module.menu then
        module.event:set(module.menu, module.unhook and module.unhook or nil)
    end
end

-- @flag misccc
other = {
    clantag = {
        list = { "",
            "e",
            "eT",
            "eth",
            "etHe",
            "ether",
            "eth3re",
            "ether$a",
            "eThereal", "ethereal", "3there4l", 
            "ethere4",
            "et$ere",
            "ether",
            "ethE",
            "eTh",
            "et",
            "e", "",
        }, last = 0,

        menu = menu.other.clantag.value,

        event = event("net_update_end", "other.clantag", {function()
            if (menu.other.clantag.mode:get() == lang("menu.misc.clantag.1")) then
                local current = math.floor(globals.curtime() * 2) % #other.clantag.list + 1
        
                if current == other.clantag.last then
                    return
                end
        
                other.clantag.last = current
        
                client.set_clan_tag(other.clantag.list[current])
            else 
                client.set_clan_tag("etреальн0")
            end

            refs.misc.clantag:override(false)
            refs.misc.clantag:set_enabled(false)
        end}),

        unhook = function() 
            client.delay_call(0.3, function() client.set_clan_tag() end) -- фикс бага кста с дилеем
            refs.misc.clantag:set_enabled(true)
            refs.misc.clantag:override() 
        end
    },

    trashtalk = {
        phrases = {
            ["kill"] = {
                {"ethereal делает все киллы реальными", "кроме твоей матери онаж в мыслях"},
                {"discord.gg/rc3mr7rBW6 мб купишь", "точно ты же нищий бомж"},
                {"реалики лучше твоих ангелков...", "у тебя еще кряк ангелвингс ФЫЗФВЗХЫВФЫЗВФЫХ"},
                {"отключил интерполяцию и убил %", "% так ты даже не знаешь что такое интерполяция"}, 
                {"1", "бомж ты куда"}, 
                {"легенда", "я и моя луа", "а ты хуесос"},
                {"хуйца пососал %", "молодец"},
                {"я смотрю ты не умеешь аа настраивать", "продолжай в том же духе"},
                {"ты досихпор с фришкой бегаешь", "ебаный бомж"},
                {"я хз вообще как ты в игру зашел", "ты же даже по кнопкам не попадаешь"}, 
                {"ты знаешь как открывать консоль с игре? %", "видимо нет "},
                {"ФХЫВЗВФЫЗВФЫЗЫЗВЫФ", "ФЫВЗХВЫФХВЫЗЫВ", "1ТЫ КУДА БИЧ"},
                {"е тзе реал"},
                {"опять эти скрипты...", "шучу, у тебя их нет, ты на кнопки не попадаешь даже"},
                {"ты в курсе что игра уже 10 лет как вышла?", "а ты все еще бомж без нейма без фейма"},
                {"зря ты не в моей тиме", "вот я и пришел"},
                {"пошел нахуй %", "это не оскорбление, а действие"},
                {"мой первый килл...", "шучу, ты такой 100500-й по счету"},
                {"я б тебе свой конфиг скинул", "но твой пк бы сгорел от визуалов"},
                {"кстати кряк скита слышал?", "исправили твою способность попадать", "но исправили чтобы я миссал"},
                {"тебе бы гранаты поучиться кидать", "а не с дистанции в полметра мисать"},
                {"я тебя заратил и вижу:", "15 фпс и все в слезах"},
                {"настрой cl_interp конечно же", "или продолжай умирать за углом"},
                {"не злись это же просто игра", "шучу, злись дальше, смешно"},
                {"твой хитбокс анимешкой пропитан", "криво стреляешь и еще жалуешься"},
                {"это тебе не в майнкрафте копаться", "тут хоть пикать и играть надо"},
                {"твоя луашка будто солянка сборная", "все есть, но ничего не совместимо"},
                {"у тебя пинг как история древнего рима 6 класс", "большая и с лагами"},
                {"лол", "зайди в браузер может найдёшь гайд", 'как "не умирать за 5 секунд"'},
                {"на твоем месте я бы уже сменил никнейм", "и регион проживания"},
                {"ты свой чит настраивал?", "ну кроме визуалов и миска"},
                {"меня вдохновляет твоя настойчивость", "и полное отсутствие результата"},
                {"мой хитбокс тебя видит, а твой - нет", "скажи спасибо своему провайдеру"},
                {"зачем ты зажал w клавишу?","тут пикать если что нужно"},
                {"скам по билету", "доказал эстейту", "на моих кроссовках зарплата"},
                {"твою малую на заднем ебали", "новый бигбади вот так вот мы бали"},
                {"твой хитскан нла", "словно шепот", "в метро в полночь"},
                {"рекомендую тебе гайд 'как играть'","автор - любой человек, который видел компьютер"},
                {"твоя луа такая же редкая, как и твои хиты"},
                {"% совет - купи монитор","который включаетсz"},
                {"ethereal показывает", "где твое место"},
                {"моя луа", "красивее", "чем твоя игра за 3 года"},
                {"3 утра...", "discord мерцает", "опять gg::ethereal #этзериал"},
                {"время течёт", "как и твоя", "несчастная кровь..."},
                {"один в такси...", "еду за твоим", "последним дыханием"},
                {"сосульки под окном", "острее твоей игры", "и так же бесполезны"},
                {"один в метро", "слушаю эхо выстрелов", "в туннелях"},
                {"айсберг треснул", "так же громко", "как твои надежды на хайтаб"},
                {"твой ник", "как забытый поезд", "на заброшенной станции"},
            },
            ["death"] = {
                {"ЕБАНЫЙ БОМЖ ", "Ethereal -> missed % in head due to spread (1bt, 4", "лакерное чудовище"},
                {"бля я дефенсив забыл прожаб", "ну ща те пизда будет"},
                {"ну все, ты достиг пика своего скилла", "теперь можно удалять игру"},
                {"этот килл был чистой воды везением", "но ты можешь считать себя про"},
                {"запомни этот момент, такого больше не будет", "шучу, будет, я же с пингом 150 иногда"},
                {"поздравляю, ты сделал единственное, что мог", "теперь сиди и радуйся"},
                {"тебе бы с такими навыками в тир сходить", "там хоть типы не двигаются"},
                {"за этот килл тебе дадут кряк ангелвингс!!!", "но он уже не актуален"},
                {"поздравляю, ты прошел туториал", "теперь можно и в турнир"},
                {"НУ ДА", "ТЛЯТЬ", "МИСАБ В РУКУ", "ОН ДУМАЕТ В 'super airlag'", "ГДЕ ЩИТКОД", "ПИДАРАСА"},
                {"увидь это на повторе", "больше такого не увидишь"},
                {"мой бутерброд упал - я отвлекся", "засчитываю твою удачу"},
                {"ты убил меня силой мысли", "пулями все равно не попадаешь"},
                {"я тебе подыграл, для уверенности", "не зазнавайся"},
                {"ебаное дерьмо", "опять", "убивает", "на лаки", "играет чисто", "типуля хуевый", "% 1x1 9 0", "бомж нищий"},
                {"мой кот по клаве прошелся", "засчитаем тебе килл по животному"},
                {"блять, это был худший килл в истории игры", "ты должен за него извиниться"},
                {"чё", "найс лаки", "% бомд", "нищий ", "2х2 9 0 бомжара ебаная"},
                {"ахуеть, обезьяна с ружьём таки выдавила из себя один выстрел", " теперь иди обратно бананы жрать"},
                {"чё, папины деньги на неверпуз закончились, ушлёпок?", " поэтому один раз и попал?"},
                {"иди нахуй пидорас", "тебе бы гранаты вместо мышки в руки дать"},
                {"блять, ты как собака бездомная", "кинул всю обойму наугад и попал"},
            }
        },

        menu = menu.other.trashtalk.value,

        send = function(self, mode, entit)
            local group = math.random_string(self.phrases[mode])
    
            for i, phrase in ipairs(group) do
                client.delay_call(i * 1.5, function()
                    local target_name = entity.get_player_name(entit) or "???"
                    local formated = phrase:gsub("%%", target_name)
                            
                    client.exec("say " .. formated)
                end)
            end
        end,

        event = event("player_death", "other.trashtalk", {function(event)
            local mode = menu.other.trashtalk.events
            local victim = client.userid_to_entindex(event.userid)
            local attacker = client.userid_to_entindex(event.attacker) 

            if mode:get(lang("menu.misc.tt.1")) and attacker == info.me and victim ~= info.me then 
                other.trashtalk:send("kill", victim)
            end

            if mode:get(lang("menu.misc.tt.2")) and attacker ~= info.me and victim == info.me then
                other.trashtalk:send("death", attacker)
            end
        end}),
    },

    sayanswer = { -- Тоже прикольная вещь, где нигде нет
        menu = menu.other.sayanswer,

        event = event("player_say", "other.saywhatlua", {function(event)
            local player = client.userid_to_entindex(event.userid)
    
            if (player == info.me) then 
                return end

            local msg = event.text

            if msg:find(info.game .. " какая луа") or
                msg:find(info.game .. " че за луа") or 
                msg:find(info.game .. " что за луа") then
                alert.new("Вас спросил о луа игрок '" .. entity.get_player_name(player) .. "'")
                client.exec("say Ethereal lua!")
            end

            -- Если типок пишет !ff
            if msg:lower():find("!ff") then
                client.exec("ФЫХЫФХВВФЫВФЫХВФЫ НА АЛЬТ ТЯ")

                client.delay_call(1, function()
                    client.exec("заплакал что аж !ff пишет выахывахаывхыв")
                end)
            end 
        end}),
    },

    autobuy = {
        menu = menu.other.buybot.value,
    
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
    
        event = event("round_prestart", "other.autobuy", {function()
            local self, parent = other.autobuy, menu.other.buybot

            -- Для комбобоксов
            for _, items in ipairs({parent.prim, parent.second}) do
                local command = self.commands[items:get()]

                if command then
                    client.exec(command)
                end
            end
    
            -- Для мультиселектов
            for _, items in ipairs({parent.nades, parent.other}) do
                for _, name in ipairs(items:get()) do
                    local command = self.commands[name]

                    if command then
                        client.exec(command)
                    end
                end
            end
        end}),
    },

    autor8 = {
        menu = menu.other.autorevolver,

        event = event("round_prestart", "other.autor8", {function(event)
            client.exec("say !r8")

            local bait = true

            if (bait) then  -- Байтим
                client.delay_call(10, function()
                    client.exec("say !r9")
                end)
            end
        end}),
    }
}

for name, module in pairs(other) do
    if module.event and module.menu then
        module.event:set(module.menu, module.unhook and module.unhook or nil)
    end
end

menu.other.warmupsett:set_callback(function()
    local part = "sv_cheats 1; sv_infinite_ammo 1; god; sv_airaccelerate 100; mp_roundtime 9999; mp_roundtime_defuse 9999; mp_roundtime_hostage 9999; mp_restartgame 1"
    local part2 = "impulse 101;mp_respawn_on_death_ct 1; mp_respawn_on_death_t 1; mp_buy_anywhere 1; mp_buytime 9999;give weapon_molotov; give weapon_hegrenade; give weapon_smokeghrenade;give weapon_ssg08"

    alert.combo("exec #1 (" .. part)
    client.exec(part)

    -- Через 4 секунду 2 парт команд
    client.delay_call(4, function()
        alert.combo("exec #2 (" .. part2)
        client.exec(part2)
    end)
end)

-- Комбат (аашки и утилки)
local aautil = {
    def = { -- Дефенсивы
        count = 0,
        active = false,
        check = 0,
        sim = globals.tickcount(),
        antil = 0,
        ticks = 0,

        base = function(self)
            local tickcount = globals.tickcount()

            local time = entity.get_prop(info.me, "m_flSimulationTime")
            local diff = toticks(time - self.sim)
        
            if diff < 0 then
                self.antil = tickcount + math.abs(diff)
            end
        
            self.ticks = math.clamp(self.antil - tickcount, 0, 16)
            self.active = self.antil > tickcount
        
            self.sim = time
        end,

        normalize = function(self)
            if entity.is_alive(info.me) then 
                local tickbase = entity.get_prop(info.me, "m_nTickBase")

                self.check = math.max(tickbase, self.check or 0)
                self.count = math.abs(tickbase - self.check)

                self:base()
            end
        end
    },
    -- Функции
    best_side = function(opposite)
        local me = entity.get_local_player()
        local eye = vector(client.eye_position())
        local target = client.current_threat()
        local _, yaw = client.camera_angles()

        local epos
        if target then
            epos = vector(entity.get_origin(target)) + vector(0,0,64)
            _, yaw = (epos - eye):angles()
        end

        local vectors = {60,45,30,-30,-45,-60}
        local data = {left = 0, right = 0}

        for _, angle in ipairs(vectors) do
            local forward = vector():init_from_angles(0, yaw + 180 + angle, 0)

            if target then
                local vec = eye + forward:scaled(128)
                local _, dmg = client.trace_bullet(target, epos.x, epos.y, epos.z, vec.x, vec.y, vec.z, me)
                data[angle < 0 and 'left' or 'right'] = data[angle < 0 and 'left' or 'right'] + dmg
            else
                local vec = eye + forward:scaled(8192)
                local fraction = client.trace_line(me, eye.x, eye.y, eye.z, vec.x, vec.y, vec.z)
                data[angle < 0 and 'left' or 'right'] = data[angle < 0 and 'left' or 'right'] + fraction
            end
        end

        if data.left == data.right then
            return 2
        elseif data.left > data.right then
            return opposite and 1 or 0
        else
            return opposite and 0 or 1
        end
    end,
}

local eventzashita = event("net_update_end", "defensivsetup", {function()
    aautil.def:normalize()
end}).hook()

antiaim.delay = {
    delay = {
        ["Default"] = function(data)
            return data.delay:get() - 1
        end,

        ["Upgrade"] = function(data, self)
            local ms = data.ms:get()
            
            local random = ms * (data.random:get() / 100) * (math.random() * 2 - 1)
            local finalms = ms + random
            
            finalms = math.max(0, finalms)
            
            if self.timer:passed(finalms) then 
                self.timer:reset()
            end
            
            local progress = self.timer:get() / finalms
            return math.floor(progress * 100) + 1
        end
    },

    cycle = 0,
    timer = timerutil.new(),

    update = function(self)
        local data = antiaim.data.classic
        local tickbase = data.settings:get("Delay") and self.delay[data.delay.value:get()](data.delay, self) or 0

        if globals.chokedcommands() == 0 then
            self.cycle = (tickbase <= 1) and 1 or ((self.cycle >= tickbase) and 1 or (self.cycle + 1))
            
            if self.cycle == 1 then
                antiaim.side = 1 - (antiaim.side or 0)
                antiaim.switch = false
            else
                antiaim.switch = true
            end
        end
    end
}

antiaim.desync = {
    update = function(self)
        local data = antiaim.data.classic

        local angle = data.body.body:get()

        antiaim.des = data.body.value:get() ~= "Jitter" and angle or (antiaim.side == 1 and -angle or angle)
    end
}

antiaim.rotate = { -- @flag 5
    skitter = 0,

    yaw = {
        ["Center"] = function(data, val)
            return antiaim.side == 1 and val or -val
        end,

        ["Offset"] = function(data, val)
            return antiaim.side == 1 and val or 0
        end,

        ["Skitter"] = function(data, val, self)
            local sequence = {0, 2, 1, 0, 2, 1, 0, 1, 2, 0, 1, 2, 0, 1, 2}
            
            local yaw = 0
            local next_side
            if self.skitter == #sequence then
                self.skitter = 1
            elseif not antiaim.switch then
                self.skitter = self.skitter + 1
            end

            next_side = sequence[self.skitter]

            if next_side == 0 then
                yaw = yaw - math.abs(val)/2
            elseif next_side == 1 then
                yaw = yaw + math.abs(val)/2
            end
            
            return yaw
        end,

        ["Random"] = function(data, val)
            return math.random(val, -val)
        end,
    },

    update = function(self)
        local data = antiaim.data.classic
        local mode = data.yaw.value.value
        local value = 0

        if (mode ~= "Off") then 
            value = self.yaw[mode](data.yaw, data.yaw.yaw:get() + (data.yaw.randomll:get() and math.random(data.yaw.random:get(), -data.yaw.random:get()) or 0), self)
        end

        if (data.settings:get("Ext. angles")) then 
            value = value + (antiaim.side == 0 and data.angles.right:get() or (antiaim.side == 1 and data.angles.left:get() or 0))
        end

        antiaim.mod = value
    end
}

antiaim.defensive = {
    active = false,

    yawes = {
        val = 0,
        tick = 0,
        timer = timerutil.new()
    },

    yawAnim = infanimation.new():setEasing(Easing.LINEAR),
    pitchAnim = infanimation.new():setEasing(Easing.LINEAR),

    pitchs = {
        val = 0,
        tick = 0,
        timer = timerutil.new()
    },

    yaws = {
        ["Static"] = function(base, self)
            return base.yaw:get()
        end,

        ["Manual"] = function(base, self)
            local manual = antiaim.manuals:get() 

            return (manual and manual.deg) and -manual.deg or 180
        end,

        ["Way"] = function(base, self)
            local delay = base.speed.value * 2
            local tick = globals.tickcount() % (delay * 2) < delay and -1 or 1

            local switched = tick ~= self.yawes.tick

            if (switched) then 
                self.yawes.val = (self.yawes.val + 1) % base.expand.value
            end

            self.yawes.tick = tick

            local prev = 0

            if (base.wayrandom.value) then 
                if (switched) then
                    self.yawes.val = math.random(-base.way_1.value, base.way_1.value)
                end

                prev = self.yawes.val
            else
                local base = base["way_" .. self.yawes.val + 1]

                if (base) then 
                    prev = base.value
                else
                    prev = 0
                end
            end

            return prev
        end,

        ["Spin"] = function(base, self)
            local step = 13 * (base.speed.value * 0.08)
            self.yawes.val = self.yawes.val + step
    
            if base.speed.value > 0 then
                if self.yawes.val >= base.yawspin.value then
                    self.yawes.val = base.yaw.value
                end
            else
                if self.yawes.val <= base.yaw.value then
                    self.yawes.val = base.yawspin.value
                end
            end
    
            return self.yawes.val
        end,

        ["Tick"] = function(base, self)
            local delay = base.speed.value * 3

            self.yawes.val = globals.tickcount() % (delay * 2) < delay and -1 or 1

            return self.yawes.val == -1 and base.yawspin.value or base.yaw.value
        end,

        ["Universal"] = function(base, self)
            local delay = math.random(150, 300)

            if self.yawes.timer:passed(delay) then
                self.yawes.val = math.yaw(self.yawes.val + math.random(-base.yaw.value, base.yaw.value))

                self.yawes.timer:reset()
            end
            
            self.yawAnim:animate(self.yawes.val or 0, delay)
            
            return self.yawAnim:get()
        end,
    },

    pitches = {
        ["Static"] = function(base, self)
            return base.pitch:get()
        end,

        ["Way"] = function(base, self)
            local delay = base.speed.value * 2
            local tick = globals.tickcount() % (delay * 2) < delay and -1 or 1

            local switched = tick ~= self.pitchs.tick

            if (switched and not base.wayrandom.value) then 
                self.pitchs.val = (self.pitchs.val + 1) % base.expand.value
            end

            self.pitchs.tick = tick
            
            local prev = 0

            if (base.wayrandom.value) then 
                if (switched) then
                    self.pitchs.val = math.random(-base.way_1.value, base.way_1.value)
                end

                prev = self.pitchs.val
            else
                local base = base["way_" .. self.pitchs.val + 1]

                if (base) then 
                    prev = base.value
                else
                    prev = 0
                end
            end

            return prev
        end,

        ["Spin"] = function(base, self)
            local step = 13 * (base.speed.value * 0.08)
            self.pitchs.val = self.pitchs.val + step
    
            if base.speed.value > 0 then
                if self.pitchs.val >= base.pitchspin.value then
                    self.pitchs.val = base.pitch.value
                end
            else
                if self.pitchs.val <= base.pitch.value then
                    self.pitchs.val = base.pitchspin.value
                end
            end
    
            return self.pitchs.val
        end,

        ["Tick"] = function(base, self)
            local delay = base.speed.value * 3

            self.pitchs.val = globals.tickcount() % (delay * 2) < delay and -1 or 1

            return self.pitchs.val == -1 and base.pitchspin.value or base.pitch.value
        end,

        ["Universal"] = function(base, self)
            local delay = math.random(150, 300)

            if self.pitchs.timer:passed(delay) then
                self.pitchs.val = math.pitch(self.pitchs.val + math.random(-base.pitch:get(), base.pitch:get()))

                self.pitchs.timer:reset()
            end
            
            self.pitchAnim:animate(self.pitchs.val or 0, delay)

            return self.pitchAnim:get()
        end,
    },

    yaw = 90,
    pitch = 0,

    check = function(work) -- Самый легкий чек 
        local manual = antiaim.manuals:get()

        -- Мануал
        if (not work.value:get(lang("menu.aa.def.work.2")) and manual and manual.deg) then 
            return false
        end

        -- Всегдашний
        if (work.value:get(lang("menu.aa.def.work.1"))) then return info.charged end

        -- Хоткей
        if (work.value:get(lang("menu.aa.def.work.3"))) then return work.bind:get_hotkey() end

        return false
    end,

    update = function(self)
        local data = antiaim.data.defensive

        if not (info.charged and data.enable:get()) then self.active = false
            return end

        local value, defensive = 0, aautil.def
        local sens = 12 - data.sens:get() * 0.25

        -- Чтобы работало
        antiaim.cmd.force_defensive = true

        -- Корректируем под чувствительность
        defensive.ticks = defensive.ticks - sens

        if defensive.ticks * defensive.count > 0 then 
            value = math.max(defensive.count, defensive.ticks)
        end
        
        self.active = self.check(data.work) and value > 0

        if self.active then 
            self.yaw = self.yaws[data.yaw.value.value](data.yaw, self)
            self.pitch = self.pitches[data.pitch.value.value](data.pitch, self)
        end
    end
}

antiaim.manuals = {    
    buttons = {
        {
            name = "left",
            deg = -90,
            ref = menu.combat.aa.binds.manuals.left,
            state = false
        },
        {
            name = "right",
            deg = 90,
            ref = menu.combat.aa.binds.manuals.right,
            state = false
        }
    },

    current = nil,

    get = function(self)
        if not menu.combat.aa.binds.manuals.value.value then 
            self.current = nil
            return nil
        end

        local manual_result = { deg = nil, name = nil }

        for _, btn in ipairs(self.buttons) do
            local current_state, hotkey_type = btn.ref:get_hotkey()
            
            if btn.state ~= current_state then
                btn.state = current_state
                
                if current_state then
                    if hotkey_type == 1 then
                        self.current = self.current == btn and nil or btn
                    elseif hotkey_type == 2 then
                        self.current = btn
                    end
                elseif self.current == btn then
                    self.current = nil
                end
            end
        end

        if self.current then
            manual_result.deg = self.current.deg
            manual_result.name = self.current.name
        end

        return manual_result
    end
}

antiaim.settings = {  -- @flag 7
    update = function(self)
        local setting = menu.combat.aa.settings.values
        local bind = menu.combat.aa.binds
        
        -- Сейф хеды
        local safehead = setting:get("Safe head") and info.target and entity.in_air(info.me) and entity.weapon(info.me).name:find("Knife")
        
        -- Бекстаб
        local dist = not info.charged and 200 or 150
        local stab = setting:get("Anti-backstab") and info.target and entity.weapon(info.target).name:find("Knife") and entity.distance(info.me, info.target) < dist

        local manual = antiaim.manuals:get() and antiaim.manuals:get().deg

        -- Устанавливаем когда сейв / мануалы
        antiaim.stop = safehead or manual

        refs.aa.angles.edge:override(bind.edge:get() and bind.edge:get_hotkey())
        refs.aa.angles.freestand:override(false)

        if stab then
            antiaim.yaw = 180
        elseif manual then 
            antiaim.yaw = antiaim.manuals:get().deg
        elseif bind.free.value:get() and bind.free.value:get_hotkey() then 
            refs.aa.angles.freestand.hotkey:override({"Always on", 0})
            refs.aa.angles.freestand:override(true)

            if bind.free.static:get() then 
                antiaim.side = 2
            end
        else 
            antiaim.side = antiaim.side == 2 and 0 or antiaim.side
            antiaim.yaw = 0
        end
    end
}

antiaim.update = function(data, data2)
    local ref = {
        pitch_mode = refs.aa.angles.pitch[1], pitch = refs.aa.angles.pitch[2], 
        yaw_mode = refs.aa.angles.yaw[1], yaw = refs.aa.angles.yaw[2], 
        yaw_base = refs.aa.angles.yaw_base[1], jitter_type = refs.aa.angles.yaw_jitter[1], 
        jitter_yaw = refs.aa.angles.yaw_jitter[2], body_mode = refs.aa.angles.body_yaw[1], 
        body = refs.aa.angles.body_yaw[2], body_freestand = refs.aa.angles.body_free[1]
    }

    antiaim.data.classic = data
    antiaim.data.defensive = data2

    antiaim.defensive:update()
    antiaim.delay:update()
    antiaim.rotate:update() -- Ротация по x - yaw
    antiaim.desync:update()
    antiaim.settings:update()

    local def = antiaim.defensive

    local yaw = math.yaw(def.active and def.yaw or (antiaim.stop and 0 or antiaim.mod) + antiaim.yaw)
    local pitch = math.pitch(def.active and def.pitch or 90)

    ref.pitch_mode:override("Custom")
    ref.pitch:override(pitch)
    ref.yaw_base:override(menu.combat.aa.base:get())
    ref.body_freestand:override(false)

    if yaw then 
        ref.yaw_mode:override(180)
        ref.yaw:override(yaw)
        ref.jitter_type:override("Off")
        ref.jitter_yaw:override(0)

        local body = antiaim.data.classic.body.value:get()

        ref.body_mode:override(body == "Opposite" and "Opposite" or (body ~= "Off" and "Static" or "Off"))
            
        if body ~= "Off" then 
            ref.body:override(antiaim.des)
        end
    end
end

antiaim.setup = function(cmd)
    local data, data2 = {}, {}
    local state = state.get()

    -- Заполнение меню элементов в таблицы
    for k, v in pairs(menu.combat.aa.classic[state]) do
        data[k] = type(v) ~= "table" and v() or v
    end

    for k, v in pairs(menu.combat.aa.defensive[state]) do
        data2[k] = type(v) ~= "table" and v() or v
    end

    -- Эксплоит
    if (info.debug and menu.combat.aa.settings.exploit.value.value) then

        print(math.random(-1,1))
    end

    antiaim.cmd = cmd
    antiaim.update(data, data2)
end

local antiaim_func = event("setup_command", "antiaim", {LPH_JIT_MAX(function(cmd)
    if (info.debug) then
        local dev = menu.other.dev
        if (dev.dontpackets:get()) then 
            cmd.allow_send_packet = false
        end

        if (dev.force_defensive:get() and dev.force_defensive:get_hotkey()) then 
            cmd.force_defensive = true
        end
    end

    antiaim.setup(cmd)
end)}).hook()

local hider = event("paint_ui", "menuhider", {LPH_JIT(function()
    if not pui.menu_open then 
        return end
    
    pui.traverse(refs.aa, function(element)
        element:set_visible(info.debug and menu.other.dev.showmenu:get())
    end)
end)}).hook()

local memory = timerutil.new()

event("paint", "memory_optimizer", {LPH_JIT(function()
    if memory:passed(3000) then
        local usage = collectgarbage('count')

        if usage > 5500 then
            collectgarbage('collect')

            if (info.debug and menu.other.optimization.debug:get()) then 
                local curr = int(collectgarbage('count'))
                print("Очистили: " .. int(usage) .. " KB -> " .. curr .. " KB")
                alert.new("Очистили " .. int(usage) .. "kb до " .. curr .. "kb", "success")
            end
        end
        
        memory:reset()
    end
end)}):set(menu.other.optimization.value)

-- Конфиг меденж
local config = {
    update = {
        work = function(self)
            local info = menu.home.config.list()
            local count = 0
            local configs = data.configs or {}

            for k, v in pairs(configs) do
                if info == count then
                    return menu.home.config.name(k)
                end

                count = count + 1
            end
            return nil
        end,
        run = function(self)
            local names = {}
            local configs = data.configs or {}

            for k, v in pairs(configs) do
                table.insert(names, k)
            end

            if #names > 0 then
                menu.home.config.list:update(names)
            end

            self:work()
        end
    },

    last = pui.setup({menu.home, menu.combat, menu.visuals, menu.other}),

    export = function(self, msg) -- @flag153
        local data = {
            menu = self.last:save(), 
            positions = draggable:export()
        }
        
        local encrypted = base64.encode(json.stringify(data))

        if msg then 
            alert.combo(client.ru() and "Скопировали конфиг!" or "Copy config!", "success")
        end

        return encrypted
    end,

    import = function(self, encrypted, message)
        local decoded = base64.decode(encrypted)
        
        local success, data = pcall(json.parse, decoded)
        if not success then
            alert.combo(client.ru() and "Конфиг не подходит или неправильно скопирован" or "Config does not fit or was copied incorrectly", "error")
            return
        end
    
        self.last:load(data.menu)
        draggable:import(data.positions)
    
        if message then 
            alert.combo(client.ru() and "Применили настройки!" or "Applied settings!", "success")
        end
    end,

    delete = function(self)
        local name = menu.home.config.name()

        if name:match("%w") == nil then
            alert.combo(client.ru() and "Выберите конфиг для удаления!" or "Select config in list for delete")
            return
        end
    
        local configs = data.configs or {}
    
        if configs[name] then
            configs[name] = nil
            data.configs = configs

            alert.combo(client.ru() and "Конфиг "..name.." удален!" or "Config "..name.." deleted!", "info")
        else
            alert.combo(client.ru() and "Конфиг "..name.." не найден" or "Config "..name.." not found", "error")
            return
        end
    end,

    load = function(self)
        local name = menu.home.config.name()

        if name:match("%w") == nil then
            return alert.combo("Выберите конфиг для загрузки!")
        end

        local configs = data.configs or {}
        self:import(configs[name], false)

        if configs[name] then 
            alert.combo(client.ru() and "Конфиг "..name.." загружен!" or "Config "..name.." loaded!", "success")
        else 
            alert.combo(client.ru() and "Конфиг "..name.." не найден" or "Config "..name.." not found", "error")
        end
    end,

    save = function(self)
        local name = menu.home.config.name()

        if name:match("%w") == nil then
            alert.combo(client.ru() and "Это имя не доступно для конфига" or "Wrong name for config", "error")
            return
        end

        alert.combo(client.ru() and "Конфиг " .. name .. " сохранен!" or "Config " .. name .. " saved!", "success")

        local exported = self:export()
        local configs = data.configs or {}
        configs[name] = exported

        data.configs = configs
    end,

    press = function(self, func, ...)
        local success, err = pcall(self[func], self, ...)

        if not success then
            if info.debug then 
                local cleaned = err:match(".+:%d+:%s*(.+)") or err
                
                alert.combo("[Debug] function->"..func.."; error->" .. cleaned)
            end

            local art = client.ru() and "Произошли некоторые ошибки при " .. func .. ", проверьте конфиг" or 
                "There were problems with " .. func .. ", check the config"

            alert.combo(art, "error")
        end

        self.update:run()
    end
}; config.update:run()

menu.home.config.list:set_callback(function()
    config.update:run()
end)

menu.home.config.export:set_callback(function()
    local crypted = config:export(true)
    
    clipboard.set(crypted)
end)

menu.home.config.import:set_callback(function()
    config:press("import", clipboard.get(), true)
end)

menu.home.config.load:set_callback(function()
    config:press("load")
end)

menu.home.config.save:set_callback(function()
    config:press("save")
end)

menu.home.config.delete:set_callback(function()
    config:press("delete")
end)

event("shutdown", "unload", {function()
    refs.vis.name[1]:set(true) -- Нейм в есп

    -- Предикт
    cvar.cl_interpolate:set_int(1)
    cvar.cl_interp_ratio:set_int(2)
    cvar.cl_extrapolate_amount:set_raw_float(0.25)

    -- Очистка клантега
    client.set_clan_tag("")

    -- Очистка мусора
    collectgarbage('collect')
end}).hook()

-- Избавляемся от мусора в консоли
cvar.con_filter_enable:set_int(1)
cvar.con_filter_text:set_string("ethereal->filter")
client.exec("con_filter_enable 1")