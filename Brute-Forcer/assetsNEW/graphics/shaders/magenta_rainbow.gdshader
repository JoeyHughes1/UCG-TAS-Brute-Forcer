shader_type canvas_item;

uniform vec3 key : source_color = vec3(1.0, 0.0, 1.0);
uniform float threshold = 0.01;
uniform sampler2D gradient : repeat_enable, filter_linear;
uniform float speed = 1.0;

void fragment() {
	vec3 cycled_color = texture(gradient, vec2(TIME * speed, 0.0)).rgb;
	float keyed = step(threshold, length(COLOR.rgb - key));
	COLOR.rgb = mix(cycled_color, COLOR.rgb, keyed);
}