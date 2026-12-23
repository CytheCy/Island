extends Node

const Terrain = preload("../production/terrain.gd")
@onready var game := get_parent()
@onready var cam: Camera3D = game.walker.eyes
var terrain := Terrain.new()
var world := Terrain.World.new()
var duration: float
var previous := 0
var frames: Array[float] = []
var elapsed := -5.0
var travel := 0.0
var next := 0
var draws := 0.0
var peak_jobs := 0
var slow := 0
var drawn := 0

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
	var args := OS.get_cmdline_user_args()
	var i := args.find("--production")
	world.distance = args[i+1].to_int()
	world.mesh_edge = args[i+2].to_int()
	duration = args[i+3].to_float()
	if "--tight" in args:
		world.band = 48
	if "--half" in args:
		get_viewport().scaling_3d_scale = 0.5
	print("DISPLAY ",DisplayServer.get_name(),game.resolution()," sync ",DisplayServer.window_get_vsync_mode()," baseline ",memory())
	game.remove_child(game.coast)
	game.panel.hide()
	get_tree().paused = false
	game.walker.position = terrain.spawn
	game.walker.set_physics_process(false)
	game.walker.set_process_unhandled_input(false)
	cam.top_level = true
	cam.far = world.distance*1.5
	terrain.setup(world,ProjectSettings.globalize_path("user://route.sqlite"))
	add_child(terrain)
	terrain.quality(1)
	var start := Time.get_ticks_msec()
	for j in 1800:
		await get_tree().physics_frame
		if game.floor_hit() and terrain.counts()[2]==0:
			break
	if not game.floor_hit():
		push_error("Missing spawn collider")
		get_tree().quit(1)
		return
	print("LOAD ",Time.get_ticks_msec()-start,terrain.counts(),terrain.volume.voxel_bounds)
	previous = Time.get_ticks_usec()


func _process(_delta: float) -> void:
	if not previous:
		return
	var now := Time.get_ticks_usec()
	var ms := (now-previous)*0.001
	previous = now
	elapsed += ms*0.001
	var t := elapsed
	var p := Vector3(80*sin(t*.21),52+18*sin(t*.28),80*cos(t*.21))
	if duration>=600:
		var a := t*.006
		p = Vector3(1650*sin(a),55+26*sin(a*4)+165*maxf(0,1-Vector2(1650*sin(a)-860,1280*sin(a*2)-780).length()/400),1280*sin(a*2))
	if t>=0:
		travel += cam.position.distance_to(p)
	cam.position = p
	cam.look_at(p+Vector3(sin(t*.31),-.52,cos(t*.31)))
	terrain.viewer.position = p
	if t>=next:
		print("TRACE ",next," m ",travel," RSS/HWM ",memory(),terrain.counts(),VoxelEngine.get_stats().memory_pools)
		print("DRIVER reported video bytes ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED))
		next += 10
	if t<0:
		return
	if frames.is_empty():
		drawn = Engine.get_frames_drawn()
	frames.append(ms)
	draws += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	peak_jobs = maxi(peak_jobs,terrain.counts()[2])
	if ms>33.33:
		slow += 1
		if ms>100:
			print("STALL ",ms," ms t=",t," jobs=",terrain.counts()[2])
	if t>=duration:
		previous = 0
		frames.sort()
		var n := frames.size()
		print("RESULT n=%d fps=%.2f median=%.2f p95=%.2f p99=%.2f max=%.2f slow=%d draws=%.1f jobs=%d m=%.1f" % [n,n/t,frames[ceili(n*.5)-1],frames[ceili(n*.95)-1],frames[ceili(n*.99)-1],frames[-1],slow,draws/n,peak_jobs,travel],memory())
		get_tree().quit(0 if Engine.get_frames_drawn()-drawn>=n-1 and draws>0 and "llvmpipe" not in RenderingServer.get_video_adapter_name().to_lower() else 1)
