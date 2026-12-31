extends SceneTree
const Forms = preload("../art/rocks/forms.gd")

func _initialize() -> void:
	var shapes := {}
	for key in Forms.NAMES.size()*Forms.VARIANTS:
		for lod in 3:
			var form := Forms.new()
			var mesh := form.build(key,lod)
			var points := form.vertices
			var other := Forms.new()
			other.build(key,lod)
			assert(points==other.vertices)
			assert(not shapes.has(hash(points)))
			shapes[hash(points)] = true
			assert(mesh.get_aabb().position.y<0 and mesh.get_aabb().end.y>0.)
			for i in range(0,points.size(),3):
				var n := (points[i+2]-points[i]).cross(points[i+1]-points[i])
				assert(n.is_finite() and n.length()>1.e-7)
				assert(form.normals[i].is_normalized() and n.dot(form.normals[i])>0.)
	print("FORMS PASS ",shapes.size())
	quit()
