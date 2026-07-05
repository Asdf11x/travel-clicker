extends Node

## Captures ParallaxForest biome frames for visual review (city/beach alignment checks).
## Example:
##   godot --path . --headless --scene res://scenes/parallax_screenshot.tscn -- --biome=all --scroll=0,120

const VIEWPORT_W := 1280
const VIEWPORT_H := 720
const ROOT_MARGIN := 16
const MAP_PANEL_H := 250
const VBOX_SEP := 12
const SIDEBAR_W := 300
const BODY_SEP := 16
const PANEL_BORDER := 2

const GROUND_W := VIEWPORT_W - ROOT_MARGIN * 2 - SIDEBAR_W - BODY_SEP - PANEL_BORDER * 2
const GROUND_H := VIEWPORT_H - ROOT_MARGIN * 2 - MAP_PANEL_H - VBOX_SEP - PANEL_BORDER * 2

const DEFAULT_SCROLL_SAMPLES: Array[float] = [0.0, 75.0, 200.0]
const DEFAULT_BIOMES: Array[String] = ["forest", "city", "ocean"]
const MANIFEST_NAME := "manifest.json"
const FRAMES_BEFORE_CAPTURE := 5

enum Phase { SETUP, WAIT_FRAMES, CAPTURE, DONE }

@onready var _capture_viewport: SubViewport = $CaptureViewport
@onready var _parallax: ParallaxForest = $CaptureViewport/ParallaxForest
@onready var _window_overlay: TextureRect = $CaptureViewport/DrivingWindow

var _out_dir := ""
var _biomes: Array[String] = []
var _scroll_samples: Array[float] = []
var _with_window := false
var _capture_queue: Array[Dictionary] = []
var _manifest: Array[Dictionary] = []
var _queue_index := 0
var _phase := Phase.SETUP
var _frames_waited := 0


func _ready() -> void:
	_parse_args()
	_ensure_out_dir()
	_capture_viewport.size = Vector2i(GROUND_W, GROUND_H)
	_window_overlay.visible = _with_window
	_build_queue()
	set_process(true)


func _process(_delta: float) -> void:
	match _phase:
		Phase.SETUP:
			if _capture_queue.is_empty():
				push_error("Parallax screenshot runner: nothing to capture.")
				get_tree().quit(1)
				return
			_queue_index = 0
			_prepare_current_job()
			_phase = Phase.WAIT_FRAMES
		Phase.WAIT_FRAMES:
			_frames_waited += 1
			if _frames_waited >= FRAMES_BEFORE_CAPTURE:
				_frames_waited = 0
				_phase = Phase.CAPTURE
		Phase.CAPTURE:
			_save_current_frame()
			_queue_index += 1
			if _queue_index >= _capture_queue.size():
				_phase = Phase.DONE
			else:
				_prepare_current_job()
				_phase = Phase.WAIT_FRAMES
		Phase.DONE:
			set_process(false)
			_write_manifest()
			print("Parallax screenshot runner: wrote %d images to %s" % [_manifest.size(), _out_dir])
			get_tree().quit()


func _parse_args() -> void:
	var user_args := OS.get_cmdline_user_args()
	var biome_arg := "all"
	var scroll_arg := ""
	for arg in user_args:
		if arg.begins_with("--out-dir="):
			_out_dir = arg.substr("--out-dir=".length())
		elif arg.begins_with("--biome="):
			biome_arg = arg.substr("--biome=".length()).strip_edges().to_lower()
		elif arg.begins_with("--scroll="):
			scroll_arg = arg.substr("--scroll=".length())
		elif arg == "--with-window":
			_with_window = true

	if _out_dir.is_empty():
		_out_dir = ProjectSettings.globalize_path("res://screenshots")

	_biomes = _parse_biome_list(biome_arg)
	_scroll_samples = _parse_scroll_list(scroll_arg)


func _parse_biome_list(biome_arg: String) -> Array[String]:
	if biome_arg == "all":
		return DEFAULT_BIOMES.duplicate()

	var parsed: Array[String] = []
	for token in biome_arg.split(",", false):
		var biome_name := token.strip_edges().to_lower()
		if biome_name in DEFAULT_BIOMES:
			parsed.append(biome_name)

	return parsed if not parsed.is_empty() else DEFAULT_BIOMES.duplicate()


func _parse_scroll_list(scroll_arg: String) -> Array[float]:
	if scroll_arg.is_empty():
		return DEFAULT_SCROLL_SAMPLES.duplicate()

	var parsed: Array[float] = []
	for token in scroll_arg.split(",", false):
		var value := token.strip_edges().to_float()
		parsed.append(maxf(value, 0.0))

	return parsed if not parsed.is_empty() else DEFAULT_SCROLL_SAMPLES.duplicate()


func _ensure_out_dir() -> void:
	var err := DirAccess.make_dir_recursive_absolute(_out_dir)
	if err != OK:
		push_error("Failed to create output dir: %s (err %d)" % [_out_dir, err])


func _build_queue() -> void:
	_capture_queue.clear()
	for biome_name in _biomes:
		for scroll in _scroll_samples:
			_capture_queue.append({
				"biome": biome_name,
				"scroll": scroll,
			})


func _prepare_current_job() -> void:
	var job: Dictionary = _capture_queue[_queue_index]
	var biome_name: String = job.biome
	var scroll: float = job.scroll

	_parallax.set_biome(_biome_from_name(biome_name))
	_parallax.reset_scroll()
	if scroll > 0.0:
		_parallax.advance_scroll(scroll)


func _save_current_frame() -> void:
	var job: Dictionary = _capture_queue[_queue_index]
	var biome_name: String = job.biome
	var scroll: float = job.scroll

	var viewport_texture := _capture_viewport.get_texture()
	if viewport_texture == null:
		push_error("Root viewport returned no texture for biome=%s scroll=%s" % [biome_name, scroll])
		print("ERROR: Root viewport returned no texture for biome=%s scroll=%s" % [biome_name, scroll])
		return

	var image := viewport_texture.get_image()
	if image == null or image.is_empty():
		push_error("Capture viewport image empty for biome=%s scroll=%s" % [biome_name, scroll])
		return

	if image.get_width() != GROUND_W or image.get_height() != GROUND_H:
		push_warning(
			"Capture size %s expected %dx%d — check display scaling"
			% [image.get_size(), GROUND_W, GROUND_H]
		)

	var file_name := "parallax_%s_scroll_%d%s.png" % [
		biome_name,
		int(round(scroll)),
		"_window" if _with_window else "",
	]
	var file_path := _out_dir.path_join(file_name)
	var err := image.save_png(file_path)
	if err != OK:
		push_error("Failed to save screenshot: %s (err %d)" % [file_path, err])
		return

	_manifest.append({
		"file": file_name,
		"path": file_path,
		"biome": biome_name,
		"scroll": scroll,
		"width": GROUND_W,
		"height": GROUND_H,
		"with_window": _with_window,
	})
	print("Saved %s" % file_path)


func _biome_from_name(biome_name: String) -> ParallaxForest.Biome:
	match biome_name:
		"city":
			return ParallaxForest.Biome.CITY
		"ocean":
			return ParallaxForest.Biome.OCEAN
		_:
			return ParallaxForest.Biome.FOREST


func _write_manifest() -> void:
	var manifest_path := _out_dir.path_join(MANIFEST_NAME)
	var payload := {
		"captured_at_unix": Time.get_unix_time_from_system(),
		"ground_size": {"x": GROUND_W, "y": GROUND_H},
		"images": _manifest,
	}
	var file := FileAccess.open(manifest_path, FileAccess.WRITE)
	if file == null:
		push_error("Failed to write manifest: %s" % manifest_path)
		return
	file.store_string(JSON.stringify(payload, "\t"))
	file.close()
