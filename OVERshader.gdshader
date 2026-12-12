shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear;
uniform float intensity : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 dir = uv - vec2(0.5);
	float dist = length(dir);
	float edge = smoothstep(0.12, 0.75, dist);
	
	vec3 col = vec3(0.0);
	int samples = 8;
	float blur_strength = intensity * edge * 0.04;
	
	for (int i = 0; i < samples; i++) {
		float t = float(i) / float(samples - 1);
		vec2 offset = dir * (t * blur_strength);
		float r = texture(screen_texture, uv - offset * 1.2).r;
		float g = texture(screen_texture, uv - offset).g;
		float b = texture(screen_texture, uv - offset * 0.8).b;
		col += vec3(r, g, b);
	}
	
	col /= float(samples);
		
	col = mix(col, vec3(0.95, 0.08, 0.05), edge * intensity * 0.35);
	COLOR = vec4(col, 1.0);


}
