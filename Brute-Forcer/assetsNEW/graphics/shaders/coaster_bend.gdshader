shader_type canvas_item;

uniform sampler2D stretch_curve : source_color;
uniform vec2 stretch_min;
uniform vec2 stretch_max;
uniform float stretch_scale = 1.0;

void fragment() {
	vec2 stretch = mix(stretch_min, stretch_max, texture(stretch_curve, UV.yx).r * stretch_scale);
	vec2 uv = (UV - 0.5) * stretch + 0.5;
	COLOR = texture(TEXTURE, uv);
}