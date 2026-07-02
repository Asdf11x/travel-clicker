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

const CITY_LAYER_DEFS: Array[Dictionary] = [
	{
		"name": "Sky",
		"file": "skycolor.png",
		"region": Rect2(0, 0, 3800, 1200),
		"speed": 0.6,
		"height_ratio": 0.58,
		"align_bottom": false,
	},
	{
		"name": "Clouds",
		"file": "skycloud.png",
		"region": Rect2(0, 0, 3800, 1200),
		"speed": 0.9,
		"height_ratio": 0.35,
		"align_bottom": false,
	},
	{
		"name": "Moon",
		"file": "moon.png",
		"region": Rect2(0, 0, 3800, 1200),
		"speed": 0.5,
		"height_ratio": 0.2,
		"align_bottom": false,
	},
	{
		"name": "Hill",
		"file": "backhill.png",
		"region": Rect2(0, 1200, 3800, 1200),
		"speed": 2.0,
		"height_ratio": 0.28,
		"align_bottom": false,
		"y_ratio": 0.34,
	},
	{
		"name": "BackBuilding",
		"file": "backbuilding2.png",
		"region": Rect2(0, 1200, 3800, 1200),
		"speed": 3.5,
		"height_ratio": 0.34,
		"align_bottom": false,
		"y_ratio": 0.42,
	},
	{
		"name": "Riverside",
		"file": "riversidebuilding.png",
		"region": Rect2(0, 1200, 3800, 1200),
		"speed": 5.5,
		"height_ratio": 0.38,
		"align_bottom": false,
		"y_ratio": 0.5,
	},
	{
		"name": "ReflectCloud",
		"file": "reflectcloud.png",
		"region": Rect2(0, 1200, 3800, 1200),
		"speed": 6.5,
		"height_ratio": 0.22,
		"align_bottom": true,
	},
	{
		"name": "Water",
		"file": "watercolor.png",
		"region": Rect2(0, 2400, 3800, 1200),
		"speed": 9.0,
		"height_ratio": 0.42,
		"align_bottom": true,
	},
	{
		"name": "FrontForest",
		"file": "frontforest.png",
		"region": Rect2(0, 2400, 3800, 1200),
		"speed": 14.0,
		"height_ratio": 0.55,
		"align_bottom": true,
		"foreground": true,
	},
]

const OCEAN_LAYER_DEFS: Array[Dictionary] = [
	{
		"name": "Sky",
		"file": "0 ocean sky and sun.png",
		"region": Rect2(0, 0, 3800, 776),
		"speed": 0.6,
		"height_ratio": 0.58,
		"align_bottom": false,
	},
	{
		"name": "Clouds",
		"file": "3 ocean clouds.png",
		"region": Rect2(0, 8, 3800, 744),
		"speed": 1.0,
		"height_ratio": 0.42,
		"align_bottom": false,
	},
	{
		"name": "SunLight",
		"file": "2 ocean sun light.png",
		"region": Rect2(536, 760, 1464, 296),
		"speed": 0.4,
		"height_ratio": 0.16,
		"align_bottom": false,
		"y_ratio": 0.48,
	},
	{
		"name": "Sea",
		"file": "1 ocean sea.png",
		"region": Rect2(0, 768, 3800, 304),
		"speed": 2.0,
		"height_ratio": 0.18,
		"align_bottom": false,
		"y_ratio": 0.52,
	},
	{
		"name": "Mountain",
		"file": "4 ocean back mountain.png",
		"region": Rect2(0, 616, 3800, 192),
		"speed": 3.5,
		"height_ratio": 0.14,
		"align_bottom": false,
		"y_ratio": 0.58,
	},
	{
		"name": "Sand",
		"file": "5 ocean sand.png",
		"region": Rect2(0, 1040, 3800, 160),
		"speed": 8.0,
		"height_ratio": 0.12,
		"align_bottom": true,
	},
	{
		"name": "Wave",
		"file": "6 ocean wave.png",
		"region": Rect2(0, 976, 3800, 72),
		"speed": 16.0,
		"height_ratio": 0.08,
		"align_bottom": true,
		"foreground": true,
	},
]

var _scroll_offset := 0.0
var _biome: Biome = Biome.FOREST
var _layers: Array[Dictionary] = []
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
	_coin_depth_order.clear()
	_coin_depth_z_offsets.clear()


func _build_layers(layer_defs: Array[Dictionary]) -> void:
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

		var rects: Array[TextureRect] = []
		for i in TILE_COUNT:
			var rect := TextureRect.new()
			rect.name = "Slice%d" % i
			rect.texture = atlas_texture
			rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			rect.stretch_mode = TextureRect.STRETCH_SCALE
			rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rect.mouse_filter = MOUSE_FILTER_IGNORE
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
	_update_scroll()


func _layout_layer(layer: Dictionary) -> void:
	var layer_def: Dictionary = layer.def
	var region: Rect2 = layer_def.region
	var height_ratio: float = layer_def.height_ratio
	var display_height: float = ceili(size.y * height_ratio)
	var scale: float = display_height / region.size.y
	var display_width: float = ceili(region.size.x * scale)
	var y_pos: float
	if layer_def.has("y_ratio"):
		y_pos = size.y * layer_def.y_ratio
	elif layer_def.align_bottom:
		y_pos = size.y - display_height
	else:
		y_pos = 0.0

	var layer_root: Control = layer.root
	layer_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer_root.size = size

	for rect: TextureRect in layer.rects:
		rect.custom_minimum_size = Vector2(display_width, display_height)
		rect.size = Vector2(display_width, display_height)
		rect.position.y = floorf(y_pos)


func _update_scroll() -> void:
	for layer: Dictionary in _layers:
		var layer_speed: float = layer.def.speed
		var scroll: float = _scroll_offset * layer_speed
		var display_width: float = layer.rects[0].size.x
		if display_width <= 1.0:
			continue

		var period: float = display_width - TILE_OVERLAP
		var x_offset: float = fposmod(scroll, period)

		for i in layer.rects.size():
			var rect: TextureRect = layer.rects[i]
			rect.position.x = floorf(-x_offset + float(i) * period)
