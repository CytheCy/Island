extends RefCounted
## Unit-length models along local X. Clockwise front faces, Y up.
const C = preload("catalog.gd")
var vertices := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var rng := RandomNumberGenerator.new()
var quality: int
var variant: int


func build(kind: int, shape: int, level: int) -> ArrayMesh:
	rng.seed = 3707+kind*101+shape
	quality = level
	variant = shape
	match kind:
		C.GRAVEL, C.SOIL, C.MOSS:
			var n := 5+shape if kind==C.GRAVEL else 4+shape
			for i in n:
				var a := i*2.4
				var d := .39*sqrt(float(i)/n)
				var size := rng.randf_range(.13,.24) if kind==C.GRAVEL else rng.randf_range(.34,.61)
				_lump(Vector3(cos(a)*d,0,sin(a)*d*.8),Vector3(1,.36 if kind==C.MOSS else .63,.84)*size,4+level,kind!=C.GRAVEL)
		C.CHIP, C.WORN, C.SHELL:
			if shape==2 and kind==C.SHELL:
				_spiral()
			else:
				_valve(kind)
		C.DRIFT, C.TWIG, C.BARK, C.DUFF:
			var r: float = {C.DRIFT:.077,C.TWIG:.031,C.BARK:.042,C.DUFF:.058}[kind]
			_stem(Vector3(-.49,r*.72,0),Vector3(.5,r*.46,.07),r,4. if kind==C.BARK else 1.)
			if shape!=0 and kind!=C.BARK:
				_stem(Vector3(.06,r*.55,.04+.055*(variant-1)),Vector3(.29,r*1.3,-.23),r*.51,1.)
		C.LEAF, C.NEEDLES:
			for j in (7+shape if kind==C.NEEDLES else 1):
				_leaf(kind==C.NEEDLES)
		C.CONE:
			_cone()
		_:
			var rounded := kind in [C.PEBBLE,C.FLAT] or (kind==C.ANGULAR and shape==1)
			var h: float = [.6,.32,.73,.41,.84][kind] if kind<=C.EMBEDDED else .34
			var sides := (7 if rounded else 4)+level*2+shape%2
			_lump(Vector3.ZERO,Vector3(1,h,.54+shape*.17),sides,rounded)
			if kind==C.SHARD and shape!=1:
				_lump(Vector3(.028,.125,.034),Vector3(.91,.19,.57),sides,false)
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	return mesh


func _face(a: Vector3, b: Vector3, c: Vector3, outward: Vector3, value := 1., smooth := false) -> void:
	var normal := (c-a).cross(b-a).normalized()
	if normal.dot(outward)<0:
		var swap := c
		c = b
		b = swap
		normal = -normal
	var shade := value*rng.randf_range(.94,1.)
	for p: Vector3 in [a,b,c]:
		vertices.append(p)
		normals.append(normal.lerp(p.normalized(),.48).normalized() if smooth else normal)
		var v := shade*lerpf(.59,1.,smoothstep(-.08,.14,p.y))
		colors.append(Color(v,v,v))


func _quad(a: Vector3,b: Vector3,c: Vector3,d: Vector3,n: Vector3,v := 1.,smooth := false) -> void:
	_face(a,b,c,n,v,smooth)
	_face(c,d,a,n,v,smooth)


func _lump(o: Vector3, size: Vector3, sides: int, rounded: bool) -> void:
	var rings := []
	var tiers := 3 if rounded and quality>0 and size.x>.7 else 2
	for j in tiers:
		var row := PackedVector3Array()
		for i in sides:
			var a := TAU*(i+rng.randf_range(-.16,.16)+.17*j)/sides
			var r := rng.randf_range(.44,.54) if rounded else rng.randf_range(.34,.61)
			var y := -.09+j*(.42/(tiers-1))+rng.randf_range(-.058,.058)
			if j==tiers-1:
				r *= .66 if rounded else .79
			row.append(o+Vector3(cos(a)*r,y,sin(a)*r)*size)
		rings.append(row)
	var top := o+Vector3(rng.randf_range(-.14,.14),.47,.04)*size
	for i in sides:
		var k := (i+1)%sides
		var soften := rounded and size.x>.7
		for j in tiers-1:
			var row: PackedVector3Array = rings[j]
			_quad(row[i],row[k],rings[j+1][k],rings[j+1][i],(row[i]+row[k])*.5-o,.95,soften)
		_face(rings[-1][i],rings[-1][k],top,Vector3.UP,1.,soften)
		_face(rings[0][i],rings[0][k],o-Vector3.UP*size.y*.32,Vector3.DOWN)


func _valve(kind: int) -> void:
	var ribs := 10+quality*8
	var arch := .24 if variant==0 else .19
	var width := .28 if variant==1 else .47
	var open := kind==C.WORN or (kind==C.CHIP and variant==1)
	var last := PackedVector3Array()
	for i in ribs+1:
		var a := lerpf(-PI*.5,PI*.5,float(i)/ribs)
		var reach := rng.randf_range(.59,1.) if kind!=C.SHELL else 1.
		var row := PackedVector3Array()
		for j in 4:
			var t := j/3.*reach
			var x := -.44+t*(.56+.43*cos(a))
			var z := sin(a)*width*t*(1.33-.33*t)
			var y := .026+arch*sin(t*PI)*cos(a)+.032*(i%2)*t
			if open:
				y = .013+arch*(t*t+.6*absf(sin(a)))*t
			row.append(Vector3(x,y,z))
		if i:
			var tone := .87+.12*(i%2)
			_face(row[0],row[1],last[1],Vector3.UP,tone)
			for j in range(1,3):
				_quad(last[j],row[j],row[j+1],last[j+1],Vector3.UP,tone)
			_quad(last[3],row[3],row[3]-Vector3.UP*.049,last[3]-Vector3.UP*.049,Vector3.RIGHT,.84)
		last = row


func _spiral() -> void:
	var last := PackedVector3Array()
	var steps := 19+quality*6
	for i in steps+1:
		var t := float(i)/steps
		var a := t*TAU*2.35
		var dir := Vector3(cos(a),0,sin(a))
		var o := dir*(.03+.285*t*t)+Vector3.UP*(.45-.26*t)
		var row := PackedVector3Array()
		for j in 6:
			var b := TAU*j/6
			row.append(o+(dir*cos(b)+Vector3.UP*sin(b))*(.043+.17*t))
		if i:
			for j in 6:
				_quad(last[j-1],row[j-1],row[j],last[j],row[j]-o,.84+.15*(i%2))
		last = row


func _stem(a: Vector3, b: Vector3, radius: float, width: float) -> void:
	var last := PackedVector3Array()
	var axis := (b-a).normalized()
	var side := axis.cross(Vector3.UP)
	var sides := 5+quality*2
	for i in 4:
		var o := a.lerp(b,i/3.)+side*sin(i*PI/3.)*(variant-1)*.064
		var row := PackedVector3Array()
		for j in sides:
			var angle := TAU*j/sides
			row.append(o+(side*width*cos(angle)+Vector3.UP*sin(angle))*radius*(1.-i*.14)+axis*rng.randf_range(-.03,.03))
		for j in sides:
			if i:
				_quad(last[j-1],last[j],row[j],row[j-1],row[j]-o,.71+.27*(j%2))
			if i==0 or i==3:
				_face(row[j],row[j-1],o,axis if i else -axis,1.14)
		last = row


func _leaf(needle: bool) -> void:
	var angle := rng.randf_range(-1.1,1.1) if needle else 0.
	var x := Vector3(cos(angle),0,sin(angle))
	var z := x.cross(Vector3.UP)
	var o := z*rng.randf_range(-.27,.27) if needle else Vector3.ZERO
	var count := 2 if needle else 6+quality*2
	var last := PackedVector3Array()
	for i in count+1:
		var t := i/float(count)
		var w := .004+sin(t*PI)*(.024 if needle else (.16+.08*variant)*(.7+.3*(i%2)))
		var mid := o+x*(t-.5)+Vector3.UP*(.004+.043*t*t)
		if not needle and i:
			_quad(last[1]-z*.009,last[1]+z*.009,mid+z*.009,mid-z*.009,Vector3.UP,1.16)
		var row := PackedVector3Array([mid-z*w+Vector3.UP*w*.3,mid-Vector3.UP*.003,mid+z*w+Vector3.UP*w*.17])
		if i:
			for j in 2:
				_quad(last[j],last[j+1],row[j+1],row[j],Vector3.UP,.82+j*.17)
		last = row


func _cone() -> void:
	_lump(Vector3(0,.16,0),Vector3(.91,.42,.4),7,true)
	for i in 6+quality:
		var t := i/float(5+quality)
		var o := Vector3(t*.78-.4,.21,0)
		for j in 7:
			var a := (j+i*.5)*TAU/7.
			var dir := Vector3(0,cos(a),sin(a))
			var edge := dir.cross(Vector3.RIGHT)*.086
			var p := o+dir*(.1+.081*sin(t*PI))
			_face(p-edge,p+edge,p+dir*.08+Vector3.RIGHT*.135,dir,.8+.2*(i%2))
