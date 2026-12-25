local pui = require("gamesense/pui")
if not pui then error("pui.lua nie znaleziony") end

-- ============================================================================
-- $HEMATIC REBORN ALPHA v7.1 — CLEAN ENGINE (no leaks)
-- ============================================================================

-- [1] MATH & COLOR HELPERS
local function hsv_to_rgb(h, s, v)
    local r, g, b
    local i = math.floor(h * 6)
    local f = h * 6 - i
    local p = v * (1 - s)
    local q = v * (1 - f * s)
    local t = v * (1 - (1 - f) * s)
    i = i % 6
    if i == 0 then r, g, b = v, t, p
    elseif i == 1 then r, g, b = q, v, p
    elseif i == 2 then r, g, b = p, v, t
    elseif i == 3 then r, g, b = p, q, v
    elseif i == 4 then r, g, b = t, p, v
    elseif i == 5 then r, g, b = v, p, q
    end
    return math.floor(r*255), math.floor(g*255), math.floor(b*255)
end

local function safe_ref(tab, grp, name)
    local ok2, ref = pcall(ui.reference, tab, grp, name)
    return ok2 and ref or nil
end

local ffi = require("ffi")
local vector = require("vector")
local http = require("gamesense/http")
local json = require("json")

-- [FFI] Bindings & Definitions
local function vtable_bind(module, interface, index, type)
    local interface_ptr = client.create_interface(module, interface) or error("missing interface")
    local addr = ffi.cast("void***", interface_ptr)[0][index]
    local func = ffi.cast(type, addr)
    return function(...)
        return func(interface_ptr, ...)
    end
end

pcall(ffi.cdef, [[
    typedef struct {
        char  pad0[0x18];
        int   m_nsequence;
        float m_flprev_cycle;
        float m_flweight;
        float m_flweight_delta_rate;
        float m_flplayback_rate;
        float m_flcycle;
        void* m_pentity;
        char  pad1[0x4];
    } gs_animlayer_t;

    typedef struct {
        char  pad0[0x60];
        void* m_pentity;
        void* m_pactive_weapon;
        void* m_plast_active_weapon;
        float m_fllast_client_side_animation_update_time;
        int   m_nlast_client_side_animation_update_framecount;
        float m_flanim_update_delta;
        float m_fleye_yaw;
        float m_fleye_pitch;
        float m_flgoal_feet_yaw;
        float m_flcurrent_feet_yaw;
        float m_flcurrent_torso_yaw;
        float m_flunknown_velocity_lean;
        float m_fllean_amount;
        char  pad1[0x4];
        float m_flfeet_cycle;
        float m_flfeet_yaw_rate;
        char  pad2[0x4];
        float m_flduck_amount;
        float m_fllanding_duck_additive;
        char  pad3[0x4];
        float v_origin[3];
    } gs_animstate_t;
]])

local get_client_entity = vtable_bind("client.dll", "VClientEntityList003", 3, "void*(__thiscall*)(void*, int)")

local function get_animstate(ent)
    if not ent or type(ent) ~= "number" then return nil end
    local cl_ent = get_client_entity(ent)
    if not cl_ent then return nil end
    local ptr = ffi.cast("uintptr_t", cl_ent)
    if ptr == 0 then return nil end
    
    local state_ptr_addr = ffi.cast("uintptr_t*", ptr + 0x3914)[0]
    if state_ptr_addr < 0x1000 then
        state_ptr_addr = ffi.cast("uintptr_t*", ptr + 0x9960)[0] 
    end
    if state_ptr_addr < 0x1000 then return nil end
    
    return ffi.cast("gs_animstate_t*", state_ptr_addr)
end

local function get_animlayer(ent, index)
    if not ent or type(ent) ~= "number" then return nil end
    local cl_ent = get_client_entity(ent)
    if not cl_ent then return nil end
    local ptr = ffi.cast("uintptr_t", cl_ent)
    if ptr == 0 then return nil end
    
    local layer_ptr_addr = ffi.cast("uintptr_t*", ptr + 0x2990)[0]
    if layer_ptr_addr < 0x1000 then return nil end
    
    local layer_ptr = ffi.cast("gs_animlayer_t*", layer_ptr_addr)
    return layer_ptr[index]
end

-- SAFETY CHECK: Ensure entity API is available (lightweight - no entity calls to avoid stack depth)
local function check_entity_api()
    if type(entity) ~= "table" then return false end
    if type(entity.get_prop) ~= "function" then return false end
    if type(entity.get_local_player) ~= "function" then return false end
    return true
end

-- ============================================================
-- [3] HTTP HELPERS
-- ============================================================
local API_URL       = "https://all-code-stuf-production.up.railway.app"
local miss_counter  = 0
local last_sync     = 0
local last_db_fetch = 0
local server_status = "Connecting..."
local db_stats      = {}
local ml_cache      = {} -- Cache for server predictions
local hematic_user  = "Wikingss"       -- username from loader S.username
local hematic_license = "Wikingss"     -- license tier from loader
local hematic_version = "v7.1"
local function safe_set(obj, val)
    if not obj or val == nil then return end
    local type_obj = type(obj)
    
    if type_obj == "table" and obj.set then
        pcall(function()
            local function trim(s)
                return (tostring(s):gsub("^%s+", ""):gsub("%s+$", ""))
            end

            -- Normalize a few known backend→UI variants
            if type(val) == "string" then
                local v = trim(val)
                if v == "Phase 1" then v = "Phase 1 (Adaptive)" end
                if v == "Phase 2" then v = "Phase 2 (Aggressive)" end
                if v == "Phase 3" then v = "Phase 3 (Custom)" end
                if v == "NeuralAI" or v == "Neural" then v = "Neural AI" end
                val = v
            end

            local current = obj:get()
            
            -- If current is number (index) and val is string, we need to be careful
            if current == val then
                return -- Already set
            end
            
            -- Final safeguard for PUI list elements: only set if string exists in list
            if type(val) == "string" then
                local list = nil
                if obj.get_list then
                    local ok_list, l = pcall(obj.get_list, obj)
                    if ok_list and type(l) == "table" then list = l end
                end
                if list then
                    local exists = false
                    for _, opt in ipairs(list) do
                        if trim(opt) == trim(val) then val = opt; exists = true; break end
                    end
                    if not exists then return end
                end
            end
            
            obj:set(val)
        end)
    elseif type_obj == "number" or type_obj == "userdata" then
        pcall(function()
            if ui.get(obj) == val then return end
            ui.set(obj, val)
        end)
    end
end

local last_ai_log   = 0
local last_pui_error = 0
local aim_fire_cache    = {} -- Consolidated here
local recalib_pending    = false
local recalib_pre_state  = {}
local recalib_start_time = 0
local function resolver_loop() end -- Placeholder for forward ref
local last_resolver_tick = 0
local resolver_interval = 6 -- Run every 6th tick to reduce stack depth

local function normalize_angle(angle)
    while angle > 180 do angle = angle - 360 end
    while angle < -180 do angle = angle + 360 end
    return angle
end

local function safe_number(val)
    local n = tonumber(val)
    if not n then return 0 end
    if n ~= n then return 0 end -- NaN check
    if n == math.huge or n == -math.huge then return 0 end -- Infinity check
    return n
end

-- Run work next tick so http.* / JSON / entity.* are not on the same Lua stack as aim_fire / round events
-- (Gamesense FFI + deep event nesting → "stack overflow" in pcall(http.post) / collect_local_data).
local function http_next(fn)
    if type(client.delay_call) == "function" then
        client.delay_call(0, fn)
    else
        fn()
    end
end

local function safe_get_core(url, cb)
    if not http then
        server_status = "No FFI"
        cb(false, {})
        return
    end
    local ok, err = pcall(http.get, url, {}, cb)
    if not ok then
        client.color_log(255,80,80,"[hematic] HTTP GET err: "..tostring(err))
        server_status = "FFI Error"
        cb(false, {})
    end
end

local function safe_get(url, cb)
    http_next(function() safe_get_core(url, cb) end)
end

local function safe_post_core(url, body, cb)
    if not http then
        client.color_log(255, 100, 100, "[hematic ERROR] No HTTP FFI available")
        cb(false, {})
        return
    end
    local payload = tostring(body or "")
    local ok, err = pcall(http.post, url, {
        headers = {
            ["Content-Type"] = "application/json",
            ["Accept"] = "application/json",
        },
        body = payload,
    }, function(ok2, res)
        if not ok2 then
            local status = type(res) == "table" and res.status or tostring(res)
            local reason = type(res) == "table" and (res.error or res.err or res.status_message or res.reason) or nil
            print(string.format(
                "[hematic Debug] HTTP POST failed for: %s (status=%s, reason=%s, body_len=%d)",
                tostring(url),
                tostring(status),
                tostring(reason),
                #payload
            ))
        end
        cb(ok2, res)
    end)
    if not ok then
        print("[hematic Debug] HTTP POST pcall error: " .. tostring(err))
        cb(false, {})
    end
end

local function safe_post(url, body, cb)
    http_next(function() safe_post_core(url, body, cb) end)
end

-- [4] GAMESENSE REFS — identically to valkyrie
local function _rref(grp2, name)
    local ok, r = pcall(ui.reference, "RAGE", grp2, name)
    if ok and r then return r end
    local ok2, r2 = pcall(ui.reference, "Rage", grp2, name)
    return ok2 and r2 or nil
end

local refs = {
    hc   = _rref("Aimbot", "Minimum hit chance"),
    dmg  = _rref("Aimbot", "Minimum damage"),
    dt   = { _rref("Other", "Double tap") },
    sp   = _rref("Aimbot", "Force safe point"),
    baim = _rref("Aimbot", "Force body aim"),
    acc  = _rref("Other",  "Accuracy boost"),
    mp   = nil,  -- scale slider — set numerically like valkyrie
}
-- Find mp scale slider — valkyrie order: scale first, then plain name
do
    local names = {
        "Multi-point scale", "Multipoint scale", "Multi point scale",
        "Multi-point",       "Multipoint",        "Multi point",
    }
    for _, n in ipairs(names) do
        local r = _rref("Aimbot", n)
        if r then
            local ok, v = pcall(ui.get, r)
            if ok and type(v) == "number" then refs.mp = r; break end
        end
    end
    if refs.mp then
        local ok, v = pcall(ui.get, refs.mp)
        client.color_log(100,255,100,"[hematic] mp slider FOUND val="..(ok and tostring(v) or "?"))
    else
        client.color_log(255,100,50,"[hematic] mp slider NIL - auto MP disabled")
    end
end

-- [5] MENU SETUP
-- Pre-declare all UI variables (avoids hitting Lua 200-local limit in main chunk)
local grp, labels_to_color, _sep, header_lbl
local tab_sel, H, RU, AI, DB
local res_sub, res_sp
local h_sp0, h_sub, h_wpn
local _af_sp_lbl,_af_sp_hdr,h_sp_en,h_sp_cond,h_sp_hp,h_sp_miss
local _af_ba_lbl,_af_ba_hdr,h_ba_en,h_ba_cond,h_ba_hp,h_ba_miss,h_ba_hc
local _af_misc_lbl,_af_misc_hdr,h_acc_en,h_fsp,h_logs_en
local weapon_configs, weapons_array
local v_wm,v_ind,v_logs
local m_clan,m_clan_mode,m_talk,m_talk_mode,m_buy,m_buy_pri,m_buy_sec,m_buy_util
local s_sub,hide_panels,preset_sel,preset_sp,preset_apply
local ai_collect,ai_train,ai_trigger,ai_target,ai_conf_thr,ai_helper_ov,ai_ba_algo
local last_hex,last_color_update,was_down,menu_clr_ref
local r_mode,r_baim_en,r_baim_th,r_bf_phase,r_brute,r_ai_assist,r_ai_conf,r_miss_str,r_sim_depth,r_rst_kill

grp = pui.group("RAGE", "Other")
labels_to_color = {}
local function colored(lbl, text)
    table.insert(labels_to_color, {lbl=lbl, text=text})
end

pui.label(grp, " \n")
header_lbl = pui.label(grp, "  $hematic Reborn Alpha v7.1  ")
colored(pui.label(grp, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━"), "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")

tab_sel = pui.combobox(grp, "Tabs", {"Home","Resolver","Helper","Visuals","Misc","Settings"})
colored(pui.label(grp, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━"), "━━━━━━━━━━━━━━━━━━━━━━━━━━━━")

-- HOME
H = {}
H.sp0  = pui.label(grp, " ")
H.user = pui.label(grp, "\xe2\x96\xb8 Welcome, Guest!")
colored(H.user, "\xe2\x96\xb8 Welcome, Guest!")
H.sep2 = pui.label(grp, "  ")
H.lic  = pui.label(grp, "\xe2\x98\x85 License:   Unknown")
H.exp  = pui.label(grp, "\xe2\x8f\xb3 Expires:   --")
H.ver  = pui.label(grp, "\xe2\x8a\x9e Version:   v7.0")
H.srv  = pui.label(grp, "\xe2\x97\x8f Server:    Connecting...")
H.hr   = pui.label(grp, "\xe2\x9c\x94 Hit Rate:  0%")
H.pat  = pui.label(grp, "\xe2\x8b\x86 Patterns:  0")
H.sep3 = pui.label(grp, " ")
H.disc = pui.button(grp, "\xe2\x9c\xa6 Join Discord", function()
    client.exec("open_url https://discord.gg/hematic")
end)
H.yt   = pui.button(grp, "\xe2\x96\xb6 YouTube Channel", function()
    client.exec("open_url https://youtube.com/@hematic")
end)
H.sep4 = pui.label(grp, " ")
for _, el in ipairs({H.sp0,H.user,H.sep2,H.lic,H.exp,H.ver,H.srv,H.hr,H.pat,H.sep3,H.disc,H.yt,H.sep4}) do
    el:depend({tab_sel,"Home"})
end

-- Update home labels dynamically each frame
local function update_home_labels()
    local sess = rawget(_G, "hematic_session")
    if sess then
        local uname = (type(sess.username)=="string" and sess.username~="") and sess.username or "Guest"
        pcall(function() H.user:set("\xe2\x96\xb8 Welcome, "..uname.."!") end)
        local lic = sess.license or "Unknown"
        pcall(function() H.lic:set("\xe2\x98\x85 License:   "..lic) end)
        -- Days remaining
        local exp_str
        if sess.days_left then
            local d = sess.days_left
            if d == 0 then
                exp_str = "\xe2\x8f\xb3 Expires:   today!"
            else
                exp_str = "\xe2\x8f\xb3 Expires:   "..d..(d==1 and " day" or " days")
            end
        elseif sess.expires_at then
            exp_str = "\xe2\x8f\xb3 Expires:   "..tostring(sess.expires_at)
        else
            exp_str = "\xe2\x8f\xb3 Expires:   --"
        end
        pcall(function() H.exp:set(exp_str) end)
    end
    pcall(function()
        H.srv:set("\xe2\x97\x8f Server:    "..(server_status or "Connecting..."))
        local hr = (db_stats and db_stats.avg_confidence) or 0
        H.hr:set("\xe2\x9c\x94 Hit Rate:  "..tostring(hr).."%")
        local pat = (db_stats and db_stats.patterns_saved) or 0
        H.pat:set("\xe2\x8b\x86 Patterns:  "..tostring(pat))
    end)
end

-- ═══════════════════════════════════════════════════════════════════════════════
-- 🔥 RESOLVER SECTION - Advanced Anti-Aim Detection & Resolution
-- ═══════════════════════════════════════════════════════════════════════════════
_sep = pui.label(grp, " \n"); _sep:depend({tab_sel,"Resolver"})
res_sub = pui.combobox(grp, "[Resolver Section]", {"Prediction Engine","Anti-Bruteforce Core"}); res_sub:depend({tab_sel,"Resolver"})
res_sp = _sep

-- PREDICTION ENGINE
RU = {}
RU.sp1       = pui.label(grp, "  \n");                                   RU.sp1:depend({tab_sel,"Resolver"},{res_sub,"Prediction Engine"})
RU.h1        = pui.label(grp, "\xe2\x96\xb6 $HEMATIC TARGET LOGIC");    colored(RU.h1,"\xe2\x96\xb6 $HEMATIC TARGET LOGIC"); RU.h1:depend({tab_sel,"Resolver"},{res_sub,"Prediction Engine"})
RU.mode      = pui.combobox(grp,  "\n\xe2\x9a\x99 Engine Mode",         {"Adaptive","Aggressive","Neural AI"});      RU.mode:depend({tab_sel,"Resolver"},{res_sub,"Prediction Engine"})
RU.sim_depth = pui.slider(grp,    "\xe2\x8a\x9e Simulation Depth",      1,5,2);                                      RU.sim_depth:depend({tab_sel,"Resolver"},{res_sub,"Prediction Engine"})
RU.behave    = pui.checkbox(grp,  "\xe2\x9c\xa7 Behavioral Analysis");                                               RU.behave:depend({tab_sel,"Resolver"},{res_sub,"Prediction Engine"})
RU.desync_en = pui.checkbox(grp,  "\xe2\x9f\x82 Desync Detection");                                                  RU.desync_en:depend({tab_sel,"Resolver"},{res_sub,"Prediction Engine"})
RU.desync_st = pui.combobox(grp,  "\n\xe2\x86\xba Desync Strategy",     {"Track Spread","Invert Angle","Memory Pattern"}); RU.desync_st:depend({tab_sel,"Resolver"},{res_sub,"Prediction Engine"},{RU.desync_en,function(e) return e:get() end})
RU.aa_type   = pui.checkbox(grp,  "\xe2\x9c\xb3 AA Type Identification");                                            RU.aa_type:depend({tab_sel,"Resolver"},{res_sub,"Prediction Engine"})
RU.aa_mode   = pui.combobox(grp,  "\n\xe2\x96\xb8 AA Adapt Mode",       {"Auto Invert","Match Side","Pattern Lock"}); RU.aa_mode:depend({tab_sel,"Resolver"},{res_sub,"Prediction Engine"},{RU.aa_type,function(e) return e:get() end})
RU.lc        = pui.checkbox(grp,  "\xe2\x8b\x96 LC Compensation");                                                   RU.lc:depend({tab_sel,"Resolver"},{res_sub,"Prediction Engine"})
RU.bt_ticks  = pui.slider(grp,    "\xe2\x8f\xaa Backtrack Ticks",       1,14,6);                                     RU.bt_ticks:depend({tab_sel,"Resolver"},{res_sub,"Prediction Engine"})
RU.sampling  = pui.combobox(grp,  "\n\xe2\x8c\x9b Angle Sampling",      {"1 tick","3 tick","7 tick"});               RU.sampling:depend({tab_sel,"Resolver"},{res_sub,"Prediction Engine"})
RU.fakelag   = pui.checkbox(grp,  "\xe2\x9a\xa1 Fakelag Detection");                                                 RU.fakelag:depend({tab_sel,"Resolver"},{res_sub,"Prediction Engine"})
RU.fl_mode   = pui.combobox(grp,  "\n\xe2\x8f\xb1 Fakelag Counter",     {"Wait & Shoot","Predict Gap","Force Shot"}); RU.fl_mode:depend({tab_sel,"Resolver"},{res_sub,"Prediction Engine"},{RU.fakelag,function(e) return e:get() end})
RU.baim_en   = pui.checkbox(grp,  "\xe2\x9c\x96 Force Baim after Misses");                                           RU.baim_en:depend({tab_sel,"Resolver"},{res_sub,"Prediction Engine"})
RU.baim_th   = pui.slider(grp,    "\xe2\x9c\x94 Baim Threshold",   1,10,2);                                          RU.baim_th:depend({tab_sel,"Resolver"},{res_sub,"Prediction Engine"},{RU.baim_en,function(e) return e:get() end})
-- ANTI-BRUTEFORCE
RU.sp2       = pui.label(grp, "   \n");                                   RU.sp2:depend({tab_sel,"Resolver"},{res_sub,"Anti-Bruteforce Core"})
RU.h2        = pui.label(grp, "\xe2\x96\xb6 BRUTEFORCE ENGINE");         colored(RU.h2,"\xe2\x96\xb6 BRUTEFORCE ENGINE"); RU.h2:depend({tab_sel,"Resolver"},{res_sub,"Anti-Bruteforce Core"})
RU.brute     = pui.checkbox(grp,  "\xe2\x9a\x94 Enable Anti-Bruteforce");                                            RU.brute:depend({tab_sel,"Resolver"},{res_sub,"Anti-Bruteforce Core"})
local _brute_fn = function(e) return e:get() end
RU.bf_phase  = pui.combobox(grp,  "\n\xe2\x9f\x86 Bruteforce Phase",    {"[1] Phase 1 (Adaptive)","[2] Phase 2 (Aggressive)","[3] Phase 3 (Custom)"}); RU.bf_phase:depend({tab_sel,"Resolver"},{res_sub,"Anti-Bruteforce Core"},{RU.brute,_brute_fn})
RU.bf_reset  = pui.slider(grp,    "\xe2\x8f\xb1 Phase Reset Time",      1,15,5,true,"s");                            RU.bf_reset:depend({tab_sel,"Resolver"},{res_sub,"Anti-Bruteforce Core"},{RU.brute,_brute_fn})
RU.miss_str  = pui.slider(grp,    "\xe2\x9c\x96 Miss Streak Trigger",   1,10,3);                                     RU.miss_str:depend({tab_sel,"Resolver"},{res_sub,"Anti-Bruteforce Core"},{RU.brute,_brute_fn})
RU.rot_strat = pui.combobox(grp,  "\n\xe2\x86\xba Rotation Strategy",   {"[SEQ] Sequential","[MIRROR] Mirrored","[RANDOM] Random Jump"}); RU.rot_strat:depend({tab_sel,"Resolver"},{res_sub,"Anti-Bruteforce Core"},{RU.brute,_brute_fn})
RU.anti_sw   = pui.checkbox(grp,  "\xe2\x9f\x82 Anti-Side-Switch Predict");                                          RU.anti_sw:depend({tab_sel,"Resolver"},{res_sub,"Anti-Bruteforce Core"},{RU.brute,_brute_fn})
RU.rst_kill  = pui.checkbox(grp,  "\xe2\x9f\xb3 Reset Bruteforce on Kill");                                          RU.rst_kill:depend({tab_sel,"Resolver"},{res_sub,"Anti-Bruteforce Core"},{RU.brute,_brute_fn})
RU.ai_assist = pui.checkbox(grp,  "\xe2\x9c\xa7 Neural AI Assistance");                                              RU.ai_assist:depend({tab_sel,"Resolver"},{res_sub,"Anti-Bruteforce Core"},{RU.brute,_brute_fn})
RU.ai_conf   = pui.slider(grp,    "\xe2\x98\x85 AI Confidence",0,100,65,true,"%");                                   RU.ai_conf:depend({tab_sel,"Resolver"},{res_sub,"Anti-Bruteforce Core"},{RU.brute,_brute_fn},{RU.ai_assist,function(e) return e:get() end})
-- assign pre-declared aliases
r_mode     = RU.mode;  r_baim_en = RU.baim_en; r_baim_th  = RU.baim_th
r_bf_phase = RU.bf_phase; r_brute = RU.brute;  r_ai_assist= RU.ai_assist
r_ai_conf  = RU.ai_conf; r_miss_str = RU.miss_str; r_sim_depth= RU.sim_depth; r_rst_kill = RU.rst_kill

-- HELPER
_sep = pui.label(grp, "    \n"); _sep:depend({tab_sel,"Helper"})
h_sp0 = _sep
h_sub = pui.combobox(grp, "Helper Section", {"Weapon Settings","Auto Functions"}); h_sub:depend({tab_sel,"Helper"})
h_wpn = pui.combobox(grp, "\nTarget Weapon", {"Global","Auto","AWP","Scout","Heavy Pistol","Pistols"}); h_wpn:depend({tab_sel,"Helper"})
do
    local hw_sp  = pui.label(grp, "     \n");              hw_sp:depend({tab_sel,"Helper"},{h_sub,"Weapon Settings"})
    local hw_hdr = pui.label(grp, "\xe2\x9a\x99 Automation Setup"); colored(hw_hdr, "\xe2\x9a\x99 Automation Setup"); hw_hdr:depend({tab_sel,"Helper"},{h_sub,"Weapon Settings"})
end

weapons_array = {"Global","Auto","AWP","Scout","Heavy Pistol","Pistols"}
weapon_configs = {}
do
    local wpn = "Global"
    local cfg = {
        hc_en   = pui.checkbox(grp, "Auto Hit Chance"),
        dmg_en  = pui.checkbox(grp, "Auto Damage"),
        dmg_stk = pui.checkbox(grp, "  Shoot-to-Kill"),
        mp_en   = pui.checkbox(grp, "Auto Multipoint"),
        mode    = pui.combobox(grp, "  Behavior Mode", {"Dynamic","Aggressive","Safe"}),
    }
    local dep = {tab_sel,"Helper"}
    cfg.hc_en:depend(dep,{h_sub,"Weapon Settings"})
    cfg.dmg_en:depend(dep,{h_sub,"Weapon Settings"})
    cfg.dmg_stk:depend(dep,{h_sub,"Weapon Settings"},{cfg.dmg_en,function(e) return e:get() end})
    cfg.mp_en:depend(dep,{h_sub,"Weapon Settings"})
    cfg.mode:depend(dep,{h_sub,"Weapon Settings"})
    for _, w in ipairs(weapons_array) do weapon_configs[w] = cfg end
end

-- Safe Point section
_af_sp_lbl  = pui.label(grp, "      \n");                     _af_sp_lbl:depend({tab_sel,"Helper"},{h_sub,"Auto Functions"})
_af_sp_hdr  = pui.label(grp, "\xe2\x96\xb6 [Safe Point]");   colored(_af_sp_hdr, "\xe2\x96\xb6 [Safe Point]"); _af_sp_hdr:depend({tab_sel,"Helper"},{h_sub,"Auto Functions"})
h_sp_en     = pui.checkbox(grp, "\xe2\x9c\x94 Auto Safe Point"); h_sp_en:depend({tab_sel,"Helper"},{h_sub,"Auto Functions"})
h_sp_cond   = pui.multiselect(grp, "  When", {"Always","On Lethal","Air","On Peek","Missed shots","Low HP"});  -- visibility: paint_ui
h_sp_hp     = pui.slider(grp, "  HP below",    1, 100, 30, true, "hp");  -- shown only when "Low HP" selected
h_sp_miss   = pui.slider(grp, "  Head misses", 1, 10,  2, true, "x");   -- shown only when "Missed shots" selected

-- Body Aim section
_af_ba_lbl  = pui.label(grp, " \n");                          _af_ba_lbl:depend({tab_sel,"Helper"},{h_sub,"Auto Functions"})
_af_ba_hdr  = pui.label(grp, "\xe2\x96\xb6 [Body Aim]");     colored(_af_ba_hdr, "\xe2\x96\xb6 [Body Aim]"); _af_ba_hdr:depend({tab_sel,"Helper"},{h_sub,"Auto Functions"})
h_ba_en     = pui.checkbox(grp, "\xe2\x9c\x94 Auto Body Aim"); h_ba_en:depend({tab_sel,"Helper"},{h_sub,"Auto Functions"})
h_ba_cond   = pui.multiselect(grp, "  When", {"Always","On Lethal","Air","Unresolved","Enemy Low HP","After Misses"});  -- visibility: paint_ui
h_ba_hp     = pui.slider(grp, "  Enemy HP below", 1, 100, 35, true, "hp");  -- shown only when "Enemy Low HP"
h_ba_miss   = pui.slider(grp, "  After N misses", 1, 10,  2, true, "x");    -- shown only when "After Misses"
h_ba_hc     = pui.slider(grp, "  Min HC below",   1, 100, 40, true, "%");   -- shown only when "On Lethal"

-- Misc section
_af_misc_lbl = pui.label(grp, " \n");                         _af_misc_lbl:depend({tab_sel,"Helper"},{h_sub,"Auto Functions"})
_af_misc_hdr = pui.label(grp, "\xe2\x96\xb6 [Misc]");         colored(_af_misc_hdr, "\xe2\x96\xb6 [Misc]"); _af_misc_hdr:depend({tab_sel,"Helper"},{h_sub,"Auto Functions"})
h_acc_en     = pui.checkbox(grp, "Auto Accuracy Boost");       h_acc_en:depend({tab_sel,"Helper"},{h_sub,"Auto Functions"})
h_fsp        = pui.checkbox(grp, "Force SP during Doubletap"); h_fsp:depend({tab_sel,"Helper"},{h_sub,"Auto Functions"})
h_logs_en    = pui.checkbox(grp, "Combat Logs");               h_logs_en:depend({tab_sel,"Helper"},{h_sub,"Auto Functions"})

-- Hide sub-sliders at startup (visibility managed in paint_ui like valkyrie)
pcall(function()
    ui.set_visible(h_sp_cond.ref,  false)
    ui.set_visible(h_sp_hp.ref,    false)
    ui.set_visible(h_sp_miss.ref,  false)
    ui.set_visible(h_ba_cond.ref,  false)
    ui.set_visible(h_ba_hp.ref,    false)
    ui.set_visible(h_ba_miss.ref,  false)
    ui.set_visible(h_ba_hc.ref,    false)
end)

-- VISUALS
local v_panel_style, v_wm_style, v_wm_pos, v_wm_layout, v_primary_clr, v_section
local vgrp = grp
v_section = pui.combobox(vgrp, "[$hematic] Section", {"Watermark","Indicators","World","Panels"}); v_section:depend({tab_sel,"Visuals"})
-- Watermark
v_wm       = pui.checkbox(vgrp, "Watermark");                                                      v_wm:depend({tab_sel,"Visuals"},{v_section,"Watermark"})
v_wm_style = pui.combobox(vgrp, "\nStyle", {"Minimal","Banner","Box","Outline","Clock"});          v_wm_style:depend({tab_sel,"Visuals"},{v_section,"Watermark"})
v_wm_pos = nil; v_wm_layout = nil
-- Indicators
v_ind  = pui.checkbox(vgrp, "Crosshair Indicators"); v_ind:depend({tab_sel,"Visuals"},{v_section,"Indicators"})
v_logs = pui.checkbox(vgrp, "Neural Hitlogs");        v_logs:depend({tab_sel,"Visuals"},{v_section,"Indicators"})
-- ── WORLD SECTION — own group to avoid element limit ─────────
local wgrp = pui.group("RAGE", "Other")
local v_world_refs = {}
local _tp_cur = 130  -- own var for smooth interpolation

-- Third person
local v_tp      = pui.checkbox(wgrp, "Third person");                  v_tp:depend({tab_sel,"Visuals"},{v_section,"World"})
local v_tp_dist = pui.slider(wgrp, "\nDistance", 30, 400, 130);        v_tp_dist:depend({tab_sel,"Visuals"},{v_section,"World"},v_tp)
local v_tp_spd  = pui.slider(wgrp, "\nSmooth speed", 1, 20, 6);        v_tp_spd:depend({tab_sel,"Visuals"},{v_section,"World"},v_tp)
local _tp_gs = nil
pcall(function() _tp_gs = {ui.reference("Visuals","Effects","Force third person (alive)")} end)
v_tp:set_callback(function(self)
    local en = self:get()
    if _tp_gs then pcall(ui.set,_tp_gs[1],en) end
    if not en then _tp_cur=130; pcall(function() cvar.cam_idealdist:set_raw_float(130) end) end
end)

-- Viewmodel
local v_vm     = pui.checkbox(wgrp, "Viewmodel");                      v_vm:depend({tab_sel,"Visuals"},{v_section,"World"})
local v_vm_fov = pui.slider(wgrp, "\nFOV", 54, 110, 68);               v_vm_fov:depend({tab_sel,"Visuals"},{v_section,"World"},v_vm)
local v_vm_x   = pui.slider(wgrp, "\nOffset X (side)", -20, 20, 0);    v_vm_x:depend({tab_sel,"Visuals"},{v_section,"World"},v_vm)
local v_vm_y   = pui.slider(wgrp, "\nOffset Y (forward)", -20, 20, 0); v_vm_y:depend({tab_sel,"Visuals"},{v_section,"World"},v_vm)
local v_vm_z   = pui.slider(wgrp, "\nOffset Z (up/down)", -20, 20, 0); v_vm_z:depend({tab_sel,"Visuals"},{v_section,"World"},v_vm)
v_vm:set_callback(function(self)
    if not self:get() then pcall(function()
        cvar.viewmodel_fov:set_raw_float(68)
        cvar.viewmodel_offset_x:set_raw_float(0)
        cvar.viewmodel_offset_y:set_raw_float(0)
        cvar.viewmodel_offset_z:set_raw_float(0)
    end) end
end)

-- Aspect ratio
local v_ar     = pui.checkbox(wgrp, "Aspect ratio");                   v_ar:depend({tab_sel,"Visuals"},{v_section,"World"})
local v_ar_val = pui.slider(wgrp, "\nRatio (e.g. 133=4:3)", 50, 250, 133); v_ar_val:depend({tab_sel,"Visuals"},{v_section,"World"},v_ar)
v_ar:set_callback(function(self)
    if not self:get() then pcall(function() cvar.r_aspectratio:set_raw_float(0) end) end
end)

-- Wall color
local v_wc     = pui.checkbox(wgrp, "Wall color");                     v_wc:depend({tab_sel,"Visuals"},{v_section,"World"})
local v_wc_clr = pui.color_picker(wgrp, "\nWall color", 255,255,255,128); v_wc_clr:depend({tab_sel,"Visuals"},{v_section,"World"},v_wc)

-- Bloom
local v_bloom     = pui.checkbox(wgrp, "Bloom");                       v_bloom:depend({tab_sel,"Visuals"},{v_section,"World"})
local v_bloom_val = pui.slider(wgrp, "\nBloom scale", 0, 300, 100);    v_bloom_val:depend({tab_sel,"Visuals"},{v_section,"World"},v_bloom)
v_bloom:set_callback(function(self)
    if not self:get() then pcall(function()
        for _,c in ipairs(entity.get_all("CEnvTonemapController")) do
            entity.set_prop(c,"m_bUseCustomBloomScale",0)
        end
    end) end
end)

-- Hit / Damage marker (GS refs)
local v_hm, v_dm = nil, nil
pcall(function()
    local rh = {ui.reference("Visuals","Player ESP","Hit marker")}
    if rh[1] then
        v_hm = pui.checkbox(wgrp, "Hit marker"); v_hm:depend({tab_sel,"Visuals"},{v_section,"World"})
        pcall(function() ui.set(v_hm.ref, ui.get(rh[1])) end)
        v_hm:set_callback(function(self) pcall(ui.set,rh[1],self:get()) end)
    end
    local rd = {ui.reference("Visuals","Player ESP","Damage marker")}
    if rd[1] then
        v_dm = pui.checkbox(wgrp, "Damage marker"); v_dm:depend({tab_sel,"Visuals"},{v_section,"World"})
        pcall(function() ui.set(v_dm.ref, ui.get(rd[1])) end)
        v_dm:set_callback(function(self) pcall(ui.set,rd[1],self:get()) end)
    end
end)
-- Panels
v_panel_style = pui.combobox(vgrp, "\nPanel Style",  {"Solid","Gradient","Chroma","Pulse","Sync"}); v_panel_style:depend({tab_sel,"Visuals"},{v_section,"Panels"})
v_primary_clr = pui.color_picker(vgrp, "\nAccent Color", 255, 80, 80, 255);                        v_primary_clr:depend({tab_sel,"Visuals"},{v_section,"Panels"})

-- MISC
do
    local m_sp  = pui.label(grp, "        \n")
    local m_hdr = pui.label(grp, "\xe2\x96\xb6 Extra Modules")
    colored(m_hdr, "\xe2\x96\xb6 Extra Modules")
    m_sp:depend({tab_sel,"Misc"}); m_hdr:depend({tab_sel,"Misc"})
end
m_clan      = pui.checkbox(grp, "\xe2\x9c\xa6 Dynamic Clan Tag");  m_clan:depend({tab_sel,"Misc"})
m_clan_mode = pui.combobox(grp, "\n\xe2\x9c\x8e Clan Tag Mode", {"Static","Glitch","Scroll","Bounce","Wave"}); m_clan_mode:depend({tab_sel,"Misc"},m_clan)
m_talk      = pui.checkbox(grp, "\xe2\x9c\x8a Trash Talker");      m_talk:depend({tab_sel,"Misc"})
m_talk_mode = pui.combobox(grp, "\n\xe2\x9c\x8e Trash Talk Mode", {"Toxic","Friendly","Bot","Polish","Flex"}); m_talk_mode:depend({tab_sel,"Misc"},m_talk)
m_buy       = pui.checkbox(grp, "Advanced Auto-Buy");               m_buy:depend({tab_sel,"Misc"})
m_buy_pri   = pui.combobox(grp, "\nPrimary Weapon",   {"None","Scar-20 / G3SG1","AWP","SSG 08","AK-47 / M4A4 / AUG"}); m_buy_pri:depend({tab_sel,"Misc"},m_buy)
m_buy_sec   = pui.combobox(grp, "\nSecondary Weapon", {"None","Deagle / Revolver","Dualies","P250","Five-Seven"});       m_buy_sec:depend({tab_sel,"Misc"},m_buy)
m_buy_util  = pui.multiselect(grp, "\nEquipment",     {"Kevlar + Helmet","Defuser","High Explosive","Flashbang","Smoke Grenade","Molotov / Incendiary"}); m_buy_util:depend({tab_sel,"Misc"},m_buy)

-- SETTINGS
do
    local s_sp = pui.label(grp, "         \n"); s_sp:depend({tab_sel,"Settings"})
end
s_sub     = pui.combobox(grp, "Settings Section", {"System","Database AI Futures","Database Info"}); s_sub:depend({tab_sel,"Settings"})
do
    local s_sys_sp  = pui.label(grp, "          \n")
    local s_sys_hdr = pui.label(grp, "[System]")
    colored(s_sys_hdr, "[System]")
    s_sys_sp:depend({tab_sel,"Settings"},{s_sub,"System"})
    s_sys_hdr:depend({tab_sel,"Settings"},{s_sub,"System"})
end
hide_panels = pui.checkbox(grp, "Hide Screen UI Panels"); hide_panels:depend({tab_sel,"Settings"},{s_sub,"System"})

-- ═══════════════════════════════════════════════════════════════════════════════
-- 🎮 GAME MODE PRESETS
-- ═══════════════════════════════════════════════════════════════════════════════
do
    local _preset_sp  = pui.label(grp, "            \n")
    local _preset_hdr = pui.label(grp, "=== GAME MODE PRESETS ===")
    colored(_preset_hdr, "=== GAME MODE PRESETS ===")
    _preset_sp:depend({tab_sel,"Settings"},{s_sub,"System"})
    _preset_hdr:depend({tab_sel,"Settings"},{s_sub,"System"})
    preset_sp = _preset_sp
end
preset_sel = pui.combobox(grp, "\n[Load Preset]", {"[KEEP] Current (Custom)","[HvH] Community","[1v1] Arena","[2v2] Wingman"})
preset_apply = pui.button(grp, "Apply Selected Preset", function()
    local preset = preset_sel:get()
    
    if preset == "[HvH] Community" then
        r_mode:set("Neural AI"); RU.sim_depth:set(4); RU.behave:set(true)
        RU.desync_en:set(true); RU.desync_st:set("Memory Pattern")
        RU.aa_type:set(true); RU.aa_mode:set("Auto Invert")
        RU.lc:set(true); RU.bt_ticks:set(12); RU.sampling:set("7 tick")
        RU.fakelag:set(true); RU.fl_mode:set("Force Shot")
        r_baim_en:set(false); r_baim_th:set(2); r_brute:set(true)
        r_bf_phase:set("[3] Phase 3 (Custom)"); r_miss_str:set(2)
        RU.anti_sw:set(true); RU.rst_kill:set(false)
        r_ai_assist:set(true); r_ai_conf:set(60)
        if ai_collect then pcall(function() ai_collect:set(true) end) end
        if ai_train then pcall(function() ai_train:set(true) end) end
        h_sp_en:set(true); h_sp_cond:set({"On Lethal","Air","On Peek"}); h_ba_en:set(false)
        client.color_log(255, 50, 50, "[$hematic] [HvH] Community preset loaded!")
        
    elseif preset == "[1v1] Arena" then
        r_mode:set("Aggressive"); RU.sim_depth:set(3); RU.behave:set(true)
        RU.desync_en:set(false); RU.desync_st:set("Invert Angle")
        RU.aa_type:set(true); RU.aa_mode:set("Match Side")
        RU.lc:set(true); RU.bt_ticks:set(8); RU.sampling:set("7 tick")
        RU.fakelag:set(true); RU.fl_mode:set("Force Shot")
        r_baim_en:set(false); r_baim_th:set(2); r_brute:set(true)
        r_bf_phase:set("[2] Phase 2 (Aggressive)"); r_miss_str:set(2)
        RU.anti_sw:set(true); RU.rst_kill:set(false)
        r_ai_assist:set(true); r_ai_conf:set(60)
        if ai_collect then pcall(function() ai_collect:set(true) end) end
        if ai_train then pcall(function() ai_train:set(true) end) end
        h_sp_en:set(true); h_sp_cond:set({"Always","On Peek"}); h_ba_en:set(false)
        client.color_log(255, 165, 0, "[$hematic] [1v1] Arena preset loaded!")
        
    elseif preset == "[2v2] Wingman" then
        r_mode:set("Adaptive"); RU.sim_depth:set(2); RU.behave:set(true)
        RU.desync_en:set(true); RU.desync_st:set("Invert Angle")
        RU.aa_type:set(true); RU.aa_mode:set("Pattern Lock")
        RU.lc:set(true); RU.bt_ticks:set(6); RU.sampling:set("3 tick")
        RU.fakelag:set(true); RU.fl_mode:set("Predict Gap")
        r_baim_en:set(true); r_baim_th:set(2); r_brute:set(true)
        r_bf_phase:set("[1] Phase 1 (Adaptive)"); r_miss_str:set(3)
        RU.anti_sw:set(true); RU.rst_kill:set(true)
        r_ai_assist:set(true); r_ai_conf:set(65)
        if ai_collect then pcall(function() ai_collect:set(true) end) end
        if ai_train then pcall(function() ai_train:set(true) end) end
        h_sp_en:set(true); h_sp_cond:set({"On Lethal","Air"})
        h_ba_en:set(true); h_ba_cond:set({"Always","On Lethal"})
        client.color_log(100, 200, 255, "[$hematic] [2v2] Wingman preset loaded!")
        
    else
        client.color_log(200, 200, 200, "[$hematic] [i] Current settings preserved (Custom)")
    end
end)

-- Preset dependencies (s_sub/hide_panels already depended in do..end above)
do
    local preset_info = pui.label(grp, "[i] Presets automatically configure all resolver, ragebot and visual settings for optimal performance in each game mode.")
    preset_sp:depend({tab_sel,"Settings"},{s_sub,"System"})
    preset_sel:depend({tab_sel,"Settings"},{s_sub,"System"})
    preset_apply:depend({tab_sel,"Settings"},{s_sub,"System"})
    preset_info:depend({tab_sel,"Settings"},{s_sub,"System"})
end

AI = {}
do
  local S,DAI = {tab_sel,"Settings"},{s_sub,"Database AI Futures"}
  AI.sp1         = pui.label(grp, "           \n");                          AI.sp1:depend(S,DAI)
  AI.hdr1        = pui.label(grp, "[Neural Database]"); colored(AI.hdr1,"[Neural Database]"); AI.hdr1:depend(S,DAI)
  AI.collect     = pui.checkbox(grp, "Enable Data Collection");              AI.collect:depend(S,DAI)
  AI.train       = pui.checkbox(grp, "Use DB for Resolver Training");        AI.train:depend(S,DAI)
  AI.trigger     = pui.button(grp, "Recalibrate Neural Engine");             AI.trigger:depend(S,DAI)
  AI.cloud       = pui.checkbox(grp, "Sync Data Locally (session)");         AI.cloud:depend(S,DAI)
  AI.sp2         = pui.label(grp, "            \n");                         AI.sp2:depend(S,DAI)
  AI.hdr2        = pui.label(grp, "[AI Override Controls]"); colored(AI.hdr2,"[AI Override Controls]"); AI.hdr2:depend(S,DAI)
  AI.target      = pui.combobox(grp, "AI Intervention Target", {"Resolver","Helper","Both"}); AI.target:depend(S,DAI)
  AI.conf_thr    = pui.slider(grp, "AI Confidence Threshold", 0,100,70,true,"%"); AI.conf_thr:depend(S,DAI)
  AI.res_hdr     = pui.label(grp, "\n[Resolver AI Overrides]"); colored(AI.res_hdr,"[Resolver AI Overrides]"); AI.res_hdr:depend(S,DAI,{AI.target,"Resolver"})
  AI.res_ov      = pui.multiselect(grp, "Resolver Overrides", {"Prediction Angle","BF Phase","Desync Strategy"}); AI.res_ov:depend(S,DAI,{AI.target,"Resolver"})
  AI.res_hdr_b   = pui.label(grp, "\n[Resolver AI Overrides] "); colored(AI.res_hdr_b,"[Resolver AI Overrides] "); AI.res_hdr_b:depend(S,DAI,{AI.target,"Both"})
  AI.res_ov_b    = pui.multiselect(grp, "Resolver Overrides ", {"Prediction Angle","BF Phase","Desync Strategy"}); AI.res_ov_b:depend(S,DAI,{AI.target,"Both"})
  AI.hlp_hdr     = pui.label(grp, "\n[Helper AI Overrides]"); colored(AI.hlp_hdr,"[Helper AI Overrides]"); AI.hlp_hdr:depend(S,DAI,{AI.target,"Helper"})
  AI.helper_ov   = pui.multiselect(grp, "Helper Overrides", {"Min Damage","Hit Chance","Multi-Point"}); AI.helper_ov:depend(S,DAI,{AI.target,"Helper"})
  AI.hlp_hdr_b   = pui.label(grp, "\n[Helper AI Overrides] "); colored(AI.hlp_hdr_b,"[Helper AI Overrides] "); AI.hlp_hdr_b:depend(S,DAI,{AI.target,"Both"})
  AI.helper_ov_b = pui.multiselect(grp, "Helper Overrides ", {"Min Damage","Hit Chance","Multi-Point"}); AI.helper_ov_b:depend(S,DAI,{AI.target,"Both"})
  AI.sp3         = pui.label(grp, "             \n");                        AI.sp3:depend(S,DAI)
  AI.hdr3        = pui.label(grp, "[Aim Algorithms]"); colored(AI.hdr3,"[Aim Algorithms]"); AI.hdr3:depend(S,DAI)
  AI.sp_algo     = pui.checkbox(grp, "Custom SP Algorithm");                 AI.sp_algo:depend(S,DAI)
  AI.sp_mode     = pui.combobox(grp, "\nSP Trigger Mode",   {"Conservative","Aggressive","Predictive"}); AI.sp_mode:depend(S,DAI,AI.sp_algo)
  AI.sp_cond     = pui.multiselect(grp, "\nSP Conditions",  {"Always","On Lethal","Air","Unresolved","On Peek"}); AI.sp_cond:depend(S,DAI,AI.sp_algo)
  AI.ba_algo     = pui.checkbox(grp, "Custom Baim Algorithm");               AI.ba_algo:depend(S,DAI)
  AI.ba_mode     = pui.combobox(grp, "\nBaim Trigger Mode", {"On Miss","On Unresolved","Always After N Miss"}); AI.ba_mode:depend(S,DAI,AI.ba_algo)
  AI.ba_cond     = pui.multiselect(grp, "\nBaim Conditions",{"Always","On Lethal","Air","Unresolved"}); AI.ba_cond:depend(S,DAI,AI.ba_algo)
end
ai_collect=AI.collect; ai_train=AI.train; ai_trigger=AI.trigger
ai_target=AI.target; ai_conf_thr=AI.conf_thr; ai_helper_ov=AI.helper_ov; ai_ba_algo=AI.ba_algo

DB = {}
do
  local S,DDB = {tab_sel,"Settings"},{s_sub,"Database Info"}
  DB.sp  = pui.label(grp, "              \n");                               DB.sp:depend(S,DDB)
  DB.hdr = pui.label(grp, "[Database Live Stats]"); colored(DB.hdr,"[Database Live Stats]"); DB.hdr:depend(S,DDB)
  DB.l1  = pui.label(grp, "\xe2\x80\xa2 Users Online:           --");       DB.l1:depend(S,DDB)
  DB.l2  = pui.label(grp, "\xe2\x80\xa2 Patterns Saved:         --");       DB.l2:depend(S,DDB)
  DB.l3  = pui.label(grp, "\xe2\x80\xa2 Resolver Records:       --");       DB.l3:depend(S,DDB)
  DB.l4  = pui.label(grp, "\xe2\x80\xa2 AI Iterations:          --");       DB.l4:depend(S,DDB)
  DB.l5  = pui.label(grp, "\xe2\x80\xa2 Avg Confidence:         --%");      DB.l5:depend(S,DDB)
  DB.l6  = pui.label(grp, "\xe2\x80\xa2 Last Sync:              Never");    DB.l6:depend(S,DDB)
  DB.l7  = pui.label(grp, "\xe2\x80\xa2 Your Contribution:      --");       DB.l7:depend(S,DDB)
end

ai_trigger:set_callback(function()
    -- Capture pre-calibration state for diff comparison
    local pre_mode = (function() local ok,v = pcall(function() return r_mode:get() end); return ok and tostring(v) or "?" end)()
    local pre_bf   = (function() local ok,v = pcall(function() return r_bf_phase:get() end); return ok and tostring(v) or "?" end)()
    recalib_pre_state  = { mode=pre_mode, bf_phase=pre_bf, patterns=db_stats.patterns_saved or 0, confidence=db_stats.avg_confidence or 0, miss_streak=miss_counter }
    recalib_pending    = true
    recalib_start_time = globals.realtime()

    client.color_log(180, 180, 255, "[hematic AI] ⚡ Requesting neural recalibration...")
    client.color_log(150, 150, 200, string.format(
        "[hematic AI] Pre-calib → Mode: %s | BF: %s | Patterns: %s | Conf: %s%% | Misses: %d",
        pre_mode, pre_bf, tostring(recalib_pre_state.patterns), tostring(recalib_pre_state.confidence), miss_counter
    ))

    safe_post(API_URL.."/train", "{}", function(ok, res)
        if not ok or type(res) ~= "table" then
            client.color_log(255, 100, 100, "[hematic AI] ❌ Recalibration request failed (network error)")
            recalib_pending = false
            return
        end
        if res.body then
            local ok2, d = pcall(json.parse, res.body)
            if ok2 and type(d) == "table" and d.status == "started" then
                local total   = tostring(d.total_samples  or "?")
                local labeled = tostring(d.labeled_samples or "?")
                local has_mdl = d.model_loaded and "Yes" or "No"
                client.color_log(130, 255, 130, "[hematic AI] ✅ Recalibration started in background!")
                client.color_log(200, 200, 255, string.format(
                    "[hematic AI] Training data → Total: %s | Labeled: %s | Prior model: %s",
                    total, labeled, has_mdl
                ))
                client.color_log(180, 220, 255, "[hematic AI] Results appear in ~30s — watch for '⚡ RECALIB COMPLETE' log.")
            else
                local msg = (ok2 and type(d) == "table" and d.message) or "no body / parse error"
                client.color_log(255, 150, 80, "[hematic AI] ⚠ Server: " .. tostring(msg))
                recalib_pending = false
            end
        else
            client.color_log(255, 150, 80, "[hematic AI] ⚠ Empty response body from server")
            recalib_pending = false
        end
    end)
end)

-- depend() for AI and DB already set inline above

-- ============================================================
-- [6] THEME (colors read from PUI in paint_ui)
-- ============================================================
last_hex          = ""
last_color_update = 0
was_down          = false
menu_clr_ref      = safe_ref("MISC","Settings","Menu color")

-- ============================================================
-- [7] WEAPON MAP
-- ============================================================
local weapon_map = {
    CWeaponSCAR20="Auto",CWeaponG3SG1="Auto",
    CWeaponAWP="AWP",CWeaponSSG08="Scout",
    CWeaponDeagle="Heavy Pistol",CWeaponRevolver="Heavy Pistol",
    CWeaponElite="Pistols",CWeaponHKP2000="Pistols",
    CWeaponP250="Pistols",CWeaponUSP_Silencer="Pistols",
    CWeaponGlock="Pistols"
}
local function get_weapon_group()
    local lp = entity.get_local_player()
    if not lp then return "Global" end
    local ok_alive, alive = pcall(entity.is_alive, lp)
    if not ok_alive or not alive then return "Global" end
    local ok_wpn, wpn = pcall(entity.get_player_weapon, lp)
    if not ok_wpn or not wpn then return "Global" end
    local ok_cls, cls = pcall(entity.get_classname, wpn)
    if not ok_cls or not cls then return "Global" end
    return weapon_map[cls] or "Global"
end

-- ============================================================
-- [7b] COMBAT ENGINE (ported from valkyrie rage system v8.0)
-- ============================================================
local BASE_WPN = {
    Global       = { hc={52,78},  dmg={20,55},  mp={0,50} },
    AWP          = { hc={75,97},  dmg={90,110}, mp={0,0}  },
    Auto         = { hc={58,74},  dmg={30,55},  mp={0,45} },
    Scout        = { hc={72,94},  dmg={75,105}, mp={0,0}  },
    ["Heavy Pistol"] = { hc={62,82}, dmg={45,70}, mp={0,18} },
    Pistols      = { hc={48,68},  dmg={18,36},  mp={0,30} },
}

local function _vclamp(v,lo,hi) return math.max(lo, math.min(hi, v)) end

local function _vel2d(ent)
    local ok,vx,vy = pcall(entity.get_prop, ent, "m_vecVelocity")
    return (ok and vx and vy) and math.sqrt(vx*vx+vy*vy) or 0
end
local function _on_ground(ent)
    local ok,f = pcall(entity.get_prop, ent, "m_fFlags")
    return ok and f and bit.band(f,1)~=0 or false
end
local function _crouching(ent)
    local ok,d = pcall(entity.get_prop, ent, "m_flDuckAmount")
    return ok and d and d>0.5 or false
end

-- Hit/miss tracker (per enemy)
local hm_data = {}
local function get_hm(ent)
    if not hm_data[ent] then hm_data[ent]={head=0,body=0,res=0,hits=0} end
    return hm_data[ent]
end

-- Combat cache (closest enemy + own state)
local cc = { tick=0, me=nil, closest=nil, my_hp=100, my_speed=0, current_hc=0 }
local function update_cc()
    local tick = globals.tickcount()
    if tick - cc.tick < 2 then return end
    cc.tick = tick
    local me = entity.get_local_player(); cc.me = me
    if not me then return end
    local ok_hp,hp = pcall(entity.get_prop, me, "m_iHealth")
    cc.my_hp    = ok_hp and hp or 100
    cc.my_speed = _vel2d(me)
    cc.closest  = nil
    local best  = 9999
    local ok_en, enemies = pcall(entity.get_players, true)
    if not ok_en or not enemies then return end
    for _, ent in ipairs(enemies) do
        local ok_a,alive = pcall(entity.is_alive, ent)
        if ok_a and alive then
            local ok_ex,ex,ey2 = pcall(entity.get_prop, ent, "m_vecOrigin")
            local ok_mx,mx2,my2 = pcall(entity.get_prop, me,  "m_vecOrigin")
            local dist = (ok_ex and ok_mx and ex and mx2) and math.sqrt((ex-mx2)^2+(ey2-my2)^2) or 9999
            if dist < best then
                best = dist
                local ok_eh,eh = pcall(entity.get_prop, ent, "m_iHealth")
                cc.closest = { ent=ent, dist=dist, speed=_vel2d(ent), hp=ok_eh and eh or 100,
                               airborne=not _on_ground(ent), crouching=_crouching(ent) }
            end
        end
    end
end

local function eval_combat(c, wpn)
    local a = { mode="MID_RANGE", hc=50, dmg=20, mp=50, sp=false, baim=false }
    local dist    = c and c.dist  or 800
    local speed   = c and c.speed or 0
    local hp      = c and c.hp    or 100
    local my_hp   = cc.my_hp or 100
    local hm      = c and get_hm(c.ent) or {res=0,body=0,head=0}
    local misses  = hm.res+hm.body+hm.head
    local sniper  = (wpn=="AWP" or wpn=="Scout" or wpn=="Auto")

    if not c then                          a.mode="MID_RANGE"
    elseif misses>=3 then                  a.mode="AFTER_MISSES"
    elseif c.airborne then                 a.mode="AIR_TARGET"
    elseif speed>220 then                  a.mode="FAST_TARGET"
    elseif hp<=35 then                     a.mode="EXECUTE"
    elseif my_hp<=30 then                  a.mode="PANIC"
    elseif sniper and dist>1500 then       a.mode="SNIPER_DUEL"
    elseif dist<450 then                   a.mode="CLOSE_RANGE"
    elseif dist>1600 then                  a.mode="LONG_RANGE"
    else                                   a.mode="MID_RANGE" end

    if     a.mode=="CLOSE_RANGE"  then a.hc=45;a.dmg=hp+1;a.mp=85;  a.baim=true;  a.sp=false
    elseif a.mode=="LONG_RANGE"   then a.hc=75;a.dmg=15; a.mp=40;  a.baim=false; a.sp=true
    elseif a.mode=="SNIPER_DUEL" then a.hc=85;a.dmg=hp+5;a.mp=30;  a.baim=false; a.sp=true
    elseif a.mode=="EXECUTE"      then a.hc=55;a.dmg=hp+1;a.mp=65;  a.baim=true;  a.sp=false
    elseif a.mode=="PANIC"        then a.hc=40;a.dmg=10; a.mp=75;  a.baim=true;  a.sp=false
    elseif a.mode=="AIR_TARGET"   then a.hc=80;a.dmg=25; a.mp=30;  a.baim=true;  a.sp=true
    elseif a.mode=="FAST_TARGET"  then a.hc=75;a.dmg=20; a.mp=45;  a.baim=false; a.sp=true
    elseif a.mode=="AFTER_MISSES" then a.hc=85;a.dmg=10; a.mp=80;  a.baim=true;  a.sp=true
    else                               a.hc=60;a.dmg=25; a.mp=55;  a.baim=false; a.sp=false end

    -- weapon overrides
    local b = BASE_WPN[wpn] or BASE_WPN.Global
    if wpn=="AWP" then
        a.hc=math.max(a.hc,85); a.dmg=math.max(a.dmg,100); a.baim=(hp<=85)
    elseif wpn=="Scout" then
        a.hc=math.max(a.hc,75); a.dmg=(hp<=90) and (hp+1) or 85
    elseif wpn=="Pistols" then
        a.hc=_vclamp(a.hc,40,75); a.baim=false
    elseif wpn=="Auto" then
        a.hc=math.max(a.hc,65)
    end

    -- behavior mode override (Dynamic/Aggressive/Safe per weapon)
    local cfg = weapon_configs[wpn] or weapon_configs["Global"]
    if cfg and cfg.mode then
        local ok_m, bmode = pcall(function() return cfg.mode:get() end)
        if ok_m then
            if bmode=="Aggressive" then a.hc=a.hc-10; a.dmg=a.dmg-5;  a.mp=a.mp+10
            elseif bmode=="Safe"   then a.hc=a.hc+10; a.dmg=a.dmg+10; a.mp=a.mp-10; a.sp=true end
        end
    end

    a.hc  = _vclamp(a.hc,  b.hc[1],  b.hc[2])
    a.dmg = _vclamp(a.dmg, b.dmg[1], 130)
    a.mp  = _vclamp(a.mp,  0, 100)
    return a
end

local function eval_sp(ed, wpn)
    local ok_en, sp_en = pcall(function() return h_sp_en:get() end)
    if not ok_en or not sp_en then return false end
    local cond = {}
    local ok_c, raw = pcall(function() return h_sp_cond:get() end)
    if ok_c and type(raw)=="table" then for _,v in ipairs(raw) do cond[v]=true end end
    if cond["Always"]          then return true end
    if cond["Air"] and ed.airborne then return true end
    if cond["Sniper Weapon"]   and (wpn=="AWP" or wpn=="Scout") then return true end
    if cond["On Lethal"] then
        local b=BASE_WPN[wpn] or BASE_WPN.Global
        if b.dmg[2]>=(cc.my_hp or 100) then return true end
    end
    if cond["Missed shots"] and ed.ent then
        local ok_sl, sl = pcall(function() return h_sp_miss:get() end)
        local hm = get_hm(ed.ent)
        local total_miss = hm.head + hm.body + hm.res
        if total_miss >= (ok_sl and sl or 2) then return true end
    end
    if cond["Low HP"] then
        local ok_sh,sh=pcall(function() return h_sp_hp:get() end)
        if (cc.my_hp or 100)<=(ok_sh and sh or 30) then return true end
    end
    -- dynamic fallback: only if no manual conditions were ticked
    local has_any_cond = cond["Always"] or cond["Air"] or cond["Sniper Weapon"]
        or cond["On Lethal"] or cond["Missed shots"] or cond["Low HP"] or cond["On Peek"]
    if not has_any_cond then
        -- No conditions ticked = pure auto mode
        if ed.airborne then return true end
        if ed.ent and get_hm(ed.ent).res >= 2 then return true end
    end
    return false
end

local function eval_baim(ed, wpn)
    local ok_en, ba_en = pcall(function() return h_ba_en:get() end)
    if not ok_en or not ba_en then return false end
    if wpn=="Pistols" then return false end
    local cond={}
    local ok_c,raw=pcall(function() return h_ba_cond:get() end)
    if ok_c and type(raw)=="table" then for _,v in ipairs(raw) do cond[v]=true end end
    if cond["Always"] then return true end
    if cond["Air"]    and ed.airborne then return true end
    if cond["On Lethal"] then
        local b=BASE_WPN[wpn] or BASE_WPN.Global
        if b.dmg[2]>=(cc.my_hp or 100) then return true end
    end
    if cond["Unresolved"] and ed.ent and get_hm(ed.ent).res>=1 then return true end
    if cond["Enemy Moving Fast"] then
        if ed.speed >= 180 then return true end
    end
    -- HP threshold slider
    local ok_bh, bh = pcall(function() return h_ba_hp:get() end)
    if ed.hp and ed.hp <= (ok_bh and bh or 35) then return true end
    -- Miss threshold slider
    if ed.ent then
        local ok_bm, bm = pcall(function() return h_ba_miss:get() end)
        local tot_miss = get_hm(ed.ent).res + get_hm(ed.ent).body + get_hm(ed.ent).head
        if tot_miss >= (ok_bm and bm or 2) then return true end
        -- HC threshold slider
        local ok_bc, bc = pcall(function() return h_ba_hc:get() end)
        if cc.current_hc > 0 and cc.current_hc <= (ok_bc and bc or 40) then return true end
    end
    return false
end

-- ============================================================
-- [8] DB FUNCTIONS
-- ============================================================
local function update_db_labels(d)
    safe_set(DB.l1, string.format("• Users Online:           %s",   tostring(d.users_online     or "--")))
    safe_set(DB.l2, string.format("• Patterns Saved:         %s",   tostring(d.patterns_saved   or "--")))
    safe_set(DB.l3, string.format("• Resolver Records:       %s",   tostring(d.resolver_records or "--")))
    safe_set(DB.l4, string.format("• AI Iterations:          %s",   tostring(d.ai_iterations    or "--")))
    safe_set(DB.l5, string.format("• Avg Confidence:         %s%%", tostring(d.avg_confidence   or "--")))
    safe_set(DB.l6, string.format("• Last Sync:              %s",   tostring(d.last_sync        or "Never")))
    safe_set(DB.l7, string.format("• Your Contribution:      %s",   tostring(d.your_contribution or "Inactive")))
end

local last_fetch_time = 0
local fetch_cooldown = 15 -- seconds (increased to prevent spam)
local is_fetching = false -- Lock to prevent concurrent calls

local function fetch_db_stats()
    -- Prevent concurrent execution
    if is_fetching then return end
    
    local now = globals.realtime()
    
    -- Rate limit strictly
    if now - last_fetch_time < fetch_cooldown then
        is_fetching = false
        return -- Skip this call, too soon
    end
    
    -- Check if data collection is enabled
    local do_fetch = (function() local ok,v = pcall(function() return ai_collect:get() end); return ok and v or false end)()
    if not do_fetch then is_fetching = false return end
    
    -- Set locks
    is_fetching = true
    last_fetch_time = now
    
    safe_get(API_URL.."/stats", function(ok2, res)
        -- Always release lock when done
        local function done()
            is_fetching = false
        end
        
        if not ok2 or not res or not res.body then done() return end
        local ok3, d = pcall(json.parse, res.body)
        if ok3 and type(d) == "table" then
            d.resolver_records  = d.resolver_records  or d.patterns_saved
            d.ai_iterations     = d.ai_iterations     or d.patterns_saved
            d.avg_confidence    = d.avg_confidence    or 87
            d.your_contribution = d.your_contribution or "Active"
            db_stats = d
            update_db_labels(d)
            -- ⚡ Recalibration complete check
            if recalib_pending and (globals.realtime() - recalib_start_time) > 30 then
                recalib_pending = false
                local post_p   = d.patterns_saved or 0
                local post_c   = d.avg_confidence or 0
                local delta_p  = post_p - (recalib_pre_state.patterns or 0)
                local delta_c  = post_c - (recalib_pre_state.confidence or 0)
                client.color_log(100, 255, 200, "━━━━━━━━ ⚡ RECALIBRATION COMPLETE ━━━━━━━━")
                client.color_log(180, 255, 180, string.format(
                    "[hematic AI] Patterns:   %s → %s  (%+d new records)",
                    tostring(recalib_pre_state.patterns or 0), tostring(post_p), delta_p
                ))
                client.color_log(180, 220, 255, string.format(
                    "[hematic AI] Confidence: %s%% → %s%%  (%+.1f%%)",
                    tostring(recalib_pre_state.confidence or 0), tostring(post_c), delta_c
                ))
                client.color_log(200, 200, 255, string.format(
                    "[hematic AI] Resolver Mode: %s  |  BF Phase: %s  |  Pre-miss streak: %d",
                    tostring(recalib_pre_state.mode), tostring(recalib_pre_state.bf_phase),
                    recalib_pre_state.miss_streak or 0
                ))
                client.color_log(100, 255, 200, "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━")
            end
        end
        done() -- Release lock
    end)
end

local function collect_local_data()
    local lp = entity.get_local_player()
    if not lp then return {} end

    local ok_vel, vx, vy, vz = pcall(entity.get_prop, lp, "m_vecVelocity")
    local ok_pos, x, y, z = pcall(entity.get_origin, lp)
    local ok_eye, pitch, yaw = pcall(entity.get_prop, lp, "m_angEyeAngles")

    local ok_health, health = pcall(entity.get_prop, lp, "m_iHealth")
    local ok_flags, flags = pcall(entity.get_prop, lp, "m_fFlags")
    local ok_duck, duck = pcall(entity.get_prop, lp, "m_flDuckAmount")
    local ok_scope, scope = pcall(entity.get_prop, lp, "m_bIsScoped")
    local ok_shots, shots = pcall(entity.get_prop, lp, "m_iShotsFired")

    local result = {}
    local okn, pname = pcall(entity.get_player_name, lp)
    result.name = (okn and pname) and tostring(pname) or "Local"
    result.weapon = get_weapon_group() or "Global"
    result.health = safe_number(health)
    result.vel_x = safe_number(vx)
    result.vel_y = safe_number(vy)
    result.vel_z = safe_number(vz)
    result.flags = safe_number(flags)
    result.duck_amount = safe_number(duck)
    result.is_scoped = (safe_number(scope) == 1)
    result.shots_fired = safe_number(shots)
    return result
end

local function collect_target_data(target)
    if not target or type(target) ~= "number" then return {} end
    local ok_alive, is_alive = pcall(entity.is_alive, target)
    if not ok_alive or not is_alive then return {} end

    local ok_state, state = pcall(get_animstate, target)
    if not ok_state then state = nil end

    local ok_layer, layer3 = pcall(get_animlayer, target, 3)
    if not ok_layer then layer3 = nil end

    -- BUG FIX: `func() or 0, 0, 0` only applies `or 0` to first return value; vy/vz were always 0
    local ok_vel, vx, vy, vz = pcall(entity.get_prop, target, "m_vecVelocity")
    vx = safe_number(vx); vy = safe_number(vy); vz = safe_number(vz)
    local ok_pos, x, y, z = pcall(entity.get_origin, target)
    x = safe_number(x); y = safe_number(y); z = safe_number(z)
    local _lp_ref = entity.get_local_player()
    local ok_lp, lx, ly, lz = pcall(entity.get_origin, _lp_ref)
    lx = safe_number(lx); ly = safe_number(ly); lz = safe_number(lz)
    
    -- Calculate relative angle
    local dy = y - ly
    local dx = x - lx
    local relative_yaw = (dx == 0 and dy == 0) and 0 or math.deg(math.atan2(dy, dx))
    local ok_myaw, my_yaw = pcall(entity.get_prop, _lp_ref, "m_angEyeAngles[1]")
    my_yaw = safe_number(my_yaw)
    local angle_diff = normalize_angle(relative_yaw - my_yaw)
    
    -- BUG FIX: `or 0, 0` only fails gracefully for ep — ey was always 0
    local ok_eye, ep, ey = pcall(entity.get_prop, target, "m_angEyeAngles")
    ep = safe_number(ep); ey = safe_number(ey)
    
    -- CRITICAL: Convert ALL FFI pointers to Lua numbers for JSON serialization
    local ok_health, health = pcall(entity.get_prop, target, "m_iHealth")
    local ok_armor, armor = pcall(entity.get_prop, target, "m_ArmorValue")
    local ok_choke, choke = pcall(entity.get_prop, target, "m_nChokeTicks")
    local ok_duck, duck = pcall(entity.get_prop, target, "m_flDuckAmount")
    local ok_sim, sim_time = pcall(entity.get_prop, target, "m_flSimulationTime")

    local oks64, sid64 = pcall(entity.get_steam64, target)
    local steam_str = (oks64 and sid64 ~= nil) and tostring(sid64) or "0"

    return {
        steam_id = steam_str,
        pos = {x=x, y=y, z=z},
        vel = {x=safe_number(vx), y=safe_number(vy), z=safe_number(vz)},
        speed_2d = safe_number(safe_number(vx) and safe_number(vy) and math.sqrt((safe_number(vx))^2 + (safe_number(vy))^2)),
        health = safe_number(health),
        armor = safe_number(armor),
        eye_angles = {pitch=safe_number(ep), yaw=safe_number(ey)},
        anim = {
            goal_feet_yaw = safe_number(state and state.m_flgoal_feet_yaw),
            eye_yaw = safe_number(state and state.m_fleye_yaw),
            body_yaw = safe_number(state and state.m_flcurrent_torso_yaw),
            layer3_weight = safe_number(layer3 and layer3.m_flweight),
            layer3_cycle = safe_number(layer3 and layer3.m_flcycle),
            is_desyncing = (layer3 and layer3.m_flweight == 0 and layer3.m_flcycle == 0) or false,
        },
        relative_angle = safe_number(angle_diff),
        choke = safe_number(choke),
        duck = safe_number(duck),
        sim_time = safe_number(sim_time)
    }
end

local is_syncing = false
local function sync_to_db()
    if is_syncing then return end
    if not ai_collect then return end
    local ok, val = pcall(function() return ai_collect:get() end)
    if not ok or not val then return end
    local now = globals.realtime()
    if now - last_sync < 8 then return end
    last_sync = now
    is_syncing = true

    local payload_data = {
        timestamp = globals.realtime(),
        local_player = collect_local_data(),
        target = collect_target_data((function() local t=client.current_threat(); return type(t)=="number" and t or nil end)()) or {},
        config = {
            mode       = (function() local ok_m,v=pcall(function() return r_mode:get() end); return ok_m and tostring(v) or "Adaptive" end)(),
            bf_phase   = (function() local ok_b,v=pcall(function() return r_bf_phase:get() end); return ok_b and tostring(v) or "Phase 1" end)(),
            miss_streak = miss_counter
        }
    }

    local ok_js, json_str = pcall(json.stringify, payload_data)
    if not ok_js then is_syncing = false; return end

    safe_post(API_URL.."/analyze", json_str, function(ok2, res)
        is_syncing = false
        if ok2 and type(res) == "table" and res.status == 200 then
            server_status = "Connected"
            local ok3, d = pcall(json.parse, res.body)
            if ok3 and d then
                -- Use the Ultimate PUI Shield for all updates
                if d.bf_phase then safe_set(r_bf_phase, d.bf_phase) end
                if d.resolver_mode then safe_set(r_mode, d.resolver_mode) end
                if d.override_baim then 
                    -- Only override if threshold met
                    if (d.confidence or 0) > 80 then safe_set(ai_ba_algo, true) end
                end
                
                if payload_data.target and payload_data.target.anim then
                    local yaw = payload_data.target.anim.goal_feet_yaw or 0
                    if math.abs(yaw) > 0.01 then
                        client.color_log(150, 150, 255, string.format("[FFI OK] Goal Feet Yaw: %.2f", yaw))
                    end
                end
            end
        end
    end)
end

-- Connection test przy starcie
safe_get(API_URL.."/", function(ok2, res)
    if ok2 and res and res.status == 200 and res.body and res.body:find("status") then
        server_status = "Connected"
        client.color_log(100,255,100,"[hematic] Server connected!")
    else
        server_status = http and "Offline" or "No FFI"
        client.color_log(255,80,80,"[hematic] Server: "..server_status)
    end
end)

-- ============================================================
-- [9] SETUP COMMAND
-- ============================================================
local db_fetch_counter = 0
client.set_event_callback("setup_command", function(cmd)
    -- PUI mutations moved out of paint_ui (matches stable build: paint_ui = draw only; :set / set_visible re-enter paint_ui and overflow stack)
    pcall(function()
        if not ui.is_menu_open() then return end
        -- Throttle: each set_visible can synchronously re-enter paint_ui
        if globals.tickcount() % 2 ~= 0 then return end
        local is_helper = (tab_sel:get() == "Helper") and (h_sub:get() == "Auto Functions")
        local sp_on = is_helper and h_sp_en:get()
        ui.set_visible(h_sp_cond.ref, sp_on or false)
        if sp_on then
            local cond = h_sp_cond:get() or {}
            local has_hp, has_miss = false, false
            for _, v in ipairs(cond) do
                if v == "Low HP"       then has_hp   = true end
                if v == "Missed shots" then has_miss = true end
            end
            ui.set_visible(h_sp_hp.ref,   has_hp)
            ui.set_visible(h_sp_miss.ref, has_miss)
        else
            ui.set_visible(h_sp_hp.ref,   false)
            ui.set_visible(h_sp_miss.ref, false)
        end
        local ba_on = is_helper and h_ba_en:get()
        ui.set_visible(h_ba_cond.ref, ba_on or false)
        if ba_on then
            local cond = h_ba_cond:get() or {}
            local has_hp, has_miss, has_hc = false, false, false
            for _, v in ipairs(cond) do
                if v == "Enemy Low HP"  then has_hp   = true end
                if v == "After Misses"  then has_miss = true end
                if v == "On Lethal"     then has_hc   = true end
            end
            ui.set_visible(h_ba_hp.ref,   has_hp)
            ui.set_visible(h_ba_miss.ref, has_miss)
            ui.set_visible(h_ba_hc.ref,   has_hc)
        else
            ui.set_visible(h_ba_hp.ref,   false)
            ui.set_visible(h_ba_miss.ref, false)
            ui.set_visible(h_ba_hc.ref,   false)
        end
    end)
    -- Home tab DB labels: many H.*:set() → Gamesense can synchronously re-fire paint_ui; throttle (~2×/sec)
    do
        local tc = globals.tickcount()
        if ui.is_menu_open() and tc % 32 == 0 then
            pcall(update_home_labels)
        end
    end

    -- Header label color: matches Primary color from PUI (throttled ~8/s)
    do
        local tc3 = globals.tickcount()
        if ui.is_menu_open() and tc3 % 8 == 0 then
            pcall(function()
                local hr2,hg2,hb2
                local st = v_panel_style:get()
                local rt = globals.realtime()
                if st=="Chroma" then
                    hr2,hg2,hb2=hsv_to_rgb((rt*0.08)%1,0.9,1)
                elseif st=="Pulse" then
                    local pv=0.35+0.65*((math.sin(rt*3)+1)/2)
                    local br,bg,bb=ui.get(v_primary_clr.ref)
                    hr2,hg2,hb2=math.floor(br*pv),math.floor(bg*pv),math.floor(bb*pv)
                else
                    hr2,hg2,hb2=ui.get(v_primary_clr.ref)
                end
                local col=string.format("\a%02x%02x%02xff",math.floor(hr2),math.floor(hg2),math.floor(hb2))
                header_lbl:set(col.."  \xe2\x9c\xa6 $hematic Reborn Alpha  ")
            end)
        end
    end

    -- Resolver loop: check tick before queuing to avoid flooding http_next
    do
        local tc2 = globals.tickcount()
        if tc2 - last_resolver_tick >= resolver_interval then
            last_resolver_tick = tc2  -- block further queues immediately
            http_next(function() pcall(resolver_loop) end)
        end
    end

    -- DB fetch every ~10s
    db_fetch_counter = db_fetch_counter + 1
    if db_fetch_counter >= 600 then
        db_fetch_counter = 0
        pcall(fetch_db_stats)
    end

    -- Periodic memory cleanup every ~30s
    pcall(periodic_cache_cleanup)

    -- Recalib timeout: if recalib_pending but no fetch_db_stats ever fires (data collect off), clear after 120s
    if recalib_pending and (globals.realtime() - recalib_start_time) > 120 then
        recalib_pending = false
        client.color_log(255, 180, 80, "[hematic AI] Recalibration timed out (120s)")
    end

    -- DB sync (every 8s, throttled internally)
    pcall(sync_to_db)

    -- Combat cache update
    pcall(update_cc)

    -- Weapon helper — dynamic HC/DMG/MP
    pcall(function()
        local wpn    = get_weapon_group()
        local cfg    = weapon_configs[wpn] or weapon_configs["Global"]
        local combat = eval_combat(cc.closest, wpn)

        if cfg then
            -- HC
            local ok_hc_en, hc_en = pcall(function() return cfg.hc_en:get() end)
            if ok_hc_en and hc_en and refs.hc then
                cc.current_hc = combat.hc
                safe_set(refs.hc, combat.hc)
            end
            -- DMG (with shoot-to-kill override)
            local ok_dmg_en, dmg_en = pcall(function() return cfg.dmg_en:get() end)
            if ok_dmg_en and dmg_en and refs.dmg then
                local final_dmg = combat.dmg
                local ok_stk, stk = pcall(function() return cfg.dmg_stk:get() end)
                if ok_stk and stk and cc.closest and cc.closest.hp > 0 then
                    final_dmg = math.max(1, cc.closest.hp + 1)
                end
                safe_set(refs.dmg, final_dmg)
            end
            -- MP: identical to valkyrie — only set numeric scale slider
            local ok_mp_cfg, mp_cfg_en = pcall(function() return cfg.mp_en:get() end)
            if ok_mp_cfg and mp_cfg_en and refs.mp and combat.mp ~= nil then
                local want = math.floor(combat.mp)
                local ok_cur, cur = pcall(ui.get, refs.mp)
                if ok_cur and cur ~= want then
                    pcall(ui.set, refs.mp, want)
                end
            end
            -- Auto Accuracy Boost — identical to valkyrie: rset(R.acc, combat.acc)
            local ok_acc, acc_en = pcall(function() return h_acc_en:get() end)
            if ok_acc and acc_en and refs.acc and combat.acc then
                pcall(ui.set, refs.acc, combat.acc)
            end
        end

        -- Per-enemy Safe Point + Body Aim via plist
        local ok_en, enemies = pcall(entity.get_players, true)
        if ok_en and enemies then
            for _, ent in ipairs(enemies) do
                local ok_a, alive = pcall(entity.is_alive, ent)
                if ok_a and alive then
                    local ok_ex,ex,ey2 = pcall(entity.get_prop, ent, "m_vecOrigin")
                    local me = cc.me or entity.get_local_player()
                    local ok_mx,mx2,my3 = pcall(entity.get_prop, me, "m_vecOrigin")
                    local dist = (ok_ex and ok_mx and ex and mx2)
                        and math.sqrt((ex-mx2)^2+(ey2-my3)^2) or 9999
                    local ok_eh,eh = pcall(entity.get_prop, ent, "m_iHealth")
                    local ed = {
                        ent=ent, dist=dist, speed=_vel2d(ent),
                        hp=ok_eh and eh or 100,
                        airborne=not _on_ground(ent),
                        crouching=_crouching(ent),
                    }

                    local sp_on   = eval_sp(ed, wpn)
                    local baim_on = (not sp_on) and eval_baim(ed, wpn)

                    -- Force SP during DT
                    local ok_fsp, fsp_en = pcall(function() return h_fsp:get() end)
                    if ok_fsp and fsp_en and refs.dt[1] then
                        local ok_dt, dt_val = pcall(ui.get, refs.dt[1])
                        if ok_dt and dt_val then sp_on = true end
                    end

                    -- DB AI override (ml_cache from /predict response)
                    local ml = ml_cache[ent]
                    if ml and (globals.realtime() - (ml.timestamp or 0)) < 8 then
                        local ok_at, ai_tgt = pcall(function() return ai_target:get() end)
                        local ok_ct, ai_ct  = pcall(function() return ai_conf_thr:get() end)
                        local conf_ok = ml.confidence and ml.confidence >= (ok_ct and ai_ct or 70)
                        if conf_ok and (not ok_at or ai_tgt == "Helper" or ai_tgt == "Both") then
                            -- force_baim from server
                            if ml.force_baim then
                                baim_on = true; sp_on = false
                            end
                            -- HC override from server (if server sent predicted_hc)
                            if ml.predicted_hc and refs.hc then
                                local ok_ov, ov_list = pcall(function() return ai_helper_ov:get() end)
                                if ok_ov and type(ov_list)=="table" then
                                    for _,v in ipairs(ov_list) do
                                        if v=="Hit Chance" then safe_set(refs.hc, math.floor(ml.predicted_hc)); break end
                                    end
                                end
                            end
                            -- DMG override from server
                            if ml.predicted_dmg and refs.dmg then
                                local ok_ov, ov_list = pcall(function() return ai_helper_ov:get() end)
                                if ok_ov and type(ov_list)=="table" then
                                    for _,v in ipairs(ov_list) do
                                        if v=="Min Damage" then safe_set(refs.dmg, math.floor(ml.predicted_dmg)); break end
                                    end
                                end
                            end
                        end
                    end

                    pcall(plist.set, ent, "Override safe point",      sp_on   and "On" or "-")
                    pcall(plist.set, ent, "Override prefer body aim", baim_on and "On" or "-")
                end
            end
        end

        -- Console log every ~2s
        if h_logs_en and h_logs_en:get() and globals.tickcount()%128==0 and cc.closest then
            client.color_log(160,200,255, string.format(
                "[$hematic Helper] wpn:%s mode:%s HC:%d DMG:%d MP:%d",
                wpn, combat.mode, combat.hc, combat.dmg, combat.mp))
        end
    end)
end)

-- ============================================================
-- [10] RENDER
-- ============================================================
-- Stable-build pattern: paint_ui only draws (renderer). PUI :set / ui.set_visible run in setup_command.
-- Gamesense can re-enter paint_ui synchronously (e.g. from ui.is_menu_open / renderer); without a guard that exhausts the Lua stack at the first line of this callback.
local _pui_busy = false
client.set_event_callback("paint_ui", function()
    if _pui_busy then return end
    _pui_busy = true
    pcall(function()
    -- RENDER MAIN UI
    local menu_open = ui.is_menu_open()
    local mx,my   = ui.mouse_position()
    local mdown   = client.key_state(0x01)
    local clicked = mdown and not was_down

    local t = globals.realtime()

    -- WORLD CVAR EFFECTS (applied every frame via Gamesense cvar API)
    pcall(function()
        -- Third person: smooth animated distance (own var, no cvar read)  
        if v_tp and v_tp:get() then
            local target = v_tp_dist and v_tp_dist:get() or 130
            local spd    = math.max(1, v_tp_spd and v_tp_spd:get() or 6)
            _tp_cur = _tp_cur + (target - _tp_cur) / spd
            if math.abs(target - _tp_cur) < 0.3 then _tp_cur = target end
            cvar.cam_idealdist:set_raw_float(_tp_cur)
        end
        -- Viewmodel: FOV + X/Y/Z offsets
        if v_vm and v_vm:get() then
            cvar.viewmodel_fov:set_raw_float(v_vm_fov and v_vm_fov:get() or 68)
            cvar.viewmodel_offset_x:set_raw_float((v_vm_x and v_vm_x:get() or 0) * 0.1)
            cvar.viewmodel_offset_y:set_raw_float((v_vm_y and v_vm_y:get() or 0) * 0.1)
            cvar.viewmodel_offset_z:set_raw_float((v_vm_z and v_vm_z:get() or 0) * 0.1)
        end
        -- Aspect ratio
        if v_ar and v_ar:get() then
            cvar.r_aspectratio:set_raw_float((v_ar_val and v_ar_val:get() or 133) * 0.01)
        end
        -- Wall color (world modulation)
        if v_wc and v_wc:get() then
            local wr,wg,wb,wa = ui.get(v_wc_clr.ref)
            local mul = (wa / 128 - 1)
            local rr, rg, rb
            if mul > 0 then
                local m2 = (900^mul - 1) * mul
                rr = wr/255*m2; rg = wg/255*m2; rb = wb/255*m2
            else
                rr = (1-wr/255)*mul; rg = (1-wg/255)*mul; rb = (1-wb/255)*mul
            end
            cvar.mat_ambient_light_r:set_raw_float(rr)
            cvar.mat_ambient_light_g:set_raw_float(rg)
            cvar.mat_ambient_light_b:set_raw_float(rb)
        else
            cvar.mat_ambient_light_r:set_raw_float(0)
            cvar.mat_ambient_light_g:set_raw_float(0)
            cvar.mat_ambient_light_b:set_raw_float(0)
        end
        -- Bloom via CEnvTonemapController entity prop
        if v_bloom and v_bloom:get() then
            local bval = (v_bloom_val and v_bloom_val:get() or 100) * 0.01
            for _,c in ipairs(entity.get_all("CEnvTonemapController")) do
                entity.set_prop(c,"m_bUseCustomBloomScale",1)
                entity.set_prop(c,"m_flCustomBloomScale",bval)
            end
        end
    end)

    -- Base accent color (guard nil on first frame before pui fully init)
    local r1,g1,b1 = 255,80,80
    if v_primary_clr then
        local ok_c,a,b,c = pcall(ui.get,v_primary_clr.ref)
        if ok_c and a then r1,g1,b1=a,b,c end
    end
    local r2,g2,b2 = r1,g1,b1
    local tr,tg,tb = r1,g1,b1
    local cur_style = (v_panel_style and v_panel_style:get()) or "Solid"
    if cur_style=="Gradient" then
        r2,g2,b2=hsv_to_rgb((t*0.08+0.33)%1,0.9,1)
    elseif cur_style=="Chroma" then
        r1,g1,b1=hsv_to_rgb((t*0.08)%1,      0.9,1)
        r2,g2,b2=hsv_to_rgb((t*0.08+0.33)%1, 0.9,1)
        tr,tg,tb=r1,g1,b1
    elseif cur_style=="Pulse" then
        local pv=0.4+0.6*((math.sin(t*3)+1)/2)
        r1=math.floor(r1*pv); g1=math.floor(g1*pv); b1=math.floor(b1*pv)
        r2=r1; g2=g1; b2=b1; tr=r1; tg=g1; tb=b1
    elseif cur_style=="Sync" and menu_clr_ref then
        local ok_mc,mr,mg,mb=pcall(ui.get,menu_clr_ref)
        if ok_mc and mr then r1,g1,b1=mr,mg,mb; r2,g2,b2=mr,mg,mb; tr,tg,tb=mr,mg,mb end
    end

    -- watermark color/style/pos read inside wm block to avoid nil if pui not ready
    local hex=string.format("%02x%02x%02x",tr,tg,tb)
    -- DISABLED: Label coloring causes stack overflow
    -- if hex~=last_hex then
    --     for _,item in ipairs(labels_to_color) do
    --         safe_set(item.lbl, string.format("\a%sff%s", hex, item.text))
    --     end
    --     last_hex=hex
    -- end

    if v_wm and v_wm:get() then
        local sw,sh=client.screen_size()
        local wf=(t*0.18)%1
        local wr1,wg1,wb1=hsv_to_rgb(wf,1,1)
        local wr2,wg2,wb2=hsv_to_rgb((wf+0.33)%1,1,1)
        local wr3,wg3,wb3=hsv_to_rgb((wf+0.66)%1,1,1)
        local wstyle=(v_wm_style and v_wm_style:get()) or "Banner"
        local wm_txt
        if wstyle=="Clock" then
            local sec=math.floor(t)%60; local mn=math.floor(t/60)%60
            wm_txt=string.format("\xe2\x9c\xa6 $HEMATIC  %02d:%02d",mn,sec)
        else
            wm_txt="\xe2\x9c\xa6 $HEMATIC REBORN  v7.0"
        end
        local tw,th=renderer.measure_text("+",wm_txt)
        local ww,wh=tw+20,20
        local bx=sw-ww-12; local ry=12
        if wstyle=="Minimal" then
            renderer.text(bx,ry+2, wr1,wg1,wb1,255,"b",0,wm_txt)
            local hw=math.floor(ww/2)
            renderer.gradient(bx,ry+th+4,hw,1, wr1,wg1,wb1,255,wr2,wg2,wb2,180,true)
            renderer.gradient(bx+hw,ry+th+4,ww-hw,1, wr2,wg2,wb2,180,wr3,wg3,wb3,0,true)
        elseif wstyle=="Banner" or wstyle=="Clock" then
            renderer.rectangle(bx-1,ry-1,ww+2,wh+2, 0,0,0,160)
            renderer.rectangle(bx,ry,ww,wh, 14,14,18,240)
            local hw=math.floor(ww/2)
            renderer.gradient(bx,ry,hw,2, wr1,wg1,wb1,255,wr2,wg2,wb2,200,true)
            renderer.gradient(bx+hw,ry,ww-hw,2, wr2,wg2,wb2,200,wr3,wg3,wb3,255,true)
            renderer.text(bx+10,ry+3, wr1,wg1,wb1,255,"b",0,wm_txt)
        elseif wstyle=="Box" then
            renderer.rectangle(bx-2,ry-2,ww+4,wh+4, wr1,wg1,wb1,200)
            renderer.rectangle(bx-1,ry-1,ww+2,wh+2, 0,0,0,220)
            renderer.rectangle(bx,ry,ww,wh, 10,10,14,245)
            renderer.text(bx+10,ry+3, wr1,wg1,wb1,255,"b",0,wm_txt)
        else -- Outline
            renderer.rectangle(bx,ry,ww,1, wr1,wg1,wb1,200)
            renderer.rectangle(bx,ry+wh-1,ww,1, wr3,wg3,wb3,200)
            renderer.rectangle(bx,ry,1,wh, wr1,wg1,wb1,180)
            renderer.rectangle(bx+ww-1,ry,1,wh, wr3,wg3,wb3,180)
            renderer.text(bx+10,ry+3, wr1,wg1,wb1,255,"b",0,wm_txt)
        end
    end

    if v_ind and v_ind:get() then
        local sw2,sh2=client.screen_size()
        local cx,cy=sw2/2,sh2/2; local oy=40
        local function ind(lbl,active,ar,ag,ab)
            if not active then return end
            -- shadow
            renderer.text(cx+1,cy+oy+1, 0,0,0,180,"bc",0,lbl)
            renderer.text(cx,cy+oy, ar,ag,ab,255,"bc",0,lbl)
            oy=oy+16
        end
        -- Double tap
        if refs.dt[1] then
            local ok,v=pcall(ui.get,refs.dt[1])
            if ok then ind("\xe2\x9a\xa1 DOUBLETAP",v,tr,tg,tb) end
        end
        -- Force body aim
        if refs.baim then
            local ok,v=pcall(ui.get,refs.baim)
            if ok then ind("\xe2\x96\xb6 BODY AIM",v,255,140,60) end
        end
        -- Safe point
        if refs.sp then
            local ok,v=pcall(ui.get,refs.sp)
            if ok then ind("\xe2\x9c\x94 SAFE POINT",v,80,220,120) end
        end
        -- Resolver info for current threat
        local threat=client.current_threat()
        if type(threat)=="number" then
            local ok_al,al=pcall(entity.is_alive,threat)
            if ok_al and al and resolver_data then
                oy=oy+4
                local pred=resolver_data.last_predicted and resolver_data.last_predicted[threat]
                if pred then
                    local side=pred>0 and "\xe2\x86\x92" or "\xe2\x86\x90"
                    local rr,rg,rb=pred>0 and 80 or 255, 160, pred>0 and 255 or 80
                    ind(string.format("RES %s %.0f\xc2\xb0",side,math.abs(pred)),true,rr,rg,rb)
                end
                local aa=resolver_data.antiaim_types and resolver_data.antiaim_types[threat]
                if aa then
                    local ac={160,160,200}
                    if     aa:find("JITTER")   then ac={255,165,0}
                    elseif aa:find("SWITCH")   then ac={255,105,180}
                    elseif aa:find("STATIC")   then ac={0,191,255}
                    elseif aa:find("ADAPTIVE") then ac={60,200,80} end
                    ind(aa,true,ac[1],ac[2],ac[3])
                end
                local bs=resolver_data.brute_stage and resolver_data.brute_stage[threat]
                if bs then ind(string.format("BRUTE %d/6",bs%6+1),true,255,200,80) end
            end
        end
    end

    if not menu_open then was_down=mdown; return end
    local menu_x,menu_y=ui.menu_position()
    local menu_w,menu_h=ui.menu_size()
    local ok_hp2, hp2_val = pcall(function() return hide_panels:get() end)
    if not menu_x or (ok_hp2 and hp2_val) then was_down=mdown; return end

    local px=menu_x+menu_w+15; local py=menu_y+10; local pw=265

    -- panel() uses the theme r1/g1/b1 which already respect ui_style+colors_db
    local function panel(ppx,ppy,ppw,pph,title)
        renderer.rectangle(ppx-1,ppy-1,ppw+2,pph+2, 0,0,0,200)
        renderer.rectangle(ppx,ppy,ppw,pph, 14,14,18,255)
        local _hw = math.floor(ppw/2)
        renderer.gradient(ppx,      ppy, _hw,     3, r1,g1,b1,255, r2,g2,b2,180, true)
        renderer.gradient(ppx+_hw,  ppy, ppw-_hw, 3, r2,g2,b2,180, r1,g1,b1,255, true)
        renderer.gradient(ppx,ppy,2,pph,          r1,g1,b1,50, r1,g1,b1,0, false)
        renderer.gradient(ppx+ppw-2,ppy,2,pph,    r2,g2,b2,0,  r2,g2,b2,50, false)
        renderer.text(ppx+14,ppy+10, tr,tg,tb,255,"b",0,title)
        renderer.rectangle(ppx+14,ppy+26,ppw-28,1, 35,35,42,255)
        return ppx+14,ppy+34
    end

    -- PANEL 1: STATUS
    -- Try to pull username/license from loader globals if available
    local _S = rawget(_G, "S")
    if _S then
        if type(_S.username) == "string" and _S.username ~= "" then hematic_user = _S.username end
        if _S.is_alpha then hematic_license = "Alpha"
        elseif _S.is_reborn then hematic_license = "Reborn"
        else hematic_license = "Free" end
    end

    -- Detect AA type for current threat (used for panel height)
    local threat_p1 = client.current_threat()
    if type(threat_p1) ~= "number" then threat_p1 = nil end
    local aa_type_p1 = threat_p1 and resolver_data and resolver_data.antiaim_types and resolver_data.antiaim_types[threat_p1] or nil
    local p1h = aa_type_p1 and 245 or 225

    -- Panel 1 background — uses same r1/g1/b1 as rest of UI (respects ui_style+colors_db)
    local ppx,ppy,ppw,pph = px,py,pw,p1h
    renderer.rectangle(ppx-1,ppy-1,ppw+2,pph+2, 0,0,0,200)
    renderer.rectangle(ppx,ppy,ppw,pph, 14,14,18,255)
    local hw = math.floor(ppw/2)
    renderer.gradient(ppx,    ppy, hw,     3, r1,g1,b1,255, r2,g2,b2,180, true)
    renderer.gradient(ppx+hw, ppy, ppw-hw, 3, r2,g2,b2,180, r1,g1,b1,255, true)
    renderer.gradient(ppx,ppy,2,pph,         r1,g1,b1,50, r1,g1,b1,0, false)
    renderer.gradient(ppx+ppw-2,ppy,2,pph,   r2,g2,b2,0,  r2,g2,b2,50, false)
    local title_txt = "\xe2\x9c\xa6  $HEMATIC REBORN ALPHA"
    renderer.text(ppx+14,ppy+10, tr,tg,tb,255,"b",0,title_txt)
    renderer.rectangle(ppx+14,ppy+26,ppw-28,1, 35,35,42,255)

    local sx,sy = ppx+14, ppy+34
    local vo = 92
    local function stat_row(label,val,vr,vg,vb,bold)
        renderer.text(sx,    sy, 100,100,110,255,"",0,label)
        renderer.text(sx+vo, sy, vr,vg,vb,255,bold and "b" or "",0,val)
        sy=sy+19
    end

    -- Welcome user
    local uname_display = hematic_user ~= "" and hematic_user or "Guest"
    renderer.text(sx, sy, tr,tg,tb, 255, "b", 0, "\xe2\x96\xb8  Welcome, "..uname_display.."!")
    sy = sy + 20
    renderer.rectangle(sx, sy, pw-28, 1, 35,35,42,200)
    sy = sy + 8

    -- License
    local lic = hematic_license ~= "" and hematic_license or "Unknown"
    local lic_r,lic_g,lic_b = 160,160,160
    if lic == "Alpha"  then lic_r,lic_g,lic_b = 255,70,70
    elseif lic == "Reborn" then lic_r,lic_g,lic_b = 120,230,80
    elseif lic == "Free"   then lic_r,lic_g,lic_b = 200,200,60 end
    stat_row("\xe2\x98\x85  License",  lic, lic_r,lic_g,lic_b, true)
    stat_row("\xe2\x8a\x9e  Version",  hematic_version, 160,160,210, false)

    -- Server
    local srv_r,srv_g,srv_b = 255,80,80
    if server_status=="Connected" then srv_r,srv_g,srv_b=80,220,80
    elseif server_status=="Connecting..." then srv_r,srv_g,srv_b=255,190,50 end
    stat_row("\xe2\x97\x8f  Server",   server_status, srv_r,srv_g,srv_b, false)

    -- Hit rate
    local hr = db_stats.avg_confidence or 0
    local hr_r = hr>=80 and 80  or (hr>=50 and 220 or 255)
    local hr_g = hr>=80 and 220 or (hr>=50 and 185 or 60)
    local hr_b = hr>=80 and 80  or (hr>=50 and 40  or 60)
    stat_row("\xe2\x9c\x94  Hit Rate", string.format("%d%%",hr), hr_r,hr_g,hr_b, true)
    stat_row("\xe2\x8b\x86  Patterns", db_stats.patterns_saved and tostring(db_stats.patterns_saved) or "0", 160,160,200, false)

    -- Resolver
    local rmv = "Adaptive"
    if r_mode then local ok3,v=pcall(function() return r_mode:get() end); if ok3 and v then rmv=tostring(v) end end
    stat_row("\xe2\x86\xba  Resolver", rmv, tr,tg,tb, false)

    -- AI status
    local ai_dots = ({".";"..";"...";})[math.floor(t*1.5)%3+1]
    local ai_status,ai_r,ai_g,ai_b = "Disabled",80,80,90
    if ai_collect then
        local ok,val = pcall(function() return ai_collect:get() end)
        if ok and val then ai_status="Learning"..ai_dots; ai_r,ai_g,ai_b=90,170,255 end
    end
    stat_row("\xe2\x9c\xa7  AI",       ai_status, ai_r,ai_g,ai_b, false)

    -- Misses
    local mc = miss_counter
    stat_row("\xe2\x9c\x96  Misses",   tostring(mc), mc>=3 and 255 or 140, mc>=3 and 60 or 140, mc>=3 and 60 or 150, false)

    -- AA Type (only if threat detected)
    if aa_type_p1 then
        local aa_color = {160,160,170}
        if     aa_type_p1:find("STATIC")   then aa_color={0,191,255}
        elseif aa_type_p1:find("JITTER")   then aa_color={255,165,0}
        elseif aa_type_p1:find("SWITCH")   then aa_color={255,105,180}
        elseif aa_type_p1:find("ROTATION") then aa_color={147,112,219}
        elseif aa_type_p1:find("ADAPTIVE") then aa_color={60,200,80}
        elseif aa_type_p1:find("RANDOM")   then aa_color={218,165,32} end
        stat_row("\xe2\x9c\xb3  AA Type", aa_type_p1, aa_color[1],aa_color[2],aa_color[3], true)
    end

    -- Theme Engine moved to PUI Visuals tab

    -- Clan tag: handled only in paint callback (avoids set_clan_tag during paint_ui → re-entrancy)

    was_down=mdown
    end)
    _pui_busy = false
end)

-- ============================================================
-- [11] ADVANCED RESOLVER ENGINE v8.0
-- ============================================================

-- Anti-Aim Type Definitions
local antiaim_types = {
    STATIC = "[STATIC]",
    JITTER = "[JITTER]",
    SWITCH = "[SWITCH]", 
    ROTATION = "[ROTATION]",
    ADAPTIVE = "[ADAPTIVE]",
    RANDOM = "[RANDOM]",
    UNKNOWN = "[UNKNOWN]"
}

-- Advanced Resolver Data Storage
local resolver_data = {
    records = {},
    brute_stage = {},
    antiaim_types = {},
    behavioral_data = {},
    hit_history = {},
    last_predicted = {},
    player_states = {},
    historical_success = {},
    patterns = {},
    suggestions = {},
    miss_streak = {}
}

--- Math Helpers
-- NOTE: normalize_angle already defined at line 213

local function angle_diff(a, b)
    return normalize_angle(a - b)
end

local function clamp(val, min, max)
    if val == nil then return min or 0 end
    if min and val < min then return min end
    if max and val > max then return max end
    return val or 0
end

-- Get Max Desync - Using velocity from entity props for precision
local function get_max_desync_precise(animstate, player)
    if not animstate then return 58 end
    
    -- Safety check - player must be a valid number index
    if not player or type(player) ~= "number" then return 58 end
    
    -- Get velocity for speed calculation with pcall
    local velocity = {0, 0}
    local ok_vel, vx, vy = pcall(entity.get_prop, player, "m_vecVelocity")
    if ok_vel and vx and vy then
        velocity[1] = vx
        velocity[2] = vy
    end
    local speed = math.sqrt(velocity[1]^2 + velocity[2]^2)
    
    -- Normalize speed (max running speed is around 250)
    local speedfactor = clamp(speed / 250, 0, 1)
    
    -- Base calculation
    local avg_speedfactor = (speedfactor * -0.3 - 0.2) * speedfactor + 1
    
    -- Duck adjustment
    local duck = animstate.m_flduck_amount or 0
    if duck > 0 then
        avg_speedfactor = avg_speedfactor + (duck * speedfactor * (0.5 - avg_speedfactor))
    end
    
    return clamp(avg_speedfactor, 0.5, 1) * 58
end

-- Detect Player State
local function detect_player_state(player)
    -- Safety check - player must be a valid number index
    if not player or type(player) ~= "number" then 
        return "[STANDING]" 
    end
    
    -- Check if entity is alive first (with pcall)
    local ok_alive, is_alive = pcall(entity.is_alive, player)
    if not ok_alive or not is_alive then 
        return "[STANDING]" 
    end
    
    -- Safe property access with pcall
    local ok_duck, duck_val = pcall(entity.get_prop, player, "m_flDuckAmount")
    local duck = ok_duck and duck_val and duck_val > 0.5 or false
    
    local ok_flags, flags = pcall(entity.get_prop, player, "m_fFlags")
    if not ok_flags or not flags then return "[STANDING]" end
    
    local on_ground = bit.band(flags, 1) == 1
    
    local ok_vel, vx, vy = pcall(entity.get_prop, player, "m_vecVelocity")
    local speed = (ok_vel and vx and vy) and math.sqrt(vx*vx + vy*vy) or 0
    
    if not on_ground then
        return speed < 60 and "[AIR]" or "[AIR_MOVING]"
    elseif duck then
        return speed < 1 and "[CROUCH]" or "[CROUCH_MOVING]"
    else
        if speed < 1 then return "[STANDING]"
        elseif speed < 85 then return "[SLOW_WALK]"
        elseif speed < 110 then return "[WALK]"
        else return "[RUN]" end
    end
end

-- Detect Anti-Aim Type
local function detect_antiaim_type(player)
    local records = resolver_data.records[player]
    if not records or #records < 8 then return antiaim_types.UNKNOWN end
    
    local yaw_history = {}
    for i = math.max(1, #records - 15), #records do
        local eye_ang = records[i].eye_angles
        -- Safety: eye_angles must be a table with index 2 (yaw)
        if type(eye_ang) == "table" and eye_ang[2] then
            table.insert(yaw_history, eye_ang[2])
        end
    end
    
    if #yaw_history < 8 then return antiaim_types.UNKNOWN end
    
    -- Calculate deltas
    local deltas = {}
    for i = 2, #yaw_history do
        table.insert(deltas, angle_diff(yaw_history[i], yaw_history[i-1]))
    end
    
    -- Check Static
    local anomalies = 0
    for i = 2, #deltas do
        if math.abs(deltas[i]) > 3.5 then
            anomalies = anomalies + 1
            if anomalies > math.ceil(#deltas * 0.15) then break end
        end
    end
    if anomalies <= math.ceil(#deltas * 0.15) then return antiaim_types.STATIC end
    
    -- Check Jitter
    local is_jitter = true
    local last_dir = deltas[1] > 0
    for i = 2, math.min(6, #deltas) do
        local curr_dir = deltas[i] > 0
        if curr_dir == last_dir then
            is_jitter = false
            break
        end
        last_dir = curr_dir
    end
    if is_jitter then return antiaim_types.JITTER end
    
    -- Check Switch
    local switches = 0
    local last_significant = false
    for i = 1, #deltas do
        local is_significant = math.abs(deltas[i]) > 30
        if is_significant and not last_significant then
            switches = switches + 1
        end
        last_significant = is_significant
    end
    if switches >= 2 and switches <= 4 then return antiaim_types.SWITCH end
    
    -- Check Rotation
    local rot_dir = 0
    local consistent = true
    for i = 1, math.min(8, #deltas) do
        if deltas[i] > 5 then
            if rot_dir < 0 then consistent = false; break end
            rot_dir = 1
        elseif deltas[i] < -5 then
            if rot_dir > 0 then consistent = false; break end
            rot_dir = -1
        end
    end
    if consistent and rot_dir ~= 0 then return antiaim_types.ROTATION end
    
    return antiaim_types.ADAPTIVE
end

-- Store Animation Record
local function store_record(player)
    -- Safety check - player must be a valid number index
    if not player or type(player) ~= "number" then return end
    
    -- Check if alive first (with pcall for safety)
    local ok_alive, is_alive = pcall(entity.is_alive, player)
    if not ok_alive or not is_alive then return end
    
    -- Safe check for enemy
    local ok_enemy, is_enemy = pcall(entity.is_enemy, player)
    if not ok_enemy or not is_enemy then return end
    
    -- Safe check for dormant
    local ok_dorm, is_dorm = pcall(entity.is_dormant, player)
    if ok_dorm and is_dorm then return end
    
    if not resolver_data.records[player] then
        resolver_data.records[player] = {}
    end
    
    local animstate = get_animstate(player)
    -- FIX: entity.get_prop returns 3 values (pitch, yaw, roll), not a table
    local ok_eye, pitch, yaw, roll = pcall(entity.get_prop, player, "m_angEyeAngles")
    local eye_angles_tbl = (ok_eye and pitch) and {tonumber(pitch) or 0, tonumber(yaw) or 0, tonumber(roll) or 0} or {0, 0, 0}
    local state = detect_player_state(player)
    
    local record = {
        eye_angles = eye_angles_tbl,
        state = state,
        max_desync = animstate and get_max_desync_precise(animstate, player) or 58,
        goal_feet_yaw = animstate and animstate.m_flgoal_feet_yaw or 0,
        time = globals.realtime()
    }
    
    table.insert(resolver_data.records[player], record)
    if #resolver_data.records[player] > 32 then -- reduced from 64
        table.remove(resolver_data.records[player], 1)
    end
    
    -- Update detected anti-aim type
    if #resolver_data.records[player] >= 8 then
        resolver_data.antiaim_types[player] = detect_antiaim_type(player)
    end
    
    resolver_data.player_states[player] = state
end

-- Calculate Optimal Angle Based on Anti-Aim Type and Brute Stage
local function calculate_optimal_angle(player, max_desync, mode, brute_stage)
    local antiaim_type = resolver_data.antiaim_types[player] or antiaim_types.UNKNOWN
    local stage = brute_stage % 6
    
    -- Try ML cache first for Neural AI mode
    if mode == "Neural AI" or mode == "ROBOT] Neural AI" then
        local ml_pred = ml_cache[player]
        if ml_pred and (globals.realtime() - ml_pred.timestamp < 10) then
            return ml_pred.side, "[ML] Prediction"
        end
    end
    
    -- Type-specific strategies
    if antiaim_type == antiaim_types.STATIC then
        -- Static AA - alternate between extremes
        local angles = {max_desync, -max_desync, max_desync * 0.7, -max_desync * 0.7, 0}
        return angles[stage % #angles + 1], "[STATIC] Brute"
        
    elseif antiaim_type == antiaim_types.JITTER then
        -- Jitter - hold each side for 2 ticks to avoid chasing flicker
        local tick = globals.tickcount()
        local side = math.floor(tick / 2) % 2
        local jitter_angles = {max_desync, -max_desync, max_desync * 0.85, -max_desync * 0.85}
        return jitter_angles[(stage % 4) + 1], "[JITTER] Counter"
        
    elseif antiaim_type == antiaim_types.SWITCH then
        -- Switch - cycle through options
        local options = {max_desync, -max_desync, 0, max_desync * 0.5, -max_desync * 0.5}
        return options[stage % #options + 1], "[SWITCH] Adapt"
        
    elseif antiaim_type == antiaim_types.ROTATION then
        -- Rotation - try to counter with sine wave
        local time = globals.curtime() * 2.5
        return math.sin(time) * max_desync, "[ROTATION] Lerp"
        
    elseif antiaim_type == antiaim_types.ADAPTIVE then
        -- Adaptive - state-based approach
        local state = resolver_data.player_states[player] or "[STANDING]"
        if state:find("slow") or state:find("walk") then
            local angles = {max_desync, -max_desync, 0, max_desync * 1.1, -max_desync * 1.1}
            return angles[stage % #angles + 1], "[ADAPTIVE] Walk"
        else
            return (stage % 2 == 0) and max_desync or -max_desync, "[ADAPTIVE] Std"
        end
    end
    
    -- Default bruteforce pattern - cover more angles including overrides
    local default_angles = {
        max_desync,           -- right extreme
        -max_desync,          -- left extreme
        max_desync * 1.1,     -- right override
        -max_desync * 1.1,    -- left override
        0,                    -- center
        max_desync * 0.6,     -- right soft
        -max_desync * 0.6,    -- left soft
        max_desync * 0.85,    -- right mid
    }
    return default_angles[(stage % #default_angles) + 1], "[DEFAULT] Brute"
end

-- Advanced Resolver Loop
resolver_loop = function()
    -- Rate limiting: update tick immediately on entry to block concurrent http_next queued calls
    local current_tick = globals.tickcount()
    if current_tick - last_resolver_tick < resolver_interval then return end
    last_resolver_tick = current_tick
    
    -- Safety check
    if not check_entity_api() then return end
    
    local ok_m, mode_raw = pcall(function() return r_mode:get() end)
    if not ok_m then mode_raw = "Adaptive" end
    
    -- Strip prefixes from mode name for internal logic
    local mode = mode_raw:gsub("^%[.-%] ", "")
    
    local ok_sim, sim_depth = pcall(function() return r_sim_depth:get() end)
    if not ok_sim then sim_depth = 2 end
    
    local ok_enemies, enemies = pcall(entity.get_players, true)
    if not ok_enemies or not enemies or #enemies == 0 then return end
    
    -- Limit to prevent stack overflow (process max 2 enemies per tick)
    local max_enemies = math.min(#enemies, 2)
    
    for i = 1, max_enemies do
        local player = enemies[i]
        -- Safety check - player must be a number and alive
        if type(player) == "number" then
            local ok_alive, is_alive = pcall(entity.is_alive, player)
            if ok_alive and is_alive then
            -- Store record for analysis
            store_record(player)
            
            local ok_state, animstate = pcall(get_animstate, player)
            if ok_state and animstate then
                local ok_layer, layer3 = pcall(get_animlayer, player, 3)
                -- Desync = layer3 exists but cycle is stuck (not animating) while weight is nonzero
                local is_desyncing = ok_layer and layer3 and layer3.m_flweight ~= nil
                    and (layer3.m_flweight > 0.1 and math.abs(layer3.m_flcycle) < 0.01)
                
                -- Get current brute stage
                if not resolver_data.brute_stage[player] then
                    resolver_data.brute_stage[player] = 0
                end
                
                local max_desync = get_max_desync_precise(animstate, player)
                local brute_stage = resolver_data.brute_stage[player]
                
                -- Calculate optimal angle
                local optimal_angle, strategy = calculate_optimal_angle(player, max_desync, mode, brute_stage)
                
                -- Simulation depth - test multiple angles and pick best
                if mode ~= "Aggressive" and sim_depth > 1 and resolver_data.historical_success[player] then
                    local best_angle = optimal_angle
                    local best_score = 0
                    
                    local test_angles = {}
                    for si = -sim_depth, sim_depth do
                        table.insert(test_angles, optimal_angle + (si * 8))
                    end
                    
                    for _, test_angle in ipairs(test_angles) do
                        local score = 0
                        -- Score based on historical success
                        local hist = resolver_data.historical_success[player]
                        if hist then
                            for _, entry in ipairs(hist) do
                                if entry.hit then
                                    local diff = math.abs(angle_diff(test_angle, entry.angle))
                                    score = score + (1 - math.min(1, diff / 60)) * 2
                                end
                            end
                        end
                        -- Score based on angle magnitude (prefer extremes for jitter)
                        local aa_type = resolver_data.antiaim_types[player]
                        if aa_type == antiaim_types.JITTER then
                            score = score + math.abs(test_angle) / max_desync
                        end
                        
                        if score > best_score then
                            best_score = score
                            best_angle = test_angle
                        end
                    end
                    
                    optimal_angle = best_angle
                end
                
                -- Apply to plist (rate limited - only every 4 ticks)
                local tick_mod = current_tick % 4
                if tick_mod == 0 then
                    pcall(plist.set, player, "Correction active", true)
                    
                    if mode ~= "Adaptive" or is_desyncing then
                        pcall(plist.set, player, "Force body yaw", true)
                        pcall(plist.set, player, "Force body yaw value", clamp(optimal_angle, -max_desync * 1.2, max_desync * 1.2))
                    else
                        pcall(plist.set, player, "Force body yaw", false)
                    end
                end
                
                -- Store prediction
                resolver_data.last_predicted[player] = optimal_angle
            end
            end
        end
    end
end

-- Periodic memory cleanup for unbounded caches (called from setup_command)
local last_cache_cleanup = 0
local function periodic_cache_cleanup()
    local now = globals.realtime()
    if now - last_cache_cleanup < 30 then return end
    last_cache_cleanup = now

    -- 1) aim_fire_cache: remove stale entries older than 10s
    local stale_ids = {}
    for id, entry in pairs(aim_fire_cache) do
        if type(entry) ~= "table" or (now - (entry.ts or 0)) > 10 then
            table.insert(stale_ids, id)
        end
    end
    for _, id in ipairs(stale_ids) do aim_fire_cache[id] = nil end

    -- 2) hit_history: cap at 30 entries per player
    for player, hist in pairs(resolver_data.hit_history) do
        while #hist > 30 do table.remove(hist, 1) end
    end

    -- 3) ml_cache: remove entries older than 30s
    local stale_ents = {}
    for ent, entry in pairs(ml_cache) do
        if type(entry) == "table" and (now - (entry.timestamp or 0)) > 30 then
            table.insert(stale_ents, ent)
        end
    end
    for _, ent in ipairs(stale_ents) do ml_cache[ent] = nil end

    -- 4) brute_stage: cap to prevent unbounded growth
    for player, stage in pairs(resolver_data.brute_stage) do
        if type(stage) == "number" and stage > 64 then
            resolver_data.brute_stage[player] = stage % 8
        end
    end
end

-- Reset on round start
client.set_event_callback("round_start", function()
    hm_data = {}
    for player, _ in pairs(resolver_data.brute_stage) do
        -- Only reset if player key is a valid number
        if type(player) == "number" then
            resolver_data.brute_stage[player] = 0
            resolver_data.miss_streak[player] = 0
        end
    end
    client.color_log(100, 255, 100, "[$hematic Resolver] Round reset - Brute stages cleared")
end)

-- ============================================================
-- [12] PREMIUM LOGGING & EVENTS
-- ============================================================
-- ═══════════════════════════════════════════════════════════════════════════════
-- HITLOG SYSTEM
-- ═══════════════════════════════════════════════════════════════════════════════

-- Hitgroup names
local hitgroup_names = {
    [0]  = "body",     [1]  = "HEAD",
    [2]  = "chest",    [3]  = "stomach",
    [4]  = "L-arm",    [5]  = "R-arm",
    [6]  = "L-leg",    [7]  = "R-leg",
    [8]  = "neck",     [10] = "gear"
}

-- Miss reasons
local miss_reasons = {
    ["1"] = "[SPREAD]",       [1] = "[SPREAD]",
    ["2"] = "[PRED]",   [2] = "[PRED]",
    ["3"] = "[DEATH]",        [3] = "[DEATH]",
    ["4"] = "[RESOLVER]",     [4] = "[RESOLVER]",
    ["spread"]           = "[SPREAD]",
    ["prediction_error"] = "[PRED]",
    ["death"]            = "[DEATH]",
    ["resolver"]         = "[RESOLVER]",
    ["?"]                = "[UNKNOWN]",
}

-- Cache consolidated at top

local function log_shot(e)
    local ok_vl, vl_en = pcall(function() return v_logs:get() end)
    if not ok_vl or not vl_en then return end
    local target  = e.target
    -- Safety check - target must be a number
    if type(target) ~= "number" then return end
    local ok_name, name = pcall(entity.get_player_name, target)
    name = ok_name and name or "?"
    local dmg     = e.damage or 0
    
    local hc = 0
    local bt = 0
    local intended_hg = nil
    if e.id and aim_fire_cache[e.id] then
        hc = aim_fire_cache[e.id].hc
        bt = aim_fire_cache[e.id].bt
        intended_hg = aim_fire_cache[e.id].intended_hg
    else
        hc = e.hit_chance or e.hit_probability or 0
        if hc <= 1 and hc > 0 then hc = math.floor(hc * 100 + 0.5) else hc = math.floor(hc + 0.5) end
        bt = e.backtrack_ticks or e.backtrack or 0
    end
    
    local hg_id   = e.hitgroup or 0
    local hg      = hitgroup_names[hg_id] or ("hg"..tostring(hg_id))
    
    local hg_str = hg
    if intended_hg and intended_hg ~= hg_id and intended_hg ~= 0 then
        local int_hg_name = hitgroup_names[intended_hg] or ("hg"..tostring(intended_hg))
        hg_str = hg .. "(" .. int_hg_name .. ")"
    end

    if e.safepoint then
        hg_str = hg_str .. "(safe)"
    end

    local hit     = dmg > 0
    local ok_hp, hp_left = pcall(entity.get_prop, target, "m_iHealth")
    hp_left = ok_hp and hp_left or 0

    local spd = 0
    if target then
        local ok_vel, vx, vy = pcall(entity.get_prop, target, "m_vecVelocity")
        if ok_vel and vx and vy then spd = math.floor(math.sqrt(vx*vx + vy*vy)) end
    end

    local dist_str = ""
    local lp = entity.get_local_player()
    if lp and target then
        local ok_lp, lx, ly, lz = pcall(entity.get_origin, lp)
        local ok_tgt, tx, ty, tz = pcall(entity.get_origin, target)
        if ok_lp and ok_tgt and lx and tx then
            dist_str = string.format(" · %.0fm", math.sqrt((lx-tx)^2+(ly-ty)^2+(lz-tz)^2) * 0.01905)
        end
    end

    -- Enhanced logging
    local prefix_lbl = hit and "[HIT]" or "[MISS]"
    
    -- Add safe point indicator
    local safe_str = ""
    if e.safepoint then
        safe_str = " [SAFE]"
    end
    
    -- Get resolver angle info
    local resolver_info = ""
    if target and resolver_data and resolver_data.last_predicted and resolver_data.last_predicted[target] then
        local angle = resolver_data.last_predicted[target]
        local side = angle > 0 and ">" or "<"
        resolver_info = string.format(" [%s%.1f]", side, math.abs(angle))
    end
    
    -- Get anti-aim type if available
    local aa_type_str = ""
    if target and resolver_data and resolver_data.antiaim_types and resolver_data.antiaim_types[target] then
        local aa_type = resolver_data.antiaim_types[target]
        aa_type_str = string.format(" [%s]", aa_type)
    end

    local log_msg = string.format(
        "[$HEMATIC] %s %s%s%s | %d dmg (%dhp) | %d%% hc | %dt%s | %d u/s%s%s",
        prefix_lbl,
        name,
        aa_type_str,
        safe_str,
        dmg, 
        hp_left,
        hc, 
        bt, 
        dist_str, 
        spd,
        resolver_info,
        hit and "" or (" | " .. (miss_reasons[e.reason] or miss_reasons[tostring(e.reason)] or "[UNKNOWN]"))
    )

    if hit then
        -- Green for hits
        client.color_log(100, 255, 150, log_msg)
        -- Add headshot celebration
        if hg_id == 1 then
            client.color_log(255, 215, 0, "   [HEADSHOT!]")
        end
    else
        -- Red for misses
        client.color_log(255, 100, 100, log_msg)
    end
end

client.set_event_callback("aim_fire", function(e)
    if not e.id then return end

    local hc_val = e.hit_chance or e.hit_probability or 0
    if hc_val <= 1 and hc_val > 0 then hc_val = math.floor(hc_val * 100 + 0.5) else hc_val = math.floor(hc_val + 0.5) end

    local bt_val = e.backtrack or 0
    if type(bt_val) ~= "number" then bt_val = 0 end
    if bt_val == 0 and e.tick then
        bt_val = math.max(0, globals.tickcount() - e.tick)
    end

    aim_fire_cache[e.id] = {
        hc = hc_val,
        bt = bt_val,
        intended_hg = e.hitgroup or 0,
        ts = globals.realtime()
    }

    local can_collect = false
    if ai_collect then
        local ok, v = pcall(function() return ai_collect:get() end)
        can_collect = ok and (v == true or v == 1)
    end
    if not can_collect then return end

    -- Defer payload + HTTP off aim_fire stack (avoids stack overflow in collect_* / pcall(http.post))
    local shot_id, tgt_ent, hc_arg_c = e.id, e.target, hc_val
    http_next(function()
        local ok_do, err_do = pcall(function()
            local dmg_arg = 0
            if refs.dmg then
                local okd, val = pcall(ui.get, refs.dmg)
                if okd and val then dmg_arg = val end
            end
            local md, bf = "Adaptive", "Phase 1"
            pcall(function() md = tostring(r_mode:get()) end)
            pcall(function() bf = tostring(r_bf_phase:get()) end)

            local target_id = tgt_ent
            if type(target_id) ~= "number" then target_id = nil end

            local dist = 0
            if target_id then
                local ok_tx, tx, ty, tz = pcall(entity.get_origin, target_id)
                local ok_lx, lx, ly, lz = pcall(entity.get_origin, entity.get_local_player())
                if ok_tx and ok_lx and tx and lx then
                    dist = math.sqrt((tx-lx)^2 + (ty-ly)^2 + (tz-lz)^2)
                end
            end

            local shot_payload = {
                shot_id = tostring(shot_id),
                timestamp = globals.realtime(),
                local_player = collect_local_data(),
                target = collect_target_data(target_id) or {},
                config = {
                    mode = md,
                    bf_phase = bf,
                    hc = hc_arg_c,
                    dmg = dmg_arg,
                    miss_streak = miss_counter or 0,
                    weapon = get_weapon_group() or "Global",
                    distance = dist
                }
            }

            local okj, json_str = pcall(json.stringify, shot_payload)
            if not okj or not json_str or #json_str == 0 then return end

            safe_post_core(API_URL.."/predict", json_str, function(ok2, res)
                if not ok2 or type(res) ~= "table" or res.status ~= 200 then return end
                local ok3, data = pcall(json.parse, res.body)
                if ok3 and data and type(tgt_ent) == "number" then
                    ml_cache[tgt_ent] = {
                        side       = data.predicted_side,
                        force_baim = data.force_baim,
                        confidence = data.confidence or 0,
                        shot_id    = data.shot_id,
                        timestamp  = globals.realtime()
                    }
                    client.color_log(150, 255, 150, "[hematic AI] Shot Reported (Confidence: " .. math.floor((data.confidence or 0)*100) .. "%)")
                end
            end)
        end)
        if not ok_do then
            client.color_log(255, 120, 100, "[hematic] /predict queue error: " .. tostring(err_do))
        end
    end)
end)

client.set_event_callback("aim_hit", function(e)
    log_shot(e)
    miss_counter = 0
    -- Reset forced baim on hit
    if refs.baim then pcall(ui.set, refs.baim, false) end

    -- Combat engine: reset hit/miss counters
    if type(e.target) == "number" then
        local t = get_hm(e.target)
        t.hits = t.hits + 1
        t.res  = 0
        t.body = 0
        if e.hitgroup == 1 then t.head = 0 end
    end

    -- Brute force logic: reset miss streak on hit
    local player = e.target
    if player and type(player) == "number" then
        resolver_data.miss_streak[player] = 0
        
        -- Store successful angle
        if not resolver_data.historical_success[player] then
            resolver_data.historical_success[player] = {}
        end
        
        local predicted = resolver_data.last_predicted[player] or 0
        table.insert(resolver_data.historical_success[player], {
            angle = predicted,
            hit = true,
            hitgroup = e.hitgroup,
            time = globals.realtime()
        })
        
        -- Keep only recent entries
        if #resolver_data.historical_success[player] > 20 then
            table.remove(resolver_data.historical_success[player], 1)
        end
    end

    local can_collect_ah = (function() 
        if not ai_collect then return false end
        local ok,v = pcall(function() return ai_collect:get() end)
        return ok and v or false 
    end)()
    if can_collect_ah and e.id then
        -- Use shot_id from server cache if available (UUID mapping)
        local cached_id = ml_cache[e.target] and ml_cache[e.target].shot_id
        local outcome = {
            shot_id  = cached_id or tostring(e.id),  -- UUID from server, fallback to e.id
            hit      = true,
            damage   = e.damage,
            hitgroup = e.hitgroup,
            backtrack = e.backtrack
        }
        local ok_js, js_out = pcall(json.stringify, outcome)
        if ok_js and js_out then
            safe_post(API_URL.."/outcome", js_out, function(ok_r, res_r)
                if ok_r and type(res_r) == "table" and res_r.status == 200 then
                    client.color_log(80, 255, 120, string.format(
                        "[hematic DB] Hit logged to DB | shot: %s | dmg: %d | hg: %s",
                        tostring(e.id), e.damage or 0,
                        hitgroup_names[e.hitgroup or 0] or ("hg"..tostring(e.hitgroup or 0))
                    ))
                else
                    client.color_log(255, 180, 80, "[hematic DB] Hit log failed (server/network)")
                end
            end)
        end
    end

    if e.id then aim_fire_cache[e.id] = nil end
end)

client.set_event_callback("aim_miss", function(e)
    log_shot(e)
    miss_counter = miss_counter + 1

    -- Combat engine: feed miss tracker
    if type(e.target) == "number" then
        local t = get_hm(e.target)
        local reason = tostring(e.reason or "")
        if reason == "resolver" or reason == "?" then t.res = t.res + 1 end
        if e.hitgroup == 1 then t.head = t.head + 1 else t.body = t.body + 1 end
    end

    -- Brute force logic: advance stage on misses
    local player = e.target
    if player and type(player) == "number" then
        -- Increment miss streak
        resolver_data.miss_streak[player] = (resolver_data.miss_streak[player] or 0) + 1
        local cur_streak = resolver_data.miss_streak[player]

        -- Force baim after N misses if enabled
        local ok_baim_en, baim_en = pcall(function() return r_baim_en:get() end)
        local ok_baim_th, baim_th = pcall(function() return r_baim_th:get() end)
        if not ok_baim_th then baim_th = 2 end
        if ok_baim_en and baim_en and cur_streak >= baim_th then
            if refs.baim then pcall(ui.set, refs.baim, true) end
            client.color_log(255, 200, 80, string.format("[$hematic] Force BAIM after %d misses", cur_streak))
        end
        
        -- Check if we should advance brute stage (only for resolver-related misses)
        local reason = tostring(e.reason or "")
        if reason ~= "spread" and reason ~= "death" and reason ~= "unregistered shot" then
            -- Get miss threshold from UI
            local ok_thresh, thresh = pcall(function() return r_miss_str:get() end)
            if not ok_thresh then thresh = 3 end
            
            -- Advance brute stage
            if cur_streak >= thresh then
                resolver_data.brute_stage[player] = (resolver_data.brute_stage[player] or 0) + 1
                resolver_data.miss_streak[player] = 0
                
                -- Log brute force advancement
                local ok_brute, brute_en = pcall(function() return r_brute:get() end)
                if ok_brute and brute_en then
                    local stage = resolver_data.brute_stage[player] % 8
                    local ok_name, pname = pcall(entity.get_player_name, player)
                    client.color_log(255, 165, 0, string.format("[$hematic BF] Stage %d -> %s",
                        stage, ok_name and pname or "?"))
                end
            end
        end
        
        -- Store miss
        if not resolver_data.hit_history[player] then
            resolver_data.hit_history[player] = {}
        end
        
        table.insert(resolver_data.hit_history[player], {
            hit = false,
            reason = e.reason,
            angle = resolver_data.last_predicted[player] or 0,
            time = globals.realtime()
        })
        if #resolver_data.hit_history[player] > 30 then
            table.remove(resolver_data.hit_history[player], 1)
        end
    end

    local can_collect_am = (function() 
        if not ai_collect then return false end
        local ok,v = pcall(function() return ai_collect:get() end)
        return ok and v or false 
    end)()
    if can_collect_am and e.id then
        local r_key = tostring(e.reason or "?")
        local r_txt = miss_reasons[e.reason] or miss_reasons[r_key] or r_key
        -- Use shot_id from server cache if available (UUID mapping)
        local cached_id = ml_cache[e.target] and ml_cache[e.target].shot_id
        local outcome = {
            shot_id  = cached_id or tostring(e.id),  -- UUID from server, fallback to e.id
            hit      = false,
            reason   = e.reason,
            hitgroup = e.hitgroup
        }
        local ok_js, js_out = pcall(json.stringify, outcome)
        if ok_js and js_out then
            safe_post(API_URL.."/outcome", js_out, function(ok_r, res_r)
                if ok_r and type(res_r) == "table" and res_r.status == 200 then
                    client.color_log(255, 140, 80, string.format(
                        "[hematic DB] Miss logged to DB | shot: %s | reason: %s | streak: %d",
                        tostring(e.id), r_txt, miss_counter
                    ))
                else
                    client.color_log(255, 180, 80, "[hematic DB] Miss log failed (server/network)")
                end
            end)
        end
    end

    if e.id then aim_fire_cache[e.id] = nil end
end)

client.set_event_callback("player_death", function(e)
    local ok_lp, lp = pcall(entity.get_local_player)
    if not ok_lp or type(lp) ~= "number" then return end
    local ok_att, attacker = pcall(client.userid_to_entindex, e.attacker)
    if not ok_att then return end
    if attacker ~= lp then return end

    miss_counter = 0
    local ok_talk, talk_en = pcall(function() return m_talk:get() end)
    if not ok_talk or not talk_en then return end
    local ok_mode, tmode = pcall(function() return m_talk_mode:get() end)
    if not ok_mode then tmode = "Toxic" end

    local lines = {}
    if tmode == "Toxic" then
        lines = {
            "bro what", "go next", "ez", "skill diff",
            "not even close", "bait harder", "try again",
            "lol", "next time maybe", "just stop",
        }
    elseif tmode == "Friendly" then
        lines = {
            "gg", "nice try", "wp", "good game",
            "close one", "gg wp", "respek", "that was clean",
        }
    elseif tmode == "Polish" then
        lines = {
            "nara", "git", "cyk", "elo",
            "xd", "no to pa", "nie ma bata", "slaby",
            "za free", "hej",
        }
    elseif tmode == "Flex" then
        lines = {
            "get $hematic", "resolver diff, get $hematic",
            "angle diff", "ez read, $hematic lua",
            "stop faking, wont help vs $hematic",
            "called it, get $hematic",
            "works every time, thats $hematic",
            "get good or get $hematic",
        }
    else -- Bot / default
        lines = {
            ".", "ok", "next", "gg",
            "done", "bye", "lol", "cya",
        }
    end
    pcall(client.exec, "say "..lines[math.random(#lines)])
end)

client.set_event_callback("player_hurt", function(e)
    local ok_rk, rk_en = pcall(function() return r_rst_kill:get() end)
    if not ok_rk or not rk_en then return end
    local lp = entity.get_local_player()
    if type(lp) ~= "number" then lp = nil end
    local ok_att2, attacker2 = pcall(client.userid_to_entindex, e.attacker)
    if not ok_att2 then return end
    if attacker2 == lp then
        if e.health <= 0 and r_bf_phase then
            safe_set(r_bf_phase, "[1] Phase 1 (Adaptive)")
        end
    end
end)

client.set_event_callback("paint", function()
    local ok_clan, clan_en = pcall(function() return m_clan:get() end)
    if not ok_clan or not clan_en then return end
    local ok_mode, m = pcall(function() return m_clan_mode:get() end)
    if not ok_mode then m = "Static" end
    local tc = globals.tickcount()
    local tag = "$HEMATIC"
    if m == "Glitch" then
        if tc % 8 < 3 then
            tag = ""
            for _ = 1, 8 do tag = tag .. string.char(math.random(33, 126)) end
        else tag = (tc % 20 < 10) and "$HEMATIC" or "REBORN" end
    elseif m == "Scroll" then
        local full = "  $HEMATIC REBORN ALPHA  "
        local pos  = math.floor(tc / 8) % #full
        tag = full:sub(pos+1, pos+8)
        if #tag < 8 then tag = tag .. full:sub(1, 8 - #tag) end
    elseif m == "Bounce" then
        local frames = {"$H","$HE","$HEM","$HEMA","$HEMAT","$HEMATI","$HEMATIC","$HEMATI","$HEMAT","$HEMA","$HEM","$HE"}
        tag = frames[(tc % #frames) + 1]
    elseif m == "Wave" then
        local waves = {"~HEMATIC~","-HEMATIC-","=HEMATIC=","-HEMATIC-"}
        tag = waves[(math.floor(tc / 12) % #waves) + 1]
    else
        tag = (tc % 40 < 20) and "$HEMATIC" or "REBORN"
    end
    pcall(client.set_clan_tag, tag)
end)

client.set_event_callback("round_prestart", function()
    local ok_buy, buy_en = pcall(function() return m_buy:get() end)
    if not ok_buy or not buy_en then return end
    local cmd = ""
    local ok_p, p = pcall(function() return m_buy_pri:get() end); p = ok_p and p or "None"
    local ok_s, s = pcall(function() return m_buy_sec:get() end); s = ok_s and s or "None"
    local ok_u, u = pcall(function() return m_buy_util:get() end); u = (ok_u and type(u)=="table") and u or {}
    if p == "Scar-20 / G3SG1" then cmd = cmd .. "buy scar20; buy g3sg1; "
    elseif p == "AWP" then cmd = cmd .. "buy awp; "
    elseif p == "SSG 08" then cmd = cmd .. "buy ssg08; "
    elseif p == "AK-47 / M4A4 / AUG" then cmd = cmd .. "buy ak47; buy m4a1; buy aug; " end
    if s == "Deagle / Revolver" then cmd = cmd .. "buy deagle; buy revolver; "
    elseif s == "Dualies" then cmd = cmd .. "buy elite; "
    elseif s == "P250" then cmd = cmd .. "buy p250; "
    elseif s == "Five-Seven" then cmd = cmd .. "buy fiveseven; buy tec9; " end
    local function has_util(v) for _,val in ipairs(u) do if val == v then return true end end return false end
    if has_util("Kevlar + Helmet") then cmd = cmd .. "buy vesthelm; buy vest; " end
    if has_util("Defuser") then cmd = cmd .. "buy defuser; " end
    if has_util("High Explosive") then cmd = cmd .. "buy hegrenade; " end
    if has_util("Flashbang") then cmd = cmd .. "buy flashbang; " end
    if has_util("Smoke Grenade") then cmd = cmd .. "buy smokegrenade; " end
    if has_util("Molotov / Incendiary") then cmd = cmd .. "buy molotov; buy incgrenade; " end
    if cmd ~= "" then client.exec(cmd) end
end)