shader_type canvas_item;

uniform vec4 water_shallow : source_color = vec4(0.36, 0.56, 0.66, 1.0);
uniform vec4 water_deep    : source_color = vec4(0.18, 0.29, 0.36, 1.0);
uniform vec4 foam_color    : source_color = vec4(0.95, 0.93, 0.86, 1.0);
uniform vec4 sun_color     : source_color = vec4(1.00, 0.94, 0.78, 1.0);
uniform float wave_speed     = 0.7;
uniform float wave_height    = 7.0;
uniform float wave_freq      = 0.018;
uniform float foam_strength  = 0.35;
uniform float glint_strength = 0.45;
uniform float night_mix      : hint_range(0.0, 1.0) = 0.0;

varying vec2 world_pos;

void vertex() {
    world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
    float w = sin(world_pos.x * wave_freq + TIME * wave_speed) * wave_height;
    w += sin(world_pos.x * wave_freq * 2.3 - TIME * wave_speed * 0.7) * wave_height * 0.35;
    VERTEX.y += w;
}

void fragment() {
    float depth = UV.y;
    vec3 col = mix(water_shallow.rgb, water_deep.rgb, depth);

    // رغوة عند السطح
    float n = sin(world_pos.x * 0.07 + TIME * 1.4) * 0.5 + 0.5;
    float foam = smoothstep(0.82, 1.0, depth + n * foam_strength);
    col = mix(col, foam_color.rgb, foam);

    // وميض شمس
    float glint = pow(max(0.0, sin(world_pos.x * 0.13 + TIME * 0.9)), 8.0);
    glint *= smoothstep(0.35, 0.75, depth);
    col += sun_color.rgb * glint * glint_strength;

    // مزج ليلي (يتحكم به day_night.gd)
    col = mix(col, col * vec3(0.45, 0.55, 0.80), night_mix);

    COLOR = vec4(col, 1.0);
}