shader_type spatial;
uniform vec3 palette[10];
uniform float facets : hint_range(0.,1.);
uniform int u_transition_mask;
uniform bool regional = false;
uniform bool island = false;
uniform bool hydrology = false;
uniform sampler2D damp : filter_linear, repeat_disable;
uniform bool uplift = false;
uniform sampler2D geology : filter_linear, repeat_disable;
varying vec3 p;
varying vec3 tint;

void vertex() {
	// Transvoxel CUSTOM0 border and transition masks (Voxel Tools v1.7).
	int bits = floatBitsToInt(CUSTOM0.w);
	int mask = u_transition_mask & 255;
	if ((bits & 63 & mask)!=0 && ((bits>>8) & 63 & ~mask)==0) VERTEX = CUSTOM0.xyz;
	int side = (bits>>16)&255;
	if(side!=0 && (side & mask)==0) VERTEX = vec3(0.);
	int ids = floatBitsToInt(CUSTOM1.x);
	int weights = floatBitsToInt(CUSTOM1.y);
	tint = vec3(0.);
	for(int i=0;i<4;i++) {
		tint += palette[min((ids>>(8*i))&255,9)]*float((weights>>(8*i))&255)/255.;
	}
	p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}

float patch_hash(vec2 x) {
	vec3 v = fract(vec3(x.xyx) * vec3(.1031,.1030,.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}

float patch_noise(vec2 x) {
	vec2 cell = floor(x);
	vec2 t = smoothstep(vec2(0.),vec2(1.),fract(x));
	return mix(mix(patch_hash(cell),patch_hash(cell+vec2(1,0)),t.x),
		mix(patch_hash(cell+vec2(0,1)),patch_hash(cell+vec2(1)),t.x),t.y);
}

void fragment() {
	vec3 n = normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
	float up = (INV_VIEW_MATRIX*vec4(NORMAL,0.)).y;
	// Thin simplified triangles can flash at a grazing view on smooth meadows.
	float face_weight = facets * mix(.25,1.,smoothstep(.2,.85,up));
	face_weight *= 1. - smoothstep(.91,.98,up);
	NORMAL = normalize(mix(NORMAL,faceforward(n,-NORMAL,n),face_weight));
	float variation = sin(.17*p.x+.12*p.z)+sin(.09*p.z-.19*p.x+sin(.14*p.y));
	vec3 c = tint;
	if (island) {
		// At coarse spacing a surface vertex may inherit a sample several soil layers down.
		float g = texture(geology, p.xz / 4096. + vec2(256.5 / 512.)).r;
		vec3 shore = mix(palette[5], palette[6], smoothstep(.29,.44,g));
		vec3 cover = mix(shore,palette[1],smoothstep(2.+3.*g,4.+3.*g,p.y));
		cover = mix(cover,palette[7],smoothstep(.72,.82,g) * (uplift ? 1. : 1.-smoothstep(36.,60.,p.y)));
		if (regional) {
			float bank = texture(damp,p.xz / 4096. + vec2(256.5 / 512.)).g;
			c = mix(c,cover,.21*smoothstep(.1,.55,bank)*smoothstep(.5,.85,up));
		}
		c = mix(c,cover,smoothstep(36.,98.,length(VERTEX)));
		variation = 2.*patch_noise(.041*p.xz)+patch_noise(.16*p.xz)-1.5;
		c *= .79 + .18*patch_noise(.008*p.xz)+.08*patch_noise(.073*p.xz)+.035*patch_noise(2.1*p.xz);
	}
	if(c.g>c.r) {
		c += vec3(.036,.024,-.01)*variation;
		c = mix(vec3(.48,.40,.29),c,smoothstep(.1,.75,up));
	} else {
		c *= 1.+.028*sin(p.y*.75+.1*p.x+.14*p.z+variation);
	}
	vec3 rock = vec3(.50,.46,.43)*(1.+.07*variation+.03*sin(.9*p.y+variation));
	c = mix(rock,c,smoothstep(.08,.48,abs(up)));
	if (hydrology) {
		vec2 moisture = texture(damp,p.xz / 4096. + vec2(256.5 / 512.)).rg;
		float wet = smoothstep(.24,.91,moisture.r+.09*variation);
		c = mix(c,c*vec3(.62,.84,.78),wet);
		c = mix(c,vec3(.43,.39,.28),moisture.g*.27);
	}
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c,vec3(2.2));
	ROUGHNESS = .94;
}
