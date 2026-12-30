extends RefCounted
## Angular skyline lookup. R/G are far/near ridges, B/A their broad envelopes.
const WIDTH := 1536


static func profile(seed_value: int) -> Image:
	var noise := FastNoiseLite.new()
	noise.seed = int(seed_value & 0x7fffffff)
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	noise.frequency = 1.
	noise.fractal_octaves = 4
	noise.fractal_gain = .55
	var image := Image.create_empty(WIDTH,1,false,Image.FORMAT_RGBA8)
	var peak := .01
	var ridge := PackedColorArray()
	for i in WIDTH:
		var u := float(i)/(WIDTH-1)
		var heights := Vector4.ZERO
		for layer in 2:
			var y := 113.*layer
			var x := u+.032*noise.get_noise_2d(u*8.,y)
			var massif := noise.get_noise_2d(x*5.,y+4.)
			var spine := 1.-absf(noise.get_noise_2d(x*10.,y+9.))
			var broad := .28+.48*massif+.38*spine*spine
			var shoulder := smoothstep(0.,.2,minf(u,1.-u)+.05*massif)
			var scale := shoulder*(1. if layer==0 else .58)
			heights[layer+2] = scale*broad
			heights[layer] = scale*(broad+.26*noise.get_noise_2d(x*41.,y+37.)+.09*noise.get_noise_2d(u*170.,y))
		peak = maxf(peak,maxf(heights.x,heights.y))
		ridge.append(Color(heights.x,heights.y,heights.z,heights.w))
	for i in WIDTH:
		image.set_pixel(i,0,ridge[i]/peak)
	return image


static func configure(sky: ShaderMaterial, values: Dictionary) -> void:
	var bearing := deg_to_rad(values["Mainland bearing"])
	sky.set_shader_parameter("east_axis",Vector2(sin(bearing),-cos(bearing)))
	sky.set_shader_parameter("span",deg_to_rad(values["Mainland span"]))
	sky.set_shader_parameter("peak",sin(deg_to_rad(values["Mainland height"])))
	sky.set_shader_parameter("ridge_detail",values["Ridge complexity"])
	sky.set_shader_parameter("separation",values["Layer separation"])
	sky.set_shader_parameter("extinction",values["Mainland fading"])
	sky.set_shader_parameter("visibility",values["Mainland visibility"]*values["Mainland contrast"])
	sky.set_shader_parameter("slate",Color("82949c").lerp(Color("51779e"),values["Mainland blue"]*.5))
