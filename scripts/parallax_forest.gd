extends Control
class_name ParallaxForest

## Horizontal parallax layers for the drive scene (forest, city, ocean biomes).
## Each PNG stores its art in a vertical band — regions crop out the black padding.

enum Biome { FOREST, CITY, OCEAN }

const TILE_OVERLAP := 2.0
const TILE_COUNT := 3

const FOREST_DIR := "res://assets/background/forest/"
const CITY_DIR := "res://assets/background/city/"
const OCEAN_DIR := "res://assets/background/ocean/"

const FOREST_LAYER_DEFS: Array[Dictionary] = [
	{
		"name": "Sky",
		"file": "forest_sky.png",
		"region": Rect2(0, 0, 1900, 596),
		"speed": 0.6,
		"height_ratio": 0.58,
		"align_bottom": false,
	},
	{
		"name": "Mountain",
		"file": "forest_mountain.png",
		"region": Rect2(0, 896, 3800, 476),
		"speed": 1.8,
		"height_ratio": 0.22,
		"align_bottom": false,
		"y_ratio": 0.4,
	},
	{
		"name": "Back",
		"file": "forest_back.png",
		"region": Rect2(0, 1180, 3800, 320),
		"speed": 3.5,
		"height_ratio": 0.26,
		"align_bottom": false,
		"y_ratio": 0.54,
	},
	{
		"name": "Mid",
		"file": "forest_mid.png",
		"region": Rect2(0, 1400, 3800, 1000),
		"speed": 7.0,
		"height_ratio": 0.4,
		"align_bottom": true,
	},
	{
		"name": "Long",
		"file": "forest_long.png",
		"region": Rect2(0, 546, 3800, 654),
		"speed": 11.0,
		"height_ratio": 0.45,
		"align_bottom": true,
	},
	{
		"name": "Short",
		"file": "forest_short.png",
		"region": Rect2(0, 1092, 3800, 1308),
		"speed": 20.0,
		"height_ratio": 0.55,
		"align_bottom": true,
		"foreground": true,
	},
]

const CITY_SHEET_H := 3600.0
const OCEAN_SHEET_H := 1200.0

const BIOME_FILL_COLORS := {
	Biome.FOREST: Color(0.12, 0.1, 0.09, 1.0),
	Biome.CITY: Color(0.29, 0.63, 0.73, 1.0),
	Biome.OCEAN: Color(0.12, 0.26, 0.51, 1.0),
}

const CITY_LAYER_DEFS: Array[Dictionary] = [
	{"name": "Sky", "file": "skycolor.png", "region": Rect2(0, 0, 5700, 1200), "speed": 0.5, "display_height_ratio": 0.55},
	{
		"name": "Moon",
		"file": "moon.png",
		"region": Rect2(4776, 108, 688, 476),
		"speed": 0.35,
		"repeat": false,
		"anchor_right": true,
	},
	{"name": "CloudsFar", "file": "skycloud.png", "region": Rect2(0, 648, 5700, 547), "speed": 0.7, "y_offset": 12},
	{"name": "CloudsNear", "file": "skycloud.png", "region": Rect2(0, 1200, 5700, 389), "speed": 0.95, "y_offset": 12},
	{"name": "BackHill", "file": "backhill.png", "region": Rect2(0, 1767, 5700, 449), "speed": 2.2},
	{"name": "BackBuildingFar", "file": "backbuilding1.png", "region": Rect2(0, 1662, 5700, 531), "speed": 1.8},
	{"name": "BackBuildingMid", "file": "backbuilding3.png", "region": Rect2(0, 1830, 5700, 387), "speed": 2.0},
	{"name": "BackBuilding", "file": "backbuilding2.png", "region": Rect2(0, 1917, 5700, 300), "speed": 2.8},
	{"name": "Riverside", "file": "riversidebuilding.png", "region": Rect2(0, 1887, 5700, 432), "speed": 4.0},
	{"name": "Promenade", "file": "riverbankwithpeople.png", "region": Rect2(0, 2082, 5700, 270), "speed": 6.0},
	{
		"name": "Water",
		"file": "watercolor.png",
		"region": Rect2(0, 2352, 5700, 1248),
		"speed": 7.0,
		"align_bottom": true,
	},
	{"name": "ReflectCloud", "file": "reflectcloud.png", "region": Rect2(0, 2793, 5700, 189), "speed": 7.5, "y_offset": -58},
	{"name": "ReflectBuilding", "file": "reflectbuilding.png", "region": Rect2(0, 2085, 5700, 435), "speed": 8.0, "y_offset": 32, "modulate_alpha": 0.15},
	{"name": "ReflectRiverbank", "file": "reflectriverbank.png", "region": Rect2(0, 2148, 5700, 276), "speed": 8.2, "y_offset": 25},
	{"name": "Barge", "file": "barge river.png", "region": Rect2(0, 2478, 5700, 237), "speed": 8.5},
	{
		"name": "FrontForest",
		"file": "frontforest.png",
		"region": Rect2(0, 2800, 5700, 800),
		"speed": 13.0,
		"align_bottom": true,
		"display_height_ratio": 0.24,
		"y_offset": 8,
		"foreground": true,
	},
]

const OCEAN_LAYER_DEFS: Array[Dictionary] = [
	{"name": "Sky", "file": "0 ocean sky and sun.png", "region": Rect2(0, 0, 3800, 774), "speed": 0.6},
	{"name": "Clouds", "file": "3 ocean clouds.png", "region": Rect2(0, 7, 3800, 740), "speed": 1.0},
	{"name": "Mountain", "file": "4 ocean back mountain.png", "region": Rect2(0, 617, 3800, 184), "speed": 3.5},
	{"name": "Sea", "file": "1 ocean sea.png", "region": Rect2(0, 763, 3800, 302), "speed": 2.0},
	{
		"name": "SunLight",
		"file": "2 ocean sun light.png",
		"region": Rect2(536, 759, 1464, 290),
		"speed": 0.4,
		"repeat": false,
		"anchor_center": true,
	},
	{"name": "Wave", "file": "6 ocean wave.png", "region": Rect2(0, 974, 3800, 71), "speed": 16.0, "anchor_foreground_top": true, "y_offset": 4},
	{
		"name": "Sand",
		"file": "5 ocean sand.png",
		"region": Rect2(0, 1034, 3800, 166),
		"speed": 8.0,
		"align_bottom": true,
		"display_height_ratio": 0.18,
		"foreground": true,
	},
]

var _scroll_offset := 0.0
var _biome: Biome = Biome.FOREST
var _layers: Array[Dictionary] = []
var _fill: ColorRect
var _coin_depth_order: Array[int] = []
var _coin_depth_z_offsets: Array[int] = []


func _ready() -> void:
	clip_contents = true
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	resized.connect(_on_resized)
	set_biome(Biome.FOREST)


func get_biome() -> Biome:
	return _biome


func set_biome(biome: Biome) -> void:
	if biome == _biome and not _layers.is_empty():
		return
	_biome = biome
	_clear_layers()
	_build_layers(_layer_defs_for_biome(biome))
	_rebuild_coin_depth_order()
	_on_resized()
	_update_scroll()


func reset_scroll() -> void:
	_scroll_offset = 0.0
	_update_scroll()


func advance_scroll(distance: float) -> void:
	if distance <= 0.0:
		return
	_scroll_offset += distance
	_update_scroll()


func coin_depth_count() -> int:
	return _coin_depth_order.size()


func default_coin_depth() -> int:
	return 0


func step_coin_depth(current: int) -> int:
	var max_index := maxi(coin_depth_count() - 1, 0)
	var options: Array[int] = []
	if current > 0:
		options.append(current - 1)
	if current < max_index:
		options.append(current + 1)
	if options.is_empty():
		return current
	return options[randi() % options.size()]


func get_coin_layer(depth_index: int) -> Control:
	if _coin_depth_order.is_empty():
		return self
	var clamped := clampi(depth_index, 0, _coin_depth_order.size() - 1)
	var layer_index: int = _coin_depth_order[clamped]
	return _layers[layer_index].root as Control


func get_coin_z_offset(depth_index: int) -> int:
	if _coin_depth_z_offsets.is_empty():
		return 0
	var clamped := clampi(depth_index, 0, _coin_depth_z_offsets.size() - 1)
	return _coin_depth_z_offsets[clamped]


func _layer_defs_for_biome(biome: Biome) -> Array[Dictionary]:
	match biome:
		Biome.CITY:
			return CITY_LAYER_DEFS
		Biome.OCEAN:
			return OCEAN_LAYER_DEFS
		_:
			return FOREST_LAYER_DEFS


func _asset_dir_for_biome(biome: Biome) -> String:
	match biome:
		Biome.CITY:
			return CITY_DIR
		Biome.OCEAN:
			return OCEAN_DIR
		_:
			return FOREST_DIR


func _clear_layers() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_layers.clear()
	_fill = null
	_coin_depth_order.clear()
	_coin_depth_z_offsets.clear()


func _ensure_biome_fill() -> void:
	if _fill != null:
		return
	_fill = ColorRect.new()
	_fill.name = "BiomeFill"
	_fill.mouse_filter = MOUSE_FILTER_IGNORE
	_fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fill)
	move_child(_fill, 0)


func _build_layers(layer_defs: Array[Dictionary]) -> void:
	_ensure_biome_fill()
	_fill.color = BIOME_FILL_COLORS[_biome]

	var asset_dir := _asset_dir_for_biome(_biome)
	for layer_index in layer_defs.size():
		var layer_def: Dictionary = layer_defs[layer_index]
		var texture_path: String = asset_dir + str(layer_def.get("file", ""))
		if not ResourceLoader.exists(texture_path):
			push_warning("Parallax layer missing: %s" % texture_path)
			continue

		var layer_root := Control.new()
		layer_root.name = layer_def.name
		layer_root.z_index = _layers.size()
		layer_root.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(layer_root)

		var atlas_texture := AtlasTexture.new()
		atlas_texture.atlas = load(texture_path) as Texture2D
		atlas_texture.region = layer_def.region

		var slice_count := 1 if layer_def.get("repeat", true) == false else TILE_COUNT
		var layer_modulate := Color(1.0, 1.0, 1.0, float(layer_def.get("modulate_alpha", 1.0)))
		var rects: Array[TextureRect] = []
		for i in slice_count:
			var rect := TextureRect.new()
			rect.name = "Slice%d" % i
			rect.texture = atlas_texture
			rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			rect.stretch_mode = TextureRect.STRETCH_SCALE
			rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rect.mouse_filter = MOUSE_FILTER_IGNORE
			rect.modulate = layer_modulate
			layer_root.add_child(rect)
			rects.append(rect)

		_layers.append({
			"root": layer_root,
			"rects": rects,
			"def": layer_def,
		})


func _rebuild_coin_depth_order() -> void:
	_coin_depth_order.clear()
	_coin_depth_z_offsets.clear()
	if _layers.is_empty():
		return

	var last_index := _layers.size() - 1
	var skip_foreground := bool(_layers[last_index].def.get("foreground", false))
	var end_index := last_index - 1 if skip_foreground else last_index

	for layer_index in range(end_index, -1, -1):
		_coin_depth_order.append(layer_index)
		var z_offset := int(_layers[layer_index].def.get("coin_z_offset", 0))
		_coin_depth_z_offsets.append(z_offset)

	# Forest mountain art sits above deepest coins.
	if _biome == Biome.FOREST:
		for i in _coin_depth_order.size():
			var layer_index: int = _coin_depth_order[i]
			if _layers[layer_index].def.name == "Mountain":
				_coin_depth_z_offsets[i] = -1


func _on_resized() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return

	for layer: Dictionary in _layers:
		_layout_layer(layer)

	var foreground_top := size.y
	for layer: Dictionary in _layers:
		if bool(layer.def.get("foreground", false)):
			var rect: TextureRect = layer.rects[0]
			foreground_top = minf(foreground_top, rect.position.y)

	for layer: Dictionary in _layers:
		if not bool(layer.def.get("anchor_foreground_top", false)):
			continue
		var display_height: float = layer.rects[0].size.y
		var y_pos := floorf(foreground_top - display_height + float(layer.def.get("y_offset", 0.0)))
		for rect: TextureRect in layer.rects:
			rect.position.y = y_pos

	_update_scroll()


func _sheet_height_for_biome() -> float:
	match _biome:
		Biome.CITY:
			return CITY_SHEET_H
		Biome.OCEAN:
			return OCEAN_SHEET_H
		_:
			return 1.0


func _layout_layer(layer: Dictionary) -> void:
	var layer_def: Dictionary = layer.def
	var region: Rect2 = layer_def.region
	var height_ratio: float
	var y_pos: float

	if _biome == Biome.FOREST:
		height_ratio = layer_def.height_ratio
		if layer_def.has("y_ratio"):
			y_pos = size.y * layer_def.y_ratio
		elif layer_def.get("align_bottom", false):
			y_pos = size.y - ceili(size.y * height_ratio)
		else:
			y_pos = 0.0
	else:
		var master_h := _sheet_height_for_biome()
		height_ratio = float(layer_def.get("display_height_ratio", region.size.y / master_h))
		var display_height_pre := ceili(size.y * height_ratio)
		if layer_def.get("align_bottom", false):
			y_pos = size.y - display_height_pre + float(layer_def.get("y_offset", 0.0))
		elif layer_def.has("y_ratio"):
			y_pos = size.y * float(layer_def.y_ratio) + float(layer_def.get("y_offset", 0.0))
		else:
			y_pos = floorf(size.y * region.position.y / master_h) + float(layer_def.get("y_offset", 0.0))

	var display_height: float = ceili(size.y * height_ratio)
	var scale: float = display_height / region.size.y
	var display_width: float = ceili(region.size.x * scale)

	var layer_root: Control = layer.root
	layer_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer_root.size = size

	for rect: TextureRect in layer.rects:
		rect.custom_minimum_size = Vector2(display_width, display_height)
		rect.size = Vector2(display_width, display_height)
		rect.position.y = floorf(y_pos)


func _update_scroll() -> void:
	for layer: Dictionary in _layers:
		var layer_def: Dictionary = layer.def
		var layer_speed: float = layer_def.speed
		var scroll: float = _scroll_offset * layer_speed
		var display_width: float = layer.rects[0].size.x
		if display_width <= 1.0:
			continue

		if layer_def.get("repeat", true) == false:
			var rect: TextureRect = layer.rects[0]
			if layer_def.get("anchor_right", false):
				rect.position.x = floorf(size.x - display_width - scroll)
			elif layer_def.get("anchor_center", false):
				rect.position.x = floorf((size.x - display_width) * 0.5 - scroll)
			else:
				rect.position.x = floorf(-fposmod(scroll, display_width))
			continue

		var period: float = display_width - TILE_OVERLAP
		var x_offset: float = fposmod(scroll, period)

		for i in layer.rects.size():
			var rect: TextureRect = layer.rects[i]
			rect.position.x = floorf(-x_offset + float(i) * period)
