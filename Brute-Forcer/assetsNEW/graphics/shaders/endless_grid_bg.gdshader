shader_type canvas_item;

uniform vec2 period = vec2(4.0);
uniform vec2 speed = vec2(6.0);
uniform vec2 line_thickness = vec2(0.8, 0.8);

void fragment() {
    float lines = step(sin(SCREEN_UV.x / SCREEN_PIXEL_SIZE.x * PI / period.x - TIME * speed.x), -line_thickness.x);
    lines += step(sin(SCREEN_UV.y / SCREEN_PIXEL_SIZE.y * PI / period.y - TIME * speed.y), -line_thickness.y);
    lines = sign(lines);
    COLOR.a *= lines;
}