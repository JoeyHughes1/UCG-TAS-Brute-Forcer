shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture;

uniform float wave_speed;
uniform float wave_amplitude;
uniform float wave_period;

void fragment() {
	float offset = sin(SCREEN_UV.y * wave_period + TIME * wave_speed) * wave_amplitude;
	vec2 uv = vec2(SCREEN_UV.x + offset, SCREEN_UV.y);
	COLOR *= texture(SCREEN_TEXTURE, uv);
}
