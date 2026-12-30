extends RefCounted
## Compose a curved spine, oblique limbs and negative ellipses on a scratch grid.
const N := 192
var field := PackedFloat32Array()
var angle: float
var controls: Array
var factor: float
var center: Vector2
var rng := RandomNumberGenerator.new()


func oval(p: Vector2, a: float, length: float, radius: float, cut := false) -> void:
	var u := Vector2.from_angle(a)
	var v := u.orthogonal()
	var extent := u.abs()*length+v.abs()*radius+Vector2.ONE*5
	for y in range(maxi(0,int(p.y-extent.y)),mini(N,ceili(p.y+extent.y))):
		for x in range(maxi(0,int(p.x-extent.x)),mini(N,ceili(p.x+extent.x))):
			var delta := Vector2(x,y)-p
			var d := (1.0-Vector2(delta.dot(u)/length,delta.dot(v)/radius).length())*minf(length,radius)
			var i := y*N+x
			field[i] = minf(field[i],-d) if cut else maxf(field[i],d)


func compose(seed_value: int, settings: Array, target: float) -> bool:
	rng.seed = seed_value
	field.resize(N*N)
	field.fill(-4)
	angle = rng.randf_range(-PI,PI)
	var bend := rng.randf_range(-1.15,1.15)
	var reach := 22.+16.*float(settings[0])
	var width := 34.-12.*float(settings[0])
	var taper := rng.randf_range(-.42,.42)
	if controls:
		angle = (float(controls[0])-.5)*TAU
		bend *= .38+float(controls[2])
		taper = signf(taper)*(.04+.45*float(controls[1]))
		reach += 4.*(float(settings[0])-.5)
	var spine: Array[Vector2] = []
	var radii: Array[float] = []
	for j in 7:
		var t := (j-3)/3.
		var p := Vector2(t*reach,bend*reach*(t*t-.5)*.69+rng.randf_range(-4,4))
		p = Vector2(96,96)+p.rotated(angle)
		var r := width*rng.randf_range(.61,1.15)*(1.+t*taper)
		spine.append(p)
		radii.append(r)
		oval(p,angle+t*bend,rng.randf_range(17,27),r)
	for j in 3+roundi(settings[3]*10):
		var k := rng.randi_range(0,6)
		var a := angle+rng.randf_range(.45,2.69)*(-1 if rng.randf()<.5 else 1)
		var size := radii[k]*.5+rng.randf_range(6,22)
		if controls and j==0:
			size *= 1.+.36*float(settings[3])
		oval(spine[k]+Vector2.from_angle(a)*size*.8,a,size,rng.randf_range(5,15))
	for j in 2+roundi(settings[2]*9):
		var k := rng.randi_range(0,6)
		var a := angle+rng.randf_range(.7,2.44)*(-1 if rng.randf()<.5 else 1)
		var p := spine[k]+Vector2.from_angle(a)*(radii[k]+rng.randf_range(0,10))
		if controls and j==0:
			var inlet := float(settings[2])*float(controls[3])
			oval(p,a,18.+16.*inlet,5.+4.*inlet,true)
		oval(p,a+rng.randf_range(-.75,.75),rng.randf_range(11,24),rng.randf_range(4,12),true)
	var low := Vector2(N,N)
	var high := Vector2.ZERO
	var count := 0
	for i in field.size():
		if field[i]>0:
			var p := Vector2(i%N,floori(float(i)/N))
			low = low.min(p)
			high = high.max(p)
			count += 1
	if (low.x<3 or low.y<3 or high.x>N-4 or high.y>N-4):
		return false
	center = (low+high)*.5
	factor = sqrt(target/maxi(count,1))
	return (high-low).length_squared()>0 and maxf(high.x-low.x,high.y-low.y)*factor<3750


func raster(settings: Array, coast_seed: int, rocks_seed: int) -> PackedByteArray:
	var mask := PackedByteArray()
	mask.resize(512*512)
	var noise := FastNoiseLite.new()
	noise.seed = coast_seed
	noise.frequency = .0018+.0022*float(controls[2]) if controls else .0029
	noise.fractal_octaves = 4
	noise.fractal_gain = .47
	var amplitude := 44.+float(settings[1])*118.
	for y in range(5,507):
		for x in range(5,507):
			var u := (x-256)*8.
			var v := (y-256)*8.
			var s := center.x+u/factor
			var t := center.y+v/factor
			var ix := floori(s)
			var iy := floori(t)
			if ix<0 or iy<0 or ix>=N-1 or iy>=N-1:
				continue
			var i := iy*N+ix
			var d := lerpf(lerpf(field[i],field[i+1],s-ix),lerpf(field[i+N],field[i+N+1],s-ix),t-iy)*factor
			if absf(d)<amplitude:
				d += noise.get_noise_2d(u,v)*minf(amplitude,3.6*factor)
			if d>0:
				mask[y*512+x] = 1
	rng.seed = rocks_seed
	for j in roundi(settings[6]*(7 if controls else 5)):
		var i := rng.randi_range(0,mask.size()-1)
		var bearing := Vector2.from_angle(rng.randf()*TAU)
		var offset := roundi(bearing.x*14)+roundi(bearing.y*14)*512
		for k in 3000:
			i = rng.randi_range(24*512,488*512)
			if i%512>24 and i%512<488 and mask[i] and not mask[i+offset]:
				break
		if not mask[i] or i%512<=24 or i%512>=488:
			continue
		var radius := rng.randf_range(2,8)
		for y in range(-8,9):
			for x in range(-8,9):
				if Vector2(x,y*1.4).length()<radius+noise.get_noise_2d(x*80,y*80):
					mask[i+offset+x+y*512] = 1
	return mask
