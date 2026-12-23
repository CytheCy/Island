extends Node

@onready var game := get_parent()
@onready var walker: CharacterBody3D = game.walker
@onready var cam: Camera3D = walker.eyes
var lab: Node
var args := OS.get_cmdline_user_args()
var frames: Array[float] = []
var draws := 0.0
var primitives := 0.0
var baseline: int
var elapsed := 0.0
var warm := 10.0
var duration := 15.0
var previous := 0
var running := false
var next := 0
var drawn_at_start := 0
var over_budget := 0
var stalled := 0
var first_quiet := false
var style: int
var distance: int


func temperature() -> String:
	var path := "/sys/class/thermal/thermal_zone9/"
	if FileAccess.file_exists(path+"type") and FileAccess.open(path+"type",FileAccess.READ).get_line()=="x86_pkg_temp":
		return FileAccess.open(path+"temp",FileAccess.READ).get_line()
	return "n/a"


func memory() -> Vector2i:
	var file := FileAccess.open("/proc/self/status",FileAccess.READ)
	var result := Vector2i.ZERO
	while not file.eof_reached():
		var line := file.get_line()
		if line.begins_with("VmRSS:"):
			result.x = line.to_int()
		if line.begins_with("VmHWM:"):
			result.y = line.to_int()
	return result


func _ready() -> void:
	await get_tree().process_frame
	var i := args.find("--lab")
	style = args[i+1].to_int()
	distance = args[i+2].to_int()
	duration = args[i+3].to_float()
	if DisplayServer.get_name()=="headless" or "llvmpipe" in RenderingServer.get_video_adapter_name().to_lower():
		get_tree().quit(2)
		return
	if "--half" in args:
		get_viewport().scaling_3d_scale = 0.5
	baseline = memory().x
	game.launch(style,155,distance,"--bare" not in args)
	lab = game.lab
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	print("STREAM ", "octree" if "--octree" in args else "clipbox" if style!=1 else "fixed")
	print("LAB ",style," ",distance," ",RenderingServer.get_current_rendering_method()," ",DisplayServer.get_name()," ",DisplayServer.window_get_vsync_mode()," ",game.resolution()," baselineKiB ",baseline)
	while game.loading:
		await get_tree().physics_frame
	print("MOVABLE ms ",Time.get_ticks_msec()-lab.started," ",lab.counts())
	walker.set_physics_process(false)
	walker.set_process_unhandled_input(false)
	game.controls.hud.hide()
	walker.rotation = Vector3.ZERO
	cam.top_level = true
	cam.far = maxf(cam.far,distance*1.15)
	if "--gallery" in args:
		await gallery()
		get_tree().quit()
		return
	previous = Time.get_ticks_usec()
	running = true


func _process(_delta: float) -> void:
	if not running:
		return
	var now := Time.get_ticks_usec()
	var ms := (now-previous)*0.001
	previous = now
	elapsed += ms/1000
	var t := elapsed-warm
	if not first_quiet and lab.counts()[2]==0:
		print("FIRST_ZERO_JOBS ms ",Time.get_ticks_msec()-lab.started)
		first_quiet = true
	var a := TAU*t/30.0
	cam.position = Vector3(80*sin(a),42+15*sin(a+0.4),42*cos(a)-8)
	cam.look_at(Vector3(14,8,-14))
	lab.viewer.position = cam.position
	if elapsed>=next:
		print("TRACE ",next," RSS/HWM KiB ",memory()," mesh/data/jobs/pool ",lab.counts()," package_mC ",temperature())
		next += 10
	if t<0:
		return
	if frames.is_empty():
		drawn_at_start = Engine.get_frames_drawn()
	if ms>33.33:
		over_budget += 1
	if ms>100:
		stalled += 1
		print("STALL ms ",ms," route_s ",t," counts ",lab.counts())
	frames.append(ms)
	draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	primitives += Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
	if t>=duration:
		frames.sort()
		var n := frames.size()
		var drawn := Engine.get_frames_drawn()-drawn_at_start
		print("END RSS/HWM ",memory()," frames>33.33 ",over_budget," frames>100 ",stalled)
		if drawn<n-1 or primitives<=0 or get_viewport().get_camera_3d()!=cam:
			push_error("Render validation failed")
			get_tree().quit(2)
			return
		var total: float = frames.reduce(func(x: float,y: float)->float: return x+y)
		print("RESULT n=%d fps=%.2f p50=%.2f p95=%.2f p99=%.2f max=%.2f draws=%.0f prim=%.0f" % [
			n,1000*n/total,frames[ceili(n*.5)-1],frames[ceili(n*.95)-1],
			frames[ceili(n*.99)-1],frames[-1],draws/n,primitives/n])
		running = false
		get_tree().quit()


func gallery() -> void:
	var views := preload("../lab/views.gd").VIEWS
	for key: String in views:
		cam.position = views[key][0]
		cam.look_at(views[key][1])
		lab.viewer.position = cam.position
		await get_tree().create_timer(1.3).timeout
		for i in 300:
			if lab.counts()[2]==0:
				break
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var path := "res://benchmarks/comparison/%d-%s.png" % [style,key]
		print(path," ",lab.counts())
		if get_viewport().get_texture().get_image().save_png(path)!=OK:
			push_error("Capture failed")
