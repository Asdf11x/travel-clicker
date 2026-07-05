class_name ClickCoinPop
extends TextureRect

const POP_DURATION := 0.65
const POP_RISE_FRONT := 62.0
const POP_RISE_BACK := 38.0
const COIN_DISPLAY_SIZE := 28.0
const PURSE_DISPLAY_SIZE := 44.0
const SPRINKLE_COUNT := 4
const SPRINKLE_COUNT_HEAVY := 7
const SPRINKLE_SIZE := 6.0
const SPRINKLE_SPREAD := 22.0

const TIERS: Array[Dictionary] = [
	{"max": 5, "path": "res://assets/money/coins/Blank Tin Piece.png", "purse": false},
	{"max": 10, "path": "res://assets/money/coins/Blank Copper Piece.png", "purse": false},
	{"max": 20, "path": "res://assets/money/coins/Blank Silver Piece.png", "purse": false},
	{"max": 25, "path": "res://assets/money/coins/Blank Gold Piece.png", "purse": false},
	{"max": 30, "path": "res://assets/money/coins/Gold 10 Piece.png", "purse": false},
	{"max": 40, "path": "res://assets/money/coins/Gold Star Piece.png", "purse": false},
	{"max": 50, "path": "res://assets/money/purse/Pattern Blue/Open.png", "purse": true},
	{"max": 999999, "path": "res://assets/money/purse/Plain Creme/Open.png", "purse": true},
]

static var _texture_cache: Dictionary = {}


static func texture_for_click_worth(worth: float) -> Dictionary:
	var value := maxi(1, int(ceilf(worth)))
	for tier in TIERS:
		if value <= int(tier["max"]):
			var path: String = tier["path"]
			if not _texture_cache.has(path):
				_texture_cache[path] = load(path)
			return {
				"texture": _texture_cache[path] as Texture2D,
				"purse": bool(tier["purse"]),
			}
	var fallback_path: String = TIERS.back()["path"]
	if not _texture_cache.has(fallback_path):
		_texture_cache[fallback_path] = load(fallback_path)
	return {
		"texture": _texture_cache[fallback_path] as Texture2D,
		"purse": true,
	}


static func depth_t(depth_index: int, depth_count: int) -> float:
	if depth_count <= 1:
		return 0.0
	return float(depth_index) / float(depth_count - 1)


static func scale_for_depth(depth_index: int, depth_count: int) -> float:
	return lerpf(1.08, 0.74, depth_t(depth_index, depth_count))


static func alpha_for_depth(depth_index: int, depth_count: int) -> float:
	return lerpf(1.0, 0.82, depth_t(depth_index, depth_count))


static func rise_for_depth(depth_index: int, depth_count: int) -> float:
	return lerpf(POP_RISE_FRONT, POP_RISE_BACK, depth_t(depth_index, depth_count))


static func spawn(
	parent: Control,
	worth: float,
	local_pos: Vector2,
	depth_index: int,
	depth_count: int,
	coin_z_offset: int = 0,
	sprinkle: bool = false,
	heavy_sprinkle: bool = false,
) -> void:
	var pick := texture_for_click_worth(worth)
	var pop := ClickCoinPop.new()
	var display_size := PURSE_DISPLAY_SIZE if pick["purse"] else COIN_DISPLAY_SIZE
	var depth_scale := scale_for_depth(depth_index, depth_count)
	pop.texture = pick["texture"] as Texture2D
	pop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pop.z_index = coin_z_offset
	pop.custom_minimum_size = Vector2(display_size, display_size)
	pop.size = Vector2(display_size, display_size)
	pop.scale = Vector2(depth_scale, depth_scale)
	pop.pivot_offset = Vector2(display_size, display_size) * 0.5
	pop.position = local_pos - pop.pivot_offset * depth_scale
	var alpha := alpha_for_depth(depth_index, depth_count)
	if sprinkle:
		pop.modulate = Color(1.0, 0.98, 0.72, alpha)
	else:
		pop.modulate = Color(1.0, 1.0, 1.0, alpha)
	parent.add_child(pop)
	if sprinkle:
		pop._spawn_sprinkles(heavy_sprinkle)
	pop._play(depth_index, depth_count)


func _spawn_sprinkles(heavy: bool) -> void:
	var count := SPRINKLE_COUNT_HEAVY if heavy else SPRINKLE_COUNT
	for i in count:
		var spark := ColorRect.new()
		spark.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spark.color = Color(1.0, 0.92, 0.45, 0.95) if heavy else Color(1.0, 0.98, 0.7, 0.9)
		spark.size = Vector2(SPRINKLE_SIZE, SPRINKLE_SIZE)
		spark.pivot_offset = spark.size * 0.5
		var angle := randf() * TAU
		var dist := randf_range(SPRINKLE_SPREAD * 0.35, SPRINKLE_SPREAD)
		spark.position = pivot_offset + Vector2(cos(angle), sin(angle)) * dist
		spark.z_index = z_index + 1
		add_child(spark)
		var tween := spark.create_tween()
		tween.set_parallel(true)
		tween.tween_property(spark, "position", spark.position + Vector2(randf_range(-8.0, 8.0), -randf_range(18.0, 34.0)), POP_DURATION * 0.85)\
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		tween.tween_property(spark, "modulate:a", 0.0, POP_DURATION * 0.7)\
			.set_delay(POP_DURATION * 0.15).set_ease(Tween.EASE_IN)
		tween.tween_property(spark, "scale", Vector2(0.2, 0.2), POP_DURATION * 0.75)
		tween.chain().tween_callback(spark.queue_free)


func _play(depth_index: int, depth_count: int) -> void:
	var start_y := position.y
	var rise := rise_for_depth(depth_index, depth_count)
	var tween := create_tween()
	tween.tween_property(self, "position:y", start_y - rise, POP_DURATION)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tween.parallel().tween_property(self, "modulate:a", 0.0, POP_DURATION * 0.8)\
		.set_delay(POP_DURATION * 0.2).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(self, "scale", scale * Vector2(1.12, 1.12), POP_DURATION * 0.45)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tween.tween_callback(queue_free)
