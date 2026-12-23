shader_type spatial;
uniform vec3 palette[10];
uniform float facets : hint_range(0.,1.);
uniform int u_transition_mask;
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

void fragment() {
	vec3 n = normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
	float up = (INV_VIEW_MATRIX*vec4(NORMAL,0.)).y;
	NORMAL = normalize(mix(NORMAL,faceforward(n,-NORMAL,n),facets*mix(.25,1.,smoothstep(.2,.85,up))));
	float variation = sin(.17*p.x+.12*p.z)+sin(.09*p.z-.19*p.x+sin(.14*p.y));
	vec3 c = tint;
	if(c.g>c.r) {
		c += vec3(.036,.024,-.01)*variation;
		c = mix(vec3(.48,.40,.29),c,smoothstep(.1,.75,up));
	} else {
		c *= 1.+.028*sin(p.y*.75+.1*p.x+.14*p.z+variation);
	}
	vec3 rock = vec3(.50,.46,.43)*(1.+.07*variation+.03*sin(.9*p.y+variation));
	c = mix(rock,c,smoothstep(.08,.48,abs(up)));
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c,vec3(2.2));
	ROUGHNESS = .94;
}
