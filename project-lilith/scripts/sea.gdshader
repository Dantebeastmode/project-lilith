shader_type spatial;
render_mode unshaded;
varying vec2 world;
void vertex(){
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}
void fragment(){
	vec2 p = world;
	float t = TIME * 0.65;
	float depth = length(vec2(min(abs(p.x), abs(p.x-22.0))*0.8,p.y));
	float swell = sin(p.y*4.0 + sin(p.x*1.4+t) + t) + 0.4*sin(p.x*4.5-p.y*6.0-t);
	vec3 deep = vec3(0.05,0.49,0.69);
	vec3 shallow = vec3(0.18,0.78,0.78);
	vec3 water = mix(shallow,deep,smoothstep(6.4,11.0,depth + swell*0.18));
	float crest = smoothstep(1.29,1.37,swell)*smoothstep(0.2,0.85,sin(p.y*13.0+p.x*0.6+t));
	ALBEDO = mix(water,vec3(0.82,1.0,1.0),crest*0.7);
}
