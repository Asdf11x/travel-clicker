extends Control

const GOAL_KM := 1_000_000.0
const BASE_KM_PER_CLICK := 1.0
const BASE_MONEY_PER_CLICK := 1.0

const PARALLAX_BASE_SPEED := 0.1
const PARALLAX_AUTO_BONUS := 0.01
const PARALLAX_PASSIVE_FACTOR := 0.1
const PARALLAX_CLICK_BOOST_FACTOR := 0.1
const PARALLAX_CLICK_BOOST_DURATION := 1.0
const PARALLAX_MAX_SPEED_DEFAULT := 2.5
const DEBUG_SCROLL_MULTIPLIER_STEP := 0.25
const DEBUG_SCROLL_MULTIPLIER_MIN := 0.1
const CLICK_VELOCITY_WINDOW := 2.0
const CLICK_CPS_WINDOW := 3.0
const CLICK_CPM_WINDOW := 60.0
const CPS_BAR_MAX := 7.0
const CPS_BONUS_THRESHOLD := 4.0
const CPM_BAR_MAX := 100.0
const CPM_BONUS_THRESHOLD := 100.0
const CPM_KM_BONUS_MULT := 1.10
const SPEED_HUD_REFRESH_INTERVAL := 1.0
const DEBUG_SKIP_KM := 100_000.0
const BIOME_CITY_AT_RATIO := 1.0 / 3.0
const BIOME_OCEAN_AT_RATIO := 2.0 / 3.0

var _debug_overlay_enabled := false

@onready var _journey_bar: InkProgressBar = %JourneyBar
@onready var _distance_label: Label = %DistanceLabel
@onready var _money_label: Label = %MoneyLabel
@onready var _km_per_click_label: Label = %KmPerClickLabel
@onready var _speed_label: Label = %SpeedLabel
@onready var _map_camper: TextureRect = %MapCamper
@onready var _click_area: PanelContainer = %ClickArea
@onready var _coin_fx_layer: Control = %CoinFxLayer
@onready var _upgrade_sidebar: PanelContainer = %UpgradeSidebar
@onready var _shop_list: VBoxContainer = %ShopList
@onready var _owned_list: VBoxContainer = %OwnedList
@onready var _owned_section: Label = %OwnedSection
@onready var _upgrade_wallet_label: Label = %UpgradeWalletLabel
@onready var _shop_empty_label: Label = %ShopEmptyLabel
@onready var _map_track: MapTrack = %MapTrack
@onready var _parallax: ParallaxForest = %ParallaxForest
@onready var _driving_window: DrivingWindow = %DrivingWindow
@onready var _debug_overlay: PanelContainer = %DebugOverlay
@onready var _debug_label: Label = %DebugLabel
@onready var _cps_bar: InkProgressBar = %CpsBar
@onready var _cpm_bar: InkProgressBar = %CpmBar
@onready var _cps_value_label: Label = %CpsValueLabel
@onready var _cpm_value_label: Label = %CpmValueLabel

var _distance_km := 0.0
var _money := 0.0
var _upgrade_levels: Dictionary = {}
var _auto_click_accum := 0.0
var _scroll_boosts: Array[Dictionary] = []
var _coin_depth_index := 0
var _coins_at_level := 0
var _coins_until_jump := 3
var _manual_click_samples: Array[Dictionary] = []
var _click_event_times: Array[float] = []
var _speed_hud_timer := 0.0
var _parallax_biome: ParallaxForest.Biome = ParallaxForest.Biome.FOREST
var _parallax_max_speed := PARALLAX_MAX_SPEED_DEFAULT
var _debug_scroll_multiplier := 1.0
var _debug_speed_feedback_timer := 0.0
var _panel_style: StyleBoxFlat
var _upgrade_card_style: StyleBoxFlat


func _ready() -> void:
	_panel_style = _upgrade_sidebar.get_theme_stylebox("panel") as StyleBoxFlat
	_upgrade_card_style = theme.get_stylebox("panel", "PanelContainer") as StyleBoxFlat
	_journey_bar.max_value = GOAL_KM
	_journey_bar.visible = false
	_click_area.gui_input.connect(_on_click_area_gui_input)
	_map_track.resized.connect(_update_map_camper)
	_map_camper.resized.connect(_sync_map_camper_to_track)
	_sync_map_camper_to_track()
	_debug_overlay_enabled = ProjectSettings.get_setting("game/debug_overlay", false)
	_debug_overlay.visible = _debug_overlay_enabled
	_reset_trip()
	await get_tree().process_frame
	_update_map_camper()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return

	match key.keycode:
		KEY_W:
			_add_distance(DEBUG_SKIP_KM)
			get_viewport().set_input_as_handled()
		KEY_S:
			_add_distance(-DEBUG_SKIP_KM)
			get_viewport().set_input_as_handled()
		KEY_E:
			_adjust_debug_scroll_multiplier(DEBUG_SCROLL_MULTIPLIER_STEP)
			get_viewport().set_input_as_handled()
		KEY_D:
			_adjust_debug_scroll_multiplier(-DEBUG_SCROLL_MULTIPLIER_STEP)
			get_viewport().set_input_as_handled()


func _adjust_debug_scroll_multiplier(delta: float) -> void:
	_debug_scroll_multiplier = maxf(DEBUG_SCROLL_MULTIPLIER_MIN, _debug_scroll_multiplier + delta)
	_debug_speed_feedback_timer = 2.0
	var breakdown := _parallax_speed_breakdown()
	print(
		"Scroll x%s · speed %s / cap %s%s"
		% [
			_format_number(_debug_scroll_multiplier),
			_format_number(breakdown["speed"]),
			_format_number(_parallax_max_speed),
			" (CAPPED)" if breakdown["capped"] else "",
		]
	)
	_update_speed_label(breakdown)
	if _debug_overlay_enabled:
		_update_debug_overlay(breakdown)


func _process(delta: float) -> void:
	_tick_parallax(delta)
	_tick_velocity_hud(delta)
	_update_click_rate_hud()

	if _distance_km >= GOAL_KM:
		return

	var km_sec := _km_per_sec()
	if km_sec > 0.0:
		_add_distance(km_sec * delta)

	_auto_click_accum += _auto_clicks_per_sec() * delta
	while _auto_click_accum >= 1.0:
		_auto_click_accum -= 1.0
		_apply_auto_click()


func _tick_parallax(delta: float) -> void:
	_decay_scroll_boosts(delta)
	var breakdown := _parallax_speed_breakdown()
	_parallax.advance_scroll(float(breakdown["speed"]) * delta)
	_driving_window.apply_drive_motion(float(breakdown["speed"]), delta)
	if _debug_overlay_enabled:
		_update_debug_overlay(breakdown)


func _parallax_speed_breakdown() -> Dictionary:
	var base := PARALLAX_BASE_SPEED
	var auto := _auto_clicks_per_sec() * PARALLAX_AUTO_BONUS
	var passive := _km_per_sec() * PARALLAX_PASSIVE_FACTOR
	var boosts := _scroll_boost_total()
	var raw := (base + auto + passive + boosts) * _debug_scroll_multiplier
	var speed := minf(raw, _parallax_max_speed)
	return {
		"base": base,
		"auto": auto,
		"passive": passive,
		"boosts": boosts,
		"raw": raw,
		"speed": speed,
		"capped": raw > speed,
		"boost_count": _scroll_boosts.size(),
		"multiplier": _debug_scroll_multiplier,
	}


func _parallax_scroll_speed() -> float:
	return float(_parallax_speed_breakdown()["speed"])


func _update_debug_overlay(breakdown: Dictionary) -> void:
	var capped_line := " (CAPPED)" if breakdown["capped"] else ""
	_debug_label.text = (
		"Scroll speed: %s / %s%s (x%s)\n"
		% [
			_format_number(breakdown["speed"]),
			_format_number(_parallax_max_speed),
			capped_line,
			_format_number(breakdown["multiplier"]),
		]
		+ "  base %s · auto %s · passive %s · boosts %s\n"
		% [
			_format_number(breakdown["base"]),
			_format_number(breakdown["auto"]),
			_format_number(breakdown["passive"]),
			_format_number(breakdown["boosts"]),
		]
		+ "  active click boosts: %d · raw %s"
		% [int(breakdown["boost_count"]), _format_number(breakdown["raw"])]
	)


func _scroll_boost_total() -> float:
	var total := 0.0
	for boost: Dictionary in _scroll_boosts:
		total += float(boost["amount"])
	return total


func _add_scroll_boost(km_amount: float) -> void:
	if km_amount <= 0.0:
		return
	_scroll_boosts.append({
		"amount": km_amount * PARALLAX_CLICK_BOOST_FACTOR,
		"time_left": PARALLAX_CLICK_BOOST_DURATION,
	})


func _decay_scroll_boosts(delta: float) -> void:
	var index := 0
	while index < _scroll_boosts.size():
		var boost: Dictionary = _scroll_boosts[index]
		boost["time_left"] = float(boost["time_left"]) - delta
		if float(boost["time_left"]) <= 0.0:
			_scroll_boosts.remove_at(index)
		else:
			index += 1


func _on_click_area_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var click := event as InputEventMouseButton
		if click.button_index == MOUSE_BUTTON_LEFT and click.pressed:
			_register_click(_coin_fx_layer.get_local_mouse_position())


func _register_click(local_pos: Vector2) -> void:
	if _distance_km >= GOAL_KM:
		return

	var km := _km_per_click() * _manual_km_bonus_multiplier()
	_money += _money_per_click()
	_add_distance(km)
	_add_scroll_boost(km)
	_record_manual_click(km)
	_spawn_coin_pop(local_pos)
	_update_upgrade_ui()


func _apply_auto_click() -> void:
	if _distance_km >= GOAL_KM:
		return

	_money += _money_per_click()
	_add_distance(_km_per_click())
	var area_size := _coin_fx_layer.size
	var local_pos := Vector2(randf_range(0.2, 0.8), randf_range(0.3, 0.8)) * area_size
	_spawn_coin_pop(local_pos)
	_update_upgrade_ui()


func _click_worth() -> float:
	return maxf(_km_per_click(), _money_per_click())


func _spawn_coin_pop(local_pos: Vector2) -> void:
	var layer := _parallax.get_coin_layer(_coin_depth_index)
	var layer_pos := layer.get_global_transform().affine_inverse() * _coin_fx_layer.get_global_transform() * local_pos
	var depth_count := _parallax.coin_depth_count()
	var z_offset := _parallax.get_coin_z_offset(_coin_depth_index)
	var cps_bonus := _cps_rate() >= CPS_BONUS_THRESHOLD
	var cpm_bonus := _cpm_rate() >= CPM_BONUS_THRESHOLD
	ClickCoinPop.spawn(
		layer,
		_click_worth(),
		layer_pos,
		_coin_depth_index,
		depth_count,
		z_offset,
		cps_bonus,
		cpm_bonus,
	)
	_coins_at_level += 1
	if _coins_at_level < _coins_until_jump:
		return
	_coins_at_level = 0
	_coins_until_jump = randi_range(1, 5)
	_coin_depth_index = _parallax.step_coin_depth(_coin_depth_index)


func _reset_coin_z_state() -> void:
	_coin_depth_index = _parallax.default_coin_depth()
	_coins_at_level = 0
	_coins_until_jump = randi_range(1, 5)


func _add_distance(km: float) -> void:
	_distance_km = clampf(_distance_km + km, 0.0, GOAL_KM)
	_update_parallax_biome()
	_update_trip_ui()


func _parallax_biome_for_distance(km: float) -> ParallaxForest.Biome:
	var ratio := 0.0 if GOAL_KM <= 0.0 else km / GOAL_KM
	if ratio >= BIOME_OCEAN_AT_RATIO:
		return ParallaxForest.Biome.OCEAN
	if ratio >= BIOME_CITY_AT_RATIO:
		return ParallaxForest.Biome.CITY
	return ParallaxForest.Biome.FOREST


func _update_parallax_biome() -> void:
	var biome := _parallax_biome_for_distance(_distance_km)
	if biome == _parallax_biome:
		return
	_parallax_biome = biome
	_parallax.set_biome(biome)
	_reset_coin_z_state()


func _upgrade_level(upgrade_id: String) -> int:
	return int(_upgrade_levels.get(upgrade_id, 0))


func _set_upgrade_level(upgrade_id: String, level: int) -> void:
	_upgrade_levels[upgrade_id] = level


func _on_buy_upgrade(upgrade_id: String) -> void:
	var def := UpgradeCatalog.get_def(upgrade_id)
	if def.is_empty():
		return

	var level := _upgrade_level(upgrade_id)
	if not UpgradeCatalog.can_buy_more(def, level):
		return

	var cost: float = UpgradeCatalog.purchase_cost(def, level)
	if _money < cost:
		return

	_money -= cost
	_set_upgrade_level(upgrade_id, level + 1)
	_update_trip_ui()
	_update_upgrade_ui()


func _km_per_click() -> float:
	var total := BASE_KM_PER_CLICK
	for def in UpgradeCatalog.DEFINITIONS:
		var level := _upgrade_level(def["id"])
		total += float(def.get("km_click", 0.0)) * float(level)
	return total


func _money_per_click() -> float:
	var total := BASE_MONEY_PER_CLICK
	for def in UpgradeCatalog.DEFINITIONS:
		var level := _upgrade_level(def["id"])
		total += float(def.get("money_click", 0.0)) * float(level)
	return total


func _km_per_sec() -> float:
	var total := 0.0
	for def in UpgradeCatalog.DEFINITIONS:
		var level := _upgrade_level(def["id"])
		total += float(def.get("km_sec", 0.0)) * float(level)
	return total


func _record_manual_click(km: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	_manual_click_samples.append({
		"km": km,
		"time": now,
	})
	_click_event_times.append(now)


func _prune_click_event_times(max_window: float) -> void:
	var cutoff := Time.get_ticks_msec() / 1000.0 - max_window
	var index := 0
	while index < _click_event_times.size():
		if _click_event_times[index] < cutoff:
			_click_event_times.remove_at(index)
		else:
			index += 1


func _clicks_in_window(window_sec: float) -> int:
	_prune_click_event_times(window_sec)
	var cutoff := Time.get_ticks_msec() / 1000.0 - window_sec
	var count := 0
	for t: float in _click_event_times:
		if t >= cutoff:
			count += 1
	return count


func _cps_rate() -> float:
	return float(_clicks_in_window(CLICK_CPS_WINDOW)) / CLICK_CPS_WINDOW


func _cpm_rate() -> float:
	return float(_clicks_in_window(CLICK_CPM_WINDOW))


func _manual_km_bonus_multiplier() -> float:
	if _cpm_rate() >= CPM_BONUS_THRESHOLD:
		return CPM_KM_BONUS_MULT
	return 1.0


func _update_click_rate_hud() -> void:
	var cps := _cps_rate()
	var cpm := _cpm_rate()
	_cps_bar.value = clampf(cps, 0.0, CPS_BAR_MAX)
	_cpm_bar.value = clampf(cpm, 0.0, CPM_BAR_MAX)
	_cps_value_label.text = "%.1f / %d" % [cps, int(CPS_BAR_MAX)]
	var cps_bonus := cps >= CPS_BONUS_THRESHOLD
	var cpm_bonus := cpm >= CPM_BONUS_THRESHOLD
	_cps_value_label.add_theme_color_override(
		"font_color",
		Color(1.0, 0.92, 0.45) if cps_bonus else Color(0.75, 0.9, 0.95)
	)
	if cps_bonus:
		_cps_value_label.text += "  sprinkle!"
	_cpm_value_label.text = "%d / %d" % [int(roundf(cpm)), int(CPM_BAR_MAX)]
	_cpm_value_label.add_theme_color_override(
		"font_color",
		Color(1.0, 0.82, 0.55) if cpm_bonus else Color(0.75, 0.9, 0.95)
	)
	if cpm_bonus:
		_cpm_value_label.text += " (+10% km)"


func _prune_manual_click_samples() -> void:
	var cutoff := Time.get_ticks_msec() / 1000.0 - CLICK_VELOCITY_WINDOW
	var index := 0
	while index < _manual_click_samples.size():
		if float(_manual_click_samples[index]["time"]) < cutoff:
			_manual_click_samples.remove_at(index)
		else:
			index += 1


func _manual_click_km_per_sec() -> float:
	var total_km := 0.0
	for sample: Dictionary in _manual_click_samples:
		total_km += float(sample["km"])
	return total_km / CLICK_VELOCITY_WINDOW


func _travel_km_per_sec() -> float:
	return _km_per_sec() + _auto_clicks_per_sec() * _km_per_click() + _manual_click_km_per_sec()


func _travel_km_per_hour() -> float:
	return _travel_km_per_sec() * 3600.0


func _tick_velocity_hud(delta: float) -> void:
	_prune_manual_click_samples()
	if _debug_speed_feedback_timer > 0.0:
		_debug_speed_feedback_timer = maxf(0.0, _debug_speed_feedback_timer - delta)
	_speed_hud_timer += delta
	if _speed_hud_timer < SPEED_HUD_REFRESH_INTERVAL:
		return
	_speed_hud_timer = 0.0
	_update_speed_label()


func _auto_clicks_per_sec() -> float:
	var total := 0.0
	for def in UpgradeCatalog.DEFINITIONS:
		var level := _upgrade_level(def["id"])
		total += float(def.get("auto_clicks_sec", 0.0)) * float(level)
	return total


func _reset_trip() -> void:
	_distance_km = 0.0
	_money = 0.0
	_upgrade_levels.clear()
	_auto_click_accum = 0.0
	_scroll_boosts.clear()
	_manual_click_samples.clear()
	_click_event_times.clear()
	_speed_hud_timer = 0.0
	_parallax_biome = ParallaxForest.Biome.FOREST
	_parallax_max_speed = PARALLAX_MAX_SPEED_DEFAULT
	_debug_scroll_multiplier = 1.0
	_parallax.set_biome(_parallax_biome)
	_parallax.reset_scroll()
	_reset_coin_z_state()
	_update_trip_ui()
	_update_upgrade_ui()
	_update_speed_label()
	_update_click_rate_hud()


func _update_trip_ui() -> void:
	_journey_bar.value = _distance_km
	_update_hud()
	_update_map_camper()


func _update_hud() -> void:
	_money_label.text = "€ %s" % _format_number(_money)
	_km_per_click_label.text = "%s km / click" % _format_number(_km_per_click())
	var progress_pct := 0.0 if GOAL_KM <= 0.0 else (_distance_km / GOAL_KM) * 100.0
	_distance_label.text = "%s / %s km  ·  %.2f%%" % [
		_format_number(_distance_km),
		_format_number(GOAL_KM),
		progress_pct,
	]
	_upgrade_wallet_label.text = "Wallet: € %s" % _format_number(_money)


func _update_speed_label(breakdown: Dictionary = {}) -> void:
	if _debug_speed_feedback_timer > 0.0:
		if breakdown.is_empty():
			breakdown = _parallax_speed_breakdown()
		_speed_label.text = "DEBUG x%s · %s km/h" % [
			_format_number(_debug_scroll_multiplier),
			_format_speed_kmh(_travel_km_per_hour()),
		]
		return
	_speed_label.text = "%s km/h" % _format_speed_kmh(_travel_km_per_hour())


func _format_speed_kmh(value: float) -> String:
	var rounded := int(roundf(value / 100.0) * 100.0)
	return _format_int(rounded)


func _update_upgrade_ui() -> void:
	_clear_children(_shop_list)
	_clear_children(_owned_list)

	var owned_count := 0
	for def in UpgradeCatalog.sorted_definitions_owned(_upgrade_levels):
		var level := _upgrade_level(def["id"])
		owned_count += 1
		_owned_list.add_child(_make_owned_row(def, level))

	_owned_section.visible = owned_count > 0

	var shop_count := 0
	for def in UpgradeCatalog.sorted_definitions_for_shop(_upgrade_levels):
		var level := _upgrade_level(def["id"])
		shop_count += 1
		_shop_list.add_child(_make_shop_card(def, level))

	_shop_empty_label.visible = shop_count == 0

	_update_hud()


func _make_shop_card(def: Dictionary, level: int) -> PanelContainer:
	var card := PanelContainer.new()
	if _upgrade_card_style:
		card.add_theme_stylebox_override("panel", _upgrade_card_style.duplicate())

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	card.add_child(vbox)

	var title := _make_label(def["name"], 17, Color(0.94, 0.92, 0.86))
	vbox.add_child(title)

	var desc := _make_label(def["desc"], 13, Color(0.58, 0.66, 0.76))
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(desc)

	var button := Button.new()
	var cost: float = UpgradeCatalog.purchase_cost(def, level)
	var upgrade_id: String = def["id"]
	var can_afford := _money >= cost
	if bool(def.get("roman", false)):
		button.text = "Buy %s %s — €%s" % [
			def["name"],
			UpgradeCatalog.to_roman(level + 1),
			_format_number(cost),
		]
	else:
		button.text = "Buy — €%s" % _format_number(cost)
	button.disabled = not can_afford
	button.tooltip_text = "Need €%s more" % _format_number(maxf(0.0, cost - _money)) if not can_afford else def["desc"]
	button.pressed.connect(_on_buy_upgrade.bind(upgrade_id))
	vbox.add_child(button)

	return card


func _make_owned_row(def: Dictionary, level: int) -> PanelContainer:
	var row_panel := PanelContainer.new()
	if _upgrade_card_style:
		var owned_style := _upgrade_card_style.duplicate() as StyleBoxFlat
		owned_style.bg_color = Color(0.07, 0.11, 0.1, 0.88)
		row_panel.add_theme_stylebox_override("panel", owned_style)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row_panel.add_child(row)

	var name_label := _make_label(UpgradeCatalog.owned_label(def, level), 14, Color(0.88, 0.93, 0.98))
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)

	var effect := _effect_summary(def, level)
	var effect_label := _make_label(effect, 12, Color(0.58, 0.78, 0.62))
	effect_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(effect_label)

	return row_panel


func _effect_summary(def: Dictionary, level: int) -> String:
	var parts: PackedStringArray = []
	var km_click: float = float(def.get("km_click", 0.0)) * float(level)
	var money_click: float = float(def.get("money_click", 0.0)) * float(level)
	var km_sec: float = float(def.get("km_sec", 0.0)) * float(level)
	var auto_sec: float = float(def.get("auto_clicks_sec", 0.0)) * float(level)
	if km_click > 0.0:
		parts.append("+%s km" % _format_number(km_click))
	if money_click > 0.0:
		parts.append("+%s €" % _format_number(money_click))
	if km_sec > 0.0:
		parts.append("%s km/s" % _format_number(km_sec))
	if auto_sec > 0.0:
		parts.append("%s auto/s" % _format_number(auto_sec))
	return ", ".join(parts)


func _make_label(text: String, font_size: int, color: Color = Color.WHITE) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if theme != null and theme.default_font != null:
		label.add_theme_font_override("font", theme.default_font)
	return label


func _clear_children(node: Node) -> void:
	for child in node.get_children():
		node.remove_child(child)
		child.queue_free()


func _sync_map_camper_to_track() -> void:
	var camper_size := _map_camper.size
	if camper_size == Vector2.ZERO:
		camper_size = _map_camper.custom_minimum_size
	_map_track.set_camper_size(camper_size)
	_update_map_camper()


func _update_map_camper() -> void:
	if _map_track.size.x <= 0.0:
		return

	var ratio := 0.0 if GOAL_KM <= 0.0 else clampf(_distance_km / GOAL_KM, 0.0, 1.0)
	var camper_size: Vector2 = _map_camper.size
	if camper_size == Vector2.ZERO:
		camper_size = _map_camper.custom_minimum_size
	var track_pos: Vector2 = _map_track.get_camper_position(ratio, camper_size)
	_map_camper.position = track_pos
	_map_camper.rotation = _map_track.get_angle_on_road(ratio)
	_map_camper.pivot_offset = Vector2(camper_size.x * 0.5, camper_size.y * MapTrack.CAMPER_FOOT_RATIO)


func _format_number(value: float) -> String:
	if is_equal_approx(value, roundf(value)):
		return _format_int(int(roundf(value)))
	return "%.1f" % value


func _format_int(value: int) -> String:
	var digits := str(value)
	var result := ""
	for i in range(digits.length()):
		if i > 0 and (digits.length() - i) % 3 == 0:
			result += ","
		result += digits[i]
	return result
