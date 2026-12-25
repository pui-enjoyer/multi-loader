local ffi = require("ffi")
local vector = require("vector")
local pui = require("gamesense/pui")
local base64 = require("gamesense/base64")
local clipboard = require("gamesense/clipboard")
local weapons = require("gamesense/csgo_weapons")
local entity_lib = require("gamesense/entity")
local trace = require("gamesense/trace")
local csgo_weapons = require("gamesense/csgo_weapons")
local real_http = require("gamesense/http")
local classptr = ffi.typeof("void***")
local rawientitylist =
    client.create_interface("client.dll", "VClientEntityList003") or error("VClientEntityList003 wasnt found", 2)

local ientitylist = ffi.cast(classptr, rawientitylist) or error("rawientitylist is nil", 2)

local get_client_entity =
    ffi.cast("void*(__thiscall*)(void*, int)", ientitylist[0][3]) or error("get_client_entity is nil", 2)

local global_data_saved_somewhere =
    [[{"t":{"hideshots":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"jitter","defensive_yaw":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":14,"yaw_jitter":"center","defensive_yaw_mode":"default","yaw_add":34,"switch_delay":0,"yaw_add_r":-23,"options":["customize defensive","anti backstab","~"],"defensive_conditions":["~"]},"slow walk":{"enable":false,"yaw_base":"local view","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"off","defensive_yaw":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":0,"yaw_jitter":"off","defensive_yaw_mode":"default","yaw_add":0,"switch_delay":0,"yaw_add_r":0,"options":["~"],"defensive_conditions":["~"]},"fakelag":{"enable":false,"yaw_base":"local view","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"off","defensive_yaw":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":0,"yaw_jitter":"off","defensive_yaw_mode":"default","yaw_add":0,"switch_delay":0,"yaw_add_r":0,"options":["~"],"defensive_conditions":["~"]},"run":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":true,"body_yaw":"jitter","defensive_yaw":false,"hold_delay":20,"hold_time":1,"yaw_jitter_add":3,"yaw_jitter":"center","defensive_yaw_mode":"custom spin","yaw_add":43,"switch_delay":3,"yaw_add_r":-30,"options":["jitter delay","fluctuate yaw","customize defensive","~"],"defensive_conditions":["always","on dormant peek","~"]},"duck jump":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":true,"body_yaw":"jitter","defensive_yaw":true,"hold_delay":12,"hold_time":2,"yaw_jitter_add":-5,"yaw_jitter":"center","defensive_yaw_mode":"custom spin","yaw_add":37,"switch_delay":3,"yaw_add_r":-20,"options":["jitter delay","fluctuate yaw","customize defensive","anti backstab","~"],"defensive_conditions":["always","on weapon switch","on reload","on hittable","on dormant peek","on freestand","~"]},"global":{"yaw_base":"local view","body_yaw_side":"left","defensive_yaw":false,"body_yaw":"off","defensive_freestand":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":0,"yaw_jitter":"off","defensive_yaw_mode":"default","yaw_add":0,"switch_delay":0,"yaw_add_r":0,"options":["~"],"defensive_conditions":["~"]},"stand":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"jitter","defensive_yaw":false,"hold_delay":14,"hold_time":3,"yaw_jitter_add":0,"yaw_jitter":"center","defensive_yaw_mode":"default","yaw_add":41,"switch_delay":2,"yaw_add_r":-27,"options":["jitter delay","fluctuate yaw","customize defensive","anti backstab","~"],"defensive_conditions":["always","~"]},"duck":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":true,"body_yaw":"jitter","defensive_yaw":true,"hold_delay":10,"hold_time":1,"yaw_jitter_add":18,"yaw_jitter":"offset","defensive_yaw_mode":"custom spin","yaw_add":32,"switch_delay":3,"yaw_add_r":-30,"options":["jitter delay","fluctuate yaw","customize defensive","anti backstab","safe head","~"],"defensive_conditions":["always","~"]},"duck move":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":true,"body_yaw":"jitter","defensive_yaw":true,"hold_delay":20,"hold_time":2,"yaw_jitter_add":9,"yaw_jitter":"off","defensive_yaw_mode":"custom spin","yaw_add":40,"switch_delay":1,"yaw_add_r":-16,"options":["jitter delay","fluctuate yaw","customize defensive","~"],"defensive_conditions":["always","~"]},"jump":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"jitter","defensive_yaw":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":14,"yaw_jitter":"offset","defensive_yaw_mode":"default","yaw_add":-9,"switch_delay":0,"yaw_add_r":3,"options":["fluctuate yaw","customize defensive","anti backstab","~"],"defensive_conditions":["always","~"]}},"ct":{"hideshots":{"enable":false,"yaw_base":"local view","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"off","defensive_yaw":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":0,"yaw_jitter":"off","defensive_yaw_mode":"default","yaw_add":0,"switch_delay":0,"yaw_add_r":0,"options":["~"],"defensive_conditions":["~"]},"slow walk":{"enable":false,"yaw_base":"local view","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"off","defensive_yaw":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":0,"yaw_jitter":"off","defensive_yaw_mode":"default","yaw_add":0,"switch_delay":0,"yaw_add_r":0,"options":["~"],"defensive_conditions":["~"]},"fakelag":{"enable":false,"yaw_base":"local view","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"off","defensive_yaw":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":0,"yaw_jitter":"off","defensive_yaw_mode":"default","yaw_add":0,"switch_delay":0,"yaw_add_r":0,"options":["~"],"defensive_conditions":["~"]},"run":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":true,"body_yaw":"jitter","defensive_yaw":false,"hold_delay":20,"hold_time":1,"yaw_jitter_add":3,"yaw_jitter":"center","defensive_yaw_mode":"custom spin","yaw_add":43,"switch_delay":3,"yaw_add_r":-30,"options":["jitter delay","fluctuate yaw","customize defensive","~"],"defensive_conditions":["always","on dormant peek","~"]},"duck jump":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":true,"body_yaw":"jitter","defensive_yaw":true,"hold_delay":12,"hold_time":2,"yaw_jitter_add":-7,"yaw_jitter":"center","defensive_yaw_mode":"custom spin","yaw_add":34,"switch_delay":3,"yaw_add_r":-21,"options":["jitter delay","fluctuate yaw","customize defensive","anti backstab","~"],"defensive_conditions":["always","on weapon switch","on reload","on hittable","on dormant peek","on freestand","~"]},"global":{"yaw_base":"local view","body_yaw_side":"left","defensive_yaw":false,"body_yaw":"off","defensive_freestand":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":0,"yaw_jitter":"off","defensive_yaw_mode":"default","yaw_add":0,"switch_delay":0,"yaw_add_r":0,"options":["~"],"defensive_conditions":["~"]},"stand":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"jitter","defensive_yaw":false,"hold_delay":14,"hold_time":3,"yaw_jitter_add":0,"yaw_jitter":"center","defensive_yaw_mode":"default","yaw_add":41,"switch_delay":2,"yaw_add_r":-27,"options":["jitter delay","fluctuate yaw","customize defensive","anti backstab","~"],"defensive_conditions":["always","~"]},"duck":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":true,"body_yaw":"jitter","defensive_yaw":true,"hold_delay":10,"hold_time":1,"yaw_jitter_add":18,"yaw_jitter":"offset","defensive_yaw_mode":"custom spin","yaw_add":32,"switch_delay":3,"yaw_add_r":-30,"options":["jitter delay","fluctuate yaw","customize defensive","anti backstab","safe head","~"],"defensive_conditions":["always","~"]},"duck move":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":true,"body_yaw":"jitter","defensive_yaw":true,"hold_delay":20,"hold_time":2,"yaw_jitter_add":9,"yaw_jitter":"off","defensive_yaw_mode":"custom spin","yaw_add":40,"switch_delay":1,"yaw_add_r":-16,"options":["jitter delay","fluctuate yaw","customize defensive","~"],"defensive_conditions":["always","~"]},"jump":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"jitter","defensive_yaw":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":14,"yaw_jitter":"offset","defensive_yaw_mode":"default","yaw_add":-9,"switch_delay":0,"yaw_add_r":3,"options":["fluctuate yaw","customize defensive","anti backstab","~"],"defensive_conditions":["always","~"]}}}]]
local global_data_saved_somewhere2 =
    [[{"t":{"hideshots":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"jitter","defensive_yaw":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":14,"yaw_jitter":"center","defensive_yaw_mode":"default","yaw_add":34,"switch_delay":0,"yaw_add_r":-23,"options":["customize defensive","anti backstab","~"],"defensive_conditions":["~"]},"slow walk":{"enable":false,"yaw_base":"local view","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"off","defensive_yaw":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":0,"yaw_jitter":"off","defensive_yaw_mode":"default","yaw_add":0,"switch_delay":0,"yaw_add_r":0,"options":["~"],"defensive_conditions":["~"]},"fakelag":{"enable":false,"yaw_base":"local view","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"off","defensive_yaw":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":0,"yaw_jitter":"off","defensive_yaw_mode":"default","yaw_add":0,"switch_delay":0,"yaw_add_r":0,"options":["~"],"defensive_conditions":["~"]},"run":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":true,"body_yaw":"jitter","defensive_yaw":false,"hold_delay":20,"hold_time":1,"yaw_jitter_add":3,"yaw_jitter":"center","defensive_yaw_mode":"custom spin","yaw_add":43,"switch_delay":3,"yaw_add_r":-30,"options":["jitter delay","fluctuate yaw","customize defensive","~"],"defensive_conditions":["always","on dormant peek","~"]},"duck jump":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":true,"body_yaw":"jitter","defensive_yaw":true,"hold_delay":12,"hold_time":2,"yaw_jitter_add":-5,"yaw_jitter":"center","defensive_yaw_mode":"custom spin","yaw_add":37,"switch_delay":3,"yaw_add_r":-20,"options":["jitter delay","fluctuate yaw","customize defensive","anti backstab","~"],"defensive_conditions":["always","on weapon switch","on reload","on hittable","on dormant peek","on freestand","~"]},"global":{"yaw_base":"local view","body_yaw_side":"left","defensive_yaw":false,"body_yaw":"off","defensive_freestand":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":0,"yaw_jitter":"off","defensive_yaw_mode":"default","yaw_add":0,"switch_delay":0,"yaw_add_r":0,"options":["~"],"defensive_conditions":["~"]},"stand":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"jitter","defensive_yaw":false,"hold_delay":14,"hold_time":3,"yaw_jitter_add":0,"yaw_jitter":"center","defensive_yaw_mode":"default","yaw_add":41,"switch_delay":2,"yaw_add_r":-27,"options":["jitter delay","fluctuate yaw","customize defensive","anti backstab","~"],"defensive_conditions":["always","~"]},"duck":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":true,"body_yaw":"jitter","defensive_yaw":true,"hold_delay":10,"hold_time":1,"yaw_jitter_add":18,"yaw_jitter":"offset","defensive_yaw_mode":"custom spin","yaw_add":32,"switch_delay":3,"yaw_add_r":-30,"options":["jitter delay","fluctuate yaw","customize defensive","anti backstab","safe head","~"],"defensive_conditions":["always","~"]},"duck move":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":true,"body_yaw":"jitter","defensive_yaw":true,"hold_delay":20,"hold_time":2,"yaw_jitter_add":9,"yaw_jitter":"off","defensive_yaw_mode":"custom spin","yaw_add":40,"switch_delay":1,"yaw_add_r":-16,"options":["jitter delay","fluctuate yaw","customize defensive","~"],"defensive_conditions":["always","~"]},"jump":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"jitter","defensive_yaw":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":14,"yaw_jitter":"offset","defensive_yaw_mode":"default","yaw_add":-9,"switch_delay":0,"yaw_add_r":3,"options":["fluctuate yaw","customize defensive","anti backstab","~"],"defensive_conditions":["always","~"]}},"ct":{"hideshots":{"enable":false,"yaw_base":"local view","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"off","defensive_yaw":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":0,"yaw_jitter":"off","defensive_yaw_mode":"default","yaw_add":0,"switch_delay":0,"yaw_add_r":0,"options":["~"],"defensive_conditions":["~"]},"slow walk":{"enable":false,"yaw_base":"local view","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"off","defensive_yaw":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":0,"yaw_jitter":"off","defensive_yaw_mode":"default","yaw_add":0,"switch_delay":0,"yaw_add_r":0,"options":["~"],"defensive_conditions":["~"]},"fakelag":{"enable":false,"yaw_base":"local view","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"off","defensive_yaw":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":0,"yaw_jitter":"off","defensive_yaw_mode":"default","yaw_add":0,"switch_delay":0,"yaw_add_r":0,"options":["~"],"defensive_conditions":["~"]},"run":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":true,"body_yaw":"jitter","defensive_yaw":false,"hold_delay":20,"hold_time":1,"yaw_jitter_add":3,"yaw_jitter":"center","defensive_yaw_mode":"custom spin","yaw_add":43,"switch_delay":3,"yaw_add_r":-30,"options":["jitter delay","fluctuate yaw","customize defensive","~"],"defensive_conditions":["always","on dormant peek","~"]},"duck jump":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":true,"body_yaw":"jitter","defensive_yaw":true,"hold_delay":12,"hold_time":2,"yaw_jitter_add":-7,"yaw_jitter":"center","defensive_yaw_mode":"custom spin","yaw_add":34,"switch_delay":3,"yaw_add_r":-21,"options":["jitter delay","fluctuate yaw","customize defensive","anti backstab","~"],"defensive_conditions":["always","on weapon switch","on reload","on hittable","on dormant peek","on freestand","~"]},"global":{"yaw_base":"local view","body_yaw_side":"left","defensive_yaw":false,"body_yaw":"off","defensive_freestand":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":0,"yaw_jitter":"off","defensive_yaw_mode":"default","yaw_add":0,"switch_delay":0,"yaw_add_r":0,"options":["~"],"defensive_conditions":["~"]},"stand":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"jitter","defensive_yaw":false,"hold_delay":14,"hold_time":3,"yaw_jitter_add":0,"yaw_jitter":"center","defensive_yaw_mode":"default","yaw_add":41,"switch_delay":2,"yaw_add_r":-27,"options":["jitter delay","fluctuate yaw","customize defensive","anti backstab","~"],"defensive_conditions":["always","~"]},"duck":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":true,"body_yaw":"jitter","defensive_yaw":true,"hold_delay":10,"hold_time":1,"yaw_jitter_add":18,"yaw_jitter":"offset","defensive_yaw_mode":"custom spin","yaw_add":32,"switch_delay":3,"yaw_add_r":-30,"options":["jitter delay","fluctuate yaw","customize defensive","anti backstab","safe head","~"],"defensive_conditions":["always","~"]},"duck move":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":true,"body_yaw":"jitter","defensive_yaw":true,"hold_delay":20,"hold_time":2,"yaw_jitter_add":9,"yaw_jitter":"off","defensive_yaw_mode":"custom spin","yaw_add":40,"switch_delay":1,"yaw_add_r":-16,"options":["jitter delay","fluctuate yaw","customize defensive","~"],"defensive_conditions":["always","~"]},"jump":{"enable":true,"yaw_base":"at targets","body_yaw_side":"left","defensive_freestand":false,"body_yaw":"jitter","defensive_yaw":false,"hold_delay":0,"hold_time":0,"yaw_jitter_add":14,"yaw_jitter":"offset","defensive_yaw_mode":"default","yaw_add":-9,"switch_delay":0,"yaw_add_r":3,"options":["fluctuate yaw","customize defensive","anti backstab","~"],"defensive_conditions":["always","~"]}}}]]

local get_username = function()
    if _USER_NAME == nil then
        return "admin"
    else
        return _USER_NAME
    end
end

json.encode_sparse_array(true)

local unpack = unpack
local next = next
local line = renderer.line
local world_to_screen = renderer.world_to_screen
local unpack_vec = vector().unpack
local resolver_flag = {}
local resolver_status = false

local function construct_points(origin, min, max)
    local points = {
        -- construct initial 4 points, we can extrapolate vertically in a moment
        vector(origin.x + min.x, origin.y + min.y, origin.z + min.z),
        vector(origin.x + max.x, origin.y + min.y, origin.z + min.z),
        vector(origin.x + max.x, origin.y + max.y, origin.z + min.z),
        vector(origin.x + min.x, origin.y + max.y, origin.z + min.z)
    }

    -- create our top 4 points
    for i = 1, 4 do
        local point = points[i]
        points[#points + 1] = vector(point.x, point.y, point.z + min.z + max.z)
    end

    -- replace all of our points with w2s results
    for i = 1, 8 do
        points[i] = {world_to_screen(unpack_vec(points[i]))}
    end

    return points
end

local function draw_box(origin, min, max, r, g, b, a)
    local points = construct_points(origin, min, max)
    local connections = {
        [1] = {2, 4, 5},
        [2] = {3, 6},
        [3] = {4, 7},
        [4] = {8},
        [5] = {6, 8},
        [6] = {7},
        [7] = {8}
    }

    for idx, point_list in next, connections do
        local fx, fy = unpack(points[idx])
        for _, connecting_point in next, point_list do
            local tx, ty = unpack(points[connecting_point])
            line(fx, fy, tx, ty, r, g, b, a)
        end
    end
end

local flags = {
    ["H"] = {0, 1},
    ["K"] = {1, 2},
    ["HK"] = {2, 4},
    ["ZOOM"] = {3, 8},
    ["BLIND"] = {4, 16},
    ["RELOAD"] = {5, 32},
    ["C4"] = {6, 64},
    ["VIP"] = {7, 128},
    ["DEFUSE"] = {8, 256},
    ["FD"] = {9, 512},
    ["PIN"] = {10, 1024},
    ["HIT"] = {11, 2048},
    ["O"] = {12, 4096},
    ["X"] = {13, 8192},
    -- beta flag
    -- beta flag
    -- beta flag
    ["DEF"] = {17, 131072}
}

-- Function to render logs with smooth animations and configurable colors.
-- Define utility_lerp with nil checks
utility_lerp = function(a, b, t)
    if a == nil or b == nil or t == nil then
        print("Warning: nil value passed to utility_lerp")
        return 0 -- Default to 0 or any safe fallback
    end
    return a + (b - a) * t
end

math_clamp = function(val, min, max)
    return math.min(max, math.max(min, val))
end

split = function(inputstr, sep)
    if sep == nil then
        sep = "%s"
    end
    local t = {}
    for str in string.gmatch(inputstr, "([^"..sep.."]+)") do
        table.insert(t, str)
    end
    return t
end

local function calculate_right_side_offset(me)
    -- Get player's view angles
    local pitch, yaw = client.camera_angles()
    -- Convert yaw to radians and subtract 90 degrees for right side (was adding before)
    local yaw_rad = math.rad(yaw - 30)  -- Changed from +90 to -90
    -- Calculate offset position
    local offset_x = math.cos(yaw_rad) * 30
    local offset_y = math.sin(yaw_rad) * 30
    return offset_x, offset_y
end

-- Define render_rectangle
render_rectangle = function(x, y, w, h, r, g, b, a, roundness)
    if a == 0 then return end
    renderer.rectangle(x + roundness, y + roundness, w - roundness * 2, h - roundness * 2, r, g, b, a) -- Background
    renderer.circle(x + w - roundness, y + roundness, r, g, b, a, roundness, 90, 0.25) -- Right top corner
    renderer.circle(x + w - roundness, y + h - roundness, r, g, b, a, roundness, 360, 0.25) -- Right bottom corner
    renderer.circle(x + roundness, y + h - roundness, r, g, b, a, roundness, 270, 0.25) -- Left bottom corner
    renderer.circle(x + roundness, y + roundness, r, g, b, a, roundness, 180, 0.25) -- Left top corner
    renderer.rectangle(x + roundness, y, w - roundness * 2, roundness, r, g, b, a) -- Top bar
    renderer.rectangle(x + w - roundness, y + roundness, roundness, h - roundness * 2, r, g, b, a) -- Right side
    renderer.rectangle(x + roundness, y + h - roundness, w - roundness * 2, roundness, r, g, b, a) -- Bottom bar
    renderer.rectangle(x, y + roundness, roundness, h - roundness * 2, r, g, b, a) -- Left side
end

-- Insert log function
local logs = {}
ambani_insert_log = function(text, time)
    table.insert(logs, {
        text = text, 
        time = time or 6,
        anim_time = globals.curtime(),
        anim_mod = 0,
        w = 0,
        str_a = 0,
        color = 0,
        color2 = 0,
        width = 0,
        circle = 0,
        timer = 0,
        height = 0,
        height2 = 0,
    })
end

local rgba_to_hex = function( r, g, b, a )
    return string.format( '%02x%02x%02x%02x', r, g, b, a )
end

function drawGlowingLine(x1, y1, x2, y2, color_r, color_g, color_b)
    -- Core line (brightest)
    renderer.line(x1, y1, x2, y2, color_r, color_g, color_b, 155)
    
    -- Inner glow layers (tight to the core)
    for i = 1, 4 do
        local alpha = 120 - (i * 25)
        local offset = i * 0.15  -- Much smaller offset
        
        for angle = 0, 360, 90 do  -- 4 lines per layer
            local rad = math.rad(angle)
            local ox = math.cos(rad) * offset
            local oy = math.sin(rad) * offset
            
            renderer.line(
                x1 + ox, y1 + oy,
                x2 + ox, y2 + oy,
                color_r, color_g, color_b, alpha
            )
        end
    end
    
    -- Outer subtle glow
    for i = 1, 3 do
        local alpha = 40 - (i * 10)
        local offset = 0.6 + (i * 1.5)  -- Keep the glow tight
        
        for angle = 0, 360, 60 do  -- 6 lines per layer for slight softening
            local rad = math.rad(angle)
            local ox = math.cos(rad) * offset
            local oy = math.sin(rad) * offset
            
            renderer.line(
                x1 + ox, y1 + oy,
                x2 + ox, y2 + oy,
                color_r, color_g, color_b, alpha
            )
        end
    end
end

color_text = function(string, r, g, b, a)
    local accent = "\a" .. rgba_to_hex(r, g, b, a)
    local white = "\a" .. rgba_to_hex(255, 255, 255, a)
    local str = ""
    for i, s in ipairs(split(string, "$")) do
        str = str .. (i % 2 ==( string:sub(1, 1) == "$" and 0 or 1) and white or accent) .. s
    end
    return str
end

local function render_wave(x, y, width, height, amplitude, frequency, color)
    -- Ensure that the height is exactly the intended value (e.g., 2 or 3 pixels)
    -- Directly control the height instead of clamping it too large
    local minHeight = 2
    height = math.max(height, minHeight)  -- Ensure minimum height stays above 2 pixels

    -- Adjust the step size based on the width to prevent skipping points
    local step = math.max(1, width / 500)  -- Prevents too large steps at very small width

    for xx = 0, width, step do
        -- Calculate the y position of the wave at each point
        local yy = y + amplitude * math.sin(xx * frequency) / 3
        
        -- Render a small vertical line at each point with the small height
        renderer.rectangle(x + xx, yy, 1, height, color.r, color.g, color.b, color.a)
    end
end

ambani_insert_log("$Ambani$ Welcome [$'".. get_username() .."'$] build $reborn$",6)

local function entity_has_flag(entindex, flag_name)
    if not entindex or not flag_name then
        return false
    end

    local flag_data = flags[flag_name]

    if flag_data == nil then
        return false
    end

    local esp_data = entity.get_esp_data(entindex) or {}

    return bit.band(esp_data.flags or 0, bit.lshift(1, flag_data[1])) == flag_data[2]
end

local new_class = function()
    local mt, mt_data, this_mt = {}, {}, {}

    mt.__metatable = false
    mt_data.struct = function(self, name)
        assert(type(name) == "string", "invalid class name")
        assert(rawget(self, name) == nil, "cannot overwrite subclass")

        return function(data)
            assert(type(data) == "table", "invalid class data")
            rawset(
                self,
                name,
                setmetatable(
                    data,
                    {
                        __metatable = false,
                        __index = function(self, key)
                            return rawget(mt, key) or rawget(this_mt, key)
                        end
                    }
                )
            )

            return this_mt
        end
    end

    this_mt = setmetatable(mt_data, mt)

    return this_mt
end

local ctx =
    new_class():struct "globals" {
    states = {"stand", "slow walk", "run", "duck", "duck move", "jump", "duck jump", "fakelag", "hideshots"},
    extended_states = {
        "global",
        "stand",
        "slow walk",
        "run",
        "duck",
        "duck move",
        "jump",
        "duck jump",
        "fakelag",
        "hideshots"
    },
    teams = {"t", "ct"},
    in_ladder = 0,
    nade = 0,
    resolver_data = {}
}:struct "ref" {
    aa = {
        enabled = {ui.reference("aa", "anti-aimbot angles", "enabled")},
        pitch = {ui.reference("aa", "anti-aimbot angles", "pitch")},
        yaw_base = {ui.reference("aa", "anti-aimbot angles", "Yaw base")},
        yaw = {ui.reference("aa", "anti-aimbot angles", "Yaw")},
        yaw_jitter = {ui.reference("aa", "anti-aimbot angles", "Yaw Jitter")},
        body_yaw = {ui.reference("aa", "anti-aimbot angles", "Body yaw")},
        freestanding_body_yaw = {ui.reference("aa", "anti-aimbot angles", "Freestanding body yaw")},
        freestand = {ui.reference("aa", "anti-aimbot angles", "Freestanding")},
        roll = {ui.reference("aa", "anti-aimbot angles", "Roll")},
        edge_yaw = {ui.reference("aa", "anti-aimbot angles", "Edge yaw")}
    },
    fakelag = {
        enable = {ui.reference("aa", "fake lag", "enabled")},
        amount = {ui.reference("aa", "fake lag", "amount")},
        variance = {ui.reference("aa", "fake lag", "variance")},
        limit = {ui.reference("aa", "fake lag", "limit")}
    },
    rage = {
        enabled = {ui.reference("RAGE", "Aimbot", "Enabled")},
        dt = {ui.reference("rage", "aimbot", "Double tap")},
        dt_limit = {ui.reference("rage", "aimbot", "Double tap fake lag limit")},
        fd = {ui.reference("rage", "other", "Duck peek assist")},
        os = {ui.reference("aa", "other", "On shot anti-aim")},
        silent = {ui.reference("rage", "Other", "Silent aim")},
        quickpeek = {ui.reference("RAGE", "Other", "Quick peek assist")},
        quickpeek2 = {ui.reference("RAGE", "Other", "Quick peek assist mode")},
        mindmg = {ui.reference("rage", "aimbot", "minimum damage")},
        ovr = {ui.reference("rage", "aimbot", "minimum damage override")}
    },
    slow_motion = {ui.reference("aa", "other", "Slow motion")},
    thirdperson = {ui.reference("visuals", "effects", "force third person (alive)")}
}:struct "ui" {
    menu = {
        global = {},
        aa = {},
        vis = {},
        misc = {},
        cfg = {},
        debug = {}
    },
    execute = function(self)
        local group = pui.group("AA", "anti-aimbot angles")
        local debug_group = pui.group("AA", "Other")

        self.menu.global.label = group:label("\bfa6e6e\bb47afa[AMBANI REBORN]\n")
        self.menu.global.tab = group:combobox(" \ntab", {"aa", "misc", "vis", "cfg"})

        -- aa
        self.menu.aa.mode = group:combobox(">>configuration mode<<", {"preset", "builder"})
        self.menu.aa.preset_list = group:listbox("presets", {"ambani", "STRONK"}):depend({self.menu.aa.mode, "preset"})

        self.menu.aa.state =
            group:combobox(">>state<<", self.globals.extended_states):depend({self.menu.aa.mode, "builder"})
        self.menu.aa.team = group:combobox("\nteam", self.globals.teams):depend({self.menu.aa.mode, "builder"})
        self.menu.aa.space = group:label("\n space builder")

        self.menu.aa.states = {}

        for _, team in ipairs(self.globals.teams) do
            self.menu.aa.states[team] = {}
            for _, state in ipairs(self.globals.extended_states) do
                self.menu.aa.states[team][state] = {}
                local menu = self.menu.aa.states[team][state]

                if state ~= "global" then
                    menu.enable = group:checkbox(">>activate<< " .. state .. "\n" .. team)
                end

                menu.options =
                    group:multiselect(
                    ">>options<<" .. "\n" .. state .. team,
                    {"jitter delay", "fluctuate yaw", "customize defensive", "anti backstab", "safe head"}
                )

                menu.hold_time =
                    group:slider("\aFFFFFFFF hold time (ticks)\n" .. state .. team, 0, 5, 0, 1):depend(
                    {menu.options, "jitter delay"}
                )

                menu.hold_delay =
                    group:slider("\aFFFFFFFF hold delay (cycles)\n" .. state .. team, 0, 32, 0, 1):depend(
                    {menu.options, "jitter delay"}
                )

                menu.switch_delay =
                    group:slider("\aFFFFFFFF switch delay (cycles)\n" .. state .. team, 0, 5, 0, 1):depend(
                    {menu.options, "jitter delay"}
                )

                menu.randomize_delays = group:checkbox(">>randomize delays<<" .. "\n" .. state .. team):depend(
                    {menu.options, "jitter delay"}
                )

                menu.defensive_conditions =
                    group:multiselect(
                    ">>defensive triggers<<" .. "\n" .. state .. team,
                    {"always", "on weapon switch", "on reload", "on hittable", "on dormant peek", "on freestand"}
                ):depend({menu.options, "customize defensive"})

                menu.defensive_yaw =
                    group:checkbox(">>defensive yaw<<" .. "\n" .. state .. team):depend(
                    {menu.options, "customize defensive"}
                )

                menu.defensive_yaw_mode =
                    group:combobox("\ndefensive yaw mode" .. "\n" .. state .. team, {"default", "custom spin"}):depend(
                    {menu.options, "customize defensive"},
                    {menu.defensive_yaw, true}
                )

                menu.defensive_freestand =
                    group:checkbox(">>defensive freestand<<" .. "\n" .. state .. team):depend(
                    {menu.options, "customize defensive"},
                    {menu.defensive_yaw, true}
                )

                menu.defensive_customize =
                    group:checkbox(">>custom defensive pitch<<" .. "\n" .. state .. team):depend(
                    {menu.options, "customize defensive"},
                    {menu.defensive_yaw, true}
                )

                menu.defensive_pitch_mode =
                    group:combobox("\ndefensive pitch mode" .. "\n" .. state .. team, {"up", "down", "zero", "custom"}):depend(
                    {menu.options, "customize defensive"},
                    {menu.defensive_yaw, true},
                    {menu.defensive_customize, true}

                )

                menu.defensivecustom =
                    group:slider("defensive pitch value\n" .. state .. team, -89, 89, 0, 1):depend(
                    {menu.defensive_pitch_mode, "custom"}
                )

                menu.space = group:label("\n " .. state .. team)

                menu.yaw_base = group:combobox(">>yaw<<" .. "\n" .. state .. team, {"local view", "at targets"})
                menu.yaw_jitter =
                    group:combobox(
                    "\nyaw jitter" .. "\n" .. state .. team,
                    {"off", "offset", "center", "random", "skitter", "dynamic"}
                )
                menu.yaw_jitter_add =
                    group:slider("\nyaw jitter add" .. state .. team, -180, 180, 0, true, "°", 1):depend(
                    {menu.yaw_jitter, "off", true},
                    {menu.yaw_jitter, "dynamic", true}
                )
                menu.yaw_add = group:slider("yaw add (l)" .. "\n" .. state .. team, -180, 180, 0, true, "°", 1)
                menu.yaw_add_r = group:slider("yaw add (r)" .. "\n" .. state .. team, -180, 180, 0, true, "°", 1)

                menu.space2 = group:label("\n 2" .. state .. team)

                menu.body_yaw =
                    group:combobox("\n body yaw" .. "\n" .. state .. team, {"off", "static", "opposite", "jitter", "jitter dynamic", "randomized"})
                menu.body_yaw_side =
                    group:combobox("body yaw side" .. "\n" .. state .. team, {"left", "right", "freestanding"}):depend(
                    {menu.body_yaw, "static", false}
                )
                menu.jitter_method = group:combobox("\njitter method" .. "\n" .. state .. team, {"unchoked", "tickbase", "tick"})
                menu.tick1 = group:slider("tick 1" .. "\n" .. state .. team, 0, 25, 0, 1):depend({menu.jitter_method, "tick", false})
                menu.tick2 = group:slider("tick 2" .. "\n" .. state .. team, 0, 25, 0, 1):depend({menu.jitter_method, "tick", false})
                for _, v in pairs(menu) do
                    local arr = {{self.menu.aa.state, state}, {self.menu.aa.team, team}, {self.menu.aa.mode, "builder"}}
                    if _ ~= "enable" and state ~= "global" then
                        arr = {
                            {self.menu.aa.state, state},
                            {self.menu.aa.team, team},
                            {self.menu.aa.mode, "builder"},
                            {menu.enable, true}
                        }
                    end

                    v:depend(table.unpack(arr))
                end
            end
        end

        self.menu.aa.space = group:label(" ")
        self.menu.aa.export_from =
            group:combobox(">>export:<<", {"selected state", "selected team"}):depend({self.menu.aa.mode, "builder"})
        self.menu.aa.export_to =
            group:combobox(">>to:<<", {"opposite team", "clipboard"}):depend({self.menu.aa.mode, "builder"})
        self.menu.aa.export =
            group:button(
            "export",
            function()
                local type = "team"
                local team = self.menu.aa.team:get() == "ct" and "t" or "ct"
                if self.menu.aa.export_from:get() == "selected state" then
                    type = "state"
                end

                data = self.config:export(type, self.menu.aa.team:get(), self.menu.aa.state:get())

                if self.menu.aa.export_to:get() == "clipboard" then
                    clipboard.set(data)
                else
                    self.config:import(data, type, team, self.menu.aa.state:get())
                end
            end
        ):depend({self.menu.aa.mode, "builder"})
        self.menu.aa.import =
            group:button(
            "import",
            function()
                local data = clipboard.get()
                local type = data:match("{ambani:(.+)}")
                self.config:import(data, type, self.menu.aa.team:get(), self.menu.aa.state:get())
            end
        ):depend({self.menu.aa.mode, "builder"})

        --misc
        self.menu.misc.freestanding =
            group:multiselect(">>freestanding<<", {"activate disablers", "force static", "force local view"}, 0x0)
        self.menu.misc.freestanding_disablers =
            group:multiselect("\nfreestanding disablers", self.globals.states):depend(
            {self.menu.misc.freestanding, "activate disablers"}
        )
        self.menu.misc.edge_yaw = group:label("~edge yaw~", 0x0)
        self.menu.misc.manual_aa = group:checkbox("~manual aa~")
        self.menu.misc.manual_left = group:hotkey("~manual left~"):depend({self.menu.misc.manual_aa, true})
        self.menu.misc.manual_right = group:hotkey("~manual right~"):depend({self.menu.misc.manual_aa, true})
        self.menu.misc.manual_forward = group:hotkey("~manual forward~"):depend({self.menu.misc.manual_aa, true})
        self.menu.misc.flickexploit = group:hotkey("~flick exploit~")
        self.menu.misc.resolver = group:checkbox("~activate jitter helper~")
        self.menu.misc.resolver_flag =
            group:checkbox("~activate jitter helper flags~"):depend({self.menu.misc.resolver, true})
        self.menu.misc.notification_color = group:label("~notifications color~", {131, 147, 230})
        self.menu.misc.hitlogs = group:checkbox("~activate hitlogs~")
        self.menu.misc.animations = group:checkbox("~activate animations~")
        self.menu.misc.animations_selector =
            group:multiselect("animations", {"walk in air", "static legs", "moon walk", "leg fucker", "slide on slow walk"}):depend(
            {self.menu.misc.animations, true}
        )
        self.menu.misc.uncharge_helper = group:checkbox("~instant recharge~")
        self.menu.misc.ladderfix = group:checkbox("~ladder fix~")
        --vis
        self.menu.vis.indicators = group:checkbox(">>Enable indicators<<", {140, 125, 255})
        self.menu.vis.manualarrows = group:checkbox(">>Enable manual arrows<<", {140, 125, 255})
        self.menu.vis.thirdpersondebug = group:checkbox(">>Enable third person debug<<")
        --config
        self.menu.cfg.list = group:listbox("configs", {})
        self.menu.cfg.list:set_callback(
            function()
                self.config:update_name()
            end
        )
        self.menu.cfg.name = group:textbox("config name")
        self.menu.cfg.save =
            group:button(
            "save",
            function()
                self.config:save()
            end
        )
        self.menu.cfg.load =
            group:button(
            "load",
            function()
                self.config:load()
            end
        )
        self.menu.cfg.delete =
            group:button(
            "delete",
            function()
                self.config:delete()
            end
        )
        self.menu.cfg.export =
            group:button(
            "export",
            function()
                clipboard.set(self.config:export("config"))
            end
        )
        self.menu.cfg.import =
            group:button(
            "import",
            function()
                self.config:import(clipboard.get(), "config")
            end
        )

        --debug
        self.menu.global.export_preset =
            debug_group:button(
            "\a92aff7ff[debug]\r export current preset",
            function()
                local config = pui.setup(self.menu.aa.states)
                local data = config:save()

                local serialized = json.stringify(data)

                clipboard.set(serialized)
            end
        )

        -- set item dependencies (visibility)
        for tab, arr in pairs(self.menu) do
            if type(arr) == "table" and tab ~= "global" then
                Loop = function(arr, tab)
                    for _, v in pairs(arr) do
                        if type(v) == "table" then
                            if v.__type == "pui::element" then
                                v:depend({self.menu.global.tab, tab})
                            else
                                Loop(v, tab)
                            end
                        end
                    end
                end

                Loop(arr, tab)
            end
        end
    end,
    shutdown = function(self)
        self.helpers:menu_visibility(true)
    end
}:struct "helpers" {
    last_eye_yaw = 0,
    was_in_air = true,
    last_tick = globals.tickcount(),
    contains = function(self, tbl, val)
        for k, v in pairs(tbl) do
            if v == val then
                return true
            end
        end
        return false
    end,
    gradienttext = function(self, time, string, r, g, b, a)
        local output = ""
        local highlight_fraction = (globals.curtime() / 2 % 1.2 * 2) - 1.2
        for idx = 0, #string do
            local character = string:sub(idx, idx)
            local character_fraction = idx / #string
            local r2, g2, b2, a2 = 255, 255, 255, 155
            local r, g, b, a = r, g, b, a
            local highlight_delta = (character_fraction - highlight_fraction)
            if highlight_delta >= 0 and highlight_delta <= 1.4 then
                if highlight_delta > 0.7 then
                    highlight_delta = 1.4 - highlight_delta
                end
                local r_fraction, g_fraction, b_fraction, a_fraction = r2 - r, g2 - g, b2 - b, a2 - a
                r = r + r_fraction * highlight_delta / 0.8
                g = g + g_fraction * highlight_delta / 0.8
                b = b + b_fraction * highlight_delta / 0.8
                a = a + a_fraction * highlight_delta / 0.8
            end

            output = output .. ('\a'..rgba_to_hex(r,g,b,a).. character)
        end
        return output
    end,
    get_lerp_time = function(self)
        local ud_rate = cvar.cl_updaterate:get_int()

        local min_ud_rate = cvar.sv_minupdaterate:get_int()
        local max_ud_rate = cvar.sv_maxupdaterate:get_int()

        if (min_ud_rate and max_ud_rate) then
            ud_rate = max_ud_rate
        end

        local ratio = cvar.cl_interp_ratio:get_float()

        if (ratio == 0) then
            ratio = 1
        end

        local lerp = cvar.cl_interp:get_float()
        local c_min_ratio = cvar.sv_client_min_interp_ratio:get_float()
        local c_max_ratio = cvar.sv_client_max_interp_ratio:get_float()

        if (c_min_ratio and c_max_ratio and c_min_ratio ~= 1) then
            ratio = clamp(ratio, c_min_ratio, c_max_ratio)
        end

        return math.max(lerp, (ratio / ud_rate))
    end,
    rgba_to_hex = function(self, r, g, b, a)
        return bit.tohex(
            (math.floor(r + 0.5) * 16777216) + (math.floor(g + 0.5) * 65536) + (math.floor(b + 0.5) * 256) +
                (math.floor(a + 0.5))
        )
    end,
    easeInOut = function(self, t)
        return (t > 0.5) and 4 * ((t - 1) ^ 3) + 1 or 4 * t ^ 3
    end,
    animate_text = function(self, time, string, r, g, b, a)
        local t_out, t_out_iter = {}, 1

        local l = string:len() - 1

        local r_add = (255 - r)
        local g_add = (255 - g)
        local b_add = (255 - b)
        local a_add = (155 - a)

        for i = 1, #string do
            local iter = (i - 1) / (#string - 1) + time
            t_out[t_out_iter] =
                "\a" ..
                self:rgba_to_hex(
                    r + r_add * math.abs(math.cos(iter)),
                    g + g_add * math.abs(math.cos(iter)),
                    b + b_add * math.abs(math.cos(iter)),
                    a + a_add * math.abs(math.cos(iter))
                )

            t_out[t_out_iter + 1] = string:sub(i, i)

            t_out_iter = t_out_iter + 2
        end

        return t_out
    end,
    clamp = function(self, val, lower, upper)
        assert(val and lower and upper, "not very useful error message here")
        if lower > upper then
            lower, upper = upper, lower
        end -- swap if boundaries supplied the wrong way
        return math.max(lower, math.min(upper, val))
    end,
    get_damage = function(self)
        local mindmg = ui.get(self.ref.rage.mindmg[1])
        if ui.get(self.ref.rage.ovr[1]) and ui.get(self.ref.rage.ovr[2]) then
            return ui.get(self.ref.rage.ovr[3])
        else
            return mindmg
        end
    end,
    normalize = function(self, angle)
        angle = angle % 360
        angle = (angle + 360) % 360
        if (angle > 180) then
            angle = angle - 360
        end
        return angle
    end,
    fetch_data = function(self, ent)
        return {
            origin = vector(entity.get_origin(ent)), -- +
            vev_velocity = vector(entity.get_prop(ent, "m_vecVelocity")),
            view_offset = entity.get_prop(ent, "m_vecViewOffset[2]"), -- +
            eye_angles = vector(entity.get_prop(ent, "m_angEyeAngles")), -- +
            lowerbody_target = entity.get_prop(ent, "m_flLowerBodyYawTarget"),
            simulation_time = self.helpers:time_to_ticks(entity.get_prop(ent, "m_flSimulationTime")),
            tickcount = globals.tickcount(),
            curtime = globals.curtime(),
            tickbase = entity.get_prop(ent, "m_nTickBase"),
            origin = vector(entity.get_prop(ent, "m_vecOrigin")),
            flags = entity.get_prop(ent, "m_fFlags")
        }
    end,
    time_to_ticks = function(self, t)
        return math.floor(0.5 + (t / globals.tickinterval()))
    end,
    menu_visibility = function(self, visible)
        for _, v in pairs(self.ref.aa) do
            for _, item in ipairs(v) do
                ui.set_visible(item, visible)
            end
        end
    end,
    in_ladder = function(self)
        local me = entity.get_local_player()

        if entity.is_alive(me) then
            if entity.get_prop(me, "m_MoveType") == 9 then
                self.globals.in_ladder = globals.tickcount() + 8
            end
        else
            self.globals.in_ladder = 0
        end
    end,
    in_air = function(self, ent)
        local flags = entity.get_prop(ent, "m_fFlags")
        return bit.band(flags, 1) == 0
    end,
    in_duck = function(self, ent)
        local flags = entity.get_prop(ent, "m_fFlags")
        return bit.band(flags, 4) == 4
    end,
    get_eye_yaw = function(self, ent)
        if ent == nil then
            return
        end

        local player_ptr = get_client_entity(ientitylist, ent)
        if player_ptr == nil then
            return
        end

        if globals.chokedcommands() == 0 then
            self.last_eye_yaw =
                ffi.cast(
                "float*",
                ffi.cast("char*", ffi.cast("void**", ffi.cast("char*", player_ptr) + 0x9960)[0]) + 0x78
            )[0]
        end

        return self.last_eye_yaw
    end,
    get_closest_angle = function(self, max, min, dir, ang)
        -- Calculate the absolute angular difference between d and a, b, and c
        max = self.helpers:normalize(max)
        min = self.helpers:normalize(min)
        dir = self.helpers:normalize(dir)
        ang = self.helpers:normalize(ang)

        --check if ang is between max and min and also in the same side as dir
        local diff_maxang = math.abs((max - ang + 180) % 360 - 180)
        local diff_minang = math.abs((min - ang + 180) % 360 - 180)
        local diff_maxdir = math.abs((max - dir + 180) % 360 - 180)
        local diff_mindir = math.abs((min - dir + 180) % 360 - 180)
        local diff_minmax = math.abs((min - max + 180) % 360 - 180)

        local ang_side = diff_maxang > diff_minmax or diff_minang > diff_minmax

        local dir_side = diff_maxdir > diff_minmax or diff_mindir > diff_minmax

        if dir_side ~= ang_side then
            if diff_minang < diff_maxang then
                return 0
            else
                return 1
            end
            return
        end

        return 2
    end,
    get_freestanding_side = function(self, data)
        local me = entity.get_local_player()
        local target = client.current_threat()
        local _, yaw = client.camera_angles()
        local pos = vector(client.eye_position())

        if not target then
            return 2
        end

        _, yaw = (pos - vector(entity.get_origin(target))):angles()

        local yaw_offset = data.offset
        local yaw_jitter_type = string.lower(data.type)
        local yaw_jitter_amount = data.value

        local offset = math.abs(yaw_jitter_amount)

        if yaw_jitter_type == "skitter" then
            offset = math.abs(yaw_jitter_amount) + 33
        elseif yaw_jitter_type == "offset" then
            offset = math.max(0, yaw_jitter_amount)
        elseif yaw_jitter_type == "center" then
            offset = math.abs(yaw_jitter_amount) / 2
        end

        local max_yaw = self.helpers:normalize(yaw + yaw_offset + offset)

        local min_offset = offset
        if yaw_jitter_type == "offset" then
            min_offset = math.abs(math.min(0, yaw_jitter_amount))
        end

        local min_yaw = self.helpers:normalize(yaw + yaw_offset - min_offset)

        local current_yaw = self:get_eye_yaw(me)

        local left_offset = max_yaw - current_yaw
        local right_offset = min_yaw - current_yaw

        local closest = self:get_closest_angle(min_yaw, max_yaw, yaw, current_yaw)

        return closest
    end,
    get_state = function(self)
        local me = entity.get_local_player()
        local velocity = vector(entity.get_prop(me, "m_vecVelocity")):length2d()
        local duck = self:in_duck(me) or ui.get(self.ref.rage.fd[1])
        local state = velocity > 1.5 and "run" or "stand"

        if self:in_air(me) or self.antiaim.air == 1 then
            state = duck and "duck jump" or "jump"
        elseif velocity > 1.5 and duck then
            state = "duck move"
        elseif ui.get(self.ref.slow_motion[1]) and ui.get(self.ref.slow_motion[2]) then
            state = "slow walk"
        elseif duck then
            state = "duck"
        end
        if globals.tickcount() ~= self.last_tick then
            self.was_in_air = self:in_air(me)
            self.last_tick = globals.tickcount()
        end
        return state
    end,
    get_team = function(self)
        local me = entity.get_local_player()
        local index = entity.get_prop(me, "m_iTeamNum")

        return index == 2 and "t" or "ct"
    end,
    loop = function(arr, func)
        if type(arr) == "table" and arr.__type == "pui::element" then
            func(arr)
        else
            for k, v in pairs(arr) do
                loop(v, func)
            end
        end
    end,
    get_charge = function()
        local me = entity.get_local_player()
        local simulation_time = entity.get_prop(entity.get_local_player(), "m_flSimulationTime")
        return (globals.tickcount() - simulation_time / globals.tickinterval())
    end
}:struct "config" {
    configs = {},
    write_file = function(self, path, data)
        if not data or type(path) ~= "string" then
            return
        end

        return writefile(path, json.stringify(data))
    end,
    update_name = function(self)
        local index = self.ui.menu.cfg.list()
        local i = 0

        for k, v in pairs(self.configs) do
            if index == i or index == 0 then
                return self.ui.menu.cfg.name(k)
            end
            i = i + 1
        end
    end,
    update_configs = function(self)
        local names = {}
        for k, v in pairs(self.configs) do
            table.insert(names, k)
        end

        if #names > 0 then
            self.ui.menu.cfg.list:update(names)
        end
        self:write_file("ambanireborn_configs.txt", self.configs)
        self:update_name()
    end,
    setup = function(self)
        local data = readfile("ambanireborn_configs.txt")
        if data == nil then
            self.configs = {}
            return
        end

        self.configs = json.parse(data)

        self:update_configs()

        self:update_name()
    end,
    export_config = function(self, ...)
        local config = pui.setup({self.ui.menu.global, self.ui.menu.aa, self.ui.menu.misc, self.ui.menu.vis})

        local data = config:save()
        local encrypted = base64.encode(json.stringify(data))

        return encrypted
    end,
    export_state = function(self, team, state)
        local config = pui.setup({self.ui.menu.aa.states[team][state]})

        local data = config:save()
        local encrypted = base64.encode(json.stringify(data))

        return encrypted
    end,
    export_team = function(self, team)
        local config = pui.setup({self.ui.menu.aa.states[team]})

        local data = config:save()
        local encrypted = base64.encode(json.stringify(data))

        return encrypted
    end,
    export = function(self, type, ...)
        local success, result = pcall(self["export_" .. type], self, ...)
        if not success then
            print(result)
            return
        end

        return "{ambani:" .. type .. "}:" .. result
    end,
    import_config = function(self, encrypted)
        local data = json.parse(base64.decode(encrypted))

        local config = pui.setup({self.ui.menu.global, self.ui.menu.aa, self.ui.menu.misc, self.ui.menu.vis})
        config:load(data)
    end,
    import_state = function(self, encrypted, team, state)
        local data = json.parse(base64.decode(encrypted))

        local config = pui.setup({self.ui.menu.aa.states[team][state]})
        config:load(data)
    end,
    import_team = function(self, encrypted, team)
        local data = json.parse(base64.decode(encrypted))

        local config = pui.setup({self.ui.menu.aa.states[team]})
        config:load(data)
    end,
    import = function(self, data, type, ...)
        local name = data:match("{ambani:(.+)}")
        if not name or name ~= type then
            return error("This is not valid ambani data. 1")
        end

        local success, err = pcall(self["import_" .. name], self, data:gsub("{ambani:" .. name .. "}:", ""), ...)
        if not success then
            print(err)
            return error("This is not valid ambani data. 2")
        end
    end,
    save = function(self)
        local name = self.ui.menu.cfg.name()
        if name:match("%w") == nil then
            return print("Invalid config name")
        end

        local data = self:export("config")

        self.configs[name] = data

        self:update_configs()
    end,
    load = function(self)
        local name = self.ui.menu.cfg.name()
        local data = self.configs[name]
        if not data then
            return print("Invalid config name")
        end

        self:import(data, "config")
    end,
    delete = function(self)
        local name = self.ui.menu.cfg.name()
        local data = self.configs[name]
        if not data then
            return print("Invalid config name")
        end

        self.configs[name] = nil

        self:update_configs()
    end
}:struct "prediction" {
    run = function(self, ent, ticks)
        local origin = vector(entity.hitbox_position(ent, 3))
        local velocity = vector(entity.get_prop(ent, "m_vecVelocity"))
        velocity.z = 0
        local predicted = origin + velocity * globals.tickinterval() * ticks

        return {
            origin = predicted
        }
    end
}:struct "fakelag" {
    send_packet = true,
    get_limit = function(self)
        if not ui.get(self.ref.fakelag.enable[1]) then
            return 1
        end

        local limit = ui.get(self.ref.fakelag.limit[1])
        local charge = self.helpers:get_charge()

        local dt = ui.get(self.ref.rage.dt[1]) and ui.get(self.ref.rage.dt[2])
        local os = ui.get(self.ref.rage.os[1]) and ui.get(self.ref.rage.os[2])

        if (dt or os) and not ui.get(self.ref.rage.fd[1]) then
            if charge > 0 then
                limit = 1
            else
                limit = ui.get(self.ref.rage.dt_limit[1])
            end
        end

        return limit
    end,
    run = function(self, cmd)
        local limit = self:get_limit()

        if cmd.chokedcommands < limit and (not cmd.no_choke or (cmd.chokedcommands == 0 and limit == 1)) then
            self.send_packet = false
            cmd.no_choke = false
        else
            cmd.no_choke = true
            self.send_packet = true
        end

        if self.antiaim.lagtype == "tick" then
            cmd.allow_send_packet = self.antiaim.side_counter % self.antiaim.tickamount == 1
            cmd.no_choke = self.antiaim.side_counter % self.antiaim.tickamount == 1
        elseif lagtype == "unchoked" then
            cmd.allow_send_packet = false
            cmd.no_choke = false
        else
            cmd.allow_send_packet = self.send_packet
        end
        
        return self.send_packet
    end
} :struct 'desync' {
	switch_move = true,

	get_yaw_base = function (self, base)
		local threat = client.current_threat()
		local _, yaw = client.camera_angles()
		if base == "at targets" and threat then
			local pos = vector(entity.get_origin(entity.get_local_player()))
			local epos = vector(entity.get_origin(threat))
	
			_, yaw = pos:to(epos):angles()
		end
	
		return yaw
	end,

	do_micromovements = function(self, cmd, send_packet)
		local me = entity.get_local_player()
		local speed = 1.01
		local vel = vector(entity.get_prop(me, "m_vecVelocity")):length2d()

		if vel > 3 then
			return
		end
        local weapon_ent = entity.get_player_weapon(me)
        local weapon = entity.get_classname(weapon_ent)
        if weapon == nil then
            return false
        end

		if self.helpers:in_duck(me) or ui.get(self.ref.rage.fd[1]) then
			speed = speed * 2.94117647
		end

		self.switch_move = self.switch_move or false
        if not weapon:find("Grenade") then
            if self.switch_move then
                cmd.sidemove = cmd.sidemove + speed
            else
                cmd.sidemove = cmd.sidemove - speed
            end
        end

		self.switch_move = not self.switch_move
	end,

	can_desync = function (self, cmd)
		local me = entity.get_local_player()

		if cmd.in_use == 1 then
			return false
		end
		local weapon_ent = entity.get_player_weapon(me)
		if cmd.in_attack == 1 then
			local weapon = entity.get_classname(weapon_ent)
			if weapon == nil then
				return false
			end
			if weapon:find("Grenade") then
				self.globals.nade = globals.tickcount()
			else
				if math.max(entity.get_prop(weapon_ent, "m_flNextPrimaryAttack"), entity.get_prop(me, "m_flNextAttack")) - globals.tickinterval() - globals.curtime() < 0 then
					return false
				end
			end
		end
		local throw = entity.get_prop(weapon_ent, "m_fThrowTime")

		if self.globals.nade + 15 == globals.tickcount() or (throw ~= nil and throw ~= 0) then 
			return false 
		end
		if entity.get_prop(entity.get_game_rules(), "m_bFreezePeriod") == 1 then
			return false
		end
	
		if entity.get_prop(me, "m_MoveType") == 9 or self.globals.in_ladder > globals.tickcount() then
			return false
		end
		if entity.get_prop(me, "m_MoveType") == 10 then
			return false
		end
	
		return true
	end,

    movementjitter = function(self, cmd)
        local me = entity.get_local_player()
        local weapon_ent = entity.get_player_weapon(me)
        if not weapon_ent then
            return
        end
        local weapon = csgo_weapons(weapon_ent)
        if not weapon then
            return
        end
        local data = self.helpers:get_state()
        local velocity = vector(entity.get_prop(me, "m_vecVelocity")):length2d()
        local max_player_speed = (entity.get_prop(me, "m_bIsScoped") == 1) and weapon.max_player_speed_alt or weapon.max_player_speed
    
        -- Introduce random variability
        local random_factor = math.random(85, 115) / 100  -- Randomize within ±15% of base
        local jitter_offset = math.random(-10, 10) / 100  -- Additional small jitter
    
        local max_achieved = false
        local adjusted_max_speed = max_player_speed * random_factor
        local speed = max_achieved and adjusted_max_speed or adjusted_max_speed * (1.9 + jitter_offset)
    
        if max_achieved then
            if velocity >= adjusted_max_speed * (1.98 + jitter_offset) then
                max_achieved = false
            end
        elseif velocity <= adjusted_max_speed * (1.9 + jitter_offset) then
            max_achieved = true
        end
    
        -- Apply randomized speed settings
        local side_speed = math.random(speed * 0.9, speed * 1.1) / 2
        local forward_speed = math.random(speed * 0.9, speed * 1.1) / 2
        local back_speed = math.random(speed * 0.9, speed * 1.1) / 2

        cvar.cl_sidespeed:set_int(side_speed)
        cvar.cl_forwardspeed:set_int(forward_speed)
        cvar.cl_backspeed:set_int(back_speed)
    end,

	run = function (self, cmd, send_packet, data)
		if not self:can_desync(cmd) then
			return
		end

		self:do_micromovements(cmd, send_packet)
        self:movementjitter(cmd)
		local yaw = self:get_yaw_base(data.base)

		if send_packet then
			cmd.pitch = data.pitch or 90

			cmd.yaw = yaw + 180 + data.offset + data.d_random_fluctuation
		else
			cmd.pitch = 90
            if data.body_yaw == "randomized" then
			    cmd.yaw = yaw + 180 + data.offset + (math.random(0, 1) == 1 and 120 or -120)
            else
                cmd.yaw = yaw + 180 + data.offset + (data.side == 2 and (math.random(0, 1) == 1 and 120 or -120) or (data.jitter_method == "tickbase" and (data.side == 0 and 120 or -120) or (data.side == 0 and 60 or -60)))
            end
        end
	end
}:struct "antiaim" {
    side = 0,
    last_rand = 0,
    skitter_counter = 0,
    last_skitter = 0,
    last_count = 0,
    side_switch = false,
    side_counter = 0,
    cycle = 0,
	counter = 0,
    manual_side = 0,
	hold_time = 0,
	hold_delay = 0,
	switch_delay = 0,
    lagtype = "tickbase",
    tickamount = 0,
    freestanding_side = 0,
    air = false,
    bodyyawsafety = false,
    defensivevalue = 0,
    random_fluctuation = 0,
    flick_state = false,
    anti_backstab = function(self)
        local me = entity.get_local_player()
        local target = client.current_threat()
        if not target then
            return false
        end

        local weapon_ent = entity.get_player_weapon(target)

        if not weapon_ent then
            return false
        end

        local weapon_name = entity.get_classname(weapon_ent)

        if not weapon_name:find("Knife") then
            return false
        end

        local lpos = vector(entity.get_origin(me))
        local epos = vector(entity.get_origin(target))

        local predicted = self.prediction:run(target, 16)

        return epos:dist2d(lpos) < 228 or predicted.origin:dist2d(lpos) < 228
    end,
    calculate_additional_states = function(self, team, state)
        local dt = (ui.get(self.ref.rage.dt[1]) and ui.get(self.ref.rage.dt[2]))
        local os = (ui.get(self.ref.rage.os[1]) and ui.get(self.ref.rage.os[2]))
        local fd = ui.get(self.ref.rage.fd[1])

        if self.ui.menu.aa.states[team]["fakelag"].enable() and ((not dt and not os) or fd) then
            state = "fakelag"
        end

        if self.ui.menu.aa.states[team]["hideshots"].enable() and os and not dt and not fd then
            state = "hideshots"
        end

        return state
    end,
    get_best_side = function(self, opposite)
        local me = entity.get_local_player()
        local eye = vector(client.eye_position())
        local target = client.current_threat()
        local _, yaw = client.camera_angles()
        local epos
    
        if target then
            -- Predict the target's future position
            local target_vel = vector(entity.get_prop(target, "m_vecVelocity[0]"))
            local target_pred_pos = vector(entity.get_origin(target)) + target_vel:scaled(0.25) -- Predict 0.25 seconds ahead
            epos = target_pred_pos + vector(0, 0, 64)
            _, yaw = (epos - eye):angles()
        end
    
        -- Predict the local player's future position
        local me_vel = vector(entity.get_prop(me, "m_vecVelocity[0]"))
        local me_pred_pos = eye + me_vel:scaled(0.25) -- Predict 0.25 seconds ahead
    
        local angles = {60, 45, 30, -30, -45, -60}
        local data = {left = 0, right = 0}
    
        for _, angle in ipairs(angles) do
            local forward = vector():init_from_angles(0, yaw + 180 + angle, 0)
            local vec = me_pred_pos + forward:scaled(128)
    
            if target then
                local _, dmg = client.trace_bullet(target, epos.x, epos.y, epos.z, vec.x, vec.y, vec.z, me)
                data[angle < 0 and "left" or "right"] = data[angle < 0 and "left" or "right"] + dmg
            else
                local fraction = client.trace_line(me, me_pred_pos.x, me_pred_pos.y, me_pred_pos.z, vec.x, vec.y, vec.z)
                data[angle < 0 and "left" or "right"] = data[angle < 0 and "left" or "right"] + fraction
            end
        end
    
        local left_score = data.left
        local right_score = data.right
    
        -- Determine the safest option
        local safety_threshold = 0.8 -- Adjust this value to control the sensitivity of the jittering behavior
        local optimal_score = math.max(left_score, right_score)
        if left_score == 0 and right_score == 0 then
            -- If there are no viable options, jitter between left and right
            return 2
        elseif optimal_score / (left_score + right_score) >= safety_threshold then
            -- If one side is significantly safer, return the appropriate direction
            return optimal_score == left_score and (opposite and 1 or 0) or (opposite and 0 or 1)
        else
            -- If neither side is significantly safer, jitter between left and right
            return 2
        end
    end,
    get_manual = function(self)
        local me = entity.get_local_player()

        local left = self.ui.menu.misc.manual_left:get()
        local right = self.ui.menu.misc.manual_right:get()
        local forward = self.ui.menu.misc.manual_forward:get()

        if self.last_forward == nil then
            self.last_forward, self.last_right, self.last_left = forward, right, left
        end

        if left ~= self.last_left then
            if self.manual_side == 1 then
                self.manual_side = nil
            else
                self.manual_side = 1
            end
        end

        if right ~= self.last_right then
            if self.manual_side == 2 then
                self.manual_side = nil
            else
                self.manual_side = 2
            end
        end

        if forward ~= self.last_forward then
            if self.manual_side == 3 then
                self.manual_side = nil
            else
                self.manual_side = 3
            end
        end

        self.last_forward, self.last_right, self.last_left = forward, right, left

        if not self.manual_side then
            return
        end

        return ({-90, 90, 180})[self.manual_side]
    end,
    run = function(self, cmd)
        local me = entity.get_local_player()

        if not entity.is_alive(me) then
            return
        end

        local state = self.helpers:get_state()
        local team = self.helpers:get_team()
        state = self:calculate_additional_states(team, state)

        if self.ui.menu.aa.mode() == "builder" then
            self:set_builder(cmd, state, team)
        else
            self:set_preset(cmd, state, team)
        end
    end,
    set_builder = function(self, cmd, state, team)
        if not self.ui.menu.aa.states[team][state].enable() then
            state = "global"
        end

        local data = {}

        for k, v in pairs(self.ui.menu.aa.states[team][state]) do
            data[k] = v()
        end

        self:set(cmd, data)
    end,
    set_preset = function(self, cmd, state, team)
        local preset = self.ui.menu.aa.preset_list:get()

        local presets = {
            [0] = function()
                local preset_data = json.parse(global_data_saved_somewhere)

                if not preset_data[team][state].enable then
                    state = "global"
                end

                local data = {}

                for k, v in pairs(preset_data[team][state]) do
                    data[k] = v
                end

                self:set(cmd, data)
            end,
            [1] = function()
                local preset_data = json.parse(global_data_saved_somewhere2)

                if not preset_data[team][state].enable then
                    state = "global"
                end

                local data = {}

                for k, v in pairs(preset_data[team][state]) do
                    data[k] = v
                end

                self:set(cmd, data)
            end
        }

        return presets[preset](cmd)
    end,
    airtick = function(self, cmd)
        cmd.force_defensive = true
    end,
    animations = function(self)
        local me = entity.get_local_player()

        if not entity.is_alive(me) then
            return
        end

        local self_index = entity_lib.new(me)
        local self_anim_overlay = self_index:get_anim_overlay(6)

        if not self_anim_overlay then
            return
        end

        local x_velocity = entity.get_prop(me, "m_flPoseParameter", 7)
        local state = self.helpers:get_state()

        if
            string.find(state, "jump") and
                self.helpers:contains(self.ui.menu.misc.animations_selector:get(), "walk in air")
         then
            self_anim_overlay.weight = 1
            self_anim_overlay.cycle = 0
        end

        if self.helpers:contains(self.ui.menu.misc.animations_selector:get(), "moon walk") then
            self_anim_overlay.cycle = 0.5
        end
        
		if self.helpers:contains(self.ui.menu.misc.animations_selector:get(), "leg fucker") and not string.find(state, "jump") then
			entity.set_prop(me, "m_flPoseParameter", client.random_float(0, 1), client.random_float(0, 3))
        end

        if self.helpers:contains(self.ui.menu.misc.animations_selector:get(), "static legs") then
            entity.set_prop(me, "m_flPoseParameter", 1, 6)
        end

        if self.helpers:contains(self.ui.menu.misc.animations_selector:get(), "slide on slow walk") and (ui.get(self.ref.slow_motion[1]) and ui.get(self.ref.slow_motion[2])) then
            entity.set_prop(me, "m_flPoseParameter", 0, 9)
        end

        --self_anim_overlay.sequence = 2 

        --globals.tickcount() % 4 == 0 and 232 or 11
    end,
    get_defensive = function(self, conditions, state)
        local target = client.current_threat()
        local me = entity.get_local_player()
        if self.helpers:contains(conditions, "always") then
            return true
        end

        if self.helpers:contains(conditions, "on weapon switch") then
            local next_attack = entity.get_prop(me, "m_flNextAttack") - globals.curtime()
            if next_attack / globals.tickinterval() > self.defensive.defensive + 2 then
                return true
            end
        end

        if self.helpers:contains(conditions, "on reload") then
            local weapon = entity.get_player_weapon(me)
            if weapon then
                local next_attack = entity.get_prop(me, "m_flNextAttack") - globals.curtime()
                local next_primary_attack = entity.get_prop(weapon, "m_flNextPrimaryAttack") - globals.curtime()

                if
                    next_attack > 0 and next_primary_attack > 0 and
                        next_attack * globals.tickinterval() > self.defensive.defensive
                 then
                    return true
                end
            end
        end

        if self.helpers:contains(conditions, "on hittable") and entity_has_flag(target, "HIT") then
            return true
        end

        if self.helpers:contains(conditions, "on dormant peek") and target then
            local weapon_ent = entity.get_player_weapon(target)
            if entity.is_dormant(target) and weapon_ent then
                if entity_has_flag(me, "HIT") then
                    return true
                end

                local weapon = csgo_weapons(weapon_ent)

                local predicted = self.prediction:run(me, 14).origin
                local origin = vector(entity.get_origin(me))

                local offset = predicted - origin
                local biggest_damage = 0

                for i = 2, 8 do
                    local to = vector(entity.hitbox_position(me, i)) + offset
                    local from = vector(entity.get_origin(target)) + vector(0, 0, 64)

                    local _, dmg = client.trace_bullet(target, from.x, from.y, from.z, to.x, to.y, to.z, target)

                    if dmg > biggest_damage then
                        biggest_damage = dmg
                    end
                end

                if biggest_damage > weapon.damage / 3 then
                    print("DORMANT PEEK")
                    return true
                end

                print "-"
            end
        end

        if
            self.helpers:contains(conditions, "on freestand") and self.ui.menu.misc.freestanding:get_hotkey() and
                not (self.ui.menu.misc.freestanding:get("activate disablers") and
                    self.ui.menu.misc.freestanding_disablers:get(state))
         then
            return true
        end
    end,

    create_advanced_jitter = function(self)
        self.jitter_data = self.jitter_data or {
            tick = 0,
            last_value = 0,
            last_side = "left",
            cycle_tick = 0,

            angles = {
                left = {35},
                right = {-37}
            },

            pattern_sequence = {"left", "right", "left", "left", "right", "left", "right", "right", "left", "right", "left", "right", "left", "right", "left", "right", "left", "right", "left", "right", "right", "right"},
            pattern_index = 1,

            vel_history = {},

            hold_duration = math.random(0, 1),
            hold_tick = 0
        }
    
        -- Function to calculate smoothed velocity
        get_smoothed_velocity = function()
            local local_player = entity.get_local_player()
            local x = entity.get_prop(local_player, "m_vecVelocity[0]")
            local y = entity.get_prop(local_player, "m_vecVelocity[1]")
            local current_vel = math.sqrt(x * x + y * y)
    
            -- Store last few velocities for smoothing
            table.insert(self.jitter_data.vel_history, current_vel)
            if #self.jitter_data.vel_history > 3 then
                table.remove(self.jitter_data.vel_history, 1)
            end
    
            -- Return smoothed velocity
            local sum = 0
            for _, vel in ipairs(self.jitter_data.vel_history) do
                sum = sum + vel
            end
            return sum / #self.jitter_data.vel_history
        end
    
        -- Detect if the player is in the air
        is_in_air = function()
            local local_player = entity.get_local_player()
            local flags = entity.get_prop(local_player, "m_fFlags")
            return bit.band(flags, 1) == 0
        end
    
        -- Calculate distance to nearest threat
        get_threat_distance = function()
            local target = client.current_threat()
            if target then
                local local_player = entity.get_local_player()
                local local_origin = {entity.get_prop(local_player, "m_vecOrigin")}
                local target_origin = {entity.get_prop(target, "m_vecOrigin")}
                local dx = local_origin[1] - target_origin[1]
                local dy = local_origin[2] - target_origin[2]
                return math.sqrt(dx * dx + dy * dy)
            end
            return 1000
        end
    
        calculate_jitter = function(cmd, data)
            if globals.chokedcommands() == 0 then
                self.jitter_data.tick = self.jitter_data.tick + 1
    
                local velocity = get_smoothed_velocity()
                local in_air = is_in_air()
                local threat_distance = get_threat_distance()
    
                -- Check if it's time to switch sides based on hold duration
                if self.jitter_data.hold_tick >= self.jitter_data.hold_duration then
                    -- Switch sides and reset hold counter and random hold duration
                    self.jitter_data.pattern_index = (self.jitter_data.pattern_index % #self.jitter_data.pattern_sequence) + 1
                    self.jitter_data.last_side = self.jitter_data.pattern_sequence[self.jitter_data.pattern_index]
                    self.jitter_data.hold_tick = 0
                    self.jitter_data.hold_duration = math.random(0, 1)  -- Randomize hold duration
                else
                    self.jitter_data.hold_tick = self.jitter_data.hold_tick + 1
                end
    
                -- Select base angle based on the current side
                local side = self.jitter_data.last_side
                local angle_index = math.random(1, #self.jitter_data.angles[side])
                local base_angle = self.jitter_data.angles[side][angle_index]
    
                -- Adjust the angle based on velocity
                local final_angle = base_angle
                if velocity > 250 then
                    local vel_factor = math.min(velocity / 280, 1)
                    final_angle = final_angle * (1 - vel_factor * 0.35)  -- Sensitivity to speed
                end
                if in_air then
                    final_angle = final_angle * (1.35 + math.sin(self.jitter_data.tick * 0.25) * 0.2)  -- Increased air jitter
                end
    
                -- Apply distance scaling when near the threat
                if threat_distance < 300 then
                    local dist_factor = math.min((300 - threat_distance) / 300, 1)
                    final_angle = final_angle * (1 + dist_factor * 0.35)
                end
    
                -- Micro-variations for jitter
                local pitch_variation = math.sin(self.jitter_data.tick * 0.6) * 2.0
                local yaw_variation = math.cos(self.jitter_data.tick * 0.65) * 2.5
                final_angle = final_angle + pitch_variation + yaw_variation
    
                -- Add randomized angle jumps occasionally to keep things unpredictable
                if self.jitter_data.tick % math.random(3, 5) == 0 then
                    final_angle = final_angle + math.random(0, 9)
                end
    
                -- Store and return the calculated angle
                self.jitter_data.last_value = final_angle
                local best_side = self:get_best_side()
                if best_side == 2 then
                    self.jitter_data.last_value = final_angle
                else
                    self.jitter_data.last_value = final_angle * 1.2
                end
                return final_angle
            end
    
            return self.jitter_data.last_value
        end
    
        return calculate_jitter
    end,
    
    set = function(self, cmd, data)
        local state = self.helpers:get_state()
        local delay = {math.random(1, math.random(3, 4)), 2, 4, 5}
        local manual = self:get_manual()
        local delayed = true

        if globals.chokedcommands() == 0 and not data.randomize_delays then
            if self.hold_delay + 1 >= data.hold_delay then 
                if self.hold_time >= data.hold_time then
                    if self.switch_delay >= data.switch_delay then 
                        self.side = self.side == 1 and 0 or 1
                        self.skitter_counter = self.skitter_counter + 1
                        self.hold_delay = 0
                        self.hold_time = 0
                        self.switch_delay = 0 
                    else
                        self.switch_delay = self.switch_delay + 1 
                    end
                else
                    self.hold_time = self.hold_time + 1 
                end
            else
                if self.switch_delay >= data.switch_delay then
                    self.side = self.side == 1 and 0 or 1
                    self.skitter_counter = self.skitter_counter + 1
                    self.switch_delay = 0
                else
                    self.switch_delay = self.switch_delay + 1
                end
                self.hold_delay = self.hold_delay + 1
            end
        end
        
        if globals.chokedcommands() == 0 and data.randomize_delays then
            if self.hold_delay + 1 >= math.random(0, data.hold_delay) then 
                if self.hold_time >= math.random(0, data.hold_time) then
                    if self.switch_delay >= math.random(0, data.switch_delay) then 
                        self.side = self.side == 1 and 0 or 1
                        self.skitter_counter = self.skitter_counter + 1
                        self.hold_delay = 0
                        self.hold_time = 0
                        self.switch_delay = 0 
                    else
                        self.switch_delay = self.switch_delay + 1 
                    end
                else
                    self.hold_time = self.hold_time + 1 
                end
            else
                if self.switch_delay >= math.random(0, data.switch_delay) then
                    self.side = self.side == 1 and 0 or 1
                    self.skitter_counter = self.skitter_counter + 1
                    self.switch_delay = 0
                else
                    self.switch_delay = self.switch_delay + 1
                end
                self.hold_delay = self.hold_delay + 1
            end
        end

        local best_side = self:get_best_side()
        local side = self.side
        local body_yaw = data.body_yaw
        local pitch = "default"
        if best_side == 2 then
            self.bodyyawsafety = true
        else
            self.bodyyawsafety = false
        end
        if body_yaw == "jitter" then
            body_yaw = "static"
        else
            if data.body_yaw_side == "left" then
                side = 1
            elseif data.body_yaw_side == "right" then
                side = 0
            else
                side = best_side
            end
        end

        local yaw_offset = 0
        if data.yaw_jitter == "offset" then
            if self.side == 1 then
                yaw_offset = yaw_offset + data.yaw_jitter_add
            end
        elseif data.yaw_jitter == "center" then
            yaw_offset = yaw_offset + (self.side == 1 and data.yaw_jitter_add / 2 or -data.yaw_jitter_add / 2)
        elseif data.yaw_jitter == "random" then
            local rand = math.random(0, data.yaw_jitter_add) - data.yaw_jitter_add / 2
            if not delayed then
                yaw_offset = yaw_offset + rand

                self.last_rand = rand
            else
                self.last_rand = rand
                yaw_offset = yaw_offset + self.last_rand
            end
        elseif data.yaw_jitter == "skitter" then
            local sequence = {0, 2, 1, 0, 2, 1, 0, 1, 2, 0, 1, 2, 0, 1, 2}

            local next_side = 0
            if not self.skitter_counter then
                self.skitter_counter = 1
            end
            
            if self.skitter_counter >= #sequence then
                self.skitter_counter = 1
            else
                self.skitter_counter = self.skitter_counter + 1
            end

            next_side = sequence[self.skitter_counter]

            self.last_skitter = next_side

            if data.body_yaw == "jitter" then
                side = next_side
            end

            if next_side == 0 then
                yaw_offset = yaw_offset - 16 - math.abs(data.yaw_jitter_add) / 2
            elseif next_side == 1 then
                yaw_offset = yaw_offset + 16 + math.abs(data.yaw_jitter_add) / 2
            end
        end

        if self.helpers:contains(data.options, "fluctuate yaw") then
            if globals.chokedcommands() == 0 then
                self.counter = (self.counter or 0) + 1

                self.random_fluctuation = math.random(0, 5)

                if self.counter % 5 == 0 then
                    self.random_fluctuation = self.random_fluctuation * -1
                end
            end
        end

        if data.body_yaw == "jitter dynamic" then
            yaw_offset = yaw_offset + (self.side == 1 and data.yaw_add_r or (self.side == 0 and data.yaw_add or 0))
        else
            yaw_offset = yaw_offset + (side == 0 and data.yaw_add_r or (side == 1 and data.yaw_add or 0))
        end

        if self.helpers:contains(data.options, "customize defensive") and self:get_defensive(data.defensive_conditions, state) then
            cmd.force_defensive = true
        end

        ui.set(self.ref.aa.freestand[1], false)
        ui.set(self.ref.aa.edge_yaw[1], self.ui.menu.misc.edge_yaw:get_hotkey())
        ui.set(self.ref.aa.freestand[2], "Always on")

        if manual then
            yaw_offset = manual
        elseif
            self.ui.menu.misc.freestanding:get_hotkey() and
                not (self.ui.menu.misc.freestanding:get("activate disablers") and
                    self.ui.menu.misc.freestanding_disablers:get(state))
        then
            ui.set(self.ref.aa.freestand[1], true)

            if self.ui.menu.misc.freestanding:get("force static") then
                yaw_offset = 0
                side = 0
            end
        elseif self.helpers:contains(data.options, "anti backstab") and self:anti_backstab() then
            yaw_offset = yaw_offset + 180
        end

        local defensive = self.defensive:predict()
        self.defensivevalue = defensive
        if data.defensive_yaw and self.helpers:contains(data.options, "customize defensive") then
            local defensive_freestand = false

            if data.defensive_freestand and ui.get(self.ref.aa.freestand[1]) then
                if defensive == 1 then
                    self.freestanding_side =
                        self.helpers:get_freestanding_side(
                        {
                            offset = 0,
                            type = data.yaw_jitter,
                            value = data.yaw_jitter_add,
                            base = data.yaw_base
                        }
                    )
                end

                if self.freestanding_side ~= 2 then
                    defensive_freestand = true

                    if defensive > 0 then
                        yaw_offset = yaw_offset + (self.freestanding_side == 1 and 120 or -120)
                        pitch = 0
                        ui.set(self.ref.aa.freestand[1], false)
                    end
                end
            end

            if data.defensive_yaw_mode == "default" and defensive > 2 and not defensive_freestand then
                yaw_offset = (side == 1) and 100 or -100 + math.random(-20, 50)
                pitch = -88
            elseif data.defensive_yaw_mode == "custom spin" and defensive > 2 then
                yaw_offset = math.abs(yaw_offset) + defensive * (360 - math.abs(yaw_offset) * 2) / 14
                pitch = 0
            end
            if data.defensive_customize and defensive > 1 then
                if data.defensive_pitch_mode == "down" then
                    pitch = 88
                elseif data.defensive_pitch_mode == "up" and defensive > 2 then
                    pitch = -88
                elseif data.defensive_pitch_mode == "zero" and defensive > 2 then
                    pitch = 0
                else
                    pitch = data.defensivecustom
                end
            end
        end
		
        if self.helpers:contains(data.options, "safe head") then
            local me = entity.get_local_player()
            local target = client.current_threat()
            if target then
                local weapon = entity.get_player_weapon(me)
                if weapon and (entity.get_classname(weapon):find("Knife") or entity.get_classname(weapon):find("Taser")) then
                    yaw_offset = 0
                    side = 2
                    pitch = 89
                end
            end
        end

        ui.set(self.ref.aa.enabled[1], true)
        ui.set(self.ref.aa.pitch[1], pitch == "default" and pitch or "custom")
        ui.set(self.ref.aa.pitch[2], type(pitch) == "number" and pitch or 0)
        ui.set(self.ref.aa.yaw_base[1], data.yaw_base)
        ui.set(self.ref.aa.yaw[1], 180)

        if data.yaw_jitter == "dynamic" then
            self.advanced_jitter = self.advanced_jitter or self:create_advanced_jitter()
            yaw_offset = yaw_offset + self.advanced_jitter(cmd, data)
            if data.body_yaw == "jitter dynamic" then
                ui.set(self.ref.aa.body_yaw[1], "static")
                ui.set(self.ref.aa.body_yaw[2], (best_side == 2) and (yaw_offset > 0 and 123 or -123) or (side == 1 and 90 or -90))
            else
                ui.set(self.ref.aa.body_yaw[1], "static")
                ui.set(self.ref.aa.body_yaw[2], math.random(0, 1) == 0 and -60 or 60)
            end
        else
            if data.body_yaw == "jitter dynamic" then
                ui.set(self.ref.aa.body_yaw[1], "static")
                ui.set(self.ref.aa.body_yaw[2], (best_side == 2) and (self.side_switch and -123 or 123) or (side == 1 and 90 or -90))
            else
                if data.body_yaw == "randomized" then
                    ui.set(self.ref.aa.body_yaw[1], "static")
                    ui.set(self.ref.aa.body_yaw[2], 0)
                else
                    ui.set(self.ref.aa.body_yaw[1], body_yaw)
                    ui.set(self.ref.aa.body_yaw[2], (side == 2) and 0 or (side == 1 and 123 or -123))
                end
            end
        end

        ui.set(self.ref.aa.yaw[2], self.helpers:normalize(yaw_offset))
        ui.set(self.ref.aa.yaw_jitter[1], "off")
        ui.set(self.ref.aa.yaw_jitter[2], 0)
    
        if manual then
            ui.set(self.ref.aa.yaw_base[1], "local view")
        end

        if globals.chokedcommands() == 0 then
            self.side_counter = self.side_counter + 1
            if self.side_counter % 1 == 0 then
                self.side_switch = not self.side_switch
            end
        end

        local send_packet = self.fakelag:run(cmd, self.lagtype, self.tickamount)
        if self.ui.menu.misc.flickexploit:get() then

            if globals.chokedcommands() == 0 then
                self.counter = (self.counter or 0) + 1

                self.random_fluctuation = math.random(0, 15)

                if self.counter % 5 == 0 then
                    self.random_fluctuation = self.random_fluctuation * -1
                end
            end
            
            cmd.force_defensive = true

            if defensive >= 2 then
                yaw_offset = self.side_switch and -70 or 70
                pitch = 90
                side = 2
                jitter_method = "tickbase"
                --self.random_fluctuation = 0
            else
                yaw_offset = 0
                pitch = 90
                side = 2
                jitter_method = "tickbase"
                --self.random_fluctuation = 0
            end
        else
            pitch = 90
        end

        if not self.ui.menu.misc.freestanding:get_hotkey() then
            self.desync:run(cmd, send_packet, {
                base = data.yaw_base,
                side = side,
                offset = yaw_offset,
                pitch = pitch,
                jitter_method = data.jitter_method,
                body_yaw = data.body_yaw,
                d_random_fluctuation = self.random_fluctuation,
            })
        end

        self.air = cmd.in_jump
        self.last_count = globals.tickcount()
        self.lagtype = data.jitter_method
        self.tickamount = math.random(data.tick1, data.tick2)
    end,
    fastladder = function(self, e)
        local local_player = entity.get_local_player()
        local pitch, yaw = client.camera_angles()
        if entity.get_prop(local_player, "m_MoveType") == 9 and self.ui.menu.misc.ladderfix() then
            e.yaw = math.floor(e.yaw+0.5)
            e.roll = 0

            if e.forwardmove > 0 then
                if pitch < 45 then
                    e.pitch = 89
                    e.in_moveright = 1
                    e.in_moveleft = 0
                    e.in_forward = 0
                    e.in_back = 1
                    if e.sidemove == 0 then
                        e.yaw = e.yaw + 90
                    end
                    if e.sidemove < 0 then
                        e.yaw = e.yaw + 150
                    end
                    if e.sidemove > 0 then
                        e.yaw = e.yaw + 30
                    end
                end 
            end
            if e.forwardmove < 0 then
                e.pitch = 89
                e.in_moveleft = 1
                e.in_moveright = 0
                e.in_forward = 1
                e.in_back = 0
                if e.sidemove == 0 then
                    e.yaw = e.yaw + 90
                end
                if e.sidemove > 0 then
                    e.yaw = e.yaw + 150
                end
                if e.sidemove < 0 then
                    e.yaw = e.yaw + 30
                end
            end
        end
    end
}:struct "resolver" {
	state = {},
	flags = {},
	counter = {},
	globals = {
		resolver_data = {}
	},
	helpers = {
		normalize = function(self, yaw)
			while yaw > 180 do yaw = yaw - 360 end
			while yaw < -180 do yaw = yaw + 360 end
			return yaw
		end,
		time_to_ticks = function(self, time)
			return math.floor(0.5 + (time / globals.tickinterval()))
		end,
		fetch_data = function(self, target)
			local target_index = entity_lib.new(target)
			local anim_overlay = target_index:get_anim_overlay(6)
			
			return {
				eye_angles = vector(entity.get_prop(target, "m_angEyeAngles")),
				simulation_time = entity.get_prop(target, "m_flSimulationTime"),
				velocity = vector(entity.get_prop(target, "m_vecVelocity")),
				duck_amount = entity.get_prop(target, "m_flDuckAmount"),
				flags = entity.get_prop(target, "m_fFlags"),
				anim_layer = {
					weight = anim_overlay and anim_overlay.weight or 0,
					cycle = anim_overlay and anim_overlay.cycle or 0,
					sequence = anim_overlay and anim_overlay.sequence or 0,
					playback_rate = anim_overlay and anim_overlay.playback_rate or 0,
				},
			}
		end,
	},
    clamp_body_yaw = function(self, value)
        return math.max(-60, math.min(60, value))
    end,

    scale_body_yaw = function(self, value)
        -- Scale the value from [-180, 180] to [-60, 60]
        return (value / 180) * 60
    end,
	jitterhelper = function(self)
		if self.ui.menu.misc.resolver() then
			local players = entity.get_players(true)
			if #players == 0 then return end
	
			local resolver_status = self.ui.menu.misc.resolver_flag()
			local current_time = globals.curtime()
	
			for _, target in ipairs(players) do
				local resolver_data = self.globals.resolver_data[target]
				if not resolver_data then
					local data = self.helpers:fetch_data(target)
					self.globals.resolver_data[target] = {
						current = data,
						last_valid_record = data,
						history = {},
						jitter_data = {
							last_angles = vector(0, 0, 0),
							jitter_samples = {},
							jitter_type = "UNKNOWN",
							jitter_range = 0,
						},
                        last_defensive_data = 0,
						last_valid_yaw = data.eye_angles.y,
						last_sim_time = self.helpers:time_to_ticks(data.simulation_time),
						defensive_active_until = 0,
						origin = vector(entity.get_prop(target, "m_vecOrigin")),
						last_move_cycle_rate = 0,
					}
				else
					local simulation_time = self.helpers:time_to_ticks(entity.get_prop(target, "m_flSimulationTime"))
					if simulation_time ~= resolver_data.current.simulation_time then
						table.insert(resolver_data.history, 1, resolver_data.current)
						local new_data = self.helpers:fetch_data(target)
						
						-- Defensive calculation
						local delta = simulation_time - resolver_data.last_sim_time
						if delta < 0 then
							resolver_data.defensive_active_until = globals.tickcount() + math.abs(delta)
						elseif delta > 0 then
							local new_origin = vector(entity.get_prop(target, "m_vecOrigin"))
							resolver_data.breaking_lc = (resolver_data.origin - new_origin):length2dsqr() > 4096
							resolver_data.origin = new_origin
						end
						resolver_data.last_sim_time = simulation_time
	
                        
						if simulation_time - resolver_data.current.simulation_time >= 1 then
							resolver_data.last_valid_record = new_data
							resolver_data.last_valid_yaw = new_data.eye_angles.y
						end
						
						resolver_data.current = new_data
						
						while #resolver_data.history > 32 do
							table.remove(resolver_data.history)
						end
	
						self:update_jitter_data(target, resolver_data)
					end
				end
                if resolver_data == nil then
                    return
                end
				if #resolver_data.history >= 7 then
					self:apply_resolver(target, resolver_data, current_time)
				end
			end
		end
	end,
	update_jitter_data = function(self, target, data)
		local current_angles = data.current.eye_angles
		local last_angles = data.jitter_data.last_angles
		local yaw_delta = self.helpers:normalize(current_angles.y - last_angles.y)

		table.insert(data.jitter_data.jitter_samples, yaw_delta)
		if #data.jitter_data.jitter_samples > 32 then
			table.remove(data.jitter_data.jitter_samples, 1)
		end

		local jitter_range = self:calculate_jitter_range(data.jitter_data.jitter_samples)
		data.jitter_data.jitter_range = jitter_range

		if jitter_range < 5 then
			data.jitter_data.jitter_type = "STATIC"
		elseif jitter_range < 40 then
			data.jitter_data.jitter_type = "SMALL"
		elseif jitter_range < 60 then
			data.jitter_data.jitter_type = "MEDIUM"
		else
			data.jitter_data.jitter_type = "LARGE"
		end

		data.jitter_data.last_angles = current_angles
	end,
	calculate_jitter_range = function(self, samples)
		local min_delta, max_delta = math.huge, -math.huge
		for _, delta in ipairs(samples) do
			min_delta = math.min(min_delta, delta)
			max_delta = math.max(max_delta, delta)
		end
		return max_delta - min_delta
	end,
    predict_next_angle = function(self, samples)
        local n = #samples
        if n < 3 then
            local sum = 0
            for _, sample in ipairs(samples) do sum = sum + sample end
            return sum / n
        end

        local sum_x, sum_y, sum_x2, sum_x3, sum_x4, sum_xy, sum_x2y = 0, 0, 0, 0, 0, 0, 0
        for i = 1, n do
            local x = i - 1
            local y = samples[i]
    
            sum_x = sum_x + x
            sum_y = sum_y + y
            sum_x2 = sum_x2 + x * x
            sum_x3 = sum_x3 + x^3
            sum_x4 = sum_x4 + x^4
            sum_xy = sum_xy + x * y
            sum_x2y = sum_x2y + x^2 * y
        end
    
        local denominator = (n * sum_x2 * sum_x4 + 2 * sum_x * sum_x2 * sum_x3 - sum_x^2 * sum_x4 - n * sum_x3^2 - sum_x2^3)
        local a = (sum_y * sum_x2 * sum_x4 + sum_x * sum_x2y * sum_x3 + sum_xy * sum_x2 * sum_x3 - sum_x * sum_x2 * sum_x2y - sum_y * sum_x3^2 - sum_xy * sum_x4 * sum_x2) / denominator
        local b = (n * sum_x2y * sum_x4 + sum_y * sum_x3 * sum_x4 + sum_xy * sum_x2 * sum_x4 - sum_xy * sum_x3^2 - sum_x2y * sum_x4 * n - sum_y * sum_x4 * sum_x2) / denominator
        local c = (n * sum_x2 * sum_x2y + sum_x * sum_xy * sum_x3 + sum_y * sum_x3 * sum_x2 - sum_y * sum_x2^2 - sum_x * sum_x3 * sum_x2y - n * sum_x2y * sum_x3) / denominator
    
        local predicted_angle_poly = a * n^2 + b * n + c

        local smoothing_factor = 0.7
        local smoothed_angle = samples[1]
        for i = 2, n do
            smoothed_angle = smoothing_factor * samples[i] + (1 - smoothing_factor) * smoothed_angle
        end

        local lag1 = samples[n] - samples[n - 1]
        local lag2 = samples[n - 1] - samples[n - 2]
        local predicted_angle_auto = samples[n] + 0.6 * lag1 + 0.3 * lag2

        local combined_prediction = (predicted_angle_poly * 0.5) + (smoothed_angle * 0.3) + (predicted_angle_auto * 0.2)
        return combined_prediction
    end,
	apply_resolver = function(self, target, data, current_time)
        local jitter_type = data.jitter_data.jitter_type
        local yaw_delta = self.helpers:normalize(data.current.eye_angles.y - data.history[1].eye_angles.y)

        if data.defensive_active_until > globals.tickcount() then
            local last_known_yaw = data.last_valid_yaw or 0 
            plist.set(target, "Force body yaw", true)
            plist.set(target, "Force body yaw value", self:clamp_body_yaw(self:scale_body_yaw(last_known_yaw)))
            self.state[target] = "DEFENSIVE"
            self.flags[target] = "DEFENSIVE"
            return
        end

        if data.is_moving and data.is_on_ground and not data.is_crouching then
            local cycle_diff = math.abs(data.move_cycle_rate - data.last_move_cycle_rate)
            if cycle_diff > 0.1 then
                plist.set(target, "Force body yaw", true)
                plist.set(target, "Force body yaw value", self:clamp_body_yaw(self:scale_body_yaw(data.current.eye_angles.y)))
                self.state[target] = "MOVING"
                self.flags[target] = "MOVING"
            else
                self:resolve_jitter(target, data, jitter_type, yaw_delta)
            end
        elseif not data.is_moving and data.is_on_ground then
            if math.abs(data.current.duck_amount - data.history[1].duck_amount) > 0.1 then
                plist.set(target, "Force body yaw", true)
                plist.set(target, "Force body yaw value", self:clamp_body_yaw(self:scale_body_yaw(data.current.eye_angles.y)))
                self.state[target] = "POSE_CHANGE"
                self.flags[target] = "POSE_CHANGE"
            else
                self:resolve_jitter(target, data, jitter_type, yaw_delta)
            end
        else
            self:resolve_jitter(target, data, jitter_type, yaw_delta)
        end

        data.last_move_cycle_rate = data.move_cycle_rate

        if math.abs(self.helpers:normalize(data.history[2].eye_angles.y - data.history[3].eye_angles.y) - 
                    self.helpers:normalize(data.history[6].eye_angles.y - data.history[7].eye_angles.y)) > 90 then
            self.state[target] = "SKITTER"
            self.flags[target] = "SKITTER"
            plist.set(target, "Force body yaw value", yaw_delta > 0 and 60 or -60)
        end
    end,

    resolve_jitter = function(self, target, data, jitter_type, yaw_delta)
        if jitter_type == "STATIC" or not resolver_flag then
            if jitter_type == "STATIC" then
                plist.set(target, "Force body yaw", false)
            end
            self.state[target] = ""
            self.flags[target] = ""
        elseif jitter_type == "SMALL" then
            local predicted_angle = self:predict_next_angle(data.jitter_data.jitter_samples)
            plist.set(target, "Force body yaw", true)
            plist.set(target, "Force body yaw value", self:clamp_body_yaw(self:scale_body_yaw(predicted_angle)))
            self.state[target] = "SMALL"
            self.flags[target] = "SMALL JITTER"
        elseif jitter_type == "MEDIUM" then
            local force_value = yaw_delta > 0 and 60 or -60
            plist.set(target, "Force body yaw", true)
            plist.set(target, "Force body yaw value", force_value)
            self.state[target] = "MEDIUM"
            self.flags[target] = "MEDIUM JITTER"
        elseif jitter_type == "LARGE" or math.abs(yaw_delta) >= 90 then
            local force_value = yaw_delta > 0 and 60 or -60
            plist.set(target, "Force body yaw", true)
            plist.set(target, "Force body yaw value", force_value)
            self.state[target] = "LARGE"
            self.flags[target] = "LARGE JITTER"
        end
    end,

    setup = function(self)
        client.register_esp_flag("JITTER{PREDICTING}", 117, 148, 250, function(entity)
            return self.flags[entity] == "SMALL JITTER" and self.ui.menu.misc.resolver_flag()
        end)
        
        client.register_esp_flag("JITTER{NORMAL}", 117, 148, 250, function(entity)
            return self.flags[entity] == "MEDIUM JITTER" and self.ui.menu.misc.resolver_flag()
        end)
        
        client.register_esp_flag("JITTER{NORMAL}", 117, 148, 250, function(entity)
            return self.flags[entity] == "LARGE JITTER" and self.ui.menu.misc.resolver_flag()
        end)
        
        client.register_esp_flag("SKITTER", 117, 148, 250, function(entity)
            return self.flags[entity] == "SKITTER" and self.ui.menu.misc.resolver_flag()
        end)

        client.register_esp_flag("JITTER{PREDICTING}", 117, 148, 250, function(entity)
            return self.flags[entity] == "DEFENSIVE" and self.ui.menu.misc.resolver_flag()
        end)

        client.register_esp_flag("MOVING", 117, 148, 250, function(entity)
            return self.flags[entity] == "MOVING" and self.ui.menu.misc.resolver_flag()
        end)

        client.register_esp_flag("POSE_CHANGE", 117, 148, 250, function(entity)
            return self.flags[entity] == "POSE_CHANGE" and self.ui.menu.misc.resolver_flag()
        end)

    end
}:struct "net_channel" {
    native_GetNetChannelInfo = vtable_bind("engine.dll", "VEngineClient014", 78, "void* (__thiscall*)(void* ecx)"),
    native_GetLatency = vtable_thunk(9, "float(__thiscall*)(void*, int)"),
    get_lerp_time = function()
        local ud_rate = cvar.cl_updaterate:get_int()

        local min_ud_rate = cvar.sv_minupdaterate:get_int()
        local max_ud_rate = cvar.sv_maxupdaterate:get_int()

        if (min_ud_rate and max_ud_rate) then
            ud_rate = max_ud_rate
        end
        local ratio = cvar.cl_interp_ratio:get_float()

        if (ratio == 0) then
            ratio = 1
        end
        local lerp = cvar.cl_interp:get_float()
        local c_min_ratio = cvar.sv_client_min_interp_ratio:get_float()
        local c_max_ratio = cvar.sv_client_max_interp_ratio:get_float()

        if (c_min_ratio and c_max_ratio and c_min_ratio ~= 1) then
            ratio = clamp(ratio, c_min_ratio, c_max_ratio)
        end
        return math.max(lerp, (ratio / ud_rate))
    end
}:struct "hitlogs"{
    hitgroup_names = {'generic', 'head', 'chest', 'stomach', 'left arm', 'right arm', 'left leg', 'right leg', 'neck', '?', 'gear'},
    time_to_ticks = function(t)
        return math.floor(0.5 + (t / globals.tickinterval()))
    end,

    aim_hit = function(self, e)
        local group = self.hitgroup_names[e.hitgroup + 1] or '?'
        if self.ui.menu.misc.hitlogs() then
            ambani_insert_log(string.format('$Ambani$ Hit $%s$ in the $%s$ for $%d$ damage ($%d$ health remaining)', entity.get_player_name(e.target), group, e.damage, entity.get_prop(e.target, 'm_iHealth')),6)
        end
        --print(string.format('Hit %s in the %s for %d damage (%d health remaining)', entity.get_player_name(e.target), group, e.damage, entity.get_prop(e.target, 'm_iHealth')))
    end, 

    aim_miss = function(self, e)
        local group = self.hitgroup_names[e.hitgroup + 1] or '?'
        if self.ui.menu.misc.hitlogs() then
            ambani_insert_log(string.format('$Ambani$ Missed $%s$ ($%s$) due to $%s$', entity.get_player_name(e.target), group, e.reason),6)
        end
        --print(string.format('Missed %s (%s) due to %s', entity.get_player_name(e.target), group, e.reason))
    end

}:struct "defensive" {
    cmd = 0,
    check = 0,
    defensive = 0,
    player_data = {},
    sim_time = globals.tickcount(),
    active_until = 0,
    ticks = 0,
    max_tickbase = 0,
    player_data = {},
    defensivevalue = 0,
    active = false,
    single_fire = {40, 9, 64, 27, 29, 35},
    defensive_active = function(self)
        local me = entity.get_local_player()
        local tickcount = globals.tickcount()
        local sim_time = entity.get_prop(me, "m_flSimulationTime")
        if sim_time == nil then
            return
        end
        local sim_diff = toticks(sim_time - self.sim_time)

        if sim_diff < 0 then
            self.active_until = tickcount + math.abs(sim_diff) -- - toticks(utils.net_channel().avg_latency[1])
        end

        self.ticks = self.helpers:clamp(self.active_until - tickcount, 0, 16)
        self.active = self.active_until > tickcount

        self.sim_time = sim_time
    end,

    unchargehelper = function(self)
        
        if not self.ui.menu.misc.uncharge_helper() then
            return false
        end

        local me = entity.get_local_player()
        
        if me == nil then
            return false
        end
       
        local tickbase_diff = entity.get_prop(me, 'm_nTickBase') - globals.tickcount()
        local dt_active = ui.get(self.ref.rage.dt[1]) and ui.get(self.ref.rage.dt[2])

        local weapon_ent = entity.get_player_weapon(me)
        local weapon = csgo_weapons(weapon_ent)

        local last_shot_time = entity.get_prop(weapon_ent, 'm_fLastShotTime')
        
        if not last_shot_time then
            return false
        end
       
        if not dt_active then
            return false
        end
       
        local single_fire_weapon = self.helpers:contains(self.single_fire, weapon.idx)
        local value = single_fire_weapon and 1.50 or 0.50
        local in_attack = globals.curtime() - last_shot_time <= value
      
        if weapon.is_revolver then
            local threat = client.current_threat()

            local next_attack = entity.get_prop(me, "m_flNextAttack")
            local next_primary_attack = entity.get_prop(entity.get_player_weapon(me), "m_flNextPrimaryAttack")
            local get_double_tap = not (math.max(next_primary_attack, next_attack) > globals.curtime()) or false
            local on_ground = self.helpers:get_state() ~= "jump" or self.helpers:get_state() ~= "duck jump"
            if threat and not get_double_tap and not on_ground and bit.band(entity.get_esp_data(threat).flags, 2048) == 2048 then
                ui.set(self.ref.rage.enabled[2], 'On hotkey', 0x0)
            else
                ui.set(self.ref.rage.enabled[2], 'Always on')
            end
        else
            if tickbase_diff > 0 and not get_double_tap then
                if in_attack then
                    ui.set(self.ref.rage.enabled[2], 'Always on')
                else
                    ui.set(self.ref.rage.enabled[2], 'On hotkey', 0x0)
                end
            else
                ui.set(self.ref.rage.enabled[2], 'Always on')
            end
        end
      
        return true
    end,
    --credits to salvatore
    predict = function(self)
        local me = entity.get_local_player()
        local tickbase = entity.get_prop(me, "m_nTickBase")

        if math.abs(tickbase - self.max_tickbase) > 64 then
            self.max_tickbase = 0
        end

        local defensive_ticks_left = 0

        if tickbase > self.max_tickbase then
            self.max_tickbase = tickbase
        elseif self.max_tickbase > tickbase then
            defensive_ticks_left = math.min(14, math.max(0, self.max_tickbase - tickbase - 1))
        end

        defensivevalue = defensive_ticks_left

        return defensive_ticks_left
    end,
    reset = function(self)
        self.check, self.defensive = 0, 0
    end,
    defensivestatus = function(self)
        local player = entity.get_local_player()
        if not entity.is_alive(player) then
            return
        end

        local origin = vector(entity.get_prop(entity.get_local_player(), "m_vecOrigin"))
        local simtime = entity.get_prop(player, "m_flSimulationTime")
        local sim_time = self.helpers:time_to_ticks(simtime)
        local player_data = self.player_data[player]
        if player_data == nil then
            self.player_data[player] = {
                last_sim_time = sim_time,
                defensive_active_until = 0,
                origin = origin
            }
        else
            local delta = sim_time - player_data.last_sim_time
            if delta < 0 then
                player_data.defensive_active_until = globals.tickcount() + math.abs(delta)
            elseif delta > 0 then
                player_data.breaking_lc = (player_data.origin - origin):length2dsqr() > 4096
                player_data.origin = origin
            end
            player_data.last_sim_time = sim_time
        end
    end
}:struct "predict" {
    accelerate = function(self, forward, target_speed, velocity)
        local current_speed = velocity.x * forward.x + velocity.y * forward.y + velocity.z * forward.z

        local speed_delta = target_speed - current_speed

        if speed_delta > 0 then
            local acceleration_speed =
                cvar.sv_accelerate:get_float() * globals.tickinterval() * math.max(250, target_speed)

            if acceleration_speed > speed_delta then
                acceleration_speed = speed_delta
            end

            velocity = velocity + (acceleration_speed * forward)
        end

        return velocity
    end,
    calculate_velocity = function(self, forward, velocity)
        local me = entity.get_local_player()
        local target_speed = 450
        local max_speed = entity.get_prop(me, "m_flMaxspeed")

        --local target_velocity = forward:normalized() * math.min(max_speed, target_speed)

        velocity = self:accelerate(forward, target_speed, velocity)

        if velocity:lengthsqr() > max_speed ^ 2 then
            velocity = (velocity / velocity:length()) * max_speed
        end

        return velocity
    end,
    run = function(self, origin, ticks, ent, forward)
        local velocity = vector(entity.get_prop(ent, "m_vecVelocity"))

        local positions = {}
        for i = 1, ticks do
            velocity = self:calculate_velocity(forward, velocity)
            origin = origin + (velocity * globals.tickinterval())
            positions[i] = origin
        end

        return positions
    end
}:struct "visuals" {
    active_fraction2 = 0,
    enabled_fraction = 0,
    origin = vector(),
    point = vector(),
    hitbox = vector(),
    max_delta = 0,
    delta = 0,
    scoped = 0,
    active_fraction = 0,
    inactive_fraction = 0,
    fs_fraction = 0,
    hide_fraction = 0,
    scoped_fraction = 0,
    ap_fraction = 0,
    weapon_fraction = 0,
    fraction = 0,
    newposx = vector(),
    newposy = vector(),
    render = function(self)
        local me = entity.get_local_player()

        if not me or not entity.is_alive(me) then
            return
        end
        local state = self.helpers:get_state()

        local ss = {client.screen_size()}
        self.ss = {
            x = ss[1],
            y = ss[2]
        }

        local r, g, b, a = self.ui.menu.vis.indicators:get_color()

        renderer.text(self.ss.x / 2, self.ss.y / 2 * 1.99, 255, 255, 255, 255 * math.abs(math.cos(globals.curtime() * 2)), "c-", 0, "AMBANI REBORN")

        local scoped_frac

        if entity.get_prop(me, "m_bIsScoped") == 1 then
            self.scoped = self.helpers:clamp(self.scoped + globals.frametime() / 0.2, 0, 1)
            scoped_frac = self.scoped ^ (1 / 2)
        else
            self.scoped = self.helpers:clamp(self.scoped - globals.frametime() / 0.2, 0, 1)
            scoped_frac = self.scoped ^ 2
        end

        local style = "default"
        if (ui.get(self.ref.thirdperson[1]) and ui.get(self.ref.thirdperson[2])) and self.ui.menu.vis.thirdpersondebug:get() then
            local predicted_position = self.prediction:run(me, 6).origin
            local current_position = vector(entity.hitbox_position(me, 2))
            local current_position2 = vector(entity.hitbox_position(me, 3))

            local offset_x, offset_y = calculate_right_side_offset(me)

            if not self.smooth_offset_x then self.smooth_offset_x = 0 end
            if not self.smooth_offset_y then self.smooth_offset_y = 0 end
            if not self.smooth_rect_pos then self.smooth_rect_pos = vector(current_position2) end

            local lerp_speed = globals.frametime() * 2 
            self.smooth_offset_x = utility_lerp(self.smooth_offset_x, offset_x, lerp_speed)
            self.smooth_offset_y = utility_lerp(self.smooth_offset_y, offset_y, lerp_speed)

            local target_pos = vector(
                current_position2.x + self.smooth_offset_x,
                current_position2.y + self.smooth_offset_y,
                current_position2.z
            )

            self.smooth_rect_pos = self.smooth_rect_pos:lerp(target_pos, globals.frametime() * 10)

            local screen_x, screen_y = renderer.world_to_screen(self.smooth_rect_pos.x, self.smooth_rect_pos.y, self.smooth_rect_pos.z)
            local current_screen_x, current_screen_y = renderer.world_to_screen(current_position.x, current_position.y, current_position.z)

            if screen_x and screen_y and current_screen_x and current_screen_y then
                drawGlowingLine(
                    current_screen_x, current_screen_y,
                    screen_x, screen_y + 40,  
                    150, 150, 150, 155  
                )
                
                -- Draw rectangle and text
                render_rectangle(screen_x, screen_y, 100, 45, 5, 5, 5, 150, 4)
                render_wave(screen_x + 1, screen_y + 12, 97, 23, 30, 0.25, {r = 150, g = 150, b = 255, a = 55})
                renderer.text(
                    screen_x + 28,
                    screen_y + 7,
                    255, 255, 255, 200,
                    "c-",            
                    0,    
                    "AMBANI DEBUG"  
                )
                renderer.text(
                    screen_x + 3,
                    screen_y + 20,
                    255, 255, 255, 200,
                    "-",            
                    0,    
                    "BODY YAW: " .. tostring(self.antiaim.bodyyawsafety):upper()  
                )

                renderer.text(
                    screen_x + 3,
                    screen_y + 30,
                    255, 255, 255, 200,
                    "-",            
                    0,    
                    "DEFENSIVE: ".. tostring(self.antiaim.defensivevalue > 0):upper() 
                )

            end
        end
        if self.ui.menu.vis.manualarrows:get() then
            local r2, g2, b2, a2 = self.ui.menu.vis.manualarrows:get_color()
            if self.antiaim.manual_side == 1 then
                renderer.text(
                    self.ss.x / 2 - 50,
                    self.ss.y / 2,
                    r2, g2, b2, a2,
                    "cb",
                    0,
                    "⮜"
                )
            elseif self.antiaim.manual_side == 2 then
                renderer.text(
                    self.ss.x / 2 + 50,
                    self.ss.y / 2,
                    r2, g2, b2, a2,
                    "cb",
                    0,
                    "⮞"
                )
            elseif self.antiaim.manual_side == 3 then
                renderer.text(
                    self.ss.x / 2,
                    self.ss.y / 2 - 50,
                    r2, g2, b2, a2,
                    "cb+",
                    0,
                    "^"
                )
            end
        end

        --#region crosshair
        if style == "default" then
            if not self.ui.menu.vis.indicators:get() then
                return
            end

            local size = "-"

            local func = string[size == "-" and "upper" or "lower"]

            local strike_w, strike_h = renderer.measure_text(size, func "a m b a n i")

            local weapon_ent = entity.get_player_weapon(me)
            local weapon = entity.get_classname(weapon_ent)
            if weapon ~= nil then
                if weapon:find("Grenade") then
                    self.weapon_fraction = self.helpers:clamp(self.weapon_fraction + globals.frametime() / 0.15, 0, 1)
                else
                    self.weapon_fraction = self.helpers:clamp(self.weapon_fraction - globals.frametime() / 0.15, 0, 1)
                end
            end
            --ctx.m_render:glow_module(x/2 + ((strike_w + 2)/2) * scoped_frac - strike_w/2 + 4, y/2 + 20, strike_w - 3, 0, 10, 0, {r, g, b, 100 * math.abs(math.cos(globals.curtime()*2))}, {r, g, b, 100 * math.abs(math.cos(globals.curtime()*2))})
            local ambanitext = self.helpers:gradienttext(globals.curtime(), func"A M B A N I", r, g, b, a)
           
            renderer.text(
                self.ss.x / 2 - 1 + ((strike_w + 6) / 2) * scoped_frac,
                self.ss.y / 2 + 30,
                255,
                255,
                255,
                255 - (150 * self.weapon_fraction),
                size .. "c-",
                0,
                ambanitext
            )

            local state_size = renderer.measure_text(size, "STATE:" .. func(state:sub(1, 1)))
            renderer.text(
                self.ss.x / 2 - 1 + ((state_size + 6) / 2) * scoped_frac,
                self.ss.y / 2 + 30 + (strike_h),
                255,
                255,
                255,
                255 - (150 * self.weapon_fraction),
                size .. "c-",
                0,
                func("STATE:" .. state:sub(1, 1))
            )

            local next_attack = entity.get_prop(me, "m_flNextAttack")
            local next_primary_attack = entity.get_prop(entity.get_player_weapon(me), "m_flNextPrimaryAttack")

            local dt_toggled = ui.get(self.ref.rage.dt[1]) and ui.get(self.ref.rage.dt[2])
            local dt_active = not (math.max(next_primary_attack, next_attack) > globals.curtime()) or false --or (ctx.helpers.defensive and ctx.helpers.defensive > ui.get(ctx.ref.dt_fl))

            if dt_toggled then
                self.active_fraction = self.helpers:clamp(self.active_fraction - globals.frametime() / 0.15, 0, 1)
            else
                self.active_fraction = self.helpers:clamp(self.active_fraction + globals.frametime() / 0.15, 0, 1)
            end

            if dt_toggled and not dt_active then
                self.inactive_fraction = self.helpers:clamp(self.inactive_fraction + globals.frametime() / 0.15, 0, 1)
            else
                self.inactive_fraction = self.helpers:clamp(self.inactive_fraction - globals.frametime() / 0.15, 0, 1)
            end

            if ui.get(self.ref.rage.os[1]) and ui.get(self.ref.rage.os[2]) then
                self.hide_fraction = self.helpers:clamp(self.hide_fraction - globals.frametime() / 0.15, 0, 1)
            else
                self.hide_fraction = self.helpers:clamp(self.hide_fraction + globals.frametime() / 0.15, 0, 1)
            end

            if self.ui.menu.misc.freestanding:get_hotkey() then
                self.fs_fraction = self.helpers:clamp(self.fs_fraction - globals.frametime() / 0.15, 0, 1)
            else
                self.fs_fraction = self.helpers:clamp(self.fs_fraction + globals.frametime() / 0.15, 0, 1)
            end

            if math.max(self.hide_fraction, self.inactive_fraction, self.active_fraction) > 0 then
                self.fraction = self.helpers:clamp(self.fraction + globals.frametime() / 0.2, 0, 1)
            else
                self.fraction = self.helpers:clamp(self.fraction - globals.frametime() / 0.2, 0, 1)
            end

            local dt_size, dt_h = renderer.measure_text(size, func "DT ")
            renderer.text(
                self.ss.x / 2 - 1 + ((dt_size + 5) / 2) * scoped_frac,
                self.ss.y / 2 + 40 + strike_h,
                255,
                255,
                255,
                255 - (150 * self.active_fraction),
                size .. "c-",
                dt_size,
                func "DT"
            )

            local hide_size = renderer.measure_text(size, func "HS ")

            renderer.text(
                self.ss.x / 2 - 1 + ((hide_size + 5) / 2) * scoped_frac,
                self.ss.y / 2 + 50 + strike_h,
                255,
                255,
                255,
                255 - (150 * self.hide_fraction),
                size .. "c-",
                hide_size,
                func "HS"
            )

            local fs_size = renderer.measure_text(size, func "FS ")

            renderer.text(
                self.ss.x / 2 - 1 + ((fs_size + 5) / 2) * scoped_frac,
                self.ss.y / 2 + 60 + strike_h,
                255,
                255,
                255,
                255 - (150 * self.fs_fraction),
                size .. "c-",
                hide_size,
                func "FS"
            )
        end
        --#endregion crosshair

        --#region arrows
        --if self.antiaim.freestanding_side == 0 and self.ui.menu.misc.freestanding:get_hotkey() then
        --  renderer.text(self.ss.x/2 + 40, self.ss.y/2, 255, 255, 255, 255, "cb", 0, '>')
        --  renderer.text(self.ss.x/2 - 40, self.ss.y/2, 255, 255, 255, 100, "cb", 0, '<')
        --elseif self.antiaim.freestanding_side == 1 then
        --  renderer.text(self.ss.x/2 - 40, self.ss.y/2, 255, 255, 255, 255, "cb", 0, '<')
        --  renderer.text(self.ss.x/2 + 40, self.ss.y/2, 255, 255, 255, 100, "cb", 0, '>')
        --end
        --#endregion arrows
    end,

    render_logs = function(self)
        local currentTime = globals.curtime()
        local frameTime = globals.frametime()
        local frames = 1.5 * frameTime
        local logSpacing = 8
        local screenWidth, screenHeight = client.screen_size()

        local red, green, blue, alpha = self.ui.menu.misc.notification_color:get_color()
    
        for index, log in pairs(logs) do
            log.time = log.time - frameTime
    
            if index > 4 then
                table.remove(logs, 1)
            end
    
            if log.time <= 0 then
                table.remove(logs, index)
            end
    
            local animationProgress = (log.anim_time - currentTime) * -0.7
            local formattedText = color_text(log.text, red, green, blue, alpha * log.color2)
            local textSize = math.floor(renderer.measure_text("c", "[Ambani] " .. formattedText) - 123)
    
            local logX = screenWidth / 2
            local logY = screenHeight / 2 + 192
            local logHeight, logWidth = 18, textSize + 5
    
            if log.time > 4.9 then
                log.color = utility_lerp(log.color, alpha, 2 * frameTime)
                log.color2 = math_clamp(log.color2 + (frameTime * 1.5), 0, 1)
                log.width = utility_lerp(log.width, 155, frames)
                log.circle = math_clamp(log.circle + (frameTime * -2), 0, 1)
                log.anim_mod = utility_lerp(log.anim_mod, log.time, frames)
                log.str_a = math_clamp(log.str_a + (frameTime * 0.5), 0, 1)
                log.height = math_clamp(log.height + (frameTime * 4), 0, 1)
                log.height2 = math_clamp(log.height2 + (log.height > 0.75 and frameTime * 7 or frameTime * -7), 0, 1)
                log.w = utility_lerp(log.w, textSize + 8, log.anim_mod)
            end
    
            if log.time < 0.5 then
                log.color = utility_lerp(log.color, -alpha, 1 * frameTime)
                log.color2 = math_clamp(log.color2 + (frameTime * -20), 0, 1)
                log.anim_mod = utility_lerp(log.anim_mod, -log.time - 5, frames)
                log.width = utility_lerp(log.width, -155, frames)
                log.height = math_clamp(log.height + (frameTime * -20), 0, 1)
                log.str_a = math_clamp(log.str_a + (frameTime * -0.5), 0, 1)
                local reversed = log.anim_mod * -1 + 1
                log.w = utility_lerp(log.w, 5, reversed)
            end
    
            if log.time > 4 and log.anim_mod <= 0 then
                table.remove(logs, index)
            end
    
            logSpacing = logSpacing + 30
            logX = logX - logWidth / 2
            logY = logY / 10 * 13.4 - logSpacing
            log.timer = utility_lerp(log.timer, animationProgress * textSize / 2, 10 * frameTime)
            render_rectangle(logX - 51, logY + 121 - 100 * log.height - 20 * log.height2, textSize + 102, 22, 150, 150, 255, 150 * log.color2, 4)
            render_rectangle(logX - 50, logY + 122 - 100 * log.height - 20 * log.height2, textSize + 100, 20, 30, 30, 30, 200 * log.color2, 4)
            render_wave(logX - 51, logY + 128 - 100 * log.height - 20 * log.height2, textSize + 100, 7, 20, 0.25, {r = red, g = green, b = blue, a = (alpha - 150) * log.color2})
            render_rectangle(logX - 47, logY + 125 - 100 * log.height - 20 * log.height2, textSize + 95, 15, 30, 30, 30, 100 * log.color2, 4)
            renderer.text(logX + textSize / 2, logY + 132 - 100 * log.height - 20 * log.height2, 255, 255, 255, alpha * log.color2, 'c', nil, formattedText)
    
            --render_wave(logX - 51, logY + 121 - 100 * log.height - 20 * log.height2, textSize + 102, 10, 20, 0.25, {r = 150, g = 150, b = 255, a = alpha * log.color2})
        end
    end    
}

for _, eid in ipairs(
    {
        {
            "load",
            function()
                ctx.ui:execute()
                ctx.config:setup()
                ctx.resolver:setup()
            end
        },
        {
            "setup_command",
            function(cmd)
                --cmd.force_defensive = 1
                ctx.antiaim:run(cmd)
                ctx.defensive:predict()
                ctx.antiaim:fastladder(cmd)
                if not ctx.defensive:unchargehelper() then
                    ui.set(ctx.ref.rage.enabled[2], 'Always on')
                end
            end
        },
        {
            "shutdown",
            function()
                ctx.ui:shutdown()
            end
        },
        {
            "run_command",
            function()
                ctx.helpers:in_ladder()
            end
        },
        {
            "paint",
            function()
                ctx.visuals:render()
			end
        },
        {
            "paint_ui",
            function()
                ctx.helpers:menu_visibility(false)
                ctx.visuals:render_logs()
            end
        },
        {
            "pre_render",
            function()
                ctx.antiaim:animations()
            end
        },
        {
            "predict_command",
            function()
                ctx.defensive:predict()
            end
        },
        {
            "aim_hit",
            function(cmd)
                ctx.hitlogs:aim_hit(cmd)
            end
        },
        {
            "aim_miss",
            function(cmd)
                ctx.hitlogs:aim_miss(cmd)
            end
        },
        {
            "level_init",
            function()
                ctx.defensive:reset()
                ctx.antiaim.peeked = 0
                ctx.globals.in_ladder = 0
            end
        },
        {
            "net_update_start",
            function()
                ctx.resolver:jitterhelper()
            end
        },
        {
            "net_update_end",
            function()
                ctx.defensive:defensivestatus()
                ctx.defensive:defensive_active()
            end
        }
    }
) do
    if eid[1] == "load" then
        eid[2]()
    else
        client.set_event_callback(eid[1], eid[2])
    end
end
--client.register_esp_flag("", 255, 246, 210, function(arg) return resolver_status, resolver_flag[arg] end)
