shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform bool styled = false;
uniform vec3 water_colors[4];
uniform float chroma = 1.;
uniform vec3 mist;
varying vec3 world;
void vertex(){
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}
void fragment(){
	float depth = UV.x;
	if (depth <= .012) discard;
	float drift = dot(world.xz,UV2)*3.1 - TIME*1.55;
	float ripple = sin(world.x*.91+sin(world.z*1.7)+TIME*.5)*.012
		+sin(world.z*4.3+drift+sin(world.x+world.z*.5))*.008 + UV.y*.018*sin(drift+sin(world.x*2.4));
	vec3 c = mix(vec3(.41,.65,.56),vec3(.13,.35,.38),smoothstep(.05,1.8,depth));
	float sky = pow(1.-abs(dot(NORMAL,VIEW)),3.);
	c = mix(c,vec3(.76,.86,.87),.52*sky)+ripple;
	if(styled) {
		float fade = 1.-smoothstep(.17,1.0,length(fwidth(world)));
		c = mix(water_colors[3],water_colors[2],smoothstep(.02,1.45,depth)*(1.-.32*UV.y));
		c = mix(vec3(dot(c,vec3(.27,.62,.11))),c,chroma);
		c = mix(c,mist,.42*sky)+ripple*fade;
	}
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(c,vec3(2.2));
	ROUGHNESS = styled ? .37 : .44;
	ALPHA = smoothstep(.01,.14,depth)*(.61+.25*smoothstep(.2,1.,depth)+sky*.13)*(styled ? .94 : 1.);
}
