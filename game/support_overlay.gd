extends Control
## Optional heading-up strip. A marker beyond the verified prefix only
## describes its own column, never the intervening terrain.
const Readiness = preload("../production/readiness.gd")
const COLUMN := 16.5
const ORIGIN := 23.
const COLORS := [Color("86dd99"),Color("ec9072"),Color("f56250"),Color("69caff"),
	Color("f6cd71"),Color("e7a2ff"),Color("899299")]
var samples: Array[int] = []
var verified := 0.
var stop := 0.
var text := ""
var last := 0
var intervals: Array[float] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(16,164)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),true)


func _exit_tree() -> void:
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(),false)


func _process(_delta: float) -> void:
	if not is_visible_in_tree():
		return
	var now := Time.get_ticks_usec()
	if last:
		intervals.append((now-last)*.001)
		if intervals.size()>120:
			intervals.pop_front()
	last = now


func refresh(land: Node, quality: int) -> void:
	var player: CharacterBody3D = land.player
	var velocity := player.velocity.slide(Vector3.UP)
	var forward := velocity.normalized() if velocity.length()>.1 else -player.basis.z
	var query := Readiness.new(land)
	var result := query.corridor(player.position,forward,24.,true)
	verified = result.meters
	stop = query.stopping(velocity.length(),result.grade)
	samples.clear()
	var y := player.position.y
	for i in 25:
		var p := player.position+forward*i
		p.y = y
		var check := query.station(p,true,1.5)
		samples.append(check.state)
		if check.has("point"):
			y = check.point.y
	var jobs: Dictionary = VoxelEngine.get_stats().tasks
	var times := intervals.duplicate()
	times.sort()
	text = "%s   %.1f km/h   stop %.1f m\nVerified %.2f m   terrain limit %.1f km/h\n%s   native queue %d   main %d"%[
		["Low","Medium","High"][quality],velocity.length()*3.6,stop,verified,result.limit*3.6,
		Readiness.LABELS[result.state],land.counts()[2],jobs.main_thread]
	var rid := get_viewport().get_viewport_rid()
	var gpu := RenderingServer.viewport_get_measured_render_time_gpu(rid)
	var cpu := RenderingServer.viewport_get_measured_render_time_cpu(rid)
	text += "\np95 %.2f ms   physics %.2f ms"%[
		times[ceili(times.size()*.95)-1] if times else 0.,Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000.]
	text += "\nRender CPU %s   GPU %s"%["%.2f ms"%cpu if cpu>0 else "n/a","%.2f ms"%gpu if gpu>0 else "n/a"]
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(0,0,444,234),Color("10232bed"))
	draw_multiline_string(ThemeDB.fallback_font,Vector2(14,22),text,HORIZONTAL_ALIGNMENT_LEFT,-1,16)
	draw_set_transform(Vector2(0,26))
	draw_string(ThemeDB.fallback_font,Vector2(14,109),"Player     →     requested corridor     →     24 m")
	for i in samples.size():
		draw_rect(Rect2(ORIGIN-7.+COLUMN*i,120,14,14),COLORS[samples[i]])
	draw_circle(Vector2(ORIGIN,127),5.,Color.WHITE)
	draw_line(Vector2(ORIGIN,141),Vector2(ORIGIN+COLUMN*verified,141),COLORS[0],4.)
	var x := ORIGIN+COLUMN*minf(24.,stop)
	draw_line(Vector2(x,115),Vector2(x,146),Color.WHITE,2.)
	draw_string(ThemeDB.fallback_font,Vector2(14,166),"Bar verified   | stop   gold data   violet collision")
	draw_string(ThemeDB.fallback_font,Vector2(14,190),"Red gap   peach obstacle   blue water   grey unknown")
