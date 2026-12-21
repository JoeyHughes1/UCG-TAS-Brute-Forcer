shader_type canvas_item;
//render_mode skip_vertex_transform;

uniform sampler2D color_texture : repeat_enable;
uniform sampler2D normal_texture : hint_normal, repeat_enable;
uniform vec2 frames = vec2(1, 1);
uniform float fps = 1.0;
uniform vec2 tile_size = vec2(512.0);
uniform float normal_depth = 1.0;

varying vec2 world_vertex;

void vertex() {
	world_vertex = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	float current_frame = floor(TIME * fps);
	vec2 frame_coord = vec2(
		mod(current_frame, frames.x),
		floor(current_frame / frames.x)
	);

	vec2 tile = fract(world_vertex / tile_size);

	vec2 uv = (tile + frame_coord) / frames;

	COLOR *= texture(color_texture, uv);
	NORMAL_MAP = texture(normal_texture, uv).rgb;
	NORMAL_MAP_DEPTH = normal_depth;
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
