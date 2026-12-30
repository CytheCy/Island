extends CharacterBody3D

@onready var eyes: Camera3D = $Eyes
var sensitivity := 0.12
var terrain: Node
var spawn: Vector3
var recovery_y := -0.85


func _ready() -> void:
	var keys := {&"west": KEY_A, &"east": KEY_D, &"north": KEY_W,
		&"south": KEY_S, &"jump": KEY_SPACE, &"sprint": KEY_SHIFT}
	for action: StringName in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var key := InputEventKey.new()
			key.physical_keycode = keys[action]
			InputMap.action_add_event(action, key)


func reset() -> void:
	position = spawn
	velocity = Vector3.ZERO
	rotation.y = 0.0
	eyes.rotation.x = -0.19


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look(event.screen_relative)


func look(offset: Vector2) -> void:
	rotate_y(-deg_to_rad(offset.x * sensitivity))
	eyes.rotation.x = clampf(eyes.rotation.x - deg_to_rad(offset.y * sensitivity), -1.5, 1.5)


func _physics_process(delta: float) -> void:
	var axes := Input.get_vector("west", "east", "north", "south")
	var speed := 7.0 if Input.is_action_pressed("sprint") else 4.0
	if terrain and terrain.freshwater:
		var water: Dictionary = terrain.freshwater.immersion(position,eyes.global_position)
		if water.camera or (water.body and water.water_surface-position.y>1.32):
			terrain.message = "Deep freshwater · Returning to shore"
			terrain.relocate(terrain.locations[0])
			return
		if water.feet:
			speed *= .48 if water.body else .76
	var wish := basis * Vector3(axes.x, 0, axes.y) * speed
	var step := (26.0 if is_on_floor() else 8.0) * delta
	velocity.x = move_toward(velocity.x, wish.x, step)
	velocity.z = move_toward(velocity.z, wish.z, step)
	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = 6.2
	else:
		velocity.y -= 18.0 * delta
	if terrain:
		var next := position+velocity*delta
		if not terrain.can_move(next):
			velocity = Vector3.ZERO
			if not terrain.config.bounds.grow(-.5).has_point(next):
				terrain.relocate(terrain.locations[0])
			return
		eyes.position.y = move_toward(eyes.position.y,1.65,delta*2)
		if is_on_floor() and velocity.y<=0:
			_step_up(Vector3(velocity.x,0,velocity.z)*delta)
	move_and_slide()
	if not terrain and position.y < recovery_y:
		reset()


func _step_up(motion: Vector3) -> void:
	var wall := KinematicCollision3D.new()
	if motion.is_zero_approx() or not test_move(global_transform,motion,wall) or wall.get_angle()<=floor_max_angle:
		return
	var up := Vector3.UP*.32
	var lifted := global_transform.translated(up)
	if test_move(global_transform,up) or test_move(lifted,motion):
		return
	var ground := KinematicCollision3D.new()
	if test_move(lifted.translated(motion),-up,ground) and ground.get_angle()<=floor_max_angle:
		var rise := up.y+ground.get_travel().y
		if rise>.01:
			position.y += rise
			eyes.position.y = maxf(1.35,eyes.position.y-rise)
