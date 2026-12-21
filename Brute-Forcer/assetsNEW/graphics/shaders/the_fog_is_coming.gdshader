shader_type canvas_item;

uniform sampler2D fog_mask;
uniform float mask_scale = 0.0;
uniform vec2 scroll_speed = vec2(0.0);

void fragment() {
	COLOR = texture(TEXTURE, UV + scroll_speed * TIME);
	COLOR.a -= texture(fog_mask, UV).r * mask_scale;
}