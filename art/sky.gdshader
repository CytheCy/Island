shader_type sky;
uniform vec4 zenith : source_color;
uniform vec4 horizon : source_color;
uniform float grouping;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;

uniform bool salish;
uniform sampler2D ridges : filter_linear, repeat_disable;
uniform vec2 east_axis;
uniform float span;
uniform float peak;
uniform float visibility;
uniform float extinction;
uniform float separation;
uniform float ridge_detail;
uniform vec4 slate : source_color;
uniform vec3 sea_mist;

// Work in world direction. Only the thin strip above sea level samples the profile.
vec3 mainland(vec3 ray, vec3 base) {
	float forward = dot(ray.xz,east_axis);
	if (visibility<=0. || ray.y<0. || ray.y>peak+.002 || forward<=0.) return base;
	float u = .5+atan(dot(ray.xz,vec2(-east_axis.y,east_axis.x)),forward)/span;
	if (u<=0. || u>=1.) return base;
	vec4 profile = textureLod(ridges,vec2(u,.5),0.);
	vec2 height = clamp(mix(profile.ba,profile.rg,ridge_detail),vec2(0.),vec2(1.))*peak;
	vec2 mask = 1.-smoothstep(height-.0013,height+.0013,vec2(ray.y));
	float atmosphere = smoothstep(0.,.13,min(u,1.-u))*smoothstep(0.,.003+.009*extinction,ray.y);
	float depth = mix(mask.x*(1.-.43*separation),1.,mask.y);
	return mix(base,slate.rgb,clamp(depth*visibility*atmosphere*.54*exp(-.64*extinction),0.,1.));
}

void sky() {
	float h = max(0.,EYEDIR.y);
	vec3 c = mix(horizon.rgb,zenith.rgb,1.-exp(-4.6*h));
	vec2 uv = EYEDIR.xz/(.08+h)*vec2(.006,.009);
	if (salish) {
		uv += .002*(texture(grain,uv*.47).gb-.5);
	}
	float a = texture(grain,uv).r;
	float b = texture(grain,uv*2.13).b;
	float wisp = texture(grain,uv*5.6).g;
	float cloud = .57*a+.3*b+.13*wisp;
	float edge = mix(.19,.055,grouping);
	float veil = smoothstep(.58-edge,.72+edge,cloud)*smoothstep(.045,.24,h);
	vec3 pearl = mix(vec3(.81,.87,.91),vec3(1.,.978,.90),smoothstep(.5,.76,cloud));
	c = mix(c,pearl,veil*.72);
	if (salish) {
		c = mix(c,sea_mist*vec3(.72,.84,.90),(1.-exp(-19.*max(0.,-EYEDIR.y))));
		c = mainland(EYEDIR,c);
	}
	COLOR = c;
}
