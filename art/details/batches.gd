extends Node3D
## Dense slots per shared variant. Removing one slot moves only the last item.
const C = preload("catalog.gd")
const Forms = preload("forms.gd")
var buckets := {}
var material := ShaderMaterial.new()
var geometry := 1
var shadows := 0
var active := 0
var capacity := 0


func _init() -> void:
	material.shader = preload("detail.gdshader")


func _bucket(key: int) -> Dictionary:
	if buckets.has(key):
		return buckets[key]
	var kind := floori(float(key)/C.VARIANTS)
	var node := MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = Forms.new().build(kind,key%C.VARIANTS,geometry)
	node.multimesh = mm
	node.material_override = material
	if shadows==0 or (shadows==1 and kind not in [C.EMBEDDED,C.DRIFT,C.FLAT,C.ANGULAR]):
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	buckets[key] = {"mm":mm,"items":[]}
	return buckets[key]


static func _write(mm: MultiMesh, item: Dictionary) -> void:
	mm.set_instance_transform(item.index,item.transform)
	mm.set_instance_color(item.index,item.color)
	mm.set_instance_custom_data(item.index,Color(item.reach,0,0,0))


func insert(item: Dictionary) -> void:
	var bucket := _bucket(item.key)
	var mm: MultiMesh = bucket.mm
	var items: Array = bucket.items
	if items.size()==mm.instance_count:
		var next := maxi(8,items.size()*2)
		capacity += next-items.size()
		mm.instance_count = next
		for old: Dictionary in items:
			_write(mm,old)
	item.index = items.size()
	items.append(item)
	_write(mm,item)
	mm.visible_instance_count = items.size()
	active += 1


func release(item: Dictionary) -> void:
	var bucket: Dictionary = buckets[item.key]
	var items: Array = bucket.items
	var last: Dictionary = items.pop_back()
	if item.index<items.size():
		last.index = item.index
		items[item.index] = last
		_write(bucket.mm,last)
	bucket.mm.visible_instance_count = items.size()
	active -= 1


func reset() -> void:
	for child in get_children():
		child.free()
	buckets.clear()
	capacity = 0
	active = 0
