extends RefCounted
## Single-viewer demand experiment only. Never moves the subject.
const Readiness = preload("../../production/readiness.gd")
var latency := .25
var lead := 0.
var previous := Vector3.ZERO
var query: Readiness


func _init(terrain: Node) -> void:
	query = Readiness.new(terrain)


func request(p: Vector3, velocity: Vector3, grade: float, dt: float, jobs: int) -> Vector3:
	var speed := velocity.length()
	var direction := velocity.normalized()
	var acceleration := clampf((speed-previous.length())/maxf(dt,.001),-6.,3.)
	var turn := previous.dot(direction)<previous.length()*.7
	previous = velocity
	if turn or speed<1. or not query.terrain.can_move(p):
		lead = 0.
		return p
	# Native LOD0 extends at least 32 m before alignment. Reserve 20 m
	# around the subject. At high pressure stop expanding the request.
	var delay := clampf(latency,.05,.8)
	var future := maxf(0.,speed+acceleration*delay)
	var radius: float = query.terrain.config.band*.5
	var needed := query.stopping(future,grade)+speed*(delay+query.reaction)+3.
	var target := clampf(needed-radius,0.,12.)
	if jobs>2000:
		target = minf(target,lead)
	lead = move_toward(lead,target,dt*24.)
	return p+direction*lead
