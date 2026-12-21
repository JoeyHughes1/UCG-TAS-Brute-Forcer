shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float alpha = 1.0;
uniform float sleepy = 0.0;
void vertex() {
	// Called for every vertex the material is visible on.
}

float luma(vec4 color) {
  return dot(color.rgb, vec3(0.299, 0.587, 0.114));
}


void fragment() {
	vec4 scr = texture(screen_texture,vec2(SCREEN_UV.x+(cos(TIME*0.9+SCREEN_UV.y*4.5)*0.01),SCREEN_UV.y+(cos(TIME*2.0+SCREEN_UV.x*6.0)*0.008)));
	vec4 col =  scr;
	col.a = alpha;
	if (luma(col) < 1.2 - sleepy)
	{
		col = mix(col,(vec4(0.0,0.0,1.0,1.0)),sleepy);
	}
	else
	{
		col = mix(col,(vec4(0.0,0.0,0.0,1.0)),sleepy - luma(col));
	}
	COLOR = scr * col;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}

