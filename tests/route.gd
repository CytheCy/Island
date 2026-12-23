extends Node
## Measure real process-loop intervals, independent of Godot's filtered delta.
const Game = preload("../game/main.gd")
const LOOP := 15.0
const WARM := 5.0
@onready var game: Game = get_parent()
var camera := Camera3D.new()
var start: int
var previous: int
var first_frame: int
var primitives: int
var samples := PackedFloat64Array()


func _ready() -> void:
	var device := RenderingServer.get_video_adapter_name()
	var renderer := RenderingServer.get_current_rendering_method()
	var requested := OS.get_cmdline_user_args()[-1]
	if DisplayServer.get_name() == "headless" or renderer != requested or "llvmpipe" in device.to_lower():
		push_error("Renderer unavailable or software device: "+device)
		get_tree().quit(2)
		return
	game.panel.hide()
	add_child(camera)
	camera.fov = 72
	camera.far = 700
	camera.make_current()
	print("ROUTE ",renderer," ",device," ",DisplayServer.get_name()," ",game.resolution(),
		" vsync=",DisplayServer.window_get_vsync_mode()," warm=",WARM," seconds=",LOOP)
	start = Time.get_ticks_usec()


func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	var elapsed := (now-start)*0.000001
	var angle := TAU*elapsed/LOOP
	camera.position = Vector3(19*sin(angle),12+3*cos(angle),21+12*cos(angle))
	camera.look_at(Vector3(3*sin(angle),1,-3))
	if elapsed < WARM:
		return
	if previous == 0:
		first_frame = Engine.get_frames_drawn()
		primitives = int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	if previous != 0:
		samples.append((now-previous)*0.001)
	previous = now
	if elapsed >= WARM+LOOP and not samples.is_empty():
		var drawn := Engine.get_frames_drawn() - first_frame
		print("DRAWN ",drawn," primitives_at_start=",primitives," size=",game.resolution())
		if drawn < samples.size() or primitives <= 0 or camera != get_viewport().get_camera_3d():
			push_error("Incomplete render workload")
			get_tree().quit(2)
			return
		samples.sort()
		var total := 0.0
		for ms in samples:
			total += ms
		print("RESULT n=%d fps=%.2f mean_ms=%.2f p50=%.2f p95=%.2f p99=%.2f" % [
			samples.size(),1000*samples.size()/total,total/samples.size(),
			_percentile(0.5),_percentile(0.95),_percentile(0.99)])
		get_tree().quit()


func _percentile(q: float) -> float:
	return samples[ceili(samples.size()*q)-1]
