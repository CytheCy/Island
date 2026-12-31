shader_type spatial;
uniform sampler2D wash : filter_linear_mipmap, repeat_enable;
uniform sampler2D swatches : filter_nearest, repeat_disable;
uniform vec3 pigment;
uniform vec3 climate;
uniform vec3 debug_color;
uniform float reach = 100.;
varying vec3 point;

#include "res://art/rocks/stone.gdshaderinc"

void vertex() {
	float dist = length((MODELVIEW_MATRIX*vec4(0.,0.,0.,1.)).xyz);
	VERTEX *= 1.-smoothstep(reach*.81,reach,dist);
	point = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}

void fragment() {
	vec4 controls = texelFetch(swatches,ivec2(40,0),0);
	vec3 c = pigment;
	if (controls.x>=0.) {
		c = stone_finish(c,point,mat3(INV_VIEW_MATRIX)*NORMAL,climate.x,climate.y,1.,climate.z,length(VERTEX),controls);
	}
	c = min(c*COLOR.rgb,vec3(.79));
	if (debug_color.r>0.) c = debug_color;
	ALBEDO = OUTPUT_IS_SRGB ? c : pow(max(c,vec3(.01)),vec3(2.2));
	SPECULAR = .17;
	ROUGHNESS = .92-.13*climate.x-.06*climate.y;
}
