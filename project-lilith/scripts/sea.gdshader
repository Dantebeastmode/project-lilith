shader_type spatial;
render_mode unshaded;

uniform float phase;
uniform float river_center = 11.0;
uniform float river_half_width = 2.0;
uniform float flow_speed = 1.15;
varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

// One occasional four-point reflection per large patch of water.
float glint(vec2 p, float time) {
	vec2 cell = floor(p);
	float seed = fract(sin(dot(cell, vec2(23.87, 53.19))) * 143.72);
	vec2 d = abs(fract(p) - 0.28 - 0.44 * vec2(seed, fract(seed * 7.17)));
	float pulse = smoothstep(0.25, 0.99, sin(2.7 * time + seed * 32.0));
	float star = min(d.x, d.y) * 5.0 + max(d.x, d.y);
	return pulse * (1.0 - smoothstep(0.04, 0.065, star));
}

void fragment() {
	float t = TIME;
	float row = round(world.y*0.5);
	float bend = max(0.0,abs(row)-1.0)*sign(row);
	float x = world.x - river_center - 2.0*round(1.95*sin(bend*0.29)*cos(phase+bend*0.13));
	float z = world.y - t * flow_speed;
	float meander = sin(1.6 * z + x) + 0.45 * sin(z * 3.6 - 2.5 * x + t);
	float bank = river_half_width - abs(x) + 0.075 * meander;
	float depth = smoothstep(-0.1, river_half_width, bank);
	float current = sin(5.0 * x + meander) + sin(2.3 * x - 0.9 * z);
	vec3 water = mix(vec3(0.18, 0.82, 0.77), vec3(0.035, 0.48, 0.69), depth);
	water += vec3(0.012, 0.037, 0.028) * current;

	// Short, curved wavelets drift downriver at two different speeds.
	float wave = sin(5.4 * z + sin(3.2 * x + t)) + 0.53 * sin(2.4 * x - 3.5 * z + t);
	float crest = smoothstep(1.34, 1.49, wave);
	float eddy = sin(4.6 * z + 2.0 * x) + 0.5 * sin(7.3 * z - t);
	float foam = 1.0 - smoothstep(0.08, 0.16, abs(bank - 0.14));
	foam *= smoothstep(-0.75, 0.55, eddy);
	float shine = glint(vec2(x, z * 0.68) / 1.85, t);
	float white = max(shine, max(foam * 0.86, crest * 0.56));
	ALBEDO = mix(water, vec3(0.88, 1.0, 0.98), white);
}
