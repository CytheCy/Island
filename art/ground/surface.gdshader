shader_type spatial;
// Same packed attributes, displacement and display space as art/land.
uniform int u_transition_mask;
uniform bool hydrology;
uniform sampler2D geology : filter_linear, repeat_disable;
uniform sampler2D damp : filter_linear, repeat_disable;
uniform sampler2D region : filter_linear, repeat_disable;
uniform sampler2D support : filter_linear, repeat_disable;
uniform sampler2D altitude : filter_linear, repeat_disable;
uniform sampler2D swatches : filter_nearest, repeat_disable;
uniform sampler2D wash : filter_linear_mipmap, repeat_enable;
uniform sampler2D marks : filter_linear_mipmap, repeat_enable;
uniform sampler2D shingle : filter_linear_mipmap, repeat_enable;
uniform sampler2D duff : filter_linear_mipmap, repeat_enable;
uniform vec3 pigments[13];
uniform int study = 0;
varying vec3 p;
varying vec3 tint;
varying vec4 groups;
varying vec4 secondary;
varying vec4 response;
varying float clay;

vec4 entry(int i) { return texelFetch(swatches,ivec2(i,0),0); }
vec3 paint(int i) { return pigments[i]; }
float sat(float v) { return clamp(v,0.,1.); }

#include "res://art/rocks/stone.gdshaderinc"

void vertex() {
	int bits = floatBitsToInt(CUSTOM0.w);
	int mask = u_transition_mask & 255;
	if ((bits & 63 & mask)!=0 && ((bits>>8) & 63 & ~mask)==0) VERTEX = CUSTOM0.xyz;
	int side = (bits>>16)&255;
	if(side!=0 && (side & mask)==0) VERTEX = vec3(0.);
	int ids = floatBitsToInt(CUSTOM1.x);
	int weights = floatBitsToInt(CUSTOM1.y);
	tint = vec3(0.);
	groups = vec4(0.);
	secondary = vec4(0.);
	response = vec4(0.);
	clay = 0.;
	for(int i=0;i<4;i++) {
		int id = min((ids>>(8*i))&255,9);
		float w = float((weights>>(8*i))&255)/255.;
		// Unused mix slots have exactly zero weight. Skip their three
		// palette reads without changing the order of any contribution.
		if (w==0.) continue;
		tint += paint(id)*w;
		groups += vec4(float(id==1),float(id>=7),float(id==5),float(id==6))*w;
		clay += float(id==4)*w;
		secondary += entry(id+20)*w;
		response += entry(id+30)*w;
	}
	p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if(study!=0) p = VERTEX;
}

// Interpolated contact weights are the support of the broken edge. Pure
// materials stay pure. Partial cover moves across the edge in lobes.
float contact(float w, float pigment, float width) {
	float t = .23+.26*width;
	return smoothstep(.5-t,.5+t,w+pigment*w*(1.-w)*2.4);
}

void fragment() {
	vec4 style = entry(13);
	vec4 strength = entry(14);
	vec4 size = entry(15);
	vec4 finish = entry(16); // quality, roughness, moisture, contact width
	vec4 influence = entry(17);
	vec4 palette = entry(18);
	vec4 tune = entry(19); // relief, feature probe
	float dist = length(VERTEX);
	vec3 wn = mat3(INV_VIEW_MATRIX)*NORMAL;
	float up = sat(wn.y);
	vec3 face = normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
	float far_view = smoothstep(32.,112.,dist);
	float plane = min(1.,style.y)*mix(.48,1.,smoothstep(.25,.96,up));
	plane *= (1.-.72*far_view)*smoothstep(.27,.78,abs(dot(face,NORMAL)));
	NORMAL = normalize(mix(NORMAL,faceforward(face,-NORMAL,face),plane));

	vec2 uv = p.xz/4096.+vec2(256.5/512.);
	int probe = int(tune.y);
	float g = texture(geology,uv).r;
	vec4 land = texture(region,uv);
	vec2 bank = hydrology ? texture(damp,uv).rg : vec2(0.);
	float fresh = hydrology ? texture(support,p.xz/4096.+.5).r : 0.;
	float surface = 1.-smoothstep(1.3,4.5,texture(altitude,uv).r-p.y);
	if(probe==3) {
		land = vec4(.47,.3,.5,0.);
		bank = vec2(0.);
		fresh = 0.;
		surface = 1.;
	}
	float elevation = p.y;
	float strip = smoothstep(-3.5,3.5,p.x);
	if(study!=0) {
		surface = 1.;
		g = .12+.38*strip;
		land = vec4(.46,strip,strip,1.-strip);
		bank = vec2(0.);
		fresh = 0.;
		elevation = 18.;
		if(study==1) {
			land.r = .57-.43*smoothstep(-1.6,.8,p.x)+.8*smoothstep(1.,2.6,p.x);
			bank.r = smoothstep(1.5,2.8,p.x);
		}
		if(study==3 || study==4) elevation = 1.8*(1.-smoothstep(.8,3.,p.x));
		if(study==5) { bank = vec2(strip,.83); fresh = strip; }
	}
	// Broad geography, field washes and broken local pigment. The height
	// offset is small on turf. Steep faces get a separate planar read below.
	vec2 q = p.xz+p.y*vec2(.16,-.21);
	vec4 climate = texture(wash,q/974.)-.5;
	vec4 field = texture(wash,(q+climate.xy*21.)/143.)-.5;
	if(probe==7) { climate = vec4(0.); field = vec4(0.); }
	float regional = (climate.x+.46*climate.y)*strength.y;
	float local = field.x*strength.z;
	float near_wash = 1.-smoothstep(20.,68.,dist);
	vec4 pigment = (texture(wash,(q+field.zy*2.7)/14.7)-.5)*near_wash*strength.w;
	if(probe==7 || finish.x<.5) pigment = vec4(0.);
	float fine = (pigment.x+.35*pigment.y)*influence.z;
	float edge = pigment.z+.48*pigment.x+.25*local;
	// A smoothed normal alone can leave green turf stretched over a cut.
	// Thin simplifier triangles can have almost vertical faces in an
	// otherwise smooth field. Trust the cut normal only on a sloping bank.
	float face_up = mix(abs((mat3(INV_VIEW_MATRIX)*face).y),up,smoothstep(.65,.82,up));
	float upward = smoothstep(.34,.82,min(up,face_up+.19));
	float skin = upward*surface;
	float sunward = dot(wn,vec3(.61,0.,.79));
	float high = smoothstep(72.,162.,elevation);
	float coast = 1.-smoothstep(4.,12.,elevation);
	float weather = g+.10*local+.08*fine;
	float meadow = smoothstep(1.7+3.*g,4.6+3.*g,elevation+local);
	float rock = smoothstep(.66,.87,weather);
	float pebbles = smoothstep(.25,.47,weather);
	vec4 distant = vec4(meadow,0.,(1.-meadow)*(1.-pebbles),(1.-meadow)*pebbles)*(1.-rock);
	distant.y = rock;
	vec3 cover = paint(1)*distant.x+paint(7)*rock+paint(5)*distant.z+paint(6)*distant.w;
	// A covered cut keeps its editable weights even beyond the surface blend.
	far_view *= surface;
	vec4 w = mix(groups,distant,far_view);
	vec3 c = mix(tint,cover,far_view);
	float grass = (probe==4?w.x:contact(w.x,edge,finish.w))*upward;
	float gravel = probe==4?w.w:contact(w.w,-edge,finish.w);
	c += (gravel-w.w)*(paint(6)-paint(5))*w.z;
	float beach = w.z+w.w;
	float soil = sat(1.-w.x-w.y-beach);
	float mineral = sat(land.b+.55*regional+.45*field.y);
	float shelter = sat(land.a+.55*(1.-land.g));
	float channel = skin*max(fresh,smoothstep(.1,.71,bank.g+.16*edge));
	float inland = max(1.-coast,channel);
	float tide = (1.-smoothstep(.08,1.33,elevation+.41*edge+.21*local))*coast*skin;
	float humid = sat(.48+(land.r-.48)*finish.z);
	float wet = sat((.66*bank.r+.36*smoothstep(.55,.89,humid)+.19*local+.25*fine)*finish.z);
	float water = sat(max(fresh*skin,tide)*finish.z);
	float moisture = max(wet,water);
	float dry = .48-humid+.38*regional+.41*local+.28*fine+.35*sunward+.12*(1.-up);
	float straw = sat(smoothstep(.035,.51,dry+.17*field.y)*palette.x);
	float moss = smoothstep(.16,.54,pigment.y+.44*wet-.16*sunward);
	float sparse = smoothstep(.27,.6,edge+.18*straw+.14*high+.2*g);
	float aggregate = sat(gravel + w.z*smoothstep(.43,.98,weather+.24*land.g+.47*edge+.18*channel));
	aggregate *= .75+.25*smoothstep(-.23,.28,edge);
	aggregate += grass*sparse*(.22+.52*g);
	float shell = sat(shelter+.55*climate.w-.63*channel);
	if(study==3) {
		shell = 1.-smoothstep(.38,1.25,abs(p.x+1.));
		aggregate *= .23;
	}
	if(study==4) aggregate = .25+.75*smoothstep(-3.,1.,p.x);

	vec3 turf = mix(paint(1),vec3(.38,.54,.32),sat(.24+.74*field.y+.36*coast));
	turf = mix(turf,paint(10)*vec3(.91,.93,1.04),.8*straw);
	turf = mix(turf,paint(11),sat((wet*.69+humid-.48-.35*regional)*influence.x));
	turf += vec3(.12,.073,-.042)*(field.y+regional+fine)*influence.x;
	turf = mix(turf,vec3(.37,.45,.24),.53*moss);
	turf = mix(turf,mix(paint(2),paint(6),g),.63*sparse);
	turf = mix(vec3(dot(turf,vec3(.27,.62,.11))),turf,influence.w);
	c += w.x*(paint(2)-paint(1))+grass*(mix(paint(1),turf,size.z)-paint(2));
	c += (grass-w.x*upward)*(paint(2)-paint(5))*beach;
	c += (grass-w.x*upward)*(paint(2)-paint(7))*w.y;
	c += w.y*size.y*(vec3(.08,.034,-.06)*(palette.y-1.+sunward+field.y-high)+.068*field.y);
	c += soil*(c-.34)*(palette.z-1.);
	c += soil*(contact(clay,edge,finish.w)-clay)*(paint(4)-paint(3))*(1.-far_view);
	c = mix(c,secondary.rgb,(1.-far_view)*sat(.1+.54*fine+.16*soil+.39*clay*mineral)*sat(1.-w.x));
	float cool = sat(.12+.49*land.g+.51*mineral+.41*regional-.36*shelter);
	c += beach*vec3(.068,.02,-.07)*(palette.w-1.+.73*local);
	c += w.z*mix(vec3(.019,.017,.016)*shelter,vec3(-.24,-.17,-.09),cool);
	c += aggregate*w.z*(paint(6)-paint(5));
	// Inland aggregate takes a silt matrix even in dry channels. Keep
	// geological bands exposed on cuts and never import beach IDs.
	float deposit = sat((.65*channel+.64*beach*inland*skin)*(1.-w.y));
	vec3 silt = mix(paint(12),vec3(.32,.30,.26),sat(.24+moisture*.64+.28*edge));
	c = mix(c,silt,deposit);
	c *= 1.-.065*beach-.13*wet*(1.-grass)-water*(.12+.16*response.z);
	float variation = w.y*size.y+w.x*size.z+(soil+beach)*size.w;
	float value = .19*regional+.21*local+.19*fine+.09*(smoothstep(-.16,.16,field.y+.44*local)-.5)*strength.z*influence.z;
	c *= 1.+variation*value*(1.-.46*far_view);
	float rough = mix(secondary.a,.94,far_view)-.18*water-.08*wet;
	float relief = 1.-smoothstep(5.,17.,dist);
	if(dist<32. && strength.w>0. && probe!=5) {
		// World anchored. Never multiply absolute position by interpolated
		// scale or it will shear across a material boundary.
		vec2 st = (p.xz+.15*p.y*vec2(1.,-.6)+field.xy*.72+pigment.xy*.071)*(.03125/size.x);
		vec2 side = vec2(abs(wn.x)>abs(wn.z)?p.z:p.x,p.y)*(.03125/size.x);
		vec2 address = min(up,face_up+.12)<.58 ? side : st;
		vec4 mark = texture(marks,address)-.5;
		if(probe==6) {
			vec3 axis = pow(abs(wn),vec3(4.));
			axis /= dot(axis,vec3(1.));
			mark = axis.y*mark+axis.x*(texture(marks,p.zy*.25)-.5)+axis.z*(texture(marks,p.xy*.25)-.5);
		}
		vec4 stones = vec4(0.);
		if(finish.x>.5 || beach>.01) stones = texture(shingle,address)-.5;
		// Two fixed frequencies blend in deposits and at river mouths.
		if(finish.x>.5 && beach>.02) {
			float small = sat(.32+.36*inland-.62*edge-.33*land.g);
			if(study==4) small = 1.-strip;
			stones = mix(stones,texture(shingle,address*1.89)-.5,small);
		}
		if(finish.x>1.5) {
			vec2 micro = mat2(vec2(1.71,-1.27),vec2(1.27,1.71))*address;
			mark += (.46/max(.8,response.x))*(texture(marks,micro)-.5);
			stones = mix(stones,texture(shingle,micro)-.5,sat(.31-.45*edge));
		}
		float detail = strength.w*variation*response.y*(1.-smoothstep(9.,32.,dist));
		float grass_mark = grass*(1.-.68*sparse)*(1.-.73*channel);
		float soil_mark = sat(1.-grass_mark-w.z-w.w);
		float fleck = mark.g*soil_mark*.43+mark.b*(w.z*.38+w.w*.24)+mark.a*w.z*shell*.72;
		vec3 marks_color = vec3(.29,.31,.14)*mark.r*grass_mark;
		marks_color += vec3(.65,.53,.44)*fleck;
		float amount = sat(aggregate+.15*w.y+.18*soil*smoothstep(.12,.37,edge))*influence.y;
		marks_color += amount*(vec3(.37)*stones.x+vec3(.18,.056,-.10)*stones.y);
		if(study==6) {
			vec4 litter = texture(duff,address)-.5;
			float green = upward*(1.-smoothstep(-3.,-1.,p.x+edge*2.));
			float needles = 1.-smoothstep(-1.8,.2,p.x+edge);
			float leaves = 1.-smoothstep(.5,2.2,p.x+edge);
			c = mix(c*.82,vec3(.32,.42,.18)*(1.+fine+.4*litter.a),green);
			marks_color += upward*vec3(.53,.36,.15)*(mix(mix(litter.b,litter.g,leaves),litter.r,needles)+.27*litter.b);
		}
		c += marks_color*detail;
		if(finish.x>.5) {
			vec2 bump = stones.zw*amount+mark.gb*.094;
			if(probe!=1) NORMAL = normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(bump.x,0.,bump.y)*detail*relief*tune.x*response.w*upward);
			rough += detail*(.14*mark.g-.17*stones.x*amount);
		}
	}
	vec4 geo = entry(40);
	if (geo.x>=0. && w.y>.015 && dist<112.) {
		vec3 stone = stone_finish(c,p,wn,land.b,humid,surface,coast,dist,geo);
		c = mix(c,stone,w.y*(1.-far_view)*size.y);
		rough -= .08*w.y*land.b;
	}
	c = mix(vec3(dot(c,vec3(.27,.62,.11))),c,style.z);
	c = clamp(((c-.44)*style.w+.44)*strength.x,vec3(.035),vec3(.99));
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c,vec3(2.2));
	ROUGHNESS = probe==2?.95:clamp(rough*finish.y,.47,1.);
	SPECULAR = .18;
}
