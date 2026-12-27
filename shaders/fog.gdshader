shader_type canvas_item;

uniform vec4 fog_color : source_color = vec4(0.88, 0.90, 0.86, 0.24);
uniform float fog_speed = 0.025;
uniform float fog_scale = 0.012;

void fragment() {
    float wave = sin(UV.x * 26.0 + TIME * fog_speed) * 0.5 + 0.5;
    float bands = sin(UV.y * 15.0 - TIME * fog_speed * 0.7) * 0.5 + 0.5;
    float alpha = smoothstep(0.35, 0.95, wave * 0.55 + bands * 0.45) * fog_color.a;
    COLOR = vec4(fog_color.rgb, alpha);
}
