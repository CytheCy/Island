shader_type spatial;
uniform int u_transition_mask;
uniform bool hydrology;
uniform sampler2D geology : filter_linear, repeat_disable;
uniform sampler2D damp : filter_linear, repeat_disable;
uniform sampler2D rain : filter_linear, repeat_disable;
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
uniform sampler2D swatches : filter_nearest, repeat_disable;
varying vec3 p;
varying vec3 tint;
varying vec3 groups;

vec4 entry(int i) { return texelFetch(swatches,ivec2(i,0),0); }
vec3 paint(int i) { return entry(i).rgb; }

void vertex() {
	// Pinned Transvoxel border adjustment, identical to production/ground.
	int bits = floatBitsToInt(CUSTOM0.w);
	int mask = u_transition_mask & 255;
	if ((bits & 63 & mask)!=0 && ((bits>>8) & 63 & ~mask)==0) VERTEX = CUSTOM0.xyz;
	int side = (bits>>16)&255;
	if(side!=0 && (side & mask)==0) VERTEX = vec3(0.);
	int ids = floatBitsToInt(CUSTOM1.x);
	int weights = floatBitsToInt(CUSTOM1.y);
	tint = vec3(0.);
	groups = vec3(0.);
	for(int i=0;i<4;i++) {
		int id = min((ids>>(8*i))&255,9);
		float w = float((weights>>(8*i))&255)/255.;
		tint += paint(id)*w;
		groups += vec3(float(id==1),float(id>=7),float(id==5||id==6))*w;
	}
	p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}

// Three-dimensional cells avoid a projection switch across a curved cliff.
float chip(vec3 pos, float scale, float footprint) {
	vec3 cell = floor(pos/scale);
	vec2 address = cell.xz + vec2(31.,71.)*cell.y;
	float h = textureLod(grain,(address+.5)/256.,0.).r;
	return (h-.5)*(1.-smoothstep(.2,.85,footprint/scale));
}

// Interpolate independent horizontal slices of a rotated 3D field. Equal
// spacing along all axes keeps the wash rounded on slopes and vertical cuts.
vec2 wash3(vec3 pos) {
	vec3 r = pos - (2./3.)*dot(pos,vec3(1.));
	vec2 uv = r.xz+floor(r.y)*vec2(43.,97.);
	float f = fract(r.y);
	return mix(textureLod(grain,uv/256.,0.).rg,
		textureLod(grain,(uv+vec2(43.,97.))/256.,0.).rg,f*f*(3.-2.*f))-.5;
}

void fragment() {
	vec4 style = entry(13);
	bool salish = style.x==5.;
	vec4 influence = entry(17);
	vec4 palette = entry(18);
	vec4 strength = entry(14);
	vec4 size = entry(15);
	vec2 finish = entry(16).xy;
	float dist = length(VERTEX);
	vec3 wn = mat3(INV_VIEW_MATRIX)*NORMAL;
	float up = clamp(wn.y,0.,1.);
	vec3 face = normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
	float far_view = smoothstep(32.,112.,dist);
	float plane = min(1.,style.y)*mix(.48,1.,smoothstep(.25,.96,up));
	plane *= (1.-.72*far_view)*smoothstep(.27,.78,abs(dot(face,NORMAL)));
	NORMAL = normalize(mix(NORMAL,faceforward(face,-NORMAL,face),plane));

	vec2 uv = p.xz/4096.+vec2(256.5/512.);
	float g = texture(geology,uv).r;
	vec2 bank = hydrology ? texture(damp,uv).rg : vec2(0.);
	float humidity = hydrology ? texture(rain,uv).r : .47;
	// Skew elevation into both coordinates so ledges get vertical variation.
	vec2 q = p.xz + p.y*vec2(.46,-.81);
	vec2 broad = texture(grain,q/(118.*256.)).rg-.5;
	vec2 patch = texture(grain,(q+broad*15.)/(17.*256.)).ba-.5;
	if (salish) {
		broad = wash3(p/112.);
		patch = wash3(p/16.+broad.xyx*.78);
	}
	float regional = strength.y*(broad.x+.45*broad.y);
	float local = patch.x*strength.z;
	float footprint = length(fwidth(p));
	float fine = 0.;
	float fleck = 0.;
	float close = 1.-smoothstep(16.,68.,dist);
	float value = .14*regional+.16*local;
	if(finish.x>.5 && dist<68.) {
		vec2 st = q/(size.x*256.);
		vec2 small = texture(grain,st*.09).rg-.5;
		fine = small.x;
		if(finish.x>1.5) {
			vec2 grit = texture(grain,st*vec2(.83,1.37)).ba-.5;
			fleck = grit.x+grit.y*.6;
		}
		if(salish) {
			vec2 pigment = wash3(p*(.08/size.x)+patch.xyx);
			float wash = pigment.x+.38*pigment.y;
			fine = influence.z*(.42*wash+.35*(smoothstep(-.16,.16,wash)-.5));
			fleck = .70*chip(p,size.x*2.,footprint);
			if(finish.x>1.5) fleck += .76*chip(p,size.x,footprint);
			fleck *= influence.y*(.50+.5*smoothstep(-.24,.31,pigment.y));
		} else if(style.x==3.) {
			fine = chip(p,size.x*4.,footprint)+.7*chip(p,size.x*2.,footprint);
			fleck = chip(p,size.x,footprint);
			if(finish.x>1.5) fleck += .48*chip(p,size.x*.5,footprint);
		} else if(style.x==4.) {
			vec2 stroke = vec2(st.x+st.y*.53,st.y-st.x*.33);
			float wash = texture(grain,stroke*vec2(.08,.29)+small*.004).g-.5;
			fine = mix(fine,sign(wash)*smoothstep(0.,.3,abs(wash))*.4,.66);
		}
		fine *= close*strength.w;
		fleck *= close*strength.w;
	}
	if(salish) {
		value += .105*(smoothstep(-.17,.17,patch.y+.55*patch.x)-.5)*strength.z*influence.z;
	} else if(style.x==2.) {
		// Large grouped washes, soft-edged light and shade.
		value = .105*smoothstep(-.22,.19,local+regional*.65)-.055;
		fine *= .48;
		fleck *= .3;
	} else if(style.x==4.) {
		value += .09*(smoothstep(-.11,.1,patch.y+.4*local)-.5)*strength.z;
	} else if(style.x==3.) {
		value = mix(value,floor(value*14.+.5)/14.,.65);
	}
	float weather = g+.08*local+.07*fine;
	float meadow = smoothstep(1.7+3.*g,4.6+3.*g,p.y+local);
	float outcrop = smoothstep(.66,.87,weather);
	vec3 beach = mix(paint(5),paint(6),smoothstep(.25,.47,weather));
	vec3 cover = mix(mix(beach,paint(1),meadow),paint(7),outcrop);
	vec3 weights = mix(groups,vec3(meadow*(1.-outcrop),outcrop,(1.-meadow)*(1.-outcrop)),far_view);
	vec3 c = mix(tint,cover,far_view);
	// Soften the deposit fringe without erasing the underground section.
	float sediment = smoothstep(.04,.74,bank.g+.09*local);
	c = mix(c,paint(12),sediment*.58*smoothstep(.48,.92,up)*(1.-weights.y));
	float sunward = dot(wn,vec3(.61,0.,.79));
	float dry = .5-humidity+.36*regional+.33*local+.21*fine+.37*sunward+.14*(1.-up);
	float straw = smoothstep(-.05,.39,dry);
	float wet = smoothstep(.15,.83,bank.r)+.46*smoothstep(.56,.88,humidity-.13*local);
	vec3 grass = mix(paint(1),paint(10),straw*.88);
	grass = mix(grass,paint(11),clamp(wet*.79+.08-.22*regional,0.,.94));
	if(salish) {
		float straw_mix = smoothstep(.04,.55,dry+.17*patch.y)*palette.x;
		grass = mix(paint(1),paint(10),min(1.,straw_mix*.9));
		float dampness = .75*wet+.75*(humidity-.49)-.31*regional;
		grass = mix(grass,paint(11),clamp(.12+influence.x*dampness,0.,.94));
		grass += vec3(.063,.028,-.035)*(patch.y+regional)*influence.x;
		grass = mix(vec3(dot(grass,vec3(.27,.62,.11))),grass,influence.w);
	}
	grass = mix(paint(2),grass,smoothstep(.18,.78,up));
	grass = clamp(grass,vec3(.09),vec3(.93));
	c += weights.x*(grass-paint(1))*size.z*(1.-.55*sediment);
	c *= 1.-.16*wet*(1.-weights.x);
	c *= 1.-.23*weights.z*(1.-smoothstep(.02,1.15,p.y+.23*fine));
	float stone = weights.y*size.y;
	float soil = max(0.,1.-weights.x-weights.y)*size.w;
	float layers = texture(grain,vec2(q.x*.12,p.y+.12*q.y+local*1.7)/256.).g-.5;
	if(salish) {
		layers = .44*patch.y+.34*fine;
		c += weights.y*vec3(.08,.034,-.06)*(palette.y-1.);
		c += weights.z*vec3(.068,.02,-.07)*(palette.w-1.+.79*patch.x);
		float earth = max(0.,1.-weights.x-weights.y-weights.z);
		c += earth*(c-.34)*(palette.z-1.);
	}
	c += stone*(vec3(.066,.022,-.038)*(sunward+patch.y-smoothstep(76.,160.,p.y))+.13*layers);
	float variation = stone+weights.x*size.z+soil;
	float grain_value = .15*fine+.13*fleck;
	if(salish) {
		grain_value = .22*fine+.068*fleck;
		c += vec3(.074,.066,.055)*smoothstep(.42,.68,fleck)*(soil+stone);
	} else if(style.x==3.) {
		grain_value = .17*fine+.17*fleck;
		c += vec3(.17,.13,.07)*smoothstep(.34,.46,fleck)*(stone+soil);
	} else if(style.x==4.) {
		c += vec3(.08,.038,-.045)*fine*variation;
		grain_value = .2*fine+.09*fleck;
	}
	c *= 1.+variation*(value+grain_value)*(1.-.46*far_view);
	// Sparse blade clusters and flecks of shell. Filter by projected pixel width.
	if(!salish && style.x!=3. && finish.x>1.5 && dist<19.) {
		vec2 seed = vec2(q.x+.43*q.y,q.y-.42*q.x)/size.x;
		seed.x += patch.y*18.;
		vec3 bits = textureLod(grain,(floor(seed)+.5)/256.,0.).rgb;
		vec2 delta = fract(seed)-.5+(bits.xy-.5)*.33;
		float fade = (1.-smoothstep(.03,.35,footprint/size.x))*(1.-smoothstep(8.,19.,dist));
		float width = .05+.19*bits.g;
		float mark = length(vec2(delta.x+delta.y*(bits.y-.5),delta.y*mix(.97,.49,weights.x)));
		float amount = (1.-smoothstep(width*.36,width,mark))*fade*strength.w;
		float accent = step(.72,bits.r)-step(bits.r,.24);
		c += amount*(accent>0. ? .63 : .31)*accent*mix(vec3(.11,.096,.08),vec3(.13,.13,.026),weights.x)*variation;
	}
	c = mix(vec3(dot(c,vec3(.27,.62,.11))),c,style.z);
	c = (c-.44)*style.w+.44;
	c = clamp(c*strength.x,vec3(.035),vec3(.99));
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c,vec3(2.2));
	ROUGHNESS = finish.y;
	SPECULAR = .18;
}
