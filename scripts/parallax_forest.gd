extends Control
class_name ParallaxForest

## Horizontal parallax layers for the forest drive scene.
## Each PNG stores its art in a vertical band — regions crop out the black padding.

const FOREST_DIR := "res://assets/background/forest/"
const TILE_OVERLAP := 2.0
const TILE_COUNT := 3

const LAYER_DEFS: Array[Dictionary] = [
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
	},
]

## Coin depth layers — front to back. Short (z=5) stays above all coins.
## Deepest coins use Sky (z=0) or Mountain with z_offset -1 to sit behind mountain art.
const COIN_DEPTH_LAYER_NAMES: Array[String] = ["Long", "Mid", "Back", "Mountain", "Sky"]
const COIN_DEPTH_Z_OFFSETS: Array[int] = [0, 0, 0, -1, 0]

var _scroll_offset := 0.0
var _layers: Array[Dictionary] = []


func _ready() -> void:
	clip_contents = true
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	resized.connect(_on_resized)
	_build_layers()
	_on_resized()


func reset_scroll() -> void:
	_scroll_offset = 0.0
	_update_scroll()


func advance_scroll(distance: float) -> void:
	if distance <= 0.0:
		return
	_scroll_offset += distance
	_update_scroll()


func _build_layers() -> void:
	for layer_index in LAYER_DEFS.size():
		var layer_def: Dictionary = LAYER_DEFS[layer_index]
		var layer_root := Control.new()
		layer_root.name = layer_def.name
		layer_root.z_index = layer_index
		layer_root.mouse_filter = MOUSE_FILTER_IGNORE
		add_child(layer_root)

		var atlas_texture := AtlasTexture.new()
		atlas_texture.atlas = load(FOREST_DIR + layer_def.file) as Texture2D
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


static func coin_depth_count() -> int:
	return COIN_DEPTH_LAYER_NAMES.size()


static func default_coin_depth() -> int:
	return 0


static func step_coin_depth(current: int) -> int:
	var max_index := COIN_DEPTH_LAYER_NAMES.size() - 1
	var options: Array[int] = []
	if current > 0:
		options.append(current - 1)
	if current < max_index:
		options.append(current + 1)
	if options.is_empty():
		return current
	return options[randi() % options.size()]


func get_coin_layer(depth_index: int) -> Control:
	var clamped := clampi(depth_index, 0, COIN_DEPTH_LAYER_NAMES.size() - 1)
	return get_node(COIN_DEPTH_LAYER_NAMES[clamped]) as Control


func get_coin_z_offset(depth_index: int) -> int:
	var clamped := clampi(depth_index, 0, COIN_DEPTH_Z_OFFSETS.size() - 1)
	return COIN_DEPTH_Z_OFFSETS[clamped]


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
