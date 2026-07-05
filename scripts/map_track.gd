extends Control
class_name MapTrack

## Road Y matches the yellow center line in forest-city-beach-background-4.png (1024px tall).
const SOURCE_BG_SIZE := Vector2(4162.0, 1024.0)
const SOURCE_ROAD_Y := 928.0
const ROAD_Y_RATIO := SOURCE_ROAD_Y / SOURCE_BG_SIZE.y
const ROAD_PADDING := 12.0
const CAMPER_FOOT_RATIO := 0.78
const CAMPER_EXTRA_DOWN := 40.0

@onready var _background: TextureRect = $MapBackground

var _camper_half_size := Vector2(125.0, 62.5)
var _bg_display_height := 0.0


func _ready() -> void:
	resized.connect(_on_resized)
	_on_resized()


func set_camper_size(camper_size: Vector2) -> void:
	_camper_half_size = camper_size * 0.5
	_on_resized()


func _on_resized() -> void:
	_layout_background()


func _layout_background() -> void:
	if _background == null or size.x <= 1.0:
		return

	var scale := size.x / SOURCE_BG_SIZE.x
	_bg_display_height = SOURCE_BG_SIZE.y * scale
	_background.position = Vector2(0.0, size.y - _bg_display_height)
	_background.size = Vector2(size.x, _bg_display_height)
	_background.stretch_mode = TextureRect.STRETCH_SCALE
	_background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE


func _road_left() -> float:
	return _camper_half_size.x + ROAD_PADDING


func _road_right() -> float:
	return maxf(_road_left() + 1.0, size.x - _camper_half_size.x - ROAD_PADDING)


func _road_y() -> float:
	if _bg_display_height <= 0.0:
		return size.y * ROAD_Y_RATIO
	var image_top := size.y - _bg_display_height
	return image_top + _bg_display_height * ROAD_Y_RATIO


func _road_x_at(t: float) -> float:
	return lerpf(_road_left(), _road_right(), clampf(t, 0.0, 1.0))


func get_point_on_road(ratio: float) -> Vector2:
	var t := clampf(ratio, 0.0, 1.0)
	return Vector2(_road_x_at(t), _road_y())


func get_camper_position(ratio: float, camper_size: Vector2) -> Vector2:
	var road_pos := get_point_on_road(ratio)
	return Vector2(
		road_pos.x - camper_size.x * 0.5,
		road_pos.y - camper_size.y * CAMPER_FOOT_RATIO + CAMPER_EXTRA_DOWN,
	)


func get_angle_on_road(_ratio: float) -> float:
	return 0.0


func get_recommended_background_size() -> Vector2i:
	return Vector2i(int(SOURCE_BG_SIZE.x), int(SOURCE_BG_SIZE.y))
