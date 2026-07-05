extends TextureRect
class_name DrivingWindow

const WINDOW_Z_INDEX := 100

const MAX_BOB_AMPLITUDE := 5.0
const MIN_BOB_AMPLITUDE := 0.25
const MAX_BOB_FREQ := 3.2
const MIN_BOB_FREQ := 0.4
const SPEED_REFERENCE := 2.5

const MAX_HORIZONTAL_SWAY := 5.0
const PATTERN_COUNT := 5
const PATTERN_DURATION := 5.0
const PATTERN_BLEND_DURATION := 0.8

var _bob_phase := 0.0
var _pattern_index := 0
var _pattern_elapsed := 0.0


func _ready() -> void:
	z_index = WINDOW_Z_INDEX
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	resized.connect(_on_resized)
	_on_resized()


func _on_resized() -> void:
	pivot_offset = size * 0.5
	position = Vector2.ZERO


func apply_drive_motion(scroll_speed: float, delta: float) -> void:
	var speed_ratio := clampf(scroll_speed / SPEED_REFERENCE, 0.0, 1.0)
	var amplitude := lerpf(MIN_BOB_AMPLITUDE, MAX_BOB_AMPLITUDE, speed_ratio)
	var frequency := lerpf(MIN_BOB_FREQ, MAX_BOB_FREQ, speed_ratio)
	_bob_phase += delta * frequency * (0.35 + speed_ratio * 1.25)

	_pattern_elapsed += delta
	if _pattern_elapsed >= PATTERN_DURATION:
		_pattern_index = (_pattern_index + 1) % PATTERN_COUNT
		_pattern_elapsed = 0.0

	var current := _pattern_motion(_pattern_index, _bob_phase)
	var next := _pattern_motion((_pattern_index + 1) % PATTERN_COUNT, _bob_phase)
	var blend_start := PATTERN_DURATION - PATTERN_BLEND_DURATION
	var blend_t := clampf((_pattern_elapsed - blend_start) / PATTERN_BLEND_DURATION, 0.0, 1.0)
	var motion := current.lerp(next, smoothstep(0.0, 1.0, blend_t))

	var x_off := motion.x * MAX_HORIZONTAL_SWAY
	var y_off := motion.y * amplitude

	offset_left = x_off
	offset_right = x_off
	offset_top = y_off
	offset_bottom = y_off


func _pattern_motion(index: int, phase: float) -> Vector2:
	# Normalized sway in [-1, 1]. Five loops cycle with smooth crossfades.
	match index:
		0:
			return Vector2(0.0, sin(phase))
		1:
			return Vector2(sin(phase * 0.72 + 1.1), sin(phase))
		2:
			return Vector2(sin(phase * 0.55), sin(phase * 1.15))
		3:
			return Vector2(
				sin(phase * 0.85 + 0.4),
				sin(phase) * 0.85 + sin(phase * 2.0) * 0.15
			)
		4:
			return Vector2(sin(phase * 0.68), sin(phase - 0.6))
		_:
			return Vector2.ZERO
