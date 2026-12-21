shader_type canvas_item;

uniform vec2 shake_amplitude = vec2(0.0, 0.0);
uniform vec2 shake_rate = vec2(1.0, 1.0);

void vertex() {
	VERTEX += sin(shake_rate * TIME) * shake_amplitude;
}