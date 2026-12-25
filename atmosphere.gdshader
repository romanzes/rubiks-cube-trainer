shader_type canvas_item;
render_mode unshaded;

float bloom(vec2 p, vec2 center, float spread) {
	vec2 v = (p - center) * vec2(1.68, 1.);
	return exp(-dot(v,v)*spread);
}

void fragment() {
	float t = TIME * 0.52;
	vec3 c = vec3(.021,.028,.048);
	c += vec3(.01,.132,.145)*bloom(UV,vec2(.24,.44+.08*sin(t)),7.)*(.72+.28*sin(t));
	c += vec3(.135,.042,.148)*bloom(UV,vec2(.79,.62+.07*cos(t)),8.)*(.7+.3*cos(t*1.24));
	c += vec3(.048,.082,.21)*bloom(UV,vec2(.51,.75),12.)*(.64+.3*sin(t*.86));
	c += (fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.00584))))-.5)/255.;
	COLOR = vec4(c,1.);
}
