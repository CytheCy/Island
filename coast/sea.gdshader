shader_type spatial;
render_mode unshaded, fog_disabled;

uniform sampler2D surface_grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D seabed : repeat_disable, filter_linear;
uniform float horizon = 370.;
uniform bool lab_water = false;
uniform bool salish = false;
uniform bool join_sky = false;
uniform vec3 sky_edge;
uniform vec3 enclosure;
uniform bool styled = false;
uniform vec3 water_colors[4];
uniform float chroma = 1.;
uniform vec3 mist;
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
	if (salish && all(lessThan(abs(p-enclosure.xy),vec2(enclosure.z)))) discard;
	float d = length(world - CAMERA_POSITION_WORLD);
	float swell = sin(p.x * 0.52 + p.y * 2.6 + TIME) + sin(p.y * 4.2 - TIME * 0.7);
	float ripple = sin(11.0 * p.y + swell + TIME) + sin(0.84 * p.x + 3.0 * p.y + TIME);
	vec3 c = mix(vec3(0.19,0.66,0.64), vec3(0.105,0.41,0.51), smoothstep(0.0,55.0,d));
	c += (0.019 * swell + 0.035 * ripple + 0.31 * smoothstep(1.78,2.0,ripple)) * (1.0-smoothstep(22.0,92.0,d));
	c = mix(vec3(0.36,0.79,0.71), c, smoothstep(0.0,2.7,depth));
	c += vec3(0.55,0.24,0.22) * (1.0 - smoothstep(0.05,0.36,depth+0.12*swell));
	c = mix(c,vec3(0.78,0.85,0.81),smoothstep(60.0,horizon,d));
	if(styled) {
		float shelf = -texture(seabed,p/4096.+vec2(256.5/512.)).r;
		// Cross the long wave train with two mip-filtered wind fields.
		vec2 wind = vec2(p.x+.48*p.y,p.y-.48*p.x);
		vec2 chop = texture(surface_grain,(wind*vec2(.84,2.1)+vec2(.0,.28*TIME))/256.).rg-.5;
		float crest = texture(surface_grain,(p*vec2(2.3,3.5)+chop*1.4+vec2(.16,-.39)*TIME)/256.).b-.5;
		float fade = 1.-smoothstep(.09,.65,length(fwidth(world)));
		float wave = fade*(.25*swell+chop.x+crest);
		float near_shore = 1.-smoothstep(.1,10.,shelf+.28*wave);
		c = mix(water_colors[0],water_colors[1],near_shore*.68+.09);
		float shine = smoothstep(.37,.73,crest+chop.y+.12*ripple)*.28;
		if (salish) shine *= .48;
		c += fade*(.048*chop.x+.055*crest+.006*ripple+shine);
		c += vec3(.19,.18,.14)*(1.-smoothstep(.0,.7,shelf+.31*wave));
		c = mix(vec3(dot(c,vec3(.27,.62,.11))),c,chroma);
		vec3 edge = mist;
		if (join_sky) {
			edge = mix(sky_edge,mist*vec3(.72,.84,.90),(1.-exp(-19.*max(0.,CAMERA_POSITION_WORLD.y/max(d,.01)))));
		}
		float falloff = smoothstep(90.,horizon,d);
		if (salish) falloff = mix(falloff,smoothstep(12.,min(horizon,520.),d),.29);
		c = mix(c,edge,falloff);
	}
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c,vec3(2.2));
}
