-- не реверс пж

--Время 6 утра, я не хочу спааать...


lua_name = 'talk.lua'
branch = 'stable'
version = 'хуй'
--user_name = common.get_username()

local conditions = {'standing', 'moving', 'walking', 'crouching', 'sneaking', 'aerobic', 'aerobic+'}

-- libs

local libs = {
    pui = require 'gamesense/pui',
    ffi = require 'ffi',
    vector = require 'vector',
    aa_func = require 'gamesense/antiaim_funcs',
    base64 = require 'gamesense/base64',
    clipboard = require 'gamesense/clipboard',
    c_entity = require 'gamesense/entity',
    weapons = require 'gamesense/csgo_weapons',
    surface = require("gamesense/surface"),
    http = require("gamesense/http"),
}

local fonts = {
    lucida_console_font = libs.surface.create_font("Lucida Console", 10, 400, {0x080})
}

local VTable = {
    Entry = function(instance, index, type)
        return libs.ffi.cast(type, (libs.ffi.cast("void***", instance)[0])[index])
    end,
    Bind = function(self, module, interface, index, typestring)
        local instance = client.create_interface(module, interface)
        local fnptr = self.Entry(instance, index, libs.ffi.typeof(typestring))
        return function(...) return fnptr(instance, ...) end
    end
}

local function color_print(...)
    for i, data in ipairs({...}) do
        local r, g, b, text = 255, 255, 255, data
        if type(data) == 'table' then r, g, b, text = unpack(data) end
        client.color_log(r, g, b, i == #{...} and text or (text..'\0'))
    end
end

local native_get_client_entity = VTable:Bind("client.dll", "VClientEntityList003", 3, "void*(__thiscall*)(void*, int)")

local animstate_t = libs.ffi.typeof('struct { char pad0[0x18]; float anim_update_timer; char pad1[0xC]; float started_moving_time; float last_move_time; char pad2[0x10]; float last_lby_time; char pad3[0x8]; float run_amount; char pad4[0x10]; void* entity; void* active_weapon; void* last_active_weapon; float last_client_side_animation_update_time; int last_client_side_animation_update_framecount; float eye_timer; float eye_angles_y; float eye_angles_x; float goal_feet_yaw; float current_feet_yaw; float torso_yaw; float last_move_yaw; float lean_amount; char pad5[0x4]; float feet_cycle; float feet_yaw_rate; char pad6[0x4]; float duck_amount; float landing_duck_amount; char pad7[0x4]; float current_origin[3]; float last_origin[3]; float velocity_x; float velocity_y; char pad8[0x4]; float unknown_float1; char pad9[0x8]; float unknown_float2; float unknown_float3; float unknown; float m_velocity; float jump_fall_velocity; float clamped_velocity; float feet_speed_forwards_or_sideways; float feet_speed_unknown_forwards_or_sideways; float last_time_started_moving; float last_time_stopped_moving; bool on_ground; bool hit_in_ground_animation; char pad10[0x4]; float time_since_in_air; float last_origin_z; float head_from_ground_distance_standing; float stop_to_full_running_fraction; char pad11[0x4]; float magic_fraction; char pad12[0x3C]; float world_force; char pad13[0x1CA]; float min_yaw; float max_yaw; } **')

local function Clamp(value, min, max)
    return math.min(math.max(value, min), max)
end

local function NormalizeAngle(angle)
    if angle == nil then return 0 end
    while angle > 180 do angle = angle - 360 end
    while angle < -180 do angle = angle + 360 end
    return angle
end

entity.get_animstate = function(ent)
    local pointer = native_get_client_entity(ent)
    if pointer then
        return libs.ffi.cast(animstate_t, libs.ffi.cast("char*", libs.ffi.cast("void***", pointer)) + 0x9960)[0]
    end
end

entity.get_simtime = function(ent)
    local pointer = native_get_client_entity(ent)
    if pointer then
        return entity.get_prop(ent, "m_flSimulationTime"),
               libs.ffi.cast("float*", libs.ffi.cast("uintptr_t", pointer) + 0x26C)[0]
    else
        return 0
    end
end

entity.get_max_desync = function(animstate)
    local speedfactor = Clamp(animstate.feet_speed_forwards_or_sideways, 0.0, 1.0)
    local avg_speedfactor = (animstate.stop_to_full_running_fraction * -0.3 - 0.2) * speedfactor + 1

    local duck_amount = animstate.duck_amount
    if duck_amount > 0 then
        local duck_speed = duck_amount * speedfactor
        avg_speedfactor = avg_speedfactor + (duck_speed * (0.5 - avg_speedfactor))
    end

    return Clamp(avg_speedfactor, .5, 1)
end

math.lerp = function(a, b, t, threshold)
    threshold = threshold or 0.01
    t = t ^ 1.2
    local result = a + (b - a) * t
    if math.abs(result - b) < threshold then
        return b
    end
    return result
end

local animations = {}
animations.base_speed = 0.095
animations._list = {}

animations.new = function(name, new_value, speed, init, threshold)
    speed = speed or animations.base_speed

    if animations._list[name] == nil then
        animations._list[name] = (init and init) or 0
    end

    animations._list[name] = math.lerp(animations._list[name], new_value, speed, threshold)
    
    return animations._list[name]
end


local tabsicon = {"RAGE", "AA", "LEGIT", "VISUALS", "MISC", "SKINS", "PLIST", "CONFIG"}
local tabsptr = libs.ffi.cast("intptr_t*", 0x434799AC + 0x54)

local tabsinfo = {}
for i = 0, #tabsicon do
    local tab = libs.ffi.cast("int*", tabsptr[0])[i]
    tabsinfo[i] = {
        id = libs.ffi.cast("int*", tab + 0x80)
    }
end

local function reset()
    for i = 0, #tabsicon do
        tabsinfo[i].id[0] = 1
    end
end

local function set_default_icons()
    local url = 'https://files.manuscdn.com/user_upload_by_module/session_file/310519663342928699/uCbGOcuoUHIuTtPE.png'
    libs.http.get(url, function(success, response)
        if not success or not response.body then
            return print("ALLLAH")
        end
        local tex_id = renderer.load_png(response.body, 48, 48)
        if not tex_id then
            return print("ALLLAH")
        end
                    tabsinfo[1].id[0] = tex_id
            end)
end

set_default_icons()
defer(reset)


local groups = {
    group_aa = libs.pui.group('AA', 'Anti-aimbot angles'),
    group_fl = libs.pui.group('AA', 'Fake lag'),
    group_other = libs.pui.group('AA', 'Other'),
}

local config_name = 'talk_configs.cfg'
local default_config = {n = {"default"}, cfg = {""}}

if database.read(config_name) == nil then
    database.write(config_name, json.stringify(default_config))
end

local config_data = json.parse(database.read(config_name))


local ref = {
    aimbot = libs.pui.reference('RAGE', 'Aimbot', 'Enabled'),
    aa_enabled = libs.pui.reference('AA', 'Anti-aimbot angles', 'Enabled'),
    yawbase = libs.pui.reference('AA', 'Anti-aimbot angles', 'Yaw base'),
    fsbodyyaw = libs.pui.reference('AA', 'Anti-aimbot angles', 'Freestanding body yaw'),
    edgeyaw = libs.pui.reference('AA', 'Anti-aimbot angles', 'Edge yaw'),
    fakeduck = libs.pui.reference('RAGE', 'Other', 'Duck peek assist'),
    forcebaim = libs.pui.reference('RAGE', 'Aimbot', 'Force body aim'),
    safepoint = libs.pui.reference('RAGE', 'Aimbot', 'Force safe point'),
    roll = { libs.pui.reference('AA', 'Anti-aimbot angles', 'Roll') },
    clantag = libs.pui.reference('Misc', 'Miscellaneous', 'Clan tag spammer'),
    ping_spike = { libs.pui.reference('Misc', 'Miscellaneous', 'Ping spike') },
    console_out = libs.pui.reference('Misc', 'Miscellaneous', 'Draw console output'),
    autopeek = { libs.pui.reference('RAGE', 'Other', 'Quick peek assist') },

    pitch = { libs.pui.reference('AA', 'Anti-aimbot angles', 'pitch') },
    yaw = { libs.pui.reference('AA', 'Anti-aimbot angles', 'Yaw') }, 
    yawjitter = { libs.pui.reference('AA', 'Anti-aimbot angles', 'Yaw jitter') },
    bodyyaw = { libs.pui.reference('AA', 'Anti-aimbot angles', 'Body yaw') },
    freestand = { libs.pui.reference('AA', 'Anti-aimbot angles', 'Freestanding') },
    slow = { libs.pui.reference('AA', 'Other', 'Slow motion') },
    leg_movement = libs.pui.reference('AA', 'Other', 'Leg movement'),
    os = libs.pui.reference("AA", "Other", "On shot anti-aim"),
    dt = { libs.pui.reference('RAGE', 'Aimbot', 'Double tap') },
    dt_fakelag_limit = libs.pui.reference('RAGE', 'Aimbot', 'Double tap fake lag limit'),
    fakelag_limit = libs.pui.reference('RAGE', 'Aimbot', 'Double tap fake lag limit'),
    minimum_damage = libs.pui.reference('RAGE', 'Aimbot', 'Minimum damage'),
    minimum_damage_override = { libs.pui.reference('RAGE', 'Aimbot', 'Minimum damage override') },

    flEnabled = { libs.pui.reference('AA', 'Fake lag', 'Enabled') },
    flLimit = libs.pui.reference('AA', 'Fake lag', 'Limit'),
    flVariance = libs.pui.reference('AA', 'Fake lag', 'Variance'),
    flAmount = libs.pui.reference('AA', 'Fake lag', 'Amount'),

    gsColor = libs.pui.reference('Misc', 'Settings', 'Menu color'),
    plist = libs.pui.reference("Players", "Adjustments", "Force body yaw"),
    plist_value = libs.pui.reference("Players", "Adjustments", "Force body yaw value"),
    scope_overlay = libs.pui.reference('Visuals', 'Effects', 'Remove scope overlay'),
}

local native_indicators = nil do
    local ok, indicator_ref = pcall(ui.reference, 'MISC', 'Settings', 'Indicators')
    if ok and indicator_ref then
        native_indicators = indicator_ref
    end
end

local function force_remove_double_tap_indicator()
    if not native_indicators then return end

    local current = ui.get(native_indicators)
    if type(current) ~= 'table' then return end

    local updated = {}
    local changed = false
    for i = 1, #current do
        if current[i] == 'Double tap' then
            changed = true
        else
            updated[#updated + 1] = current[i]
        end
    end

    if changed then
        ui.set(native_indicators, updated)
    end
end

force_remove_double_tap_indicator()

local tabs = {
    tab_aa = libs.pui.group('AA', 'Anti-aimbot angles'),
    tab_fl = libs.pui.group('AA', 'Fake lag'),
    tab_other = libs.pui.group('AA', 'Other'),
}


libs.pui.accent = 'D96CFFFF'

local lua_menu = {
    main = {
        nazvanie = tabs.tab_aa:label("                    talk.lua\v"),
        section_angles = tabs.tab_aa:label('\v$\r  >  ANTI-AIM ANGLES'),
        section_states = tabs.tab_fl:label('\v$\r  *  PLAYER STATES'),
        tab_select = tabs.tab_aa:combobox('\n tab', {'\v$\r rage \v$\r', '\v$\r anti - aim \v$\r', '\v$\r visual \v$\r', '\v$\r misc \v$\r', '\v$\r configs \v$\r'}),
        main_label = tabs.tab_aa:label('\n main label'),
    },
    main_aa = {
        select_state = tabs.tab_aa:combobox('\n cond', conditions),
        yaw_base = tabs.tab_fl:combobox('\v$\r yaw base', {'local view', 'at target'}),
        tweaks = tabs.tab_fl:multiselect('\v$\r tweaks', {'anti backstab', 'random aa on warmup', 'spin aa on round end'}),
        freestanding = tabs.tab_fl:checkbox('\v$\r freestanding', 0x0),
    },
    rage = {
        jitter_resolver = tabs.tab_aa:checkbox('\v$\r jitter correction'),
        extend_resolver = tabs.tab_aa:checkbox('\v$\r extend resolver'),
    },
    visuals = {
        watermark_type = tabs.tab_aa:combobox('\v$\r watermark', {'default', 'alternative'}, {217, 108, 255}),
        watermark_pos = tabs.tab_aa:combobox('\n watermark pos', {'bottom', 'left', 'right'}),
                                vis_label4 = tabs.tab_aa:label('\n vis_1'),
        damage_indicator = tabs.tab_aa:checkbox('\v$\r damage indicator', {255, 255, 255, 255}),
        dmg_animated = tabs.tab_aa:checkbox('\v$\r animated'),
        crosshair_indicator = tabs.tab_aa:checkbox('\v$\r crosshair indicator'),
        aspect_ratio = tabs.tab_fl:checkbox('\v$\r aspect ratio'),
        aspect_ratio_slider = tabs.tab_fl:slider('\n aspect ratio', 0, 200, 0, true, '°', 0.01, {[0.0] = 'off'}),
                viewmodel_changer = tabs.tab_fl:checkbox('\v$\r viewmodel changer'),
        viewmodel_fov = tabs.tab_fl:slider('\n viewmodel fov', 0, 100, 68, true, '°', 1),
        vis_label1 = tabs.tab_fl:label('\n vis_label1'),
        viewmodel_x = tabs.tab_fl:slider('\n viewmodel x', -20, 20, 2, true, 'x', 1),
        vis_label2 = tabs.tab_fl:label('\n vis_label2'),
        viewmodel_y = tabs.tab_fl:slider('\n viewmodel y', -20, 20, 0, true, 'y', 1),
        vis_label3 = tabs.tab_fl:label('\n vis_label3'),
        viewmodel_z = tabs.tab_fl:slider('\n viewmodel y', -20, 20, -1, true, 'z', 1),
    },
    misc = {
                event_logs = tabs.tab_aa:checkbox('\v$\r event logs', {217, 108, 255}),
        event_logs_select = tabs.tab_aa:multiselect('\n', 'aimbot'),
        event_logs_hit_color = tabs.tab_aa:label('hit\n event', {255, 255, 255}),
        event_logs_miss_color = tabs.tab_aa:label('miss\n event', {255, 255, 255}),
        misc_label1 = tabs.tab_aa:label('\n misc_1'),
        cvar_optimize = tabs.tab_aa:checkbox('\v$\r cvar optimize'),
        trashtalk = tabs.tab_aa:checkbox('\v$\r trashtalk'),
        clantag = tabs.tab_aa:checkbox('\v$\r clantag'),
        fast_ladder = tabs.tab_fl:checkbox('\v$\r fast ladder'),
        fast_ladder_select = tabs.tab_fl:multiselect('\n fast ladder', 'ascending', 'descending'),
        animbreakers = tabs.tab_fl:checkbox('\v$\r animation breakers'),
        anim_select = tabs.tab_fl:multiselect('\n anim select', 'in air', 'on ground', 'additions'),
        select_in_air = tabs.tab_fl:combobox('in air', "static", "kangaroo", "moonwalk"),
        select_on_ground = tabs.tab_fl:combobox("on ground", "static", "kangaroo", "moonwalk"),
        anim_additions = tabs.tab_fl:multiselect("additions", "0 pitch on land", 'earthquake', "lean"),
        lean_amount = tabs.tab_fl:slider("lean amount", 0, 100, 0, true, "%", 1, {[1] = 'off'}),
    },
}

local aa_tab = {lua_menu.main.tab_select, '\v$\r anti - aim \v$\r'}
local rage_tab = {lua_menu.main.tab_select, '\v$\r rage \v$\r'}
local visual_tab = {lua_menu.main.tab_select, '\v$\r visual \v$\r'}
local misc_tab = {lua_menu.main.tab_select, '\v$\r misc \v$\r'}

lua_menu.main.section_angles:depend(aa_tab)
lua_menu.main.section_states:depend(aa_tab)

for k, v in pairs(lua_menu.main_aa) do
    if type(v) == "table" and v.depend then
        v:depend(aa_tab)
    end
end

for k, v in pairs(lua_menu.rage) do
    if type(v) == "table" and v.depend then
        v:depend(rage_tab)
    end
end


for k, v in pairs(lua_menu.visuals) do
    if type(v) == "table" and v.depend then
        v:depend(visual_tab)
    end
end

lua_menu.visuals.viewmodel_fov:depend(lua_menu.visuals.viewmodel_changer)
lua_menu.visuals.viewmodel_x:depend(lua_menu.visuals.viewmodel_changer)
lua_menu.visuals.viewmodel_y:depend(lua_menu.visuals.viewmodel_changer)
lua_menu.visuals.viewmodel_z:depend(lua_menu.visuals.viewmodel_changer)
lua_menu.visuals.aspect_ratio_slider:depend(lua_menu.visuals.aspect_ratio)
lua_menu.visuals.dmg_animated:depend(lua_menu.visuals.damage_indicator)

for k, v in pairs(lua_menu.misc) do
    if type(v) == "table" and v.depend then
        v:depend(misc_tab)
    end
end

lua_menu.misc.event_logs_select:depend(lua_menu.misc.event_logs)
lua_menu.misc.event_logs_hit_color:depend(lua_menu.misc.event_logs)
lua_menu.misc.event_logs_miss_color:depend(lua_menu.misc.event_logs)
lua_menu.misc.fast_ladder_select:depend(lua_menu.misc.fast_ladder)
lua_menu.misc.anim_select:depend(lua_menu.misc.animbreakers)
lua_menu.misc.select_in_air:depend(lua_menu.misc.animbreakers, {lua_menu.misc.anim_select, 'in air'})
lua_menu.misc.select_on_ground:depend(lua_menu.misc.animbreakers, {lua_menu.misc.anim_select, 'on ground'})
lua_menu.misc.anim_additions:depend(lua_menu.misc.animbreakers, {lua_menu.misc.anim_select, 'additions'})
lua_menu.misc.lean_amount:depend(lua_menu.misc.animbreakers, {lua_menu.misc.anim_select, 'additions'}, {lua_menu.misc.anim_additions, 'lean'})

local clantag_frames = {
    '$ ~',
    '$ ~ t',
    '$ ~ ta',
    '$ ~ tal',
    '$ ~ talk',
    '$ ~ talk',
    '$ ~ tal',
    '$ ~ ta',
    '$ ~ t',
    '$ ~',
}

local clantag_frame = 1
local clantag_next_update = 0
local clantag_active = false

local function update_clantag()
    if not lua_menu.misc.clantag:get() then
        if clantag_active then
            client.set_clan_tag('')
            clantag_active = false
        end

        clantag_frame = 1
        return
    end

    local current_time = globals.realtime()
    if not clantag_active or current_time >= clantag_next_update then
        client.set_clan_tag(clantag_frames[clantag_frame])
        clantag_frame = clantag_frame % #clantag_frames + 1
        clantag_next_update = current_time + 0.25
        clantag_active = true
    end
end


local antiaims_building = {}

for i = 1, #conditions do
    antiaims_building[i] = {}

    antiaims_building[i].enable = tabs.tab_aa:checkbox('\v$\r enable \v'.. conditions[i])
    antiaims_building[i].pitch = tabs.tab_aa:combobox('\v$\r pitch \n '.. conditions[i], {'down'})
    antiaims_building[i].aa_label2 = tabs.tab_aa:label('\n aa_label2 '.. conditions[i])
    antiaims_building[i].yaw = tabs.tab_aa:combobox('\v$\r yaw \n '.. conditions[i], {'disabled', 'static', 'left ~ right'})
    antiaims_building[i].static_yaw = tabs.tab_aa:slider('\n\n\n '.. conditions[i], -180, 180, 0, true, '°', 1)
    antiaims_building[i].left_yaw = tabs.tab_aa:slider('\v$\r left \n '.. conditions[i], -180, 180, 0, true, '°', 1)
    antiaims_building[i].right_yaw = tabs.tab_aa:slider('\v$\r right \n '.. conditions[i], -180, 180, 0, true, '°', 1)
    antiaims_building[i].yaw_randomization = tabs.tab_aa:slider('\v$\r randomization \n '.. conditions[i], 0, 100, 0, true, '%', 1, {[0] = 'off'})
    antiaims_building[i].aa_labell = tabs.tab_aa:label('\n aa_label '.. conditions[i])
    antiaims_building[i].yaw_modifier = tabs.tab_aa:combobox('\v$\r yaw modifier \n '.. conditions[i], {'disabled', 'center', 'offset', 'random', 'delayed'})
    antiaims_building[i].yaw_modifier_offset = tabs.tab_aa:slider('\n\n\n\n '.. conditions[i], -180, 180, 0, true, '°', 1)
    antiaims_building[i].yaw_modifier_ticks = tabs.tab_aa:slider('\v$\r delayed ticks \n '.. conditions[i], 2, 20, 2, true, 't', 1)
    antiaims_building[i].yaw_modifier_randomizer = tabs.tab_aa:checkbox('\v$\r tick randomizer \n '.. conditions[i])
    antiaims_building[i].anti_bruteforce = tabs.tab_aa:checkbox('\v$\r anti bruteforce \n '.. conditions[i])
    antiaims_building[i].extend_jitter = tabs.tab_aa:checkbox('\v$\r extend jitter \n '.. conditions[i])
    antiaims_building[i].aa_labell1 = tabs.tab_aa:label('\n aa_label1 '.. conditions[i])
    antiaims_building[i].body_yaw = tabs.tab_aa:checkbox('\v$\r body yaw \n '.. conditions[i])
    antiaims_building[i].body_yaw_jitter = tabs.tab_aa:checkbox('\v$\r jitter \n '.. conditions[i])
    antiaims_building[i].force_defensive = tabs.tab_aa:checkbox('\v$\r force defensive \n '.. conditions[i])
    antiaims_building[i].defensive_pitch = tabs.tab_aa:combobox('\v$\r pitch\n def\n '.. conditions[i], {'disabled', 'down', 'up', 'random', 'jitter', 'custom'})
    antiaims_building[i].defensive_custom_pitch = tabs.tab_aa:slider('\n pitch value\n '.. conditions[i], -89, 89, 0, true, '°', 1, {[0] = 'zero', [-89] = 'up', [89] = 'down'})
    antiaims_building[i].defensive_pitch_jitter_1 = tabs.tab_aa:slider('\v$\r lower\n def\n '.. conditions[i], -89, 89, -89, true, '°', 1)
    antiaims_building[i].defensive_pitch_jitter_2 = tabs.tab_aa:slider('\v$\r upper\n def\n '.. conditions[i], -89, 89, 89, true, '°', 1)
    antiaims_building[i].defensive_yaw = tabs.tab_aa:combobox('\v$\r yaw\n def\n '.. conditions[i], {'disabled', 'sideways', 'random', 'spin', 'jitter', 'custom'})
    antiaims_building[i].defensive_spin_yaw = tabs.tab_aa:slider('\n spin value\n '.. conditions[i], 1, 180, 1, 1, '°')
    antiaims_building[i].defensive_spin_yaw_speed = tabs.tab_aa:slider('\v$\r speed\n '.. conditions[i], 1, 10, 0, true,'v', 1)
    antiaims_building[i].defensive_yaw_jitter_1 = tabs.tab_aa:slider('\v$\r left\n def\n '.. conditions[i], -180, 180, 0, true, '°', 1)
    antiaims_building[i].defensive_yaw_jitter_2 = tabs.tab_aa:slider('\v$\r right\n def\n '.. conditions[i], -180, 180, 0, true, '°', 1)
    antiaims_building[i].defensive_yaw_jitter_ticks = tabs.tab_aa:slider('\v$\r jitter ticks\n def\n '.. conditions[i], 2, 14, 2, true, 't', 1)
    antiaims_building[i].defensive_custom_yaw = tabs.tab_aa:slider('\n value\n '.. conditions[i], -180, 180, 0, true, '°', 1)
end

for i = 1, #conditions do
    local condition = {lua_menu.main_aa.select_state, conditions[i]}
    local tab = {lua_menu.main.tab_select, '\v$\r anti - aim \v$\r'}
    local aa = antiaims_building[i]

    local check = {aa.enable, function() return i == 1 or aa.enable:get() end}
    local allah = {aa.enable, function() return i ~= 1 end}
    local yaw_check = {aa.yaw, function() return aa.yaw:get() ~= 'disabled' end}
    local modifier_check = {aa.yaw_modifier, function() return aa.yaw_modifier:get() ~= 'disabled' end}

    aa.enable:depend(tab, allah, condition)
    aa.pitch:depend(tab, check, condition)
    aa.yaw:depend(tab, check, condition)
    aa.static_yaw:depend(tab, check, yaw_check, {aa.yaw, 'static'}, condition)
    aa.left_yaw:depend(tab, check, yaw_check, {aa.yaw, 'left ~ right'}, condition)
    aa.right_yaw:depend(tab, check, yaw_check, {aa.yaw, 'left ~ right'}, condition)
    aa.yaw_randomization:depend(tab, check, yaw_check, {aa.yaw, 'left ~ right'}, condition)
    aa.aa_labell:depend(tab, check, condition)
    aa.aa_labell1:depend(tab, check, condition)
    aa.aa_label2:depend(tab, check, condition)
    aa.yaw_modifier:depend(tab, check, condition)
    aa.yaw_modifier_offset:depend(tab, check, modifier_check, condition)
    aa.yaw_modifier_ticks:depend(tab, check, {aa.yaw_modifier, 'delayed'}, condition)
    aa.yaw_modifier_randomizer:depend(tab, check, {aa.yaw_modifier, 'delayed'}, condition)
    aa.anti_bruteforce:depend(tab, check, modifier_check, condition)
    aa.extend_jitter:depend(tab, check, {aa.yaw_modifier, 'delayed'}, condition)
    aa.body_yaw:depend(tab, check, condition)
    aa.body_yaw_jitter:depend(tab, check, {aa.body_yaw, true}, condition)
    aa.force_defensive:depend(tab, check, condition)
    aa.defensive_pitch:depend(tab, check, condition, {aa.force_defensive, true})
    aa.defensive_custom_pitch:depend(tab, check, condition, {aa.defensive_pitch, 'custom'}, {aa.force_defensive, true})
    aa.defensive_pitch_jitter_1:depend(tab, check, condition, {aa.defensive_pitch, 'jitter'}, {aa.force_defensive, true})
    aa.defensive_pitch_jitter_2:depend(tab, check, condition, {aa.defensive_pitch, 'jitter'}, {aa.force_defensive, true})
    aa.defensive_yaw:depend(tab, check, condition, {aa.force_defensive, true})
    aa.defensive_spin_yaw:depend(tab, check, condition, {aa.defensive_yaw, 'spin'}, {aa.force_defensive, true})
    aa.defensive_spin_yaw_speed:depend(tab, check, condition, {aa.defensive_yaw, 'spin'}, {aa.force_defensive, true})
    aa.defensive_yaw_jitter_1:depend(tab, check, condition, {aa.defensive_yaw, 'jitter'}, {aa.force_defensive, true})
    aa.defensive_yaw_jitter_2:depend(tab, check, condition, {aa.defensive_yaw, 'jitter'}, {aa.force_defensive, true})
    aa.defensive_yaw_jitter_ticks:depend(tab, check, condition, {aa.defensive_yaw, 'jitter'}, {aa.force_defensive, true})
    aa.defensive_custom_yaw:depend(tab, check, condition, {aa.defensive_yaw, 'custom'}, {aa.force_defensive, true})
end


local function randomize_value(original_value, percent)
    local min_range = original_value - (original_value * percent / 100)
    local max_range = original_value + (original_value * percent / 100)
    return math.random(min_range, max_range)
end

local id = 1
local delayed = false
local delayed_tick_cache = {}
local extend_jitter_yaw_cache = {}

local function get_delayed_tick_count(aa, state_id)
    local current_tick = globals.tickcount()
    local cache = delayed_tick_cache[state_id]

    if aa.extend_jitter:get() then
        if not cache or current_tick >= cache.next_change then
            local duration = cache and cache.next_duration or 5
            cache = {
                duration = duration,
                next_duration = duration == 5 and 7 or 5,
                next_change = current_tick + duration,
            }
            delayed_tick_cache[state_id] = cache
        end
        return cache.duration
    end

    local maximum = aa.yaw_modifier_ticks:get()
    if not aa.yaw_modifier_randomizer:get() then
        return maximum
    end

    if not cache or current_tick >= cache.next_change then
        local duration = math.random(2, maximum)
        cache = {
            duration = duration,
            next_change = current_tick + duration,
        }
        delayed_tick_cache[state_id] = cache
    end

    return cache.duration
end

local function get_extend_jitter_error(state_id)
    local current_tick = globals.tickcount()
    local cache = extend_jitter_yaw_cache[state_id]
    if not cache or current_tick >= cache.next_change then
        local magnitude = math.random(3, 10)
        local side = cache and -cache.side or (math.random(0, 1) == 1 and 1 or -1)
        cache = {
            side = side,
            value = magnitude * side,
            next_change = current_tick + 2,
        }
        extend_jitter_yaw_cache[state_id] = cache
    end
    return cache.value
end

local anti_bruteforce = {
    offsets = {},
    last_yaw = {},
    notifications = {},
}

local function push_anti_bruteforce_notification(state_id, next_offset)
    local previous_offset = anti_bruteforce.offsets[state_id] or 0
    local base_yaw = anti_bruteforce.last_yaw[state_id] or 0
    local next_yaw = math.floor(base_yaw - previous_offset + next_offset + 0.5)
    while #anti_bruteforce.notifications >= 3 do
        table.remove(anti_bruteforce.notifications, 1)
    end
    anti_bruteforce.notifications[#anti_bruteforce.notifications + 1] = {
        title = 'OPPONENT MISSED',
        text = string.format('ANGLE CHANGED TO %d°', next_yaw),
        time = globals.realtime(),
    }
end

anti_bruteforce.shots = {}
anti_bruteforce.pending = {}

local function anti_bruteforce_enabled(state_id)
    local state = antiaims_building[state_id]
    return state and state.anti_bruteforce:get()
end

local function apply_anti_bruteforce(state_id)
    if not anti_bruteforce_enabled(state_id) then return end
    local previous = anti_bruteforce.offsets[state_id] or 0
    local next_offset = previous == 0 and (math.random(0, 1) == 1 and 5 or -5) or -previous
    push_anti_bruteforce_notification(state_id, next_offset)
    anti_bruteforce.offsets[state_id] = next_offset
end

local function on_enemy_weapon_fire(event)
    local state_id = id
    if not anti_bruteforce_enabled(state_id) then return end

    local local_player = entity.get_local_player()
    local shooter = client.userid_to_entindex(event.userid)
    if not local_player or not shooter or shooter == local_player then return end
    if not entity.is_alive(local_player) or not entity.is_enemy(shooter) then return end

    anti_bruteforce.shots[shooter] = {
        time = globals.realtime(),
        hit_local = false,
        queued = false,
        state_id = state_id,
    }
end

local function on_enemy_bullet_impact(event)
    local shooter = client.userid_to_entindex(event.userid)
    local shot = shooter and anti_bruteforce.shots[shooter] or nil
    if not shot or shot.queued or globals.realtime() - shot.time > 0.42 then return end

    local local_player = entity.get_local_player()
    if not local_player or not entity.is_alive(local_player) then return end
    local sx, sy, sz = entity.get_origin(shooter)
    local hx, hy, hz = entity.hitbox_position(local_player, 0)
    if not sx or not hx then return end

    local dx, dy, dz = event.x - sx, event.y - sy, event.z - sz
    local length_sq = dx * dx + dy * dy + dz * dz
    if length_sq <= 0 then return end

    local progress = ((hx - sx) * dx + (hy - sy) * dy + (hz - sz) * dz) / length_sq
    progress = math.max(0, math.min(1, progress))
    local px, py, pz = sx + dx * progress, sy + dy * progress, sz + dz * progress
    local line_dx, line_dy, line_dz = hx - px, hy - py, hz - pz
    if line_dx * line_dx + line_dy * line_dy + line_dz * line_dz > 68 * 68 then return end

    shot.queued = true
    anti_bruteforce.pending[#anti_bruteforce.pending + 1] = {
        shooter = shooter,
        state_id = shot.state_id,
        execute_at = globals.realtime() + 0.12,
    }
end

local function on_local_player_hurt(event)
    local local_player = entity.get_local_player()
    if not local_player or client.userid_to_entindex(event.userid) ~= local_player then return end
    local attacker = client.userid_to_entindex(event.attacker)
    local shot = attacker and anti_bruteforce.shots[attacker] or nil
    if shot and globals.realtime() - shot.time <= 0.55 then
        shot.hit_local = true
    end
end

client.set_event_callback('weapon_fire', on_enemy_weapon_fire)
client.set_event_callback('bullet_impact', on_enemy_bullet_impact)
client.set_event_callback('player_hurt', on_local_player_hurt)

client.set_event_callback('paint', function()
    local now = globals.realtime()
    for i = #anti_bruteforce.pending, 1, -1 do
        local pending = anti_bruteforce.pending[i]
        if now >= pending.execute_at then
            local shot = anti_bruteforce.shots[pending.shooter]
            if shot and not shot.hit_local and anti_bruteforce_enabled(pending.state_id) then
                apply_anti_bruteforce(pending.state_id)
            end
            anti_bruteforce.pending[i] = nil
            table.remove(anti_bruteforce.pending, i)
        end
    end

    for shooter, shot in pairs(anti_bruteforce.shots) do
        if now - shot.time > 0.70 then
            anti_bruteforce.shots[shooter] = nil
        end
    end
end)

local function draw_pixel_round_rect(x, y, width, height, r, g, b, alpha)
    renderer.rectangle(x + 3, y, width - 6, height, r, g, b, alpha)
    renderer.rectangle(x + 1, y + 1, width - 2, height - 2, r, g, b, alpha)
    renderer.rectangle(x, y + 3, width, height - 6, r, g, b, alpha)
end

local function draw_anti_bruteforce_toast(x, y, width, height, alpha, notification)
    draw_pixel_round_rect(x, y, width, height, 52, 52, 58, alpha)
    draw_pixel_round_rect(x + 1, y + 1, width - 2, height - 2, 7, 7, 9, alpha)
    renderer.rectangle(x + 9, y + 6, 2, height - 12, 106, 255, 139, alpha)
    renderer.text(x + 18, y + 5, 238, 238, 242, alpha, 'b', 0, notification.title)
    renderer.text(x + 18, y + 19, 164, 164, 172, alpha, '-', 0, notification.text)
end

client.set_event_callback('paint', function()
    local now = globals.realtime()
    local screen_w, screen_h = client.screen_size()
    local visible_index = 0

    for i = #anti_bruteforce.notifications, 1, -1 do
        local notification = anti_bruteforce.notifications[i]
        local life = now - notification.time
        if life > 2.55 then
            table.remove(anti_bruteforce.notifications, i)
        else
            visible_index = visible_index + 1
            local fade_in = math.min(1, life / 0.16)
            local fade_out = math.min(1, math.max(0, (2.55 - life) / 0.32))
            local alpha = math.floor(245 * fade_in * fade_out)
            local slide_in = math.max(0, 1 - math.min(1, life / 0.20)) * 24
            local slide_out = math.max(0, 1 - math.min(1, (2.55 - life) / 0.32)) * 18
            local width = 250
            local height = 34
            local x = math.floor((screen_w - width) / 2)
            local y = math.floor(screen_h - 108 - (visible_index - 1) * 40 + slide_in + slide_out)
            draw_anti_bruteforce_toast(x, y, width, height, alpha, notification)
        end
    end
end)

local round_ended = false

client.set_event_callback('round_end', function()
    round_ended = true
end)

client.set_event_callback('round_start', function()
    round_ended = false
end)

anti_knife_dist = function (x1, y1, z1, x2, y2, z2)
    return math.sqrt((x2 - x1)^2 + (y2 - y1)^2 + (z2 - z1)^2)
end

local function player_state(cmd)
    local lp = entity.get_local_player()
    if lp == nil then return end

    local vecvelocity = { entity.get_prop(lp, 'm_vecVelocity') }
    local flags = entity.get_prop(lp, 'm_fFlags')
    local velocity = math.sqrt(vecvelocity[1]^2+vecvelocity[2]^2)
    local groundcheck = bit.band(flags, 1) == 1
    local jumpcheck = bit.band(flags, 1) == 0 or cmd.in_jump == 1
    local ducked = entity.get_prop(lp, 'm_flDuckAmount') > 0.7
    local duckcheck = ducked or ref.fakeduck:get_hotkey()
    local slowwalk_key = ref.slow[1]:get_hotkey()

    if jumpcheck and duckcheck then return 'aerobic+'
    elseif jumpcheck then return 'aerobic'
    elseif duckcheck and velocity > 10 then return 'sneaking'
    elseif duckcheck and velocity < 10 then return 'crouching'
    elseif groundcheck and slowwalk_key and velocity > 10 then return 'walking'
    elseif groundcheck and velocity > 5 then return 'moving'
    elseif groundcheck and velocity < 5 then return 'standing'
    else return 'standing' end
end

local aa_set_invert = false
local aa_set_tick = 0
local function aa_get_invert(ref, cmd)
    local lp = entity.get_local_player()
    if not lp then return end

    if globals.tickcount() > aa_set_tick + ref then
        if cmd.chokedcommands == 0 then
            aa_set_invert = not aa_set_invert
            aa_set_tick = globals.tickcount()
        end
    end

    if globals.tickcount() < aa_set_tick then
        aa_set_tick = globals.tickcount()
    end

    return aa_set_invert
end

local yaw_amount = 0
local jitter_amount = 0

local function wrap_angle(angle)
    angle = angle + 180
    angle = angle - math.floor(angle / 360) * 360
    return angle - 180
end

local function get_manual()
    return nil
end

local function check_charge()
    local lp = entity.get_local_player()
    local m_nTickBase = entity.get_prop(lp, 'm_nTickBase')
    local client_latency = client.latency()
    local shift = math.floor(m_nTickBase - globals.tickcount() - 3 - toticks(client_latency) * .5 + .5 * (client_latency * 10))
    local wanted = -14 + (ref.dt_fakelag_limit:get() - 1) + 3
    return shift <= wanted
end

local defensive_check = {
    lc_left = 0,
    defensive = false,
    tickbase_max = 0,
    last_cmd = 0
}

function reset_def()
    defensive_check = {
        lc_left = 0,
        defensive = false,
        tickbase_max = 0,
        last_cmd = 0
    }
end

client.set_event_callback('predict_command', function(arg_140_0)
    local lp = entity.get_local_player()
	if not lp or defensive_check.last_cmd ~= arg_140_0.command_number then
		return
	end

	local tickbase = entity.get_prop(lp, "m_nTickBase") or 0

	if math.abs(tickbase - defensive_check.tickbase_max) > 64 then
		defensive_check.tickbase_max = 0
	end

	if tickbase > defensive_check.tickbase_max then
		defensive_check.tickbase_max = tickbase
	end

	defensive_check.lc_left = math.min(14, math.max(0, defensive_check.tickbase_max - tickbase - 1))
	defensive_check.defensive = defensive_check.lc_left > 0
end)

client.set_event_callback('run_command', function(cmd)
	defensive_check.last_cmd = cmd.command_number
end)

function is_defensive_active(lp)
    if not check_charge() then return false end
    return defensive_check.defensive
end

local function antiaims(cmd)
    local lp = entity.get_local_player()
    if lp == nil then return end
    if player_state(cmd) == 'aerobic+' and antiaims_building[7].enable:get() then id = 7
    elseif player_state(cmd) == 'aerobic' and antiaims_building[6].enable:get() then id = 6
    elseif player_state(cmd) == 'sneaking' and antiaims_building[5].enable:get() then id = 5
    elseif player_state(cmd) == 'crouching' and antiaims_building[4].enable:get() then id = 4
    elseif player_state(cmd) == 'walking' and antiaims_building[3].enable:get() then id = 3
    elseif player_state(cmd) == 'moving' and antiaims_building[2].enable:get() then id = 2
    else id = 1 end

    local aa = antiaims_building[id]
    local delayed_ticks = aa.yaw_modifier:get() == 'delayed' and get_delayed_tick_count(aa, id) or 1
    local invert = aa_get_invert(delayed_ticks, cmd)
    local yaw_amount = 0

    ref.roll[1]:override(0)
    ref.pitch[1]:override('Down')
    ref.yaw[1]:override('Off')
    ref.bodyyaw[1]:override('Off')
    ref.yawjitter[1]:override('Off')
    ref.freestand[1].hotkey:override({"Always on", 0})
    ref.freestand[1]:override(false)
    
    local yaw_base = lua_menu.main_aa.yaw_base:get()
    if yaw_base == 'local view' then
        ref.yawbase:override('Local View')
    elseif yaw_base == 'at target' then
        ref.yawbase:override('At Targets')
    end

    if antiaims_building[id].yaw:get() == 'static' then 
        ref.yaw[1]:override('180')
        yaw_amount = antiaims_building[id].static_yaw:get()
    end
    if antiaims_building[id].yaw:get() == 'left ~ right' then
        ref.yaw[1]:override('180')
        yaw_amount = invert and randomize_value(antiaims_building[id].left_yaw:get(), antiaims_building[id].yaw_randomization:get()) or randomize_value(antiaims_building[id].right_yaw:get(), antiaims_building[id].yaw_randomization:get())
    end
    if antiaims_building[id].yaw:get() == 'disabled' then yaw_amount = 0 end

    if antiaims_building[id].yaw_modifier:get() == 'center' then
        ref.yaw[1]:override('180')
        jitter_amount = invert and -antiaims_building[id].yaw_modifier_offset:get() / 2 or antiaims_building[id].yaw_modifier_offset:get() / 2
        yaw_amount = yaw_amount + jitter_amount
    end
    if antiaims_building[id].yaw_modifier:get() == 'offset' then
        ref.yaw[1]:override('180')
        if invert then
            yaw_amount = yaw_amount + antiaims_building[id].yaw_modifier_offset:get()
        end
    end
    if antiaims_building[id].yaw_modifier:get() == 'random' then
        ref.yaw[1]:override('180')
        jitter_amount = math.random(0, antiaims_building[id].yaw_modifier_offset:get()) - antiaims_building[id].yaw_modifier_offset:get() / 2
        yaw_amount = yaw_amount + jitter_amount
    end
    if antiaims_building[id].yaw_modifier:get() == 'delayed' then
        ref.yaw[1]:override('180')
        local delayed_offset = invert and -antiaims_building[id].yaw_modifier_offset:get() or antiaims_building[id].yaw_modifier_offset:get()
        local extend_error = antiaims_building[id].extend_jitter:get() and get_extend_jitter_error(id) or 0
        yaw_amount = yaw_amount + delayed_offset + extend_error
    end

    local anti_jitter_mode = aa.yaw_modifier:get() == 'center'
        or aa.yaw_modifier:get() == 'offset'
        or aa.yaw_modifier:get() == 'random'
        or aa.yaw_modifier:get() == 'delayed'
        or aa.body_yaw_jitter:get()
    if aa.anti_bruteforce:get() and anti_jitter_mode then
        yaw_amount = yaw_amount + (anti_bruteforce.offsets[id] or 0)
    end
    anti_bruteforce.last_yaw[id] = yaw_amount

    local manual_yaw = get_manual()
    if manual_yaw then
        ref.yawbase:override('Local View')
        yaw_amount = manual_yaw
    end

    ref.yaw[2]:override(wrap_angle(yaw_amount))

    if antiaims_building[id].body_yaw:get() then
        ref.bodyyaw[1]:override('Opposite')
        if antiaims_building[id].body_yaw_jitter:get() then
            ref.bodyyaw[1]:override('Static')
            ref.bodyyaw[2]:override(invert and -90 or 90)
        end
    else
        ref.bodyyaw[1]:override('Off')
    end

    local defensive_exploit_active = (ref.dt[1].value and ref.dt[1].hotkey:get()) or (ref.os.value and ref.os.hotkey:get())
    cmd.force_defensive = antiaims_building[id].force_defensive:get() and defensive_exploit_active
    if antiaims_building[id].force_defensive:get() and is_defensive_active(lp) and not manual_yaw and not (lua_menu.main_aa.freestanding:get() and lua_menu.main_aa.freestanding:get_hotkey()) and defensive_exploit_active then
        if antiaims_building[id].defensive_pitch:get() == 'down' then
            ref.pitch[1]:override('Down')
        elseif antiaims_building[id].defensive_pitch:get() == 'up' then
            ref.pitch[1]:override('Up')
        elseif antiaims_building[id].defensive_pitch:get() == 'random' then
            ref.pitch[1]:override('Custom')
            ref.pitch[2]:override(math.random(-89, 89))
        elseif antiaims_building[id].defensive_pitch:get() == 'jitter' then
            ref.pitch[1]:override('Custom')
            local defensive_pitch_invert = math.floor(globals.tickcount() / antiaims_building[id].defensive_yaw_jitter_ticks:get()) % 2 == 0
            ref.pitch[2]:override(defensive_pitch_invert and antiaims_building[id].defensive_pitch_jitter_1:get() or antiaims_building[id].defensive_pitch_jitter_2:get())
        elseif antiaims_building[id].defensive_pitch:get() == 'custom' then
            ref.pitch[1]:override('Custom')
            ref.pitch[2]:override(antiaims_building[id].defensive_custom_pitch:get())
        end

        if antiaims_building[id].defensive_yaw:get() == 'sideways' then
            if invert then
                ref.yaw[2]:override(-90)
            else
                ref.yaw[2]:override(90)
            end
        elseif antiaims_building[id].defensive_yaw:get() == 'random' then
            ref.yaw[2]:override(math.random(-180, 180))
        elseif antiaims_building[id].defensive_yaw:get() == 'spin' then
            ref.yaw[2]:override(-math.fmod(globals.curtime() * (antiaims_building[id].defensive_spin_yaw_speed:get() * 360), antiaims_building[id].defensive_spin_yaw:get() * 2) + antiaims_building[id].defensive_spin_yaw:get())
        elseif antiaims_building[id].defensive_yaw:get() == 'jitter' then
            local defensive_invert = math.floor(globals.tickcount() / antiaims_building[id].defensive_yaw_jitter_ticks:get()) % 2 == 0
            if defensive_invert then
                ref.yaw[2]:override(antiaims_building[id].defensive_yaw_jitter_1:get())
            else
                ref.yaw[2]:override(antiaims_building[id].defensive_yaw_jitter_2:get())
            end
        elseif antiaims_building[id].defensive_yaw:get() == 'custom' then
            ref.yaw[2]:override(antiaims_building[id].defensive_custom_yaw:get())
        end
    end

    ref.freestand[1]:override(lua_menu.main_aa.freestanding:get() and lua_menu.main_aa.freestanding:get_hotkey())

    if lua_menu.main_aa.freestanding:get() and lua_menu.main_aa.freestanding:get_hotkey() then
        ref.yawjitter[1]:override('Off')
        ref.bodyyaw[1]:override('Opposite')
        ref.yaw[1]:override('180')
        ref.yaw[2]:override(0)
    end

    local is_warmup = entity.get_prop(entity.get_game_rules(), "m_bWarmupPeriod") == 1
    if lua_menu.main_aa.tweaks:get('random aa on warmup') and is_warmup then
        ref.yaw[1]:override('180')
        ref.yaw[2]:override(math.random(-30, 30))
        ref.yawjitter[1]:override('Random')
        ref.yawjitter[2]:override(math.random(-180, 180))
        ref.bodyyaw[1]:override('Jitter')
        ref.bodyyaw[2]:override(switch and -90 or 90)
    end

    if lua_menu.main_aa.tweaks:get('spin aa on round end') and round_ended then
        ref.yaw[1]:override('Spin')
        ref.yaw[2]:override(50)
        ref.pitch[1]:override('Down')
        ref.bodyyaw[1]:override('Off')
        ref.bodyyaw[2]:override(0)
        ref.yawjitter[1]:override('Off')
        ref.yawjitter[2]:override(0)
    end

    local players = entity.get_players(true)
    if lua_menu.main_aa.tweaks:get('anti backstab') then
        for i=1, #players do
            if not players then return end
            lp_orig_x, lp_orig_y, lp_orig_z = entity.get_prop(lp, 'm_vecOrigin')
            enemy_orig_x, enemy_orig_y, enemy_orig_z = entity.get_prop(players[i], 'm_vecOrigin')
            distance_to = anti_knife_dist(lp_orig_x, lp_orig_y, lp_orig_z, enemy_orig_x, enemy_orig_y, enemy_orig_z)
            weapon = entity.get_player_weapon(players[i])
            if not weapon then return end
            if entity.get_classname(weapon) == 'CKnife' and distance_to <= 300 or entity.get_classname(weapon) == 'CWeaponTaser' and distance_to <= 300 then
                ref.yaw[1]:override('180')
                ref.yaw[2]:override(180)
                ref.yawbase:override('At Targets')
                ref.yawjitter[1]:override('Off')
                ref.bodyyaw[1]:override('Static')
                ref.bodyyaw[2]:override(0)
            end
        end
    end
end

local fast_ladder = {} do
    local function is_state_valid()
        local lp = entity.get_local_player()
        if not lp or lp == nil or not lua_menu.misc.fast_ladder:get() or entity.get_prop(lp, "m_MoveType") ~= 9 then
            return false
        end
        return true
    end

    function fast_ladder.update(cmd)
        if not is_state_valid() then return end
        local lp = entity.get_local_player()
        if cmd.forwardmove > 0 and lua_menu.misc.fast_ladder_select:get('ascending') then
            if cmd.pitch < 45 then
                cmd.pitch = 89
                cmd.in_moveright = 1
                cmd.in_moveleft = 0
                cmd.in_forward = 0
                cmd.in_back = 1

                if cmd.sidemove == 0 then
                    cmd.yaw = cmd.yaw + 90
                end

                if cmd.sidemove < 0 then
                    cmd.yaw = cmd.yaw + 150
                end

                if cmd.sidemove > 0 then
                    cmd.yaw = cmd.yaw + 30
                end
            end
        elseif cmd.forwardmove < 0 and lua_menu.misc.fast_ladder_select:get('descending') then
            cmd.pitch = 89
            cmd.in_moveleft = 1
            cmd.in_moveright = 0
            cmd.in_forward = 1
            cmd.in_back = 0

            if cmd.sidemove == 0 then
                cmd.yaw = cmd.yaw + 90
            end

            if cmd.sidemove > 0 then
                cmd.yaw = cmd.yaw + 150
            end

            if cmd.sidemove < 0 then
                cmd.yaw = cmd.yaw + 30
            end
        end
    end
end

local is_on_ground = false

local function animbreakers()
    local lp = entity.get_local_player()
    if not lp then return end
    if not entity.is_alive(lp) then return end 
    local ent = libs.c_entity(lp)
    local flags = entity.get_prop(lp, 'm_fFlags')

    local self_index = libs.c_entity.new(lp)
    local self_anim_state = self_index:get_anim_state()
    if not self_anim_state then return end

    local self_anim_overlay = self_index:get_anim_overlay(12)
    if not self_anim_overlay then return end
    local x_velocity = entity.get_prop(lp, "m_vecVelocity[0]")

    local move = math.abs(x_velocity) > 5
    local jump = bit.band(flags, 1) == 0 or not is_on_ground

    if lua_menu.misc.anim_select:get('on ground') and is_on_ground then
        if lua_menu.misc.select_on_ground:get() == 'static' then
            entity.set_prop(lp, "m_flPoseParameter", 1, 0)
            ref.leg_movement:override('Always slide')
        end
        if lua_menu.misc.select_on_ground:get() == 'kangaroo' then
            entity.set_prop(lp, "m_flPoseParameter", math.random(0, 10)/10, 6)
            entity.set_prop(lp, "m_flPoseParameter", math.random(0, 10)/10, 10)
            entity.set_prop(lp, "m_flPoseParameter", math.random(0, 10)/10, 9)
            ref.leg_movement:override('Always slide')
        end
        if lua_menu.misc.select_on_ground:get() == 'moonwalk' and move then
            entity.set_prop(lp, "m_flPoseParameter", 1, 7)
            ref.leg_movement:override('Never slide')
        end
    end

    if lua_menu.misc.anim_select:get('in air') and jump then
        if lua_menu.misc.select_in_air:get() == "static" then
            entity.set_prop(lp, "m_flPoseParameter", 1, 6)
        end
        if lua_menu.misc.select_in_air:get() == "kangaroo" then
            entity.set_prop(lp, "m_flPoseParameter", math.random(0, 10)/10, 6)
            entity.set_prop(lp, "m_flPoseParameter", math.random(0, 10)/10, 10)
            entity.set_prop(lp, "m_flPoseParameter", math.random(0, 10)/10, 9)
            ref.leg_movement:override('Always slide')
        end
        if lua_menu.misc.select_in_air:get() == "moonwalk" then
            ent:get_anim_overlay(6).weight = 1
        end
    end

    if lua_menu.misc.anim_select:get("additions") then
        if lua_menu.misc.anim_additions:get("0 pitch on land") and is_on_ground then
            if self_anim_state.hit_in_ground_animation then
                entity.set_prop(lp, "m_flPoseParameter", 0.5, 12)
            end
        end
        if lua_menu.misc.anim_additions:get("earthquake") and not move then
            ent:get_anim_overlay(12).weight =  math.random(0, 10)/10
        end
        if lua_menu.misc.anim_additions:get("lean") and not (lua_menu.misc.anim_additions:get("earthquake") and is_on_ground) then
            if lua_menu.misc.select_in_air:get() == "kangaroo" then
                ent:get_anim_overlay(12).weight = lua_menu.misc.lean_amount:get() / 100
            else
                ent:get_anim_overlay(12).weight = lua_menu.misc.lean_amount:get() / 100
                entity.set_prop(lp, "m_flPoseParameter", lua_menu.misc.lean_amount:get() / 100000, 6)
            end
        end
    end
end


local jitter_resolver = {} do
    local records = {}
    local enabled = false
    local resolver_signature_bank = {
        {id=1,family=1,side=-1,weight=84,phase=12,cadence=4,values={-56,-56,0,0,56,56,0,0,-56,-56,0,0,56,56,0,0,-56,-56}},
        {id=2,family=2,side=1,weight=68,phase=6,cadence=6,values={0,0,0,0,0,-88,0,0,0,0,0,88,0,0,0,0,0,-88}},
        {id=3,family=3,side=-1,weight=84,phase=0,cadence=8,values={0,0,44,44,-44,0,0,0,44,44,-44,0,0,0,44,44,-44,0}},
        {id=4,family=4,side=1,weight=68,phase=12,cadence=3,values={0,76,0,0,76,0,-76,-76,0,76,0,0,76,0,-76,-76,0,76}},
        {id=5,family=5,side=-1,weight=84,phase=6,cadence=5,values={-32,0,0,0,32,-32,0,0,0,32,-32,0,0,0,32,-32,0,0}},
        {id=6,family=6,side=1,weight=68,phase=0,cadence=7,values={64,64,-64,0,0,64,64,-64,0,0,64,64,-64,0,0,64,64,-64}},
        {id=7,family=7,side=-1,weight=84,phase=12,cadence=2,values={0,0,0,0,0,96,-96,0,0,0,0,0,96,-96,0,0,0,0}},
        {id=8,family=8,side=1,weight=68,phase=6,cadence=4,values={0,52,-52,0,0,26,-26,0,52,-52,0,0,26,-26,0,52,-52,0}},
        {id=9,family=1,side=-1,weight=92,phase=14,cadence=5,values={0,-84,-84,0,0,0,84,84,0,0,0,-84,-84,0,0,0,84,84}},
        {id=10,family=2,side=1,weight=76,phase=8,cadence=7,values={0,0,0,0,0,-40,0,0,0,0,0,0,40,0,0,0,0,0}},
        {id=11,family=3,side=-1,weight=92,phase=2,cadence=2,values={72,72,-72,0,0,0,72,72,-72,0,0,0,72,72,-72,0,0,0}},
        {id=12,family=4,side=1,weight=76,phase=14,cadence=4,values={0,0,28,0,-28,-28,0,28,0,0,28,0,-28,-28,0,28,0,0}},
        {id=13,family=5,side=-1,weight=92,phase=8,cadence=6,values={0,0,0,0,60,-60,0,0,0,0,60,-60,0,0,0,0,60,-60}},
        {id=14,family=6,side=1,weight=76,phase=2,cadence=8,values={-92,0,0,92,92,-92,0,0,92,92,-92,0,0,92,92,-92,0,0}},
        {id=15,family=7,side=-1,weight=92,phase=14,cadence=3,values={0,0,0,48,-48,0,0,0,0,0,48,-48,0,0,0,0,0,48}},
        {id=16,family=8,side=1,weight=76,phase=8,cadence=5,values={-80,0,0,40,-40,0,80,-80,0,0,40,-40,0,80,-80,0,0,40}},
        {id=17,family=1,side=-1,weight=68,phase=16,cadence=6,values={0,0,-36,-36,0,0,0,0,36,36,0,0,0,0,-36,-36,0,0}},
        {id=18,family=2,side=1,weight=84,phase=10,cadence=8,values={0,0,0,0,0,-68,0,0,0,0,0,0,0,68,0,0,0,0}},
        {id=19,family=3,side=-1,weight=68,phase=4,cadence=3,values={-24,0,0,0,24,24,-24,0,0,0,24,24,-24,0,0,0,24,24}},
        {id=20,family=4,side=1,weight=84,phase=16,cadence=5,values={56,0,-56,-56,0,56,0,0,56,0,-56,-56,0,56,0,0,56,0}},
        {id=21,family=5,side=-1,weight=68,phase=10,cadence=7,values={0,0,0,0,88,-88,0,0,0,0,0,88,-88,0,0,0,0,0}},
        {id=22,family=6,side=1,weight=84,phase=4,cadence=2,values={0,44,44,-44,0,0,44,44,-44,0,0,44,44,-44,0,0,44,44}},
        {id=23,family=7,side=-1,weight=68,phase=16,cadence=4,values={0,76,-76,0,0,0,0,0,76,-76,0,0,0,0,0,76,-76,0}},
        {id=24,family=8,side=1,weight=84,phase=10,cadence=6,values={0,16,-16,0,32,-32,0,0,16,-16,0,32,-32,0,0,16,-16,0}},
        {id=25,family=1,side=-1,weight=76,phase=0,cadence=7,values={64,64,0,0,0,0,0,-64,-64,0,0,0,0,0,64,64,0,0}},
        {id=26,family=2,side=1,weight=92,phase=12,cadence=2,values={0,96,0,-96,0,96,0,-96,0,96,0,-96,0,96,0,-96,0,96}},
        {id=27,family=3,side=-1,weight=76,phase=6,cadence=4,values={0,0,52,52,-52,0,0,0,52,52,-52,0,0,0,52,52,-52,0}},
        {id=28,family=4,side=1,weight=92,phase=0,cadence=6,values={84,0,-84,-84,0,84,0,0,84,0,-84,-84,0,84,0,0,84,0}},
        {id=29,family=5,side=-1,weight=76,phase=12,cadence=8,values={0,0,0,0,40,-40,0,0,0,0,0,0,40,-40,0,0,0,0}},
        {id=30,family=6,side=1,weight=92,phase=6,cadence=3,values={72,-72,0,0,72,72,-72,0,0,72,72,-72,0,0,72,72,-72,0}},
        {id=31,family=7,side=-1,weight=76,phase=0,cadence=5,values={0,0,0,28,-28,0,0,0,0,0,28,-28,0,0,0,0,0,28}},
        {id=32,family=8,side=1,weight=92,phase=12,cadence=7,values={-30,0,60,-60,0,0,30,-30,0,60,-60,0,0,30,-30,0,60,-60}},
        {id=33,family=1,side=-1,weight=84,phase=2,cadence=8,values={0,0,0,0,0,0,-92,-92,0,0,0,0,0,0,92,92,0,0}},
        {id=34,family=2,side=1,weight=68,phase=14,cadence=3,values={48,0,0,-48,0,0,48,0,0,-48,0,0,48,0,0,-48,0,0}},
        {id=35,family=3,side=-1,weight=84,phase=8,cadence=5,values={80,80,-80,0,0,0,80,80,-80,0,0,0,80,80,-80,0,0,0}},
        {id=36,family=4,side=1,weight=68,phase=2,cadence=7,values={-36,-36,0,36,0,0,36,0,-36,-36,0,36,0,0,36,0,-36,-36}},
        {id=37,family=5,side=-1,weight=84,phase=14,cadence=2,values={68,-68,68,-68,68,-68,68,-68,68,-68,68,-68,68,-68,68,-68,68,-68}},
        {id=38,family=6,side=1,weight=68,phase=8,cadence=4,values={0,0,24,24,-24,0,0,24,24,-24,0,0,24,24,-24,0,0,24}},
        {id=39,family=7,side=-1,weight=84,phase=2,cadence=6,values={0,56,-56,0,0,0,0,0,56,-56,0,0,0,0,0,56,-56,0}},
        {id=40,family=8,side=1,weight=68,phase=14,cadence=8,values={88,-88,0,0,44,-44,0,88,-88,0,0,44,-44,0,88,-88,0,0}},
        {id=41,family=1,side=-1,weight=92,phase=4,cadence=2,values={44,44,-44,-44,44,44,-44,-44,44,44,-44,-44,44,44,-44,-44,44,44}},
        {id=42,family=2,side=1,weight=76,phase=16,cadence=4,values={0,0,0,76,0,0,0,-76,0,0,0,76,0,0,0,-76,0,0}},
        {id=43,family=3,side=-1,weight=92,phase=10,cadence=6,values={-32,0,0,0,32,32,-32,0,0,0,32,32,-32,0,0,0,32,32}},
        {id=44,family=4,side=1,weight=76,phase=4,cadence=8,values={0,64,0,0,64,0,-64,-64,0,64,0,0,64,0,-64,-64,0,64}},
        {id=45,family=5,side=-1,weight=92,phase=16,cadence=3,values={-96,0,96,-96,0,96,-96,0,96,-96,0,96,-96,0,96,-96,0,96}},
        {id=46,family=6,side=1,weight=76,phase=10,cadence=5,values={52,52,-52,0,0,52,52,-52,0,0,52,52,-52,0,0,52,52,-52}},
        {id=47,family=7,side=-1,weight=92,phase=4,cadence=7,values={-84,0,0,0,0,0,84,-84,0,0,0,0,0,84,-84,0,0,0}},
        {id=48,family=8,side=1,weight=76,phase=16,cadence=2,values={0,0,20,-20,0,40,-40,0,0,20,-20,0,40,-40,0,0,20,-20}},
        {id=49,family=1,side=-1,weight=68,phase=6,cadence=3,values={72,72,0,-72,-72,0,72,72,0,-72,-72,0,72,72,0,-72,-72,0}},
        {id=50,family=2,side=1,weight=84,phase=0,cadence=5,values={0,0,0,0,28,0,0,0,0,-28,0,0,0,0,28,0,0,0}},
        {id=51,family=3,side=-1,weight=68,phase=12,cadence=7,values={0,0,60,60,-60,0,0,0,60,60,-60,0,0,0,60,60,-60,0}},
        {id=52,family=4,side=1,weight=84,phase=6,cadence=2,values={0,0,92,0,-92,-92,0,92,0,0,92,0,-92,-92,0,92,0,0}},
        {id=53,family=5,side=-1,weight=68,phase=0,cadence=4,values={48,-48,0,0,48,-48,0,0,48,-48,0,0,48,-48,0,0,48,-48}},
        {id=54,family=6,side=1,weight=84,phase=12,cadence=6,values={-80,0,0,80,80,-80,0,0,80,80,-80,0,0,80,80,-80,0,0}},
        {id=55,family=7,side=-1,weight=68,phase=6,cadence=8,values={0,0,0,0,36,-36,0,0,0,0,0,36,-36,0,0,0,0,0}},
        {id=56,family=8,side=1,weight=84,phase=0,cadence=3,values={68,-68,0,0,34,-34,0,68,-68,0,0,34,-34,0,68,-68,0,0}},
        {id=57,family=1,side=-1,weight=76,phase=8,cadence=4,values={24,24,0,0,-24,-24,0,0,24,24,0,0,-24,-24,0,0,24,24}},
        {id=58,family=2,side=1,weight=92,phase=2,cadence=6,values={0,0,0,56,0,0,0,0,0,-56,0,0,0,0,0,56,0,0}},
        {id=59,family=3,side=-1,weight=76,phase=14,cadence=8,values={88,88,-88,0,0,0,88,88,-88,0,0,0,88,88,-88,0,0,0}},
        {id=60,family=4,side=1,weight=92,phase=8,cadence=3,values={44,0,-44,-44,0,44,0,0,44,0,-44,-44,0,44,0,0,44,0}},
        {id=61,family=5,side=-1,weight=76,phase=2,cadence=5,values={0,0,0,76,-76,0,0,0,76,-76,0,0,0,76,-76,0,0,0}},
        {id=62,family=6,side=1,weight=92,phase=14,cadence=7,values={0,32,32,-32,0,0,32,32,-32,0,0,32,32,-32,0,0,32,32}},
        {id=63,family=7,side=-1,weight=76,phase=8,cadence=2,values={0,0,64,-64,0,0,0,0,0,64,-64,0,0,0,0,0,64,-64}},
        {id=64,family=8,side=1,weight=92,phase=2,cadence=4,values={0,0,48,-48,0,96,-96,0,0,48,-48,0,96,-96,0,0,48,-48}},
        {id=65,family=1,side=-1,weight=84,phase=10,cadence=5,values={52,52,0,0,0,-52,-52,0,0,0,52,52,0,0,0,-52,-52,0}},
        {id=66,family=2,side=1,weight=68,phase=4,cadence=7,values={0,0,84,0,0,0,0,0,0,-84,0,0,0,0,0,0,84,0}},
        {id=67,family=3,side=-1,weight=84,phase=16,cadence=2,values={-40,0,0,0,40,40,-40,0,0,0,40,40,-40,0,0,0,40,40}},
        {id=68,family=4,side=1,weight=68,phase=10,cadence=4,values={-72,-72,0,72,0,0,72,0,-72,-72,0,72,0,0,72,0,-72,-72}},
        {id=69,family=5,side=-1,weight=84,phase=4,cadence=6,values={0,0,28,-28,0,0,0,0,28,-28,0,0,0,0,28,-28,0,0}},
        {id=70,family=6,side=1,weight=68,phase=16,cadence=8,values={60,-60,0,0,60,60,-60,0,0,60,60,-60,0,0,60,60,-60,0}},
        {id=71,family=7,side=-1,weight=84,phase=10,cadence=3,values={92,-92,0,0,0,0,0,92,-92,0,0,0,0,0,92,-92,0,0}},
        {id=72,family=8,side=1,weight=68,phase=4,cadence=5,values={24,-24,0,48,-48,0,0,24,-24,0,48,-48,0,0,24,-24,0,48}},
        {id=73,family=1,side=-1,weight=92,phase=12,cadence=6,values={80,80,0,0,0,0,-80,-80,0,0,0,0,80,80,0,0,0,0}},
        {id=74,family=2,side=1,weight=76,phase=6,cadence=8,values={0,36,0,0,0,0,0,0,0,-36,0,0,0,0,0,0,0,36}},
        {id=75,family=3,side=-1,weight=92,phase=0,cadence=3,values={0,0,68,68,-68,0,0,0,68,68,-68,0,0,0,68,68,-68,0}},
        {id=76,family=4,side=1,weight=76,phase=12,cadence=5,values={0,24,0,0,24,0,-24,-24,0,24,0,0,24,0,-24,-24,0,24}},
        {id=77,family=5,side=-1,weight=92,phase=6,cadence=7,values={0,56,-56,0,0,0,0,0,56,-56,0,0,0,0,0,56,-56,0}},
        {id=78,family=6,side=1,weight=76,phase=0,cadence=2,values={88,88,-88,0,0,88,88,-88,0,0,88,88,-88,0,0,88,88,-88}},
        {id=79,family=7,side=-1,weight=92,phase=12,cadence=4,values={0,0,0,0,0,44,-44,0,0,0,0,0,44,-44,0,0,0,0}},
        {id=80,family=8,side=1,weight=76,phase=6,cadence=6,values={0,76,-76,0,0,38,-38,0,76,-76,0,0,38,-38,0,76,-76,0}},
        {id=81,family=1,side=-1,weight=68,phase=14,cadence=7,values={32,32,0,0,0,0,0,-32,-32,0,0,0,0,0,32,32,0,0}},
        {id=82,family=2,side=1,weight=84,phase=8,cadence=2,values={0,64,0,-64,0,64,0,-64,0,64,0,-64,0,64,0,-64,0,64}},
        {id=83,family=3,side=-1,weight=68,phase=2,cadence=4,values={96,96,-96,0,0,0,96,96,-96,0,0,0,96,96,-96,0,0,0}},
        {id=84,family=4,side=1,weight=84,phase=14,cadence=6,values={0,0,52,0,-52,-52,0,52,0,0,52,0,-52,-52,0,52,0,0}},
        {id=85,family=5,side=-1,weight=68,phase=8,cadence=8,values={84,-84,0,0,0,0,0,0,84,-84,0,0,0,0,0,0,84,-84}},
        {id=86,family=6,side=1,weight=84,phase=2,cadence=3,values={-40,0,0,40,40,-40,0,0,40,40,-40,0,0,40,40,-40,0,0}},
        {id=87,family=7,side=-1,weight=68,phase=14,cadence=5,values={0,0,0,72,-72,0,0,0,0,0,72,-72,0,0,0,0,0,72}},
        {id=88,family=8,side=1,weight=84,phase=8,cadence=7,values={-28,0,0,14,-14,0,28,-28,0,0,14,-14,0,28,-28,0,0,14}},
        {id=89,family=1,side=-1,weight=76,phase=16,cadence=8,values={60,60,0,0,0,0,0,0,-60,-60,0,0,0,0,0,0,60,60}},
        {id=90,family=2,side=1,weight=92,phase=10,cadence=3,values={0,-92,0,0,92,0,0,-92,0,0,92,0,0,-92,0,0,92,0}},
        {id=91,family=3,side=-1,weight=76,phase=4,cadence=5,values={-48,0,0,0,48,48,-48,0,0,0,48,48,-48,0,0,0,48,48}},
        {id=92,family=4,side=1,weight=92,phase=16,cadence=7,values={80,0,-80,-80,0,80,0,0,80,0,-80,-80,0,80,0,0,80,0}},
        {id=93,family=5,side=-1,weight=76,phase=10,cadence=2,values={36,-36,36,-36,36,-36,36,-36,36,-36,36,-36,36,-36,36,-36,36,-36}},
        {id=94,family=6,side=1,weight=92,phase=4,cadence=4,values={0,68,68,-68,0,0,68,68,-68,0,0,68,68,-68,0,0,68,68}},
        {id=95,family=7,side=-1,weight=76,phase=16,cadence=6,values={0,24,-24,0,0,0,0,0,24,-24,0,0,0,0,0,24,-24,0}},
        {id=96,family=8,side=1,weight=92,phase=10,cadence=8,values={0,28,-28,0,56,-56,0,0,28,-28,0,56,-56,0,0,28,-28,0}},
        {id=97,family=1,side=-1,weight=84,phase=0,cadence=2,values={88,88,-88,-88,88,88,-88,-88,88,88,-88,-88,88,88,-88,-88,88,88}},
        {id=98,family=2,side=1,weight=68,phase=12,cadence=4,values={0,0,0,-44,0,0,0,44,0,0,0,-44,0,0,0,44,0,0}},
        {id=99,family=3,side=-1,weight=84,phase=6,cadence=6,values={0,0,76,76,-76,0,0,0,76,76,-76,0,0,0,76,76,-76,0}},
        {id=100,family=4,side=1,weight=68,phase=0,cadence=8,values={32,0,-32,-32,0,32,0,0,32,0,-32,-32,0,32,0,0,32,0}},
        {id=101,family=5,side=-1,weight=84,phase=12,cadence=3,values={64,-64,0,64,-64,0,64,-64,0,64,-64,0,64,-64,0,64,-64,0}},
        {id=102,family=6,side=1,weight=68,phase=6,cadence=5,values={96,-96,0,0,96,96,-96,0,0,96,96,-96,0,0,96,96,-96,0}},
        {id=103,family=7,side=-1,weight=84,phase=0,cadence=7,values={0,0,0,52,-52,0,0,0,0,0,52,-52,0,0,0,0,0,52}},
        {id=104,family=8,side=1,weight=68,phase=12,cadence=2,values={-42,0,84,-84,0,0,42,-42,0,84,-84,0,0,42,-42,0,84,-84}},
        {id=105,family=1,side=-1,weight=92,phase=2,cadence=3,values={0,-40,-40,0,40,40,0,-40,-40,0,40,40,0,-40,-40,0,40,40}},
        {id=106,family=2,side=1,weight=76,phase=14,cadence=5,values={72,0,0,0,0,-72,0,0,0,0,72,0,0,0,0,-72,0,0}},
        {id=107,family=3,side=-1,weight=92,phase=8,cadence=7,values={28,28,-28,0,0,0,28,28,-28,0,0,0,28,28,-28,0,0,0}},
        {id=108,family=4,side=1,weight=76,phase=2,cadence=2,values={-60,-60,0,60,0,0,60,0,-60,-60,0,60,0,0,60,0,-60,-60}},
        {id=109,family=5,side=-1,weight=92,phase=14,cadence=4,values={0,0,92,-92,0,0,92,-92,0,0,92,-92,0,0,92,-92,0,0}},
        {id=110,family=6,side=1,weight=76,phase=8,cadence=6,values={0,0,48,48,-48,0,0,48,48,-48,0,0,48,48,-48,0,0,48}},
        {id=111,family=7,side=-1,weight=92,phase=2,cadence=8,values={0,80,-80,0,0,0,0,0,80,-80,0,0,0,0,0,80,-80,0}},
        {id=112,family=8,side=1,weight=76,phase=14,cadence=3,values={36,-36,0,0,18,-18,0,36,-36,0,0,18,-18,0,36,-36,0,0}},
        {id=113,family=1,side=-1,weight=68,phase=4,cadence=4,values={-68,-68,0,0,68,68,0,0,-68,-68,0,0,68,68,0,0,-68,-68}},
        {id=114,family=2,side=1,weight=84,phase=16,cadence=6,values={0,24,0,0,0,0,0,-24,0,0,0,0,0,24,0,0,0,0}},
        {id=115,family=3,side=-1,weight=68,phase=10,cadence=8,values={-56,0,0,0,56,56,-56,0,0,0,56,56,-56,0,0,0,56,56}},
        {id=116,family=4,side=1,weight=84,phase=4,cadence=3,values={0,88,0,0,88,0,-88,-88,0,88,0,0,88,0,-88,-88,0,88}},
        {id=117,family=5,side=-1,weight=68,phase=16,cadence=5,values={-44,0,0,0,44,-44,0,0,0,44,-44,0,0,0,44,-44,0,0}},
        {id=118,family=6,side=1,weight=84,phase=10,cadence=7,values={76,76,-76,0,0,76,76,-76,0,0,76,76,-76,0,0,76,76,-76}},
        {id=119,family=7,side=-1,weight=68,phase=4,cadence=2,values={-32,0,0,0,0,0,32,-32,0,0,0,0,0,32,-32,0,0,0}},
        {id=120,family=8,side=1,weight=84,phase=16,cadence=4,values={0,0,32,-32,0,64,-64,0,0,32,-32,0,64,-64,0,0,32,-32}},
        {id=121,family=1,side=-1,weight=76,phase=6,cadence=5,values={-96,0,0,0,96,96,0,0,0,-96,-96,0,0,0,96,96,0,0}},
        {id=122,family=2,side=1,weight=92,phase=0,cadence=7,values={0,0,0,0,0,0,52,0,0,0,0,0,0,-52,0,0,0,0}},
        {id=123,family=3,side=-1,weight=76,phase=12,cadence=2,values={0,0,84,84,-84,0,0,0,84,84,-84,0,0,0,84,84,-84,0}},
        {id=124,family=4,side=1,weight=92,phase=6,cadence=4,values={0,0,40,0,-40,-40,0,40,0,0,40,0,-40,-40,0,40,0,0}},
        {id=125,family=5,side=-1,weight=76,phase=0,cadence=6,values={72,-72,0,0,0,0,72,-72,0,0,0,0,72,-72,0,0,0,0}},
        {id=126,family=6,side=1,weight=92,phase=12,cadence=8,values={-28,0,0,28,28,-28,0,0,28,28,-28,0,0,28,28,-28,0,0}},
        {id=127,family=7,side=-1,weight=76,phase=6,cadence=3,values={0,0,0,0,60,-60,0,0,0,0,0,60,-60,0,0,0,0,0}},
        {id=128,family=8,side=1,weight=92,phase=0,cadence=5,values={92,-92,0,0,46,-46,0,92,-92,0,0,46,-46,0,92,-92,0,0}},
        {id=129,family=1,side=-1,weight=84,phase=8,cadence=6,values={0,0,0,0,48,48,0,0,0,0,-48,-48,0,0,0,0,48,48}},
        {id=130,family=2,side=1,weight=68,phase=2,cadence=8,values={0,0,0,0,0,80,0,0,0,0,0,0,0,-80,0,0,0,0}},
        {id=131,family=3,side=-1,weight=84,phase=14,cadence=3,values={36,36,-36,0,0,0,36,36,-36,0,0,0,36,36,-36,0,0,0}},
        {id=132,family=4,side=1,weight=68,phase=8,cadence=5,values={68,0,-68,-68,0,68,0,0,68,0,-68,-68,0,68,0,0,68,0}},
        {id=133,family=5,side=-1,weight=84,phase=2,cadence=7,values={0,0,0,0,0,24,-24,0,0,0,0,0,24,-24,0,0,0,0}},
        {id=134,family=6,side=1,weight=68,phase=14,cadence=2,values={0,56,56,-56,0,0,56,56,-56,0,0,56,56,-56,0,0,56,56}},
        {id=135,family=7,side=-1,weight=84,phase=8,cadence=4,values={0,0,88,-88,0,0,0,0,0,88,-88,0,0,0,0,0,88,-88}},
        {id=136,family=8,side=1,weight=68,phase=2,cadence=6,values={0,0,22,-22,0,44,-44,0,0,22,-22,0,44,-44,0,0,22,-22}},
        {id=137,family=1,side=-1,weight=92,phase=10,cadence=7,values={0,0,0,0,76,76,0,0,0,0,0,-76,-76,0,0,0,0,0}},
        {id=138,family=2,side=1,weight=76,phase=4,cadence=2,values={0,32,0,-32,0,32,0,-32,0,32,0,-32,0,32,0,-32,0,32}},
        {id=139,family=3,side=-1,weight=92,phase=16,cadence=4,values={-64,0,0,0,64,64,-64,0,0,0,64,64,-64,0,0,0,64,64}},
        {id=140,family=4,side=1,weight=76,phase=10,cadence=6,values={-96,-96,0,96,0,0,96,0,-96,-96,0,96,0,0,96,0,-96,-96}},
        {id=141,family=5,side=-1,weight=92,phase=4,cadence=8,values={0,0,0,0,52,-52,0,0,0,0,0,0,52,-52,0,0,0,0}},
        {id=142,family=6,side=1,weight=76,phase=16,cadence=3,values={84,-84,0,0,84,84,-84,0,0,84,84,-84,0,0,84,84,-84,0}},
        {id=143,family=7,side=-1,weight=92,phase=10,cadence=5,values={40,-40,0,0,0,0,0,40,-40,0,0,0,0,0,40,-40,0,0}},
        {id=144,family=8,side=1,weight=76,phase=4,cadence=7,values={36,-36,0,72,-72,0,0,36,-36,0,72,-72,0,0,36,-36,0,72}},
        {id=145,family=1,side=-1,weight=68,phase=12,cadence=8,values={0,0,0,0,28,28,0,0,0,0,0,0,-28,-28,0,0,0,0}},
        {id=146,family=2,side=1,weight=84,phase=6,cadence=3,values={0,0,60,0,0,-60,0,0,60,0,0,-60,0,0,60,0,0,-60}},
        {id=147,family=3,side=-1,weight=68,phase=0,cadence=5,values={0,0,92,92,-92,0,0,0,92,92,-92,0,0,0,92,92,-92,0}},
        {id=148,family=4,side=1,weight=84,phase=12,cadence=7,values={0,48,0,0,48,0,-48,-48,0,48,0,0,48,0,-48,-48,0,48}},
        {id=149,family=5,side=-1,weight=68,phase=6,cadence=2,values={80,-80,80,-80,80,-80,80,-80,80,-80,80,-80,80,-80,80,-80,80,-80}},
        {id=150,family=6,side=1,weight=84,phase=0,cadence=4,values={36,36,-36,0,0,36,36,-36,0,0,36,36,-36,0,0,36,36,-36}},
        {id=151,family=7,side=-1,weight=68,phase=12,cadence=6,values={0,0,0,0,0,68,-68,0,0,0,0,0,68,-68,0,0,0,0}},
        {id=152,family=8,side=1,weight=84,phase=6,cadence=8,values={0,24,-24,0,0,12,-12,0,24,-24,0,0,12,-12,0,24,-24,0}},
        {id=153,family=1,side=-1,weight=76,phase=14,cadence=2,values={-56,-56,56,56,-56,-56,56,56,-56,-56,56,56,-56,-56,56,56,-56,-56}},
        {id=154,family=2,side=1,weight=92,phase=8,cadence=4,values={0,0,0,88,0,0,0,-88,0,0,0,88,0,0,0,-88,0,0}},
        {id=155,family=3,side=-1,weight=76,phase=2,cadence=6,values={44,44,-44,0,0,0,44,44,-44,0,0,0,44,44,-44,0,0,0}},
        {id=156,family=4,side=1,weight=92,phase=14,cadence=8,values={0,0,76,0,-76,-76,0,76,0,0,76,0,-76,-76,0,76,0,0}},
        {id=157,family=5,side=-1,weight=76,phase=8,cadence=3,values={0,32,-32,0,32,-32,0,32,-32,0,32,-32,0,32,-32,0,32,-32}},
        {id=158,family=6,side=1,weight=92,phase=2,cadence=5,values={-64,0,0,64,64,-64,0,0,64,64,-64,0,0,64,64,-64,0,0}},
        {id=159,family=7,side=-1,weight=76,phase=14,cadence=7,values={0,0,0,96,-96,0,0,0,0,0,96,-96,0,0,0,0,0,96}},
        {id=160,family=8,side=1,weight=92,phase=8,cadence=2,values={-52,0,0,26,-26,0,52,-52,0,0,26,-26,0,52,-52,0,0,26}},
        {id=161,family=1,side=-1,weight=84,phase=16,cadence=3,values={-84,0,84,84,0,-84,-84,0,84,84,0,-84,-84,0,84,84,0,-84}},
        {id=162,family=2,side=1,weight=68,phase=10,cadence=5,values={0,0,0,0,40,0,0,0,0,-40,0,0,0,0,40,0,0,0}},
        {id=163,family=3,side=-1,weight=84,phase=4,cadence=7,values={-72,0,0,0,72,72,-72,0,0,0,72,72,-72,0,0,0,72,72}},
        {id=164,family=4,side=1,weight=68,phase=16,cadence=2,values={28,0,-28,-28,0,28,0,0,28,0,-28,-28,0,28,0,0,28,0}},
        {id=165,family=5,side=-1,weight=84,phase=10,cadence=4,values={0,0,60,-60,0,0,60,-60,0,0,60,-60,0,0,60,-60,0,0}},
        {id=166,family=6,side=1,weight=68,phase=4,cadence=6,values={0,92,92,-92,0,0,92,92,-92,0,0,92,92,-92,0,0,92,92}},
        {id=167,family=7,side=-1,weight=84,phase=16,cadence=8,values={0,48,-48,0,0,0,0,0,48,-48,0,0,0,0,0,48,-48,0}},
        {id=168,family=8,side=1,weight=68,phase=10,cadence=3,values={0,40,-40,0,80,-80,0,0,40,-40,0,80,-80,0,0,40,-40,0}},
        {id=169,family=1,side=-1,weight=92,phase=0,cadence=4,values={36,36,0,0,-36,-36,0,0,36,36,0,0,-36,-36,0,0,36,36}},
        {id=170,family=2,side=1,weight=76,phase=12,cadence=6,values={0,0,0,0,0,68,0,0,0,0,0,-68,0,0,0,0,0,68}},
        {id=171,family=3,side=-1,weight=92,phase=6,cadence=8,values={0,0,24,24,-24,0,0,0,24,24,-24,0,0,0,24,24,-24,0}},
        {id=172,family=4,side=1,weight=76,phase=0,cadence=3,values={56,0,-56,-56,0,56,0,0,56,0,-56,-56,0,56,0,0,56,0}},
        {id=173,family=5,side=-1,weight=92,phase=12,cadence=5,values={0,0,0,88,-88,0,0,0,88,-88,0,0,0,88,-88,0,0,0}},
        {id=174,family=6,side=1,weight=76,phase=6,cadence=7,values={44,-44,0,0,44,44,-44,0,0,44,44,-44,0,0,44,44,-44,0}},
        {id=175,family=7,side=-1,weight=92,phase=0,cadence=2,values={0,0,0,76,-76,0,0,0,0,0,76,-76,0,0,0,0,0,76}},
        {id=176,family=8,side=1,weight=76,phase=12,cadence=4,values={-16,0,32,-32,0,0,16,-16,0,32,-32,0,0,16,-16,0,32,-32}},
        {id=177,family=1,side=-1,weight=68,phase=2,cadence=5,values={0,0,0,-64,-64,0,0,0,64,64,0,0,0,-64,-64,0,0,0}},
        {id=178,family=2,side=1,weight=84,phase=14,cadence=7,values={0,0,0,0,0,0,96,0,0,0,0,0,0,-96,0,0,0,0}},
        {id=179,family=3,side=-1,weight=68,phase=8,cadence=2,values={52,52,-52,0,0,0,52,52,-52,0,0,0,52,52,-52,0,0,0}},
        {id=180,family=4,side=1,weight=84,phase=2,cadence=4,values={-84,-84,0,84,0,0,84,0,-84,-84,0,84,0,0,84,0,-84,-84}},
        {id=181,family=5,side=-1,weight=68,phase=14,cadence=6,values={0,0,0,0,40,-40,0,0,0,0,40,-40,0,0,0,0,40,-40}},
        {id=182,family=6,side=1,weight=84,phase=8,cadence=8,values={0,0,72,72,-72,0,0,72,72,-72,0,0,72,72,-72,0,0,72}},
        {id=183,family=7,side=-1,weight=68,phase=2,cadence=3,values={0,28,-28,0,0,0,0,0,28,-28,0,0,0,0,0,28,-28,0}},
        {id=184,family=8,side=1,weight=84,phase=14,cadence=5,values={60,-60,0,0,30,-30,0,60,-60,0,0,30,-30,0,60,-60,0,0}},
        {id=185,family=1,side=-1,weight=76,phase=4,cadence=6,values={0,0,-92,-92,0,0,0,0,92,92,0,0,0,0,-92,-92,0,0}},
        {id=186,family=2,side=1,weight=92,phase=16,cadence=8,values={0,0,0,0,0,0,0,48,0,0,0,0,0,0,0,-48,0,0}},
        {id=187,family=3,side=-1,weight=76,phase=10,cadence=3,values={-80,0,0,0,80,80,-80,0,0,0,80,80,-80,0,0,0,80,80}},
        {id=188,family=4,side=1,weight=92,phase=4,cadence=5,values={0,36,0,0,36,0,-36,-36,0,36,0,0,36,0,-36,-36,0,36}},
        {id=189,family=5,side=-1,weight=76,phase=16,cadence=7,values={0,0,0,0,0,68,-68,0,0,0,0,0,68,-68,0,0,0,0}},
        {id=190,family=6,side=1,weight=92,phase=10,cadence=2,values={24,24,-24,0,0,24,24,-24,0,0,24,24,-24,0,0,24,24,-24}},
        {id=191,family=7,side=-1,weight=76,phase=4,cadence=4,values={-56,0,0,0,0,0,56,-56,0,0,0,0,0,56,-56,0,0,0}},
        {id=192,family=8,side=1,weight=92,phase=16,cadence=6,values={0,0,44,-44,0,88,-88,0,0,44,-44,0,88,-88,0,0,44,-44}},
        {id=193,family=1,side=-1,weight=84,phase=6,cadence=7,values={0,-44,-44,0,0,0,0,0,44,44,0,0,0,0,0,-44,-44,0}},
        {id=194,family=2,side=1,weight=68,phase=0,cadence=2,values={0,76,0,-76,0,76,0,-76,0,76,0,-76,0,76,0,-76,0,76}},
        {id=195,family=3,side=-1,weight=84,phase=12,cadence=4,values={0,0,32,32,-32,0,0,0,32,32,-32,0,0,0,32,32,-32,0}},
        {id=196,family=4,side=1,weight=68,phase=6,cadence=6,values={0,0,64,0,-64,-64,0,64,0,0,64,0,-64,-64,0,64,0,0}},
        {id=197,family=5,side=-1,weight=84,phase=0,cadence=8,values={96,-96,0,0,0,0,0,0,96,-96,0,0,0,0,0,0,96,-96}},
        {id=198,family=6,side=1,weight=68,phase=12,cadence=3,values={-52,0,0,52,52,-52,0,0,52,52,-52,0,0,52,52,-52,0,0}},
        {id=199,family=7,side=-1,weight=84,phase=6,cadence=5,values={0,0,0,0,84,-84,0,0,0,0,0,84,-84,0,0,0,0,0}},
        {id=200,family=8,side=1,weight=68,phase=0,cadence=7,values={40,-40,0,0,20,-20,0,40,-40,0,0,20,-20,0,40,-40,0,0}},
        {id=201,family=1,side=-1,weight=92,phase=8,cadence=8,values={-72,-72,0,0,0,0,0,0,72,72,0,0,0,0,0,0,-72,-72}},
        {id=202,family=2,side=1,weight=76,phase=2,cadence=3,values={28,0,0,-28,0,0,28,0,0,-28,0,0,28,0,0,-28,0,0}},
        {id=203,family=3,side=-1,weight=92,phase=14,cadence=5,values={60,60,-60,0,0,0,60,60,-60,0,0,0,60,60,-60,0,0,0}},
        {id=204,family=4,side=1,weight=76,phase=8,cadence=7,values={92,0,-92,-92,0,92,0,0,92,0,-92,-92,0,92,0,0,92,0}},
        {id=205,family=5,side=-1,weight=92,phase=2,cadence=2,values={48,-48,48,-48,48,-48,48,-48,48,-48,48,-48,48,-48,48,-48,48,-48}},
        {id=206,family=6,side=1,weight=76,phase=14,cadence=4,values={0,80,80,-80,0,0,80,80,-80,0,0,80,80,-80,0,0,80,80}},
        {id=207,family=7,side=-1,weight=92,phase=8,cadence=6,values={0,0,36,-36,0,0,0,0,0,36,-36,0,0,0,0,0,36,-36}},
        {id=208,family=8,side=1,weight=76,phase=2,cadence=8,values={0,0,34,-34,0,68,-68,0,0,34,-34,0,68,-68,0,0,34,-34}},
        {id=209,family=1,side=-1,weight=68,phase=10,cadence=2,values={-24,-24,24,24,-24,-24,24,24,-24,-24,24,24,-24,-24,24,24,-24,-24}},
        {id=210,family=2,side=1,weight=84,phase=4,cadence=4,values={0,0,0,-56,0,0,0,56,0,0,0,-56,0,0,0,56,0,0}},
        {id=211,family=3,side=-1,weight=68,phase=16,cadence=6,values={-88,0,0,0,88,88,-88,0,0,0,88,88,-88,0,0,0,88,88}},
        {id=212,family=4,side=1,weight=84,phase=10,cadence=8,values={-44,-44,0,44,0,0,44,0,-44,-44,0,44,0,0,44,0,-44,-44}},
        {id=213,family=5,side=-1,weight=68,phase=4,cadence=3,values={-76,0,76,-76,0,76,-76,0,76,-76,0,76,-76,0,76,-76,0,76}},
        {id=214,family=6,side=1,weight=84,phase=16,cadence=5,values={32,-32,0,0,32,32,-32,0,0,32,32,-32,0,0,32,32,-32,0}},
        {id=215,family=7,side=-1,weight=68,phase=10,cadence=7,values={64,-64,0,0,0,0,0,64,-64,0,0,0,0,0,64,-64,0,0}},
        {id=216,family=8,side=1,weight=84,phase=4,cadence=2,values={48,-48,0,96,-96,0,0,48,-48,0,96,-96,0,0,48,-48,0,96}},
        {id=217,family=1,side=-1,weight=76,phase=12,cadence=3,values={52,52,0,-52,-52,0,52,52,0,-52,-52,0,52,52,0,-52,-52,0}},
        {id=218,family=2,side=1,weight=92,phase=6,cadence=5,values={0,0,0,-84,0,0,0,0,84,0,0,0,0,-84,0,0,0,0}},
        {id=219,family=3,side=-1,weight=76,phase=0,cadence=7,values={0,0,40,40,-40,0,0,0,40,40,-40,0,0,0,40,40,-40,0}},
        {id=220,family=4,side=1,weight=92,phase=12,cadence=2,values={0,72,0,0,72,0,-72,-72,0,72,0,0,72,0,-72,-72,0,72}},
        {id=221,family=5,side=-1,weight=76,phase=6,cadence=4,values={0,0,28,-28,0,0,28,-28,0,0,28,-28,0,0,28,-28,0,0}},
        {id=222,family=6,side=1,weight=92,phase=0,cadence=6,values={60,60,-60,0,0,60,60,-60,0,0,60,60,-60,0,0,60,60,-60}},
        {id=223,family=7,side=-1,weight=76,phase=12,cadence=8,values={0,0,0,0,0,92,-92,0,0,0,0,0,92,-92,0,0,0,0}},
        {id=224,family=8,side=1,weight=92,phase=6,cadence=3,values={0,48,-48,0,0,24,-24,0,48,-48,0,0,24,-24,0,48,-48,0}},
        {id=225,family=1,side=-1,weight=84,phase=14,cadence=4,values={0,0,80,80,0,0,-80,-80,0,0,80,80,0,0,-80,-80,0,0}},
        {id=226,family=2,side=1,weight=68,phase=8,cadence=6,values={0,0,0,-36,0,0,0,0,0,36,0,0,0,0,0,-36,0,0}},
        {id=227,family=3,side=-1,weight=84,phase=2,cadence=8,values={68,68,-68,0,0,0,68,68,-68,0,0,0,68,68,-68,0,0,0}},
        {id=228,family=4,side=1,weight=68,phase=14,cadence=3,values={0,0,24,0,-24,-24,0,24,0,0,24,0,-24,-24,0,24,0,0}},
        {id=229,family=5,side=-1,weight=84,phase=8,cadence=5,values={0,0,56,-56,0,0,0,56,-56,0,0,0,56,-56,0,0,0,56}},
        {id=230,family=6,side=1,weight=68,phase=2,cadence=7,values={-88,0,0,88,88,-88,0,0,88,88,-88,0,0,88,88,-88,0,0}},
        {id=231,family=7,side=-1,weight=84,phase=14,cadence=2,values={0,0,0,44,-44,0,0,0,0,0,44,-44,0,0,0,0,0,44}},
        {id=232,family=8,side=1,weight=68,phase=8,cadence=4,values={-76,0,0,38,-38,0,76,-76,0,0,38,-38,0,76,-76,0,0,38}},
        {id=233,family=1,side=-1,weight=92,phase=16,cadence=5,values={-32,0,0,0,32,32,0,0,0,-32,-32,0,0,0,32,32,0,0}},
        {id=234,family=2,side=1,weight=76,phase=10,cadence=7,values={0,0,0,-64,0,0,0,0,0,0,64,0,0,0,0,0,0,-64}},
        {id=235,family=3,side=-1,weight=92,phase=4,cadence=2,values={-96,0,0,0,96,96,-96,0,0,0,96,96,-96,0,0,0,96,96}},
        {id=236,family=4,side=1,weight=76,phase=16,cadence=4,values={52,0,-52,-52,0,52,0,0,52,0,-52,-52,0,52,0,0,52,0}},
        {id=237,family=5,side=-1,weight=92,phase=10,cadence=6,values={0,0,84,-84,0,0,0,0,84,-84,0,0,0,0,84,-84,0,0}},
        {id=238,family=6,side=1,weight=76,phase=4,cadence=8,values={0,40,40,-40,0,0,40,40,-40,0,0,40,40,-40,0,0,40,40}},
        {id=239,family=7,side=-1,weight=92,phase=16,cadence=3,values={0,72,-72,0,0,0,0,0,72,-72,0,0,0,0,0,72,-72,0}},
        {id=240,family=8,side=1,weight=76,phase=10,cadence=5,values={0,14,-14,0,28,-28,0,0,14,-14,0,28,-28,0,0,14,-14,0}},
        {id=241,family=1,side=-1,weight=68,phase=0,cadence=6,values={60,60,0,0,0,0,-60,-60,0,0,0,0,60,60,0,0,0,0}},
        {id=242,family=2,side=1,weight=84,phase=12,cadence=8,values={0,0,0,-92,0,0,0,0,0,0,0,92,0,0,0,0,0,0}},
        {id=243,family=3,side=-1,weight=68,phase=6,cadence=3,values={0,0,48,48,-48,0,0,0,48,48,-48,0,0,0,48,48,-48,0}},
        {id=244,family=4,side=1,weight=84,phase=0,cadence=5,values={80,0,-80,-80,0,80,0,0,80,0,-80,-80,0,80,0,0,80,0}},
        {id=245,family=5,side=-1,weight=68,phase=12,cadence=7,values={0,0,36,-36,0,0,0,0,0,36,-36,0,0,0,0,0,36,-36}},
        {id=246,family=6,side=1,weight=84,phase=6,cadence=2,values={68,-68,0,0,68,68,-68,0,0,68,68,-68,0,0,68,68,-68,0}},
        {id=247,family=7,side=-1,weight=68,phase=0,cadence=4,values={0,0,0,24,-24,0,0,0,0,0,24,-24,0,0,0,0,0,24}},
        {id=248,family=8,side=1,weight=84,phase=12,cadence=6,values={-28,0,56,-56,0,0,28,-28,0,56,-56,0,0,28,-28,0,56,-56}},
        {id=249,family=1,side=-1,weight=76,phase=2,cadence=7,values={0,0,0,0,0,-88,-88,0,0,0,0,0,88,88,0,0,0,0}},
        {id=250,family=2,side=1,weight=92,phase=14,cadence=2,values={0,-44,0,44,0,-44,0,44,0,-44,0,44,0,-44,0,44,0,-44}},
        {id=251,family=3,side=-1,weight=76,phase=8,cadence=4,values={76,76,-76,0,0,0,76,76,-76,0,0,0,76,76,-76,0,0,0}},
        {id=252,family=4,side=1,weight=92,phase=2,cadence=6,values={-32,-32,0,32,0,0,32,0,-32,-32,0,32,0,0,32,0,-32,-32}},
        {id=253,family=5,side=-1,weight=76,phase=14,cadence=8,values={0,0,64,-64,0,0,0,0,0,0,64,-64,0,0,0,0,0,0}},
        {id=254,family=6,side=1,weight=92,phase=8,cadence=3,values={0,0,96,96,-96,0,0,96,96,-96,0,0,96,96,-96,0,0,96}},
        {id=255,family=7,side=-1,weight=76,phase=2,cadence=5,values={0,52,-52,0,0,0,0,0,52,-52,0,0,0,0,0,52,-52,0}},
        {id=256,family=8,side=1,weight=92,phase=14,cadence=7,values={84,-84,0,0,42,-42,0,84,-84,0,0,42,-42,0,84,-84,0,0}},
        {id=257,family=1,side=-1,weight=84,phase=4,cadence=8,values={0,0,0,0,-40,-40,0,0,0,0,0,0,40,40,0,0,0,0}},
        {id=258,family=2,side=1,weight=68,phase=16,cadence=3,values={0,-72,0,0,72,0,0,-72,0,0,72,0,0,-72,0,0,72,0}},
        {id=259,family=3,side=-1,weight=84,phase=10,cadence=5,values={-28,0,0,0,28,28,-28,0,0,0,28,28,-28,0,0,0,28,28}},
        {id=260,family=4,side=1,weight=68,phase=4,cadence=7,values={0,60,0,0,60,0,-60,-60,0,60,0,0,60,0,-60,-60,0,60}},
        {id=261,family=5,side=-1,weight=84,phase=16,cadence=2,values={92,-92,92,-92,92,-92,92,-92,92,-92,92,-92,92,-92,92,-92,92,-92}},
        {id=262,family=6,side=1,weight=68,phase=10,cadence=4,values={48,48,-48,0,0,48,48,-48,0,0,48,48,-48,0,0,48,48,-48}},
        {id=263,family=7,side=-1,weight=84,phase=4,cadence=6,values={-80,0,0,0,0,0,80,-80,0,0,0,0,0,80,-80,0,0,0}},
        {id=264,family=8,side=1,weight=68,phase=16,cadence=8,values={0,0,18,-18,0,36,-36,0,0,18,-18,0,36,-36,0,0,18,-18}},
        {id=265,family=1,side=-1,weight=92,phase=6,cadence=2,values={-68,-68,68,68,-68,-68,68,68,-68,-68,68,68,-68,-68,68,68,-68,-68}},
        {id=266,family=2,side=1,weight=76,phase=0,cadence=4,values={0,0,0,24,0,0,0,-24,0,0,0,24,0,0,0,-24,0,0}},
        {id=267,family=3,side=-1,weight=92,phase=12,cadence=6,values={0,0,56,56,-56,0,0,0,56,56,-56,0,0,0,56,56,-56,0}},
        {id=268,family=4,side=1,weight=76,phase=6,cadence=8,values={0,0,88,0,-88,-88,0,88,0,0,88,0,-88,-88,0,88,0,0}},
        {id=269,family=5,side=-1,weight=92,phase=0,cadence=3,values={44,-44,0,44,-44,0,44,-44,0,44,-44,0,44,-44,0,44,-44,0}},
        {id=270,family=6,side=1,weight=76,phase=12,cadence=5,values={-76,0,0,76,76,-76,0,0,76,76,-76,0,0,76,76,-76,0,0}},
        {id=271,family=7,side=-1,weight=92,phase=6,cadence=7,values={0,0,0,0,32,-32,0,0,0,0,0,32,-32,0,0,0,0,0}},
        {id=272,family=8,side=1,weight=76,phase=0,cadence=2,values={64,-64,0,0,32,-32,0,64,-64,0,0,32,-32,0,64,-64,0,0}},
        {id=273,family=1,side=-1,weight=68,phase=8,cadence=3,values={0,-96,-96,0,96,96,0,-96,-96,0,96,96,0,-96,-96,0,96,96}},
        {id=274,family=2,side=1,weight=84,phase=2,cadence=5,values={0,0,52,0,0,0,0,-52,0,0,0,0,52,0,0,0,0,-52}},
        {id=275,family=3,side=-1,weight=68,phase=14,cadence=7,values={84,84,-84,0,0,0,84,84,-84,0,0,0,84,84,-84,0,0,0}},
        {id=276,family=4,side=1,weight=84,phase=8,cadence=2,values={40,0,-40,-40,0,40,0,0,40,0,-40,-40,0,40,0,0,40,0}},
        {id=277,family=5,side=-1,weight=68,phase=2,cadence=4,values={0,0,72,-72,0,0,72,-72,0,0,72,-72,0,0,72,-72,0,0}},
        {id=278,family=6,side=1,weight=84,phase=14,cadence=6,values={0,28,28,-28,0,0,28,28,-28,0,0,28,28,-28,0,0,28,28}},
        {id=279,family=7,side=-1,weight=68,phase=8,cadence=8,values={0,0,60,-60,0,0,0,0,0,60,-60,0,0,0,0,0,60,-60}},
        {id=280,family=8,side=1,weight=84,phase=2,cadence=3,values={0,0,46,-46,0,92,-92,0,0,46,-46,0,92,-92,0,0,46,-46}},
        {id=281,family=1,side=-1,weight=76,phase=10,cadence=4,values={0,0,-48,-48,0,0,48,48,0,0,-48,-48,0,0,48,48,0,0}},
        {id=282,family=2,side=1,weight=92,phase=4,cadence=6,values={0,80,0,0,0,0,0,-80,0,0,0,0,0,80,0,0,0,0}},
        {id=283,family=3,side=-1,weight=76,phase=16,cadence=8,values={-36,0,0,0,36,36,-36,0,0,0,36,36,-36,0,0,0,36,36}},
        {id=284,family=4,side=1,weight=92,phase=10,cadence=3,values={-68,-68,0,68,0,0,68,0,-68,-68,0,68,0,0,68,0,-68,-68}},
        {id=285,family=5,side=-1,weight=76,phase=4,cadence=5,values={0,24,-24,0,0,0,24,-24,0,0,0,24,-24,0,0,0,24,-24}},
        {id=286,family=6,side=1,weight=92,phase=16,cadence=7,values={56,-56,0,0,56,56,-56,0,0,56,56,-56,0,0,56,56,-56,0}},
        {id=287,family=7,side=-1,weight=76,phase=10,cadence=2,values={88,-88,0,0,0,0,0,88,-88,0,0,0,0,0,88,-88,0,0}},
        {id=288,family=8,side=1,weight=92,phase=4,cadence=4,values={22,-22,0,44,-44,0,0,22,-22,0,44,-44,0,0,22,-22,0,44}},
        {id=289,family=1,side=-1,weight=84,phase=12,cadence=5,values={0,0,0,-76,-76,0,0,0,76,76,0,0,0,-76,-76,0,0,0}},
        {id=290,family=2,side=1,weight=68,phase=6,cadence=7,values={32,0,0,0,0,0,0,-32,0,0,0,0,0,0,32,0,0,0}},
        {id=291,family=3,side=-1,weight=84,phase=0,cadence=2,values={0,0,64,64,-64,0,0,0,64,64,-64,0,0,0,64,64,-64,0}},
        {id=292,family=4,side=1,weight=68,phase=12,cadence=4,values={0,96,0,0,96,0,-96,-96,0,96,0,0,96,0,-96,-96,0,96}},
        {id=293,family=5,side=-1,weight=84,phase=6,cadence=6,values={52,-52,0,0,0,0,52,-52,0,0,0,0,52,-52,0,0,0,0}},
        {id=294,family=6,side=1,weight=68,phase=0,cadence=8,values={84,84,-84,0,0,84,84,-84,0,0,84,84,-84,0,0,84,84,-84}},
        {id=295,family=7,side=-1,weight=84,phase=12,cadence=3,values={0,0,0,0,0,40,-40,0,0,0,0,0,40,-40,0,0,0,0}},
        {id=296,family=8,side=1,weight=68,phase=6,cadence=5,values={0,72,-72,0,0,36,-36,0,72,-72,0,0,36,-36,0,72,-72,0}},
        {id=297,family=1,side=-1,weight=92,phase=14,cadence=6,values={0,0,0,0,-28,-28,0,0,0,0,28,28,0,0,0,0,-28,-28}},
        {id=298,family=2,side=1,weight=76,phase=8,cadence=8,values={0,0,0,0,0,0,0,-60,0,0,0,0,0,0,0,60,0,0}},
        {id=299,family=3,side=-1,weight=92,phase=2,cadence=3,values={92,92,-92,0,0,0,92,92,-92,0,0,0,92,92,-92,0,0,0}},
        {id=300,family=4,side=1,weight=76,phase=14,cadence=5,values={0,0,48,0,-48,-48,0,48,0,0,48,0,-48,-48,0,48,0,0}},
        {id=301,family=5,side=-1,weight=92,phase=8,cadence=7,values={-80,0,0,0,0,0,80,-80,0,0,0,0,0,80,-80,0,0,0}},
        {id=302,family=6,side=1,weight=76,phase=2,cadence=2,values={-36,0,0,36,36,-36,0,0,36,36,-36,0,0,36,36,-36,0,0}},
        {id=303,family=7,side=-1,weight=92,phase=14,cadence=4,values={0,0,0,68,-68,0,0,0,0,0,68,-68,0,0,0,0,0,68}},
        {id=304,family=8,side=1,weight=76,phase=8,cadence=6,values={-24,0,0,12,-12,0,24,-24,0,0,12,-12,0,24,-24,0,0,12}},
        {id=305,family=1,side=-1,weight=68,phase=16,cadence=7,values={0,0,0,0,0,-56,-56,0,0,0,0,0,56,56,0,0,0,0}},
        {id=306,family=2,side=1,weight=84,phase=10,cadence=2,values={0,-88,0,88,0,-88,0,88,0,-88,0,88,0,-88,0,88,0,-88}},
        {id=307,family=3,side=-1,weight=68,phase=4,cadence=4,values={-44,0,0,0,44,44,-44,0,0,0,44,44,-44,0,0,0,44,44}},
        {id=308,family=4,side=1,weight=84,phase=16,cadence=6,values={76,0,-76,-76,0,76,0,0,76,0,-76,-76,0,76,0,0,76,0}},
        {id=309,family=5,side=-1,weight=68,phase=10,cadence=8,values={0,0,0,0,0,0,32,-32,0,0,0,0,0,0,32,-32,0,0}},
        {id=310,family=6,side=1,weight=84,phase=4,cadence=3,values={0,64,64,-64,0,0,64,64,-64,0,0,64,64,-64,0,0,64,64}},
        {id=311,family=7,side=-1,weight=68,phase=16,cadence=5,values={0,96,-96,0,0,0,0,0,96,-96,0,0,0,0,0,96,-96,0}},
        {id=312,family=8,side=1,weight=84,phase=10,cadence=7,values={0,26,-26,0,52,-52,0,0,26,-26,0,52,-52,0,0,26,-26,0}},
        {id=313,family=1,side=-1,weight=76,phase=0,cadence=8,values={84,84,0,0,0,0,0,0,-84,-84,0,0,0,0,0,0,84,84}},
        {id=314,family=2,side=1,weight=92,phase=12,cadence=3,values={0,0,40,0,0,-40,0,0,40,0,0,-40,0,0,40,0,0,-40}},
        {id=315,family=3,side=-1,weight=76,phase=6,cadence=5,values={0,0,72,72,-72,0,0,0,72,72,-72,0,0,0,72,72,-72,0}},
        {id=316,family=4,side=1,weight=92,phase=0,cadence=7,values={28,0,-28,-28,0,28,0,0,28,0,-28,-28,0,28,0,0,28,0}},
        {id=317,family=5,side=-1,weight=76,phase=12,cadence=2,values={60,-60,60,-60,60,-60,60,-60,60,-60,60,-60,60,-60,60,-60,60,-60}},
        {id=318,family=6,side=1,weight=92,phase=6,cadence=4,values={92,-92,0,0,92,92,-92,0,0,92,92,-92,0,0,92,92,-92,0}},
        {id=319,family=7,side=-1,weight=76,phase=0,cadence=6,values={0,0,0,48,-48,0,0,0,0,0,48,-48,0,0,0,0,0,48}},
        {id=320,family=8,side=1,weight=92,phase=12,cadence=8,values={-40,0,80,-80,0,0,40,-40,0,80,-80,0,0,40,-40,0,80,-80}},
        {id=321,family=1,side=-1,weight=84,phase=2,cadence=2,values={-36,-36,36,36,-36,-36,36,36,-36,-36,36,36,-36,-36,36,36,-36,-36}},
        {id=322,family=2,side=1,weight=68,phase=14,cadence=4,values={0,-68,0,0,0,68,0,0,0,-68,0,0,0,68,0,0,0,-68}},
        {id=323,family=3,side=-1,weight=84,phase=8,cadence=6,values={24,24,-24,0,0,0,24,24,-24,0,0,0,24,24,-24,0,0,0}},
        {id=324,family=4,side=1,weight=68,phase=2,cadence=8,values={-56,-56,0,56,0,0,56,0,-56,-56,0,56,0,0,56,0,-56,-56}},
        {id=325,family=5,side=-1,weight=84,phase=14,cadence=3,values={0,88,-88,0,88,-88,0,88,-88,0,88,-88,0,88,-88,0,88,-88}},
        {id=326,family=6,side=1,weight=68,phase=8,cadence=5,values={0,0,44,44,-44,0,0,44,44,-44,0,0,44,44,-44,0,0,44}},
        {id=327,family=7,side=-1,weight=84,phase=2,cadence=7,values={0,76,-76,0,0,0,0,0,76,-76,0,0,0,0,0,76,-76,0}},
        {id=328,family=8,side=1,weight=68,phase=14,cadence=2,values={32,-32,0,0,16,-16,0,32,-32,0,0,16,-16,0,32,-32,0,0}},
        {id=329,family=1,side=-1,weight=92,phase=4,cadence=3,values={-64,0,64,64,0,-64,-64,0,64,64,0,-64,-64,0,64,64,0,-64}},
        {id=330,family=2,side=1,weight=76,phase=16,cadence=5,values={0,0,0,-96,0,0,0,0,96,0,0,0,0,-96,0,0,0,0}},
        {id=331,family=3,side=-1,weight=92,phase=10,cadence=7,values={-52,0,0,0,52,52,-52,0,0,0,52,52,-52,0,0,0,52,52}},
        {id=332,family=4,side=1,weight=76,phase=4,cadence=2,values={0,84,0,0,84,0,-84,-84,0,84,0,0,84,0,-84,-84,0,84}},
        {id=333,family=5,side=-1,weight=92,phase=16,cadence=4,values={40,-40,0,0,40,-40,0,0,40,-40,0,0,40,-40,0,0,40,-40}},
        {id=334,family=6,side=1,weight=76,phase=10,cadence=6,values={72,72,-72,0,0,72,72,-72,0,0,72,72,-72,0,0,72,72,-72}},
        {id=335,family=7,side=-1,weight=92,phase=4,cadence=8,values={-28,0,0,0,0,0,28,-28,0,0,0,0,0,28,-28,0,0,0}},
        {id=336,family=8,side=1,weight=76,phase=16,cadence=3,values={0,0,30,-30,0,60,-60,0,0,30,-30,0,60,-60,0,0,30,-30}},
        {id=337,family=1,side=-1,weight=68,phase=6,cadence=4,values={0,0,92,92,0,0,-92,-92,0,0,92,92,0,0,-92,-92,0,0}},
        {id=338,family=2,side=1,weight=84,phase=0,cadence=6,values={0,0,0,0,0,48,0,0,0,0,0,-48,0,0,0,0,0,48}},
        {id=339,family=3,side=-1,weight=68,phase=12,cadence=8,values={0,0,80,80,-80,0,0,0,80,80,-80,0,0,0,80,80,-80,0}},
        {id=340,family=4,side=1,weight=84,phase=6,cadence=3,values={0,0,36,0,-36,-36,0,36,0,0,36,0,-36,-36,0,36,0,0}},
        {id=341,family=5,side=-1,weight=68,phase=0,cadence=5,values={68,-68,0,0,0,68,-68,0,0,0,68,-68,0,0,0,68,-68,0}},
        {id=342,family=6,side=1,weight=84,phase=12,cadence=7,values={-24,0,0,24,24,-24,0,0,24,24,-24,0,0,24,24,-24,0,0}},
        {id=343,family=7,side=-1,weight=68,phase=6,cadence=2,values={0,0,0,0,56,-56,0,0,0,0,0,56,-56,0,0,0,0,0}},
        {id=344,family=8,side=1,weight=84,phase=0,cadence=4,values={88,-88,0,0,44,-44,0,88,-88,0,0,44,-44,0,88,-88,0,0}},
        {id=345,family=1,side=-1,weight=76,phase=8,cadence=5,values={0,0,44,44,0,0,0,-44,-44,0,0,0,44,44,0,0,0,-44}},
        {id=346,family=2,side=1,weight=92,phase=2,cadence=7,values={0,0,0,0,76,0,0,0,0,0,0,-76,0,0,0,0,0,0}},
        {id=347,family=3,side=-1,weight=76,phase=14,cadence=2,values={32,32,-32,0,0,0,32,32,-32,0,0,0,32,32,-32,0,0,0}},
        {id=348,family=4,side=1,weight=92,phase=8,cadence=4,values={64,0,-64,-64,0,64,0,0,64,0,-64,-64,0,64,0,0,64,0}},
        {id=349,family=5,side=-1,weight=76,phase=2,cadence=6,values={0,0,0,0,96,-96,0,0,0,0,96,-96,0,0,0,0,96,-96}},
        {id=350,family=6,side=1,weight=92,phase=14,cadence=8,values={0,52,52,-52,0,0,52,52,-52,0,0,52,52,-52,0,0,52,52}},
        {id=351,family=7,side=-1,weight=76,phase=8,cadence=3,values={0,0,84,-84,0,0,0,0,0,84,-84,0,0,0,0,0,84,-84}},
        {id=352,family=8,side=1,weight=92,phase=2,cadence=5,values={0,0,20,-20,0,40,-40,0,0,20,-20,0,40,-40,0,0,20,-20}},
        {id=353,family=1,side=-1,weight=84,phase=10,cadence=6,values={0,0,72,72,0,0,0,0,-72,-72,0,0,0,0,72,72,0,0}},
        {id=354,family=2,side=1,weight=68,phase=4,cadence=8,values={0,0,0,28,0,0,0,0,0,0,0,-28,0,0,0,0,0,0}},
        {id=355,family=3,side=-1,weight=84,phase=16,cadence=3,values={-60,0,0,0,60,60,-60,0,0,0,60,60,-60,0,0,0,60,60}},
        {id=356,family=4,side=1,weight=68,phase=10,cadence=5,values={-92,-92,0,92,0,0,92,0,-92,-92,0,92,0,0,92,0,-92,-92}},
        {id=357,family=5,side=-1,weight=84,phase=4,cadence=7,values={0,0,0,48,-48,0,0,0,0,0,48,-48,0,0,0,0,0,48}},
        {id=358,family=6,side=1,weight=68,phase=16,cadence=2,values={80,-80,0,0,80,80,-80,0,0,80,80,-80,0,0,80,80,-80,0}},
        {id=359,family=7,side=-1,weight=84,phase=10,cadence=4,values={36,-36,0,0,0,0,0,36,-36,0,0,0,0,0,36,-36,0,0}},
        {id=360,family=8,side=1,weight=68,phase=4,cadence=6,values={34,-34,0,68,-68,0,0,34,-34,0,68,-68,0,0,34,-34,0,68}},
        {id=361,family=1,side=-1,weight=92,phase=12,cadence=7,values={0,0,24,24,0,0,0,0,0,-24,-24,0,0,0,0,0,24,24}},
        {id=362,family=2,side=1,weight=76,phase=6,cadence=2,values={0,-56,0,56,0,-56,0,56,0,-56,0,56,0,-56,0,56,0,-56}},
        {id=363,family=3,side=-1,weight=92,phase=0,cadence=4,values={0,0,88,88,-88,0,0,0,88,88,-88,0,0,0,88,88,-88,0}},
        {id=364,family=4,side=1,weight=76,phase=12,cadence=6,values={0,44,0,0,44,0,-44,-44,0,44,0,0,44,0,-44,-44,0,44}},
        {id=365,family=5,side=-1,weight=92,phase=6,cadence=8,values={0,0,76,-76,0,0,0,0,0,0,76,-76,0,0,0,0,0,0}},
        {id=366,family=6,side=1,weight=76,phase=0,cadence=3,values={32,32,-32,0,0,32,32,-32,0,0,32,32,-32,0,0,32,32,-32}},
        {id=367,family=7,side=-1,weight=92,phase=12,cadence=5,values={0,0,0,0,0,64,-64,0,0,0,0,0,64,-64,0,0,0,0}},
        {id=368,family=8,side=1,weight=76,phase=6,cadence=7,values={0,96,-96,0,0,48,-48,0,96,-96,0,0,48,-48,0,96,-96,0}},
        {id=369,family=1,side=-1,weight=68,phase=14,cadence=8,values={0,0,52,52,0,0,0,0,0,0,-52,-52,0,0,0,0,0,0}},
        {id=370,family=2,side=1,weight=84,phase=8,cadence=3,values={84,0,0,-84,0,0,84,0,0,-84,0,0,84,0,0,-84,0,0}},
        {id=371,family=3,side=-1,weight=68,phase=2,cadence=5,values={40,40,-40,0,0,0,40,40,-40,0,0,0,40,40,-40,0,0,0}},
        {id=372,family=4,side=1,weight=84,phase=14,cadence=7,values={0,0,72,0,-72,-72,0,72,0,0,72,0,-72,-72,0,72,0,0}},
        {id=373,family=5,side=-1,weight=68,phase=8,cadence=2,values={28,-28,28,-28,28,-28,28,-28,28,-28,28,-28,28,-28,28,-28,28,-28}},
        {id=374,family=6,side=1,weight=84,phase=2,cadence=4,values={-60,0,0,60,60,-60,0,0,60,60,-60,0,0,60,60,-60,0,0}},
        {id=375,family=7,side=-1,weight=68,phase=14,cadence=6,values={0,0,0,92,-92,0,0,0,0,0,92,-92,0,0,0,0,0,92}},
        {id=376,family=8,side=1,weight=84,phase=8,cadence=8,values={-48,0,0,24,-24,0,48,-48,0,0,24,-24,0,48,-48,0,0,24}},
        {id=377,family=1,side=-1,weight=76,phase=16,cadence=2,values={80,80,-80,-80,80,80,-80,-80,80,80,-80,-80,80,80,-80,-80,80,80}},
        {id=378,family=2,side=1,weight=92,phase=10,cadence=4,values={0,36,0,0,0,-36,0,0,0,36,0,0,0,-36,0,0,0,36}},
        {id=379,family=3,side=-1,weight=76,phase=4,cadence=6,values={-68,0,0,0,68,68,-68,0,0,0,68,68,-68,0,0,0,68,68}},
        {id=380,family=4,side=1,weight=92,phase=16,cadence=8,values={24,0,-24,-24,0,24,0,0,24,0,-24,-24,0,24,0,0,24,0}},
        {id=381,family=5,side=-1,weight=76,phase=10,cadence=3,values={-56,0,56,-56,0,56,-56,0,56,-56,0,56,-56,0,56,-56,0,56}},
        {id=382,family=6,side=1,weight=92,phase=4,cadence=5,values={0,88,88,-88,0,0,88,88,-88,0,0,88,88,-88,0,0,88,88}},
        {id=383,family=7,side=-1,weight=76,phase=16,cadence=7,values={0,44,-44,0,0,0,0,0,44,-44,0,0,0,0,0,44,-44,0}},
        {id=384,family=8,side=1,weight=92,phase=10,cadence=2,values={0,38,-38,0,76,-76,0,0,38,-38,0,76,-76,0,0,38,-38,0}},
        {id=385,family=1,side=-1,weight=84,phase=0,cadence=3,values={32,32,0,-32,-32,0,32,32,0,-32,-32,0,32,32,0,-32,-32,0}},
        {id=386,family=2,side=1,weight=68,phase=12,cadence=5,values={0,0,64,0,0,0,0,-64,0,0,0,0,64,0,0,0,0,-64}},
        {id=387,family=3,side=-1,weight=84,phase=6,cadence=7,values={0,0,96,96,-96,0,0,0,96,96,-96,0,0,0,96,96,-96,0}},
        {id=388,family=4,side=1,weight=68,phase=0,cadence=2,values={52,0,-52,-52,0,52,0,0,52,0,-52,-52,0,52,0,0,52,0}},
        {id=389,family=5,side=-1,weight=84,phase=12,cadence=4,values={84,-84,0,0,84,-84,0,0,84,-84,0,0,84,-84,0,0,84,-84}},
        {id=390,family=6,side=1,weight=68,phase=6,cadence=6,values={40,-40,0,0,40,40,-40,0,0,40,40,-40,0,0,40,40,-40,0}},
        {id=391,family=7,side=-1,weight=84,phase=0,cadence=8,values={0,0,0,72,-72,0,0,0,0,0,72,-72,0,0,0,0,0,72}},
        {id=392,family=8,side=1,weight=68,phase=12,cadence=3,values={-14,0,28,-28,0,0,14,-14,0,28,-28,0,0,14,-14,0,28,-28}},
        {id=393,family=1,side=-1,weight=92,phase=2,cadence=4,values={0,0,-60,-60,0,0,60,60,0,0,-60,-60,0,0,60,60,0,0}},
        {id=394,family=2,side=1,weight=76,phase=14,cadence=6,values={0,0,0,92,0,0,0,0,0,-92,0,0,0,0,0,92,0,0}},
        {id=395,family=3,side=-1,weight=92,phase=8,cadence=8,values={48,48,-48,0,0,0,48,48,-48,0,0,0,48,48,-48,0,0,0}},
        {id=396,family=4,side=1,weight=76,phase=2,cadence=3,values={-80,-80,0,80,0,0,80,0,-80,-80,0,80,0,0,80,0,-80,-80}},
        {id=397,family=5,side=-1,weight=92,phase=14,cadence=5,values={0,36,-36,0,0,0,36,-36,0,0,0,36,-36,0,0,0,36,-36}},
        {id=398,family=6,side=1,weight=76,phase=8,cadence=7,values={0,0,68,68,-68,0,0,68,68,-68,0,0,68,68,-68,0,0,68}},
        {id=399,family=7,side=-1,weight=92,phase=2,cadence=2,values={0,24,-24,0,0,0,0,0,24,-24,0,0,0,0,0,24,-24,0}},
        {id=400,family=8,side=1,weight=76,phase=14,cadence=4,values={56,-56,0,0,28,-28,0,56,-56,0,0,28,-28,0,56,-56,0,0}},
        {id=401,family=1,side=-1,weight=68,phase=4,cadence=5,values={0,-88,-88,0,0,0,88,88,0,0,0,-88,-88,0,0,0,88,88}},
        {id=402,family=2,side=1,weight=84,phase=16,cadence=7,values={0,0,0,0,44,0,0,0,0,0,0,-44,0,0,0,0,0,0}},
        {id=403,family=3,side=-1,weight=68,phase=10,cadence=2,values={-76,0,0,0,76,76,-76,0,0,0,76,76,-76,0,0,0,76,76}},
        {id=404,family=4,side=1,weight=84,phase=4,cadence=4,values={0,32,0,0,32,0,-32,-32,0,32,0,0,32,0,-32,-32,0,32}},
        {id=405,family=5,side=-1,weight=68,phase=16,cadence=6,values={0,0,64,-64,0,0,0,0,64,-64,0,0,0,0,64,-64,0,0}},
        {id=406,family=6,side=1,weight=84,phase=10,cadence=8,values={96,96,-96,0,0,96,96,-96,0,0,96,96,-96,0,0,96,96,-96}},
        {id=407,family=7,side=-1,weight=68,phase=4,cadence=3,values={-52,0,0,0,0,0,52,-52,0,0,0,0,0,52,-52,0,0,0}},
        {id=408,family=8,side=1,weight=84,phase=16,cadence=5,values={0,0,42,-42,0,84,-84,0,0,42,-42,0,84,-84,0,0,42,-42}},
        {id=409,family=1,side=-1,weight=76,phase=6,cadence=6,values={-40,-40,0,0,0,0,40,40,0,0,0,0,-40,-40,0,0,0,0}},
        {id=410,family=2,side=1,weight=92,phase=0,cadence=8,values={0,0,0,0,0,0,0,72,0,0,0,0,0,0,0,-72,0,0}},
        {id=411,family=3,side=-1,weight=76,phase=12,cadence=3,values={0,0,28,28,-28,0,0,0,28,28,-28,0,0,0,28,28,-28,0}},
        {id=412,family=4,side=1,weight=92,phase=6,cadence=5,values={0,0,60,0,-60,-60,0,60,0,0,60,0,-60,-60,0,60,0,0}},
        {id=413,family=5,side=-1,weight=76,phase=0,cadence=7,values={92,-92,0,0,0,0,0,92,-92,0,0,0,0,0,92,-92,0,0}},
        {id=414,family=6,side=1,weight=92,phase=12,cadence=2,values={-48,0,0,48,48,-48,0,0,48,48,-48,0,0,48,48,-48,0,0}},
        {id=415,family=7,side=-1,weight=76,phase=6,cadence=4,values={0,0,0,0,80,-80,0,0,0,0,0,80,-80,0,0,0,0,0}},
        {id=416,family=8,side=1,weight=92,phase=0,cadence=6,values={36,-36,0,0,18,-18,0,36,-36,0,0,18,-18,0,36,-36,0,0}},
        {id=417,family=1,side=-1,weight=84,phase=8,cadence=7,values={-68,0,0,0,0,0,68,68,0,0,0,0,0,-68,-68,0,0,0}},
        {id=418,family=2,side=1,weight=68,phase=2,cadence=2,values={0,-24,0,24,0,-24,0,24,0,-24,0,24,0,-24,0,24,0,-24}},
        {id=419,family=3,side=-1,weight=84,phase=14,cadence=4,values={56,56,-56,0,0,0,56,56,-56,0,0,0,56,56,-56,0,0,0}},
        {id=420,family=4,side=1,weight=68,phase=8,cadence=6,values={88,0,-88,-88,0,88,0,0,88,0,-88,-88,0,88,0,0,88,0}},
        {id=421,family=5,side=-1,weight=84,phase=2,cadence=8,values={0,0,0,0,0,0,44,-44,0,0,0,0,0,0,44,-44,0,0}},
        {id=422,family=6,side=1,weight=68,phase=14,cadence=3,values={0,76,76,-76,0,0,76,76,-76,0,0,76,76,-76,0,0,76,76}},
        {id=423,family=7,side=-1,weight=84,phase=8,cadence=5,values={0,0,32,-32,0,0,0,0,0,32,-32,0,0,0,0,0,32,-32}},
        {id=424,family=8,side=1,weight=68,phase=2,cadence=7,values={0,0,32,-32,0,64,-64,0,0,32,-32,0,64,-64,0,0,32,-32}},
        {id=425,family=1,side=-1,weight=92,phase=10,cadence=8,values={0,0,0,0,0,0,96,96,0,0,0,0,0,0,-96,-96,0,0}},
        {id=426,family=2,side=1,weight=76,phase=4,cadence=3,values={0,-52,0,0,52,0,0,-52,0,0,52,0,0,-52,0,0,52,0}},
        {id=427,family=3,side=-1,weight=92,phase=16,cadence=5,values={-84,0,0,0,84,84,-84,0,0,0,84,84,-84,0,0,0,84,84}},
        {id=428,family=4,side=1,weight=76,phase=10,cadence=7,values={-40,-40,0,40,0,0,40,0,-40,-40,0,40,0,0,40,0,-40,-40}},
        {id=429,family=5,side=-1,weight=92,phase=4,cadence=2,values={72,-72,72,-72,72,-72,72,-72,72,-72,72,-72,72,-72,72,-72,72,-72}},
        {id=430,family=6,side=1,weight=76,phase=16,cadence=4,values={28,-28,0,0,28,28,-28,0,0,28,28,-28,0,0,28,28,-28,0}},
        {id=431,family=7,side=-1,weight=92,phase=10,cadence=6,values={60,-60,0,0,0,0,0,60,-60,0,0,0,0,0,60,-60,0,0}},
        {id=432,family=8,side=1,weight=76,phase=4,cadence=8,values={46,-46,0,92,-92,0,0,46,-46,0,92,-92,0,0,46,-46,0,92}},
        {id=433,family=1,side=-1,weight=68,phase=12,cadence=2,values={48,48,-48,-48,48,48,-48,-48,48,48,-48,-48,48,48,-48,-48,48,48}},
        {id=434,family=2,side=1,weight=84,phase=6,cadence=4,values={0,-80,0,0,0,80,0,0,0,-80,0,0,0,80,0,0,0,-80}},
        {id=435,family=3,side=-1,weight=68,phase=0,cadence=6,values={0,0,36,36,-36,0,0,0,36,36,-36,0,0,0,36,36,-36,0}},
        {id=436,family=4,side=1,weight=84,phase=12,cadence=8,values={0,68,0,0,68,0,-68,-68,0,68,0,0,68,0,-68,-68,0,68}},
        {id=437,family=5,side=-1,weight=68,phase=6,cadence=3,values={24,-24,0,24,-24,0,24,-24,0,24,-24,0,24,-24,0,24,-24,0}},
        {id=438,family=6,side=1,weight=84,phase=0,cadence=5,values={56,56,-56,0,0,56,56,-56,0,0,56,56,-56,0,0,56,56,-56}},
        {id=439,family=7,side=-1,weight=68,phase=12,cadence=7,values={0,0,0,0,0,88,-88,0,0,0,0,0,88,-88,0,0,0,0}},
        {id=440,family=8,side=1,weight=84,phase=6,cadence=2,values={0,44,-44,0,0,22,-22,0,44,-44,0,0,22,-22,0,44,-44,0}},
        {id=441,family=1,side=-1,weight=76,phase=14,cadence=3,values={0,-76,-76,0,76,76,0,-76,-76,0,76,76,0,-76,-76,0,76,76}},
        {id=442,family=2,side=1,weight=92,phase=8,cadence=5,values={0,-32,0,0,0,0,32,0,0,0,0,-32,0,0,0,0,32,0}},
        {id=443,family=3,side=-1,weight=76,phase=2,cadence=7,values={64,64,-64,0,0,0,64,64,-64,0,0,0,64,64,-64,0,0,0}},
        {id=444,family=4,side=1,weight=92,phase=14,cadence=2,values={0,0,96,0,-96,-96,0,96,0,0,96,0,-96,-96,0,96,0,0}},
        {id=445,family=5,side=-1,weight=76,phase=8,cadence=4,values={52,-52,0,0,52,-52,0,0,52,-52,0,0,52,-52,0,0,52,-52}},
        {id=446,family=6,side=1,weight=92,phase=2,cadence=6,values={-84,0,0,84,84,-84,0,0,84,84,-84,0,0,84,84,-84,0,0}},
        {id=447,family=7,side=-1,weight=76,phase=14,cadence=8,values={0,0,0,40,-40,0,0,0,0,0,40,-40,0,0,0,0,0,40}},
        {id=448,family=8,side=1,weight=92,phase=8,cadence=3,values={-72,0,0,36,-36,0,72,-72,0,0,36,-36,0,72,-72,0,0,36}},
        {id=449,family=1,side=-1,weight=84,phase=16,cadence=4,values={28,28,0,0,-28,-28,0,0,28,28,0,0,-28,-28,0,0,28,28}},
        {id=450,family=2,side=1,weight=68,phase=10,cadence=6,values={0,-60,0,0,0,0,0,60,0,0,0,0,0,-60,0,0,0,0}},
        {id=451,family=3,side=-1,weight=84,phase=4,cadence=8,values={-92,0,0,0,92,92,-92,0,0,0,92,92,-92,0,0,0,92,92}},
        {id=452,family=4,side=1,weight=68,phase=16,cadence=3,values={48,0,-48,-48,0,48,0,0,48,0,-48,-48,0,48,0,0,48,0}},
        {id=453,family=5,side=-1,weight=84,phase=10,cadence=5,values={80,-80,0,0,0,80,-80,0,0,0,80,-80,0,0,0,80,-80,0}},
        {id=454,family=6,side=1,weight=68,phase=4,cadence=7,values={0,36,36,-36,0,0,36,36,-36,0,0,36,36,-36,0,0,36,36}},
        {id=455,family=7,side=-1,weight=84,phase=16,cadence=2,values={0,68,-68,0,0,0,0,0,68,-68,0,0,0,0,0,68,-68,0}},
        {id=456,family=8,side=1,weight=68,phase=10,cadence=4,values={0,12,-12,0,24,-24,0,0,12,-12,0,24,-24,0,0,12,-12,0}},
        {id=457,family=1,side=-1,weight=92,phase=0,cadence=5,values={56,56,0,0,0,-56,-56,0,0,0,56,56,0,0,0,-56,-56,0}},
        {id=458,family=2,side=1,weight=76,phase=12,cadence=7,values={0,-88,0,0,0,0,0,0,88,0,0,0,0,0,0,-88,0,0}},
        {id=459,family=3,side=-1,weight=92,phase=6,cadence=2,values={0,0,44,44,-44,0,0,0,44,44,-44,0,0,0,44,44,-44,0}},
        {id=460,family=4,side=1,weight=76,phase=0,cadence=4,values={76,0,-76,-76,0,76,0,0,76,0,-76,-76,0,76,0,0,76,0}},
        {id=461,family=5,side=-1,weight=92,phase=12,cadence=6,values={32,-32,0,0,0,0,32,-32,0,0,0,0,32,-32,0,0,0,0}},
        {id=462,family=6,side=1,weight=76,phase=6,cadence=8,values={64,-64,0,0,64,64,-64,0,0,64,64,-64,0,0,64,64,-64,0}},
        {id=463,family=7,side=-1,weight=92,phase=0,cadence=3,values={0,0,0,96,-96,0,0,0,0,0,96,-96,0,0,0,0,0,96}},
        {id=464,family=8,side=1,weight=76,phase=12,cadence=5,values={-26,0,52,-52,0,0,26,-26,0,52,-52,0,0,26,-26,0,52,-52}},
        {id=465,family=1,side=-1,weight=68,phase=2,cadence=6,values={0,0,0,0,-84,-84,0,0,0,0,84,84,0,0,0,0,-84,-84}},
        {id=466,family=2,side=1,weight=84,phase=14,cadence=8,values={0,-40,0,0,0,0,0,0,0,40,0,0,0,0,0,0,0,-40}},
        {id=467,family=3,side=-1,weight=68,phase=8,cadence=3,values={72,72,-72,0,0,0,72,72,-72,0,0,0,72,72,-72,0,0,0}},
        {id=468,family=4,side=1,weight=84,phase=2,cadence=5,values={-28,-28,0,28,0,0,28,0,-28,-28,0,28,0,0,28,0,-28,-28}},
        {id=469,family=5,side=-1,weight=68,phase=14,cadence=7,values={60,-60,0,0,0,0,0,60,-60,0,0,0,0,0,60,-60,0,0}},
        {id=470,family=6,side=1,weight=84,phase=8,cadence=2,values={0,0,92,92,-92,0,0,92,92,-92,0,0,92,92,-92,0,0,92}},
        {id=471,family=7,side=-1,weight=68,phase=2,cadence=4,values={0,48,-48,0,0,0,0,0,48,-48,0,0,0,0,0,48,-48,0}},
        {id=472,family=8,side=1,weight=84,phase=14,cadence=6,values={80,-80,0,0,40,-40,0,80,-80,0,0,40,-40,0,80,-80,0,0}},
        {id=473,family=1,side=-1,weight=76,phase=4,cadence=7,values={0,0,0,-36,-36,0,0,0,0,0,36,36,0,0,0,0,0,-36}},
        {id=474,family=2,side=1,weight=92,phase=16,cadence=2,values={0,68,0,-68,0,68,0,-68,0,68,0,-68,0,68,0,-68,0,68}},
        {id=475,family=3,side=-1,weight=76,phase=10,cadence=4,values={-24,0,0,0,24,24,-24,0,0,0,24,24,-24,0,0,0,24,24}},
        {id=476,family=4,side=1,weight=92,phase=4,cadence=6,values={0,56,0,0,56,0,-56,-56,0,56,0,0,56,0,-56,-56,0,56}},
        {id=477,family=5,side=-1,weight=76,phase=16,cadence=8,values={88,-88,0,0,0,0,0,0,88,-88,0,0,0,0,0,0,88,-88}},
        {id=478,family=6,side=1,weight=92,phase=10,cadence=3,values={44,44,-44,0,0,44,44,-44,0,0,44,44,-44,0,0,44,44,-44}},
        {id=479,family=7,side=-1,weight=76,phase=4,cadence=5,values={-76,0,0,0,0,0,76,-76,0,0,0,0,0,76,-76,0,0,0}},
        {id=480,family=8,side=1,weight=92,phase=16,cadence=7,values={0,0,16,-16,0,32,-32,0,0,16,-16,0,32,-32,0,0,16,-16}},
        {id=481,family=1,side=-1,weight=84,phase=6,cadence=8,values={0,0,-64,-64,0,0,0,0,0,0,64,64,0,0,0,0,0,0}},
        {id=482,family=2,side=1,weight=68,phase=0,cadence=3,values={0,0,96,0,0,-96,0,0,96,0,0,-96,0,0,96,0,0,-96}},
        {id=483,family=3,side=-1,weight=84,phase=12,cadence=5,values={0,0,52,52,-52,0,0,0,52,52,-52,0,0,0,52,52,-52,0}},
        {id=484,family=4,side=1,weight=68,phase=6,cadence=7,values={0,0,84,0,-84,-84,0,84,0,0,84,0,-84,-84,0,84,0,0}},
        {id=485,family=5,side=-1,weight=84,phase=0,cadence=2,values={40,-40,40,-40,40,-40,40,-40,40,-40,40,-40,40,-40,40,-40,40,-40}},
        {id=486,family=6,side=1,weight=68,phase=12,cadence=4,values={-72,0,0,72,72,-72,0,0,72,72,-72,0,0,72,72,-72,0,0}},
        {id=487,family=7,side=-1,weight=84,phase=6,cadence=6,values={0,0,0,0,28,-28,0,0,0,0,0,28,-28,0,0,0,0,0}},
        {id=488,family=8,side=1,weight=68,phase=0,cadence=8,values={60,-60,0,0,30,-30,0,60,-60,0,0,30,-30,0,60,-60,0,0}},
        {id=489,family=1,side=-1,weight=92,phase=8,cadence=2,values={92,92,-92,-92,92,92,-92,-92,92,92,-92,-92,92,92,-92,-92,92,92}},
        {id=490,family=2,side=1,weight=76,phase=2,cadence=4,values={0,48,0,0,0,-48,0,0,0,48,0,0,0,-48,0,0,0,48}},
        {id=491,family=3,side=-1,weight=92,phase=14,cadence=6,values={80,80,-80,0,0,0,80,80,-80,0,0,0,80,80,-80,0,0,0}},
        {id=492,family=4,side=1,weight=76,phase=8,cadence=8,values={36,0,-36,-36,0,36,0,0,36,0,-36,-36,0,36,0,0,36,0}},
        {id=493,family=5,side=-1,weight=92,phase=2,cadence=3,values={0,68,-68,0,68,-68,0,68,-68,0,68,-68,0,68,-68,0,68,-68}},
        {id=494,family=6,side=1,weight=76,phase=14,cadence=5,values={0,24,24,-24,0,0,24,24,-24,0,0,24,24,-24,0,0,24,24}},
        {id=495,family=7,side=-1,weight=92,phase=8,cadence=7,values={0,0,56,-56,0,0,0,0,0,56,-56,0,0,0,0,0,56,-56}},
        {id=496,family=8,side=1,weight=76,phase=2,cadence=2,values={0,0,44,-44,0,88,-88,0,0,44,-44,0,88,-88,0,0,44,-44}},
        {id=497,family=1,side=-1,weight=68,phase=10,cadence=3,values={-44,0,44,44,0,-44,-44,0,44,44,0,-44,-44,0,44,44,0,-44}},
        {id=498,family=2,side=1,weight=84,phase=4,cadence=5,values={76,0,0,0,0,-76,0,0,0,0,76,0,0,0,0,-76,0,0}},
        {id=499,family=3,side=-1,weight=68,phase=16,cadence=7,values={-32,0,0,0,32,32,-32,0,0,0,32,32,-32,0,0,0,32,32}},
        {id=500,family=4,side=1,weight=84,phase=10,cadence=2,values={-64,-64,0,64,0,0,64,0,-64,-64,0,64,0,0,64,0,-64,-64}},
        {id=501,family=5,side=-1,weight=68,phase=4,cadence=4,values={96,-96,0,0,96,-96,0,0,96,-96,0,0,96,-96,0,0,96,-96}},
        {id=502,family=6,side=1,weight=84,phase=16,cadence=6,values={52,-52,0,0,52,52,-52,0,0,52,52,-52,0,0,52,52,-52,0}},
        {id=503,family=7,side=-1,weight=68,phase=10,cadence=8,values={84,-84,0,0,0,0,0,84,-84,0,0,0,0,0,84,-84,0,0}},
        {id=504,family=8,side=1,weight=84,phase=4,cadence=3,values={20,-20,0,40,-40,0,0,20,-20,0,40,-40,0,0,20,-20,0,40}},
        {id=505,family=1,side=-1,weight=76,phase=12,cadence=4,values={-72,-72,0,0,72,72,0,0,-72,-72,0,0,72,72,0,0,-72,-72}},
        {id=506,family=2,side=1,weight=92,phase=6,cadence=6,values={0,0,0,0,0,-28,0,0,0,0,0,28,0,0,0,0,0,-28}},
        {id=507,family=3,side=-1,weight=76,phase=0,cadence=8,values={0,0,60,60,-60,0,0,0,60,60,-60,0,0,0,60,60,-60,0}},
        {id=508,family=4,side=1,weight=92,phase=12,cadence=3,values={0,92,0,0,92,0,-92,-92,0,92,0,0,92,0,-92,-92,0,92}},
        {id=509,family=5,side=-1,weight=76,phase=6,cadence=5,values={-48,0,0,0,48,-48,0,0,0,48,-48,0,0,0,48,-48,0,0}},
        {id=510,family=6,side=1,weight=92,phase=0,cadence=7,values={80,80,-80,0,0,80,80,-80,0,0,80,80,-80,0,0,80,80,-80}},
        {id=511,family=7,side=-1,weight=76,phase=12,cadence=2,values={0,0,0,0,0,36,-36,0,0,0,0,0,36,-36,0,0,0,0}},
        {id=512,family=8,side=1,weight=92,phase=6,cadence=4,values={0,68,-68,0,0,34,-34,0,68,-68,0,0,34,-34,0,68,-68,0}},
        {id=513,family=1,side=-1,weight=84,phase=14,cadence=5,values={0,-24,-24,0,0,0,24,24,0,0,0,-24,-24,0,0,0,24,24}},
        {id=514,family=2,side=1,weight=68,phase=8,cadence=7,values={0,0,0,0,0,-56,0,0,0,0,0,0,56,0,0,0,0,0}},
        {id=515,family=3,side=-1,weight=84,phase=2,cadence=2,values={88,88,-88,0,0,0,88,88,-88,0,0,0,88,88,-88,0,0,0}},
        {id=516,family=4,side=1,weight=68,phase=14,cadence=4,values={0,0,44,0,-44,-44,0,44,0,0,44,0,-44,-44,0,44,0,0}},
        {id=517,family=5,side=-1,weight=84,phase=8,cadence=6,values={0,0,0,0,76,-76,0,0,0,0,76,-76,0,0,0,0,76,-76}},
        {id=518,family=6,side=1,weight=68,phase=2,cadence=8,values={-32,0,0,32,32,-32,0,0,32,32,-32,0,0,32,32,-32,0,0}},
        {id=519,family=7,side=-1,weight=84,phase=14,cadence=3,values={0,0,0,64,-64,0,0,0,0,0,64,-64,0,0,0,0,0,64}},
        {id=520,family=8,side=1,weight=68,phase=8,cadence=5,values={-96,0,0,48,-48,0,96,-96,0,0,48,-48,0,96,-96,0,0,48}},
        {id=521,family=1,side=-1,weight=92,phase=16,cadence=6,values={0,0,-52,-52,0,0,0,0,52,52,0,0,0,0,-52,-52,0,0}},
        {id=522,family=2,side=1,weight=76,phase=10,cadence=8,values={0,0,0,0,0,-84,0,0,0,0,0,0,0,84,0,0,0,0}},
        {id=523,family=3,side=-1,weight=92,phase=4,cadence=3,values={-40,0,0,0,40,40,-40,0,0,0,40,40,-40,0,0,0,40,40}},
        {id=524,family=4,side=1,weight=76,phase=16,cadence=5,values={72,0,-72,-72,0,72,0,0,72,0,-72,-72,0,72,0,0,72,0}},
        {id=525,family=5,side=-1,weight=92,phase=10,cadence=7,values={0,0,0,0,28,-28,0,0,0,0,0,28,-28,0,0,0,0,0}},
        {id=526,family=6,side=1,weight=76,phase=4,cadence=2,values={0,60,60,-60,0,0,60,60,-60,0,0,60,60,-60,0,0,60,60}},
        {id=527,family=7,side=-1,weight=92,phase=16,cadence=4,values={0,92,-92,0,0,0,0,0,92,-92,0,0,0,0,0,92,-92,0}},
        {id=528,family=8,side=1,weight=76,phase=10,cadence=6,values={0,24,-24,0,48,-48,0,0,24,-24,0,48,-48,0,0,24,-24,0}},
        {id=529,family=1,side=-1,weight=68,phase=0,cadence=7,values={80,80,0,0,0,0,0,-80,-80,0,0,0,0,0,80,80,0,0}},
        {id=530,family=2,side=1,weight=84,phase=12,cadence=2,values={0,36,0,-36,0,36,0,-36,0,36,0,-36,0,36,0,-36,0,36}},
        {id=531,family=3,side=-1,weight=68,phase=6,cadence=4,values={0,0,68,68,-68,0,0,0,68,68,-68,0,0,0,68,68,-68,0}},
        {id=532,family=4,side=1,weight=84,phase=0,cadence=6,values={24,0,-24,-24,0,24,0,0,24,0,-24,-24,0,24,0,0,24,0}},
        {id=533,family=5,side=-1,weight=68,phase=12,cadence=8,values={0,0,0,0,56,-56,0,0,0,0,0,0,56,-56,0,0,0,0}},
        {id=534,family=6,side=1,weight=84,phase=6,cadence=3,values={88,-88,0,0,88,88,-88,0,0,88,88,-88,0,0,88,88,-88,0}},
        {id=535,family=7,side=-1,weight=68,phase=0,cadence=5,values={0,0,0,44,-44,0,0,0,0,0,44,-44,0,0,0,0,0,44}},
        {id=536,family=8,side=1,weight=84,phase=12,cadence=7,values={-38,0,76,-76,0,0,38,-38,0,76,-76,0,0,38,-38,0,76,-76}},
        {id=537,family=1,side=-1,weight=76,phase=2,cadence=8,values={0,0,0,0,0,0,-32,-32,0,0,0,0,0,0,32,32,0,0}},
        {id=538,family=2,side=1,weight=92,phase=14,cadence=3,values={64,0,0,-64,0,0,64,0,0,-64,0,0,64,0,0,-64,0,0}},
        {id=539,family=3,side=-1,weight=76,phase=8,cadence=5,values={96,96,-96,0,0,0,96,96,-96,0,0,0,96,96,-96,0,0,0}},
        {id=540,family=4,side=1,weight=92,phase=2,cadence=7,values={-52,-52,0,52,0,0,52,0,-52,-52,0,52,0,0,52,0,-52,-52}},
        {id=541,family=5,side=-1,weight=76,phase=14,cadence=2,values={84,-84,84,-84,84,-84,84,-84,84,-84,84,-84,84,-84,84,-84,84,-84}},
        {id=542,family=6,side=1,weight=92,phase=8,cadence=4,values={0,0,40,40,-40,0,0,40,40,-40,0,0,40,40,-40,0,0,40}},
        {id=543,family=7,side=-1,weight=76,phase=2,cadence=6,values={0,72,-72,0,0,0,0,0,72,-72,0,0,0,0,0,72,-72,0}},
        {id=544,family=8,side=1,weight=92,phase=14,cadence=8,values={28,-28,0,0,14,-14,0,28,-28,0,0,14,-14,0,28,-28,0,0}},
        {id=545,family=1,side=-1,weight=84,phase=4,cadence=2,values={60,60,-60,-60,60,60,-60,-60,60,60,-60,-60,60,60,-60,-60,60,60}},
        {id=546,family=2,side=1,weight=68,phase=16,cadence=4,values={0,0,0,92,0,0,0,-92,0,0,0,92,0,0,0,-92,0,0}},
        {id=547,family=3,side=-1,weight=84,phase=10,cadence=6,values={-48,0,0,0,48,48,-48,0,0,0,48,48,-48,0,0,0,48,48}},
        {id=548,family=4,side=1,weight=68,phase=4,cadence=8,values={0,80,0,0,80,0,-80,-80,0,80,0,0,80,0,-80,-80,0,80}},
        {id=549,family=5,side=-1,weight=84,phase=16,cadence=3,values={-36,0,36,-36,0,36,-36,0,36,-36,0,36,-36,0,36,-36,0,36}},
        {id=550,family=6,side=1,weight=68,phase=10,cadence=5,values={68,68,-68,0,0,68,68,-68,0,0,68,68,-68,0,0,68,68,-68}},
        {id=551,family=7,side=-1,weight=84,phase=4,cadence=7,values={-24,0,0,0,0,0,24,-24,0,0,0,0,0,24,-24,0,0,0}},
        {id=552,family=8,side=1,weight=68,phase=16,cadence=2,values={0,0,28,-28,0,56,-56,0,0,28,-28,0,56,-56,0,0,28,-28}},
        {id=553,family=1,side=-1,weight=92,phase=6,cadence=3,values={88,88,0,-88,-88,0,88,88,0,-88,-88,0,88,88,0,-88,-88,0}},
        {id=554,family=2,side=1,weight=76,phase=0,cadence=5,values={0,0,0,0,44,0,0,0,0,-44,0,0,0,0,44,0,0,0}},
        {id=555,family=3,side=-1,weight=92,phase=12,cadence=7,values={0,0,76,76,-76,0,0,0,76,76,-76,0,0,0,76,76,-76,0}},
        {id=556,family=4,side=1,weight=76,phase=6,cadence=2,values={0,0,32,0,-32,-32,0,32,0,0,32,0,-32,-32,0,32,0,0}},
        {id=557,family=5,side=-1,weight=92,phase=0,cadence=4,values={64,-64,0,0,64,-64,0,0,64,-64,0,0,64,-64,0,0,64,-64}},
        {id=558,family=6,side=1,weight=76,phase=12,cadence=6,values={-96,0,0,96,96,-96,0,0,96,96,-96,0,0,96,96,-96,0,0}},
        {id=559,family=7,side=-1,weight=92,phase=6,cadence=8,values={0,0,0,0,52,-52,0,0,0,0,0,52,-52,0,0,0,0,0}},
        {id=560,family=8,side=1,weight=76,phase=0,cadence=3,values={84,-84,0,0,42,-42,0,84,-84,0,0,42,-42,0,84,-84,0,0}},
        {id=561,family=1,side=-1,weight=68,phase=8,cadence=4,values={40,40,0,0,-40,-40,0,0,40,40,0,0,-40,-40,0,0,40,40}},
        {id=562,family=2,side=1,weight=84,phase=2,cadence=6,values={0,0,0,72,0,0,0,0,0,-72,0,0,0,0,0,72,0,0}},
        {id=563,family=3,side=-1,weight=68,phase=14,cadence=8,values={28,28,-28,0,0,0,28,28,-28,0,0,0,28,28,-28,0,0,0}},
        {id=564,family=4,side=1,weight=84,phase=8,cadence=3,values={60,0,-60,-60,0,60,0,0,60,0,-60,-60,0,60,0,0,60,0}},
        {id=565,family=5,side=-1,weight=68,phase=2,cadence=5,values={0,0,0,92,-92,0,0,0,92,-92,0,0,0,92,-92,0,0,0}},
        {id=566,family=6,side=1,weight=84,phase=14,cadence=7,values={0,48,48,-48,0,0,48,48,-48,0,0,48,48,-48,0,0,48,48}},
        {id=567,family=7,side=-1,weight=68,phase=8,cadence=2,values={0,0,80,-80,0,0,0,0,0,80,-80,0,0,0,0,0,80,-80}},
        {id=568,family=8,side=1,weight=84,phase=2,cadence=4,values={0,0,18,-18,0,36,-36,0,0,18,-18,0,36,-36,0,0,18,-18}},
        {id=569,family=1,side=-1,weight=76,phase=10,cadence=5,values={68,68,0,0,0,-68,-68,0,0,0,68,68,0,0,0,-68,-68,0}},
        {id=570,family=2,side=1,weight=92,phase=4,cadence=7,values={0,0,24,0,0,0,0,0,0,-24,0,0,0,0,0,0,24,0}},
        {id=571,family=3,side=-1,weight=76,phase=16,cadence=2,values={-56,0,0,0,56,56,-56,0,0,0,56,56,-56,0,0,0,56,56}},
        {id=572,family=4,side=1,weight=92,phase=10,cadence=4,values={-88,-88,0,88,0,0,88,0,-88,-88,0,88,0,0,88,0,-88,-88}},
        {id=573,family=5,side=-1,weight=76,phase=4,cadence=6,values={0,0,44,-44,0,0,0,0,44,-44,0,0,0,0,44,-44,0,0}},
        {id=574,family=6,side=1,weight=92,phase=16,cadence=8,values={76,-76,0,0,76,76,-76,0,0,76,76,-76,0,0,76,76,-76,0}},
        {id=575,family=7,side=-1,weight=76,phase=10,cadence=3,values={32,-32,0,0,0,0,0,32,-32,0,0,0,0,0,32,-32,0,0}},
        {id=576,family=8,side=1,weight=92,phase=4,cadence=5,values={32,-32,0,64,-64,0,0,32,-32,0,64,-64,0,0,32,-32,0,64}},
        {id=577,family=1,side=-1,weight=84,phase=12,cadence=6,values={96,96,0,0,0,0,-96,-96,0,0,0,0,96,96,0,0,0,0}},
        {id=578,family=2,side=1,weight=68,phase=6,cadence=8,values={0,52,0,0,0,0,0,0,0,-52,0,0,0,0,0,0,0,52}},
        {id=579,family=3,side=-1,weight=84,phase=0,cadence=3,values={0,0,84,84,-84,0,0,0,84,84,-84,0,0,0,84,84,-84,0}},
        {id=580,family=4,side=1,weight=68,phase=12,cadence=5,values={0,40,0,0,40,0,-40,-40,0,40,0,0,40,0,-40,-40,0,40}},
        {id=581,family=5,side=-1,weight=84,phase=6,cadence=7,values={0,72,-72,0,0,0,0,0,72,-72,0,0,0,0,0,72,-72,0}},
        {id=582,family=6,side=1,weight=68,phase=0,cadence=2,values={28,28,-28,0,0,28,28,-28,0,0,28,28,-28,0,0,28,28,-28}},
        {id=583,family=7,side=-1,weight=84,phase=12,cadence=4,values={0,0,0,0,0,60,-60,0,0,0,0,0,60,-60,0,0,0,0}},
        {id=584,family=8,side=1,weight=68,phase=6,cadence=6,values={0,92,-92,0,0,46,-46,0,92,-92,0,0,46,-46,0,92,-92,0}},
        {id=585,family=1,side=-1,weight=92,phase=14,cadence=7,values={48,48,0,0,0,0,0,-48,-48,0,0,0,0,0,48,48,0,0}},
        {id=586,family=2,side=1,weight=76,phase=8,cadence=2,values={0,80,0,-80,0,80,0,-80,0,80,0,-80,0,80,0,-80,0,80}},
        {id=587,family=3,side=-1,weight=92,phase=2,cadence=4,values={36,36,-36,0,0,0,36,36,-36,0,0,0,36,36,-36,0,0,0}},
        {id=588,family=4,side=1,weight=76,phase=14,cadence=6,values={0,0,68,0,-68,-68,0,68,0,0,68,0,-68,-68,0,68,0,0}},
        {id=589,family=5,side=-1,weight=92,phase=8,cadence=8,values={24,-24,0,0,0,0,0,0,24,-24,0,0,0,0,0,0,24,-24}},
        {id=590,family=6,side=1,weight=76,phase=2,cadence=3,values={-56,0,0,56,56,-56,0,0,56,56,-56,0,0,56,56,-56,0,0}},
        {id=591,family=7,side=-1,weight=92,phase=14,cadence=5,values={0,0,0,88,-88,0,0,0,0,0,88,-88,0,0,0,0,0,88}},
        {id=592,family=8,side=1,weight=76,phase=8,cadence=7,values={-44,0,0,22,-22,0,44,-44,0,0,22,-22,0,44,-44,0,0,22}},
        {id=593,family=1,side=-1,weight=68,phase=16,cadence=8,values={76,76,0,0,0,0,0,0,-76,-76,0,0,0,0,0,0,76,76}},
        {id=594,family=2,side=1,weight=84,phase=10,cadence=3,values={0,-32,0,0,32,0,0,-32,0,0,32,0,0,-32,0,0,32,0}},
        {id=595,family=3,side=-1,weight=68,phase=4,cadence=5,values={-64,0,0,0,64,64,-64,0,0,0,64,64,-64,0,0,0,64,64}},
        {id=596,family=4,side=1,weight=84,phase=16,cadence=7,values={96,0,-96,-96,0,96,0,0,96,0,-96,-96,0,96,0,0,96,0}},
        {id=597,family=5,side=-1,weight=68,phase=10,cadence=2,values={52,-52,52,-52,52,-52,52,-52,52,-52,52,-52,52,-52,52,-52,52,-52}},
        {id=598,family=6,side=1,weight=84,phase=4,cadence=4,values={0,84,84,-84,0,0,84,84,-84,0,0,84,84,-84,0,0,84,84}},
        {id=599,family=7,side=-1,weight=68,phase=16,cadence=6,values={0,40,-40,0,0,0,0,0,40,-40,0,0,0,0,0,40,-40,0}},
        {id=600,family=8,side=1,weight=84,phase=10,cadence=8,values={0,36,-36,0,72,-72,0,0,36,-36,0,72,-72,0,0,36,-36,0}},
        {id=601,family=1,side=-1,weight=76,phase=0,cadence=2,values={28,28,-28,-28,28,28,-28,-28,28,28,-28,-28,28,28,-28,-28,28,28}},
        {id=602,family=2,side=1,weight=92,phase=12,cadence=4,values={0,0,0,-60,0,0,0,60,0,0,0,-60,0,0,0,60,0,0}},
        {id=603,family=3,side=-1,weight=76,phase=6,cadence=6,values={0,0,92,92,-92,0,0,0,92,92,-92,0,0,0,92,92,-92,0}},
        {id=604,family=4,side=1,weight=92,phase=0,cadence=8,values={48,0,-48,-48,0,48,0,0,48,0,-48,-48,0,48,0,0,48,0}},
        {id=605,family=5,side=-1,weight=76,phase=12,cadence=3,values={80,-80,0,80,-80,0,80,-80,0,80,-80,0,80,-80,0,80,-80,0}},
        {id=606,family=6,side=1,weight=92,phase=6,cadence=5,values={36,-36,0,0,36,36,-36,0,0,36,36,-36,0,0,36,36,-36,0}},
        {id=607,family=7,side=-1,weight=76,phase=0,cadence=7,values={0,0,0,68,-68,0,0,0,0,0,68,-68,0,0,0,0,0,68}},
        {id=608,family=8,side=1,weight=92,phase=12,cadence=2,values={-12,0,24,-24,0,0,12,-12,0,24,-24,0,0,12,-12,0,24,-24}},
        {id=609,family=1,side=-1,weight=84,phase=2,cadence=3,values={0,-56,-56,0,56,56,0,-56,-56,0,56,56,0,-56,-56,0,56,56}},
        {id=610,family=2,side=1,weight=68,phase=14,cadence=5,values={88,0,0,0,0,-88,0,0,0,0,88,0,0,0,0,-88,0,0}},
        {id=611,family=3,side=-1,weight=84,phase=8,cadence=7,values={44,44,-44,0,0,0,44,44,-44,0,0,0,44,44,-44,0,0,0}},
        {id=612,family=4,side=1,weight=68,phase=2,cadence=2,values={-76,-76,0,76,0,0,76,0,-76,-76,0,76,0,0,76,0,-76,-76}},
        {id=613,family=5,side=-1,weight=84,phase=14,cadence=4,values={0,0,32,-32,0,0,32,-32,0,0,32,-32,0,0,32,-32,0,0}},
        {id=614,family=6,side=1,weight=68,phase=8,cadence=6,values={0,0,64,64,-64,0,0,64,64,-64,0,0,64,64,-64,0,0,64}},
        {id=615,family=7,side=-1,weight=84,phase=2,cadence=8,values={0,96,-96,0,0,0,0,0,96,-96,0,0,0,0,0,96,-96,0}},
        {id=616,family=8,side=1,weight=68,phase=14,cadence=3,values={52,-52,0,0,26,-26,0,52,-52,0,0,26,-26,0,52,-52,0,0}},
        {id=617,family=1,side=-1,weight=92,phase=4,cadence=4,values={-84,-84,0,0,84,84,0,0,-84,-84,0,0,84,84,0,0,-84,-84}},
        {id=618,family=2,side=1,weight=76,phase=16,cadence=6,values={0,40,0,0,0,0,0,-40,0,0,0,0,0,40,0,0,0,0}},
        {id=619,family=3,side=-1,weight=92,phase=10,cadence=8,values={-72,0,0,0,72,72,-72,0,0,0,72,72,-72,0,0,0,72,72}},
        {id=620,family=4,side=1,weight=76,phase=4,cadence=3,values={0,28,0,0,28,0,-28,-28,0,28,0,0,28,0,-28,-28,0,28}},
        {id=621,family=5,side=-1,weight=92,phase=16,cadence=5,values={-60,0,0,0,60,-60,0,0,0,60,-60,0,0,0,60,-60,0,0}},
        {id=622,family=6,side=1,weight=76,phase=10,cadence=7,values={92,92,-92,0,0,92,92,-92,0,0,92,92,-92,0,0,92,92,-92}},
        {id=623,family=7,side=-1,weight=92,phase=4,cadence=2,values={-48,0,0,0,0,0,48,-48,0,0,0,0,0,48,-48,0,0,0}},
        {id=624,family=8,side=1,weight=76,phase=16,cadence=4,values={0,0,40,-40,0,80,-80,0,0,40,-40,0,80,-80,0,0,40,-40}},
        {id=625,family=1,side=-1,weight=68,phase=6,cadence=5,values={-36,0,0,0,36,36,0,0,0,-36,-36,0,0,0,36,36,0,0}},
        {id=626,family=2,side=1,weight=84,phase=0,cadence=7,values={0,0,0,0,0,0,68,0,0,0,0,0,0,-68,0,0,0,0}},
        {id=627,family=3,side=-1,weight=68,phase=12,cadence=2,values={0,0,24,24,-24,0,0,0,24,24,-24,0,0,0,24,24,-24,0}},
        {id=628,family=4,side=1,weight=84,phase=6,cadence=4,values={0,0,56,0,-56,-56,0,56,0,0,56,0,-56,-56,0,56,0,0}},
        {id=629,family=5,side=-1,weight=68,phase=0,cadence=6,values={88,-88,0,0,0,0,88,-88,0,0,0,0,88,-88,0,0,0,0}},
        {id=630,family=6,side=1,weight=84,phase=12,cadence=8,values={-44,0,0,44,44,-44,0,0,44,44,-44,0,0,44,44,-44,0,0}},
        {id=631,family=7,side=-1,weight=68,phase=6,cadence=3,values={0,0,0,0,76,-76,0,0,0,0,0,76,-76,0,0,0,0,0}},
        {id=632,family=8,side=1,weight=84,phase=0,cadence=5,values={32,-32,0,0,16,-16,0,32,-32,0,0,16,-16,0,32,-32,0,0}},
        {id=633,family=1,side=-1,weight=76,phase=8,cadence=6,values={0,0,0,0,64,64,0,0,0,0,-64,-64,0,0,0,0,64,64}},
        {id=634,family=2,side=1,weight=92,phase=2,cadence=8,values={0,0,0,0,0,96,0,0,0,0,0,0,0,-96,0,0,0,0}},
        {id=635,family=3,side=-1,weight=76,phase=14,cadence=3,values={52,52,-52,0,0,0,52,52,-52,0,0,0,52,52,-52,0,0,0}},
        {id=636,family=4,side=1,weight=92,phase=8,cadence=5,values={84,0,-84,-84,0,84,0,0,84,0,-84,-84,0,84,0,0,84,0}},
        {id=637,family=5,side=-1,weight=76,phase=2,cadence=7,values={0,0,0,0,0,40,-40,0,0,0,0,0,40,-40,0,0,0,0}},
        {id=638,family=6,side=1,weight=92,phase=14,cadence=2,values={0,72,72,-72,0,0,72,72,-72,0,0,72,72,-72,0,0,72,72}},
        {id=639,family=7,side=-1,weight=76,phase=8,cadence=4,values={0,0,28,-28,0,0,0,0,0,28,-28,0,0,0,0,0,28,-28}},
        {id=640,family=8,side=1,weight=92,phase=2,cadence=6,values={0,0,30,-30,0,60,-60,0,0,30,-30,0,60,-60,0,0,30,-30}},
        {id=641,family=1,side=-1,weight=84,phase=10,cadence=7,values={0,0,0,0,92,92,0,0,0,0,0,-92,-92,0,0,0,0,0}},
        {id=642,family=2,side=1,weight=68,phase=4,cadence=2,values={0,48,0,-48,0,48,0,-48,0,48,0,-48,0,48,0,-48,0,48}},
        {id=643,family=3,side=-1,weight=84,phase=16,cadence=4,values={-80,0,0,0,80,80,-80,0,0,0,80,80,-80,0,0,0,80,80}},
        {id=644,family=4,side=1,weight=68,phase=10,cadence=6,values={-36,-36,0,36,0,0,36,0,-36,-36,0,36,0,0,36,0,-36,-36}},
        {id=645,family=5,side=-1,weight=84,phase=4,cadence=8,values={0,0,0,0,68,-68,0,0,0,0,0,0,68,-68,0,0,0,0}},
        {id=646,family=6,side=1,weight=68,phase=16,cadence=3,values={24,-24,0,0,24,24,-24,0,0,24,24,-24,0,0,24,24,-24,0}},
        {id=647,family=7,side=-1,weight=84,phase=10,cadence=5,values={56,-56,0,0,0,0,0,56,-56,0,0,0,0,0,56,-56,0,0}},
        {id=648,family=8,side=1,weight=68,phase=4,cadence=7,values={44,-44,0,88,-88,0,0,44,-44,0,88,-88,0,0,44,-44,0,88}},
        {id=649,family=1,side=-1,weight=92,phase=12,cadence=8,values={0,0,0,0,44,44,0,0,0,0,0,0,-44,-44,0,0,0,0}},
        {id=650,family=2,side=1,weight=76,phase=6,cadence=3,values={0,0,76,0,0,-76,0,0,76,0,0,-76,0,0,76,0,0,-76}},
        {id=651,family=3,side=-1,weight=92,phase=0,cadence=5,values={0,0,32,32,-32,0,0,0,32,32,-32,0,0,0,32,32,-32,0}},
        {id=652,family=4,side=1,weight=76,phase=12,cadence=7,values={0,64,0,0,64,0,-64,-64,0,64,0,0,64,0,-64,-64,0,64}},
        {id=653,family=5,side=-1,weight=92,phase=6,cadence=2,values={96,-96,96,-96,96,-96,96,-96,96,-96,96,-96,96,-96,96,-96,96,-96}},
        {id=654,family=6,side=1,weight=76,phase=0,cadence=4,values={52,52,-52,0,0,52,52,-52,0,0,52,52,-52,0,0,52,52,-52}},
        {id=655,family=7,side=-1,weight=92,phase=12,cadence=6,values={0,0,0,0,0,84,-84,0,0,0,0,0,84,-84,0,0,0,0}},
        {id=656,family=8,side=1,weight=76,phase=6,cadence=8,values={0,40,-40,0,0,20,-20,0,40,-40,0,0,20,-20,0,40,-40,0}},
        {id=657,family=1,side=-1,weight=68,phase=14,cadence=2,values={-72,-72,72,72,-72,-72,72,72,-72,-72,72,72,-72,-72,72,72,-72,-72}},
        {id=658,family=2,side=1,weight=84,phase=8,cadence=4,values={0,0,0,28,0,0,0,-28,0,0,0,28,0,0,0,-28,0,0}},
        {id=659,family=3,side=-1,weight=68,phase=2,cadence=6,values={60,60,-60,0,0,0,60,60,-60,0,0,0,60,60,-60,0,0,0}},
        {id=660,family=4,side=1,weight=84,phase=14,cadence=8,values={0,0,92,0,-92,-92,0,92,0,0,92,0,-92,-92,0,92,0,0}},
        {id=661,family=5,side=-1,weight=68,phase=8,cadence=3,values={0,48,-48,0,48,-48,0,48,-48,0,48,-48,0,48,-48,0,48,-48}},
        {id=662,family=6,side=1,weight=84,phase=2,cadence=5,values={-80,0,0,80,80,-80,0,0,80,80,-80,0,0,80,80,-80,0,0}},
        {id=663,family=7,side=-1,weight=68,phase=14,cadence=7,values={0,0,0,36,-36,0,0,0,0,0,36,-36,0,0,0,0,0,36}},
        {id=664,family=8,side=1,weight=84,phase=8,cadence=2,values={-68,0,0,34,-34,0,68,-68,0,0,34,-34,0,68,-68,0,0,34}},
        {id=665,family=1,side=-1,weight=76,phase=16,cadence=3,values={-24,0,24,24,0,-24,-24,0,24,24,0,-24,-24,0,24,24,0,-24}},
        {id=666,family=2,side=1,weight=92,phase=10,cadence=5,values={0,0,0,0,56,0,0,0,0,-56,0,0,0,0,56,0,0,0}},
        {id=667,family=3,side=-1,weight=76,phase=4,cadence=7,values={-88,0,0,0,88,88,-88,0,0,0,88,88,-88,0,0,0,88,88}},
        {id=668,family=4,side=1,weight=92,phase=16,cadence=2,values={44,0,-44,-44,0,44,0,0,44,0,-44,-44,0,44,0,0,44,0}},
        {id=669,family=5,side=-1,weight=76,phase=10,cadence=4,values={0,0,76,-76,0,0,76,-76,0,0,76,-76,0,0,76,-76,0,0}},
        {id=670,family=6,side=1,weight=92,phase=4,cadence=6,values={0,32,32,-32,0,0,32,32,-32,0,0,32,32,-32,0,0,32,32}},
        {id=671,family=7,side=-1,weight=76,phase=16,cadence=8,values={0,64,-64,0,0,0,0,0,64,-64,0,0,0,0,0,64,-64,0}},
        {id=672,family=8,side=1,weight=92,phase=10,cadence=3,values={0,48,-48,0,96,-96,0,0,48,-48,0,96,-96,0,0,48,-48,0}},
        {id=673,family=1,side=-1,weight=84,phase=0,cadence=4,values={52,52,0,0,-52,-52,0,0,52,52,0,0,-52,-52,0,0,52,52}},
        {id=674,family=2,side=1,weight=68,phase=12,cadence=6,values={0,0,0,0,0,84,0,0,0,0,0,-84,0,0,0,0,0,84}},
        {id=675,family=3,side=-1,weight=84,phase=6,cadence=8,values={0,0,40,40,-40,0,0,0,40,40,-40,0,0,0,40,40,-40,0}},
        {id=676,family=4,side=1,weight=68,phase=0,cadence=3,values={72,0,-72,-72,0,72,0,0,72,0,-72,-72,0,72,0,0,72,0}},
        {id=677,family=5,side=-1,weight=84,phase=12,cadence=5,values={0,0,0,28,-28,0,0,0,28,-28,0,0,0,28,-28,0,0,0}},
        {id=678,family=6,side=1,weight=68,phase=6,cadence=7,values={60,-60,0,0,60,60,-60,0,0,60,60,-60,0,0,60,60,-60,0}},
        {id=679,family=7,side=-1,weight=84,phase=0,cadence=2,values={0,0,0,92,-92,0,0,0,0,0,92,-92,0,0,0,0,0,92}},
        {id=680,family=8,side=1,weight=68,phase=12,cadence=4,values={-24,0,48,-48,0,0,24,-24,0,48,-48,0,0,24,-24,0,48,-48}},
        {id=681,family=1,side=-1,weight=92,phase=2,cadence=5,values={0,0,0,-80,-80,0,0,0,80,80,0,0,0,-80,-80,0,0,0}},
        {id=682,family=2,side=1,weight=76,phase=14,cadence=7,values={0,0,0,0,0,0,36,0,0,0,0,0,0,-36,0,0,0,0}},
        {id=683,family=3,side=-1,weight=92,phase=8,cadence=2,values={68,68,-68,0,0,0,68,68,-68,0,0,0,68,68,-68,0,0,0}},
        {id=684,family=4,side=1,weight=76,phase=2,cadence=4,values={-24,-24,0,24,0,0,24,0,-24,-24,0,24,0,0,24,0,-24,-24}},
        {id=685,family=5,side=-1,weight=92,phase=14,cadence=6,values={0,0,0,0,56,-56,0,0,0,0,56,-56,0,0,0,0,56,-56}},
        {id=686,family=6,side=1,weight=76,phase=8,cadence=8,values={0,0,88,88,-88,0,0,88,88,-88,0,0,88,88,-88,0,0,88}},
        {id=687,family=7,side=-1,weight=92,phase=2,cadence=3,values={0,44,-44,0,0,0,0,0,44,-44,0,0,0,0,0,44,-44,0}},
        {id=688,family=8,side=1,weight=76,phase=14,cadence=5,values={76,-76,0,0,38,-38,0,76,-76,0,0,38,-38,0,76,-76,0,0}},
        {id=689,family=1,side=-1,weight=68,phase=4,cadence=6,values={0,0,-32,-32,0,0,0,0,32,32,0,0,0,0,-32,-32,0,0}},
        {id=690,family=2,side=1,weight=84,phase=16,cadence=8,values={0,0,0,0,0,0,0,64,0,0,0,0,0,0,0,-64,0,0}},
        {id=691,family=3,side=-1,weight=68,phase=10,cadence=3,values={-96,0,0,0,96,96,-96,0,0,0,96,96,-96,0,0,0,96,96}},
        {id=692,family=4,side=1,weight=84,phase=4,cadence=5,values={0,52,0,0,52,0,-52,-52,0,52,0,0,52,0,-52,-52,0,52}},
        {id=693,family=5,side=-1,weight=68,phase=16,cadence=7,values={0,0,0,0,0,84,-84,0,0,0,0,0,84,-84,0,0,0,0}},
        {id=694,family=6,side=1,weight=84,phase=10,cadence=2,values={40,40,-40,0,0,40,40,-40,0,0,40,40,-40,0,0,40,40,-40}},
        {id=695,family=7,side=-1,weight=68,phase=4,cadence=4,values={-72,0,0,0,0,0,72,-72,0,0,0,0,0,72,-72,0,0,0}},
        {id=696,family=8,side=1,weight=84,phase=16,cadence=6,values={0,0,14,-14,0,28,-28,0,0,14,-14,0,28,-28,0,0,14,-14}},
        {id=697,family=1,side=-1,weight=76,phase=6,cadence=7,values={0,-60,-60,0,0,0,0,0,60,60,0,0,0,0,0,-60,-60,0}},
        {id=698,family=2,side=1,weight=92,phase=0,cadence=2,values={0,92,0,-92,0,92,0,-92,0,92,0,-92,0,92,0,-92,0,92}},
        {id=699,family=3,side=-1,weight=76,phase=12,cadence=4,values={0,0,48,48,-48,0,0,0,48,48,-48,0,0,0,48,48,-48,0}},
        {id=700,family=4,side=1,weight=92,phase=6,cadence=6,values={0,0,80,0,-80,-80,0,80,0,0,80,0,-80,-80,0,80,0,0}},
        {id=701,family=5,side=-1,weight=76,phase=0,cadence=8,values={36,-36,0,0,0,0,0,0,36,-36,0,0,0,0,0,0,36,-36}},
        {id=702,family=6,side=1,weight=92,phase=12,cadence=3,values={-68,0,0,68,68,-68,0,0,68,68,-68,0,0,68,68,-68,0,0}},
        {id=703,family=7,side=-1,weight=76,phase=6,cadence=5,values={0,0,0,0,24,-24,0,0,0,0,0,24,-24,0,0,0,0,0}},
        {id=704,family=8,side=1,weight=92,phase=0,cadence=7,values={56,-56,0,0,28,-28,0,56,-56,0,0,28,-28,0,56,-56,0,0}},
        {id=705,family=1,side=-1,weight=84,phase=8,cadence=8,values={-88,-88,0,0,0,0,0,0,88,88,0,0,0,0,0,0,-88,-88}},
        {id=706,family=2,side=1,weight=68,phase=2,cadence=3,values={44,0,0,-44,0,0,44,0,0,-44,0,0,44,0,0,-44,0,0}},
        {id=707,family=3,side=-1,weight=84,phase=14,cadence=5,values={76,76,-76,0,0,0,76,76,-76,0,0,0,76,76,-76,0,0,0}},
        {id=708,family=4,side=1,weight=68,phase=8,cadence=7,values={32,0,-32,-32,0,32,0,0,32,0,-32,-32,0,32,0,0,32,0}},
        {id=709,family=5,side=-1,weight=84,phase=2,cadence=2,values={64,-64,64,-64,64,-64,64,-64,64,-64,64,-64,64,-64,64,-64,64,-64}},
        {id=710,family=6,side=1,weight=68,phase=14,cadence=4,values={0,96,96,-96,0,0,96,96,-96,0,0,96,96,-96,0,0,96,96}},
        {id=711,family=7,side=-1,weight=84,phase=8,cadence=6,values={0,0,52,-52,0,0,0,0,0,52,-52,0,0,0,0,0,52,-52}},
        {id=712,family=8,side=1,weight=68,phase=2,cadence=8,values={0,0,42,-42,0,84,-84,0,0,42,-42,0,84,-84,0,0,42,-42}},
        {id=713,family=1,side=-1,weight=92,phase=10,cadence=2,values={-40,-40,40,40,-40,-40,40,40,-40,-40,40,40,-40,-40,40,40,-40,-40}},
        {id=714,family=2,side=1,weight=76,phase=4,cadence=4,values={0,0,0,-72,0,0,0,72,0,0,0,-72,0,0,0,72,0,0}},
        {id=715,family=3,side=-1,weight=92,phase=16,cadence=6,values={-28,0,0,0,28,28,-28,0,0,0,28,28,-28,0,0,0,28,28}},
        {id=716,family=4,side=1,weight=76,phase=10,cadence=8,values={-60,-60,0,60,0,0,60,0,-60,-60,0,60,0,0,60,0,-60,-60}},
        {id=717,family=5,side=-1,weight=92,phase=4,cadence=3,values={-92,0,92,-92,0,92,-92,0,92,-92,0,92,-92,0,92,-92,0,92}},
        {id=718,family=6,side=1,weight=76,phase=16,cadence=5,values={48,-48,0,0,48,48,-48,0,0,48,48,-48,0,0,48,48,-48,0}},
        {id=719,family=7,side=-1,weight=92,phase=10,cadence=7,values={80,-80,0,0,0,0,0,80,-80,0,0,0,0,0,80,-80,0,0}},
        {id=720,family=8,side=1,weight=76,phase=4,cadence=2,values={18,-18,0,36,-36,0,0,18,-18,0,36,-36,0,0,18,-18,0,36}},
    }

    local function build_eye_delta_history(record, count)
        local deltas = {}
        local samples = record.samples
        local first = math.max(2, #samples - count + 1)
        for i = first, #samples do
            table.insert(deltas, NormalizeAngle(samples[i].eye - samples[i - 1].eye))
        end
        return deltas
    end

    local function profile_error(deltas, profile)
        if #deltas == 0 then return 9999 end
        local total = 0
        local start = #profile.values - #deltas + 1
        if start < 1 then start = 1 end
        for i = 1, #deltas do
            local expected = profile.values[start + i - 1] or profile.values[((i - 1) % #profile.values) + 1]
            total = total + math.abs(NormalizeAngle(deltas[i] - expected))
        end
        return total / #deltas
    end

    local function match_signature_profile(record, snapshot, entity_index)
        local deltas = build_eye_delta_history(record, 12)
        if #deltas < 4 then return nil, 0 end

        local bank_size = #resolver_signature_bank
        local seed = (entity_index * 53 + math.floor(snapshot.eye) * 7 + #record.samples * 17) % bank_size + 1
        local best_profile, best_error = nil, 9999
        for offset = 0, 95 do
            local profile_index = ((seed + offset * 37 - 1) % bank_size) + 1
            local profile = resolver_signature_bank[profile_index]
            local error = profile_error(deltas, profile) * (1.15 - profile.weight / 1000)
            if error < best_error then
                best_error = error
                best_profile = profile
            end
        end

        if not best_profile then return nil, 0 end
        local confidence = math.max(0, math.min(1, 1 - best_error / 90))
        if snapshot.defensive_window then
            confidence = math.min(1, confidence + 0.20)
        end
        local endpoint = best_profile.values[#best_profile.values]
        local magnitude = math.max(16, math.min(snapshot.max_desync, math.abs(endpoint) * 0.7 + 18))
        local side = best_profile.side
        if record.defensive_side and record.defensive_side ~= 0 then
            side = record.defensive_side
        elseif record.last_side ~= 0 then
            side = record.last_side
        end
        return side * magnitude, confidence, best_profile.family
    end


    local function sign(value)
        return value >= 0 and 1 or -1
    end

    local function average(values)
        local total, weight = 0, 0
        for i = 1, #values do
            total = total + values[i].value * values[i].weight
            weight = weight + values[i].weight
        end
        return weight > 0 and total / weight or 0
    end

    local function push_sample(record, sample)
        table.insert(record.samples, sample)
        if #record.samples > 20 then
            table.remove(record.samples, 1)
        end
    end

    local function get_velocity(entity_index)
        local velocity_x, velocity_y = entity.get_prop(entity_index, 'm_vecVelocity')
        velocity_x, velocity_y = velocity_x or 0, velocity_y or 0
        return math.sqrt(velocity_x * velocity_x + velocity_y * velocity_y)
    end

    local function classify(record)
        if #record.samples < 3 then
            return 'unknown', 0
        end

        local flips, large_changes, static_changes = 0, 0, 0
        local previous_direction = 0
        for i = 2, #record.samples do
            local delta = NormalizeAngle(record.samples[i].eye - record.samples[i - 1].eye)
            if math.abs(delta) >= 20 then
                large_changes = large_changes + 1
                local direction = sign(delta)
                if previous_direction ~= 0 and direction ~= previous_direction then
                    flips = flips + 1
                end
                previous_direction = direction
            else
                static_changes = static_changes + 1
            end
        end

        local sample_count = #record.samples - 1
        if large_changes >= 2 and flips >= math.floor(large_changes * 0.5) then
            return 'jitter', math.min(1, (flips + large_changes) / math.max(1, sample_count))
        end
        if static_changes >= math.floor(sample_count * 0.7) then
            return 'static', static_changes / sample_count
        end
        if large_changes > 0 then
            return 'random', large_changes / sample_count
        end
        return 'unknown', 0
    end

    local function collect_candidates(record, snapshot, entity_index)
        local candidates = {}
        local max_desync = math.max(16, math.min(60, snapshot.max_desync))
        local pose_candidate = Clamp(snapshot.pose * math.max(0.45, max_desync / 60), -60, 60)
        table.insert(candidates, {value = pose_candidate, weight = 1.2})

        if snapshot.feet_delta then
            table.insert(candidates, {value = Clamp(snapshot.feet_delta, -60, 60), weight = 2.6})
        end
        if snapshot.defensive_window then
            local defensive_side = record.defensive_side ~= 0 and record.defensive_side or record.last_side
            table.insert(candidates, {value = defensive_side * max_desync, weight = 3.2 + snapshot.defensive_strength})
        end

        local mode, confidence = classify(record)
        record.mode = mode
        record.confidence = confidence

        local signature_value, signature_confidence, signature_family = match_signature_profile(record, snapshot, entity_index)
        if signature_value and signature_confidence >= 0.15 then
            local defensive_weight = snapshot.defensive_window and 4.0 or 1.5
            table.insert(candidates, {value = signature_value, weight = defensive_weight + signature_confidence * 2.5})
            record.signature_confidence = signature_confidence
            record.signature_family = signature_family
        else
            record.signature_confidence = 0
            record.signature_family = 0
        end

        if mode == 'jitter' and snapshot.defensive_window then
            local jitter_side = record.jitter_side ~= 0 and record.jitter_side or sign(pose_candidate)
            table.insert(candidates, {value = jitter_side * max_desync, weight = 2.3 + confidence})
        end

        if snapshot.speed > 12 then
            table.insert(candidates, {value = pose_candidate, weight = 0.8})
        end

        return candidates
    end

    local function update_record(entity_index)
        local simtime = select(1, entity.get_simtime(entity_index))
        local eye_yaw = select(2, entity.get_prop(entity_index, 'm_angEyeAngles'))
        if not simtime or not eye_yaw then
            return nil
        end

        local record = records[entity_index]
        if not record then
            record = {
                samples = {},
                last_simtime = nil,
                last_realtime = nil,
                last_eye = nil,
                last_side = 0,
                defensive_side = 0,
                defensive_score = 0,
                jitter_side = 0,
                last_value = 0,
                mode = 'unknown',
                confidence = 0,
            }
            records[entity_index] = record
        end

        if record.last_simtime == simtime then
            return record.last_value, record.confidence >= 0.15
        end

        local animstate = entity.get_animstate(entity_index)
        local pose = (entity.get_prop(entity_index, 'm_flPoseParameter', 11) or 0.5) * 120 - 60
        local max_desync = animstate and entity.get_max_desync(animstate) * 60 or 58
        local feet_delta = animstate and NormalizeAngle(animstate.goal_feet_yaw - eye_yaw) or nil
        local speed = get_velocity(entity_index)
        local current_realtime = globals.realtime()
        local sim_delta = record.last_simtime and math.abs(simtime - record.last_simtime) or 0
        local update_gap = record.last_realtime and math.abs(current_realtime - record.last_realtime) or 0
        local defensive_window = sim_delta >= 0.030 or update_gap >= 0.050
        local defensive_strength = math.min(2.5, sim_delta * 42 + update_gap * 18)

        if record.last_eye then
            local eye_delta = NormalizeAngle(eye_yaw - record.last_eye)
            if math.abs(eye_delta) >= 20 then
                local new_side = sign(eye_delta)
                if record.last_jitter_direction and new_side ~= record.last_jitter_direction then
                    record.jitter_side = -record.jitter_side
                elseif record.jitter_side == 0 then
                    record.jitter_side = new_side
                end
                record.last_jitter_direction = new_side
            end
        end

        if feet_delta and math.abs(feet_delta) >= 5 then
            record.last_side = sign(feet_delta)
        elseif math.abs(pose) >= 3 then
            record.last_side = sign(pose)
        end

        if defensive_window then
            local defensive_side = record.last_side ~= 0 and record.last_side or sign(pose)
            if record.defensive_side ~= 0 and defensive_side ~= record.defensive_side and sim_delta >= 0.030 then
                record.defensive_score = math.min(8, record.defensive_score + 2)
            else
                record.defensive_score = math.min(8, record.defensive_score + 1)
            end
            record.defensive_side = defensive_side
        else
            record.defensive_score = math.max(0, record.defensive_score - 0.25)
        end
        defensive_window = defensive_window and record.defensive_score >= 1

        local snapshot = {
            eye = eye_yaw,
            pose = pose,
            feet_delta = feet_delta,
            max_desync = max_desync,
            speed = speed,
            sim_delta = sim_delta,
            update_gap = update_gap,
            defensive_window = defensive_window,
            defensive_strength = defensive_strength,
        }
        push_sample(record, snapshot)

        local candidates = collect_candidates(record, snapshot, entity_index)
        local resolved = Clamp(average(candidates), -60, 60)
        if math.abs(resolved) < 3 then
            resolved = record.last_side * math.max(18, max_desync * 0.55)
        end

        record.last_simtime = simtime
        record.last_realtime = current_realtime
        record.last_eye = eye_yaw
        record.last_value = Clamp(resolved, -60, 60)
        return record.last_value, #record.samples >= 2
    end

    function jitter_resolver.restore()
        for i = 1, 64 do
            plist.set(i, 'Force body yaw', false)
            plist.set(i, 'Correction active', false)
        end
        records = {}
        enabled = false
    end

    function jitter_resolver.main()
        local lp = entity.get_local_player()
        if not lp then return end

        enabled = true
        client.update_player_list()
        local players = entity.get_players()
        for i = 1, #players do
            local entity_index = players[i]
            if entity.is_enemy(entity_index) and entity.is_alive(entity_index) then
                local value, active = update_record(entity_index)
                if active and value then
                    plist.set(entity_index, 'Force body yaw value', value)
                end
                plist.set(entity_index, 'Force body yaw', active and value ~= nil)
                plist.set(entity_index, 'Correction active', active and value ~= nil)
            end
        end
    end

    function jitter_resolver.call()
        if lua_menu.rage.jitter_resolver:get() then
            jitter_resolver.main()
            ref.plist:set_visible(false)
            ref.plist_value:set_visible(false)
        else
            if enabled then
                jitter_resolver.restore()
            end
            ref.plist:set_visible(true)
            ref.plist_value:set_visible(true)
        end
    end
end


local extend_resolver_engine = {} do
    local profiles = {
    {family=1, yaw=-45.11, eye=18.00, pose=74.00, sim=0.030, gap=0.115, speed=0.20, weight=0.860},
    {family=1, yaw=32.22, eye=22.00, pose=71.00, sim=0.034, gap=0.121, speed=9.20, weight=0.878},
    {family=1, yaw=-19.33, eye=26.00, pose=68.00, sim=0.038, gap=0.127, speed=18.20, weight=0.896},
    {family=1, yaw=6.44, eye=30.00, pose=65.00, sim=0.042, gap=0.133, speed=27.20, weight=0.914},
    {family=1, yaw=6.44, eye=34.00, pose=62.00, sim=0.030, gap=0.139, speed=36.20, weight=0.932},
    {family=1, yaw=-19.33, eye=38.00, pose=59.00, sim=0.034, gap=0.115, speed=45.20, weight=0.950},
    {family=1, yaw=32.22, eye=42.00, pose=56.00, sim=0.038, gap=0.121, speed=54.20, weight=0.968},
    {family=1, yaw=-45.11, eye=46.00, pose=53.00, sim=0.042, gap=0.127, speed=63.20, weight=0.986},
    {family=1, yaw=-45.11, eye=19.50, pose=76.00, sim=0.031, gap=0.117, speed=3.20, weight=0.867},
    {family=1, yaw=32.22, eye=23.50, pose=73.00, sim=0.035, gap=0.123, speed=12.20, weight=0.885},
    {family=1, yaw=-19.33, eye=27.50, pose=70.00, sim=0.039, gap=0.129, speed=21.20, weight=0.903},
    {family=1, yaw=6.44, eye=31.50, pose=67.00, sim=0.043, gap=0.135, speed=30.20, weight=0.921},
    {family=1, yaw=6.44, eye=35.50, pose=64.00, sim=0.031, gap=0.141, speed=39.20, weight=0.939},
    {family=1, yaw=-19.33, eye=39.50, pose=61.00, sim=0.035, gap=0.117, speed=48.20, weight=0.957},
    {family=1, yaw=32.22, eye=43.50, pose=58.00, sim=0.039, gap=0.123, speed=57.20, weight=0.975},
    {family=1, yaw=-45.11, eye=47.50, pose=55.00, sim=0.043, gap=0.129, speed=66.20, weight=0.993},
    {family=1, yaw=-45.11, eye=21.00, pose=78.00, sim=0.032, gap=0.119, speed=6.20, weight=0.874},
    {family=1, yaw=32.22, eye=25.00, pose=75.00, sim=0.036, gap=0.125, speed=15.20, weight=0.892},
    {family=1, yaw=-19.33, eye=29.00, pose=72.00, sim=0.040, gap=0.131, speed=24.20, weight=0.910},
    {family=1, yaw=6.44, eye=33.00, pose=69.00, sim=0.044, gap=0.137, speed=33.20, weight=0.928},
    {family=1, yaw=6.44, eye=37.00, pose=66.00, sim=0.032, gap=0.143, speed=42.20, weight=0.946},
    {family=1, yaw=-19.33, eye=41.00, pose=63.00, sim=0.036, gap=0.119, speed=51.20, weight=0.964},
    {family=1, yaw=32.22, eye=45.00, pose=60.00, sim=0.040, gap=0.125, speed=60.20, weight=0.982},
    {family=1, yaw=-45.11, eye=49.00, pose=57.00, sim=0.044, gap=0.131, speed=69.20, weight=1.000},
    {family=1, yaw=-45.11, eye=22.50, pose=80.00, sim=0.033, gap=0.121, speed=9.20, weight=0.881},
    {family=1, yaw=32.22, eye=26.50, pose=77.00, sim=0.037, gap=0.127, speed=18.20, weight=0.899},
    {family=1, yaw=-19.33, eye=30.50, pose=74.00, sim=0.041, gap=0.133, speed=27.20, weight=0.917},
    {family=1, yaw=6.44, eye=34.50, pose=71.00, sim=0.045, gap=0.139, speed=36.20, weight=0.935},
    {family=1, yaw=6.44, eye=38.50, pose=68.00, sim=0.033, gap=0.145, speed=45.20, weight=0.953},
    {family=1, yaw=-19.33, eye=42.50, pose=65.00, sim=0.037, gap=0.121, speed=54.20, weight=0.971},
    {family=1, yaw=32.22, eye=46.50, pose=62.00, sim=0.041, gap=0.127, speed=63.20, weight=0.989},
    {family=1, yaw=-45.11, eye=50.50, pose=59.00, sim=0.045, gap=0.133, speed=72.20, weight=1.007},
    {family=1, yaw=-45.11, eye=24.00, pose=82.00, sim=0.034, gap=0.123, speed=12.20, weight=0.888},
    {family=1, yaw=32.22, eye=28.00, pose=79.00, sim=0.038, gap=0.129, speed=21.20, weight=0.906},
    {family=1, yaw=-19.33, eye=32.00, pose=76.00, sim=0.042, gap=0.135, speed=30.20, weight=0.924},
    {family=1, yaw=6.44, eye=36.00, pose=73.00, sim=0.046, gap=0.141, speed=39.20, weight=0.942},
    {family=1, yaw=6.44, eye=40.00, pose=70.00, sim=0.034, gap=0.147, speed=48.20, weight=0.960},
    {family=1, yaw=-19.33, eye=44.00, pose=67.00, sim=0.038, gap=0.123, speed=57.20, weight=0.978},
    {family=1, yaw=32.22, eye=48.00, pose=64.00, sim=0.042, gap=0.129, speed=66.20, weight=0.996},
    {family=1, yaw=-45.11, eye=52.00, pose=61.00, sim=0.046, gap=0.135, speed=75.20, weight=1.014},
    {family=1, yaw=-45.11, eye=25.50, pose=84.00, sim=0.035, gap=0.125, speed=15.20, weight=0.895},
    {family=1, yaw=32.22, eye=29.50, pose=81.00, sim=0.039, gap=0.131, speed=24.20, weight=0.913},
    {family=1, yaw=-19.33, eye=33.50, pose=78.00, sim=0.043, gap=0.137, speed=33.20, weight=0.931},
    {family=1, yaw=6.44, eye=37.50, pose=75.00, sim=0.047, gap=0.143, speed=42.20, weight=0.949},
    {family=1, yaw=6.44, eye=41.50, pose=72.00, sim=0.035, gap=0.149, speed=51.20, weight=0.967},
    {family=1, yaw=-19.33, eye=45.50, pose=69.00, sim=0.039, gap=0.125, speed=60.20, weight=0.985},
    {family=1, yaw=32.22, eye=49.50, pose=66.00, sim=0.043, gap=0.131, speed=69.20, weight=1.003},
    {family=1, yaw=-45.11, eye=53.50, pose=63.00, sim=0.047, gap=0.137, speed=78.20, weight=1.021},
    {family=1, yaw=-45.11, eye=27.00, pose=86.00, sim=0.036, gap=0.127, speed=18.20, weight=0.902},
    {family=1, yaw=32.22, eye=31.00, pose=83.00, sim=0.040, gap=0.133, speed=27.20, weight=0.920},
    {family=1, yaw=-19.33, eye=35.00, pose=80.00, sim=0.044, gap=0.139, speed=36.20, weight=0.938},
    {family=1, yaw=6.44, eye=39.00, pose=77.00, sim=0.048, gap=0.145, speed=45.20, weight=0.956},
    {family=1, yaw=6.44, eye=43.00, pose=74.00, sim=0.036, gap=0.151, speed=54.20, weight=0.974},
    {family=1, yaw=-19.33, eye=47.00, pose=71.00, sim=0.040, gap=0.127, speed=63.20, weight=0.992},
    {family=1, yaw=32.22, eye=51.00, pose=68.00, sim=0.044, gap=0.133, speed=72.20, weight=1.010},
    {family=1, yaw=-45.11, eye=55.00, pose=65.00, sim=0.048, gap=0.139, speed=81.20, weight=1.028},
    {family=1, yaw=-45.11, eye=28.50, pose=88.00, sim=0.037, gap=0.129, speed=21.20, weight=0.909},
    {family=1, yaw=32.22, eye=32.50, pose=85.00, sim=0.041, gap=0.135, speed=30.20, weight=0.927},
    {family=1, yaw=-19.33, eye=36.50, pose=82.00, sim=0.045, gap=0.141, speed=39.20, weight=0.945},
    {family=1, yaw=6.44, eye=40.50, pose=79.00, sim=0.049, gap=0.147, speed=48.20, weight=0.963},
    {family=1, yaw=6.44, eye=44.50, pose=76.00, sim=0.037, gap=0.153, speed=57.20, weight=0.981},
    {family=1, yaw=-19.33, eye=48.50, pose=73.00, sim=0.041, gap=0.129, speed=66.20, weight=0.999},
    {family=1, yaw=32.22, eye=52.50, pose=70.00, sim=0.045, gap=0.135, speed=75.20, weight=1.017},
    {family=1, yaw=-45.11, eye=56.50, pose=67.00, sim=0.049, gap=0.141, speed=84.20, weight=1.035},
    {family=2, yaw=-40.44, eye=12.00, pose=66.00, sim=0.022, gap=0.092, speed=0.14, weight=0.780},
    {family=2, yaw=28.89, eye=16.00, pose=63.00, sim=0.026, gap=0.098, speed=9.14, weight=0.798},
    {family=2, yaw=-17.33, eye=20.00, pose=60.00, sim=0.030, gap=0.104, speed=18.14, weight=0.816},
    {family=2, yaw=5.78, eye=24.00, pose=57.00, sim=0.034, gap=0.110, speed=27.14, weight=0.834},
    {family=2, yaw=5.78, eye=28.00, pose=54.00, sim=0.022, gap=0.116, speed=36.14, weight=0.852},
    {family=2, yaw=-17.33, eye=32.00, pose=51.00, sim=0.026, gap=0.092, speed=45.14, weight=0.870},
    {family=2, yaw=28.89, eye=36.00, pose=48.00, sim=0.030, gap=0.098, speed=54.14, weight=0.888},
    {family=2, yaw=-40.44, eye=40.00, pose=45.00, sim=0.034, gap=0.104, speed=63.14, weight=0.906},
    {family=2, yaw=-40.44, eye=13.50, pose=68.00, sim=0.023, gap=0.094, speed=3.14, weight=0.787},
    {family=2, yaw=28.89, eye=17.50, pose=65.00, sim=0.027, gap=0.100, speed=12.14, weight=0.805},
    {family=2, yaw=-17.33, eye=21.50, pose=62.00, sim=0.031, gap=0.106, speed=21.14, weight=0.823},
    {family=2, yaw=5.78, eye=25.50, pose=59.00, sim=0.035, gap=0.112, speed=30.14, weight=0.841},
    {family=2, yaw=5.78, eye=29.50, pose=56.00, sim=0.023, gap=0.118, speed=39.14, weight=0.859},
    {family=2, yaw=-17.33, eye=33.50, pose=53.00, sim=0.027, gap=0.094, speed=48.14, weight=0.877},
    {family=2, yaw=28.89, eye=37.50, pose=50.00, sim=0.031, gap=0.100, speed=57.14, weight=0.895},
    {family=2, yaw=-40.44, eye=41.50, pose=47.00, sim=0.035, gap=0.106, speed=66.14, weight=0.913},
    {family=2, yaw=-40.44, eye=15.00, pose=70.00, sim=0.024, gap=0.096, speed=6.14, weight=0.794},
    {family=2, yaw=28.89, eye=19.00, pose=67.00, sim=0.028, gap=0.102, speed=15.14, weight=0.812},
    {family=2, yaw=-17.33, eye=23.00, pose=64.00, sim=0.032, gap=0.108, speed=24.14, weight=0.830},
    {family=2, yaw=5.78, eye=27.00, pose=61.00, sim=0.036, gap=0.114, speed=33.14, weight=0.848},
    {family=2, yaw=5.78, eye=31.00, pose=58.00, sim=0.024, gap=0.120, speed=42.14, weight=0.866},
    {family=2, yaw=-17.33, eye=35.00, pose=55.00, sim=0.028, gap=0.096, speed=51.14, weight=0.884},
    {family=2, yaw=28.89, eye=39.00, pose=52.00, sim=0.032, gap=0.102, speed=60.14, weight=0.902},
    {family=2, yaw=-40.44, eye=43.00, pose=49.00, sim=0.036, gap=0.108, speed=69.14, weight=0.920},
    {family=2, yaw=-40.44, eye=16.50, pose=72.00, sim=0.025, gap=0.098, speed=9.14, weight=0.801},
    {family=2, yaw=28.89, eye=20.50, pose=69.00, sim=0.029, gap=0.104, speed=18.14, weight=0.819},
    {family=2, yaw=-17.33, eye=24.50, pose=66.00, sim=0.033, gap=0.110, speed=27.14, weight=0.837},
    {family=2, yaw=5.78, eye=28.50, pose=63.00, sim=0.037, gap=0.116, speed=36.14, weight=0.855},
    {family=2, yaw=5.78, eye=32.50, pose=60.00, sim=0.025, gap=0.122, speed=45.14, weight=0.873},
    {family=2, yaw=-17.33, eye=36.50, pose=57.00, sim=0.029, gap=0.098, speed=54.14, weight=0.891},
    {family=2, yaw=28.89, eye=40.50, pose=54.00, sim=0.033, gap=0.104, speed=63.14, weight=0.909},
    {family=2, yaw=-40.44, eye=44.50, pose=51.00, sim=0.037, gap=0.110, speed=72.14, weight=0.927},
    {family=2, yaw=-40.44, eye=18.00, pose=74.00, sim=0.026, gap=0.100, speed=12.14, weight=0.808},
    {family=2, yaw=28.89, eye=22.00, pose=71.00, sim=0.030, gap=0.106, speed=21.14, weight=0.826},
    {family=2, yaw=-17.33, eye=26.00, pose=68.00, sim=0.034, gap=0.112, speed=30.14, weight=0.844},
    {family=2, yaw=5.78, eye=30.00, pose=65.00, sim=0.038, gap=0.118, speed=39.14, weight=0.862},
    {family=2, yaw=5.78, eye=34.00, pose=62.00, sim=0.026, gap=0.124, speed=48.14, weight=0.880},
    {family=2, yaw=-17.33, eye=38.00, pose=59.00, sim=0.030, gap=0.100, speed=57.14, weight=0.898},
    {family=2, yaw=28.89, eye=42.00, pose=56.00, sim=0.034, gap=0.106, speed=66.14, weight=0.916},
    {family=2, yaw=-40.44, eye=46.00, pose=53.00, sim=0.038, gap=0.112, speed=75.14, weight=0.934},
    {family=2, yaw=-40.44, eye=19.50, pose=76.00, sim=0.027, gap=0.102, speed=15.14, weight=0.815},
    {family=2, yaw=28.89, eye=23.50, pose=73.00, sim=0.031, gap=0.108, speed=24.14, weight=0.833},
    {family=2, yaw=-17.33, eye=27.50, pose=70.00, sim=0.035, gap=0.114, speed=33.14, weight=0.851},
    {family=2, yaw=5.78, eye=31.50, pose=67.00, sim=0.039, gap=0.120, speed=42.14, weight=0.869},
    {family=2, yaw=5.78, eye=35.50, pose=64.00, sim=0.027, gap=0.126, speed=51.14, weight=0.887},
    {family=2, yaw=-17.33, eye=39.50, pose=61.00, sim=0.031, gap=0.102, speed=60.14, weight=0.905},
    {family=2, yaw=28.89, eye=43.50, pose=58.00, sim=0.035, gap=0.108, speed=69.14, weight=0.923},
    {family=2, yaw=-40.44, eye=47.50, pose=55.00, sim=0.039, gap=0.114, speed=78.14, weight=0.941},
    {family=2, yaw=-40.44, eye=21.00, pose=78.00, sim=0.028, gap=0.104, speed=18.14, weight=0.822},
    {family=2, yaw=28.89, eye=25.00, pose=75.00, sim=0.032, gap=0.110, speed=27.14, weight=0.840},
    {family=2, yaw=-17.33, eye=29.00, pose=72.00, sim=0.036, gap=0.116, speed=36.14, weight=0.858},
    {family=2, yaw=5.78, eye=33.00, pose=69.00, sim=0.040, gap=0.122, speed=45.14, weight=0.876},
    {family=2, yaw=5.78, eye=37.00, pose=66.00, sim=0.028, gap=0.128, speed=54.14, weight=0.894},
    {family=2, yaw=-17.33, eye=41.00, pose=63.00, sim=0.032, gap=0.104, speed=63.14, weight=0.912},
    {family=2, yaw=28.89, eye=45.00, pose=60.00, sim=0.036, gap=0.110, speed=72.14, weight=0.930},
    {family=2, yaw=-40.44, eye=49.00, pose=57.00, sim=0.040, gap=0.116, speed=81.14, weight=0.948},
    {family=2, yaw=-40.44, eye=22.50, pose=80.00, sim=0.029, gap=0.106, speed=21.14, weight=0.829},
    {family=2, yaw=28.89, eye=26.50, pose=77.00, sim=0.033, gap=0.112, speed=30.14, weight=0.847},
    {family=2, yaw=-17.33, eye=30.50, pose=74.00, sim=0.037, gap=0.118, speed=39.14, weight=0.865},
    {family=2, yaw=5.78, eye=34.50, pose=71.00, sim=0.041, gap=0.124, speed=48.14, weight=0.883},
    {family=2, yaw=5.78, eye=38.50, pose=68.00, sim=0.029, gap=0.130, speed=57.14, weight=0.901},
    {family=2, yaw=-17.33, eye=42.50, pose=65.00, sim=0.033, gap=0.106, speed=66.14, weight=0.919},
    {family=2, yaw=28.89, eye=46.50, pose=62.00, sim=0.037, gap=0.112, speed=75.14, weight=0.937},
    {family=2, yaw=-40.44, eye=50.50, pose=59.00, sim=0.041, gap=0.118, speed=84.14, weight=0.955},
    {family=3, yaw=-46.67, eye=28.00, pose=96.00, sim=0.030, gap=0.130, speed=0.24, weight=0.920},
    {family=3, yaw=33.33, eye=32.00, pose=93.00, sim=0.034, gap=0.136, speed=9.24, weight=0.938},
    {family=3, yaw=-20.00, eye=36.00, pose=90.00, sim=0.038, gap=0.142, speed=18.24, weight=0.956},
    {family=3, yaw=6.67, eye=40.00, pose=87.00, sim=0.042, gap=0.148, speed=27.24, weight=0.974},
    {family=3, yaw=6.67, eye=44.00, pose=84.00, sim=0.030, gap=0.154, speed=36.24, weight=0.992},
    {family=3, yaw=-20.00, eye=48.00, pose=81.00, sim=0.034, gap=0.130, speed=45.24, weight=1.010},
    {family=3, yaw=33.33, eye=52.00, pose=78.00, sim=0.038, gap=0.136, speed=54.24, weight=1.028},
    {family=3, yaw=-46.67, eye=56.00, pose=75.00, sim=0.042, gap=0.142, speed=63.24, weight=1.046},
    {family=3, yaw=-46.67, eye=29.50, pose=98.00, sim=0.031, gap=0.132, speed=3.24, weight=0.927},
    {family=3, yaw=33.33, eye=33.50, pose=95.00, sim=0.035, gap=0.138, speed=12.24, weight=0.945},
    {family=3, yaw=-20.00, eye=37.50, pose=92.00, sim=0.039, gap=0.144, speed=21.24, weight=0.963},
    {family=3, yaw=6.67, eye=41.50, pose=89.00, sim=0.043, gap=0.150, speed=30.24, weight=0.981},
    {family=3, yaw=6.67, eye=45.50, pose=86.00, sim=0.031, gap=0.156, speed=39.24, weight=0.999},
    {family=3, yaw=-20.00, eye=49.50, pose=83.00, sim=0.035, gap=0.132, speed=48.24, weight=1.017},
    {family=3, yaw=33.33, eye=53.50, pose=80.00, sim=0.039, gap=0.138, speed=57.24, weight=1.035},
    {family=3, yaw=-46.67, eye=57.50, pose=77.00, sim=0.043, gap=0.144, speed=66.24, weight=1.053},
    {family=3, yaw=-46.67, eye=31.00, pose=100.00, sim=0.032, gap=0.134, speed=6.24, weight=0.934},
    {family=3, yaw=33.33, eye=35.00, pose=97.00, sim=0.036, gap=0.140, speed=15.24, weight=0.952},
    {family=3, yaw=-20.00, eye=39.00, pose=94.00, sim=0.040, gap=0.146, speed=24.24, weight=0.970},
    {family=3, yaw=6.67, eye=43.00, pose=91.00, sim=0.044, gap=0.152, speed=33.24, weight=0.988},
    {family=3, yaw=6.67, eye=47.00, pose=88.00, sim=0.032, gap=0.158, speed=42.24, weight=1.006},
    {family=3, yaw=-20.00, eye=51.00, pose=85.00, sim=0.036, gap=0.134, speed=51.24, weight=1.024},
    {family=3, yaw=33.33, eye=55.00, pose=82.00, sim=0.040, gap=0.140, speed=60.24, weight=1.042},
    {family=3, yaw=-46.67, eye=59.00, pose=79.00, sim=0.044, gap=0.146, speed=69.24, weight=1.060},
    {family=3, yaw=-46.67, eye=32.50, pose=102.00, sim=0.033, gap=0.136, speed=9.24, weight=0.941},
    {family=3, yaw=33.33, eye=36.50, pose=99.00, sim=0.037, gap=0.142, speed=18.24, weight=0.959},
    {family=3, yaw=-20.00, eye=40.50, pose=96.00, sim=0.041, gap=0.148, speed=27.24, weight=0.977},
    {family=3, yaw=6.67, eye=44.50, pose=93.00, sim=0.045, gap=0.154, speed=36.24, weight=0.995},
    {family=3, yaw=6.67, eye=48.50, pose=90.00, sim=0.033, gap=0.160, speed=45.24, weight=1.013},
    {family=3, yaw=-20.00, eye=52.50, pose=87.00, sim=0.037, gap=0.136, speed=54.24, weight=1.031},
    {family=3, yaw=33.33, eye=56.50, pose=84.00, sim=0.041, gap=0.142, speed=63.24, weight=1.049},
    {family=3, yaw=-46.67, eye=60.50, pose=81.00, sim=0.045, gap=0.148, speed=72.24, weight=1.067},
    {family=3, yaw=-46.67, eye=34.00, pose=104.00, sim=0.034, gap=0.138, speed=12.24, weight=0.948},
    {family=3, yaw=33.33, eye=38.00, pose=101.00, sim=0.038, gap=0.144, speed=21.24, weight=0.966},
    {family=3, yaw=-20.00, eye=42.00, pose=98.00, sim=0.042, gap=0.150, speed=30.24, weight=0.984},
    {family=3, yaw=6.67, eye=46.00, pose=95.00, sim=0.046, gap=0.156, speed=39.24, weight=1.002},
    {family=3, yaw=6.67, eye=50.00, pose=92.00, sim=0.034, gap=0.162, speed=48.24, weight=1.020},
    {family=3, yaw=-20.00, eye=54.00, pose=89.00, sim=0.038, gap=0.138, speed=57.24, weight=1.038},
    {family=3, yaw=33.33, eye=58.00, pose=86.00, sim=0.042, gap=0.144, speed=66.24, weight=1.056},
    {family=3, yaw=-46.67, eye=62.00, pose=83.00, sim=0.046, gap=0.150, speed=75.24, weight=1.074},
    {family=3, yaw=-46.67, eye=35.50, pose=106.00, sim=0.035, gap=0.140, speed=15.24, weight=0.955},
    {family=3, yaw=33.33, eye=39.50, pose=103.00, sim=0.039, gap=0.146, speed=24.24, weight=0.973},
    {family=3, yaw=-20.00, eye=43.50, pose=100.00, sim=0.043, gap=0.152, speed=33.24, weight=0.991},
    {family=3, yaw=6.67, eye=47.50, pose=97.00, sim=0.047, gap=0.158, speed=42.24, weight=1.009},
    {family=3, yaw=6.67, eye=51.50, pose=94.00, sim=0.035, gap=0.164, speed=51.24, weight=1.027},
    {family=3, yaw=-20.00, eye=55.50, pose=91.00, sim=0.039, gap=0.140, speed=60.24, weight=1.045},
    {family=3, yaw=33.33, eye=59.50, pose=88.00, sim=0.043, gap=0.146, speed=69.24, weight=1.063},
    {family=3, yaw=-46.67, eye=63.50, pose=85.00, sim=0.047, gap=0.152, speed=78.24, weight=1.081},
    {family=3, yaw=-46.67, eye=37.00, pose=108.00, sim=0.036, gap=0.142, speed=18.24, weight=0.962},
    {family=3, yaw=33.33, eye=41.00, pose=105.00, sim=0.040, gap=0.148, speed=27.24, weight=0.980},
    {family=3, yaw=-20.00, eye=45.00, pose=102.00, sim=0.044, gap=0.154, speed=36.24, weight=0.998},
    {family=3, yaw=6.67, eye=49.00, pose=99.00, sim=0.048, gap=0.160, speed=45.24, weight=1.016},
    {family=3, yaw=6.67, eye=53.00, pose=96.00, sim=0.036, gap=0.166, speed=54.24, weight=1.034},
    {family=3, yaw=-20.00, eye=57.00, pose=93.00, sim=0.040, gap=0.142, speed=63.24, weight=1.052},
    {family=3, yaw=33.33, eye=61.00, pose=90.00, sim=0.044, gap=0.148, speed=72.24, weight=1.070},
    {family=3, yaw=-46.67, eye=65.00, pose=87.00, sim=0.048, gap=0.154, speed=81.24, weight=1.088},
    {family=3, yaw=-46.67, eye=38.50, pose=110.00, sim=0.037, gap=0.144, speed=21.24, weight=0.969},
    {family=3, yaw=33.33, eye=42.50, pose=107.00, sim=0.041, gap=0.150, speed=30.24, weight=0.987},
    {family=3, yaw=-20.00, eye=46.50, pose=104.00, sim=0.045, gap=0.156, speed=39.24, weight=1.005},
    {family=3, yaw=6.67, eye=50.50, pose=101.00, sim=0.049, gap=0.162, speed=48.24, weight=1.023},
    {family=3, yaw=6.67, eye=54.50, pose=98.00, sim=0.037, gap=0.168, speed=57.24, weight=1.041},
    {family=3, yaw=-20.00, eye=58.50, pose=95.00, sim=0.041, gap=0.144, speed=66.24, weight=1.059},
    {family=3, yaw=33.33, eye=62.50, pose=92.00, sim=0.045, gap=0.150, speed=75.24, weight=1.077},
    {family=3, yaw=-46.67, eye=66.50, pose=89.00, sim=0.049, gap=0.156, speed=84.24, weight=1.095},
    {family=4, yaw=-32.67, eye=8.00, pose=52.00, sim=0.040, gap=0.175, speed=0.10, weight=0.700},
    {family=4, yaw=23.33, eye=12.00, pose=49.00, sim=0.044, gap=0.181, speed=9.10, weight=0.718},
    {family=4, yaw=-14.00, eye=16.00, pose=46.00, sim=0.048, gap=0.187, speed=18.10, weight=0.736},
    {family=4, yaw=4.67, eye=20.00, pose=43.00, sim=0.052, gap=0.193, speed=27.10, weight=0.754},
    {family=4, yaw=4.67, eye=24.00, pose=40.00, sim=0.040, gap=0.199, speed=36.10, weight=0.772},
    {family=4, yaw=-14.00, eye=28.00, pose=37.00, sim=0.044, gap=0.175, speed=45.10, weight=0.790},
    {family=4, yaw=23.33, eye=32.00, pose=34.00, sim=0.048, gap=0.181, speed=54.10, weight=0.808},
    {family=4, yaw=-32.67, eye=36.00, pose=31.00, sim=0.052, gap=0.187, speed=63.10, weight=0.826},
    {family=4, yaw=-32.67, eye=9.50, pose=54.00, sim=0.041, gap=0.177, speed=3.10, weight=0.707},
    {family=4, yaw=23.33, eye=13.50, pose=51.00, sim=0.045, gap=0.183, speed=12.10, weight=0.725},
    {family=4, yaw=-14.00, eye=17.50, pose=48.00, sim=0.049, gap=0.189, speed=21.10, weight=0.743},
    {family=4, yaw=4.67, eye=21.50, pose=45.00, sim=0.053, gap=0.195, speed=30.10, weight=0.761},
    {family=4, yaw=4.67, eye=25.50, pose=42.00, sim=0.041, gap=0.201, speed=39.10, weight=0.779},
    {family=4, yaw=-14.00, eye=29.50, pose=39.00, sim=0.045, gap=0.177, speed=48.10, weight=0.797},
    {family=4, yaw=23.33, eye=33.50, pose=36.00, sim=0.049, gap=0.183, speed=57.10, weight=0.815},
    {family=4, yaw=-32.67, eye=37.50, pose=33.00, sim=0.053, gap=0.189, speed=66.10, weight=0.833},
    {family=4, yaw=-32.67, eye=11.00, pose=56.00, sim=0.042, gap=0.179, speed=6.10, weight=0.714},
    {family=4, yaw=23.33, eye=15.00, pose=53.00, sim=0.046, gap=0.185, speed=15.10, weight=0.732},
    {family=4, yaw=-14.00, eye=19.00, pose=50.00, sim=0.050, gap=0.191, speed=24.10, weight=0.750},
    {family=4, yaw=4.67, eye=23.00, pose=47.00, sim=0.054, gap=0.197, speed=33.10, weight=0.768},
    {family=4, yaw=4.67, eye=27.00, pose=44.00, sim=0.042, gap=0.203, speed=42.10, weight=0.786},
    {family=4, yaw=-14.00, eye=31.00, pose=41.00, sim=0.046, gap=0.179, speed=51.10, weight=0.804},
    {family=4, yaw=23.33, eye=35.00, pose=38.00, sim=0.050, gap=0.185, speed=60.10, weight=0.822},
    {family=4, yaw=-32.67, eye=39.00, pose=35.00, sim=0.054, gap=0.191, speed=69.10, weight=0.840},
    {family=4, yaw=-32.67, eye=12.50, pose=58.00, sim=0.043, gap=0.181, speed=9.10, weight=0.721},
    {family=4, yaw=23.33, eye=16.50, pose=55.00, sim=0.047, gap=0.187, speed=18.10, weight=0.739},
    {family=4, yaw=-14.00, eye=20.50, pose=52.00, sim=0.051, gap=0.193, speed=27.10, weight=0.757},
    {family=4, yaw=4.67, eye=24.50, pose=49.00, sim=0.055, gap=0.199, speed=36.10, weight=0.775},
    {family=4, yaw=4.67, eye=28.50, pose=46.00, sim=0.043, gap=0.205, speed=45.10, weight=0.793},
    {family=4, yaw=-14.00, eye=32.50, pose=43.00, sim=0.047, gap=0.181, speed=54.10, weight=0.811},
    {family=4, yaw=23.33, eye=36.50, pose=40.00, sim=0.051, gap=0.187, speed=63.10, weight=0.829},
    {family=4, yaw=-32.67, eye=40.50, pose=37.00, sim=0.055, gap=0.193, speed=72.10, weight=0.847},
    {family=4, yaw=-32.67, eye=14.00, pose=60.00, sim=0.044, gap=0.183, speed=12.10, weight=0.728},
    {family=4, yaw=23.33, eye=18.00, pose=57.00, sim=0.048, gap=0.189, speed=21.10, weight=0.746},
    {family=4, yaw=-14.00, eye=22.00, pose=54.00, sim=0.052, gap=0.195, speed=30.10, weight=0.764},
    {family=4, yaw=4.67, eye=26.00, pose=51.00, sim=0.056, gap=0.201, speed=39.10, weight=0.782},
    {family=4, yaw=4.67, eye=30.00, pose=48.00, sim=0.044, gap=0.207, speed=48.10, weight=0.800},
    {family=4, yaw=-14.00, eye=34.00, pose=45.00, sim=0.048, gap=0.183, speed=57.10, weight=0.818},
    {family=4, yaw=23.33, eye=38.00, pose=42.00, sim=0.052, gap=0.189, speed=66.10, weight=0.836},
    {family=4, yaw=-32.67, eye=42.00, pose=39.00, sim=0.056, gap=0.195, speed=75.10, weight=0.854},
    {family=4, yaw=-32.67, eye=15.50, pose=62.00, sim=0.045, gap=0.185, speed=15.10, weight=0.735},
    {family=4, yaw=23.33, eye=19.50, pose=59.00, sim=0.049, gap=0.191, speed=24.10, weight=0.753},
    {family=4, yaw=-14.00, eye=23.50, pose=56.00, sim=0.053, gap=0.197, speed=33.10, weight=0.771},
    {family=4, yaw=4.67, eye=27.50, pose=53.00, sim=0.057, gap=0.203, speed=42.10, weight=0.789},
    {family=4, yaw=4.67, eye=31.50, pose=50.00, sim=0.045, gap=0.209, speed=51.10, weight=0.807},
    {family=4, yaw=-14.00, eye=35.50, pose=47.00, sim=0.049, gap=0.185, speed=60.10, weight=0.825},
    {family=4, yaw=23.33, eye=39.50, pose=44.00, sim=0.053, gap=0.191, speed=69.10, weight=0.843},
    {family=4, yaw=-32.67, eye=43.50, pose=41.00, sim=0.057, gap=0.197, speed=78.10, weight=0.861},
    {family=4, yaw=-32.67, eye=17.00, pose=64.00, sim=0.046, gap=0.187, speed=18.10, weight=0.742},
    {family=4, yaw=23.33, eye=21.00, pose=61.00, sim=0.050, gap=0.193, speed=27.10, weight=0.760},
    {family=4, yaw=-14.00, eye=25.00, pose=58.00, sim=0.054, gap=0.199, speed=36.10, weight=0.778},
    {family=4, yaw=4.67, eye=29.00, pose=55.00, sim=0.058, gap=0.205, speed=45.10, weight=0.796},
    {family=4, yaw=4.67, eye=33.00, pose=52.00, sim=0.046, gap=0.211, speed=54.10, weight=0.814},
    {family=4, yaw=-14.00, eye=37.00, pose=49.00, sim=0.050, gap=0.187, speed=63.10, weight=0.832},
    {family=4, yaw=23.33, eye=41.00, pose=46.00, sim=0.054, gap=0.193, speed=72.10, weight=0.850},
    {family=4, yaw=-32.67, eye=45.00, pose=43.00, sim=0.058, gap=0.199, speed=81.10, weight=0.868},
    {family=4, yaw=-32.67, eye=18.50, pose=66.00, sim=0.047, gap=0.189, speed=21.10, weight=0.749},
    {family=4, yaw=23.33, eye=22.50, pose=63.00, sim=0.051, gap=0.195, speed=30.10, weight=0.767},
    {family=4, yaw=-14.00, eye=26.50, pose=60.00, sim=0.055, gap=0.201, speed=39.10, weight=0.785},
    {family=4, yaw=4.67, eye=30.50, pose=57.00, sim=0.059, gap=0.207, speed=48.10, weight=0.803},
    {family=4, yaw=4.67, eye=34.50, pose=54.00, sim=0.047, gap=0.213, speed=57.10, weight=0.821},
    {family=4, yaw=-14.00, eye=38.50, pose=51.00, sim=0.051, gap=0.189, speed=66.10, weight=0.839},
    {family=4, yaw=23.33, eye=42.50, pose=48.00, sim=0.055, gap=0.195, speed=75.10, weight=0.857},
    {family=4, yaw=-32.67, eye=46.50, pose=45.00, sim=0.059, gap=0.201, speed=84.10, weight=0.875},
    {family=5, yaw=-43.56, eye=20.00, pose=82.00, sim=0.028, gap=0.145, speed=0.18, weight=0.880},
    {family=5, yaw=31.11, eye=24.00, pose=79.00, sim=0.032, gap=0.151, speed=9.18, weight=0.898},
    {family=5, yaw=-18.67, eye=28.00, pose=76.00, sim=0.036, gap=0.157, speed=18.18, weight=0.916},
    {family=5, yaw=6.22, eye=32.00, pose=73.00, sim=0.040, gap=0.163, speed=27.18, weight=0.934},
    {family=5, yaw=6.22, eye=36.00, pose=70.00, sim=0.028, gap=0.169, speed=36.18, weight=0.952},
    {family=5, yaw=-18.67, eye=40.00, pose=67.00, sim=0.032, gap=0.145, speed=45.18, weight=0.970},
    {family=5, yaw=31.11, eye=44.00, pose=64.00, sim=0.036, gap=0.151, speed=54.18, weight=0.988},
    {family=5, yaw=-43.56, eye=48.00, pose=61.00, sim=0.040, gap=0.157, speed=63.18, weight=1.006},
    {family=5, yaw=-43.56, eye=21.50, pose=84.00, sim=0.029, gap=0.147, speed=3.18, weight=0.887},
    {family=5, yaw=31.11, eye=25.50, pose=81.00, sim=0.033, gap=0.153, speed=12.18, weight=0.905},
    {family=5, yaw=-18.67, eye=29.50, pose=78.00, sim=0.037, gap=0.159, speed=21.18, weight=0.923},
    {family=5, yaw=6.22, eye=33.50, pose=75.00, sim=0.041, gap=0.165, speed=30.18, weight=0.941},
    {family=5, yaw=6.22, eye=37.50, pose=72.00, sim=0.029, gap=0.171, speed=39.18, weight=0.959},
    {family=5, yaw=-18.67, eye=41.50, pose=69.00, sim=0.033, gap=0.147, speed=48.18, weight=0.977},
    {family=5, yaw=31.11, eye=45.50, pose=66.00, sim=0.037, gap=0.153, speed=57.18, weight=0.995},
    {family=5, yaw=-43.56, eye=49.50, pose=63.00, sim=0.041, gap=0.159, speed=66.18, weight=1.013},
    {family=5, yaw=-43.56, eye=23.00, pose=86.00, sim=0.030, gap=0.149, speed=6.18, weight=0.894},
    {family=5, yaw=31.11, eye=27.00, pose=83.00, sim=0.034, gap=0.155, speed=15.18, weight=0.912},
    {family=5, yaw=-18.67, eye=31.00, pose=80.00, sim=0.038, gap=0.161, speed=24.18, weight=0.930},
    {family=5, yaw=6.22, eye=35.00, pose=77.00, sim=0.042, gap=0.167, speed=33.18, weight=0.948},
    {family=5, yaw=6.22, eye=39.00, pose=74.00, sim=0.030, gap=0.173, speed=42.18, weight=0.966},
    {family=5, yaw=-18.67, eye=43.00, pose=71.00, sim=0.034, gap=0.149, speed=51.18, weight=0.984},
    {family=5, yaw=31.11, eye=47.00, pose=68.00, sim=0.038, gap=0.155, speed=60.18, weight=1.002},
    {family=5, yaw=-43.56, eye=51.00, pose=65.00, sim=0.042, gap=0.161, speed=69.18, weight=1.020},
    {family=5, yaw=-43.56, eye=24.50, pose=88.00, sim=0.031, gap=0.151, speed=9.18, weight=0.901},
    {family=5, yaw=31.11, eye=28.50, pose=85.00, sim=0.035, gap=0.157, speed=18.18, weight=0.919},
    {family=5, yaw=-18.67, eye=32.50, pose=82.00, sim=0.039, gap=0.163, speed=27.18, weight=0.937},
    {family=5, yaw=6.22, eye=36.50, pose=79.00, sim=0.043, gap=0.169, speed=36.18, weight=0.955},
    {family=5, yaw=6.22, eye=40.50, pose=76.00, sim=0.031, gap=0.175, speed=45.18, weight=0.973},
    {family=5, yaw=-18.67, eye=44.50, pose=73.00, sim=0.035, gap=0.151, speed=54.18, weight=0.991},
    {family=5, yaw=31.11, eye=48.50, pose=70.00, sim=0.039, gap=0.157, speed=63.18, weight=1.009},
    {family=5, yaw=-43.56, eye=52.50, pose=67.00, sim=0.043, gap=0.163, speed=72.18, weight=1.027},
    {family=5, yaw=-43.56, eye=26.00, pose=90.00, sim=0.032, gap=0.153, speed=12.18, weight=0.908},
    {family=5, yaw=31.11, eye=30.00, pose=87.00, sim=0.036, gap=0.159, speed=21.18, weight=0.926},
    {family=5, yaw=-18.67, eye=34.00, pose=84.00, sim=0.040, gap=0.165, speed=30.18, weight=0.944},
    {family=5, yaw=6.22, eye=38.00, pose=81.00, sim=0.044, gap=0.171, speed=39.18, weight=0.962},
    {family=5, yaw=6.22, eye=42.00, pose=78.00, sim=0.032, gap=0.177, speed=48.18, weight=0.980},
    {family=5, yaw=-18.67, eye=46.00, pose=75.00, sim=0.036, gap=0.153, speed=57.18, weight=0.998},
    {family=5, yaw=31.11, eye=50.00, pose=72.00, sim=0.040, gap=0.159, speed=66.18, weight=1.016},
    {family=5, yaw=-43.56, eye=54.00, pose=69.00, sim=0.044, gap=0.165, speed=75.18, weight=1.034},
    {family=5, yaw=-43.56, eye=27.50, pose=92.00, sim=0.033, gap=0.155, speed=15.18, weight=0.915},
    {family=5, yaw=31.11, eye=31.50, pose=89.00, sim=0.037, gap=0.161, speed=24.18, weight=0.933},
    {family=5, yaw=-18.67, eye=35.50, pose=86.00, sim=0.041, gap=0.167, speed=33.18, weight=0.951},
    {family=5, yaw=6.22, eye=39.50, pose=83.00, sim=0.045, gap=0.173, speed=42.18, weight=0.969},
    {family=5, yaw=6.22, eye=43.50, pose=80.00, sim=0.033, gap=0.179, speed=51.18, weight=0.987},
    {family=5, yaw=-18.67, eye=47.50, pose=77.00, sim=0.037, gap=0.155, speed=60.18, weight=1.005},
    {family=5, yaw=31.11, eye=51.50, pose=74.00, sim=0.041, gap=0.161, speed=69.18, weight=1.023},
    {family=5, yaw=-43.56, eye=55.50, pose=71.00, sim=0.045, gap=0.167, speed=78.18, weight=1.041},
    {family=5, yaw=-43.56, eye=29.00, pose=94.00, sim=0.034, gap=0.157, speed=18.18, weight=0.922},
    {family=5, yaw=31.11, eye=33.00, pose=91.00, sim=0.038, gap=0.163, speed=27.18, weight=0.940},
    {family=5, yaw=-18.67, eye=37.00, pose=88.00, sim=0.042, gap=0.169, speed=36.18, weight=0.958},
    {family=5, yaw=6.22, eye=41.00, pose=85.00, sim=0.046, gap=0.175, speed=45.18, weight=0.976},
    {family=5, yaw=6.22, eye=45.00, pose=82.00, sim=0.034, gap=0.181, speed=54.18, weight=0.994},
    {family=5, yaw=-18.67, eye=49.00, pose=79.00, sim=0.038, gap=0.157, speed=63.18, weight=1.012},
    {family=5, yaw=31.11, eye=53.00, pose=76.00, sim=0.042, gap=0.163, speed=72.18, weight=1.030},
    {family=5, yaw=-43.56, eye=57.00, pose=73.00, sim=0.046, gap=0.169, speed=81.18, weight=1.048},
    {family=5, yaw=-43.56, eye=30.50, pose=96.00, sim=0.035, gap=0.159, speed=21.18, weight=0.929},
    {family=5, yaw=31.11, eye=34.50, pose=93.00, sim=0.039, gap=0.165, speed=30.18, weight=0.947},
    {family=5, yaw=-18.67, eye=38.50, pose=90.00, sim=0.043, gap=0.171, speed=39.18, weight=0.965},
    {family=5, yaw=6.22, eye=42.50, pose=87.00, sim=0.047, gap=0.177, speed=48.18, weight=0.983},
    {family=5, yaw=6.22, eye=46.50, pose=84.00, sim=0.035, gap=0.183, speed=57.18, weight=1.001},
    {family=5, yaw=-18.67, eye=50.50, pose=81.00, sim=0.039, gap=0.159, speed=66.18, weight=1.019},
    {family=5, yaw=31.11, eye=54.50, pose=78.00, sim=0.043, gap=0.165, speed=75.18, weight=1.037},
    {family=5, yaw=-43.56, eye=58.50, pose=75.00, sim=0.047, gap=0.171, speed=84.18, weight=1.055},
    {family=6, yaw=-37.33, eye=14.00, pose=72.00, sim=0.018, gap=0.088, speed=0.12, weight=0.760},
    {family=6, yaw=26.67, eye=18.00, pose=69.00, sim=0.022, gap=0.094, speed=9.12, weight=0.778},
    {family=6, yaw=-16.00, eye=22.00, pose=66.00, sim=0.026, gap=0.100, speed=18.12, weight=0.796},
    {family=6, yaw=5.33, eye=26.00, pose=63.00, sim=0.030, gap=0.106, speed=27.12, weight=0.814},
    {family=6, yaw=5.33, eye=30.00, pose=60.00, sim=0.018, gap=0.112, speed=36.12, weight=0.832},
    {family=6, yaw=-16.00, eye=34.00, pose=57.00, sim=0.022, gap=0.088, speed=45.12, weight=0.850},
    {family=6, yaw=26.67, eye=38.00, pose=54.00, sim=0.026, gap=0.094, speed=54.12, weight=0.868},
    {family=6, yaw=-37.33, eye=42.00, pose=51.00, sim=0.030, gap=0.100, speed=63.12, weight=0.886},
    {family=6, yaw=-37.33, eye=15.50, pose=74.00, sim=0.019, gap=0.090, speed=3.12, weight=0.767},
    {family=6, yaw=26.67, eye=19.50, pose=71.00, sim=0.023, gap=0.096, speed=12.12, weight=0.785},
    {family=6, yaw=-16.00, eye=23.50, pose=68.00, sim=0.027, gap=0.102, speed=21.12, weight=0.803},
    {family=6, yaw=5.33, eye=27.50, pose=65.00, sim=0.031, gap=0.108, speed=30.12, weight=0.821},
    {family=6, yaw=5.33, eye=31.50, pose=62.00, sim=0.019, gap=0.114, speed=39.12, weight=0.839},
    {family=6, yaw=-16.00, eye=35.50, pose=59.00, sim=0.023, gap=0.090, speed=48.12, weight=0.857},
    {family=6, yaw=26.67, eye=39.50, pose=56.00, sim=0.027, gap=0.096, speed=57.12, weight=0.875},
    {family=6, yaw=-37.33, eye=43.50, pose=53.00, sim=0.031, gap=0.102, speed=66.12, weight=0.893},
    {family=6, yaw=-37.33, eye=17.00, pose=76.00, sim=0.020, gap=0.092, speed=6.12, weight=0.774},
    {family=6, yaw=26.67, eye=21.00, pose=73.00, sim=0.024, gap=0.098, speed=15.12, weight=0.792},
    {family=6, yaw=-16.00, eye=25.00, pose=70.00, sim=0.028, gap=0.104, speed=24.12, weight=0.810},
    {family=6, yaw=5.33, eye=29.00, pose=67.00, sim=0.032, gap=0.110, speed=33.12, weight=0.828},
    {family=6, yaw=5.33, eye=33.00, pose=64.00, sim=0.020, gap=0.116, speed=42.12, weight=0.846},
    {family=6, yaw=-16.00, eye=37.00, pose=61.00, sim=0.024, gap=0.092, speed=51.12, weight=0.864},
    {family=6, yaw=26.67, eye=41.00, pose=58.00, sim=0.028, gap=0.098, speed=60.12, weight=0.882},
    {family=6, yaw=-37.33, eye=45.00, pose=55.00, sim=0.032, gap=0.104, speed=69.12, weight=0.900},
    {family=6, yaw=-37.33, eye=18.50, pose=78.00, sim=0.021, gap=0.094, speed=9.12, weight=0.781},
    {family=6, yaw=26.67, eye=22.50, pose=75.00, sim=0.025, gap=0.100, speed=18.12, weight=0.799},
    {family=6, yaw=-16.00, eye=26.50, pose=72.00, sim=0.029, gap=0.106, speed=27.12, weight=0.817},
    {family=6, yaw=5.33, eye=30.50, pose=69.00, sim=0.033, gap=0.112, speed=36.12, weight=0.835},
    {family=6, yaw=5.33, eye=34.50, pose=66.00, sim=0.021, gap=0.118, speed=45.12, weight=0.853},
    {family=6, yaw=-16.00, eye=38.50, pose=63.00, sim=0.025, gap=0.094, speed=54.12, weight=0.871},
    {family=6, yaw=26.67, eye=42.50, pose=60.00, sim=0.029, gap=0.100, speed=63.12, weight=0.889},
    {family=6, yaw=-37.33, eye=46.50, pose=57.00, sim=0.033, gap=0.106, speed=72.12, weight=0.907},
    {family=6, yaw=-37.33, eye=20.00, pose=80.00, sim=0.022, gap=0.096, speed=12.12, weight=0.788},
    {family=6, yaw=26.67, eye=24.00, pose=77.00, sim=0.026, gap=0.102, speed=21.12, weight=0.806},
    {family=6, yaw=-16.00, eye=28.00, pose=74.00, sim=0.030, gap=0.108, speed=30.12, weight=0.824},
    {family=6, yaw=5.33, eye=32.00, pose=71.00, sim=0.034, gap=0.114, speed=39.12, weight=0.842},
    {family=6, yaw=5.33, eye=36.00, pose=68.00, sim=0.022, gap=0.120, speed=48.12, weight=0.860},
    {family=6, yaw=-16.00, eye=40.00, pose=65.00, sim=0.026, gap=0.096, speed=57.12, weight=0.878},
    {family=6, yaw=26.67, eye=44.00, pose=62.00, sim=0.030, gap=0.102, speed=66.12, weight=0.896},
    {family=6, yaw=-37.33, eye=48.00, pose=59.00, sim=0.034, gap=0.108, speed=75.12, weight=0.914},
    {family=6, yaw=-37.33, eye=21.50, pose=82.00, sim=0.023, gap=0.098, speed=15.12, weight=0.795},
    {family=6, yaw=26.67, eye=25.50, pose=79.00, sim=0.027, gap=0.104, speed=24.12, weight=0.813},
    {family=6, yaw=-16.00, eye=29.50, pose=76.00, sim=0.031, gap=0.110, speed=33.12, weight=0.831},
    {family=6, yaw=5.33, eye=33.50, pose=73.00, sim=0.035, gap=0.116, speed=42.12, weight=0.849},
    {family=6, yaw=5.33, eye=37.50, pose=70.00, sim=0.023, gap=0.122, speed=51.12, weight=0.867},
    {family=6, yaw=-16.00, eye=41.50, pose=67.00, sim=0.027, gap=0.098, speed=60.12, weight=0.885},
    {family=6, yaw=26.67, eye=45.50, pose=64.00, sim=0.031, gap=0.104, speed=69.12, weight=0.903},
    {family=6, yaw=-37.33, eye=49.50, pose=61.00, sim=0.035, gap=0.110, speed=78.12, weight=0.921},
    {family=6, yaw=-37.33, eye=23.00, pose=84.00, sim=0.024, gap=0.100, speed=18.12, weight=0.802},
    {family=6, yaw=26.67, eye=27.00, pose=81.00, sim=0.028, gap=0.106, speed=27.12, weight=0.820},
    {family=6, yaw=-16.00, eye=31.00, pose=78.00, sim=0.032, gap=0.112, speed=36.12, weight=0.838},
    {family=6, yaw=5.33, eye=35.00, pose=75.00, sim=0.036, gap=0.118, speed=45.12, weight=0.856},
    {family=6, yaw=5.33, eye=39.00, pose=72.00, sim=0.024, gap=0.124, speed=54.12, weight=0.874},
    {family=6, yaw=-16.00, eye=43.00, pose=69.00, sim=0.028, gap=0.100, speed=63.12, weight=0.892},
    {family=6, yaw=26.67, eye=47.00, pose=66.00, sim=0.032, gap=0.106, speed=72.12, weight=0.910},
    {family=6, yaw=-37.33, eye=51.00, pose=63.00, sim=0.036, gap=0.112, speed=81.12, weight=0.928},
    {family=6, yaw=-37.33, eye=24.50, pose=86.00, sim=0.025, gap=0.102, speed=21.12, weight=0.809},
    {family=6, yaw=26.67, eye=28.50, pose=83.00, sim=0.029, gap=0.108, speed=30.12, weight=0.827},
    {family=6, yaw=-16.00, eye=32.50, pose=80.00, sim=0.033, gap=0.114, speed=39.12, weight=0.845},
    {family=6, yaw=5.33, eye=36.50, pose=77.00, sim=0.037, gap=0.120, speed=48.12, weight=0.863},
    {family=6, yaw=5.33, eye=40.50, pose=74.00, sim=0.025, gap=0.126, speed=57.12, weight=0.881},
    {family=6, yaw=-16.00, eye=44.50, pose=71.00, sim=0.029, gap=0.102, speed=66.12, weight=0.899},
    {family=6, yaw=26.67, eye=48.50, pose=68.00, sim=0.033, gap=0.108, speed=75.12, weight=0.917},
    {family=6, yaw=-37.33, eye=52.50, pose=65.00, sim=0.037, gap=0.114, speed=84.12, weight=0.935},
    {family=7, yaw=-28.00, eye=6.00, pose=40.00, sim=0.022, gap=0.108, speed=0.08, weight=0.660},
    {family=7, yaw=20.00, eye=10.00, pose=37.00, sim=0.026, gap=0.114, speed=9.08, weight=0.678},
    {family=7, yaw=-12.00, eye=14.00, pose=34.00, sim=0.030, gap=0.120, speed=18.08, weight=0.696},
    {family=7, yaw=4.00, eye=18.00, pose=31.00, sim=0.034, gap=0.126, speed=27.08, weight=0.714},
    {family=7, yaw=4.00, eye=22.00, pose=28.00, sim=0.022, gap=0.132, speed=36.08, weight=0.732},
    {family=7, yaw=-12.00, eye=26.00, pose=25.00, sim=0.026, gap=0.108, speed=45.08, weight=0.750},
    {family=7, yaw=20.00, eye=30.00, pose=22.00, sim=0.030, gap=0.114, speed=54.08, weight=0.768},
    {family=7, yaw=-28.00, eye=34.00, pose=19.00, sim=0.034, gap=0.120, speed=63.08, weight=0.786},
    {family=7, yaw=-28.00, eye=7.50, pose=42.00, sim=0.023, gap=0.110, speed=3.08, weight=0.667},
    {family=7, yaw=20.00, eye=11.50, pose=39.00, sim=0.027, gap=0.116, speed=12.08, weight=0.685},
    {family=7, yaw=-12.00, eye=15.50, pose=36.00, sim=0.031, gap=0.122, speed=21.08, weight=0.703},
    {family=7, yaw=4.00, eye=19.50, pose=33.00, sim=0.035, gap=0.128, speed=30.08, weight=0.721},
    {family=7, yaw=4.00, eye=23.50, pose=30.00, sim=0.023, gap=0.134, speed=39.08, weight=0.739},
    {family=7, yaw=-12.00, eye=27.50, pose=27.00, sim=0.027, gap=0.110, speed=48.08, weight=0.757},
    {family=7, yaw=20.00, eye=31.50, pose=24.00, sim=0.031, gap=0.116, speed=57.08, weight=0.775},
    {family=7, yaw=-28.00, eye=35.50, pose=21.00, sim=0.035, gap=0.122, speed=66.08, weight=0.793},
    {family=7, yaw=-28.00, eye=9.00, pose=44.00, sim=0.024, gap=0.112, speed=6.08, weight=0.674},
    {family=7, yaw=20.00, eye=13.00, pose=41.00, sim=0.028, gap=0.118, speed=15.08, weight=0.692},
    {family=7, yaw=-12.00, eye=17.00, pose=38.00, sim=0.032, gap=0.124, speed=24.08, weight=0.710},
    {family=7, yaw=4.00, eye=21.00, pose=35.00, sim=0.036, gap=0.130, speed=33.08, weight=0.728},
    {family=7, yaw=4.00, eye=25.00, pose=32.00, sim=0.024, gap=0.136, speed=42.08, weight=0.746},
    {family=7, yaw=-12.00, eye=29.00, pose=29.00, sim=0.028, gap=0.112, speed=51.08, weight=0.764},
    {family=7, yaw=20.00, eye=33.00, pose=26.00, sim=0.032, gap=0.118, speed=60.08, weight=0.782},
    {family=7, yaw=-28.00, eye=37.00, pose=23.00, sim=0.036, gap=0.124, speed=69.08, weight=0.800},
    {family=7, yaw=-28.00, eye=10.50, pose=46.00, sim=0.025, gap=0.114, speed=9.08, weight=0.681},
    {family=7, yaw=20.00, eye=14.50, pose=43.00, sim=0.029, gap=0.120, speed=18.08, weight=0.699},
    {family=7, yaw=-12.00, eye=18.50, pose=40.00, sim=0.033, gap=0.126, speed=27.08, weight=0.717},
    {family=7, yaw=4.00, eye=22.50, pose=37.00, sim=0.037, gap=0.132, speed=36.08, weight=0.735},
    {family=7, yaw=4.00, eye=26.50, pose=34.00, sim=0.025, gap=0.138, speed=45.08, weight=0.753},
    {family=7, yaw=-12.00, eye=30.50, pose=31.00, sim=0.029, gap=0.114, speed=54.08, weight=0.771},
    {family=7, yaw=20.00, eye=34.50, pose=28.00, sim=0.033, gap=0.120, speed=63.08, weight=0.789},
    {family=7, yaw=-28.00, eye=38.50, pose=25.00, sim=0.037, gap=0.126, speed=72.08, weight=0.807},
    {family=7, yaw=-28.00, eye=12.00, pose=48.00, sim=0.026, gap=0.116, speed=12.08, weight=0.688},
    {family=7, yaw=20.00, eye=16.00, pose=45.00, sim=0.030, gap=0.122, speed=21.08, weight=0.706},
    {family=7, yaw=-12.00, eye=20.00, pose=42.00, sim=0.034, gap=0.128, speed=30.08, weight=0.724},
    {family=7, yaw=4.00, eye=24.00, pose=39.00, sim=0.038, gap=0.134, speed=39.08, weight=0.742},
    {family=7, yaw=4.00, eye=28.00, pose=36.00, sim=0.026, gap=0.140, speed=48.08, weight=0.760},
    {family=7, yaw=-12.00, eye=32.00, pose=33.00, sim=0.030, gap=0.116, speed=57.08, weight=0.778},
    {family=7, yaw=20.00, eye=36.00, pose=30.00, sim=0.034, gap=0.122, speed=66.08, weight=0.796},
    {family=7, yaw=-28.00, eye=40.00, pose=27.00, sim=0.038, gap=0.128, speed=75.08, weight=0.814},
    {family=7, yaw=-28.00, eye=13.50, pose=50.00, sim=0.027, gap=0.118, speed=15.08, weight=0.695},
    {family=7, yaw=20.00, eye=17.50, pose=47.00, sim=0.031, gap=0.124, speed=24.08, weight=0.713},
    {family=7, yaw=-12.00, eye=21.50, pose=44.00, sim=0.035, gap=0.130, speed=33.08, weight=0.731},
    {family=7, yaw=4.00, eye=25.50, pose=41.00, sim=0.039, gap=0.136, speed=42.08, weight=0.749},
    {family=7, yaw=4.00, eye=29.50, pose=38.00, sim=0.027, gap=0.142, speed=51.08, weight=0.767},
    {family=7, yaw=-12.00, eye=33.50, pose=35.00, sim=0.031, gap=0.118, speed=60.08, weight=0.785},
    {family=7, yaw=20.00, eye=37.50, pose=32.00, sim=0.035, gap=0.124, speed=69.08, weight=0.803},
    {family=7, yaw=-28.00, eye=41.50, pose=29.00, sim=0.039, gap=0.130, speed=78.08, weight=0.821},
    {family=7, yaw=-28.00, eye=15.00, pose=52.00, sim=0.028, gap=0.120, speed=18.08, weight=0.702},
    {family=7, yaw=20.00, eye=19.00, pose=49.00, sim=0.032, gap=0.126, speed=27.08, weight=0.720},
    {family=7, yaw=-12.00, eye=23.00, pose=46.00, sim=0.036, gap=0.132, speed=36.08, weight=0.738},
    {family=7, yaw=4.00, eye=27.00, pose=43.00, sim=0.040, gap=0.138, speed=45.08, weight=0.756},
    {family=7, yaw=4.00, eye=31.00, pose=40.00, sim=0.028, gap=0.144, speed=54.08, weight=0.774},
    {family=7, yaw=-12.00, eye=35.00, pose=37.00, sim=0.032, gap=0.120, speed=63.08, weight=0.792},
    {family=7, yaw=20.00, eye=39.00, pose=34.00, sim=0.036, gap=0.126, speed=72.08, weight=0.810},
    {family=7, yaw=-28.00, eye=43.00, pose=31.00, sim=0.040, gap=0.132, speed=81.08, weight=0.828},
    {family=7, yaw=-28.00, eye=16.50, pose=54.00, sim=0.029, gap=0.122, speed=21.08, weight=0.709},
    {family=7, yaw=20.00, eye=20.50, pose=51.00, sim=0.033, gap=0.128, speed=30.08, weight=0.727},
    {family=7, yaw=-12.00, eye=24.50, pose=48.00, sim=0.037, gap=0.134, speed=39.08, weight=0.745},
    {family=7, yaw=4.00, eye=28.50, pose=45.00, sim=0.041, gap=0.140, speed=48.08, weight=0.763},
    {family=7, yaw=4.00, eye=32.50, pose=42.00, sim=0.029, gap=0.146, speed=57.08, weight=0.781},
    {family=7, yaw=-12.00, eye=36.50, pose=39.00, sim=0.033, gap=0.122, speed=66.08, weight=0.799},
    {family=7, yaw=20.00, eye=40.50, pose=36.00, sim=0.037, gap=0.128, speed=75.08, weight=0.817},
    {family=7, yaw=-28.00, eye=44.50, pose=33.00, sim=0.041, gap=0.134, speed=84.08, weight=0.835},
    {family=8, yaw=-46.67, eye=24.00, pose=90.00, sim=0.034, gap=0.160, speed=0.22, weight=0.940},
    {family=8, yaw=33.33, eye=28.00, pose=87.00, sim=0.038, gap=0.166, speed=9.22, weight=0.958},
    {family=8, yaw=-20.00, eye=32.00, pose=84.00, sim=0.042, gap=0.172, speed=18.22, weight=0.976},
    {family=8, yaw=6.67, eye=36.00, pose=81.00, sim=0.046, gap=0.178, speed=27.22, weight=0.994},
    {family=8, yaw=6.67, eye=40.00, pose=78.00, sim=0.034, gap=0.184, speed=36.22, weight=1.012},
    {family=8, yaw=-20.00, eye=44.00, pose=75.00, sim=0.038, gap=0.160, speed=45.22, weight=1.030},
    {family=8, yaw=33.33, eye=48.00, pose=72.00, sim=0.042, gap=0.166, speed=54.22, weight=1.048},
    {family=8, yaw=-46.67, eye=52.00, pose=69.00, sim=0.046, gap=0.172, speed=63.22, weight=1.066},
    {family=8, yaw=-46.67, eye=25.50, pose=92.00, sim=0.035, gap=0.162, speed=3.22, weight=0.947},
    {family=8, yaw=33.33, eye=29.50, pose=89.00, sim=0.039, gap=0.168, speed=12.22, weight=0.965},
    {family=8, yaw=-20.00, eye=33.50, pose=86.00, sim=0.043, gap=0.174, speed=21.22, weight=0.983},
    {family=8, yaw=6.67, eye=37.50, pose=83.00, sim=0.047, gap=0.180, speed=30.22, weight=1.001},
    {family=8, yaw=6.67, eye=41.50, pose=80.00, sim=0.035, gap=0.186, speed=39.22, weight=1.019},
    {family=8, yaw=-20.00, eye=45.50, pose=77.00, sim=0.039, gap=0.162, speed=48.22, weight=1.037},
    {family=8, yaw=33.33, eye=49.50, pose=74.00, sim=0.043, gap=0.168, speed=57.22, weight=1.055},
    {family=8, yaw=-46.67, eye=53.50, pose=71.00, sim=0.047, gap=0.174, speed=66.22, weight=1.073},
    {family=8, yaw=-46.67, eye=27.00, pose=94.00, sim=0.036, gap=0.164, speed=6.22, weight=0.954},
    {family=8, yaw=33.33, eye=31.00, pose=91.00, sim=0.040, gap=0.170, speed=15.22, weight=0.972},
    {family=8, yaw=-20.00, eye=35.00, pose=88.00, sim=0.044, gap=0.176, speed=24.22, weight=0.990},
    {family=8, yaw=6.67, eye=39.00, pose=85.00, sim=0.048, gap=0.182, speed=33.22, weight=1.008},
    {family=8, yaw=6.67, eye=43.00, pose=82.00, sim=0.036, gap=0.188, speed=42.22, weight=1.026},
    {family=8, yaw=-20.00, eye=47.00, pose=79.00, sim=0.040, gap=0.164, speed=51.22, weight=1.044},
    {family=8, yaw=33.33, eye=51.00, pose=76.00, sim=0.044, gap=0.170, speed=60.22, weight=1.062},
    {family=8, yaw=-46.67, eye=55.00, pose=73.00, sim=0.048, gap=0.176, speed=69.22, weight=1.080},
    {family=8, yaw=-46.67, eye=28.50, pose=96.00, sim=0.037, gap=0.166, speed=9.22, weight=0.961},
    {family=8, yaw=33.33, eye=32.50, pose=93.00, sim=0.041, gap=0.172, speed=18.22, weight=0.979},
    {family=8, yaw=-20.00, eye=36.50, pose=90.00, sim=0.045, gap=0.178, speed=27.22, weight=0.997},
    {family=8, yaw=6.67, eye=40.50, pose=87.00, sim=0.049, gap=0.184, speed=36.22, weight=1.015},
    {family=8, yaw=6.67, eye=44.50, pose=84.00, sim=0.037, gap=0.190, speed=45.22, weight=1.033},
    {family=8, yaw=-20.00, eye=48.50, pose=81.00, sim=0.041, gap=0.166, speed=54.22, weight=1.051},
    {family=8, yaw=33.33, eye=52.50, pose=78.00, sim=0.045, gap=0.172, speed=63.22, weight=1.069},
    {family=8, yaw=-46.67, eye=56.50, pose=75.00, sim=0.049, gap=0.178, speed=72.22, weight=1.087},
    {family=8, yaw=-46.67, eye=30.00, pose=98.00, sim=0.038, gap=0.168, speed=12.22, weight=0.968},
    {family=8, yaw=33.33, eye=34.00, pose=95.00, sim=0.042, gap=0.174, speed=21.22, weight=0.986},
    {family=8, yaw=-20.00, eye=38.00, pose=92.00, sim=0.046, gap=0.180, speed=30.22, weight=1.004},
    {family=8, yaw=6.67, eye=42.00, pose=89.00, sim=0.050, gap=0.186, speed=39.22, weight=1.022},
    {family=8, yaw=6.67, eye=46.00, pose=86.00, sim=0.038, gap=0.192, speed=48.22, weight=1.040},
    {family=8, yaw=-20.00, eye=50.00, pose=83.00, sim=0.042, gap=0.168, speed=57.22, weight=1.058},
    {family=8, yaw=33.33, eye=54.00, pose=80.00, sim=0.046, gap=0.174, speed=66.22, weight=1.076},
    {family=8, yaw=-46.67, eye=58.00, pose=77.00, sim=0.050, gap=0.180, speed=75.22, weight=1.094},
    {family=8, yaw=-46.67, eye=31.50, pose=100.00, sim=0.039, gap=0.170, speed=15.22, weight=0.975},
    {family=8, yaw=33.33, eye=35.50, pose=97.00, sim=0.043, gap=0.176, speed=24.22, weight=0.993},
    {family=8, yaw=-20.00, eye=39.50, pose=94.00, sim=0.047, gap=0.182, speed=33.22, weight=1.011},
    {family=8, yaw=6.67, eye=43.50, pose=91.00, sim=0.051, gap=0.188, speed=42.22, weight=1.029},
    {family=8, yaw=6.67, eye=47.50, pose=88.00, sim=0.039, gap=0.194, speed=51.22, weight=1.047},
    {family=8, yaw=-20.00, eye=51.50, pose=85.00, sim=0.043, gap=0.170, speed=60.22, weight=1.065},
    {family=8, yaw=33.33, eye=55.50, pose=82.00, sim=0.047, gap=0.176, speed=69.22, weight=1.083},
    {family=8, yaw=-46.67, eye=59.50, pose=79.00, sim=0.051, gap=0.182, speed=78.22, weight=1.101},
    {family=8, yaw=-46.67, eye=33.00, pose=102.00, sim=0.040, gap=0.172, speed=18.22, weight=0.982},
    {family=8, yaw=33.33, eye=37.00, pose=99.00, sim=0.044, gap=0.178, speed=27.22, weight=1.000},
    {family=8, yaw=-20.00, eye=41.00, pose=96.00, sim=0.048, gap=0.184, speed=36.22, weight=1.018},
    {family=8, yaw=6.67, eye=45.00, pose=93.00, sim=0.052, gap=0.190, speed=45.22, weight=1.036},
    {family=8, yaw=6.67, eye=49.00, pose=90.00, sim=0.040, gap=0.196, speed=54.22, weight=1.054},
    {family=8, yaw=-20.00, eye=53.00, pose=87.00, sim=0.044, gap=0.172, speed=63.22, weight=1.072},
    {family=8, yaw=33.33, eye=57.00, pose=84.00, sim=0.048, gap=0.178, speed=72.22, weight=1.090},
    {family=8, yaw=-46.67, eye=61.00, pose=81.00, sim=0.052, gap=0.184, speed=81.22, weight=1.108},
    {family=8, yaw=-46.67, eye=34.50, pose=104.00, sim=0.041, gap=0.174, speed=21.22, weight=0.989},
    {family=8, yaw=33.33, eye=38.50, pose=101.00, sim=0.045, gap=0.180, speed=30.22, weight=1.007},
    {family=8, yaw=-20.00, eye=42.50, pose=98.00, sim=0.049, gap=0.186, speed=39.22, weight=1.025},
    {family=8, yaw=6.67, eye=46.50, pose=95.00, sim=0.053, gap=0.192, speed=48.22, weight=1.043},
    {family=8, yaw=6.67, eye=50.50, pose=92.00, sim=0.041, gap=0.198, speed=57.22, weight=1.061},
    {family=8, yaw=-20.00, eye=54.50, pose=89.00, sim=0.045, gap=0.174, speed=66.22, weight=1.079},
    {family=8, yaw=33.33, eye=58.50, pose=86.00, sim=0.049, gap=0.180, speed=75.22, weight=1.097},
    {family=8, yaw=-46.67, eye=62.50, pose=83.00, sim=0.053, gap=0.186, speed=84.22, weight=1.115},
    }

    local family_names = {
        [1] = 'defensive burst',
        [2] = 'shifted pose',
        [3] = 'flick flip',
        [4] = 'low update',
        [5] = 'breaker transition',
        [6] = 'shift recovery',
        [7] = 'micro shift',
        [8] = 'defensive swap',
    }

    local records = {}
    local originals = {}
    local shots = {}
    local tick_interval = globals.tickinterval()

    local function clamp(value, low, high)
        return math.max(low, math.min(high, value))
    end

    local function angle_delta(current, previous)
        local delta = current - previous
        while delta > 180 do delta = delta - 360 end
        while delta < -180 do delta = delta + 360 end
        return delta
    end

    local function sign(value)
        if value > 0 then return 1 end
        if value < 0 then return -1 end
        return 0
    end

    local function velocity(entity_index)
        local vx = entity.get_prop(entity_index, 'm_vecVelocity[0]') or 0
        local vy = entity.get_prop(entity_index, 'm_vecVelocity[1]') or 0
        return math.sqrt(vx * vx + vy * vy)
    end

    local function sample_record(entity_index)
        local simtime = select(1, entity.get_simtime(entity_index))
        local eye_yaw = select(2, entity.get_prop(entity_index, 'm_angEyeAngles'))
        if not simtime or not eye_yaw then return nil end

        local record = records[entity_index]
        if not record then
            record = {
                samples = {},
                misses = 0,
                hits = 0,
                last_simtime = nil,
                last_realtime = nil,
                last_eye = nil,
                last_pose = nil,
                side = 0,
                family = 0,
                confidence = 0,
                resolved_yaw = 0,
                profile_index = 0,
                locked_profile = 0,
                lock_until = 0,
                profile_bias = {},
                family_bias = {},
                last_miss_profile = 0,
            }
            records[entity_index] = record
        end

        if record.last_simtime == simtime then
            return record
        end

        local pose_value = entity.get_prop(entity_index, 'm_flPoseParameter', 11) or 0.5
        local pose_yaw = pose_value * 120 - 60
        local animstate = entity.get_animstate(entity_index)
        local feet_yaw = animstate and animstate.goal_feet_yaw or eye_yaw
        local sim_delta = record.last_simtime and math.abs(simtime - record.last_simtime) or 0
        local now = globals.realtime()
        local update_gap = record.last_realtime and math.abs(now - record.last_realtime) or 0
        local eye_delta = record.last_eye and angle_delta(eye_yaw, record.last_eye) or 0
        local pose_delta = record.last_pose and pose_yaw - record.last_pose or 0
        local speed = velocity(entity_index)

        local sample = {
            eye = eye_yaw,
            pose = pose_yaw,
            feet = feet_yaw,
            sim = sim_delta,
            gap = update_gap,
            eye_delta = eye_delta,
            pose_delta = pose_delta,
            speed = speed,
            defensive = sim_delta >= 0.028 or update_gap >= 0.050,
        }
        record.samples[#record.samples + 1] = sample
        if #record.samples > 24 then table.remove(record.samples, 1) end

        if math.abs(eye_delta) >= 8 then
            record.side = sign(eye_delta)
        elseif math.abs(pose_yaw) >= 4 then
            record.side = sign(pose_yaw)
        elseif record.side == 0 then
            record.side = 1
        end

        record.last_simtime = simtime
        record.last_realtime = now
        record.last_eye = eye_yaw
        record.last_pose = pose_yaw
        return record
    end

    local function score_profile(profile, record, sample)
        local eye_error = math.abs(math.abs(sample.eye_delta) - profile.eye) / 96
        local pose_error = math.abs(math.abs(sample.pose_delta) - profile.pose) / 96
        local sim_error = math.abs(sample.sim - profile.sim) / 0.20
        local gap_error = math.abs(sample.gap - profile.gap) / 0.24
        local speed_error = math.abs(sample.speed - profile.speed) / 180
        local defensive_bonus = sample.defensive and 0.34 or 0
        local miss_bonus = math.min(0.24, record.misses * 0.035)
        local hit_penalty = math.min(0.18, record.hits * 0.02)
        return profile.weight + defensive_bonus + miss_bonus - hit_penalty - (eye_error * 0.28 + pose_error * 0.18 + sim_error * 0.22 + gap_error * 0.20 + speed_error * 0.12)
    end

    local function choose_profile(record)
        local sample = record.samples[#record.samples]
        if not sample then return nil end

        local best_profile, best_score, best_index = nil, -999, 0
        local now = globals.realtime()
        for i = 1, #profiles do
            local profile = profiles[i]
            local learned_bias = record.profile_bias[i] or 0
            local family_bias = record.family_bias[profile.family] or 0
            local lock_bonus = record.locked_profile == i and now < record.lock_until and 1.35 or 0
            local recent_miss_penalty = record.last_miss_profile == i and 1.80 or 0
            local score = score_profile(profile, record, sample) + learned_bias + family_bias + lock_bonus - recent_miss_penalty
            if score > best_score then
                best_score = score
                best_profile = profile
                best_index = i
            end
        end
        return best_profile, best_score, best_index
    end

    local function apply_props(entity_index, record)
        local profile, score, profile_index = choose_profile(record)
        if not profile then return end
        local sample = record.samples[#record.samples]
        local side = record.side ~= 0 and record.side or sign(profile.yaw)
        local correction = clamp(side * math.abs(profile.yaw), -60, 60)
        local feet = sample.eye + correction
        local pose = clamp((correction + 60) / 120, 0, 1)
        local confidence = clamp((score + 0.5) / 1.7, 0, 1)

        if not originals[entity_index] then
            originals[entity_index] = {
                pose = entity.get_prop(entity_index, 'm_flPoseParameter', 11),
                lby = entity.get_prop(entity_index, 'm_flLowerBodyYawTarget'),
            }
        end

        pcall(entity.set_prop, entity_index, 'm_flPoseParameter', pose, 11)
        pcall(entity.set_prop, entity_index, 'm_flLowerBodyYawTarget', feet)

        record.family = profile.family
        record.profile_index = profile_index
        record.confidence = confidence
        record.resolved_yaw = correction
    end

    local function restore_props()
        for entity_index, original in pairs(originals) do
            if entity.is_alive(entity_index) then
                if original.pose ~= nil then
                    pcall(entity.set_prop, entity_index, 'm_flPoseParameter', original.pose, 11)
                end
                if original.lby ~= nil then
                    pcall(entity.set_prop, entity_index, 'm_flLowerBodyYawTarget', original.lby)
                end
            end
        end
        originals = {}
        records = {}
        shots = {}
    end

    function extend_resolver_engine.update()
        if not lua_menu.rage.extend_resolver:get() then
            if next(originals) then restore_props() end
            return
        end

        local local_player = entity.get_local_player()
        if not local_player or not entity.is_alive(local_player) then return end
        local players = entity.get_players()
        for i = 1, #players do
            local entity_index = players[i]
            if entity.is_enemy(entity_index) and entity.is_alive(entity_index) then
                local record = sample_record(entity_index)
                if record and #record.samples >= 3 then
                    apply_props(entity_index, record)
                end
            end
        end
    end

    function extend_resolver_engine.on_fire(event)
        if not lua_menu.rage.extend_resolver:get() then return end
        shots[event.id] = {target = event.target, time = globals.realtime(), teleported = event.teleported, extrapolated = event.extrapolated}
    end

    function extend_resolver_engine.on_hit(event)
        if not lua_menu.rage.extend_resolver:get() then return end
        local shot = shots[event.id]
        local entity_index = shot and shot.target or event.target
        local record = records[entity_index]
        if record then
            record.hits = math.min(12, record.hits + 1)
            record.misses = math.max(0, record.misses - 1)
            if record.profile_index > 0 then
                record.profile_bias[record.profile_index] = math.min(3.50, (record.profile_bias[record.profile_index] or 0) + 0.85)
                record.family_bias[record.family] = math.min(1.75, (record.family_bias[record.family] or 0) + 0.22)
                record.locked_profile = record.profile_index
                record.lock_until = globals.realtime() + 1.35
                record.last_miss_profile = 0
            end
        end
        shots[event.id] = nil
    end

    function extend_resolver_engine.on_miss(event)
        if not lua_menu.rage.extend_resolver:get() or event.reason ~= '?' then return end
        local shot = shots[event.id]
        local entity_index = shot and shot.target or event.target
        local record = records[entity_index]
        if record then
            record.misses = math.min(12, record.misses + 1)
            record.hits = math.max(0, record.hits - 1)
            record.side = record.side == 0 and -1 or -record.side
            if record.profile_index > 0 then
                record.profile_bias[record.profile_index] = math.max(-4.00, (record.profile_bias[record.profile_index] or 0) - 1.35)
                record.family_bias[record.family] = math.max(-2.00, (record.family_bias[record.family] or 0) - 0.35)
                record.last_miss_profile = record.profile_index
                record.locked_profile = 0
                record.lock_until = 0
            end
        end
        shots[event.id] = nil
    end

    function extend_resolver_engine.info(entity_index)
        local record = records[entity_index]
        if not record then return nil end
        return family_names[record.family] or 'collecting', record.confidence, record.resolved_yaw
    end

    defer(restore_props)
end

local unsafe_charge = {} do 
    local buffer = libs.ffi.new("char[?]", 0x1D)
    local ogbytes = libs.ffi.new("char[?]", 0x1D)
    local ptr = libs.ffi.cast("char*", 0x433AC04B)
    libs.ffi.copy(ogbytes, ptr, 0x1D)
    libs.ffi.copy(buffer, ogbytes, 0x1D)
    libs.ffi.fill(buffer, 0x18, 0x90)
    buffer[0x18] = 0xE9

    function unsafe_charge.func()
        if false then 
            libs.ffi.copy(ptr, buffer, 0x1D)
        else 
            libs.ffi.copy(ptr, ogbytes, 0x1D) 
        end
    end
end

local auto_osaa = {} do
    local function get_weapon_type(weapon)
        local lp = entity.get_local_player()
        local lp_weapon = entity.get_player_weapon(lp)
        if not entity.is_alive(lp) then return end
        if not lp_weapon then return end
	    local weapon_type = libs.weapons(lp_weapon).type
	    local weapon_index = entity.get_classname(lp_weapon)

	    if weapon_type == 'pistol' then
		    if weapon_index == 'CDEagle' then
			    return 'deagle'
		    end
		    return 'pistols'
	    end

	    if weapon_type == 'sniperrifle' then
		    if weapon_index == 'CWeaponSSG08' then
			    return 'scout'
		    end
		    if weapon_index == 'CWeaponAWP' then
			    return 'awp'
		    end
		    return 'auto'
	    end

	    return false
    end

    function auto_osaa.func(cmd)
        if true then
            ref.os.hotkey:override()
            ref.os:override()
            ref.dt[1]:override()
            return
        end
        local lp = entity.get_local_player()
        local lp_weapon = entity.get_player_weapon(lp)
        if not entity.is_alive(lp) then return end
        local weapon_type = get_weapon_type(lp_weapon)
        if not weapon_type then return end

        local state = player_state(cmd)

        if lua_menu.rage.osaa_conds:get('standing') and state == 'standing' and lua_menu.rage.osaa_weapons:get(weapon_type) then
            ref.os.hotkey:override({"Always on", 0})
            ref.os:override(true)
            ref.dt[1]:override(false)
        elseif lua_menu.rage.osaa_conds:get('crouching') and state == 'crouching' and lua_menu.rage.osaa_weapons:get(weapon_type) then
            ref.os.hotkey:override({"Always on", 0})
            ref.os:override(true)
            ref.dt[1]:override(false)
        elseif lua_menu.rage.osaa_conds:get('sneaking') and state == 'sneaking' and lua_menu.rage.osaa_weapons:get(weapon_type) then
            ref.os.hotkey:override({"Always on", 0})
            ref.os:override(true)
            ref.dt[1]:override(false)
        elseif lua_menu.rage.osaa_conds:get('slow walking') and state == 'walking' and lua_menu.rage.osaa_weapons:get(weapon_type) then
            ref.os.hotkey:override({"Always on", 0})
            ref.os:override(true)
            ref.dt[1]:override(false)
        else
            ref.os.hotkey:override()
            ref.os:override()
            ref.dt[1]:override()
        end
    end
end

local prediction = {} do
    local function get_weapon_type(weapon)
        local lp = entity.get_local_player()
        local lp_weapon = entity.get_player_weapon(lp)
        if not entity.is_alive(lp) then return end
        if not lp_weapon then return end
	    local weapon_type = libs.weapons(lp_weapon).type
	    local weapon_index = entity.get_classname(lp_weapon)

	    if weapon_type == 'sniperrifle' then
		    if weapon_index == 'CWeaponSSG08' then
			    return 'scout'
		    end
		    if weapon_index == 'CWeaponAWP' then
			    return 'awp'
		    end
		    return 'auto'
	    end

	    return false
    end

    function prediction.run(cmd)
        if true then return end

        local lp = entity.get_local_player()
        if not entity.is_alive(lp) then return end
        local lp_weapon = entity.get_player_weapon(lp)
        local weapon_type = get_weapon_type(lp_weapon)
        if not weapon_type then return end


        if lua_menu.rage.pred_weapons:get(weapon_type) then
            if lua_menu.rage.pred_conds:get('standing') and player_state(cmd) == 'standing' then
                cvar.cl_interp:set_float(0.031000)
                cvar.cl_interpolate:set_float(0)
                cvar.cl_interp_ratio:set_float(1)
            elseif lua_menu.rage.pred_conds:get('crouching') and player_state(cmd) == 'crouching' then
                cvar.cl_interp:set_float(0.031000)
                cvar.cl_interpolate:set_float(0)
                cvar.cl_interp_ratio:set_float(1)
            elseif lua_menu.rage.pred_conds:get('sneaking') and player_state(cmd) == 'sneaking' then
                cvar.cl_interp:set_float(0.031000)
                cvar.cl_interpolate:set_float(0)
                cvar.cl_interp_ratio:set_float(1)
            elseif lua_menu.rage.pred_conds:get('walking') and player_state(cmd) == 'walking' then
                cvar.cl_interp:set_float(0.031000)
                cvar.cl_interpolate:set_float(0)
                cvar.cl_interp_ratio:set_float(1)
            else
                cvar.cl_interp:set_float(0.015625)
                cvar.cl_interp_ratio:set_int(2)
                cvar.cl_interpolate:set_int(1)
            end
        else
            cvar.cl_interp:set_float(0.015625)
            cvar.cl_interp_ratio:set_int(2)
            cvar.cl_interpolate:set_int(1)
        end
    end  
end

local function osaa_fix()
    if true then return end
    if ref.os.value and ref.os.hotkey:get() then
        ref.flLimit:override(1)
    else
        ref.flLimit:override()
    end
end


local function aspect_ratio()
    if not lua_menu.visuals.aspect_ratio:get() then
        cvar.r_aspectratio:set_float(0)
        return
    end
    local target_value = lua_menu.visuals.aspect_ratio_slider:get() / 100
    local interpolated = animations.new("aspect_ratio_interpolated", target_value, 0.1)
    cvar.r_aspectratio:set_float(interpolated)
end

local function viewmodel_changer()
    if not lua_menu.visuals.viewmodel_changer:get() then
        cvar.viewmodel_fov:set_raw_float(68)
        cvar.viewmodel_offset_x:set_raw_float(2.5)
        cvar.viewmodel_offset_y:set_raw_float(0)
        cvar.viewmodel_offset_z:set_raw_float(-1.5)
        return
    end
    local lp = entity.get_local_player()
    if not entity.is_alive(lp) then return end

    viewmodel_fov_interpolated = animations.new("viewmodel_fov_interpolated", lua_menu.visuals.viewmodel_fov:get(), 0.06)
        
    viewmodel_x_interpolated = animations.new("viewmodel_x_interpolated", lua_menu.visuals.viewmodel_x:get(), 0.06)
        
    viewmodel_y_interpolated = animations.new("viewmodel_y_interpolated", lua_menu.visuals.viewmodel_y:get(), 0.06)
        
    viewmodel_z_interpolated = animations.new("viewmodel_z_interpolated", lua_menu.visuals.viewmodel_z:get(), 0.06)

    cvar.viewmodel_fov:set_raw_float(viewmodel_fov_interpolated)
    cvar.viewmodel_offset_x:set_raw_float(viewmodel_x_interpolated)
    cvar.viewmodel_offset_y:set_raw_float(viewmodel_y_interpolated)
    cvar.viewmodel_offset_z:set_raw_float(viewmodel_z_interpolated)
end

local damage_indicator = { } do
    local offset = 4

    function damage_indicator.render()
        if not lua_menu.visuals.damage_indicator:get() then return end

        local lp = entity.get_local_player()
        if not entity.is_alive(lp) then return end

        local r, g, b, a = lua_menu.visuals.damage_indicator:get_color()

        local bind_min_damage = ref.minimum_damage_override[1]:get_hotkey()
        if not bind_min_damage then
            a = a * 0.5
        end

        local x, y = client.screen_size()
        local center_x, center_y = x / 2, y / 2

        local target_damage = ref.minimum_damage_override[1]:get_hotkey() and ref.minimum_damage_override[2].value or ref.minimum_damage.value
        local interpolated_damage = animations.new("damage_interpolated", target_damage, 0.15, nil, 0.5)
        if not lua_menu.visuals.dmg_animated:get() then interpolated_damage = target_damage end

        local text = (function()
            if interpolated_damage == 0 then
                return 'auto'
            elseif interpolated_damage > 100 then
                return '+' .. tostring(math.floor(interpolated_damage - 100))
            else
                return tostring(math.floor(interpolated_damage))
            end
        end)()

        center_x = center_x + offset + 2
        center_y = center_y - offset - 11

        renderer.text(center_x, center_y, r, g, b, a, '-', 0, text)
    end
end

local function render_lc_replacement()
    local lp = entity.get_local_player()
    if not lp or not entity.is_alive(lp) then return end
    if not ref.dt[1].value or not ref.dt[1].hotkey:get() then return end

    if check_charge() then
        renderer.indicator(96, 220, 120, 255, 'LC')
        return
    end

    local recharge_frames = {'◜', '◠', '◝', '◞', '◡', '◟'}
    local frame = math.floor(globals.realtime() * 9) % #recharge_frames + 1
    renderer.indicator(235, 78, 88, 255, recharge_frames[frame] .. ' LC')
end

local crosshair_indicator = {} do
    function crosshair_indicator.render()
        if not lua_menu.visuals.crosshair_indicator:get() then return end
        local lp = entity.get_local_player()
        if not lp or not entity.is_alive(lp) then return end

        local text = 'talk.lua'
        local flag = 'b'
        local screen_x, screen_y = client.screen_size()
        local width = 0
        for i = 1, #text do
            width = width + renderer.measure_text(flag, text:sub(i, i))
        end

        local x = screen_x / 2 - width / 2
        local y = screen_y / 2 + 18
        for i = 1, #text do
            local letter = text:sub(i, i)
            local blend = (math.sin(globals.realtime() * 4 - i * 0.8) + 1) * 0.5
            local red = math.floor(221 + 34 * blend)
            local green = math.floor(92 + 74 * blend)
            local blue = 255
            renderer.text(x, y, red, green, blue, 255, flag, 0, letter)
            x = x + renderer.measure_text(flag, letter)
        end
    end
end

local watermark = {} do 
    local function get_position(width, height)
            local screen_x, screen_y = client.screen_size()
        local pos = lua_menu.visuals.watermark_pos:get()
        local watermark_type = lua_menu.visuals.watermark_type:get()

        local x, y = 0, 0
        if watermark_type == 'default' then
            if pos == "bottom" then
                x = (screen_x - width) / 2
                y = screen_y - height - 5
            elseif pos == "left" then
                x = 20
                y = screen_y / 2 + 10
            elseif pos == "right" then
                x = screen_x - width + 8
                y = screen_y / 2 + 10
            end
        elseif watermark_type == 'alternative' then
            if pos == "bottom" then
                x = (screen_x - width) / 2
                y = screen_y - height - 5
            elseif pos == "left" then
                x = 24
                y = screen_y / 2 + 8
            elseif pos == "right" then
                x = screen_x - width + 10
                y = screen_y / 2 + 8
            end
        end

        return x, y
    end

    function watermark.render()
        local watermark_type = lua_menu.visuals.watermark_type:get()

        local text1, text2, r, g, b, a, alpha, flag, height

        if watermark_type == 'default' then
            text1 = "TALK."
            text2 = "LUA"
            flag = 'c-'
            height = 2
            alpha = 255
        else
            text1 = "talk."
            text2 = "lua"
            flag = 'c'
            height = 5
            alpha = math.floor(math.sin(globals.realtime() * 4) * (180 / 2 - 1) + 180 / 2) or 180
        end

        r, g, b, a = lua_menu.visuals.watermark_type:get_color()

        local w1 = renderer.measure_text(flag, text1)
        local w2 = renderer.measure_text(flag, text2)
        local total_w = w1 + w2

        local start_x, pos_y = get_position(total_w, height)

        renderer.text(start_x, pos_y, 255, 255, 255, alpha, flag, 0, text1)
        renderer.text(start_x + w1, pos_y, r, g, b, alpha, flag, 0, text2)
    end
end


local hitgroup_str = {
    [0] = 'generic',
    'head', 'chest', 'stomach',
    'left arm', 'right arm',
    'left leg', 'right leg',
    'neck', 'generic', 'gear'
}

local function on_aim_fire(e)
    wanted_damage = e.damage
    wanted_hitgroup = hitgroup_str[e.hitgroup]
    wanted_hitchance = math.floor(e.hit_chance)
    bt = globals.tickcount() - e.tick
end

local function aimbot_hit_logs(e)
    if not lua_menu.misc.event_logs:get('aimbot') then return end

    local damage = e.damage
    local hitgroup = hitgroup_str[e.hitgroup]
    local hitchance = math.floor(e.hit_chance)
    local state = e.state
        local health = entity.get_prop(e.target, 'm_iHealth')
    local player_name = string.lower(entity.get_player_name(e.target))

    local hit_color_r, hit_color_g, hit_color_b = lua_menu.misc.event_logs_hit_color:get_color()

    color_print(
        {255, 255, 255, '['},
        {hit_color_r, hit_color_g, hit_color_b, 'talk.lua'},
        {255, 255, 255, '] '},
        {hit_color_r, hit_color_g, hit_color_b, 'registered'},
        {255, 255, 255, ' shot in '},
        {hit_color_r, hit_color_g, hit_color_b, player_name},
        {255, 255, 255, "'s "},
        {255, 255, 255, hitgroup},
        {255, 255, 255, ' for '},
        {hit_color_r, hit_color_g, hit_color_b, tostring(damage)},
        {255, 255, 255, '('},
        {hit_color_r, hit_color_g, hit_color_b, tostring(wanted_damage)},
        {255, 255, 255, ') damage ( remaining: '},
        {hit_color_r, hit_color_g, hit_color_b, tostring(health)},
        {255, 255, 255, ' | aimed: '},
        {hit_color_r, hit_color_g, hit_color_b, tostring(wanted_hitgroup)},
        {255, 255, 255, ' | history: '},
        {hit_color_r, hit_color_g, hit_color_b, tostring(bt)},
        {255, 255, 255, ' | hitchance: '},
        {hit_color_r, hit_color_g, hit_color_b, tostring(hitchance)},
        {255, 255, 255, ' )'}
    )

end

local function aimbot_miss_logs(e)
    if not lua_menu.misc.event_logs:get('aimbot') then return end

    local damage = e.damage
    local hitgroup = hitgroup_str[e.hitgroup]
    local state = e.reason == '?' and 'unknown' or e.reason
        local health = entity.get_prop(e.target, 'm_iHealth')
    local player_name = string.lower(entity.get_player_name(e.target))

    local miss_color_r, miss_color_g, miss_color_b = lua_menu.misc.event_logs_miss_color:get_color()

    color_print(
        {255, 255, 255, '['},
        {miss_color_r, miss_color_g, miss_color_b, 'talk.lua'},
        {255, 255, 255, '] '},
        {miss_color_r, miss_color_g, miss_color_b, 'missed'},
        {255, 255, 255, ' shot at '},
        {miss_color_r, miss_color_g, miss_color_b, player_name},
        {255, 255, 255, "'s "},
        {255, 255, 255, hitgroup},
        {255, 255, 255, ' due to '},
        {miss_color_r, miss_color_g, miss_color_b, state},
        {255, 255, 255, ' ( hitchance: '},
        {miss_color_r, miss_color_g, miss_color_b, tostring(wanted_hitchance)},
        {255, 255, 255, ' | damage: '},
        {miss_color_r, miss_color_g, miss_color_b, tostring(wanted_damage)},
        {255, 255, 255, ' | history: '},
        {miss_color_r, miss_color_g, miss_color_b, tostring(bt)},
        {255, 255, 255, ' )'}
    )
end

local function nade_logs(e)
    if not lua_menu.misc.event_logs:get('aimbot') then return end

    local HURT_ACTS = {
        ["knife"] = "knifed",
        ["inferno"] = "burned",
        ["hegrenade"] = "naded"
    }

    local lp = entity.get_local_player()

    local userid = client.userid_to_entindex(e.userid)
    local attacker = client.userid_to_entindex(e.attacker)
    local target = entity.get_player_name(userid)

    if lp == userid or lp ~= attacker then
        return
    end

    local act = HURT_ACTS[e.weapon]
    if not act then return end

    local name = entity.get_player_name(e.target)
    local player_name = string.lower(entity.get_player_name(userid))

    local health = e.health
    local damage = e.dmg_health

    local hit_color_r, hit_color_g, hit_color_b = lua_menu.misc.event_logs_hit_color:get_color()


    color_print(
        {255, 255, 255, "["},
        {hit_color_r, hit_color_g, hit_color_b, "talk.lua"},
        {255, 255, 255, "] "},
        {255, 255, 255, act},
        {255, 255, 255, " "},
        {hit_color_r, hit_color_g, hit_color_b, player_name},
        {255, 255, 255, " for "},
        {hit_color_r, hit_color_g, hit_color_b, tostring(damage)},
        {255, 255, 255, " damage ( "},
        {hit_color_r, hit_color_g, hit_color_b, tostring(health)},
        {255, 255, 255, " health remaining )"}
    )
end

local trashtalk_messages = {
    'покупи луа пж talk.lua',
    'get normal lua - talk.lua',
    'зашел после матери в толчок а там TALK.LUA!!!',
    'КОГДА В 3 ЧАСА НОЧИ НА ХВХ :dead:',
    'я в черном шелке на мерсе с talk.lua',
    'а ты нищий бич',
    "r1ch ma' group @stalkers",
    'я выгляжу так пиздато в бейсболке от talk.lua',
    'иисус принес на наш свет - talk.lua',
    'летим в индию начищать ебало максиму неверлуз',
    'братва from gamesense',
    'аддни по uidшке пж 1488',
    'дс - discord.gg/McfPJGS4Mm',
    'гетни луа dsc.gg/McfPJGS4Mm',
}

local trashtalk_queue = {}
local trashtalk_next_send = 0

local function queue_trashtalk_messages()
    for _ = 1, 3 do
        table.insert(trashtalk_queue, trashtalk_messages[math.random(#trashtalk_messages)])
    end
end

local function process_trashtalk_queue()
    if not lua_menu.misc.trashtalk:get() then
        trashtalk_queue = {}
        trashtalk_next_send = 0
        return
    end

    if #trashtalk_queue == 0 or globals.realtime() < trashtalk_next_send then
        return
    end

    client.exec('say ' .. table.remove(trashtalk_queue, 1))
    trashtalk_next_send = globals.realtime() + 1.7
end

local function trashtalk(e)
    if not lua_menu.misc.trashtalk:get() then return end

    local lp = entity.get_local_player()
    if not lp then return end

    local userid = client.userid_to_entindex(e.userid)
    local attacker = client.userid_to_entindex(e.attacker)
    local killed_enemy = attacker == lp and userid ~= lp
    local died_to_enemy = userid == lp and attacker and attacker > 0 and attacker ~= lp

    if killed_enemy or died_to_enemy then
        queue_trashtalk_messages()
    end
end

local was_enabled = false 

local function cvar_optimize()
    local enabled = lua_menu.misc.cvar_optimize:get()
    if enabled and not was_enabled then
        was_enabled = true 
                local hit_color_r, hit_color_g, hit_color_b = lua_menu.misc.event_logs:get_color()
        color_print(        
        {255, 255, 255, "["},
        {hit_color_r, hit_color_g, hit_color_b, "talk.lua"},
        {255, 255, 255, "] "},
        {255,255,255, 'all cvars has been optimized!'})

        cvar.cl_disable_ragdolls:set_int(1)
        cvar.dsp_slow_cpu:set_int(1)
        cvar.mat_disable_bloom:set_int(1)
        cvar.muzzleflash_light:set_int(0)
        cvar.r_eyemove:set_int(0)
        cvar.r_eyegloss:set_int(0)
    elseif not enabled and was_enabled then
        was_enabled = false
    end
end


cfg_list = tabs.tab_aa:listbox('\n', config_data.n):depend({lua_menu.main.tab_select, '\v$\r configs \v$\r'})
cfg_name = tabs.tab_aa:textbox('config name'):depend({lua_menu.main.tab_select, '\v$\r configs \v$\r'})

local package = libs.pui.setup({lua_menu, antiaims_building})

local function find_config(name)
    for i = 1, #config_data.n do
        if config_data.n[i] == name then
            return i
        end
    end
    return nil
end

local function refresh_configs(selected_index)
    cfg_list:update(config_data.n)
    if selected_index then
        cfg_list:set(selected_index - 1)
    end
end

local function load_config()
    local index = cfg_list:get() + 1
    local encoded = config_data.cfg[index]
    if encoded and encoded ~= '' then
        package:load(json.parse(libs.base64.decode(encoded)))
    end
end

local function save_config()
    local encoded = libs.base64.encode(json.stringify(package:save()))
    local name = cfg_name:get()
    local index = cfg_list:get() + 1

    if name ~= '' then
        local existing = find_config(name)
        if existing then
            config_data.cfg[existing] = encoded
            index = existing
        else
            table.insert(config_data.n, name)
            table.insert(config_data.cfg, encoded)
            index = #config_data.n
        end
    elseif config_data.n[index] and config_data.n[index] ~= 'default' then
        config_data.cfg[index] = encoded
    else
        return
    end

    database.write(config_name, json.stringify(config_data))
    refresh_configs(index)
end

local function delete_config()
    local index = cfg_list:get() + 1
    if not config_data.n[index] or config_data.n[index] == 'default' then
        return
    end

    table.remove(config_data.n, index)
    table.remove(config_data.cfg, index)
    database.write(config_name, json.stringify(config_data))
    refresh_configs(math.max(1, index - 1))
end

cfg_load_button = tabs.tab_aa:button('\vload', function()
    load_config()
end):depend({lua_menu.main.tab_select, '\v$\r configs \v$\r'})

cfg_save_button = tabs.tab_aa:button('\a82FD7CFFsave', function()
    save_config()
end):depend({lua_menu.main.tab_select, '\v$\r configs \v$\r'})

cfg_delete_button = tabs.tab_aa:button('\aFF0000FFdelete', function()
    delete_config()
end):depend({lua_menu.main.tab_select, '\v$\r configs \v$\r'})


local function menu_hide(value)
    ref.aa_enabled:set_visible(value)
    ref.pitch[1]:set_visible(value)
    ref.roll[1]:set_visible(value)
    ref.yawbase:set_visible(value)
    ref.yaw[1]:set_visible(value)
    ref.fsbodyyaw:set_visible(value)
    ref.yawjitter[1]:set_visible(value)
    ref.bodyyaw[1]:set_visible(value)
    ref.freestand[1]:set_visible(value)
    ref.edgeyaw:set_visible(value)
    ref.pitch[2]:set_visible(value)
    ref.yaw[2]:set_visible(value)
    ref.yawjitter[2]:set_visible(value)
    ref.bodyyaw[2]:set_visible(value)
end


client.set_event_callback('setup_command', function(cmd)
    antiaims(cmd)
    auto_osaa.func(cmd)
    animbreakers(cmd)
    fast_ladder.update(cmd)
    is_on_ground = cmd.in_jump == 0
    prediction.run(cmd)
    unsafe_charge.func()
    osaa_fix()
end)

client.set_event_callback('pre_render', function(cmd)
    animbreakers()
end)

client.set_event_callback("net_update_end", function()
    jitter_resolver.call()
    extend_resolver_engine.update()
end)

client.set_event_callback('aim_fire', function(event)
    extend_resolver_engine.on_fire(event)
end)

client.set_event_callback('aim_hit', function(event)
    extend_resolver_engine.on_hit(event)
end)

client.set_event_callback('aim_miss', function(event)
    extend_resolver_engine.on_miss(event)
end)

client.set_event_callback('paint', function()
    force_remove_double_tap_indicator()
    watermark.render()
    aspect_ratio()
    viewmodel_changer()
    damage_indicator.render()
    render_lc_replacement()
    crosshair_indicator.render()
    cvar_optimize()
    update_clantag()
    process_trashtalk_queue()

end)

client.set_event_callback('paint_ui', function()
            menu_hide(false)
    end)

client.set_event_callback('aim_fire', function(e)
    on_aim_fire(e)
end)

client.set_event_callback('aim_hit', function(e)
    aimbot_hit_logs(e)
end)

client.set_event_callback('aim_miss', function(e)
    aimbot_miss_logs(e)
end)

client.set_event_callback('player_hurt', function(e)
    nade_logs(e)
end)

client.set_event_callback('player_death', function(e)
    trashtalk(e)
end)

client.set_event_callback('shutdown', function()
    menu_hide(true)
    cvar.r_aspectratio:set_float(0)
    cvar.viewmodel_fov:set_raw_float(68)
    cvar.viewmodel_offset_x:set_raw_float(2.5)
    cvar.viewmodel_offset_y:set_raw_float(0)
    cvar.viewmodel_offset_z:set_raw_float(-1.5)
    ref.os.hotkey:override()
    ref.os:override()
    ref.dt[1]:override()
    ref.freestand[1].hotkey:override()
    ref.freestand[1]:override()
    cvar.cl_interp:set_float(0.015625)
    cvar.cl_interp_ratio:set_int(2)
    cvar.cl_interpolate:set_int(1)
    client.set_clan_tag('')
    ref.flLimit:override()
end)