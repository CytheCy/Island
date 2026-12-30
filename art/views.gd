extends RefCounted
## Camera, aim, streaming center. Only read the accepted plan and original surface.
var sites := {}
var excavation: Vector3


func _init(terrain: Node) -> void:
	var plan: RefCounted = terrain.config.plan
	var index: int = plan.access.primary if plan.version==4 else 0
	var port: Vector3 = plan.sites[index]
	var sea: Vector2 = plan.harbors[index].water
	var bay := Vector3(sea.x,0,sea.y)
	var views: Dictionary = plan.views if plan.version>=2 else {}
	var peak: Vector3 = plan.info.summit
	var beach := -1
	var hillside := -1
	var dryness := -INF
	for i in plan.heights.size():
		if plan.land[i]!=1:
			continue
		if plan.distance[i]<14 and (beach<0 or plan.grade[i]<plan.grade[beach]):
			beach = i
		if plan.heights[i]<14 or plan.grade[i]>.56:
			continue
		var grade: Vector2 = _gradient(plan,i)
		if grade.length()<.14 or grade.length()>.46:
			continue
		var score: float = -grade.dot(Vector2(.61,.79))
		if plan.version>=3:
			score -= plan.moisture[i]/255.
		if score>dryness:
			dryness = score
			hillside = i
	var meadow: Vector3 = views.get("Meadow",port)
	var eye := _eye(terrain,meadow)
	excavation = eye-Vector3.UP*1.68
	sites["Close"] = [eye,eye+Vector3(.35,-.78,-1.),eye]
	sites["Meadow"] = [eye,eye+Vector3(.7,-.16,-1.),eye]
	var shore := _eye(terrain,port)
	sites["Shore"] = [shore,bay,shore]
	var harbor := bay+(bay-port)*.48+Vector3.UP*92.
	sites["Harbor"] = [harbor,port,port]
	_frame(plan,"Summit",peak,8.,views.get("Valley",port))
	_frame(plan,"Cliff",plan.info.cliff,72.)
	_frame(plan,"Rock",plan.info.cliff,21.)
	if beach>=0:
		_frame(plan,"Beach",_site(plan,beach),22.)
	if hillside>=0:
		_frame(plan,"Dry",_site(plan,hillside),36.)
	for label: String in ["Valley","Wetland","Pond","Creek","Ridge"]:
		if views.has(label) and (label!="Wetland" or plan.version!=4 or plan.access.wet):
			_frame(plan,label,views[label],{"Valley":170.,"Pond":85.,"Creek":12.}.get(label,76.))
	sites["Overview"] = [Vector3(0,2990,100),Vector3.ZERO,Vector3.ZERO]
	sites["Excavation"] = [excavation+Vector3(.4,1.8,2.9),excavation-Vector3.UP*2.,excavation]


func _eye(terrain: Node, point: Vector3) -> Vector3:
	return Vector3(point.x,terrain.queries.elevation(Vector2(point.x,point.z),true)+1.68,point.z)


func _site(plan: RefCounted, index: int) -> Vector3:
	var xz: Vector2 = plan.point(index)
	return Vector3(xz.x,plan.heights[index]+1.,xz.y)


func _frame(plan: RefCounted, label: String, site: Vector3, radius: float, aim := Vector3.INF) -> void:
	var p := Vector2(site.x,site.z)
	var dir: Vector2 = -_gradient(plan,plan.index(p)).normalized()
	if not dir.length():
		dir = p.normalized()
	var pos := p+dir*radius
	var h := maxf(plan.heights[plan.index(pos)],site.y)+radius*.48
	sites[label] = [Vector3(pos.x,h,pos.y),site if aim==Vector3.INF else aim,site]


func place(label: String, camera: Camera3D, terrain: Node) -> void:
	var pose: Array = sites[label]
	camera.position = pose[0]
	camera.look_at(pose[1])
	camera.near = 50. if label=="Overview" else .06
	camera.far = 6200. if label=="Overview" else 1536.
	terrain.viewer.position = pose[2]
	var wide := label=="Overview"
	terrain.viewer.view_distance = 2048 if wide else terrain.config.distance
	terrain.volume.view_distance = terrain.viewer.view_distance*2
	terrain.waves.set_shader_parameter("horizon",10000. if wide else 1370.)


func _gradient(plan: RefCounted, i: int) -> Vector2:
	return Vector2(plan.heights[i+1]-plan.heights[i-1],plan.heights[i+512]-plan.heights[i-512])/16.
