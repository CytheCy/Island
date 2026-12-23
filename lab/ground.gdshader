shader_type spatial;
uniform bool cubes;
uniform bool facets;
uniform int u_transition_mask;
varying vec3 p;
varying vec3 tint;

vec3 palette(int i) {
	if(i==1) return vec3(.61,.72,.34);
	if(i==2) return vec3(.51,.34,.23);
	if(i==3) return vec3(.69,.46,.31);
	if(i==4) return vec3(.55,.53,.52);
	if(i==5) return vec3(.95,.81,.57);
	return vec3(.65,.61,.55);
}

void vertex() {
	if(cubes) {
		tint = COLOR.rgb;
	} else {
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
			tint += palette((ids>>(8*i))&255)*float((weights>>(8*i))&255)/255.;
		}
	}
	p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}

void fragment() {
	vec3 n = normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
	if(facets) NORMAL = normalize(mix(NORMAL,faceforward(n,-NORMAL,n),.86));
	float up = (INV_VIEW_MATRIX*vec4(NORMAL,0.)).y;
	vec3 q = cubes ? floor((p-.02*(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz)*2.)*.5 : p;
	float patchiness = sin(.41*q.x+.24*q.z)+sin(.27*q.z-.19*q.x);
	float band = sin(2.2*q.y+.21*q.x+.32*q.z+patchiness*.4);
	float grain = sin(5.2*q.x+q.z)*sin(4.6*q.z+1.8*q.y);
	vec3 c = tint;
	if(c.g>c.r) {
		c += vec3(.054,.026,-.016)*patchiness;
		c = mix(vec3(.48,.40,.29),c,smoothstep(.1,.75,up));
	} else {
		c += vec3(.045,.036,.03)*band;
	}
	c *= 1.+.025*grain+.022*patchiness;
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c,vec3(2.2));
	ROUGHNESS = .94;
}
