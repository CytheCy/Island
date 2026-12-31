extends Control

const Plan = preload("../island/plan.gd")
var plan: Plan
var texture: ImageTexture
var relief: SubViewport
var zoom := 1.
var pan := Vector2.ZERO
var overlay := 0
var site := 0


func display(value: Plan, start: int, mode: int) -> void:
	if value!=plan:
		zoom = 1.
		pan = Vector2.ZERO
	plan = value
	site = start
	overlay = mode
	if relief:
		relief.queue_free()
		relief = null
	if mode==23:
		relief = preload("relief.gd").new()
		add_child(relief)
		relief.setup(plan)
	else:
		texture = ImageTexture.create_from_image(plan.render(mode) if mode else plan.chart)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("153b48"))
	if relief:
		draw_texture_rect(relief.get_texture(),Rect2(Vector2.ZERO,size),false)
		return
	if not texture:
		return
	var edge := size.x*zoom
	var origin := size*.5+pan-Vector2.ONE*edge*.5
	var area := Rect2(origin,Vector2.ONE*edge)
	draw_texture_rect(texture,area,false)
	draw_rect(area,Color("b1d7c3"),false,2.)
	for i in plan.harbors.size():
		var c := plan.harbors[i]
		var p: Vector2 = size*.5+pan+c.shore*edge/4096.
		if overlay==22 and plan.version>=4:
			draw_circle(p,11,Color("80dfad") if plan.access.terraces[i]>=6400 else Color("bc876e"))
		if overlay:
			draw_line(p,size*.5+pan+c.water*edge/4096.,Color.WHITE,2.)
		draw_circle(p,9 if i==site else 4,Color("112f35"))
		draw_circle(p,6 if i==site else 2,Color("ffce75") if i==site else Color.WHITE)
	if overlay==21 and plan.version>=4:
		for path: Dictionary in plan.access.routes.values():
			var points := PackedVector2Array()
			for k: int in path.cells:
				points.append(size*.5+pan+Plan.point(k)*edge/4096.)
			if points.size()>1:
				draw_polyline(points,Color("fff2c7"),1.5,true)
	var font := ThemeDB.fallback_font
	draw_string(font,Vector2(size.x-32,30),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,17)
	draw_line(Vector2(size.x-26,55),Vector2(size.x-26,36),Color.WHITE,2.)
	draw_line(Vector2(size.x-32,44),Vector2(size.x-26,36),Color.WHITE,2.)
	draw_line(Vector2(size.x-20,44),Vector2(size.x-26,36),Color.WHITE,2.)
	var m := 1000 if zoom<1.5 else (500 if zoom<3 else 200)
	draw_string(font,Vector2(18,size.y-28),"%d m"%m,HORIZONTAL_ALIGNMENT_LEFT,-1,15)
	draw_line(Vector2(18,size.y-18),Vector2(18+m*edge/4096.,size.y-18),Color.WHITE,3.)


func _gui_input(event: InputEvent) -> void:
	if not plan:
		return
	if relief:
		relief.navigate(event)
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_LEFT:
			var p: Vector2 = (event.position-size*.5-pan)*4096./(size.x*zoom)
			var best := 26.*4096./(size.x*zoom)
			for i in plan.harbors.size():
				var d := p.distance_to(plan.harbors[i].shore)
				if d<best:
					site = i
					best = d
		elif event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			var old := zoom
			zoom = clampf(zoom*(1.25 if event.button_index==MOUSE_BUTTON_WHEEL_UP else .8),1,5)
			pan += (event.position-size*.5-pan)*(1.-zoom/old)
	elif event is InputEventMouseMotion and event.button_mask&(MOUSE_BUTTON_MASK_RIGHT|MOUSE_BUTTON_MASK_MIDDLE):
		pan += event.relative
	var limit := size*(zoom-1.)*.5
	pan = pan.clamp(-limit,limit)
	queue_redraw()
