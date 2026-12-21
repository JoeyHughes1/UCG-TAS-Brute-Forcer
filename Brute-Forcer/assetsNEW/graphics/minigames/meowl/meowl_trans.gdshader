shader_type canvas_item;
uniform float light = 0.0;
void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec4 col = COLOR;
	
	COLOR = texture(TEXTURE,vec2(UV.x,UV.y+(cos(TIME*2.0+UV.x*20.0)*light*0.2)));
	COLOR.r += light;
	COLOR.b += light;
	COLOR.g += light;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
