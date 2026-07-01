extends TextureRect
class_name DrivingWindow

const MAX_BOB_AMPLITUDE := 5.0
const MIN_BOB_AMPLITUDE := 0.25
const MAX_BOB_FREQ := 3.2
const MIN_BOB_FREQ := 0.4
const SPEED_REFERENCE := 2.5

var _bob_phase := 0.0


func _ready() -> void:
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
	var bob := sin(_bob_phase) * amplitude
	offset_left = 0.0
	offset_top = bob
	offset_right = 0.0
	offset_bottom = bob
