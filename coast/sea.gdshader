shader_type spatial;
render_mode unshaded, fog_disabled;

uniform bool lab_water = false;
varying vec3 world;
varying float depth;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// Approximate the fixed cove contour for the band of shallow water.
	vec2 q = world.xz;
	float coast = 1.0 - length((q - vec2(0,18)) / vec2(54,40));
	float bay = length((q - vec2(6,-25)) / vec2(24,29)) - 1.0;
	depth = -17.0 * (min(coast, bay * 0.76) + 0.035 * sin(q.x * 0.43 + q.y * 0.18));
	if(lab_water) depth = 4.;
}

void fragment() {
	vec2 p = world.xz;
	float d = length(world - CAMERA_POSITION_WORLD);
	float swell = sin(p.x * 0.52 + p.y * 2.6 + TIME) + sin(p.y * 4.2 - TIME * 0.7);
	float ripple = sin(11.0 * p.y + swell + TIME) + sin(0.84 * p.x + 3.0 * p.y + TIME);
	vec3 c = mix(vec3(0.19,0.66,0.64), vec3(0.105,0.41,0.51), smoothstep(0.0,55.0,d));
	c += (0.019 * swell + 0.035 * ripple + 0.31 * smoothstep(1.78,2.0,ripple)) * (1.0-smoothstep(22.0,92.0,d));
	c = mix(vec3(0.36,0.79,0.71), c, smoothstep(0.0,2.7,depth));
	c += vec3(0.55,0.24,0.22) * (1.0 - smoothstep(0.05,0.36,depth+0.12*swell));
	c = mix(c,vec3(0.78,0.85,0.81),smoothstep(60.0,370.0,d));
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c,vec3(2.2));
}
