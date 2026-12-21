shader_type canvas_item;

uniform bool blacked_out = false;
uniform bool mixed = false;
uniform vec3 color : source_color;

void fragment() {
	if (blacked_out) {
		if (mixed) {
			vec4 tex = texture(TEXTURE, UV);
			COLOR = vec4(mix(color,tex.rgb,0.5), tex.a);
		} else {
			COLOR = vec4(color,texture(TEXTURE, UV).a);
		}
	} else {
		COLOR = texture(TEXTURE, UV);
	}
}
