shader_type canvas_item;

uniform float grain_strength : hint_range(0.0, 0.12) = 0.035;
uniform float grain_scale = 1.0;

float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

void fragment() {
    vec4 base = texture(TEXTURE, UV);
    float grain = hash(FRAGCOORD.xy * grain_scale) - 0.5;
    base.rgb += grain * grain_strength;
    COLOR = base;
}
