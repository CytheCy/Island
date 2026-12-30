shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

void vertex() {
	float reach = INSTANCE_CUSTOM.x;
	float d = distance(MODEL_MATRIX[3].xyz, MAIN_CAM_INV_VIEW_MATRIX[3].xyz);
	VERTEX *= 1.0 - smoothstep(reach * 0.74, reach, d);
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.87;
	SPECULAR = 0.18;
}
