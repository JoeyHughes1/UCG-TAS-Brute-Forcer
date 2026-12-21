shader_type canvas_item;

void light() {
	LIGHT.rgb = vec3((LIGHT_COLOR.r + LIGHT_COLOR.g + LIGHT_COLOR.b) * (1.0 / 3.0) * LIGHT_ENERGY);
	LIGHT.a = 1.0;
}
