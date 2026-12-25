local pui = require("gamesense/pui")
local antiaim_data = require("gamesense/antiaim_funcs")
local ffi = require("ffi")
local base64 = require("gamesense/base64")
local chat_ok, chat = pcall(require, "gamesense/chat")
local localize = require("gamesense/localize")
local csgo_weapons = require("gamesense/csgo_weapons")
local extended_entity_ok, extended_entity = pcall(require, "gamesense/entity")

if not extended_entity_ok then
	extended_entity = nil
end

local hidden_references = {}
local hidden_lookup = {}
local other_references = {}
local other_lookup = {}
local fake_lag_references = {}
local fake_lag_lookup = {}

local function collect_reference(tab, container, name)
	local references = { pcall(ui.reference, tab, container, name) }

	if not references[1] then
		return
	end

	for i = 2, #references do
		local reference = references[i]

		if reference ~= nil and not hidden_lookup[reference] then
			hidden_lookup[reference] = true
			hidden_references[#hidden_references + 1] = reference
		end
	end
end

local function collect_other_reference(name)
	local references = { pcall(ui.reference, "AA", "Other", name) }

	if not references[1] then
		return
	end

	for i = 2, #references do
		local reference = references[i]

		if reference ~= nil and not other_lookup[reference] then
			other_lookup[reference] = true
			other_references[#other_references + 1] = reference
		end
	end
end

local function collect_standard_settings()
	-- AA / Anti-aimbot angles
	collect_reference("AA", "Anti-aimbot angles", "Enabled")
	collect_reference("AA", "Anti-aimbot angles", "Pitch")
	collect_reference("AA", "Anti-aimbot angles", "Yaw base")
	collect_reference("AA", "Anti-aimbot angles", "Yaw")
	collect_reference("AA", "Anti-aimbot angles", "Yaw jitter")
	collect_reference("AA", "Anti-aimbot angles", "Body yaw")
	collect_reference("AA", "Anti-aimbot angles", "Freestanding body yaw")
	collect_reference("AA", "Anti-aimbot angles", "Edge yaw")
	collect_reference("AA", "Anti-aimbot angles", "Freestanding")
	collect_reference("AA", "Anti-aimbot angles", "Roll")

	-- AA / Other is shown above Tamayura hotkeys when the Hotkeys section is on.
	collect_other_reference("Slow motion")
	collect_other_reference("Leg movement")
	collect_other_reference("On shot anti-aim")
	collect_other_reference("Fake peek")
end

local function collect_fake_lag_reference(name)
	local references = { pcall(ui.reference, "AA", "Fake lag", name) }

	if not references[1] then
		return
	end

	for i = 2, #references do
		local reference = references[i]

		if reference ~= nil and not fake_lag_lookup[reference] then
			fake_lag_lookup[reference] = true
			fake_lag_references[#fake_lag_references + 1] = reference
		end
	end
end

local function collect_fake_lag_settings()
	collect_fake_lag_reference("Enabled")
	collect_fake_lag_reference("Amount")
	collect_fake_lag_reference("Variance")
	collect_fake_lag_reference("Limit")
end

local function set_standard_settings_visible(visible)
	for i = 1, #hidden_references do
		ui.set_visible(hidden_references[i], visible)
	end
end

local function set_other_settings_visible(visible)
	for i = 1, #other_references do
		ui.set_visible(other_references[i], visible)
	end
end

local function set_fake_lag_settings_visible(visible)
	for i = 1, #fake_lag_references do
		ui.set_visible(fake_lag_references[i], visible)
	end
end

collect_standard_settings()
collect_fake_lag_settings()
set_standard_settings_visible(false)
set_other_settings_visible(false)
set_fake_lag_settings_visible(false)

local settings_spacing = ui.new_label("AA", "Fake lag", "\n")
ui.set_visible(settings_spacing, false)

local settings_page = ui.new_combobox(
	"AA",
	"Fake lag",
	"Settings",
	"Main",
	"Ragebot",
	"Builder",
	"Visuals",
	"Misc"
)

local fake_lag_ui = {
	welcome_title = ui.new_label("AA", "Fake lag", "Welcome to Tamayura [BETA]"),
	welcome_creator = ui.new_label("AA", "Fake lag", "Created by celestialfang"),
	welcome_update = ui.new_label("AA", "Fake lag", "Last Update 05.08.2026"),
	builder_space = ui.new_label("AA", "Fake lag", "\n"),
	safe_head = ui.new_checkbox("AA", "Fake lag", "Safe Head"),
	safe_head_conditions = ui.new_multiselect("AA", "Fake lag", "Safe Head Conditions", "Air Crouch", "Crouching", "Taser", "Knife", "Height Advantage"),
	safe_head_height = ui.new_slider("AA", "Fake lag", "Height Difference", -200, 200, 25, true, "u"),
	avoid_backstab = ui.new_checkbox("AA", "Fake lag", "Avoid Backstab"),
	backstab_target = nil
}

ui.set(fake_lag_ui.safe_head_conditions, "Air Crouch", "Crouching", "Taser", "Knife")

-- ui.new_combobox selects its first item by default; set it explicitly so
-- config reloads and future changes cannot alter the initial script state.
ui.set(settings_page, "Main")

client.set_event_callback("post_config_load", function()
	set_standard_settings_visible(false)
	set_other_settings_visible(false)
	set_fake_lag_settings_visible(ui.get(settings_page) == "Builder")
end)

client.set_event_callback("shutdown", function()
	set_standard_settings_visible(true)
	set_other_settings_visible(true)
	set_fake_lag_settings_visible(true)
end)

local aa_enabled = pui.reference("AA", "Anti-aimbot angles", "Enabled")
local aa_pitch, aa_pitch_value = pui.reference("AA", "Anti-aimbot angles", "Pitch")
local aa_yaw_base = pui.reference("AA", "Anti-aimbot angles", "Yaw base")
local aa_yaw, aa_yaw_offset = pui.reference("AA", "Anti-aimbot angles", "Yaw")
local aa_yaw_jitter, aa_yaw_jitter_value = pui.reference("AA", "Anti-aimbot angles", "Yaw jitter")
local aa_body_yaw, aa_body_yaw_value = pui.reference("AA", "Anti-aimbot angles", "Body yaw")
local aa_freestanding_body_yaw = pui.reference("AA", "Anti-aimbot angles", "Freestanding body yaw")
local aa_edge_yaw = pui.reference("AA", "Anti-aimbot angles", "Edge yaw")
local aa_freestanding = pui.reference("AA", "Anti-aimbot angles", "Freestanding")
local aa_freestanding_hotkey = aa_freestanding.hotkey
local aa_roll = pui.reference("AA", "Anti-aimbot angles", "Roll")
local slow_motion, slow_motion_hotkey = ui.reference("AA", "Other", "Slow motion")
local leg_movement = ui.reference("AA", "Other", "Leg movement")
local leg_movement_override = pui.reference("AA", "Other", "Leg movement")
local on_shot_anti_aim, on_shot_anti_aim_hotkey = ui.reference("AA", "Other", "On shot anti-aim")
local fake_peek, fake_peek_hotkey = ui.reference("AA", "Other", "Fake peek")
local double_tap_override = pui.reference("RAGE", "Aimbot", "Double tap")

local hotkeys_ui = {
	enabled = ui.new_checkbox("AA", "Other", "Hotkeys")
}

local native_other_ui = {
	slow_motion = ui.new_checkbox("AA", "Other", "Slow motion"),
	slow_motion_hotkey = ui.new_hotkey("AA", "Other", "\nTamayura slow motion hotkey", true),
	leg_movement = ui.new_combobox("AA", "Other", "Leg movement", "Off", "Always slide", "Never slide"),
	on_shot_anti_aim = ui.new_checkbox("AA", "Other", "On shot anti-aim"),
	on_shot_anti_aim_hotkey = ui.new_hotkey("AA", "Other", "\nTamayura on shot anti-aim hotkey", true),
	fake_peek = ui.new_checkbox("AA", "Other", "Fake peek"),
	fake_peek_hotkey = ui.new_hotkey("AA", "Other", "\nTamayura fake peek hotkey", true)
}

hotkeys_ui.freestanding = ui.new_hotkey("AA", "Other", "Freestanding", false)
hotkeys_ui.left = ui.new_hotkey("AA", "Other", "Left", false)
hotkeys_ui.right = ui.new_hotkey("AA", "Other", "Right", false)
hotkeys_ui.forward = ui.new_hotkey("AA", "Other", "Forward", false)

local syncing_native_other = false
local native_other_pairs = {
	{ mirror = native_other_ui.slow_motion, original = slow_motion },
	{ mirror = native_other_ui.slow_motion_hotkey, original = slow_motion_hotkey, hotkey = true },
	{ mirror = native_other_ui.leg_movement, original = leg_movement },
	{ mirror = native_other_ui.on_shot_anti_aim, original = on_shot_anti_aim },
	{ mirror = native_other_ui.on_shot_anti_aim_hotkey, original = on_shot_anti_aim_hotkey, hotkey = true },
	{ mirror = native_other_ui.fake_peek, original = fake_peek },
	{ mirror = native_other_ui.fake_peek_hotkey, original = fake_peek_hotkey, hotkey = true }
}

local hotkey_mode_names = {
	[0] = "Always on",
	[1] = "On hotkey",
	[2] = "Toggle",
	[3] = "Off hotkey"
}

local function normalize_hotkey_mode(mode)
	if type(mode) == "number" then
		return hotkey_mode_names[mode] or "On hotkey"
	elseif mode == "Always on" or mode == "On hotkey" or mode == "Toggle" or mode == "Off hotkey" then
		return mode
	end

	return "On hotkey"
end

local function copy_native_other_value(pair, to_original)
	local source = to_original and pair.mirror or pair.original
	local destination = to_original and pair.original or pair.mirror

	if pair.hotkey then
		local _, mode, key = ui.get(source)
		local _, current_mode, current_key = ui.get(destination)
		mode = normalize_hotkey_mode(mode)
		current_mode = normalize_hotkey_mode(current_mode)

		if mode ~= current_mode or key ~= current_key then
			ui.set(destination, mode, key or 0)
		end
	else
		local value = ui.get(source)

		if ui.get(destination) ~= value then
			ui.set(destination, value)
		end
	end
end

local function sync_native_other_from_gamesense()
	if syncing_native_other then
		return
	end

	syncing_native_other = true

	for i = 1, #native_other_pairs do
		copy_native_other_value(native_other_pairs[i], false)
	end

	syncing_native_other = false
end


for i = 1, #native_other_pairs do
	local pair = native_other_pairs[i]
	local current_pair = pair

	ui.set_callback(current_pair.mirror, function()
		if syncing_native_other then
			return
		end

		syncing_native_other = true
		copy_native_other_value(current_pair, true)
		syncing_native_other = false
	end)
end

sync_native_other_from_gamesense()

ui.set_visible(hotkeys_ui.enabled, false)
ui.set_visible(native_other_ui.slow_motion, false)
ui.set_visible(native_other_ui.slow_motion_hotkey, false)
ui.set_visible(native_other_ui.leg_movement, false)
ui.set_visible(native_other_ui.on_shot_anti_aim, false)
ui.set_visible(native_other_ui.on_shot_anti_aim_hotkey, false)
ui.set_visible(native_other_ui.fake_peek, false)
ui.set_visible(native_other_ui.fake_peek_hotkey, false)
ui.set_visible(hotkeys_ui.freestanding, false)
ui.set_visible(hotkeys_ui.left, false)
ui.set_visible(hotkeys_ui.right, false)
ui.set_visible(hotkeys_ui.forward, false)

local player_states = {
	"Standing",
	"Running",
	"Slowing",
	"Crouching",
	"Move Crouching",
	"Air",
	"Air Crouching",
	"Freestanding"
}

local modifier_types = {
	"Off",
	"Center",
	"Offset",
	"Spin",
	"Random",
	"Skitter",
	"3-way",
	"5-way"
}

local value_modes = { "Default", "Min\\Max", "Custom" }

-- Builder menu. A blank label below the title provides deliberate spacing.
local builder_ui = {
	header = ui.new_label("AA", "Anti-aimbot angles", "\v◆\r  TAMAYURA ANTI-AIM BUILDER"),
	space = ui.new_label("AA", "Anti-aimbot angles", "\n"),
	state = ui.new_combobox("AA", "Anti-aimbot angles", "Player States", unpack(player_states)),
	yaw_base = ui.new_combobox("AA", "Anti-aimbot angles", "Yaw Base", "Local View", "At targets"),
	body_yaw = ui.new_combobox("AA", "Anti-aimbot angles", "Body Yaw", "Off", "Jitter"),
	body_yaw_offset = ui.new_slider("AA", "Anti-aimbot angles", "Body Yaw Offset", -180, 180, 0, true, "°"),
	yaw = ui.new_combobox("AA", "Anti-aimbot angles", "Yaw", "Static", "Left\\Right"),
	yaw_static = ui.new_slider("AA", "Anti-aimbot angles", "Static", -180, 180, 0, true, "°"),
	yaw_left = ui.new_slider("AA", "Anti-aimbot angles", "Left", -180, 180, 0, true, "°"),
	yaw_right = ui.new_slider("AA", "Anti-aimbot angles", "Right", -180, 180, 0, true, "°"),
	yaw_randomization = ui.new_slider("AA", "Anti-aimbot angles", "Randomization", 0, 100, 0, true, "%"),
	modifier = ui.new_combobox("AA", "Anti-aimbot angles", "Modifiers", unpack(modifier_types)),
	mod_mode = ui.new_combobox("AA", "Anti-aimbot angles", "Mod", unpack(value_modes)),
	mod_default = ui.new_slider("AA", "Anti-aimbot angles", "Default", -180, 180, 0, true, "°"),
	mod_randomization = ui.new_slider("AA", "Anti-aimbot angles", "Randomization", 0, 100, 0, true, "%"),
	mod_min = ui.new_slider("AA", "Anti-aimbot angles", "Min", -180, 180, 0, true, "°"),
	mod_max = ui.new_slider("AA", "Anti-aimbot angles", "Max", -180, 180, 0, true, "°"),
	mod_amount = ui.new_slider("AA", "Anti-aimbot angles", "Sliders Amount", 2, 14, 2, true),
	mod_custom = {}
}

for i = 1, 14 do
	builder_ui.mod_custom[i] = ui.new_slider(
		"AA", "Anti-aimbot angles", "Slider " .. i, -180, 180, 0, true, "°"
	)

	ui.set_visible(builder_ui.mod_custom[i], false)
end


-- Delay controls are created only after every modifier slider so Custom
-- modifier values stay directly below Mod instead of appearing under Delay.
builder_ui.delay_mode = ui.new_combobox("AA", "Anti-aimbot angles", "Delay Ticks", unpack(value_modes))
builder_ui.delay_default = ui.new_slider("AA", "Anti-aimbot angles", "Default", 1, 16, 1, true, " tick")
builder_ui.delay_variation = ui.new_slider("AA", "Anti-aimbot angles", "Variation", 0, 100, 0, true, "%")
builder_ui.delay_min = ui.new_slider("AA", "Anti-aimbot angles", "Min", 1, 16, 1, true, " tick")
builder_ui.delay_max = ui.new_slider("AA", "Anti-aimbot angles", "Max", 1, 16, 1, true, " tick")
builder_ui.delay_amount = ui.new_slider("AA", "Anti-aimbot angles", "Sliders Amount", 2, 14, 2, true)
builder_ui.delay_custom = {}
builder_ui.delay_shuffle = ui.new_button("AA", "Anti-aimbot angles", "Shuffle", function()
	local sliders = ui.get(builder_ui.delay_amount)

	for i = 1, sliders do
		ui.set(builder_ui.delay_custom[i], client.random_int(1, 10))
	end
end)

for i = 1, 14 do
	builder_ui.delay_custom[i] = ui.new_slider(
		"AA", "Anti-aimbot angles", "Slider " .. i, 1, 16, 1, true, " tick"
	)

	ui.set_visible(builder_ui.delay_custom[i], false)
end

local screen_width, screen_height = client.screen_size()
local aspect_tooltips = {
	[83] = "5:6",
	[133] = "4:3",
	[160] = "16:10",
	[178] = "16:9"
}

local visuals_ui = {
	header = ui.new_label("AA", "Anti-aimbot angles", "\v◆\r  TAMAYURA VISUALS"),
	space = ui.new_label("AA", "Anti-aimbot angles", "\n"),
	screen_indicators = ui.new_checkbox("AA", "Anti-aimbot angles", "Screen Indicators"),
	screen_select = ui.new_multiselect("AA", "Anti-aimbot angles", "Select", "Keybinds List", "Slowdown Indicator", "Damage Indicator", "Hitmarkers"),
	keybinds_color_label = ui.new_label("AA", "Anti-aimbot angles", "Keybinds Color"),
	keybinds_accent = ui.new_color_picker("AA", "Anti-aimbot angles", "Keybinds Color Picker", 80, 145, 255, 255),
	slowdown_color_label = ui.new_label("AA", "Anti-aimbot angles", "Slowdown Color"),
	slowdown_accent = ui.new_color_picker("AA", "Anti-aimbot angles", "Slowdown Color Picker", 80, 145, 255, 255),
	damage_font = ui.new_combobox("AA", "Anti-aimbot angles", "Damage Font", "Default", "Bold", "Pixel"),
	hitmarker_select = ui.new_multiselect("AA", "Anti-aimbot angles", "Hitmarker Color", "Hit", "Miss"),
	hitmarker_hit_color = ui.new_color_picker("AA", "Anti-aimbot angles", "Hit Color", 60, 120, 235, 220),
	hitmarker_miss_color = ui.new_color_picker("AA", "Anti-aimbot angles", "Miss Color", 235, 60, 60, 220),
	slowdown_x = ui.new_slider("AA", "Anti-aimbot angles", "Slowdown X", 0, screen_width, math.floor(screen_width * 0.5 - 41), true, "px"),
	slowdown_y = ui.new_slider("AA", "Anti-aimbot angles", "Slowdown Y", 0, screen_height, math.floor(screen_height * 0.5 + 100), true, "px"),
	keybinds_x = ui.new_slider("AA", "Anti-aimbot angles", "Keybinds X", 0, screen_width, 100, true, "px"),
	keybinds_y = ui.new_slider("AA", "Anti-aimbot angles", "Keybinds Y", 0, screen_height, 100, true, "px"),
	aspect_ratio = ui.new_checkbox("AA", "Anti-aimbot angles", "Aspect Ratio"),
	aspect_value = ui.new_slider("AA", "Anti-aimbot angles", "Ratio", 1, 300, 100, true, "", 0.01, aspect_tooltips),
	viewmodel = ui.new_checkbox("AA", "Anti-aimbot angles", "View Model"),
	viewmodel_fov = ui.new_slider("AA", "Anti-aimbot angles", "Viewmodel FOV", 54, 68, 68, true, "°"),
	viewmodel_x = ui.new_slider("AA", "Anti-aimbot angles", "Viewmodel X", -25, 25, 0, true, "", 0.1),
	viewmodel_y = ui.new_slider("AA", "Anti-aimbot angles", "Viewmodel Y", -20, 20, 0, true, "", 0.1),
	viewmodel_z = ui.new_slider("AA", "Anti-aimbot angles", "Viewmodel Z", -20, 20, 0, true, "", 0.1),
	viewmodel_hand = ui.new_combobox("AA", "Anti-aimbot angles", "Main Hand", "Right", "Left"),
	scope_overlay = ui.new_checkbox("AA", "Anti-aimbot angles", "Scope Overlay"),
	scope_color_label = ui.new_label("AA", "Anti-aimbot angles", "Scope Color"),
	scope_color = ui.new_color_picker("AA", "Anti-aimbot angles", "Scope Color Picker", 255, 255, 255, 220),
	scope_size = ui.new_slider("AA", "Anti-aimbot angles", "Scope Size", 0, 500, 190, true, "px"),
	scope_gap = ui.new_slider("AA", "Anti-aimbot angles", "Scope Gap", 0, 500, 10, true, "px"),
	event_logger = ui.new_checkbox("AA", "Anti-aimbot angles", "Event Logger"),
	logger_hit = ui.new_checkbox("AA", "Anti-aimbot angles", "Logger Hit"),
	logger_hit_color = ui.new_color_picker("AA", "Anti-aimbot angles", "Logger hit color", 60, 120, 235, 255),
	logger_miss = ui.new_checkbox("AA", "Anti-aimbot angles", "Logger Miss"),
	logger_miss_color = ui.new_color_picker("AA", "Anti-aimbot angles", "Logger miss color", 235, 60, 60, 255),
	logger_purchases = ui.new_checkbox("AA", "Anti-aimbot angles", "Logger Purchases"),
	logger_purchase_color = ui.new_color_picker("AA", "Anti-aimbot angles", "Logger purchase color", 120, 185, 255, 255),
	console_color = ui.new_checkbox("AA", "Anti-aimbot angles", "Console Color"),
	console_tint = ui.new_color_picker("AA", "Anti-aimbot angles", "Console tint", 126, 126, 126, 255),
	scoreboard_equipment = ui.new_checkbox("AA", "Anti-aimbot angles", "Scoreboard Equipment"),
	scoreboard_filter = ui.new_multiselect("AA", "Anti-aimbot angles", "Equipment Filter", "Primary", "Secondary", "Knife", "Taser", "Grenades", "Bomb", "Defuse Kit", "Armor")
}

ui.set(visuals_ui.logger_hit, true)
ui.set(visuals_ui.logger_miss, true)
ui.set(visuals_ui.hitmarker_select, "Hit", "Miss")
ui.set(visuals_ui.scoreboard_filter, "Primary", "Secondary", "Grenades", "Bomb", "Armor")

local ragebot_ui = {
	header = ui.new_label("AA", "Anti-aimbot angles", "\vв—†\r  TAMAYURA RAGEBOT"),
	space = ui.new_label("AA", "Anti-aimbot angles", "\n"),
	dormant = ui.new_checkbox("AA", "Anti-aimbot angles", "Dormant Aimbot"),
	dormant_hotkey = ui.new_hotkey("AA", "Anti-aimbot angles", "Dormant Aimbot Bind", true),
	dormant_hitboxes = ui.new_multiselect("AA", "Anti-aimbot angles", "Hitboxes", "Head", "Chest", "Stomach"),
	dormant_hitchance = ui.new_slider("AA", "Anti-aimbot angles", "Hitchance", 0, 100, 70, true, "%"),
	dormant_accuracy = ui.new_slider("AA", "Anti-aimbot angles", "Accuracy", 0, 100, 78, true, "%"),
	dormant_damage = ui.new_slider("AA", "Anti-aimbot angles", "Minimum Damage", 0, 120, 10),
	auto_switch = ui.new_checkbox("AA", "Anti-aimbot angles", "AutoSwitch"),
	auto_switch_hotkey = ui.new_hotkey("AA", "Anti-aimbot angles", "AutoSwitch Bind", true),
	auto_switch_triggers = ui.new_multiselect("AA", "Anti-aimbot angles", "Triggers", "Enemy Shot", "Enemy Switch"),
	auto_switch_weapon = ui.new_combobox("AA", "Anti-aimbot angles", "Switch Weapon", "SSG08", "Taser"),
	auto_switch_range = ui.new_slider("AA", "Anti-aimbot angles", "Range", 0, 1000, 500, true, "u"),
	hideshots_over_dt = ui.new_checkbox("AA", "Anti-aimbot angles", "Hideshots Over DT")
}

ui.set(ragebot_ui.dormant_hitboxes, "Head", "Chest", "Stomach")
ui.set(ragebot_ui.auto_switch_triggers, "Enemy Shot", "Enemy Switch")

local misc_ui = {
	header = ui.new_label("AA", "Anti-aimbot angles", "\v◆\r  TAMAYURA MISC"),
	space = ui.new_label("AA", "Anti-aimbot angles", "\n"),

	animations_breaker = ui.new_checkbox("AA", "Anti-aimbot angles", "Animations Breaker"),
	animation_air_legs = ui.new_combobox("AA", "Anti-aimbot angles", "Air Legs", "Off", "Static", "Walking"),
	animation_ground_legs = ui.new_combobox("AA", "Anti-aimbot angles", "Ground Legs", "Off", "Static", "Jitter", "Walking"),
	animation_body_lean = ui.new_slider("AA", "Anti-aimbot angles", "Body Lean", 0, 100, 0, true, "%", 1, { [0] = "Off" }),

	fast_ladder = ui.new_checkbox("AA", "Anti-aimbot angles", "Fast Ladder"),

	train_jump = ui.new_checkbox("AA", "Anti-aimbot angles", "Train Jump"),
	train_jump_trigger = ui.new_hotkey("AA", "Anti-aimbot angles", "Trigger Key", false),
	train_jump_delay = ui.new_slider("AA", "Anti-aimbot angles", "Delay Before Jump", 0, 1000, 20, true, "ms"),
	train_jump_release = ui.new_slider("AA", "Anti-aimbot angles", "Duck Release Delay", 0, 1000, 450, true, "ms"),

	enemy_chat = ui.new_checkbox("AA", "Anti-aimbot angles", "Enemy Chat Revealer"),
	auto_buy = ui.new_checkbox("AA", "Anti-aimbot angles", "Auto Buy"),
	auto_buy_primary = ui.new_combobox("AA", "Anti-aimbot angles", "Primary", "-", "AWP", "SCAR20 / G3SG1", "SSG08", "M4 / AK47", "Famas / Galil", "AUG / SG553"),
	auto_buy_secondary = ui.new_combobox("AA", "Anti-aimbot angles", "Secondary", "-", "CZ75 / Tec9 / FiveSeven", "P250", "Deagle / Revolver", "Dualies"),
	auto_buy_grenades = ui.new_multiselect("AA", "Anti-aimbot angles", "Grenades", "HE Grenade", "Molotov", "Smoke", "Flash", "Decoy"),
	auto_buy_utilities = ui.new_multiselect("AA", "Anti-aimbot angles", "Utilities", "Armor", "Helmet", "Zeus", "Defuser"),
	auto_buy_fast = ui.new_checkbox("AA", "Anti-aimbot angles", "Fast Purchase"),
	fps_optimize = ui.new_checkbox("AA", "Anti-aimbot angles", "FPS Optimize"),
	fps_options = ui.new_multiselect("AA", "Anti-aimbot angles", "Optimizations", "Fog", "Blood", "Bloom", "Decals", "Shadows", "Sprites", "Particles", "Ropes", "Dynamic Lights", "Map Details", "Weapon Effects")
}

local config_ui = {
	header = ui.new_label("AA", "Anti-aimbot angles", "TAMAYURA CONFIG SYSTEM"),
	space = ui.new_label("AA", "Anti-aimbot angles", "\n"),
	preset_list = ui.new_listbox("AA", "Anti-aimbot angles", "Presets", "No presets saved"),
	preset_name = ui.new_textbox("AA", "Anti-aimbot angles", "Preset Name")
}

config_ui.create = ui.new_button("AA", "Anti-aimbot angles", "Create Preset", function()
	config_ui.create_preset()
end)
config_ui.save = ui.new_button("AA", "Anti-aimbot angles", "Save Preset", function()
	config_ui.save_preset()
end)
config_ui.load = ui.new_button("AA", "Anti-aimbot angles", "Load Preset", function()
	config_ui.load_preset()
end)
config_ui.import = ui.new_button("AA", "Anti-aimbot angles", "Import Preset", function()
	config_ui.import_preset()
end)
config_ui.export = ui.new_button("AA", "Anti-aimbot angles", "Export Preset", function()
	config_ui.export_preset()
end)
config_ui.status = ui.new_label("AA", "Anti-aimbot angles", "Ready")

config_ui.controls = {
	config_ui.header,
	config_ui.space,
	config_ui.preset_list,
	config_ui.preset_name,
	config_ui.create,
	config_ui.save,
	config_ui.load,
	config_ui.import,
	config_ui.export,
	config_ui.status
}

ui.set(misc_ui.fps_options, "Fog", "Blood", "Bloom", "Decals", "Shadows", "Sprites", "Particles", "Ropes", "Dynamic Lights", "Map Details", "Weapon Effects")

-- Positions are changed by dragging the widgets while the menu is open.
ui.set_visible(visuals_ui.slowdown_x, false)
ui.set_visible(visuals_ui.slowdown_y, false)
ui.set_visible(visuals_ui.keybinds_x, false)
ui.set_visible(visuals_ui.keybinds_y, false)

local builder_storage = ui.new_string("tamayura_builder_states", "")

local function new_state_settings()
	local settings = {
		yaw_base = "Local View",
		body_yaw = "Off",
		body_yaw_offset = 0,
		yaw = "Static",
		yaw_static = 0,
		yaw_left = 0,
		yaw_right = 0,
		yaw_randomization = 0,
		modifier = "Off",
		mod_mode = "Default",
		mod_default = 0,
		mod_randomization = 0,
		mod_min = 0,
		mod_max = 0,
		mod_amount = 2,
		mod_custom = {},
		delay_mode = "Default",
		delay_default = 1,
		delay_variation = 0,
		delay_min = 1,
		delay_max = 1,
		delay_amount = 2,
		delay_custom = {}
	}

	for i = 1, 14 do
		settings.mod_custom[i] = 0
		settings.delay_custom[i] = 1
	end

	return settings
end

local state_settings = {}

for i = 1, #player_states do
	state_settings[player_states[i]] = new_state_settings()
end

local function merge_settings(destination, source)
	if type(source) ~= "table" then
		return
	end

	for key, default_value in pairs(destination) do
		local source_value = source[key]

		if type(default_value) == "table" then
			merge_settings(default_value, source_value)
		elseif type(source_value) == type(default_value) then
			destination[key] = source_value
		end
	end
end

local function load_saved_states()
	local encoded = ui.get(builder_storage)

	if type(encoded) ~= "string" or encoded == "" then
		return
	end

	local success, decoded = pcall(json.parse, encoded)

	if not success or type(decoded) ~= "table" then
		return
	end

	for i = 1, #player_states do
		local state = player_states[i]
		merge_settings(state_settings[state], decoded[state])
	end
end

local function save_states()
	local success, encoded = pcall(json.stringify, state_settings)

	if success and type(encoded) == "string" then
		ui.set(builder_storage, encoded)
	end
end

load_saved_states()

local loading_state = false
local loaded_state = ui.get(builder_ui.state)
local refresh_builder_visibility
local refresh_visuals_visibility

local scalar_controls = {
	yaw_base = builder_ui.yaw_base,
	body_yaw = builder_ui.body_yaw,
	body_yaw_offset = builder_ui.body_yaw_offset,
	yaw = builder_ui.yaw,
	yaw_static = builder_ui.yaw_static,
	yaw_left = builder_ui.yaw_left,
	yaw_right = builder_ui.yaw_right,
	yaw_randomization = builder_ui.yaw_randomization,
	modifier = builder_ui.modifier,
	mod_mode = builder_ui.mod_mode,
	mod_default = builder_ui.mod_default,
	mod_randomization = builder_ui.mod_randomization,
	mod_min = builder_ui.mod_min,
	mod_max = builder_ui.mod_max,
	mod_amount = builder_ui.mod_amount,
	delay_mode = builder_ui.delay_mode,
	delay_default = builder_ui.delay_default,
	delay_variation = builder_ui.delay_variation,
	delay_min = builder_ui.delay_min,
	delay_max = builder_ui.delay_max,
	delay_amount = builder_ui.delay_amount
}

local function load_state_into_menu(state)
	local data = state_settings[state]

	if data == nil then
		return
	end

	loading_state = true

	for key, reference in pairs(scalar_controls) do
		ui.set(reference, data[key])
	end

	for i = 1, 14 do
		ui.set(builder_ui.mod_custom[i], data.mod_custom[i])
		ui.set(builder_ui.delay_custom[i], data.delay_custom[i])
	end

	loading_state = false
	refresh_builder_visibility()
end

local function set_builder_visible(reference, condition, builder_open)
	ui.set_visible(reference, builder_open and condition)
end

local function multiselect_has(reference, option)
	local selected = { ui.get(reference) }

	if #selected == 1 and type(selected[1]) == "table" then
		selected = selected[1]
	end

	for i = 1, #selected do
		if selected[i] == option then
			return true
		end
	end

	return false
end

refresh_builder_visibility = function()
	local builder_open = ui.get(settings_page) == "Builder"
	local yaw_mode = ui.get(builder_ui.yaw)
	local modifier = ui.get(builder_ui.modifier)
	local mod_mode = ui.get(builder_ui.mod_mode)
	local delay_mode = ui.get(builder_ui.delay_mode)
	local mod_amount = ui.get(builder_ui.mod_amount)
	local delay_amount = ui.get(builder_ui.delay_amount)
	local freestanding_state = ui.get(builder_ui.state) == "Freestanding"

	set_builder_visible(builder_ui.header, true, builder_open)
	set_builder_visible(builder_ui.space, true, builder_open)
	set_builder_visible(builder_ui.state, true, builder_open)
	set_builder_visible(builder_ui.yaw_base, not freestanding_state, builder_open)
	set_builder_visible(builder_ui.body_yaw, true, builder_open)
	set_builder_visible(builder_ui.body_yaw_offset, false, builder_open)
	set_builder_visible(builder_ui.yaw, not freestanding_state, builder_open)
	set_builder_visible(builder_ui.yaw_static, not freestanding_state and yaw_mode == "Static", builder_open)
	set_builder_visible(builder_ui.yaw_left, not freestanding_state and yaw_mode == "Left\\Right", builder_open)
	set_builder_visible(builder_ui.yaw_right, not freestanding_state and yaw_mode == "Left\\Right", builder_open)
	set_builder_visible(builder_ui.yaw_randomization, not freestanding_state and yaw_mode == "Left\\Right", builder_open)
	set_builder_visible(builder_ui.modifier, not freestanding_state, builder_open)
	set_builder_visible(builder_ui.mod_mode, not freestanding_state and modifier ~= "Off", builder_open)
	set_builder_visible(builder_ui.mod_default, not freestanding_state and modifier ~= "Off" and mod_mode == "Default", builder_open)
	set_builder_visible(builder_ui.mod_randomization, not freestanding_state and modifier ~= "Off" and mod_mode == "Default", builder_open)
	set_builder_visible(builder_ui.mod_min, not freestanding_state and modifier ~= "Off" and mod_mode == "Min\\Max", builder_open)
	set_builder_visible(builder_ui.mod_max, not freestanding_state and modifier ~= "Off" and mod_mode == "Min\\Max", builder_open)
	set_builder_visible(builder_ui.mod_amount, not freestanding_state and modifier ~= "Off" and mod_mode == "Custom", builder_open)
	set_builder_visible(builder_ui.delay_mode, not freestanding_state, builder_open)
	set_builder_visible(builder_ui.delay_default, not freestanding_state and delay_mode == "Default", builder_open)
	set_builder_visible(builder_ui.delay_variation, not freestanding_state and delay_mode == "Default", builder_open)
	set_builder_visible(builder_ui.delay_min, not freestanding_state and delay_mode == "Min\\Max", builder_open)
	set_builder_visible(builder_ui.delay_max, not freestanding_state and delay_mode == "Min\\Max", builder_open)
	set_builder_visible(builder_ui.delay_amount, not freestanding_state and delay_mode == "Custom", builder_open)
	set_builder_visible(builder_ui.delay_shuffle, not freestanding_state and delay_mode == "Custom", builder_open)

	for i = 1, 14 do
		set_builder_visible(
			builder_ui.mod_custom[i],
			not freestanding_state and modifier ~= "Off" and mod_mode == "Custom" and i <= mod_amount,
			builder_open
		)
		set_builder_visible(
			builder_ui.delay_custom[i],
			not freestanding_state and delay_mode == "Custom" and i <= delay_amount,
			builder_open
		)
	end
end

refresh_visuals_visibility = function()
	local visuals_open = ui.get(settings_page) == "Visuals"
	local screen_enabled = ui.get(visuals_ui.screen_indicators)
	local keybinds_enabled = screen_enabled and multiselect_has(visuals_ui.screen_select, "Keybinds List")
	local slowdown_enabled = screen_enabled and multiselect_has(visuals_ui.screen_select, "Slowdown Indicator")
	local damage_enabled = screen_enabled and multiselect_has(visuals_ui.screen_select, "Damage Indicator")
	local hitmarkers_enabled = screen_enabled and multiselect_has(visuals_ui.screen_select, "Hitmarkers")

	set_builder_visible(visuals_ui.header, true, visuals_open)
	set_builder_visible(visuals_ui.space, true, visuals_open)
	set_builder_visible(visuals_ui.screen_indicators, true, visuals_open)
	set_builder_visible(visuals_ui.screen_select, screen_enabled, visuals_open)
	set_builder_visible(visuals_ui.keybinds_color_label, keybinds_enabled, visuals_open)
	set_builder_visible(visuals_ui.keybinds_accent, keybinds_enabled, visuals_open)
	set_builder_visible(visuals_ui.slowdown_color_label, slowdown_enabled, visuals_open)
	set_builder_visible(visuals_ui.slowdown_accent, slowdown_enabled, visuals_open)
	set_builder_visible(visuals_ui.damage_font, damage_enabled, visuals_open)
	set_builder_visible(visuals_ui.hitmarker_select, hitmarkers_enabled, visuals_open)
	set_builder_visible(visuals_ui.hitmarker_hit_color, hitmarkers_enabled and multiselect_has(visuals_ui.hitmarker_select, "Hit"), visuals_open)
	set_builder_visible(visuals_ui.hitmarker_miss_color, hitmarkers_enabled and multiselect_has(visuals_ui.hitmarker_select, "Miss"), visuals_open)
	set_builder_visible(visuals_ui.aspect_ratio, true, visuals_open)
	set_builder_visible(visuals_ui.aspect_value, ui.get(visuals_ui.aspect_ratio), visuals_open)
	set_builder_visible(visuals_ui.viewmodel, true, visuals_open)
	set_builder_visible(visuals_ui.viewmodel_fov, ui.get(visuals_ui.viewmodel), visuals_open)
	set_builder_visible(visuals_ui.viewmodel_x, ui.get(visuals_ui.viewmodel), visuals_open)
	set_builder_visible(visuals_ui.viewmodel_y, ui.get(visuals_ui.viewmodel), visuals_open)
	set_builder_visible(visuals_ui.viewmodel_z, ui.get(visuals_ui.viewmodel), visuals_open)
	set_builder_visible(visuals_ui.viewmodel_hand, ui.get(visuals_ui.viewmodel), visuals_open)
	local scope_enabled = ui.get(visuals_ui.scope_overlay)
	set_builder_visible(visuals_ui.scope_overlay, true, visuals_open)
	set_builder_visible(visuals_ui.scope_color_label, scope_enabled, visuals_open)
	set_builder_visible(visuals_ui.scope_color, scope_enabled, visuals_open)
	set_builder_visible(visuals_ui.scope_size, scope_enabled, visuals_open)
	set_builder_visible(visuals_ui.scope_gap, scope_enabled, visuals_open)
	set_builder_visible(visuals_ui.event_logger, true, visuals_open)
	set_builder_visible(visuals_ui.logger_hit, ui.get(visuals_ui.event_logger), visuals_open)
	set_builder_visible(visuals_ui.logger_hit_color, ui.get(visuals_ui.event_logger) and ui.get(visuals_ui.logger_hit), visuals_open)
	set_builder_visible(visuals_ui.logger_miss, ui.get(visuals_ui.event_logger), visuals_open)
	set_builder_visible(visuals_ui.logger_miss_color, ui.get(visuals_ui.event_logger) and ui.get(visuals_ui.logger_miss), visuals_open)
	set_builder_visible(visuals_ui.logger_purchases, ui.get(visuals_ui.event_logger), visuals_open)
	set_builder_visible(visuals_ui.logger_purchase_color, ui.get(visuals_ui.event_logger) and ui.get(visuals_ui.logger_purchases), visuals_open)
	set_builder_visible(visuals_ui.console_color, true, visuals_open)
	set_builder_visible(visuals_ui.console_tint, ui.get(visuals_ui.console_color), visuals_open)
	set_builder_visible(visuals_ui.scoreboard_equipment, true, visuals_open)
	set_builder_visible(visuals_ui.scoreboard_filter, ui.get(visuals_ui.scoreboard_equipment), visuals_open)

	ui.set_visible(visuals_ui.slowdown_x, false)
	ui.set_visible(visuals_ui.slowdown_y, false)
	ui.set_visible(visuals_ui.keybinds_x, false)
	ui.set_visible(visuals_ui.keybinds_y, false)
end

local function refresh_ragebot_visibility()
	local ragebot_open = ui.get(settings_page) == "Ragebot"
	local dormant_enabled = ui.get(ragebot_ui.dormant)
	local auto_switch_enabled = ui.get(ragebot_ui.auto_switch)

	set_builder_visible(ragebot_ui.header, true, ragebot_open)
	set_builder_visible(ragebot_ui.space, true, ragebot_open)
	set_builder_visible(ragebot_ui.dormant, true, ragebot_open)
	set_builder_visible(ragebot_ui.dormant_hotkey, dormant_enabled, ragebot_open)
	set_builder_visible(ragebot_ui.dormant_hitboxes, dormant_enabled, ragebot_open)
	set_builder_visible(ragebot_ui.dormant_hitchance, dormant_enabled, ragebot_open)
	set_builder_visible(ragebot_ui.dormant_accuracy, dormant_enabled, ragebot_open)
	set_builder_visible(ragebot_ui.dormant_damage, dormant_enabled, ragebot_open)
	set_builder_visible(ragebot_ui.auto_switch, true, ragebot_open)
	set_builder_visible(ragebot_ui.auto_switch_hotkey, auto_switch_enabled, ragebot_open)
	set_builder_visible(ragebot_ui.auto_switch_triggers, auto_switch_enabled, ragebot_open)
	set_builder_visible(ragebot_ui.auto_switch_weapon, auto_switch_enabled, ragebot_open)
	set_builder_visible(ragebot_ui.auto_switch_range, auto_switch_enabled, ragebot_open)
	set_builder_visible(ragebot_ui.hideshots_over_dt, true, ragebot_open)
end

local function refresh_misc_visibility()
	local misc_open = ui.get(settings_page) == "Misc"
	local animations_enabled = ui.get(misc_ui.animations_breaker)
	local train_enabled = ui.get(misc_ui.train_jump)
	local auto_buy_enabled = ui.get(misc_ui.auto_buy)
	local fps_enabled = ui.get(misc_ui.fps_optimize)

	set_builder_visible(misc_ui.header, true, misc_open)
	set_builder_visible(misc_ui.space, true, misc_open)
	set_builder_visible(misc_ui.animations_breaker, true, misc_open)
	set_builder_visible(misc_ui.animation_air_legs, animations_enabled, misc_open)
	set_builder_visible(misc_ui.animation_ground_legs, animations_enabled, misc_open)
	set_builder_visible(misc_ui.animation_body_lean, animations_enabled, misc_open)
	set_builder_visible(misc_ui.fast_ladder, true, misc_open)
	set_builder_visible(misc_ui.train_jump, true, misc_open)
	set_builder_visible(misc_ui.train_jump_trigger, train_enabled, misc_open)
	set_builder_visible(misc_ui.train_jump_delay, train_enabled, misc_open)
	set_builder_visible(misc_ui.train_jump_release, train_enabled, misc_open)
	set_builder_visible(misc_ui.enemy_chat, true, misc_open)
	set_builder_visible(misc_ui.auto_buy, true, misc_open)
	set_builder_visible(misc_ui.auto_buy_primary, auto_buy_enabled, misc_open)
	set_builder_visible(misc_ui.auto_buy_secondary, auto_buy_enabled, misc_open)
	set_builder_visible(misc_ui.auto_buy_grenades, auto_buy_enabled, misc_open)
	set_builder_visible(misc_ui.auto_buy_utilities, auto_buy_enabled, misc_open)
	set_builder_visible(misc_ui.auto_buy_fast, auto_buy_enabled, misc_open)
	set_builder_visible(misc_ui.fps_optimize, true, misc_open)
	set_builder_visible(misc_ui.fps_options, fps_enabled, misc_open)
end

local misc_dependency_controls = {
	misc_ui.animations_breaker,
	misc_ui.animation_body_lean,
	misc_ui.fast_ladder,
	misc_ui.train_jump,
	misc_ui.auto_buy,
	misc_ui.fps_optimize
}

for i = 1, #misc_dependency_controls do
	ui.set_callback(misc_dependency_controls[i], refresh_misc_visibility)
end

local visual_dependency_controls = {
	visuals_ui.screen_indicators,
	visuals_ui.screen_select,
	visuals_ui.hitmarker_select,
	visuals_ui.aspect_ratio,
	visuals_ui.viewmodel,
	visuals_ui.scope_overlay,
	visuals_ui.event_logger,
	visuals_ui.logger_hit,
	visuals_ui.logger_miss,
	visuals_ui.logger_purchases,
	visuals_ui.console_color,
	visuals_ui.scoreboard_equipment
}

for i = 1, #visual_dependency_controls do
	ui.set_callback(visual_dependency_controls[i], refresh_visuals_visibility)
end

local ragebot_dependency_controls = {
	ragebot_ui.dormant,
	ragebot_ui.auto_switch
}

for i = 1, #ragebot_dependency_controls do
	ui.set_callback(ragebot_dependency_controls[i], refresh_ragebot_visibility)
end

local function save_scalar(key, reference)
	ui.set_callback(reference, function()
		if loading_state then
			return
		end

		state_settings[loaded_state][key] = ui.get(reference)
		save_states()
		refresh_builder_visibility()
	end)
end

for key, reference in pairs(scalar_controls) do
	save_scalar(key, reference)
end

for i = 1, 14 do
	local index = i

	ui.set_callback(builder_ui.mod_custom[index], function()
		if not loading_state then
			state_settings[loaded_state].mod_custom[index] = ui.get(builder_ui.mod_custom[index])
			save_states()
		end
	end)

	ui.set_callback(builder_ui.delay_custom[index], function()
		if not loading_state then
			state_settings[loaded_state].delay_custom[index] = ui.get(builder_ui.delay_custom[index])
			save_states()
		end
	end)
end

ui.set_callback(builder_ui.state, function()
	if loading_state then
		return
	end

	loaded_state = ui.get(builder_ui.state)
	load_state_into_menu(loaded_state)
end)

local function refresh_hotkeys_visibility()
	local builder_open = ui.get(settings_page) == "Builder"
	local enabled = ui.get(hotkeys_ui.enabled)

	set_other_settings_visible(false)
	ui.set_visible(hotkeys_ui.enabled, builder_open)
	ui.set_visible(native_other_ui.slow_motion, builder_open and enabled)
	ui.set_visible(native_other_ui.slow_motion_hotkey, builder_open and enabled)
	ui.set_visible(native_other_ui.leg_movement, builder_open and enabled)
	ui.set_visible(native_other_ui.on_shot_anti_aim, builder_open and enabled)
	ui.set_visible(native_other_ui.on_shot_anti_aim_hotkey, builder_open and enabled)
	ui.set_visible(native_other_ui.fake_peek, builder_open and enabled)
	ui.set_visible(native_other_ui.fake_peek_hotkey, builder_open and enabled)
	ui.set_visible(hotkeys_ui.freestanding, builder_open and enabled)
	ui.set_visible(hotkeys_ui.left, builder_open and enabled)
	ui.set_visible(hotkeys_ui.right, builder_open and enabled)
	ui.set_visible(hotkeys_ui.forward, builder_open and enabled)
end

ui.set_callback(hotkeys_ui.enabled, refresh_hotkeys_visibility)

local function refresh_page_visibility()
	local builder_open = ui.get(settings_page) == "Builder"
	local main_open = ui.get(settings_page) == "Main"

	refresh_builder_visibility()
	refresh_ragebot_visibility()
	refresh_visuals_visibility()
	refresh_misc_visibility()
	refresh_hotkeys_visibility()
	set_fake_lag_settings_visible(builder_open)
	ui.set_visible(settings_spacing, builder_open)
	ui.set_visible(fake_lag_ui.welcome_title, main_open)
	ui.set_visible(fake_lag_ui.welcome_creator, main_open)
	ui.set_visible(fake_lag_ui.welcome_update, main_open)
	ui.set_visible(fake_lag_ui.builder_space, builder_open)
	ui.set_visible(fake_lag_ui.safe_head, builder_open)
	ui.set_visible(fake_lag_ui.safe_head_conditions, builder_open and ui.get(fake_lag_ui.safe_head))
	ui.set_visible(
		fake_lag_ui.safe_head_height,
		builder_open and ui.get(fake_lag_ui.safe_head)
			and multiselect_has(fake_lag_ui.safe_head_conditions, "Height Advantage")
	)
	ui.set_visible(fake_lag_ui.avoid_backstab, builder_open)

	for i = 1, #config_ui.controls do
		ui.set_visible(config_ui.controls[i], main_open)
	end
end

ui.set_callback(settings_page, refresh_page_visibility)

config_ui.database_key = "tamayura_config_presets_v1"
config_ui.presets = {}
config_ui.names = {}
config_ui.refreshing = false
config_ui.clipboard = {
	char_array = ffi.typeof("char[?]"),
	get_count = vtable_bind("vgui2.dll", "VGUI_System010", 7, "int(__thiscall*)(void*)"),
	set_text = vtable_bind("vgui2.dll", "VGUI_System010", 9, "void(__thiscall*)(void*, const char*, int)"),
	get_text = vtable_bind("vgui2.dll", "VGUI_System010", 11, "int(__thiscall*)(void*, int, const char*, int)")
}

function config_ui.notify(message, success)
	message = tostring(message or "")
	ui.set(config_ui.status, message)
	client.color_log(success == false and 235 or 110, success == false and 80 or 190, success == false and 80 or 255, "[Tamayura Configs] " .. message)
end

function config_ui.clipboard_get()
	local ok_count, length = pcall(config_ui.clipboard.get_count)

	if not ok_count or type(length) ~= "number" or length <= 1 then
		return nil
	end

	local buffer = config_ui.clipboard.char_array(length)
	local ok_read = pcall(config_ui.clipboard.get_text, 0, buffer, length)

	if not ok_read then
		return nil
	end

	return ffi.string(buffer, length - 1):gsub("%z", "")
end

function config_ui.clipboard_set(value)
	if type(value) ~= "string" or value == "" then
		return false
	end

	return pcall(config_ui.clipboard.set_text, value, #value)
end

function config_ui.trim(value)
	return tostring(value or ""):gsub("[%c]", ""):gsub("^%s+", ""):gsub("%s+$", "")
end

function config_ui.collect_references(destination, prefix, source, excluded)
	for key, reference in pairs(source) do
		if type(reference) == "number" and not excluded[key] then
			destination[prefix .. key] = reference
		end
	end
end

function config_ui.references()
	local references = {}

	config_ui.collect_references(references, "fake_lag.", fake_lag_ui, {
		welcome_title = true,
		welcome_creator = true,
		welcome_update = true,
		builder_space = true,
		backstab_target = true
	})
	config_ui.collect_references(references, "hotkeys.", hotkeys_ui, {})
	config_ui.collect_references(references, "native_other.", native_other_ui, {})
	config_ui.collect_references(references, "visuals.", visuals_ui, {
		header = true,
		space = true,
		keybinds_color_label = true,
		slowdown_color_label = true,
		scope_color_label = true
	})
	config_ui.collect_references(references, "ragebot.", ragebot_ui, {
		header = true,
		space = true,
		auto_switch_pending = true
	})
	config_ui.collect_references(references, "misc.", misc_ui, {
		header = true,
		space = true
	})

	for i = 1, #fake_lag_references do
		references["native_fake_lag." .. i] = fake_lag_references[i]
	end

	return references
end

function config_ui.read_reference(reference)
	local result = { pcall(ui.get, reference) }

	if not result[1] then
		return nil
	end

	local values = {}

	for i = 2, #result do
		values[#values + 1] = result[i]
	end

	if #values >= 3
		and type(values[1]) == "boolean"
		and (type(values[2]) == "number" or type(values[2]) == "string")
		and type(values[3]) == "number" then
		return {
			kind = "hotkey",
			mode = normalize_hotkey_mode(values[2]),
			key = values[3] or 0
		}
	elseif #values > 1 then
		return {
			kind = "tuple",
			values = values
		}
	end

	return values[1]
end

function config_ui.write_reference(reference, value)
	if type(value) == "table" and value.kind == "hotkey" then
		return pcall(ui.set, reference, normalize_hotkey_mode(value.mode), tonumber(value.key) or 0)
	elseif type(value) == "table" and value.kind == "tuple" then
		local values = value.values or {}

		-- Presets created before the hotkey fix contain the active state as the
		-- first tuple value. Ignore it and restore only the mode and virtual key.
		if #values >= 3
			and type(values[1]) == "boolean"
			and (type(values[2]) == "number" or type(values[2]) == "string")
			and type(values[3]) == "number" then
			return pcall(ui.set, reference, normalize_hotkey_mode(values[2]), values[3])
		end

		return pcall(ui.set, reference, unpack(values))
	elseif type(value) == "table" then
		return pcall(ui.set, reference, unpack(value))
	end

	return pcall(ui.set, reference, value)
end

function config_ui.pack()
	save_states()

	local values = {}

	for id, reference in pairs(config_ui.references()) do
		local value = config_ui.read_reference(reference)

		if value ~= nil then
			values[id] = value
		end
	end

	return {
		format = 1,
		script = "Tamayura",
		version = "BETA",
		values = values,
		builder_states = ui.get(builder_storage),
		selected_state = ui.get(builder_ui.state)
	}
end

function config_ui.valid_preset(preset)
	return type(preset) == "table"
		and preset.script == "Tamayura"
		and type(preset.values) == "table"
		and type(preset.builder_states) == "string"
end

function config_ui.apply(preset)
	if not config_ui.valid_preset(preset) then
		config_ui.notify("Preset is damaged or incompatible", false)
		return false
	end

	local references = config_ui.references()
	local failed = 0

	for id, value in pairs(preset.values) do
		local reference = references[id]

		if reference ~= nil then
			local ok = config_ui.write_reference(reference, value)

			if not ok then
				failed = failed + 1
			end
		end
	end

	ui.set(builder_storage, preset.builder_states)
	load_saved_states()

	if type(preset.selected_state) == "string" and state_settings[preset.selected_state] ~= nil then
		loaded_state = preset.selected_state
		ui.set(builder_ui.state, loaded_state)
	end

	load_state_into_menu(loaded_state)
	refresh_page_visibility()

	if failed > 0 then
		config_ui.notify("Loaded with " .. failed .. " unsupported settings", false)
		return false
	end

	return true
end

function config_ui.write_database()
	local ok, result = pcall(database.write, config_ui.database_key, config_ui.presets)
	return ok and result ~= false
end

function config_ui.selected()
	local selected = ui.get(config_ui.preset_list)

	if type(selected) == "number" then
		return config_ui.names[selected + 1]
	elseif type(selected) == "string" then
		for i = 1, #config_ui.names do
			if config_ui.names[i] == selected then
				return selected
			end
		end
	end

	return nil
end

function config_ui.refresh(preferred)
	config_ui.names = {}

	for name, preset in pairs(config_ui.presets) do
		if type(name) == "string" and config_ui.valid_preset(preset) then
			config_ui.names[#config_ui.names + 1] = name
		end
	end

	table.sort(config_ui.names, function(a, b)
		return a:lower() < b:lower()
	end)

	local display = #config_ui.names > 0 and config_ui.names or { "No presets saved" }
	config_ui.refreshing = true
	ui.update(config_ui.preset_list, display)

	if #config_ui.names > 0 then
		local selected = 1

		for i = 1, #config_ui.names do
			if config_ui.names[i] == preferred then
				selected = i
				break
			end
		end

		ui.set(config_ui.preset_list, selected - 1)
		ui.set(config_ui.preset_name, config_ui.names[selected])
	else
		ui.set(config_ui.preset_list, 0)
	end

	config_ui.refreshing = false
end

function config_ui.create_preset()
	local name = config_ui.trim(ui.get(config_ui.preset_name))

	if name == "" then
		config_ui.notify("Enter a preset name", false)
		return
	elseif config_ui.presets[name] ~= nil then
		config_ui.notify("Preset already exists; use Save", false)
		return
	end

	config_ui.presets[name] = config_ui.pack()

	if not config_ui.write_database() then
		config_ui.presets[name] = nil
		config_ui.notify("Failed to create preset", false)
		return
	end

	config_ui.refresh(name)
	config_ui.notify("Created " .. name, true)
end

function config_ui.save_preset()
	local name = config_ui.selected()

	if name == nil then
		config_ui.notify("Select a preset first", false)
		return
	end

	local previous = config_ui.presets[name]
	config_ui.presets[name] = config_ui.pack()

	if not config_ui.write_database() then
		config_ui.presets[name] = previous
		config_ui.notify("Failed to save preset", false)
		return
	end

	config_ui.refresh(name)
	config_ui.notify("Saved " .. name, true)
end

function config_ui.load_preset()
	local name = config_ui.selected()
	local preset = name ~= nil and config_ui.presets[name] or nil

	if preset == nil then
		config_ui.notify("Select a preset first", false)
		return
	end

	if config_ui.apply(preset) then
		config_ui.notify("Loaded " .. name, true)
	end
end

function config_ui.export_preset()
	local name = config_ui.selected()
	local preset = name ~= nil and config_ui.presets[name] or nil

	if preset == nil then
		config_ui.notify("Select a preset first", false)
		return
	end

	local ok_json, raw = pcall(json.stringify, {
		format = 1,
		name = name,
		preset = preset
	})

	if not ok_json then
		config_ui.notify("Failed to encode preset", false)
		return
	end

	local ok_encode, encoded = pcall(base64.encode, raw)

	if not ok_encode or type(encoded) ~= "string"
		or not config_ui.clipboard_set("Tamayura_" .. encoded) then
		config_ui.notify("Failed to copy preset", false)
		return
	end

	config_ui.notify("Exported " .. name .. " to clipboard", true)
end

function config_ui.import_preset()
	local clipboard_value = config_ui.clipboard_get()

	if type(clipboard_value) ~= "string" or clipboard_value == "" then
		config_ui.notify("Clipboard is empty", false)
		return
	end

	clipboard_value = clipboard_value:gsub("```[%w_-]*", ""):gsub("```", "")
		:gsub("^%s+", ""):gsub("%s+$", "")

	if clipboard_value:sub(1, 9):lower() == "tamayura_" then
		clipboard_value = clipboard_value:sub(10)
	end

	local ok_decode, raw = pcall(base64.decode, clipboard_value)
	local ok_parse, payload = false, nil

	if ok_decode and type(raw) == "string" then
		ok_parse, payload = pcall(json.parse, raw)
	end

	if not ok_parse or type(payload) ~= "table" or not config_ui.valid_preset(payload.preset) then
		config_ui.notify("Clipboard does not contain a Tamayura preset", false)
		return
	end

	local name = config_ui.trim(payload.name)

	if name == "" then
		name = config_ui.trim(ui.get(config_ui.preset_name))
	end

	if name == "" then
		name = "Imported"
	end

	local base_name = name
	local suffix = 2

	while config_ui.presets[name] ~= nil do
		name = base_name .. " (" .. suffix .. ")"
		suffix = suffix + 1
	end

	config_ui.presets[name] = payload.preset

	if not config_ui.write_database() then
		config_ui.presets[name] = nil
		config_ui.notify("Failed to import preset", false)
		return
	end

	config_ui.refresh(name)
	config_ui.apply(payload.preset)
	config_ui.notify("Imported " .. name, true)
end

function config_ui.initialize()
	local ok, saved = pcall(database.read, config_ui.database_key)
	config_ui.presets = ok and type(saved) == "table" and saved or {}
	config_ui.refresh()
end

ui.set_callback(config_ui.preset_list, function()
	if config_ui.refreshing then
		return
	end

	local selected = config_ui.selected()

	if selected ~= nil then
		ui.set(config_ui.preset_name, selected)
	end
end)

config_ui.initialize()

local aa_context_cache = {}
local aa_context_owned = false

local function override_context(reference, key, value)
	if aa_context_cache[key] ~= value then
		aa_context_cache[key] = value
		reference:override(value)
	end
end

local function clear_context_cache()
	aa_context_cache = {}
end

local function restore_context()
	if not aa_context_owned then
		return
	end

	aa_enabled:override()
	aa_pitch:override()
	aa_pitch_value:override()
	aa_yaw_base:override()
	aa_yaw:override()
	aa_yaw_offset:override()
	aa_yaw_jitter:override()
	aa_yaw_jitter_value:override()
	aa_body_yaw:override()
	aa_body_yaw_value:override()
	aa_freestanding_body_yaw:override()
	aa_edge_yaw:override()
	aa_freestanding:override()
	aa_freestanding_hotkey:override()
	aa_roll:override()
	aa_context_owned = false
	clear_context_cache()
end

local function normalize_yaw(value)
	return (value + 180) % 360 - 180
end

local function clamp(value, minimum, maximum)
	return math.max(minimum, math.min(maximum, value))
end

local function round_number(value)
	return value >= 0 and math.floor(value + 0.5) or math.ceil(value - 0.5)
end

local function random_integer(minimum, maximum)
	minimum = math.floor(minimum)
	maximum = math.floor(maximum)

	if minimum > maximum then
		minimum, maximum = maximum, minimum
	end

	return client.random_int(minimum, maximum)
end

local function randomize_angle(value, percent)
	if percent <= 0 then
		return value
	end

	local random_offset = random_integer(-1500, 1500) * 0.01
	local randomized = value + random_offset * percent * 0.01

	return round_number(clamp(randomized, -180, 180))
end

-- Neverlose Tamayura keeps a separate flip runtime for every player state.
-- When the state changes, the current side is copied to the new runtime so a
-- landing or movement transition cannot invert the real/fake side by itself.
local builder_runtime = {
	phase = 0,
	active_state = nil,
	states = {}
}

for i = 1, #player_states do
	builder_runtime.states[player_states[i]] = {
		yaw = false,
		yaw_tick = 0,
		yaw_method = nil,
		custom = 1,
		body = false
	}
end

local state_tracker = {
	stable = nil,
	landing_state = nil,
	landing_ticks = 0,
	tick = -1,
	result = nil
}

local manual_hotkey_runtime = {
	selected = nil,
	previous = {}
}

local manual_hotkeys = {
	{ name = "Left", reference = hotkeys_ui.left, yaw = -90 },
	{ name = "Right", reference = hotkeys_ui.right, yaw = 90 },
	{ name = "Forward", reference = hotkeys_ui.forward, yaw = 180 }
}

local function resolve_manual_hotkey()
	if not ui.get(hotkeys_ui.enabled) then
		manual_hotkey_runtime.selected = nil
		manual_hotkey_runtime.previous = {}
		return nil
	end

	local newly_active

	for i = 1, #manual_hotkeys do
		local hotkey = manual_hotkeys[i]
		local active = ui.get(hotkey.reference) == true

		if active and not manual_hotkey_runtime.previous[hotkey.name] then
			newly_active = hotkey
		end

		manual_hotkey_runtime.previous[hotkey.name] = active
	end

	if newly_active ~= nil then
		manual_hotkey_runtime.selected = newly_active
	elseif manual_hotkey_runtime.selected ~= nil
		and not ui.get(manual_hotkey_runtime.selected.reference) then
		manual_hotkey_runtime.selected = nil

		for i = 1, #manual_hotkeys do
			if ui.get(manual_hotkeys[i].reference) then
				manual_hotkey_runtime.selected = manual_hotkeys[i]
				break
			end
		end
	end

	return manual_hotkey_runtime.selected ~= nil and manual_hotkey_runtime.selected.yaw or nil
end

local function reset_state_tracker()
	state_tracker.stable = nil
	state_tracker.landing_state = nil
	state_tracker.landing_ticks = 0
	state_tracker.tick = -1
	state_tracker.result = nil
end

local function detect_player_state(cmd)
	local local_player = entity.get_local_player()

	if local_player == nil or not entity.is_alive(local_player) then
		return nil
	end

	-- get_original() is required because Tamayura owns the visible reference.
	local custom_freestanding = ui.get(hotkeys_ui.enabled) and ui.get(hotkeys_ui.freestanding)
	local native_freestanding_hotkey = aa_freestanding_hotkey:get_original()

	if type(native_freestanding_hotkey) == "table" then
		native_freestanding_hotkey = native_freestanding_hotkey[1]
	end

	if custom_freestanding or aa_freestanding:get_original() and native_freestanding_hotkey then
		return "Freestanding"
	end

	local flags = entity.get_prop(local_player, "m_fFlags") or 0
	local velocity_x, velocity_y = entity.get_prop(local_player, "m_vecVelocity")
	local duck_amount = entity.get_prop(local_player, "m_flDuckAmount") or 0
	local speed = math.sqrt((velocity_x or 0) ^ 2 + (velocity_y or 0) ^ 2)
	local on_ground = bit.band(flags, 1) ~= 0
	local crouching = bit.band(flags, 2) ~= 0
		or duck_amount > 0.5
		or cmd.in_duck == 1
		or cmd.in_duck == true

	if not on_ground then
		return crouching and "Air Crouching" or "Air"
	end

	if crouching then
		return speed > 2 and "Move Crouching" or "Crouching"
	end

	if ui.get(slow_motion) and ui.get(slow_motion_hotkey) and speed > 2 then
		return "Slowing"
	end

	return speed > 2 and "Running" or "Standing"
end

local function is_air_state(state)
	return state == "Air" or state == "Air Crouching"
end

local function resolve_player_state(cmd)
	local raw = detect_player_state(cmd)

	if raw == nil then
		reset_state_tracker()
		return nil
	end

	local tick = globals.tickcount()

	if state_tracker.tick == tick then
		return state_tracker.result or raw
	end

	state_tracker.tick = tick

	if state_tracker.stable == nil then
		state_tracker.stable = raw
	elseif is_air_state(state_tracker.stable) and not is_air_state(raw) then
		state_tracker.landing_ticks = state_tracker.landing_ticks + 1
		state_tracker.landing_state = raw

		if state_tracker.landing_ticks >= 3 then
			state_tracker.stable = state_tracker.landing_state
			state_tracker.landing_state = nil
			state_tracker.landing_ticks = 0
		end
	else
		state_tracker.stable = raw
		state_tracker.landing_state = nil
		state_tracker.landing_ticks = 0
	end

	state_tracker.result = state_tracker.stable
	return state_tracker.result
end

local function enter_state(state)
	if builder_runtime.active_state == state then
		return builder_runtime.states[state]
	end

	local previous = builder_runtime.states[builder_runtime.active_state]
	local runtime = builder_runtime.states[state]

	if previous ~= nil and previous ~= runtime then
		runtime.yaw = previous.yaw
		runtime.body = previous.body
	end

	builder_runtime.active_state = state
	runtime.yaw_tick = 0
	runtime.yaw_method = nil
	runtime.custom = 1

	return runtime
end

-- Exact port of aa_builder.flip: only sent commands advance the timer; a
-- Min/Max or Custom delay chooses a new target on each sent command.
local function flip_yaw(runtime, data, sent_packet)
	local method = data.delay_mode

	if runtime.yaw_method ~= method then
		runtime.yaw_method = method
		runtime.yaw_tick = 0
		runtime.custom = 1
	end

	if sent_packet then
		runtime.yaw_tick = runtime.yaw_tick + 1

		local timing

		if method == "Min\\Max" then
			timing = random_integer(data.delay_min, data.delay_max)
		elseif method == "Custom" then
			local count = math.max(2, math.min(14, data.delay_amount))
			runtime.custom = random_integer(1, count)
			timing = data.delay_custom[runtime.custom]
		else
			timing = data.delay_default
			local variation = math.floor(timing * data.delay_variation * 0.01)

			if variation > 0 then
				timing = math.max(1, timing + random_integer(-variation, variation))
			end
		end

		if runtime.yaw_tick >= math.max(1, timing) then
			runtime.yaw_tick = 0
			runtime.yaw = not runtime.yaw
		end
	end

	return runtime.yaw
end

local function reset_yaw_flip(runtime)
	runtime.yaw_tick = 0
	runtime.yaw_method = nil
	runtime.custom = 1
end

local function modifier_context(data)
	local modifier = data.modifier

	if modifier == "Off" then
		return "Off", 0, 0
	end

	local amount = data.mod_default

	if data.mod_mode == "Min\\Max" then
		amount = random_integer(data.mod_min, data.mod_max)
	elseif data.mod_mode == "Custom" then
		local count = math.max(2, math.min(14, data.mod_amount))
		local index = builder_runtime.phase % count + 1
		amount = data.mod_custom[index]
	else
		amount = randomize_angle(amount, data.mod_randomization)
	end

	-- Native GameSense Skitter has its own wide internal animation and does
	-- not treat the slider as a strict angular limit. Build it manually so the
	-- selected amount is the real maximum deviation.
	if modifier == "Skitter" then
		local pattern = { -1, 1, -1, -1, 1, 1 }
		local index = builder_runtime.phase % #pattern + 1
		return "Off", 0, amount * pattern[index]
	end

	if modifier == "3-way" or modifier == "5-way" then
		local ways = modifier == "3-way" and { -1, 0, 1 } or { -1, -0.5, 0, 0.5, 1 }
		local index = builder_runtime.phase % #ways + 1
		return "Off", 0, amount * ways[index]
	end

	-- GameSense has no native Spin modifier. Keep the modifier disabled and
	-- apply the rotating result directly to the final yaw, like X-way above.
	if modifier == "Spin" then
		local progress = builder_runtime.phase % 16 / 15
		return "Off", 0, -amount + amount * 2 * progress
	end

	return modifier, amount, 0
end

local function dispatch_context(context)
	aa_context_owned = true
	override_context(aa_enabled, "enabled", true)
	override_context(aa_pitch, "pitch", "Down")
	override_context(aa_yaw, "yaw", "180")
	override_context(aa_yaw_base, "yaw_base", context.yaw_base)
	override_context(aa_yaw_offset, "yaw_offset", context.yaw_offset)
	override_context(aa_yaw_jitter, "yaw_jitter", context.yaw_jitter)
	override_context(aa_yaw_jitter_value, "yaw_jitter_value", context.yaw_jitter_value)
	override_context(aa_body_yaw, "body_yaw", context.body_yaw)
	override_context(aa_body_yaw_value, "body_yaw_value", context.body_yaw_value)
	override_context(aa_freestanding_body_yaw, "freestanding_body_yaw", false)
	override_context(aa_edge_yaw, "edge_yaw", false)
	override_context(aa_freestanding, "freestanding", context.freestanding)

	if context.freestanding then
		aa_freestanding_hotkey:override({ "Always on", 0 })
	else
		aa_freestanding_hotkey:override()
	end

	override_context(aa_roll, "roll", 0)
end

function fake_lag_ui.is_knife_threat(player)
	local weapon = player ~= nil and entity.get_player_weapon(player) or nil

	if weapon == nil then
		return false
	end

	local definition = entity.get_prop(weapon, "m_iItemDefinitionIndex")
	local data = definition ~= nil and csgo_weapons[definition] or nil
	local classname = entity.get_classname(weapon) or ""
	local taser = definition ~= nil and bit.band(definition, 65535) == 31
	return not taser and (data ~= nil and data.type == "knife" or classname:find("Knife") ~= nil)
end

function fake_lag_ui.find_backstab_target(player)
	if not ui.get(fake_lag_ui.avoid_backstab) then
		fake_lag_ui.backstab_target = nil
		return nil
	end

	local px, py, pz = entity.get_origin(player)

	if px == nil then
		fake_lag_ui.backstab_target = nil
		return nil
	end

	local locked = fake_lag_ui.backstab_target
	local closest, closest_distance

	if locked ~= nil and entity.is_alive(locked) and not entity.is_dormant(locked)
		and fake_lag_ui.is_knife_threat(locked) then
		local lx, ly, lz = entity.get_origin(locked)

		if lx ~= nil then
			local distance = ragebot_ui.distance_3d(px, py, pz, lx, ly, lz)

			if distance <= 330 then
				closest, closest_distance = locked, distance
			end
		end
	end

	local enemies = entity.get_players(true) or {}

	for i = 1, #enemies do
		local enemy = enemies[i]

		if enemy ~= locked and entity.is_alive(enemy) and not entity.is_dormant(enemy)
			and fake_lag_ui.is_knife_threat(enemy) then
			local ex, ey, ez = entity.get_origin(enemy)

			if ex ~= nil then
				local distance = ragebot_ui.distance_3d(px, py, pz, ex, ey, ez)

				if distance < 300 and (closest == nil or distance + 40 < closest_distance) then
					closest, closest_distance = enemy, distance
				end
			end
		end
	end

	fake_lag_ui.backstab_target = closest
	return closest
end

function fake_lag_ui.safe_head_active(player)
	if not ui.get(fake_lag_ui.safe_head) then
		return false
	end

	local flags = entity.get_prop(player, "m_fFlags") or 0
	local duck_amount = entity.get_prop(player, "m_flDuckAmount") or 0
	local grounded = bit.band(flags, 1) ~= 0
	local crouching = bit.band(flags, 2) ~= 0 or duck_amount > 0.7
	local weapon = entity.get_player_weapon(player)
	local definition = weapon ~= nil and entity.get_prop(weapon, "m_iItemDefinitionIndex") or nil
	local taser = definition ~= nil and bit.band(definition, 65535) == 31
	local safe = not grounded and crouching
		and multiselect_has(fake_lag_ui.safe_head_conditions, "Air Crouch")
		or grounded and crouching
			and multiselect_has(fake_lag_ui.safe_head_conditions, "Crouching")
		or taser and multiselect_has(fake_lag_ui.safe_head_conditions, "Taser")
		or fake_lag_ui.is_knife_threat(player)
			and multiselect_has(fake_lag_ui.safe_head_conditions, "Knife")

	if not safe and multiselect_has(fake_lag_ui.safe_head_conditions, "Height Advantage") then
		local threat = client.current_threat()
		local _, _, player_z = entity.get_origin(player)
		local threat_z

		if threat ~= nil then
			local _, _, origin_z = entity.get_origin(threat)
			threat_z = origin_z
		end

		safe = player_z ~= nil and threat_z ~= nil
			and player_z - threat_z >= ui.get(fake_lag_ui.safe_head_height)
	end

	return safe
end

function fake_lag_ui.apply_builder_context(player, context)
	local backstab_target = fake_lag_ui.find_backstab_target(player)

	if backstab_target ~= nil then
		local px, py = entity.get_origin(player)
		local tx, ty = entity.get_origin(backstab_target)

		if px ~= nil and tx ~= nil then
			local _, view_yaw = client.camera_angles()
			local attacker_yaw = math.deg(math.atan2(ty - py, tx - px))
			context.yaw_base = "Local view"
			context.yaw_offset = normalize_yaw(attacker_yaw - view_yaw - 180)
			context.yaw_jitter = "Off"
			context.yaw_jitter_value = 0
			context.body_yaw = "Off"
			context.body_yaw_value = 0
			context.freestanding = false
		end
	elseif fake_lag_ui.safe_head_active(player) then
		context.yaw_base = "At targets"
		context.yaw_offset = 0
		context.yaw_jitter = "Off"
		context.yaw_jitter_value = 0
		context.body_yaw = "Off"
		context.body_yaw_value = 0
		context.freestanding = false
	end
end

local function run_builder(cmd)
	local state = resolve_player_state(cmd)

	if state == nil then
		builder_runtime.active_state = nil
		restore_context()
		return
	end

	local data = state_settings[state]
	local runtime = enter_state(state)
	local sent_packet = cmd.chokedcommands == 0
	local manual_yaw = resolve_manual_hotkey()

	if sent_packet then
		builder_runtime.phase = builder_runtime.phase + 1
	end

	local side
	local yaw_offset

	if state == "Freestanding" then
		reset_yaw_flip(runtime)
		side = runtime.yaw
		yaw_offset = 0
	elseif data.yaw == "Left\\Right" then
		side = flip_yaw(runtime, data, sent_packet)
		yaw_offset = side and data.yaw_left or data.yaw_right
		yaw_offset = randomize_angle(yaw_offset, data.yaw_randomization)
	else
		reset_yaw_flip(runtime)
		side = runtime.yaw
		yaw_offset = data.yaw_static
	end

	local modifier_mode, modifier_amount, manual_modifier

	if state == "Freestanding" then
		modifier_mode, modifier_amount, manual_modifier = "Off", 0, 0
	else
		modifier_mode, modifier_amount, manual_modifier = modifier_context(data)
	end

	local final_yaw_offset = normalize_yaw(yaw_offset + manual_modifier)
	local body_mode = "Off"
	local body_value = 0

	if data.body_yaw == "Jitter" then
		local body_side = state ~= "Freestanding" and data.yaw == "Left\\Right"
			and side
			or builder_runtime.phase % 2 == 0
		local overlap = antiaim_data.get_overlap(true) or 0
		local maximum = overlap * 30
		local related = final_yaw_offset * 1.6180339887
		local body_left = related - maximum
		local body_right = related + maximum

		runtime.body = body_side
		body_mode = "Static"
		body_value = body_side and body_left or body_right
		body_value = round_number(clamp(body_value, -180, 180))
	end

	local context = {
		yaw_base = state == "Freestanding" and "At targets"
			or data.yaw_base == "At targets" and "At targets"
			or "Local view",
		yaw_offset = final_yaw_offset,
		yaw_jitter = modifier_mode,
		yaw_jitter_value = modifier_amount,
		body_yaw = body_mode,
		body_yaw_value = body_value,
		freestanding = state == "Freestanding"
	}

	if manual_yaw ~= nil then
		context.yaw_base = "Local view"
		context.yaw_offset = manual_yaw
		context.yaw_jitter = "Off"
		context.yaw_jitter_value = 0
		context.freestanding = false
	end

	fake_lag_ui.apply_builder_context(entity.get_local_player(), context)

	if sent_packet then
		dispatch_context(context)
	end

	set_standard_settings_visible(false)
end

local train_jump_runtime = {
	start_time = nil,
	was_active = false,
	jumped = false
}

local function reset_train_jump()
	train_jump_runtime.start_time = nil
	train_jump_runtime.was_active = false
	train_jump_runtime.jumped = false
end

local function reset_fast_ladder()
	-- Fast Ladder has no delayed state; this function intentionally remains so
	-- death, level-change and shutdown cleanup paths stay symmetrical.
end

local function run_fast_ladder(command, player)
	if not ui.get(misc_ui.fast_ladder) then
		reset_fast_ladder()
		return
	end

	local move_type = entity.get_prop(player, "m_MoveType")
	if move_type ~= 9 or command.forwardmove == 0 then
		return
	end

	local camera_pitch = client.camera_angles()
	local descending = command.forwardmove < 0 or camera_pitch > 45
	command.in_moveleft = descending and 1 or 0
	command.in_moveright = descending and 0 or 1
	command.in_forward = descending and 1 or 0
	command.in_back = descending and 0 or 1
	command.pitch = 89
	command.yaw = normalize_yaw(command.yaw + 90)
end

local function run_train_jump(command)
	if not ui.get(misc_ui.train_jump) then
		reset_train_jump()
		return
	end

	local active = ui.get(misc_ui.train_jump_trigger) == true
	local pressed = active and not train_jump_runtime.was_active

	if pressed then
		train_jump_runtime.start_time = globals.realtime()
		train_jump_runtime.jumped = false
	end

	train_jump_runtime.was_active = active

	if train_jump_runtime.start_time == nil then
		return
	end

	local elapsed = (globals.realtime() - train_jump_runtime.start_time) * 1000
	local jump_delay = ui.get(misc_ui.train_jump_delay)
	local jump_window = math.max(35, globals.tickinterval() * 2000)
	command.in_duck = 1

	if elapsed >= jump_delay and elapsed <= jump_delay + jump_window then
		command.in_jump = 1
		train_jump_runtime.jumped = true
	end

	if elapsed >= ui.get(misc_ui.train_jump_release) then
		command.in_duck = 0
		train_jump_runtime.start_time = nil
	end
end

local function run_misc_command(command)
	local player = entity.get_local_player()

	if player == nil or not entity.is_alive(player) then
		reset_fast_ladder()
		reset_train_jump()
		return
	end

	run_fast_ladder(command, player)
	run_train_jump(command)
end

-- Misc features ported from the standalone GameSense scripts in the project.
local enemy_chat_last = {}
local panorama_game_state = panorama.open().GameStateAPI

local function reveal_enemy_chat(event)
	if not ui.get(misc_ui.enemy_chat) then
		return
	end

	local player = client.userid_to_entindex(event.userid)

	if player == nil or player == 0 or not entity.is_enemy(player) then
		return
	end

	local xuid = panorama_game_state.GetPlayerXuidStringFromEntIndex(player)

	if panorama_game_state.IsSelectedPlayerMuted(xuid)
		or cvar.cl_mute_enemy_team:get_int() == 1
		or cvar.cl_mute_all_but_friends_and_party:get_int() == 1 then
		return
	end

	client.delay_call(0.2, function()
		if not ui.get(misc_ui.enemy_chat) then
			return
		end

		if enemy_chat_last[player] ~= nil and math.abs(globals.realtime() - enemy_chat_last[player]) < 0.4 then
			return
		end

		local team = entity.get_prop(entity.get_player_resource(), "m_iTeam", player) == 2 and "T" or "CT"
		local place = entity.get_prop(player, "m_szLastPlaceName") or ""
		local token = ("Cstrike_Chat_%s_%s"):format(team, entity.is_alive(player) and "Loc" or "Dead")
		local text = localize(token, {
			s1 = entity.get_player_name(player),
			s2 = event.text or "",
			s3 = localize(place ~= "" and place or "UI_Unknown")
		})

		if chat_ok and chat ~= nil then
			chat.print_player(player, text)
		else
			client.color_log(160, 195, 255, ("[Enemy chat] %s: %s"):format(entity.get_player_name(player), event.text or ""))
		end
	end)
end

local function remember_enemy_chat(event)
	if ui.get(misc_ui.enemy_chat) and event.entity ~= nil and entity.is_enemy(event.entity) then
		enemy_chat_last[event.entity] = globals.realtime()
	end
end

local auto_buy_commands = {
	["-"] = "",
	AWP = "buy awp;",
	["SCAR20 / G3SG1"] = "buy scar20;",
	SSG08 = "buy ssg08;",
	["M4 / AK47"] = "buy m4a1; buy ak47;",
	["Famas / Galil"] = "buy famas; buy galilar;",
	["AUG / SG553"] = "buy aug; buy sg556;",
	["CZ75 / Tec9 / FiveSeven"] = "buy tec9; buy fiveseven; buy cz75a;",
	P250 = "buy p250;",
	["Deagle / Revolver"] = "buy deagle; buy revolver;",
	Dualies = "buy elite;",
	["HE Grenade"] = "buy hegrenade;",
	Molotov = "buy molotov; buy incgrenade;",
	Smoke = "buy smokegrenade;",
	Flash = "buy flashbang;",
	Decoy = "buy decoy;",
	Armor = "buy vest;",
	Helmet = "buy vesthelm;",
	Zeus = "buy taser;",
	Defuser = "buy defuser;"
}

local function auto_buy_command()
	local command = auto_buy_commands[ui.get(misc_ui.auto_buy_secondary)] or ""
	local utilities = ui.get(misc_ui.auto_buy_utilities) or {}
	local grenades = ui.get(misc_ui.auto_buy_grenades) or {}

	for i = 1, #utilities do
		command = command .. (auto_buy_commands[utilities[i]] or "")
	end

	command = command .. (auto_buy_commands[ui.get(misc_ui.auto_buy_primary)] or "")

	for i = 1, #grenades do
		command = command .. (auto_buy_commands[grenades[i]] or "")
	end

	return command
end

local auto_buy_round = -1
local auto_buy_grenades_last = {}

ui.set_callback(misc_ui.auto_buy_grenades, function()
	local selected = ui.get(misc_ui.auto_buy_grenades) or {}

	if #selected > 4 then
		ui.set(misc_ui.auto_buy_grenades, unpack(auto_buy_grenades_last))
		return
	end

	auto_buy_grenades_last = {}

	for i = 1, #selected do
		auto_buy_grenades_last[i] = selected[i]
	end
end)

local function perform_auto_buy()
	if not ui.get(misc_ui.auto_buy) then
		return
	end

	local rules = entity.get_game_rules()
	local round = rules ~= nil and entity.get_prop(rules, "m_totalRoundsPlayed") or globals.tickcount()

	if auto_buy_round == round then
		return
	end

	auto_buy_round = round
	local command = auto_buy_command()
	client.exec(command)

	if ui.get(misc_ui.auto_buy_fast) then
		client.delay_call(0.04, function()
			if ui.get(misc_ui.auto_buy) then
				client.exec(auto_buy_command())
			end
		end)
	end
end

client.set_event_callback("player_say", reveal_enemy_chat)
client.set_event_callback("player_chat", remember_enemy_chat)
client.set_event_callback("round_prestart", function()
	auto_buy_round = -1
	client.delay_call(ui.get(misc_ui.auto_buy_fast) and 0.02 or 0.2, perform_auto_buy)
end)
client.set_event_callback("player_spawn", function(event)
	if client.userid_to_entindex(event.userid) == entity.get_local_player() then
		client.delay_call(0.1, perform_auto_buy)
	end
end)

local function list_has(reference, value)
	local selected = ui.get(reference) or {}

	for i = 1, #selected do
		if selected[i] == value then
			return true
		end
	end

	return false
end

function ragebot_ui.distance_3d(ax, ay, az, bx, by, bz)
	return math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2 + (az - bz) ^ 2)
end

function ragebot_ui.angle_to(ax, ay, az, bx, by, bz)
	local dx, dy, dz = bx - ax, by - ay, bz - az
	local horizontal = math.sqrt(dx * dx + dy * dy)
	return -math.deg(math.atan2(dz, horizontal)), math.deg(math.atan2(dy, dx))
end

ragebot_ui.dormant_points = {
	{ "Head", 58, 4 },
	{ "Chest", 50, 1 },
	{ "Stomach", 40, 1 }
}

function ragebot_ui.run_dormant_aimbot(command, player)
	if not ui.get(ragebot_ui.dormant) or not ui.get(ragebot_ui.dormant_hotkey) or command.in_attack == 1 then
		return
	end

	local weapon = entity.get_player_weapon(player)

	if weapon == nil or (entity.get_prop(weapon, "m_iClip1") or 0) <= 0 then
		return
	end

	local now = globals.curtime()

	if (entity.get_prop(player, "m_flNextAttack") or 0) > now
		or (entity.get_prop(weapon, "m_flNextPrimaryAttack") or 0) > now then
		return
	end

	local eye_x, eye_y, eye_z = client.eye_position()
	local targets = entity.get_players(true) or {}
	local best, best_score

	for i = 1, #targets do
		local target = targets[i]

		if entity.is_alive(target) and entity.is_dormant(target) then
			local _, _, _, _, alpha = entity.get_bounding_box(target)
			local confidence = math.floor((alpha or 0) * 100 + 0.5)

			if confidence >= ui.get(ragebot_ui.dormant_accuracy) and confidence >= ui.get(ragebot_ui.dormant_hitchance) then
				local ox, oy, oz = entity.get_origin(target)

				if ox ~= nil then
					local duck = clamp(entity.get_prop(target, "m_flDuckAmount") or 0, 0, 1)

					for n = 1, #ragebot_ui.dormant_points do
						local point = ragebot_ui.dormant_points[n]

						if list_has(ragebot_ui.dormant_hitboxes, point[1]) then
							local pz = oz + point[2] - duck * (point[1] == "Head" and 10 or 4)
							local hit, damage = client.trace_bullet(player, eye_x, eye_y, eye_z, ox, oy, pz, false)
							damage = (damage or 0) * point[3]

							if (hit == target or hit == nil) and damage >= ui.get(ragebot_ui.dormant_damage) then
								local score = damage

								if best_score == nil or score > best_score then
									best_score = score
									best = { ox, oy, pz }
								end
							end
						end
					end
				end
			end
		end
	end

	if best ~= nil then
		local definition = entity.get_prop(weapon, "m_iItemDefinitionIndex")
		local weapon_data = definition and csgo_weapons[definition]
		local grounded = bit.band(entity.get_prop(player, "m_fFlags") or 0, 1) ~= 0

		if weapon_data ~= nil and weapon_data.type == "sniperrifle"
			and entity.get_prop(player, "m_bIsScoped") ~= 1 and grounded then
			command.in_attack2 = 1
			return
		end

		command.pitch, command.yaw = ragebot_ui.angle_to(eye_x, eye_y, eye_z, best[1], best[2], best[3])
		command.in_attack = 1
	end
end

ragebot_ui.auto_switch_pending = nil

function ragebot_ui.queue_auto_switch(enemy, trigger)
	if not ui.get(ragebot_ui.auto_switch) or not ui.get(ragebot_ui.auto_switch_hotkey)
		or not list_has(ragebot_ui.auto_switch_triggers, trigger) then
		return
	end

	local player = entity.get_local_player()

	if player == nil or not entity.is_alive(player) or enemy == nil or enemy == 0
		or not entity.is_enemy(enemy) or not entity.is_alive(enemy) then
		return
	end

	local px, py, pz = entity.get_origin(player)
	local ex, ey, ez = entity.get_origin(enemy)

	if px ~= nil and ex ~= nil and ragebot_ui.distance_3d(px, py, pz, ex, ey, ez) <= ui.get(ragebot_ui.auto_switch_range) then
		ragebot_ui.auto_switch_pending = globals.tickcount() + 1
	end
end

function ragebot_ui.update_overrides(player)
	if ui.get(ragebot_ui.hideshots_over_dt) and ui.get(on_shot_anti_aim) and ui.get(on_shot_anti_aim_hotkey) then
		double_tap_override:override(false)
	else
		double_tap_override:override()
	end
end

function ragebot_ui.run(command)
	local player = entity.get_local_player()
	ragebot_ui.update_overrides(player)

	if player == nil or not entity.is_alive(player) then
		return
	end

	ragebot_ui.run_dormant_aimbot(command, player)

	if ragebot_ui.auto_switch_pending ~= nil and globals.tickcount() >= ragebot_ui.auto_switch_pending then
		if ui.get(ragebot_ui.auto_switch) and ui.get(ragebot_ui.auto_switch_hotkey) then
			client.exec(ui.get(ragebot_ui.auto_switch_weapon) == "Taser" and "use weapon_taser" or "use weapon_ssg08")
		end

		ragebot_ui.auto_switch_pending = nil
	end
end

local function get_local_animation_layer(player, index)
	if extended_entity == nil then
		return nil
	end

	local ok_entity, wrapped = pcall(extended_entity.new, player)

	if not ok_entity or wrapped == nil then
		return nil
	end

	local ok_layer, layer = pcall(wrapped.get_anim_overlay, wrapped, index)
	return ok_layer and layer or nil
end

local function restore_animation_breaker()
	leg_movement_override:override()
end

local function run_animation_breaker()
	if not ui.get(misc_ui.animations_breaker) then
		restore_animation_breaker()
		return
	end

	local player = entity.get_local_player()

	if player == nil or not entity.is_alive(player) then
		restore_animation_breaker()
		return
	end

	local flags = entity.get_prop(player, "m_fFlags") or 0
	local velocity_x, velocity_y = entity.get_prop(player, "m_vecVelocity")
	local speed = math.sqrt((velocity_x or 0) ^ 2 + (velocity_y or 0) ^ 2)
	local on_ground = bit.band(flags, 1) ~= 0
	local leg_override

	if on_ground then
		local ground = ui.get(misc_ui.animation_ground_legs)

		if ground == "Static" then
			entity.set_prop(player, "m_flPoseParameter", 1, 0)
			leg_override = "Always slide"
		elseif ground == "Jitter" then
			entity.set_prop(player, "m_flPoseParameter", globals.tickcount() % 4 >= 2 and 0.5 or 0.25, 0)
			leg_override = "Always slide"
		elseif ground == "Walking" then
			entity.set_prop(player, "m_flPoseParameter", 0, 7)
			leg_override = "Never slide"
		end
	else
		local air = ui.get(misc_ui.animation_air_legs)

		if air == "Static" then
			entity.set_prop(player, "m_flPoseParameter", 0.5, 6)
		elseif air == "Walking" then
			local layer = get_local_animation_layer(player, 6)

			if layer ~= nil then
				layer.weight = 1
				layer.cycle = globals.curtime() * 0.5 % 1
			else
				entity.set_prop(player, "m_flPoseParameter", globals.curtime() * 0.5 % 1, 6)
			end
		end
	end

	if leg_override ~= nil then
		leg_movement_override:override(leg_override)
	else
		leg_movement_override:override()
	end

	local lean = ui.get(misc_ui.animation_body_lean)

	if lean > 0 and speed > 3 then
		local layer = get_local_animation_layer(player, 12)
		local weight = lean * 0.01

		if layer ~= nil then
			layer.weight = weight
		else
			entity.set_prop(player, "m_flPoseParameter", weight, 12)
		end
	end
end

local function restore_misc_features()
	restore_animation_breaker()
	reset_fast_ladder()
	reset_train_jump()
end

local visuals_runtime = {
	drag = nil,
	aspect_owned = false,
	viewmodel_owned = false,
	scope_owned = false,
	scope_alpha = 0,
	console_color_owned = false,
	console_materials = {},
	fps_settings = {},
	shots = {},
	markers = {},
	screen_logs = {},
	keybind_rows = {},
	keybind_order = 0,
	keybind_alpha = 0,
	keybind_width = 122,
	slowdown_alpha = 0,
	slowdown_fill = 1
}

local scope_overlay_reference

do
	local ok, reference = pcall(ui.reference, "VISUALS", "Effects", "Remove scope overlay")
	scope_overlay_reference = ok and reference or nil
end

local function animate(value, target, speed)
	local amount = math.min(1, globals.frametime() * speed)
	return value + (target - value) * amount
end

local function color_value(reference)
	local r, g, b, a = ui.get(reference)
	return r or 255, g or 255, b or 255, a or 255
end

local function rounded_outline(x, y, width, height, radius, r, g, b, a, thickness)
	x, y, width, height = math.floor(x), math.floor(y), math.floor(width), math.floor(height)
	radius = math.floor(math.min(radius, width * 0.5, height * 0.5))
	thickness = math.max(1, math.floor(thickness or 1))

	renderer.rectangle(x + radius, y, math.max(1, width - radius * 2), thickness, r, g, b, a)
	renderer.rectangle(x + radius, y + height - thickness, math.max(1, width - radius * 2), thickness, r, g, b, a)
	renderer.rectangle(x, y + radius, thickness, math.max(1, height - radius * 2), r, g, b, a)
	renderer.rectangle(x + width - thickness, y + radius, thickness, math.max(1, height - radius * 2), r, g, b, a)
	renderer.circle_outline(x + radius, y + radius, r, g, b, a, radius, 180, 0.25, thickness)
	renderer.circle_outline(x + width - radius, y + radius, r, g, b, a, radius, 270, 0.25, thickness)
	renderer.circle_outline(x + width - radius, y + height - radius, r, g, b, a, radius, 0, 0.25, thickness)
	renderer.circle_outline(x + radius, y + height - radius, r, g, b, a, radius, 90, 0.25, thickness)
end

local function rounded_fill(x, y, width, height, radius, r, g, b, a)
	x, y, width, height = math.floor(x), math.floor(y), math.floor(width), math.floor(height)
	radius = math.floor(math.min(radius, width * 0.5, height * 0.5))

	renderer.rectangle(x + radius, y, math.max(1, width - radius * 2), height, r, g, b, a)
	renderer.rectangle(x, y + radius, width, math.max(1, height - radius * 2), r, g, b, a)
	renderer.circle(x + radius, y + radius, r, g, b, a, radius, 0, 1)
	renderer.circle(x + width - radius, y + radius, r, g, b, a, radius, 0, 1)
	renderer.circle(x + width - radius, y + height - radius, r, g, b, a, radius, 0, 1)
	renderer.circle(x + radius, y + height - radius, r, g, b, a, radius, 0, 1)
end

local function soft_rounded_shadow(x, y, width, height, radius, r, g, b, alpha, size)
	local layers = math.max(1, math.floor(size))
	local steps = math.min(8, layers)

	for step = steps, 1, -1 do
		local layer = math.max(1, math.floor(layers * step / steps))
		local fade = 1 - layer / (layers + 1)
		rounded_outline(
			x - layer,
			y - layer,
			width + layer * 2,
			height + layer * 2,
			radius + layer,
			r, g, b,
			math.floor(alpha * fade * fade * 0.16),
			1
		)
	end
end

local function radial_circle(x, y, radius, inner, outer, alpha)
	for current = radius, 1, -1 do
		local factor = current / radius
		local inverse = 1 - factor
		local r = math.floor(inner[1] * inverse + outer[1] * factor)
		local g = math.floor(inner[2] * inverse + outer[2] * factor)
		local b = math.floor(inner[3] * inverse + outer[3] * factor)
		local a = math.floor((inner[4] * inverse + outer[4] * factor) * alpha)
		renderer.circle(x, y, r, g, b, a, current, 0, 1)
	end
end

local function selection_contains(reference, option)
	local selected = { ui.get(reference) }

	-- GameSense builds differ here: some return a table for multiselects,
	-- while older builds return the selected values as multiple results.
	if #selected == 1 and type(selected[1]) == "table" then
		selected = selected[1]
	end

	for i = 1, #selected do
		if selected[i] == option then
			return true
		end
	end

	return false
end


local function drag_visual_widget(name, x_reference, y_reference, width, height)
	local x, y = ui.get(x_reference), ui.get(y_reference)

	if not ui.is_menu_open() then
		if not client.key_state(0x01) then
			visuals_runtime.drag = nil
		end
		return x, y
	end

	local mouse_x, mouse_y = ui.mouse_position()
	local mouse_down = client.key_state(0x01)
	local hovered = mouse_x >= x and mouse_x <= x + width and mouse_y >= y and mouse_y <= y + height

	if mouse_down then
		if visuals_runtime.drag == nil and hovered then
			local pitch, yaw = client.camera_angles()
			visuals_runtime.drag = {
				name = name,
				x = mouse_x - x,
				y = mouse_y - y,
				pitch = pitch,
				yaw = yaw
			}
		end

		if visuals_runtime.drag ~= nil and visuals_runtime.drag.name == name then
			local current_width, current_height = client.screen_size()
			x = clamp(mouse_x - visuals_runtime.drag.x, 0, math.max(0, current_width - width))
			y = clamp(mouse_y - visuals_runtime.drag.y, 0, math.max(0, current_height - height))
			ui.set(x_reference, math.floor(x))
			ui.set(y_reference, math.floor(y))
		end
	elseif visuals_runtime.drag ~= nil and visuals_runtime.drag.name == name then
		visuals_runtime.drag = nil
	end

	return x, y
end

local function block_gameplay_while_dragging(command)
	local drag = visuals_runtime.drag

	if drag == nil then
		return
	end

	command.in_attack = 0
	command.in_attack2 = 0
	command.in_use = 0
	command.in_reload = 0
	command.in_jump = 0
	command.in_duck = 0
	command.in_forward = 0
	command.in_back = 0
	command.in_moveleft = 0
	command.in_moveright = 0
	command.in_speed = 0
	command.in_walk = 0
	command.forwardmove = 0
	command.sidemove = 0

	if drag.pitch ~= nil and drag.yaw ~= nil then
		command.pitch = drag.pitch
		command.yaw = drag.yaw
	end
end

local visual_binds = {}
local minimum_damage_reference

do
	local ok, reference = pcall(ui.reference, "RAGE", "Aimbot", "Minimum damage")
	minimum_damage_reference = ok and reference or nil
end

local function register_visual_bind(name, tab, container, reference_name)
	local references = { pcall(ui.reference, tab, container, reference_name) }

	if not references[1] then
		return
	end

	local first = references[2]
	local hotkey = references[#references]

	visual_binds[#visual_binds + 1] = {
		name = name,
		enabled = #references >= 3 and first or nil,
		hotkey = hotkey,
		value = nil
	}
end

local function register_minimum_damage_bind()
	local references = { pcall(ui.reference, "RAGE", "Aimbot", "Minimum damage override") }

	if not references[1] then
		return
	end

	-- Native Minimum damage override exposes checkbox, hotkey and value slider.
	-- Keep them separate: treating the last reference as a hotkey hides the bind.
	if #references >= 4 then
		visual_binds[#visual_binds + 1] = {
			name = "Minimum damage",
			enabled = references[2],
			hotkey = references[3],
			value = references[4]
		}
	elseif #references >= 3 then
		visual_binds[#visual_binds + 1] = {
			name = "Minimum damage",
			enabled = nil,
			hotkey = references[2],
			value = references[3]
		}
	end
end

register_minimum_damage_bind()
register_visual_bind("Double tap", "RAGE", "Aimbot", "Double tap")
register_visual_bind("Hide shots", "AA", "Other", "On shot anti-aim")
register_visual_bind("Slow motion", "AA", "Other", "Slow motion")
register_visual_bind("Fake Duck", "RAGE", "Other", "Duck peek assist")
register_visual_bind("Fake peek", "AA", "Other", "Fake peek")
register_visual_bind("Freestanding", "AA", "Anti-aimbot angles", "Freestanding")
register_visual_bind("Force body aim", "RAGE", "Aimbot", "Force body aim")
register_visual_bind("Force safe point", "RAGE", "Aimbot", "Force safe point")

visual_binds[#visual_binds + 1] = { name = "Freestanding", enabled = hotkeys_ui.enabled, hotkey = hotkeys_ui.freestanding }
visual_binds[#visual_binds + 1] = { name = "Left", enabled = hotkeys_ui.enabled, hotkey = hotkeys_ui.left }
visual_binds[#visual_binds + 1] = { name = "Right", enabled = hotkeys_ui.enabled, hotkey = hotkeys_ui.right }
visual_binds[#visual_binds + 1] = { name = "Forward", enabled = hotkeys_ui.enabled, hotkey = hotkeys_ui.forward }
visual_binds[#visual_binds + 1] = { name = "Dormant Aimbot", enabled = ragebot_ui.dormant, hotkey = ragebot_ui.dormant_hotkey }
visual_binds[#visual_binds + 1] = { name = "AutoSwitch", enabled = ragebot_ui.auto_switch, hotkey = ragebot_ui.auto_switch_hotkey }

local function bind_status(bind)
	local hotkey_ok, hotkey_active = pcall(ui.get, bind.hotkey)

	if not hotkey_ok or hotkey_active ~= true then
		return false, nil
	end

	if bind.enabled ~= nil then
		local enabled_ok, enabled = pcall(ui.get, bind.enabled)
		if not enabled_ok or enabled ~= true then
			return false, nil
		end
	end

	local value = "on"

	if bind.value ~= nil then
		local value_ok, current = pcall(ui.get, bind.value)

		if value_ok and current ~= nil then
			current = tonumber(current) or current

			if type(current) == "number" and current > 100 then
				value = "HP + " .. (current - 100)
			else
				value = tostring(current)
			end
		end
	end

	return true, value
end

local function draw_keybinds_list()
	local active = {}

	for i = 1, #visual_binds do
		local is_active, value = bind_status(visual_binds[i])

		if is_active then
			active[visual_binds[i].name] = "[" .. value .. "]"

			if visuals_runtime.keybind_rows[visual_binds[i].name] == nil then
				visuals_runtime.keybind_order = visuals_runtime.keybind_order + 1
				visuals_runtime.keybind_rows[visual_binds[i].name] = {
					alpha = 0,
					order = visuals_runtime.keybind_order
				}
			end
		end
	end

	local preview = ui.is_menu_open() and ui.get(settings_page) == "Visuals"

	if preview and next(active) == nil then
		active["Preview keybind"] = "[on]"

		if visuals_runtime.keybind_rows["Preview keybind"] == nil then
			visuals_runtime.keybind_rows["Preview keybind"] = { alpha = 0, order = 0 }
		end
	end

	local rows = {}
	local longest = 122

	for name, row in pairs(visuals_runtime.keybind_rows) do
		row.alpha = animate(row.alpha, active[name] and 1 or 0, 12)
		row.value = active[name] or row.value or "[on]"

		if row.alpha < 0.01 and not active[name] then
			visuals_runtime.keybind_rows[name] = nil
		else
			rows[#rows + 1] = { name = name, value = row.value, alpha = row.alpha, order = row.order }
			local name_width = renderer.measure_text("", name) or 0
			local value_width = renderer.measure_text("", row.value) or 0
			longest = math.max(longest, name_width + value_width + 38)
		end
	end

	table.sort(rows, function(a, b)
		return a.order < b.order
	end)

	local enabled = ui.get(visuals_ui.screen_indicators) and multiselect_has(visuals_ui.screen_select, "Keybinds List")
	local shown = enabled and (#rows > 0 or preview)
	visuals_runtime.keybind_alpha = animate(visuals_runtime.keybind_alpha, shown and 1 or 0, 10)

	if visuals_runtime.keybind_alpha < 0.01 then
		return
	end

	visuals_runtime.keybind_width = animate(visuals_runtime.keybind_width, longest, 10)
	local width = math.floor(visuals_runtime.keybind_width + 0.5)
	local rows_height = 0

	for i = 1, #rows do
		rows_height = rows_height + 19 * rows[i].alpha
	end

	local height = math.floor(20 + rows_height + 0.5)
	local x, y = drag_visual_widget("keybinds", visuals_ui.keybinds_x, visuals_ui.keybinds_y, width, 18)
	local alpha = visuals_runtime.keybind_alpha
	local r, g, b, a = color_value(visuals_ui.keybinds_accent)
	local glow = 1
	local pulse = 0.78 + math.sin(globals.realtime() * 2.6) * 0.16

	local outline_x, outline_y = x - 5, y - 2
	local outline_width, outline_height = width + 10, height + 5

	if glow > 0 then
		soft_rounded_shadow(outline_x - 2, outline_y - 2, outline_width + 4, outline_height + 4, 10, r, g, b, a * alpha * 0.34 * glow, 12 + 26 * glow)
		soft_rounded_shadow(outline_x, outline_y, outline_width, outline_height, 8, r, g, b, a * alpha * 0.5 * glow, 8 + 12 * glow)
	end

	rounded_outline(outline_x, outline_y, outline_width, outline_height, 8, r, g, b, math.floor(a * alpha * 0.72), 1)
	rounded_outline(outline_x + 1, outline_y + 1, outline_width - 2, outline_height - 2, 7, r, g, b, math.floor(a * alpha * 0.25), 1)

	local title_width = renderer.measure_text("", "Hotkeys") or 42
	local center_x = x + width * 0.5
	local left_width = math.max(0, math.floor(width * 0.5 - title_width * 0.5 - 9))
	local right_x = math.floor(center_x + title_width * 0.5 + 8)
	local right_width = math.max(0, x + width - right_x)

	if left_width > 0 then
		renderer.gradient(x + 2, y + 9, left_width, 1, r, g, b, 0, r, g, b, math.floor(a * alpha * pulse), true)
	end
	if right_width > 0 then
		renderer.gradient(right_x, y + 9, right_width, 1, r, g, b, math.floor(a * alpha * pulse), r, g, b, 0, true)
	end
	renderer.circle(math.floor(center_x - title_width * 0.5 - 5), y + 9, r, g, b, math.floor(a * alpha), 2, 0, 1)
	renderer.circle(math.floor(center_x + title_width * 0.5 + 5), y + 9, r, g, b, math.floor(a * alpha), 2, 0, 1)
	renderer.text(center_x, y + 4, 244, 247, 253, math.floor(255 * alpha), "c", 0, "Hotkeys")

	local row_y = y + 21
	for i = 1, #rows do
		local row = rows[i]
		local row_alpha = alpha * row.alpha
		local slide = math.floor((1 - row.alpha) * 8)
		local current_x = x + slide
		local wave = 0.65 + math.sin(globals.realtime() * 2.4 + row.order * 0.8) * 0.2

		renderer.circle(current_x + 4, math.floor(row_y + 7), r, g, b, math.floor(a * row_alpha * wave), 2, 0, 1)
		renderer.circle_outline(current_x + 4, math.floor(row_y + 7), r, g, b, math.floor(a * row_alpha * 0.2), 4, 0, 1, 1)
		renderer.text(current_x + 11, row_y, 232, 237, 247, math.floor(245 * row_alpha), "", 0, row.name)
		renderer.text(x + width - 2, row_y, r, g, b, math.floor(a * row_alpha), "r", 0, row.value)
		renderer.gradient(current_x + 11, row_y + 15, math.max(1, width - slide - 13), 1, 255, 255, 255, 0, 255, 255, 255, math.floor(16 * row_alpha), true)
		row_y = row_y + 19 * row.alpha
	end
end

local function draw_slowdown_indicator()
	local player = entity.get_local_player()
	local modifier = player ~= nil and entity.is_alive(player) and entity.get_prop(player, "m_flVelocityModifier") or 1
	modifier = clamp(tonumber(modifier) or 1, 0, 1)
	local preview = ui.is_menu_open() and ui.get(settings_page) == "Visuals"

	if preview and modifier >= 0.99 then
		modifier = 0.72 + math.sin(globals.realtime() * 1.8) * 0.18
	end

	local enabled = ui.get(visuals_ui.screen_indicators) and multiselect_has(visuals_ui.screen_select, "Slowdown Indicator")
	local shown = enabled and (modifier < 0.99 or preview)
	visuals_runtime.slowdown_alpha = animate(visuals_runtime.slowdown_alpha, shown and 1 or 0, 10)
	visuals_runtime.slowdown_fill = animate(visuals_runtime.slowdown_fill, modifier, 9)

	if visuals_runtime.slowdown_alpha < 0.01 then
		return
	end

	local size = 82
	local x, y = drag_visual_widget("slowdown", visuals_ui.slowdown_x, visuals_ui.slowdown_y, size, size)
	local center_x, center_y = x + 41, y + 36
	local r, g, b, a = color_value(visuals_ui.slowdown_accent)
	local alpha = visuals_runtime.slowdown_alpha
	local pulse = 0.8 + math.sin(globals.realtime() * 3.2) * 0.2
	local danger = 1 - visuals_runtime.slowdown_fill
	local angle = (visuals_runtime.slowdown_fill * 360 - 90) * math.pi / 180
	local end_x = center_x + math.cos(angle) * 27
	local end_y = center_y + math.sin(angle) * 27

	for layer = 7, 1, -1 do
		local radius = 18 + layer * 4
		local layer_alpha = math.floor(a * alpha * danger * 0.38 * (1 - layer / 8) * 0.22)
		renderer.circle(center_x, center_y, r, g, b, layer_alpha, radius, 0, 1)
	end

	radial_circle(center_x, center_y, 27, { 5, 8, 15, 225 }, { 12, 17, 29, 160 }, alpha)
	renderer.circle_outline(center_x, center_y, 255, 255, 255, math.floor(22 * alpha), 29, 0, 1, 1)
	renderer.circle_outline(center_x, center_y, r, g, b, math.floor(a * alpha * 0.16), 34 + math.sin(globals.realtime() * 2.5) * 2, 0, 1, 2)
	renderer.circle_outline(center_x, center_y, r, g, b, math.floor(a * alpha * pulse), 29, -90, visuals_runtime.slowdown_fill, 3)
	renderer.circle(end_x, end_y, r, g, b, math.floor(a * alpha), 3, 0, 1)
	renderer.triangle(center_x + 1, center_y - 16, center_x - 5, center_y - 6, center_x, center_y - 6, r, g, b, math.floor(a * alpha))
	renderer.triangle(center_x, center_y - 8, center_x + 5, center_y - 8, center_x - 2, center_y + 1, r, g, b, math.floor(a * alpha))
	renderer.text(center_x, center_y + 10, 242, 247, 255, math.floor(255 * alpha), "c", 0, string.format("%d%%", math.floor(visuals_runtime.slowdown_fill * 100 + 0.5)))
end

local function draw_screen_indicators()
	if not ui.get(visuals_ui.screen_indicators)
		or not multiselect_has(visuals_ui.screen_select, "Damage Indicator") then
		return
	end

	local width, height = client.screen_size()
	local center_x, center_y = math.floor(width * 0.5), math.floor(height * 0.5)
	local damage = "0"

	if minimum_damage_reference ~= nil then
		local ok, current = pcall(ui.get, minimum_damage_reference)

		if ok then
			current = tonumber(current) or 0
			damage = current > 100 and "HP + " .. (current - 100) or tostring(current)
		end
	end

	for i = 1, #visual_binds do
		local bind = visual_binds[i]

		if bind.name == "Minimum damage" then
			local active, value = bind_status(bind)

			if active then
				damage = value
			end

			break
		end
	end

	local font = ui.get(visuals_ui.damage_font)
	local flags = font == "Bold" and "cb" or font == "Pixel" and "c-" or "c"
	renderer.text(center_x + 16, center_y - 12, 5, 8, 14, 210, flags, 0, damage)
	renderer.text(center_x + 15, center_y - 13, 242, 247, 253, 255, flags, 0, damage)
end
local function hitmarker_enabled(kind)
	return ui.get(visuals_ui.screen_indicators)
		and multiselect_has(visuals_ui.screen_select, "Hitmarkers")
		and multiselect_has(visuals_ui.hitmarker_select, kind)
end

local function push_hitmarker(shot, miss)
	local kind = miss and "Miss" or "Hit"

	if not hitmarker_enabled(kind) or shot == nil or shot.x == nil or shot.y == nil or shot.z == nil then
		return
	end

	visuals_runtime.markers[#visuals_runtime.markers + 1] = {
		x = shot.x,
		y = shot.y,
		z = shot.z,
		miss = miss,
		created = globals.realtime()
	}
end

local function draw_hitmarkers()
	local duration = 1.5
	local now = globals.realtime()

	for i = #visuals_runtime.markers, 1, -1 do
		local marker = visuals_runtime.markers[i]
		local elapsed = now - marker.created
		local kind = marker.miss and "Miss" or "Hit"

		if elapsed >= duration or not hitmarker_enabled(kind) then
			table.remove(visuals_runtime.markers, i)
		else
			local screen_x, screen_y = renderer.world_to_screen(marker.x, marker.y, marker.z)

			if screen_x ~= nil then
				local color_reference = marker.miss and visuals_ui.hitmarker_miss_color or visuals_ui.hitmarker_hit_color
				local r, g, b, a = color_value(color_reference)
				local progress = elapsed / duration
				local alpha = math.min(1, (1 - progress) * 3)
				local rise = math.sin(math.min(1, progress) * math.pi) * 5
				local x, y = math.floor(screen_x), math.floor(screen_y - rise)
				local final_alpha = math.floor(a * alpha)

				for layer = 2, 1, -1 do
					renderer.circle(x, y, r, g, b, math.floor(final_alpha * 0.025 * (3 - layer)), 6 + layer * 2, 0, 1)
				end

				if marker.miss then
					for thickness = 0, 1 do
						renderer.line(x - 4, y - 4 + thickness, x + 4, y + 4 + thickness, r, g, b, final_alpha)
						renderer.line(x + 4, y - 4 + thickness, x - 4, y + 4 + thickness, r, g, b, final_alpha)
					end
				else
					local outline_alpha = math.floor(220 * alpha)

					for offset = -1, 1 do
						renderer.line(x - 4, y + offset, x - 1, y + 3 + offset, 5, 7, 12, outline_alpha)
						renderer.line(x - 1, y + 3 + offset, x + 5, y - 4 + offset, 5, 7, 12, outline_alpha)
					end

					renderer.line(x - 4, y, x - 1, y + 3, r, g, b, final_alpha)
					renderer.line(x - 1, y + 3, x + 5, y - 4, r, g, b, final_alpha)
				end
			end
		end
	end
end

local logger_hitgroups = {
	[0] = "generic",
	[1] = "head",
	[2] = "chest",
	[3] = "stomach",
	[4] = "left arm",
	[5] = "right arm",
	[6] = "left leg",
	[7] = "right leg",
	[8] = "neck",
	[10] = "gear"
}

local function logger_target_name(target)
	local ok, name = pcall(entity.get_player_name, target or 0)
	return ok and name or "unknown"
end

local function logger_print(color_reference, message)
	local r, g, b = color_value(color_reference)
	local text = tostring(message)

	-- A trailing NUL keeps the prefix and the message on one console line.
	client.color_log(r, g, b, "[Tamayura] \0")
	client.color_log(225, 230, 240, text)

	table.insert(visuals_runtime.screen_logs, 1, {
		text = text,
		r = r,
		g = g,
		b = b,
		created = globals.realtime(),
		alpha = 0,
		offset = 18
	})

	while #visuals_runtime.screen_logs > 10 do
		table.remove(visuals_runtime.screen_logs)
	end
end

local function draw_logger_feed()
	local now = globals.realtime()
	local prefix = "[Tamayura] "
	local prefix_width = renderer.measure_text("", prefix) or 62
	local y = 8

	for i = #visuals_runtime.screen_logs, 1, -1 do
		local entry = visuals_runtime.screen_logs[i]
		local age = now - entry.created
		local alive = ui.get(visuals_ui.event_logger) and age < 5
		entry.alpha = animate(entry.alpha, alive and 1 or 0, 12)
		entry.offset = animate(entry.offset, 0, 11)

		if entry.alpha < 0.01 and not alive then
			table.remove(visuals_runtime.screen_logs, i)
		end
	end

	for i = 1, #visuals_runtime.screen_logs do
		local entry = visuals_runtime.screen_logs[i]
		local age = now - entry.created
		local fade = age > 4.35 and clamp((5 - age) / 0.65, 0, 1) or 1
		local alpha = entry.alpha * fade
		local x = math.floor(7 - entry.offset)

		renderer.text(x, y, entry.r, entry.g, entry.b, math.floor(255 * alpha), "d", 0, prefix)
		renderer.text(x + prefix_width, y, 225, 230, 240, math.floor(255 * alpha), "d", 0, entry.text)
		y = y + 16 * entry.alpha
	end
end

client.set_event_callback("aim_fire", function(event)
	if event.id == nil then
		return
	end

	visuals_runtime.shots[event.id] = {
		hitgroup = event.hitgroup,
		damage = event.damage,
		hitchance = event.hit_chance,
		backtrack = event.backtrack,
		x = event.x,
		y = event.y,
		z = event.z
	}
end)

client.set_event_callback("aim_hit", function(event)
	local shot = event.id ~= nil and visuals_runtime.shots[event.id] or nil
	push_hitmarker(shot, false)

	if event.id ~= nil then
		visuals_runtime.shots[event.id] = nil
	end

	if not ui.get(visuals_ui.event_logger) or not ui.get(visuals_ui.logger_hit) then
		return
	end

	local target = logger_target_name(event.target)
	local wanted = logger_hitgroups[shot ~= nil and shot.hitgroup or event.hitgroup] or "generic"
	local actual = logger_hitgroups[event.hitgroup] or "generic"
	local damage = tonumber(event.damage) or 0
	local hitchance = tonumber(event.hit_chance or shot ~= nil and shot.hitchance) or 0
	local backtrack = tonumber(shot ~= nil and shot.backtrack) or 0
	local health = tonumber(event.health)
	local details = string.format("hc: %d%%, bt: %d", hitchance, backtrack)

	if wanted ~= actual then
		details = details .. string.format(", mismatch: %s -> %s", wanted, actual)
	end
	if health ~= nil then
		details = details .. string.format(", hp: %d", health)
	end

	logger_print(
		visuals_ui.logger_hit_color,
		string.format("Hit %s's %s for %d damage [%s]", target, actual, damage, details)
	)
end)

client.set_event_callback("aim_miss", function(event)
	local shot = event.id ~= nil and visuals_runtime.shots[event.id] or nil
	push_hitmarker(shot, true)

	if event.id ~= nil then
		visuals_runtime.shots[event.id] = nil
	end

	if not ui.get(visuals_ui.event_logger) or not ui.get(visuals_ui.logger_miss) then
		return
	end

	local target = logger_target_name(event.target)
	local hitgroup = logger_hitgroups[shot ~= nil and shot.hitgroup or event.hitgroup] or "generic"
	local damage = tonumber(shot ~= nil and shot.damage) or 0
	local hitchance = tonumber(event.hit_chance or shot ~= nil and shot.hitchance) or 0
	local backtrack = tonumber(shot ~= nil and shot.backtrack) or 0
	local reason = event.reason == "?" and "resolver" or tostring(event.reason or "unknown")

	logger_print(
		visuals_ui.logger_miss_color,
		string.format("Missed %s's %s (%d dmg) due to %s [hc: %d%%, bt: %d]", target, hitgroup, damage, reason, hitchance, backtrack)
	)
end)

client.set_event_callback("item_purchase", function(event)
	if not ui.get(visuals_ui.event_logger) or not ui.get(visuals_ui.logger_purchases) then
		return
	end

	local player = client.userid_to_entindex(event.userid or 0)
	local local_player = entity.get_local_player()

	if player ~= nil and player > 0 and local_player ~= nil and entity.is_enemy(player) then
		local weapon = tostring(event.weapon or "item"):gsub("^weapon_", ""):gsub("^item_", "")
		logger_print(visuals_ui.logger_purchase_color, string.format("%s bought %s", logger_target_name(player), weapon))
	end
end)

client.set_event_callback("round_prestart", function()
	visuals_runtime.shots = {}
	visuals_runtime.markers = {}
end)

local aspect_original

local function restore_aspect_ratio()
	if visuals_runtime.aspect_owned and cvar.r_aspectratio ~= nil then
		cvar.r_aspectratio:set_float(aspect_original or 0)
		visuals_runtime.aspect_owned = false
	end
end

local function update_aspect_ratio()
	if not ui.get(visuals_ui.aspect_ratio) or cvar.r_aspectratio == nil then
		restore_aspect_ratio()
		return
	end

	if not visuals_runtime.aspect_owned then
		aspect_original = cvar.r_aspectratio:get_float()
		visuals_runtime.aspect_owned = true
	end

	cvar.r_aspectratio:set_float(ui.get(visuals_ui.aspect_value) * 0.01)
end

local viewmodel_original = {}

local function restore_viewmodel()
	if not visuals_runtime.viewmodel_owned then
		return
	end

	if cvar.viewmodel_fov ~= nil then cvar.viewmodel_fov:set_float(viewmodel_original.fov) end
	if cvar.viewmodel_offset_x ~= nil then cvar.viewmodel_offset_x:set_float(viewmodel_original.x) end
	if cvar.viewmodel_offset_y ~= nil then cvar.viewmodel_offset_y:set_float(viewmodel_original.y) end
	if cvar.viewmodel_offset_z ~= nil then cvar.viewmodel_offset_z:set_float(viewmodel_original.z) end
	if cvar.cl_righthand ~= nil then cvar.cl_righthand:set_int(viewmodel_original.hand) end
	visuals_runtime.viewmodel_owned = false
end

local function update_viewmodel()
	if not ui.get(visuals_ui.viewmodel) then
		restore_viewmodel()
		return
	end

	if not visuals_runtime.viewmodel_owned then
		viewmodel_original.fov = cvar.viewmodel_fov ~= nil and cvar.viewmodel_fov:get_float() or 68
		viewmodel_original.x = cvar.viewmodel_offset_x ~= nil and cvar.viewmodel_offset_x:get_float() or 0
		viewmodel_original.y = cvar.viewmodel_offset_y ~= nil and cvar.viewmodel_offset_y:get_float() or 0
		viewmodel_original.z = cvar.viewmodel_offset_z ~= nil and cvar.viewmodel_offset_z:get_float() or 0
		viewmodel_original.hand = cvar.cl_righthand ~= nil and cvar.cl_righthand:get_int() or 1
		visuals_runtime.viewmodel_owned = true
	end

	if cvar.viewmodel_fov ~= nil then cvar.viewmodel_fov:set_float(ui.get(visuals_ui.viewmodel_fov)) end
	if cvar.viewmodel_offset_x ~= nil then cvar.viewmodel_offset_x:set_float(ui.get(visuals_ui.viewmodel_x) * 0.1) end
	if cvar.viewmodel_offset_y ~= nil then cvar.viewmodel_offset_y:set_float(ui.get(visuals_ui.viewmodel_y) * 0.1) end
	if cvar.viewmodel_offset_z ~= nil then cvar.viewmodel_offset_z:set_float(ui.get(visuals_ui.viewmodel_z) * 0.1) end
	if cvar.cl_righthand ~= nil then cvar.cl_righthand:set_int(ui.get(visuals_ui.viewmodel_hand) == "Right" and 1 or 0) end
end

local function restore_scope_overlay()
	if visuals_runtime.scope_owned and scope_overlay_reference ~= nil then
		ui.set(scope_overlay_reference, visuals_runtime.scope_original == true)
	end

	visuals_runtime.scope_owned = false
	visuals_runtime.scope_original = nil
	visuals_runtime.scope_alpha = 0
end

local function remove_native_scope_overlay()
	if scope_overlay_reference == nil or not ui.get(visuals_ui.scope_overlay) then
		return
	end

	if not visuals_runtime.scope_owned then
		visuals_runtime.scope_original = ui.get(scope_overlay_reference)
		visuals_runtime.scope_owned = true
	end

	ui.set(scope_overlay_reference, true)
end

local function update_scope_overlay()
	if not ui.get(visuals_ui.scope_overlay) then
		restore_scope_overlay()
		return
	end

	remove_native_scope_overlay()

	-- Better scope overlay timing: paint_ui enables native suppression before
	-- the next HUD pass; paint releases the reference only after that pass.
	-- Keeping it permanently enabled does not suppress the black scope lines
	-- on every GameSense build.
	if scope_overlay_reference ~= nil then
		ui.set(scope_overlay_reference, false)
	end

	local local_player = entity.get_local_player()
	local weapon = local_player ~= nil and entity.get_player_weapon(local_player) or nil
	local zoom_level = weapon ~= nil and entity.get_prop(weapon, "m_zoomLevel") or nil
	local scoped = local_player ~= nil and entity.get_prop(local_player, "m_bIsScoped") == 1
	local resume_zoom = local_player ~= nil and entity.get_prop(local_player, "m_bResumeZoom") == 1
	local active = local_player ~= nil
		and entity.is_alive(local_player)
		and weapon ~= nil
		and zoom_level ~= nil
		and zoom_level > 0
		and scoped
		and not resume_zoom
	local fade_step = globals.frametime() * 12
	visuals_runtime.scope_alpha = clamp(
		visuals_runtime.scope_alpha + (active and fade_step or -fade_step),
		0,
		1
	)

	local alpha = visuals_runtime.scope_alpha

	if alpha <= 0 then
		return
	end

	local screen_width, screen_height = client.screen_size()
	local scale = screen_height / 1080
	local size = ui.get(visuals_ui.scope_size) * scale
	local gap = ui.get(visuals_ui.scope_gap) * scale
	local thickness = 1
	gap = gap + size * (1 - alpha)

	local length = math.max(0, size - gap)

	if length <= 0 then
		return
	end

	local center_x, center_y = screen_width * 0.5, screen_height * 0.5
	local half_thickness = thickness > 1 and thickness * 0.5 or 0
	local r, g, b, a = color_value(visuals_ui.scope_color)
	local solid_alpha = math.floor(a * alpha)
	local clear_alpha = 0

	renderer.gradient(center_x - size + 2, center_y - half_thickness, length, thickness,
		r, g, b, clear_alpha, r, g, b, solid_alpha, true)
	renderer.gradient(center_x + gap, center_y - half_thickness, length, thickness,
		r, g, b, solid_alpha, r, g, b, clear_alpha, true)

	renderer.gradient(center_x - half_thickness, center_y - size + 2, thickness, length,
		r, g, b, clear_alpha, r, g, b, solid_alpha, false)

	renderer.gradient(center_x - half_thickness, center_y + gap, thickness, length,
		r, g, b, solid_alpha, r, g, b, clear_alpha, false)
end

local fps_convars = {
	{ option = "Fog", name = "fog_enable", value = 0 },
	{ option = "Fog", name = "fog_enable_water_fog", value = 0 },
	{ option = "Blood", name = "violence_hblood", value = 0 },
	{ option = "Bloom", name = "mat_disable_bloom", value = 1 },
	{ option = "Decals", name = "r_drawdecals", value = 0 },
	{ option = "Shadows", name = "r_shadows", value = 0 },
	{ option = "Shadows", name = "cl_csm_shadows", value = 0 },
	{ option = "Shadows", name = "cl_csm_viewmodel_shadows", value = 0 },
	{ option = "Shadows", name = "cl_foot_contact_shadows", value = 0 },
	{ option = "Sprites", name = "r_drawsprites", value = 0 },
	{ option = "Particles", name = "r_drawparticles", value = 0 },
	{ option = "Ropes", name = "r_drawropes", value = 0 },
	{ option = "Dynamic Lights", name = "mat_disable_fancy_blending", value = 1 },
	{ option = "Map Details", name = "func_break_max_pieces", value = 0 },
	{ option = "Map Details", name = "props_break_max_pieces", value = 0 },
	{ option = "Weapon Effects", name = "muzzleflash_light", value = 0 },
	{ option = "Weapon Effects", name = "r_drawtracers_firstperson", value = 0 }
}

for i = 1, #fps_convars do
	local setting = fps_convars[i]
	local ok, reference = pcall(function()
		return cvar[setting.name]
	end)

	setting.reference = ok and reference or nil
end

local function restore_fps_optimization()
	for i = 1, #fps_convars do
		local setting = fps_convars[i]

		if setting.reference ~= nil and setting.original ~= nil then
			setting.reference:set_int(setting.original)
			setting.original = nil
		end
	end
end

local function update_fps_optimization()
	local active = ui.get(misc_ui.fps_optimize)

	for i = 1, #fps_convars do
		local setting = fps_convars[i]
		local enabled = active and selection_contains(misc_ui.fps_options, setting.option)

		if setting.reference ~= nil and enabled then
			if setting.original == nil then
				setting.original = setting.reference:get_int()
			end

			setting.reference:set_int(setting.value)
		elseif setting.reference ~= nil and setting.original ~= nil then
			setting.reference:set_int(setting.original)
			setting.original = nil
		end
	end
end

local function load_console_materials()
	if materialsystem == nil or type(materialsystem.find_material) ~= "function" then
		return
	end

	local paths = {
		"vgui_white",
		"vgui/hud/800corner1",
		"vgui/hud/800corner2",
		"vgui/hud/800corner3",
		"vgui/hud/800corner4"
	}
	local lookup = {}

	for i = 1, #paths do
		local ok, material = pcall(materialsystem.find_material, paths[i], true)

		if ok and material ~= nil and not lookup[material] then
			lookup[material] = true
			visuals_runtime.console_materials[#visuals_runtime.console_materials + 1] = material
		end
	end
end

local function restore_console_color()
	if not visuals_runtime.console_color_owned then
		return
	end

	for i = 1, #visuals_runtime.console_materials do
		local material = visuals_runtime.console_materials[i]
		local restored = pcall(function()
			material:reload()
		end)

		if not restored then
			pcall(function()
				material:color_modulate(255, 255, 255)
				material:alpha_modulate(255)
			end)
		end
	end

	visuals_runtime.console_color_owned = false
end

local function update_console_color()
	if not ui.get(visuals_ui.console_color) then
		restore_console_color()
		return
	end

	local r, g, b, a = color_value(visuals_ui.console_tint)

	for i = 1, #visuals_runtime.console_materials do
		pcall(function()
			visuals_runtime.console_materials[i]:color_modulate(r, g, b)
			visuals_runtime.console_materials[i]:alpha_modulate(a)
		end)
	end

	visuals_runtime.console_color_owned = true
end

load_console_materials()

-- Scoreboard Equipment keeps the standalone script's Panorama approach: the
-- icons are real scoreboard children and therefore follow every scoreboard
-- layout/update instead of being painted at a guessed screen position.
local scoreboard_runtime = {
	bridge = nil,
	active = false,
	players = {},
	signatures = {}
}

local scoreboard_js = [[
	let panels = {};
	let data = {};
	let callbacks = {};

	function scoreboardRoot() {
		let context = $.GetContextPanel();
		let container = context.FindChildTraverse("ScoreboardContainer") || context.FindChildTraverse("id-eom-scoreboard-container");
		return container && container.FindChildTraverse("Scoreboard");
	}

	function destroyPanels() {
		for (let xuid in panels) {
			let panel = panels[xuid];
			if (panel && panel.IsValid()) panel.DeleteAsync(0.0);
			delete panels[xuid];
		}
	}

	function getPanel(entindex) {
		let xuid = GameStateAPI.GetPlayerXuidStringFromEntIndex(entindex);
		if (panels[xuid] && panels[xuid].IsValid()) return panels[xuid];
		let root = scoreboardRoot();
		if (!root) return null;
		let rows = root.FindChildrenWithClassTraverse("sb-row");
		for (let i = 0; i < rows.length; i++) {
			let row = rows[i];
			if (row.m_xuid != xuid) continue;
			let name = null;
			row.Children().forEach(function(frame) {
				if (frame.GetAttributeString("data-stat", "") == "name") name = frame.GetChild(0);
			});
			if (!name) return null;
			let parent = name.GetParent();
			let panel = $.CreatePanel("Panel", parent, "tamayura-equipment-" + xuid, {
				style: "height:100%; width:fit-children; flow-children:left; vertical-align:center; overflow:noclip; margin-left:3px;"
			});
			parent.MoveChildBefore(panel, parent.GetChild(1));
			panels[xuid] = panel;
			return panel;
		}
		return null;
	}

	function apply(entindex) {
		let entry = data[entindex];
		let panel = getPanel(entindex);
		if (!panel) return;
		panel.RemoveAndDeleteChildren();
		if (!entry || !entry.weapons) return;
		for (let i = 0; i < entry.weapons.length; i++) {
			let weapon = entry.weapons[i];
			let image = $.CreatePanel("Image", panel, "tamayura-equipment-slot-" + i, {
				textureheight: weapon == "helmet" ? "17" : "16",
				style: "height:18px; max-width:42px; margin:0px -2px; padding:2px 3px; opacity:" + (weapon == entry.selected ? "0.92" : "0.38") + ";"
			});
			image.SetImage("file://{images}/icons/equipment/" + weapon + ".svg");
		}
	}

	function applyAll() {
		for (let index in data) apply(parseInt(index));
	}

	function create() {
		callbacks.open = $.RegisterForUnhandledEvent("OnOpenScoreboard", applyAll);
		callbacks.update = $.RegisterForUnhandledEvent("Scoreboard_UpdateEverything", applyAll);
		callbacks.job = $.RegisterForUnhandledEvent("Scoreboard_UpdateJob", applyAll);
	}

	function update(entindex, weapons, selected) {
		data[entindex] = weapons ? { weapons: weapons, selected: selected } : null;
		apply(entindex);
	}

	function clear() { data = {}; destroyPanels(); }
	function destroy() {
		clear();
		for (let key in callbacks) $.UnregisterForUnhandledEvent(callbacks[key]);
		callbacks = {};
	}

	return { create:create, update:update, clear:clear, destroy:destroy };
]]

local function ensure_scoreboard_bridge()
	if scoreboard_runtime.bridge ~= nil then
		return true
	end

	local ok, bridge = pcall(function()
		return panorama.loadstring(scoreboard_js, "CSGOHud")()
	end)

	if ok and bridge ~= nil then
		scoreboard_runtime.bridge = bridge
		return true
	end

	return false
end

local function scoreboard_weapon_name(weapon)
	if weapon == nil then
		return nil
	end

	local name = weapon.console_name or ""
	local enabled

	if weapon.type == "rifle" or weapon.type == "machinegun" or weapon.type == "sniperrifle"
		or weapon.type == "smg" or weapon.type == "shotgun" then
		enabled = list_has(visuals_ui.scoreboard_filter, "Primary")
	elseif weapon.type == "pistol" then
		enabled = list_has(visuals_ui.scoreboard_filter, "Secondary")
	elseif name == "weapon_taser" then
		enabled = list_has(visuals_ui.scoreboard_filter, "Taser")
	elseif weapon.type == "c4" then
		enabled = list_has(visuals_ui.scoreboard_filter, "Bomb")
	elseif name == "item_cutters" or name == "item_defuser" then
		enabled = list_has(visuals_ui.scoreboard_filter, "Defuse Kit")
	elseif weapon.type == "knife" or weapon.type == "fists" or weapon.type == "melee" then
		enabled = list_has(visuals_ui.scoreboard_filter, "Knife")
	elseif weapon.type == "grenade" or weapon.type == "breachcharge" then
		enabled = list_has(visuals_ui.scoreboard_filter, "Grenades")
	end

	return enabled and name:gsub("^item_", ""):gsub("^weapon_", "") or nil
end

local function restore_scoreboard_equipment()
	if scoreboard_runtime.bridge ~= nil and scoreboard_runtime.active then
		pcall(scoreboard_runtime.bridge.destroy)
	end

	scoreboard_runtime.active = false
	scoreboard_runtime.players = {}
	scoreboard_runtime.signatures = {}
end

local function update_scoreboard_equipment()
	if not ui.get(visuals_ui.scoreboard_equipment) then
		restore_scoreboard_equipment()
		return
	end

	if not ensure_scoreboard_bridge() then
		return
	end

	if not scoreboard_runtime.active then
		pcall(scoreboard_runtime.bridge.create)
		scoreboard_runtime.active = true
	end

	for player = 1, globals.maxplayers() do
		if entity.get_classname(player) == "CCSPlayer" then
			local weapons, selected

			if entity.is_alive(player) and not entity.is_dormant(player) then
				weapons = {}
				local active_weapon = entity.get_player_weapon(player)

				for slot = 0, 63 do
					local weapon_entity = entity.get_prop(player, "m_hMyWeapons", slot)

					if weapon_entity ~= nil then
						local definition = entity.get_prop(weapon_entity, "m_iItemDefinitionIndex")
						local name = scoreboard_weapon_name(csgo_weapons[definition])

						if name ~= nil then
							weapons[#weapons + 1] = name

							if weapon_entity == active_weapon then
								selected = name
							end
						end
					end
				end

				if list_has(visuals_ui.scoreboard_filter, "Defuse Kit") and entity.get_prop(player, "m_bHasDefuser") == 1 then
					weapons[#weapons + 1] = "defuser"
				end

				if list_has(visuals_ui.scoreboard_filter, "Armor") then
					local armor = entity.get_prop(player, "m_ArmorValue") or 0

					if armor > 0 then
						weapons[#weapons + 1] = entity.get_prop(player, "m_bHasHelmet") == 1 and "helmet" or "kevlar"
					end
				end

				scoreboard_runtime.players[player] = { weapons, selected }
			elseif entity.is_dormant(player) and scoreboard_runtime.players[player] ~= nil then
				weapons = scoreboard_runtime.players[player][1]
				selected = scoreboard_runtime.players[player][2]
			else
				scoreboard_runtime.players[player] = nil
			end

			local signature = weapons ~= nil and table.concat(weapons, "|") .. ":" .. (selected or "") or "dead"

			if scoreboard_runtime.signatures[player] ~= signature then
				scoreboard_runtime.signatures[player] = signature
				pcall(scoreboard_runtime.bridge.update, player, weapons, selected)
			end
		end
	end
end

local function restore_visuals()
	restore_aspect_ratio()
	restore_viewmodel()
	restore_scope_overlay()
	restore_fps_optimization()
	restore_console_color()
	restore_scoreboard_equipment()
end

local function draw_tamayura_watermark()
	local width, height = client.screen_size()

	if width == nil or height == nil or width <= 0 or height <= 0 then
		return
	end

	local white_text = "T A M A "
	local blue_text = "Y U R A "
	local beta_text = "[BETA]"
	local white_width = renderer.measure_text("b", white_text) or 0
	local blue_width = renderer.measure_text("b", blue_text) or 0
	local beta_width, text_height = renderer.measure_text("b", beta_text)
	beta_width = beta_width or 0
	text_height = text_height or 12

	local x = math.floor((width - white_width - blue_width - beta_width) * 0.5)
	local y = math.floor(height - text_height - 12)

	renderer.text(x, y, 255, 255, 255, 255, "b", 0, white_text)
	x = x + white_width
	renderer.text(x, y, 80, 145, 255, 255, "b", 0, blue_text)
	x = x + blue_width
	renderer.text(x, y, 235, 60, 60, 220, "b", 0, beta_text)
end

client.set_event_callback("paint", function()
	update_aspect_ratio()
	update_viewmodel()
	update_scope_overlay()
	update_fps_optimization()
	update_console_color()
	update_scoreboard_equipment()
	draw_screen_indicators()
	draw_hitmarkers()
	draw_keybinds_list()
	draw_slowdown_indicator()
	draw_logger_feed()
end)

client.set_event_callback("weapon_fire", function(event)
	ragebot_ui.queue_auto_switch(client.userid_to_entindex(event.userid), "Enemy Shot")
end)

client.set_event_callback("item_equip", function(event)
	ragebot_ui.queue_auto_switch(client.userid_to_entindex(event.userid), "Enemy Switch")
end)

local function apply_initial_context()
	dispatch_context({
		yaw_base = "Local view",
		yaw_offset = 0,
		yaw_jitter = "Off",
		yaw_jitter_value = 0,
		body_yaw = "Off",
		body_yaw_value = 0,
		freestanding = false
	})
end

apply_initial_context()
load_state_into_menu(loaded_state)
refresh_page_visibility()

client.set_event_callback("setup_command", run_builder)
client.set_event_callback("setup_command", run_misc_command)
client.set_event_callback("setup_command", ragebot_ui.run)
client.set_event_callback("setup_command", block_gameplay_while_dragging)
client.set_event_callback("pre_render", run_animation_breaker)

client.set_event_callback("level_init", function()
	restore_misc_features()
	fake_lag_ui.backstab_target = nil
	ragebot_ui.auto_switch_pending = nil
	scoreboard_runtime.players = {}
	scoreboard_runtime.signatures = {}

	if scoreboard_runtime.bridge ~= nil and scoreboard_runtime.active then
		pcall(scoreboard_runtime.bridge.clear)
	end
end)

-- Native dependent controls can make themselves visible again when their
-- parent value changes. Keep them hidden while Tamayura owns the menu.
client.set_event_callback("paint_ui", function()
	draw_tamayura_watermark()
	set_standard_settings_visible(false)
	remove_native_scope_overlay()
	sync_native_other_from_gamesense()
	local builder_open = ui.get(settings_page) == "Builder"
	local main_open = ui.get(settings_page) == "Main"
	set_fake_lag_settings_visible(builder_open)
	ui.set_visible(settings_spacing, builder_open)
	ui.set_visible(fake_lag_ui.welcome_title, main_open)
	ui.set_visible(fake_lag_ui.welcome_creator, main_open)
	ui.set_visible(fake_lag_ui.welcome_update, main_open)
	ui.set_visible(fake_lag_ui.builder_space, builder_open)
	ui.set_visible(fake_lag_ui.safe_head, builder_open)
	ui.set_visible(fake_lag_ui.safe_head_conditions, builder_open and ui.get(fake_lag_ui.safe_head))
	ui.set_visible(
		fake_lag_ui.safe_head_height,
		builder_open and ui.get(fake_lag_ui.safe_head)
			and multiselect_has(fake_lag_ui.safe_head_conditions, "Height Advantage")
	)
	ui.set_visible(fake_lag_ui.avoid_backstab, builder_open)

	for i = 1, #config_ui.controls do
		ui.set_visible(config_ui.controls[i], main_open)
	end

	refresh_hotkeys_visibility()
	refresh_ragebot_visibility()
	refresh_visuals_visibility()
	refresh_misc_visibility()
end)

client.set_event_callback("post_config_load", function()
	load_saved_states()
	loaded_state = ui.get(builder_ui.state)
	load_state_into_menu(loaded_state)
	clear_context_cache()
	apply_initial_context()
	refresh_page_visibility()
end)

client.set_event_callback("shutdown", restore_context)
client.set_event_callback("shutdown", restore_visuals)
client.set_event_callback("shutdown", restore_misc_features)
client.set_event_callback("shutdown", function()
	double_tap_override:override()
end)
