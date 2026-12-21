shader_type canvas_item;
render_mode unshaded;

uniform float scroll_speed = 0.0;
uniform sampler2D gradient : repeat_enable, filter_nearest;

void fragment() {
	COLOR = texture(TEXTURE, UV) * texture(gradient, SCREEN_UV - vec2(TIME * scroll_speed, 0.0));
}