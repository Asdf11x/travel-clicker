@tool
class_name InkProgressBar
extends TextureProgressBar

## Progress bar built from the sliced assets in assets/effects/06.png.
## Use bar_theme for the four ink styles, or set bar_row to pick any row from the sheet.

enum BarTheme {
	FREEZE,
	POISON,
	WALL,
	FIRE,
}

enum ProgressStyle {
	SMOOTH,
	STEPPED,
}

const FRAME_PATH := "res://assets/effects/ink_bars/bar_r00_c0.png"
const INK_DIR := "res://assets/effects/ink_bars/"
const THEME_NAMES: Array[String] = ["freeze", "poison", "wall", "fire"]

@export var bar_theme: BarTheme = BarTheme.POISON:
	set(value):
		bar_theme = value
		_refresh_textures()

@export var progress_style: ProgressStyle = ProgressStyle.SMOOTH:
	set(value):
		progress_style = value
		_refresh_textures()

## Set to 0+ to use bar_rXX_cY grid sprites instead of ink_* themes.
## Row guide: 1=cyan, 2=green, 3=grey, 4=red, 5=purple, 6=pink, 9-11=segmented pills.
@export_range(-1, 11) var bar_row: int = -1:
	set(value):
		bar_row = value
		_refresh_textures()

@export var display_scale: float = 4.0:
	set(value):
		display_scale = maxf(value, 1.0)
		_update_display_size()

var _stepped_view: TextureRect


func _ensure_stepped_view() -> bool:
	if _stepped_view != null:
		return true
	if not is_inside_tree():
		return false
	if has_node("SteppedView"):
		_stepped_view = $SteppedView
	else:
		_stepped_view = TextureRect.new()
		_stepped_view.name = "SteppedView"
		_stepped_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_stepped_view.stretch_mode = TextureRect.STRETCH_KEEP
		_stepped_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		add_child(_stepped_view)
	return true


func _ready() -> void:
	_ensure_stepped_view()
	value_changed.connect(_on_value_changed)
	max_value = 100.0
	fill_mode = FILL_LEFT_TO_RIGHT
	_refresh_textures()


func _on_value_changed(_new_value: float) -> void:
	if progress_style == ProgressStyle.STEPPED:
		_apply_stepped_sprite()


func _refresh_textures() -> void:
	if progress_style == ProgressStyle.SMOOTH:
		if _ensure_stepped_view():
			_stepped_view.visible = false
		_apply_smooth_textures()
	else:
		texture_under = null
		texture_progress = null
		if _ensure_stepped_view():
			_stepped_view.visible = true
			_apply_stepped_sprite()

	_update_display_size()


func _apply_smooth_textures() -> void:
	if bar_row >= 0:
		texture_under = _load_bar_cell(bar_row, 0)
		texture_progress = _load_bar_cell(bar_row, 1)
	else:
		texture_under = load(FRAME_PATH) as Texture2D
		texture_progress = _load_ink_texture(1) as Texture2D


func _apply_stepped_sprite() -> void:
	if not _ensure_stepped_view():
		return

	var ratio := 0.0 if max_value <= 0.0 else clampf(value / max_value, 0.0, 1.0)

	if ratio >= 1.0:
		_stepped_view.visible = false
		_apply_smooth_textures()
		return

	_stepped_view.visible = true
	texture_under = null
	texture_progress = null

	if ratio <= 0.0:
		_stepped_view.texture = _empty_texture()
		return

	var level := clampi(ceili(ratio * 5.0), 1, 5)
	var sprite_level := 7 - level

	if bar_row >= 0:
		_stepped_view.texture = _load_bar_cell(bar_row, sprite_level)
	else:
		_stepped_view.texture = _load_ink_texture(sprite_level)


func _empty_texture() -> Texture2D:
	if bar_row >= 0:
		return _load_bar_cell(bar_row, 0)
	return load(FRAME_PATH) as Texture2D


func _load_ink_texture(level: int) -> Texture2D:
	var theme_name := THEME_NAMES[bar_theme]
	return load("%sink_%s_l%d.png" % [INK_DIR, theme_name, level]) as Texture2D


func _load_bar_cell(row: int, column: int) -> Texture2D:
	return load("%sbar_r%02d_c%d.png" % [INK_DIR, row, column]) as Texture2D


func _update_display_size() -> void:
	var texture: Texture2D = null
	if progress_style == ProgressStyle.STEPPED and _stepped_view:
		texture = _stepped_view.texture
	if texture == null:
		texture = texture_progress if texture_progress else texture_under
	if texture == null:
		return

	var scaled_size := texture.get_size() * display_scale
	custom_minimum_size = scaled_size
	size = scaled_size

	if _stepped_view:
		_stepped_view.custom_minimum_size = scaled_size
		_stepped_view.size = scaled_size
