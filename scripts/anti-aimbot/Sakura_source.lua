-- godsystem sakura: reconstructed source (devirtualized from VM-protected script)
-- names partially inferred; not run in gamesense

local ffi = require("ffi")
local get = ui.get
local set = ui.set
local set_visible = ui.set_visible
local tmp_1 = ui.new_checkbox
local tmp_2 = ui.new_hotkey
local tmp_3 = ui.new_label
local reference = ui.reference
local tbl = {}
reference("AA", "Anti-aimbot angles", "Enabled")
reference("AA", "Anti-aimbot angles", "Pitch")
reference("AA", "Anti-aimbot angles", "Yaw base")
reference("AA", "Anti-aimbot angles", "Yaw")
reference("AA", "Anti-aimbot angles", "Yaw jitter")
reference("AA", "Anti-aimbot angles", "Body yaw")
reference("AA", "Anti-aimbot angles", "Freestanding body yaw")
reference("AA", "Anti-aimbot angles", "Edge yaw")
reference("AA", "Anti-aimbot angles", "Freestanding")
local tmp_4, tmp_5 = reference("AA", "Anti-aimbot angles", "Yaw")
tbl.aa_yaw_offset = tmp_5
tbl.aa_yaw_mode = tmp_4
tmp_4, tmp_5 = reference("AA", "Anti-aimbot angles", "Body yaw")
tbl.aa_body_offset = tmp_5
tbl.aa_body_mode = tmp_4
tmp_4, tmp_5 = reference("AA", "Anti-aimbot angles", "Pitch")
tbl.aa_pitch_offset = tmp_5
tbl.aa_pitch_mode = tmp_4
tbl.aa_yaw_base_ref = reference("AA", "Anti-aimbot angles", "Yaw base")
tbl.aa_yaw_jitter_ref = select(1, reference("AA", "Anti-aimbot angles", "Yaw jitter"))
tbl.aa_fs_body_ref = reference("AA", "Anti-aimbot angles", "Freestanding body yaw")
tbl.aa_edge_ref = reference("AA", "Anti-aimbot angles", "Edge yaw")
tbl.aa_fs_ref = select(1, reference("AA", "Anti-aimbot angles", "Freestanding"))
tbl.aa_roll_ref = reference("AA", "Anti-aimbot angles", "Roll")
tbl.aa_enabled_ref = reference("AA", "Anti-aimbot angles", "Enabled")
tmp_4 = function(...)
    local tbl_18 = {}
    for i_2 = 1, select("#", ...) do
        local select_3 = select(i_2, ...)
        local v_33
        if select_3 ~= v_33 then
            tbl_18[#tbl_18 + 1] = select_3
        end
    end
    return tbl_18
end
local tbl_2 = {}
tmp_5 = function(...)
    for i_2 = 1, select("#", ...) do
        local select_3 = select(i_2, ...)
        if type(select_3) == "table" then
            for _, v_33 in ipairs(select_3) do
                if v_33 then
                    tbl_2[#tbl_2 + 1] = v_33
                end
            end
        elseif select_3 then
            tbl_2[#tbl_2 + 1] = select_3
        end
    end
end
tmp_5({})
tmp_5(tbl.aa_yaw_mode, tbl.aa_yaw_offset, tbl.aa_body_mode, tbl.aa_body_offset, tbl.aa_pitch_mode, tbl.aa_pitch_offset)
tmp_5(tbl.aa_yaw_base_ref, tbl.aa_yaw_jitter_ref, tbl.aa_fs_body_ref, tbl.aa_edge_ref, tbl.aa_fs_ref, tbl.aa_roll_ref, tbl.aa_enabled_ref)
tmp_5(tmp_4(reference("AA", "Anti-aimbot angles", "Yaw")))
tmp_5(tmp_4(reference("AA", "Anti-aimbot angles", "Body yaw")))
tmp_5(tmp_4(reference("AA", "Anti-aimbot angles", "Pitch")))
tmp_5(tmp_4(reference("AA", "Anti-aimbot angles", "Yaw jitter")))
tmp_5(tmp_4(reference("AA", "Anti-aimbot angles", "Freestanding")))
local function fn()
    local ipairs_2, ipairs_2_2, ipairs_3 = ipairs(tbl_2)
    for _, v_33 in ipairs_2, ipairs_2_2, ipairs_3 do
        pcall(set_visible, v_33, false)
    end
end
fn()
reference("AA", "Other", "Slow motion")
reference("AA", "Other", "Leg movement")
reference("AA", "Other", "On shot anti-aim")
for _, v_7 in ipairs({}) do
    if v_7 then
        pcall(set_visible, v_7, false)
        tbl_2[#tbl_2 + 1] = v_7
    end
end
tmp_5(tmp_4(reference("AA", "Other", "Slow motion")))
tmp_5(tmp_4(reference("AA", "Other", "Leg movement")))
tmp_5(tmp_4(reference("AA", "Other", "On shot anti-aim")))
tmp_5(tmp_4(reference("AA", "Other", "Fake peek")))
fn()
tbl.slow_motion_ref = reference("AA", "Other", "Slow motion")
tbl.aa_decor = tmp_3("AA", "Anti-aimbot angles", "\007FF1A1AFF‿̩͙⊱༒︎༻♱༺༒︎⊰‿̩͙")
tbl.aa_brand = tmp_3("AA", "Anti-aimbot angles", "\007FFFFFFFFGodSystem \007D7A2D5FF{sakura}")
tbl.aa_user = tmp_3("AA", "Anti-aimbot angles", "\007FFFFFFFFUser : \0076ACD72FFrepository")
tbl.godsystem_resolver = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF⊹  \007FFFFFFFFGodSystem resolver")
tbl.godless_prediction = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF⊹  \007FFFFFFFFGodless Prediction")
tbl.chanabi_flick = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF⊹  \007FFFFFFFFChanabi flick")
tbl.chanabi_only_air = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF╰┈➤  \007FFFFFFFFOnly Air")
tbl.chanabi_only_sw = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF╰┈➤  \007FFFFFFFFOnly SlowWalk")
tbl.chanabi_always = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF╰┈➤  \007FFFFFFFFAlways")
tbl.sakura_center = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF⊹  \007FFFFFFFFSakura center")
tbl.sakura_crouch_air = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF╰┈➤  \007FFFFFFFFCrouch Air")
tbl.sakura_crouch = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF╰┈➤  \007FFFFFFFFCrouch")
tbl.sakura_crouch_move = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF╰┈➤  \007FFFFFFFFCrouch move")
tbl.sakura_always = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF╰┈➤  \007FFFFFFFFAlways")
tbl.sakura_effects = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF⊹  \007FFFFFFFFSakura effects")
tbl.crosshair_indicator = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF⊹  \007FFFFFFFFCrosshair indicator")
tbl.enhance_lc = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF⊹  \007FFFFFFFFEnhance LC")
tbl.clantag = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF⊹  \007FFFFFFFFClantag")
tbl.troll = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF⊹  \007FFFFFFFFTroll")
tbl.troll_1 = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF╰┈➤  \007FFFFFFFFTroll 1")
tbl.enhance_resolver_666 = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF⊹  \007FFFFFFFF666 Enhance resolver")
tbl.threeway_prediction = tmp_1("AA", "Anti-aimbot angles", "\007FF1A1AFF⊹  \007FFFFFFFF3way prediction")
tbl.other_decor = tmp_3("AA", "Other", "\007FF1A1AFF─────୨ৎ─────")
tbl.massive_fake = tmp_1("AA", "Other", "\007FF1A1AFF†  \007FFFFFFFFMassive fake")
tbl.massive_fake_bind = tmp_2("AA", "Other", "\007FF1A1AFF╰┈➤  \007FFFFFFFFBind", false)
tbl.devil_flick = tmp_1("AA", "Other", "\007FF1A1AFF†  \007FFFFFFFFDevil flick")
tbl.devil_flick_bind = tmp_2("AA", "Other", "\007FF1A1AFF╰┈➤  \007FFFFFFFFBind", false)
tbl.delay_jit_666 = tmp_1("AA", "Other", "\007FF1A1AFF†  \007FFFFFFFFDELAY JIT 666TICK")
tbl.delay_on_standing = tmp_1("AA", "Other", "\007FF1A1AFF╰┈➤  \007FFFFFFFFOn Standing")
tbl.delay_always_suka = tmp_1("AA", "Other", "\007FF1A1AFF╰┈➤  \007FFFFFFFFAlways Suka")
tbl.delay_on_bind = tmp_2("AA", "Other", "\007FF1A1AFF╰┈➤  \007FFFFFFFFOn bind", false)
tbl.maga_def_flicks = tmp_1("AA", "Other", "\007FF1A1AFF⊹  \007FFFFFFFFMaga def.flicks")
tbl.maga_def_bind = tmp_2("AA", "Other", "\007FF1A1AFF╰┈➤  \007FFFFFFFFBind", false)
tbl.archeron_flikus = tmp_1("AA", "Other", "\007FF1A1AFF⊹  \007FFFFFFFFArcheron flikus")
tbl.archeron_bind = tmp_2("AA", "Other", "\007FF1A1AFF╰┈➤  \007FFFFFFFFBind", false)
tbl.unhitable_io = tmp_1("AA", "Other", "\007FF1A1AFF⊹  \007FFFFFFFFUNHITABLE.IO")
tbl.unhitable_bind = tmp_2("AA", "Other", "\007FF1A1AFF╰┈➤  \007FFFFFFFFBind", false)
tbl.fs_enable = tmp_1("RAGE", "Other", "\007FF1A1AFF⊹  \007FFFFFFFFFreestanding")
tbl.fs_bind = tmp_2("RAGE", "Other", "\007FF1A1AFF╰┈➤  \007FFFFFFFFBind", true)
tmp_1, tmp_2 = reference("AA", "Anti-aimbot angles", "Freestanding")
tbl.fs_ref_key = tmp_2
tbl.fs_ref_enable = tmp_1
tbl.fs_was_on = false
tbl.fs_saved_enable = tmp_1
tmp_2 = function()
    local v_33 = get(tbl.chanabi_flick)
    set_visible(tbl.chanabi_only_air, v_33)
    set_visible(tbl.chanabi_only_sw, v_33)
    set_visible(tbl.chanabi_always, v_33)
    set_visible(tbl.fs_bind, get(tbl.fs_enable))
    local v_34 = get(tbl.sakura_center)
    set_visible(tbl.sakura_crouch_air, v_34)
    set_visible(tbl.sakura_crouch, v_34)
    set_visible(tbl.sakura_crouch_move, v_34)
    set_visible(tbl.sakura_always, v_34)
    set_visible(tbl.troll_1, get(tbl.troll))
    set_visible(tbl.massive_fake_bind, get(tbl.massive_fake))
    set_visible(tbl.devil_flick_bind, get(tbl.devil_flick))
    local v_35 = get(tbl.delay_jit_666)
    set_visible(tbl.delay_on_standing, v_35)
    set_visible(tbl.delay_always_suka, v_35)
    set_visible(tbl.delay_on_bind, v_35)
    set_visible(tbl.maga_def_bind, get(tbl.maga_def_flicks))
    set_visible(tbl.archeron_bind, get(tbl.archeron_flikus))
    set_visible(tbl.unhitable_bind, get(tbl.unhitable_io))
    set_visible(tbl.fs_bind, get(tbl.fs_enable))
end
local function fn_2()
    if not tbl.fs_ref_enable then
        return
    end
    local cond_6 = get(tbl.fs_enable) and get(tbl.fs_bind)
    if cond_6 then
        if not tbl.fs_was_on then
            local pcall_2, pcall_2_2 = pcall(get, tbl.fs_ref_enable)
            if pcall_2 then
                tbl.fs_saved_enable = pcall_2_2
            end
            tbl.fs_was_on = true
        end
        pcall(set, tbl.fs_ref_enable, true)
        if tbl.fs_ref_key then
            pcall(set, tbl.fs_ref_key, "Always on")
        end
    else
        if not tbl.fs_was_on then
            return
        end
        local v_33
        if tbl.fs_saved_enable ~= v_33 then
            pcall(set, tbl.fs_ref_enable, tbl.fs_saved_enable)
        else
            pcall(set, tbl.fs_ref_enable, false)
        end
        tbl.fs_was_on = false
        tbl.fs_saved_enable = v_33
    end
end
local function fn_3(a, b, c)
    return math.floor(a + (b - a) * c + 0.5)
end
local function fn_4(a, b)
    local tbl_18 = {}
    local n_27 = 1
    while n_27 <= #a do
        local byte = string.byte(a, n_27)
        local n_28 = 1
        if 240 <= byte then
            n_28 = 4
        elseif 224 <= byte then
            n_28 = 3
        elseif 192 <= byte then
            n_28 = 2
        end
        tbl_18[#tbl_18 + 1] = string.sub(a, n_27, n_27 + n_28 - 1)
        n_27 = n_27 + n_28
    end
    local tbl_19 = {}
    local val_11 = #tbl_18
    for i_2, v_33 in ipairs(tbl_18) do
        local val_12 = (i_2 - 1) / math.max(val_11 - 1, 1)
        local val_13 = math.abs(val_12 - b) / 0.16
        local max = math.max(0, 1 - val_13)
        local v_34 = fn_3(150, 255, val_12)
        local v_35 = fn_3(0, 26, val_12)
        local v_36 = fn_3(0, 26, val_12)
        local v_37 = fn_3(v_34, 255, max)
        local v_38 = fn_3(v_35, 105, max)
        local v_39 = fn_3(v_36, 105, max)
        tbl_19[#tbl_19 + 1] = string.format("\007%02X%02X%02XFF%s", v_37, v_38, v_39, v_33)
    end
    return table.concat(tbl_19)
end
local function fn_5()
    local val_11 = globals.realtime() * 0.45 % 1
    set(tbl.aa_decor, fn_4("‿̩͙⊱༒︎༻♱༺༒︎⊰‿̩͙", val_11))
    set(tbl.other_decor, fn_4("─────୨ৎ─────", val_11))
end
local flag = false
local function fn_6(a, b)
    if not a then
        return false
    end
    return pcall(set, a, b)
end
local function fn_7()
    local local_player = entity.get_local_player()
    if not local_player then
        return false, false, false, false
    end
    local cond_6 = entity.get_prop(local_player, "m_fFlags") or 0
    local cond_7 = entity.get_prop(local_player, "m_flDuckAmount") or 0
    local prop, prop_2 = entity.get_prop(local_player, "m_vecVelocity")
    local cond_8 = prop and prop_2 and prop * prop + prop_2 * prop_2 > 25
    local cond_9 = bit.band(cond_6, 1) == 1
    local cond_10 = cond_7 > 0.5
    local cond_11 = tbl.slow_motion_ref and get(tbl.slow_motion_ref)
    if cond_11 then
        return cond_9, cond_10, cond_8, cond_11
    end
    cond_11 = false
    return cond_9, cond_10, cond_8, cond_11
end
local function fn_8()
    if not get(tbl.sakura_center) then
        return false
    end
    if get(tbl.sakura_always) then
        return true
    end
    local ret, ret_2, ret_3 = fn_7()
    if get(tbl.sakura_crouch_air) and ret_2 and not ret then
        return true
    end
    if get(tbl.sakura_crouch) and ret_2 and ret then
        return true
    end
    if get(tbl.sakura_crouch_move) and ret_2 and ret_3 then
        return true
    end
    return false
end
local function fn_9()
    if not get(tbl.chanabi_flick) then
        return false
    end
    if get(tbl.chanabi_always) then
        return true
    end
    local ret, _, _, ret_4 = fn_7()
    if get(tbl.chanabi_only_air) and not ret then
        return true
    end
    if get(tbl.chanabi_only_sw) and ret_4 then
        return true
    end
    return false
end
local val = nil
local function fn_10(a)
    return val == a
end
local function fn_11()
    if get(tbl.devil_flick) and get(tbl.devil_flick_bind) then
        val = "devil"
        return
    end
    if get(tbl.archeron_flikus) and get(tbl.archeron_bind) then
        val = "archeron"
        return
    end
    if get(tbl.maga_def_flicks) and get(tbl.maga_def_bind) then
        val = "maga"
        return
    end
    if get(tbl.unhitable_io) and get(tbl.unhitable_bind) then
        val = "unhitable"
        return
    end
    if fn_9() then
        val = "chanabi"
        return
    end
    if fn_8() then
        val = "sakura"
        return
    end
    if get(tbl.delay_jit_666) then
        if get(tbl.delay_always_suka) then
        elseif get(tbl.delay_on_bind) then
        elseif get(tbl.delay_on_standing) then
            local ret, _, _ = fn_7()
            if true then
            end
        end
    end
    val = "delay"
end
tmp_3, tmp_4 = reference("RAGE", "Aimbot", "Double tap")
tbl.dt_hotkey_ref = tmp_4
tbl.dt_enable_ref = tmp_3
tmp_3, tmp_4 = reference("AA", "Other", "On shot anti-aim")
tbl.hs_hotkey_ref = tmp_4
tbl.hs_enable_ref = tmp_3
tmp_3 = math.max
tmp_4 = 2
tmp_5 = math.abs
local cond = tonumber(client.get_cvar("sv_maxusrcmdprocessticks")) or 16
local v_18 = tmp_3(tmp_4, tmp_5(cond) - 1)
local n = 0
local n_2 = 0
local val_2 = nil
local n_3 = 0
local val_3 = nil
local flag_2 = false
local tbl_3 = {
    active = false,
    pitch_mode = tmp_1,
    pitch = tmp_1,
    yaw_mode = tmp_1,
    yaw = tmp_1,
    body_mode = tmp_1,
    body = tmp_1,
}
local function fn_12()
    if tbl.dt_enable_ref and tbl.dt_hotkey_ref then
        local pcall_2, pcall_2_2 = pcall(get, tbl.dt_enable_ref)
        local pcall_3, pcall_2_3 = pcall(get, tbl.dt_hotkey_ref)
        local cond_6 = pcall_2 and pcall_3 and pcall_2_2
        if not cond_6 then
            return cond_6
        end
        cond_6 = pcall_2_3
        return cond_6
    end
    return false
end
local function fn_13()
    if tbl.hs_enable_ref and tbl.hs_hotkey_ref then
        local pcall_2, pcall_2_2 = pcall(get, tbl.hs_enable_ref)
        local pcall_3, pcall_2_3 = pcall(get, tbl.hs_hotkey_ref)
        local cond_6 = pcall_2 and pcall_3 and pcall_2_2
        if not cond_6 then
            return cond_6
        end
        cond_6 = pcall_2_3
        return cond_6
    end
    return false
end
local function fn_14()
    local v_33 = fn_12()
    if v_33 then
        return v_33
    end
    v_33 = fn_13()
    return v_33
end
local function fn_15()
    if tbl_3.active then
        return
    end
    local cond_6 = tbl.aa_pitch_mode and get(tbl.aa_pitch_mode) or nil
    tbl_3.pitch_mode = cond_6
    local cond_7 = tbl.aa_pitch_offset and get(tbl.aa_pitch_offset) or nil
    tbl_3.pitch = cond_7
    local cond_8 = tbl.aa_yaw_mode and get(tbl.aa_yaw_mode) or nil
    tbl_3.yaw_mode = cond_8
    local cond_9 = tbl.aa_yaw_offset and get(tbl.aa_yaw_offset) or nil
    tbl_3.yaw = cond_9
    local cond_10 = tbl.aa_body_mode and get(tbl.aa_body_mode) or nil
    tbl_3.body_mode = cond_10
    local cond_11 = tbl.aa_body_offset and get(tbl.aa_body_offset) or nil
    tbl_3.body = cond_11
    tbl_3.active = true
end
local function fn_16()
    if not tbl_3.active then
        return
    end
    local v_33
    if tbl_3.pitch_mode ~= v_33 then
        fn_6(tbl.aa_pitch_mode, tbl_3.pitch_mode)
    end
    if tbl_3.pitch ~= v_33 then
        fn_6(tbl.aa_pitch_offset, tbl_3.pitch)
    end
    if tbl_3.yaw_mode ~= v_33 then
        fn_6(tbl.aa_yaw_mode, tbl_3.yaw_mode)
    end
    if tbl_3.yaw ~= v_33 then
        fn_6(tbl.aa_yaw_offset, tbl_3.yaw)
    end
    if tbl_3.body_mode ~= v_33 then
        fn_6(tbl.aa_body_mode, tbl_3.body_mode)
    end
    if tbl_3.body ~= v_33 then
        fn_6(tbl.aa_body_offset, tbl_3.body)
    end
    tbl_3.active = false
end
local function fn_17(a, b)
    fn_15()
    fn_6(tbl.aa_yaw_mode, "180")
    local v_33 = fn_6
    local aa_yaw_offset = tbl.aa_yaw_offset
    local cond_6 = a or 0
    v_33(aa_yaw_offset, cond_6)
    fn_6(tbl.aa_pitch_mode, "Custom")
    local v_34 = fn_6
    local aa_pitch_offset = tbl.aa_pitch_offset
    local cond_7 = b or 0
    v_34(aa_pitch_offset, cond_7)
end
local function fn_18()
    fn_15()
    fn_6(tbl.aa_yaw_mode, "180")
    fn_6(tbl.aa_yaw_offset, 0)
    fn_6(tbl.aa_pitch_mode, "Custom")
    fn_6(tbl.aa_pitch_offset, 89)
end
tmp_3 = function(a)
    local cond_6 = a.command_number or 0
    n = cond_6
    local cond_7 = a.chokedcommands or 0
    n_2 = cond_7
end
tmp_4 = function(a)
    local local_player = entity.get_local_player()
    if local_player and a.command_number == n then
        local prop = entity.get_prop(local_player, "m_nTickBase")
        if type(prop) ~= "number" then
            return
        end
        local v_33
        if val_3 ~= v_33 and prop < val_3 then
            flag_2 = true
        elseif val_3 ~= v_33 and val_3 + 1 < prop then
            flag_2 = false
        end
        val_3 = prop
        if val_2 == v_33 then
            val_2 = prop
            n_3 = 0
            return
        end
        local max = math.max(0, v_18 - n_2)
        n_3 = math.min(math.abs(prop - val_2), max)
        val_2 = math.max(prop, val_2)
        return
    end
end
tmp_5 = function(a, b, c)
    return function()
        local v_33
        if a.start == v_33 then
            a.start = globals.tickcount()
        end
        if (globals.tickcount() - a.start) % (b + c) < c then
            return false, true
        end
        return true, false
    end
end
local tbl_4 = {start = tmp_1}
local v_22 = tmp_5(tbl_4, 14, 2)
local function fn_19(a)
    local cond_6 = fn_10("chanabi") and fn_14()
    if not cond_6 then
        local v_33
        tbl_4.start = v_33
        return
    end
    local ret, ret_2 = v_22()
    if ret_2 then
        fn_18()
        return
    end
    if not ret then
        return
    end
    local cond_7 = math.floor(globals.tickcount() / 2) % 2 == 0 and 90
    fn_17(cond_7, -33)
    if not a then
        return
    end
    a.force_defensive = true
end
local function fn_20()
    if not fn_10("sakura") then
        return
    end
    if globals.tickcount() % 2 ~= 0 then
        return
    end
    flag = not flag
    local cond_6 = flag and 30
    local cond_7 = flag and 34
    if tbl.aa_yaw_mode and tbl.aa_yaw_offset then
        if not fn_6(tbl.aa_yaw_mode, "180") then
            fn_6(tbl.aa_yaw_mode, "Static")
        end
        fn_6(tbl.aa_yaw_offset, cond_6)
    end
    if not (tbl.aa_body_mode and tbl.aa_body_offset) then
        return
    end
    fn_6(tbl.aa_body_mode, "Static")
    fn_6(tbl.aa_body_offset, cond_7)
end
local tbl_5 = {start = tmp_1}
local v_23 = tmp_5(tbl_5, 8, 5)
local n_4 = -1
local n_5 = 0
local n_6 = 87
local function fn_21(a)
    local cond_6 = fn_10("devil") and fn_14()
    if not cond_6 then
        local v_33
        tbl_5.start = v_33
        n_4 = -1
        return
    end
    local ret, ret_2 = v_23()
    if ret_2 then
        fn_18()
        return
    end
    if not ret then
        return
    end
    local tickcount = globals.tickcount()
    if 2 <= tickcount - n_4 or n_4 < 0 then
        n_4 = tickcount
        n_5 = math.random(-14, 14)
        n_6 = math.random(77, 97)
    end
    fn_17(n_6, n_5)
    if not a then
        return
    end
    a.force_defensive = true
end
local tbl_6 = {start = tmp_1}
local v_24 = tmp_5(tbl_6, 12, 5)
local n_7 = 89
local n_8 = -1
local flag_3 = true
local n_9 = 0
local str = "spin_down"
local n_10 = -1
local function fn_22(a)
    local cond_6 = fn_10("archeron") and fn_14()
    if not cond_6 then
        local v_34
        tbl_6.start = v_34
        n_7 = 89
        n_8 = -1
        str = "spin_down"
        n_9 = 0
        n_10 = -1
        return
    end
    local ret, ret_2 = v_24()
    if ret_2 then
        fn_18()
        n_7 = 89
        n_8 = -1
        str = "spin_down"
        n_9 = 0
        return
    end
    if not ret then
        return
    end
    local tickcount = globals.tickcount()
    local v_33
    if str == "spin_down" then
        n_7 = n_7 + n_8 * 15
        if n_7 <= -89 then
            n_7 = -89
            str = "hold_bottom"
            n_9 = 0
        end
        if 2 <= tickcount - n_10 or n_10 < 0 then
            n_10 = tickcount
            flag_3 = not flag_3
        end
        local cond_7 = flag_3 and 30
        v_33 = cond_7
    elseif str == "hold_bottom" then
        n_7 = -89
        n_9 = n_9 + 1
        if 2 <= tickcount - n_10 or n_10 < 0 then
            n_10 = tickcount
            flag_3 = not flag_3
        end
        local cond_8 = flag_3 and 150
        v_33 = cond_8
        if 3 <= n_9 then
            str = "spin_up"
            n_8 = 1
        end
    else
        n_7 = n_7 + n_8 * 15
        if 89 <= n_7 then
            n_7 = 89
            str = "spin_down"
            n_8 = -1
        end
        if 2 <= tickcount - n_10 or n_10 < 0 then
            n_10 = tickcount
            flag_3 = not flag_3
        end
        local cond_9 = flag_3 and 150
        v_33 = cond_9
    end
    fn_17(v_33, n_7)
    if not a then
        return
    end
    a.force_defensive = true
end
local tbl_7 = {start = tmp_1}
local v_25 = tmp_5(tbl_7, 15, 4)
local n_11 = 0
local n_12 = 0
local n_13 = 24
local n_14 = -1
local n_15 = 0
local n_16 = 0
local flag_4 = false
local function fn_23(a)
    local cond_6 = fn_10("maga") and fn_14()
    if not cond_6 then
        local v_33
        tbl_7.start = v_33
        n_11 = 0
        n_12 = 0
        n_13 = 24
        n_14 = -1
        flag_4 = false
        return
    end
    local tickcount = globals.tickcount()
    local ret, ret_2 = v_25()
    if ret_2 then
        fn_18()
        if flag_4 then
            return
        end
        flag_4 = true
        n_11 = n_11 + 1
        if not (3 <= n_11) then
            return
        end
        n_11 = 0
        n_12 = tickcount + 3
        n_15 = math.random(-89, 89)
        n_16 = math.random(-180, 180)
        return
    end
    flag_4 = false
    if not ret then
        return
    end
    if tickcount < n_12 then
        fn_17(n_16, n_15)
        if not a then
            return
        end
        a.force_defensive = true
        return
    end
    n_13 = n_13 + n_14 * 8
    if n_13 <= -33 then
        n_13 = -33
        n_14 = 1
    elseif 24 <= n_13 then
        n_13 = 24
        n_14 = -1
    end
    fn_17(180, n_13)
    if not a then
        return
    end
    a.force_defensive = true
end
local val_4 = nil
local n_17 = 8
local n_18 = 4
local n_19 = 0
local n_20 = 0
local n_21 = -1
local function fn_24()
    local v_33
    if val_4 == v_33 then
        val_4 = globals.tickcount()
        n_17 = math.random(4, 16)
        n_18 = math.random(2, 7)
    end
    local val_11 = n_17 + n_18
    if (globals.tickcount() - val_4) % val_11 < n_18 then
        return false, true
    end
    return true, false
end
local function fn_25(a)
    local cond_6 = fn_10("unhitable") and fn_14()
    if not cond_6 then
        local v_33
        val_4 = v_33
        n_21 = -1
        return
    end
    local ret, ret_2 = fn_24()
    local tickcount = globals.tickcount()
    if ret_2 then
        fn_18()
        if (tickcount - val_4) % (n_17 + n_18) ~= 0 then
            return
        end
        n_17 = math.random(4, 16)
        n_18 = math.random(2, 7)
        return
    end
    if not ret then
        return
    end
    if tickcount ~= n_21 then
        n_21 = tickcount
        n_19 = math.random(-89, 89)
        n_20 = math.random(-180, 180)
    end
    fn_17(n_20, n_19)
    if not a then
        return
    end
    a.force_defensive = true
end
local flag_5 = false
local n_22 = 0
local function fn_26()
    if not fn_10("delay") then
        n_22 = 0
        return
    end
    local tickcount = globals.tickcount()
    if 14 <= tickcount - n_22 then
        n_22 = tickcount
        flag_5 = not flag_5
    end
    local cond_6 = flag_5 and 34
    fn_6(tbl.aa_yaw_mode, "180")
    fn_6(tbl.aa_yaw_offset, cond_6)
end
local tbl_8 = {}
for i = 1, 160 do
    tbl_8[i] = {
        x = math.sin(i * 12.37) * 380,
        y = math.cos(i * 7.91) * 380,
        speed = 0.65 + i % 5 * 0.12,
        phase = i * 0.73 % 1,
        size = 3 + i % 4,
        rotation = i * 0.91,
    }
end
local function fn_27()
    if not get(tbl.sakura_effects) then
        return
    end
    local local_player = entity.get_local_player()
    if not local_player then
        return
    end
    local x, y, z = entity.get_prop(local_player, "m_vecOrigin")
    if x and y then
        local realtime = globals.realtime()
        for i_2, v_33 in ipairs(tbl_8) do
            local val_11 = (realtime * v_33.speed + v_33.phase * 18) % 18
            local val_12 = x + v_33.x + math.sin(realtime * 1.4 + i_2) * 35
            local val_13 = y + v_33.y + math.cos(realtime * 1.1 + i_2) * 35
            local val_14 = z + 120 + (18 - val_11) * 8
            local trace_line = client.trace_line(local_player, x, y, z + 64, val_12, val_13, val_14)
            if trace_line and 0.97 < trace_line then
                local sx, sy = renderer.world_to_screen(val_12, val_13, val_14)
                if sx and sy then
                    local val_15 = realtime * (1.8 + i_2 * 0.01) + v_33.rotation
                    local val_16 = math.cos(val_15) * v_33.size
                    local val_17 = math.sin(val_15) * v_33.size * 0.55
                    renderer.line(sx - val_16, sy - val_17, sx + val_16, sy + val_17, 255, 105, 155, 230)
                    renderer.line(sx - val_17, sy + val_16, sx + val_17, sy - val_16, 255, 185, 215, 210)
                    renderer.rectangle(sx, sy, 1, 1, 255, 235, 240, 240)
                end
            end
        end
        return
    end
end
local function fn_28()
    if not get(tbl.crosshair_indicator) then
        return
    end
    local screen_w, screen_h = client.screen_size()
    local floor = math.floor(screen_w / 2)
    local val_11 = math.floor(screen_h / 2) + 9
    renderer.rectangle(floor - 3, val_11, 7, 2, 255, 26, 26, 240)
    renderer.rectangle(floor - 1, val_11 - 1, 3, 4, 255, 170, 190, 255)
end
local tbl_9 = {
    "G",
    "g0",
    "go5",
    "god4",
    "gods8",
    "godsy$",
    "godsysT",
    "godsyst3",
    "godsysteM",
    "godsystem",
    "godsystem",
    "godsystem",
    "godsystem",
    "godsysteM",
    "godsystEm",
    "godsysTem",
    "godsyStem",
    "godsYstem",
    "godSystem",
    "goDsystem",
    "gOdsystem",
    "Godsystem",
    "godsystem",
    "godsystem<",
    "godsyste<",
    "godsyst<",
    "godsys<",
    "godsy<",
    "gods<",
    "god<",
    "go<",
    "g<",
    "<",
}
local val_5 = nil
local n_23 = 0
local function fn_29()
    if not get(tbl.clantag) then
        local v_34
        if not (val_5 ~= v_34 and val_5 ~= "") then
            return
        end
        client.set_clan_tag("")
        val_5 = ""
        return
    end
    local realtime = globals.realtime()
    if realtime - n_23 < 0.35 then
        return
    end
    n_23 = realtime
    local v_33 = tbl_9[math.floor(realtime * 5) % #tbl_9 + 1]
    if v_33 == val_5 then
        return
    end
    client.set_clan_tag(v_33)
    val_5 = v_33
end
local tbl_10 = {"dasffw", "fasfgea gfsa", "Fawgk MMD"}
local tbl_11 = {}
local n_24 = 0
local n_25 = 0
local n_26 = 0
tmp_1 = function(a)
    local userid_to_entindex = client.userid_to_entindex(a.attacker)
    local userid_to_entindex_2 = client.userid_to_entindex(a.userid)
    if userid_to_entindex ~= entity.get_local_player() then
        return
    end
    local realtime = globals.realtime()
    if get(tbl.troll) and n_25 <= realtime then
        for _, v_33 in ipairs(tbl_10) do
            tbl_11[#tbl_11 + 1] = v_33
        end
        n_25 = realtime + 1.7
    end
    if not (get(tbl.troll_1) and n_26 <= realtime) then
        return
    end
    local cond_6 = userid_to_entindex_2 and entity.get_player_name(userid_to_entindex_2) or "enemy"
    tbl_11[#tbl_11 + 1] = cond_6 .. ", nice try"
    n_26 = realtime + 2
end
local function fn_30()
    if #tbl_11 == 0 then
        return
    end
    local realtime = globals.realtime()
    if realtime < n_24 then
        return
    end
    local remove = table.remove(tbl_11, 1)
    client.exec("say " .. remove)
    n_24 = realtime + 1.7
end
reference("MISC", "Settings", "sv_maxusrcmdprocessticks2")
local cond_2 = cvar.sv_maxusrcmdprocessticks2 or cvar.sv_maxusrcmdprocessticks
local v_27 = get(reference("AA", "Anti-aimbot angles", "Yaw base"))
local cond_3 = tbl.aa_body_mode and get(tbl.aa_body_mode) or nil
local cond_4 = tbl.aa_body_offset and get(tbl.aa_body_offset) or nil
local flag_6 = false
local flag_7 = false
local val_6 = nil
local function fn_31(a)
    if not cond_2 then
        return
    end
    pcall(function()
        local v_33 = cond_2
        v_33.set_int(v_33, a, true)
    end)
end
ffi.cdef("    typedef void* (__thiscall *godsystem_get_client_entity_t)(void*, int);\n")
tmp_5 = client.create_interface("client.dll", "VClientEntityList003")
local cond_5 = tmp_5 and ffi.cast("void***", tmp_5) or nil
local val_7 = nil
local function fn_32(a)
    local val_11 = a % 360
    if not (180 < val_11) then
        return val_11
    end
    val_11 = val_11 - 360
    return val_11
end
local function fn_33(a, b)
    if not val_7 then
        return
    end
    pcall(function()
        local v_33 = val_7(cond_5, a)
        local v_35
        if v_33 == v_35 then
            return
        end
        local cast = ffi.cast("uintptr_t", v_33)
        local v_34 = ffi.cast("uintptr_t*", cast + 39264)[0]
        if v_34 ~= v_35 and v_34 ~= 0 then
            local cast_2 = ffi.cast("uint8_t*", v_34)
            local cast_3 = ffi.cast("float*", cast_2 + 120)
            local cast_4 = ffi.cast("float*", cast_2 + 128)
            if b then
                if not flag_7 then
                    val_6 = cast_4[0]
                end
                cast_4[0] = fn_32(cast_3[0] + 90)
            else
                if not (flag_7 and val_6) then
                    return
                end
                cast_4[0] = val_6
                val_6 = v_35
            end
            return
        end
    end)
end
local function fn_34()
    local v_33 = fn_10("massive")
    local local_player = entity.get_local_player()
    if local_player then
        fn_33(local_player, v_33)
    end
    if v_33 then
        fn_31(200)
        if not flag_6 then
            fn_6(reference("AA", "Anti-aimbot angles", "Yaw base"), "At targets")
            fn_6(tbl.aa_body_mode, "Static")
            fn_6(tbl.aa_body_offset, 90)
            flag_6 = true
        end
    else
        fn_31(16)
        if flag_6 then
            fn_6(reference("AA", "Anti-aimbot angles", "Yaw base"), v_27)
            fn_6(tbl.aa_body_mode, cond_3)
            fn_6(tbl.aa_body_offset, cond_4)
            flag_6 = false
        end
    end
    flag_7 = v_33
end
local function fn_35(a, b, c)
    return math.min(math.max(a, b), c)
end
local function fn_36(a)
    local v_33
    if a == v_33 then
        return 0
    end
    while 180 < a do
        a = a - 360
    end
    while a < -180 do
        a = a + 360
    end
    return a
end
local function fn_37(a, b)
    local fmod = math.fmod(a - b, 360)
    if b < a then
        if 180 <= fmod then
            fmod = fmod - 360
        end
    else
        if not (fmod <= -180) then
            return fmod
        end
        fmod = fmod + 360
    end
    return fmod
end
local function fn_38(a)
    return a * (math.pi / 180)
end
local function fn_39(a)
    return a * (180 / math.pi)
end
local tbl_12 = {
    eye_y = 120,
    goal_feet = 128,
    torso = 140,
    last_move = 144,
    duck = 164,
    feet_speed = 252,
    stop_frac = 272,
}
local v_29 = val_7
local function fn_40(a)
    if a and v_29 and cond_5 then
        local pcall_2, pcall_2_2 = pcall(function()
            local v_33 = v_29(cond_5, a)
            local v_35
            if v_33 == v_35 then
                return nil
            end
            local cast = ffi.cast("uintptr_t", v_33)
            local v_34 = ffi.cast("uintptr_t*", cast + 39264)[0]
            if v_34 ~= v_35 and v_34 ~= 0 then
                local cast_2 = ffi.cast("uint8_t*", v_34)
                return {
                    eye_angles_y = ffi.cast("float*", cast_2 + tbl_12.eye_y)[0],
                    goal_feet_yaw = ffi.cast("float*", cast_2 + tbl_12.goal_feet)[0],
                    torso_yaw = ffi.cast("float*", cast_2 + tbl_12.torso)[0],
                    last_move_yaw = ffi.cast("float*", cast_2 + tbl_12.last_move)[0],
                    duck_amount = ffi.cast("float*", cast_2 + tbl_12.duck)[0],
                    feet_speed_forwards_or_sideways = ffi.cast("float*", cast_2 + tbl_12.feet_speed)[0],
                    stop_to_full_running_fraction = ffi.cast("float*", cast_2 + tbl_12.stop_frac)[0],
                }
            end
            return nil
        end)
        if pcall_2 then
            return pcall_2_2
        end
        return nil
    end
    return nil
end
local tbl_13 = {
    Jitter = {JitterCache = 0, Difference = 0, Jittering = false, YawCache = {}},
    Main = {Side = 0, Mode = 0, Angles = 0},
}
local tbl_14 = {}
local tbl_15 = {}
local tbl_16 = {58, -58, 90, -90, 120, -120, 30, -30, 45, -45, 60, -60, 15, -15, 0, 180, -180, 75, -75, 105, -105}
local function fn_41(a)
    if tbl_15[a] then
        return tbl_15[a]
    end
    tbl_15[a] = {
        misses = 0,
        hits = 0,
        locked = false,
        angle = 58,
        idx = 1,
        last_sim = 0,
        defensive = false,
        side = 1,
        last_eye = 0,
        eye_delta = 0,
    }
    return tbl_15[a]
end
local function fn_42(a)
    local v_33 = fn_40(a)
    if not v_33 then
        return 1
    end
    local v_34 = fn_35
    local cond_6 = v_33.feet_speed_forwards_or_sideways or 0
    local v_35 = v_34(cond_6, 0, 1)
    local cond_7 = v_33.stop_to_full_running_fraction or 0
    local val_11 = (cond_7 * -0.3 - 0.2) * v_35 + 1
    if true then
    end
    return fn_35(val_11, 0.5, 1)
end
local function fn_43(a)
    local jitter = tbl_13.Jitter
    local cond_6 = entity.get_prop(a, "m_angEyeAngles[1]") or 0
    if type(cond_6) ~= "number" then
        cond_6 = 0
    end
    jitter.YawCache[jitter.JitterCache % 6] = cond_6
    local cond_7 = jitter.JitterCache >= 7 and 0
    jitter.JitterCache = cond_7
    for i_2 = 0, 5 do
        local v_33 = jitter.YawCache[i_2 - jitter.JitterCache % 6]
        local v_34 = jitter.YawCache[jitter.JitterCache % 6]
        if v_33 and v_34 then
            local abs = math.abs(v_33 - v_34)
            if abs ~= 0 then
                jitter.Jittering = abs >= 45 * fn_42(a)
                jitter.Difference = abs
            end
        end
    end
end
local function fn_44(a)
    local v_33 = fn_40(a)
    if not v_33 then
        return 0
    end
    local jitter = tbl_13.Jitter
    if not jitter.Jittering then
        return tbl_13.Main.Side
    end
    local v_34 = fn_36
    local cond_6 = jitter.YawCache[5] or 0
    local v_35 = v_34(cond_6)
    local v_36 = fn_36
    local cond_7 = jitter.YawCache[4] or 0
    local v_37 = v_36(cond_7)
    local v_38 = fn_36(fn_39(math.atan2((math.sin(fn_38(v_35)) + math.sin(fn_38(v_37))) / 2, (math.cos(fn_38(v_35)) + math.cos(fn_38(v_37))) / 2)))
    local v_39 = fn_36
    local cond_8 = v_33.eye_angles_y or 0
    local v_40 = v_39(cond_8 - v_38)
    tbl_14.Difference = v_40
    local main = tbl_13.Main
    local cond_9 = v_40 ~= 0 and v_40 > 0 and 1
    main.Side = cond_9
    return tbl_13.Main.Side
end
local function fn_45(a)
    local v_33 = fn_40(a)
    local cond_6 = entity.get_prop(a, "m_angEyeAngles[1]") or 0
    local cond_7 = entity.get_prop(a, "m_flLowerBodyYawTarget") or 0
    if v_33 then
        local cond_8 = v_33.eye_angles_y or cond_6
        cond_6 = cond_8
    end
    fn_43(a)
    fn_44(a)
    local cond_9 = entity.get_prop(a, "m_vecVelocity[0]") or 0
    local cond_10 = entity.get_prop(a, "m_vecVelocity[1]") or 0
    local sqrt = math.sqrt(cond_9 * cond_9 + cond_10 * cond_10)
    local cond_11 = v_33 and v_33.torso_yaw or cond_7
    local abs = math.abs(fn_36(cond_6 - cond_11))
    local cond_12 = v_33 and v_33.duck_amount
    if true then
    end
    local cond_13 = v_33 and v_33.last_move_yaw or cond_6
    local cond_14 = math.abs(fn_37(cond_6, cond_13)) < 5 and sqrt > 10
    local abs_2 = math.abs(fn_36(cond_6 - cond_7))
    if 40 <= abs and 150 < sqrt then
        tbl_13.Main.Angles = fn_36(cond_11 - cond_6)
        tbl_13.Main.Mode = 1
    elseif cond_14 then
        tbl_13.Main.Angles = 0
        tbl_13.Main.Mode = 1
    elseif tbl_13.Jitter.Jittering then
        local side = tbl_13.Main.Side
        local v_34 = fn_42(a)
        if v_34 == 0 then
            v_34 = 1
        end
        local cond_15 = tbl_14.Difference or 45
        local val_11 = cond_15 * v_34
        local cond_16 = side ~= 0 and side or 1
        tbl_13.Main.Angles = val_11 * cond_16
        tbl_13.Main.Mode = 1
    elseif 35 < abs_2 then
        local main = tbl_13.Main
        local cond_17 = fn_36(cond_6 - cond_7) > 0 and 60
        main.Angles = cond_17
        tbl_13.Main.Mode = 1
    else
        tbl_13.Main.Angles = 0
        tbl_13.Main.Mode = 0
    end
end
local function fn_46(a)
    local cond_6 = entity.get_prop(a, "m_flSimulationTime") or 0
    local cond_7 = entity.get_prop(a, "m_angEyeAngles[0]") or 0
    local v_33 = fn_41(a)
    local cond_8 = v_33.last_sim or 0
    v_33.last_sim = cond_6
    local cond_9 = cond_6 - cond_8 > globals.tickinterval() * 3
    local cond_10 = math.abs(cond_7) > 80
    local cond_11 = entity.get_prop(a, "m_angEyeAngles[1]") or 0
    local abs = math.abs
    local v_34 = fn_36
    local cond_12 = v_33.last_eye or cond_11
    local cond_13 = abs(v_34(cond_11 - cond_12)) > 50
    v_33.last_eye = cond_11
    local cond_14 = cond_13 and 1
    v_33.eye_delta = cond_14
    local cond_15 = cond_9 or cond_10 or cond_13
    v_33.defensive = cond_15
    return v_33.defensive
end
local function fn_47(a)
    a.idx = a.idx % #tbl_16 + 1
    a.angle = tbl_16[a.idx]
    if not (3 <= a.misses) then
        return a.angle
    end
    a.side = -a.side
    a.angle = math.abs(a.angle) * a.side
    return a.angle
end
local function fn_48(a)
    local v_33 = fn_41(a)
    local cond_6 = entity.get_prop(a, "m_angEyeAngles[1]") or 0
    local cond_7 = entity.get_prop(a, "m_flLowerBodyYawTarget") or 0
    local v_34 = fn_40(a)
    local cond_8 = entity.get_prop(a, "m_vecVelocity[0]") or 0
    local cond_9 = entity.get_prop(a, "m_vecVelocity[1]") or 0
    local sqrt = math.sqrt(cond_8 * cond_8 + cond_9 * cond_9)
    local v_35 = fn_46(a)
    if v_33.locked and 0 < v_33.hits then
        pcall(plist.set, a, "Force body yaw", true)
        pcall(plist.set, a, "Force body yaw value", v_33.angle)
        pcall(plist.set, a, "Correction active", true)
        if not (2 <= v_33.misses) then
            return
        end
        pcall(plist.set, a, "Override prefer body aim", "Force")
        return
    end
    local v_36
    if v_35 then
        local cond_10 = math.floor(globals.tickcount() / 2) % 2 == 0 and 1
        local cond_11 = v_33.misses % 2 == 0 and 90 * cond_10
        v_36 = cond_11
        if 4 <= v_33.misses then
            v_36 = 58 * cond_10
        end
    elseif sqrt < 5 then
        local v_37 = fn_36(cond_6 - cond_7)
        if 25 < math.abs(v_37) then
            local cond_12 = v_37 > 0 and 58
            v_36 = cond_12
        else
            v_36 = v_33.angle
        end
    elseif tbl_13.Jitter.Jittering then
        local side = tbl_13.Main.Side
        if side == 0 then
            side = v_33.side
        end
        v_36 = 58 * side * fn_42(a)
    elseif v_34 and v_34.torso_yaw then
        v_36 = fn_36(v_34.torso_yaw - cond_6)
        if math.abs(v_36) < 10 then
            v_36 = v_33.angle
        end
    else
        v_36 = v_33.angle
    end
    if 0 < v_33.misses and not v_33.locked then
        v_36 = v_33.angle
    end
    v_33.angle = v_36
    pcall(plist.set, a, "Force body yaw", true)
    pcall(plist.set, a, "Force body yaw value", v_36)
    pcall(plist.set, a, "Correction active", true)
    if 2 <= v_33.misses then
        pcall(plist.set, a, "Override prefer body aim", "Force")
    end
    if not (4 <= v_33.misses) then
        return
    end
    pcall(plist.set, a, "Override safe point", "On")
end
client.set_event_callback("net_update_end", function()
    if not get(tbl.godsystem_resolver) and not get(tbl.enhance_resolver_666) then
        return
    end
    local local_player = entity.get_local_player()
    if local_player and entity.is_alive(local_player) then
        pcall(client.update_player_list)
        local cond_6 = entity.get_players(true) or {}
        for _, v_33 in ipairs(cond_6) do
            if entity.is_enemy(v_33) and entity.is_alive(v_33) and not entity.is_dormant(v_33) then
                if get(tbl.enhance_resolver_666) then
                    fn_43(v_33)
                    fn_44(v_33)
                    fn_48(v_33)
                elseif get(tbl.godsystem_resolver) then
                    fn_45(v_33)
                    local mode = tbl_13.Main.Mode
                    local cond_7 = tbl_13.Main.Angles or 0
                    local pcall_2 = pcall
                    local set_2 = plist.set
                    local v_34 = v_33
                    local str_2 = "Force body yaw value"
                    local cond_8 = mode ~= 0 and cond_7
                    pcall_2(set_2, v_34, str_2, cond_8)
                    pcall(plist.set, v_33, "Force body yaw", mode ~= 0)
                    pcall(plist.set, v_33, "Correction active", true)
                end
            end
        end
        return
    end
    tbl_13.Main.Mode = 0
end)
client.set_event_callback("aim_miss", function(a)
    if not get(tbl.enhance_resolver_666) and not get(tbl.godsystem_resolver) then
        return
    end
    if true then
    end
    local target = a.target
    if target and entity.is_alive(target) then
        local v_33 = fn_41(target)
        v_33.misses = v_33.misses + 1
        v_33.locked = false
        v_33.angle = fn_47(v_33)
        pcall(plist.set, target, "Correction active", true)
        pcall(plist.set, target, "Force body yaw", true)
        pcall(plist.set, target, "Force body yaw value", v_33.angle)
        if 2 <= v_33.misses then
            pcall(plist.set, target, "Override prefer body aim", "Force")
        end
        if not (4 <= v_33.misses) then
            return
        end
        pcall(plist.set, target, "Override safe point", "On")
        return
    end
end)
client.set_event_callback("aim_hit", function(a)
    if not get(tbl.enhance_resolver_666) then
        return
    end
    local target = a.target
    if not target then
        return
    end
    local v_33 = fn_41(target)
    v_33.hits = v_33.hits + 1
    v_33.misses = 0
    v_33.locked = true
    local get_2 = plist.get(target, "Force body yaw value")
    if not get_2 then
        return
    end
    v_33.angle = get_2
end)
client.set_event_callback("round_start", function()
    tbl_13.Jitter.Jittering = false
    tbl_13.Jitter.YawCache = {}
    tbl_13.Jitter.JitterCache = 0
    tbl_13.Jitter.Difference = 0
    tbl_13.Main.Mode = 0
    tbl_13.Main.Angles = 0
    tbl_15 = {}
end)
client.set_event_callback("player_death", function(a)
    local userid_to_entindex = client.userid_to_entindex(a.userid)
    if not userid_to_entindex then
        return
    end
    local v_33
    tbl_15[userid_to_entindex] = v_33
end)
local tbl_17 = {}
local v_30 = reference("RAGE", "Other", "Accuracy boost")
local select_2 = select(1, reference("RAGE", "Aimbot", "Multi-point scale"))
local v_31 = reference("RAGE", "Other", "Delay shot")
local val_8 = nil
local val_9 = nil
local val_10 = nil
local flag_8 = false
local function fn_49(a)
    local tickinterval = globals.tickinterval()
    if tickinterval and not (tickinterval <= 0) then
        return math.floor(0.5 + math.abs(a) / tickinterval)
    end
    return 0
end
local function fn_50(a, b, c, d, e, f, g)
    local tickinterval = globals.tickinterval()
    local val_11 = a + d * tickinterval * g
    local val_12 = b + e * tickinterval * g
    local v_33 = f
    if v_33 then
        return val_11, val_12, c + v_33 * tickinterval * g
    end
    v_33 = 0
    return val_11, val_12, c + v_33 * tickinterval * g
end
local function fn_51(a)
    local prop = entity.get_prop(a, "m_flSimulationTime")
    local x, y, z = entity.get_prop(a, "m_vecOrigin")
    local x_2, y_2, z_2 = entity.get_prop(a, "m_vecVelocity")
    local cond_6 = entity.get_prop(a, "m_angEyeAngles[0]") or 0
    if prop and x and x_2 then
        local v_33 = z_2
        local v_34 = tbl_17[a]
        if not v_34 then
            tbl_17[a] = {
                sim = prop,
                ox = x,
                oy = y,
                oz = z,
                vx = x_2,
                vy = y_2,
                vz = v_33,
                pred_x = x,
                pred_y = y,
                pred_z = z,
                ticks = 8,
                defensive = false,
                until_t = 0,
                origin_delta = 0,
            }
            return tbl_17[a]
        end
        local val_11 = prop - v_34.sim
        local tickinterval = globals.tickinterval()
        local val_12 = x - v_34.ox
        local val_13 = y - v_34.oy
        local sqrt = math.sqrt(val_12 * val_12 + val_13 * val_13)
        v_34.origin_delta = sqrt
        local val_14 = math.sqrt(v_34.vx * v_34.vx + v_34.vy * v_34.vy) * math.max(0, val_11)
        local cond_7 = sqrt > 4096 or val_11 > 0 and sqrt > val_14 + 32
        local n_27 = 8
        if val_11 < -0.001 then
            n_27 = fn_35(fn_49(-val_11), 8, 14)
        elseif tickinterval * 1.8 < val_11 then
            n_27 = fn_35(fn_49(val_11), 8, 14)
        elseif cond_7 then
            n_27 = 14
        elseif 80 < math.abs(cond_6) then
            n_27 = 8
        elseif 48 < sqrt and math.sqrt(x_2 * x_2 + y_2 * y_2) < 5 then
            n_27 = 10
        end
        local v_35 = n_27
        local min = math.min(14, n_27 + 4)
        local cond_8 = math.sqrt(x_2 * x_2 + y_2 * y_2) > 10 and min or v_35
        local ret, ret_2, ret_3 = fn_50(x, y, z, x_2, y_2, v_33, cond_8)
        v_34.until_t = globals.realtime() + 0.45
        v_34.defensive = true
        v_34.ticks = cond_8
        v_34.sim = prop
        v_34.oz = z
        v_34.oy = y
        v_34.ox = x
        v_34.vz = v_33
        v_34.vy = y_2
        v_34.vx = x_2
        v_34.pred_z = ret_3
        v_34.pred_y = ret_2
        v_34.pred_x = ret
        return v_34
    end
    return nil
end
local function fn_52(a)
    if a then
        if not flag_8 then
            if v_30 then
                local pcall_2, pcall_2_2 = pcall(get, v_30)
                if pcall_2 then
                    val_8 = pcall_2_2
                end
                local pcall_3 = pcall
                local v_33 = set
                local v_34 = v_30
                local cond_6 = type(val_8) == "number" and 4
                pcall_3(v_33, v_34, cond_6)
            end
            if select_2 then
                local pcall_4, pcall_2_3 = pcall(get, select_2)
                if pcall_4 then
                    val_9 = pcall_2_3
                end
                pcall(set, select_2, 100)
            end
            if v_31 then
                local pcall_5, pcall_2_4 = pcall(get, v_31)
                if pcall_5 then
                    val_10 = pcall_2_4
                end
                pcall(set, v_31, false)
            end
            flag_8 = true
        end
    else
        if not flag_8 then
            return
        end
        local v_35
        if v_30 and val_8 ~= v_35 then
            pcall(set, v_30, val_8)
        end
        if select_2 and val_9 ~= v_35 then
            pcall(set, select_2, val_9)
        end
        if v_31 and val_10 ~= v_35 then
            pcall(set, v_31, val_10)
        end
        flag_8 = false
        val_10 = v_35
        val_9 = v_35
        val_8 = v_35
    end
end
local function fn_53(a)
    if not get(tbl.godless_prediction) and not get(tbl.enhance_lc) then
        return
    end
    if not fn_14() then
        return
    end
    local local_player = entity.get_local_player()
    if local_player and entity.is_alive(local_player) then
        local cond_6 = client.current_threat and client.current_threat()
        if true then
        end
        return
    end
end
local function fn_54()
    if not get(tbl.godless_prediction) then
        fn_52(false)
        tbl_17 = {}
        return
    end
    local local_player = entity.get_local_player()
    if local_player and entity.is_alive(local_player) then
        local cond_6 = entity.get_players(true) or {}
        local flag_9 = false
        local cond_7 = client.current_threat and client.current_threat()
        if true then
        end
        for _, v_33 in ipairs(cond_6) do
            if entity.is_enemy(v_33) and entity.is_alive(v_33) and not entity.is_dormant(v_33) then
                local v_34 = fn_51(v_33)
                if v_34 and v_34.defensive then
                    flag_9 = true
                    pcall(plist.set, v_33, "Override safe point", "-")
                    pcall(plist.set, v_33, "Override prefer body aim", "Force")
                    pcall(plist.set, v_33, "Correction active", true)
                end
            end
        end
        fn_52(flag_9)
        return
    end
    fn_52(false)
end
local function fn_55()
    if not get(tbl.godless_prediction) then
        return
    end
    for k, v_33 in pairs(tbl_17) do
        if v_33.defensive and entity.is_alive(k) then
            local sx, sy = renderer.world_to_screen(v_33.ox, v_33.oy, v_33.oz + 40)
            local sx_2, sy_2 = renderer.world_to_screen(v_33.pred_x, v_33.pred_y, v_33.pred_z + 40)
            if sx and sx_2 then
                renderer.line(sx, sy, sx_2, sy_2, 255, 26, 26, 220)
                renderer.rectangle(sx_2 - 2, sy_2 - 2, 5, 5, 255, 80, 80, 255)
            end
            local pred_x = v_33.pred_x
            local pred_y = v_33.pred_y
            local pred_z = v_33.pred_z
            local tbl_18 = {
                {pred_x - 16, pred_y - 16, pred_z},
                {pred_x + 16, pred_y - 16, pred_z},
                {pred_x + 16, pred_y + 16, pred_z},
                {pred_x - 16, pred_y + 16, pred_z},
                {pred_x - 16, pred_y - 16, pred_z + 72},
                {pred_x + 16, pred_y - 16, pred_z + 72},
                {pred_x + 16, pred_y + 16, pred_z + 72},
                {pred_x - 16, pred_y + 16, pred_z + 72},
            }
            for _, v_34 in ipairs({{1, 2}, {2, 3}, {3, 4}, {4, 1}, {5, 6}, {6, 7}, {7, 8}, {8, 5}, {1, 5}, {2, 6}, {3, 7}, {4, 8}}) do
                local v_35 = tbl_18[v_34[1]]
                local v_36 = tbl_18[v_34[2]]
                local sx_3, sy_3 = renderer.world_to_screen(v_35[1], v_35[2], v_35[3])
                local sx_4, sy_4 = renderer.world_to_screen(v_36[1], v_36[2], v_36[3])
                if sx_3 and sx_4 then
                    renderer.line(sx_3, sy_3, sx_4, sy_4, 255, 50, 50, 150)
                end
            end
        end
    end
end
local function fn_56() end
client.set_event_callback("net_update_end", function()
    if not get(tbl.godless_prediction) then
        return
    end
    local cond_6 = entity.get_players(true) or {}
    local ipairs_2, ipairs_2_2, ipairs_3 = ipairs(cond_6)
    for _, v_33 in ipairs_2, ipairs_2_2, ipairs_3 do
        if entity.is_enemy(v_33) and entity.is_alive(v_33) and not entity.is_dormant(v_33) then
            fn_51(v_33)
        end
    end
end)
tmp_2()
ui.set_callback(tbl.chanabi_flick, tmp_2)
ui.set_callback(tbl.sakura_center, tmp_2)
ui.set_callback(tbl.troll, tmp_2)
ui.set_callback(tbl.massive_fake, tmp_2)
ui.set_callback(tbl.devil_flick, tmp_2)
ui.set_callback(tbl.delay_jit_666, tmp_2)
ui.set_callback(tbl.maga_def_flicks, tmp_2)
ui.set_callback(tbl.archeron_flikus, tmp_2)
ui.set_callback(tbl.unhitable_io, tmp_2)
ui.set_callback(tbl.fs_enable, tmp_2)
client.set_event_callback("paint_ui", function()
    fn()
    fn_5()
    fn_29()
end)
client.set_event_callback("run_command", tmp_3)
client.set_event_callback("predict_command", tmp_4)
client.set_event_callback("setup_command", function(a)
    fn()
    fn_11()
    fn_20()
    fn_19(a)
    fn_21(a)
    fn_22(a)
    fn_23(a)
    fn_25(a)
    fn_26()
    fn_2()
    fn_53(a)
    local cond_6 = val and ({chanabi = true, devil = true, archeron = true, maga = true, unhitable = true})[val]
    if not (not cond_6 or not fn_14()) then
        return
    end
    fn_16()
end)
client.set_event_callback("paint", function()
    fn()
    fn_11()
    fn_27()
    fn_28()
    fn_34()
    fn_30()
    fn_54()
    fn_55()
    fn_56()
end)
client.set_event_callback("player_death", tmp_1)
client.set_event_callback("shutdown", function()
    fn_16()
    fn_33(entity.get_local_player(), false)
    fn_31(16)
    if flag_6 then
        fn_6(reference("AA", "Anti-aimbot angles", "Yaw base"), v_27)
        fn_6(tbl.aa_body_mode, cond_3)
        fn_6(tbl.aa_body_offset, cond_4)
    end
    client.set_clan_tag("")
    pcall(function()
        local cl_interp = cvar.cl_interp
        cl_interp.set_float(cl_interp, 0.015625)
        local cl_interp_ratio = cvar.cl_interp_ratio
        cl_interp_ratio.set_int(cl_interp_ratio, 1)
        local cl_interpolate = cvar.cl_interpolate
        cl_interpolate.set_int(cl_interpolate, 1)
    end)
end)
