shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec4 col = COLOR;
	col.b *= 0.5;
	col.g *= 0.5;
	col.r += sin(TIME*2.0 + SCREEN_UV.x*9.0 + SCREEN_UV.y*2.0)*0.3;
	col.r += sin(TIME*2.0+SCREEN_UV.y + SCREEN_UV.x*1.0 +SCREEN_UV.y*5.0)*0.3;

	COLOR = texture(screen_texture,vec2(SCREEN_UV.x+(cos(TIME*6.0+SCREEN_UV.y*5.5)*0.01),SCREEN_UV.y+(cos(TIME*12.0+SCREEN_UV.x*60.0)*0.008))) * col;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
