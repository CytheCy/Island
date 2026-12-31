// Shared by native stone weights and independent masses. World-space oblique
// projection keeps the dipping seams anchored as the camera and LOD change.
vec3 stone_finish(vec3 base, vec3 pos, vec3 normal, float hardness, float humidity,
		float exposed, float shore, float distance_m, vec4 controls) {
	vec2 q = vec2(dot(pos,vec3(.79,.24,.63)),dot(pos,vec3(-.39,.95,.71)));
	vec4 vein = texture(wash,q/31.);
	vec4 chips = texture(wash,(q+vein.xy*.12)/4.1);
	float up_facing = clamp(normal.y,0.,1.);
	float vertical = 1.-up_facing;
	float close_mask = 1.-smoothstep(12.,48.,distance_m);
	float fleck = chips.g-.5;
	float tinting = clamp(.7*hardness+.56*vein.g-.21,0.,1.);
	vec3 c = base*mix(vec3(1.13,1.04,.92),vec3(.82,.91,1.02),tinting);
	c *= .91+.13*up_facing+.23*(vein.b-.5)+close_mask*.13*fleck;
	float seam = abs(vein.r-.51+.041*fleck);
	float quartz = (1.-smoothstep(.009,.042,seam))*smoothstep(.41,.71,vein.g);
	float rust = smoothstep(.6,.85,vein.a+.16*fleck);
	c += controls.y*close_mask*(vec3(.14,.125,.1)*quartz+vec3(.08,.014,-.04)*rust
			+vec3(.085)*smoothstep(.71,.91,chips.r));
	// Short hairlines follow a dipping mineral seam. Break them up before
	// they close into contours and fade them well before the broader wash.
	float joint = texture(wash,vec2(q.x*.011,(q.y-.43*q.x)*.032)).b;
	float fissure = (1.-smoothstep(.002,.014,abs(joint-.54+.018*fleck)))
			*smoothstep(.49,.74,vein.a);
	c *= 1.-controls.w*.17*fissure*close_mask;
	float shaded = .5-.5*dot(normal,vec3(.61,0.,.79));
	float stain = texture(wash,(pos.xz+pos.y*vec2(.09,-.045))/13.).g;
	float wetness = clamp(.57*humidity+.43*shaded+.31*(stain-.5),0.,1.);
	float waterline = shore*(1.-smoothstep(.12,1.32,pos.y+.42*fleck));
	float salt = shore*(1.-smoothstep(.07,.68,abs(pos.y-1.46+.58*vein.r)));
	c *= 1.+exposed*controls.x*(.15*salt-.32*waterline-.24*vertical*wetness*smoothstep(.48,.8,stain));
	float moss_mask = smoothstep(.83,1.17,wetness+.54*vein.g+.18*fleck)*(.35+.65*up_facing);
	float lichen = smoothstep(.735,.89,chips.a+.32*(vein.r-.5))*smoothstep(.31,.62,vein.b);
	float colony = exposed*controls.z*close_mask;
	c = mix(c,vec3(.315,.39,.195),clamp(moss_mask*colony*.74,0.,1.));
	return mix(c,mix(vec3(.65,.65,.52),vec3(.69,.68,.32),vein.a),clamp(lichen*colony*.65,0.,1.));
}
