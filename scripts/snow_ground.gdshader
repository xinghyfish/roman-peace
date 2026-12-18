shader_type canvas_item;
render_mode unshaded;
uniform sampler2D lanes : filter_linear, repeat_disable;
uniform float cover=0.;
varying vec2 world;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,0.,1.)).xy;
}
float hash(vec2 p){
	vec3 h=fract(p.xyx*vec3(.1031,.1030,.0973));
	h+=dot(h,h.yzx+33.33);
	return fract((h.x+h.y)*h.z);
}
float bank(vec2 p){
	vec2 a=floor(p);
	vec2 b=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash(a),hash(a+vec2(1.,0.)),b.x),
	           mix(hash(a+vec2(0.,1.)),hash(a+1.),b.x),b.y);
}
void fragment(){
	vec2 p=floor(world*vec2(.75,1.))*vec2(1.33333,1.);
	// Mottling stays fixed to the paving. Traffic keeps the centres
	// of surveyed roads open longest. The Tiber is open at all depths.
	vec2 mask=texture(lanes,p/vec2(3600.,2700.)).rg;
	vec2 w=p*vec2(.68,1.);
	float powder=hash(p);
	float mounds=.46*bank(w/49.)+.32*bank(w/14.)+.14*bank(w/4.)+.08*powder;
	float filled=cover*1.16+mounds-.91-.36*mask.r;
	float edge=smoothstep(-.09,.13,filled);
	float crust=smoothstep(.02,.22,filled);
	vec3 ice=mix(vec3(.66,.76,.83),vec3(.976,.99,1.),crust);
	ice+=vec3(.081,.066,.042)*(mounds-.55)+.049*(powder-.5);
	ice+=.1*step(.986,powder);
	float amount=smoothstep(.0,.19,cover)*(.05+edge*.87-.22*mask.r);
	COLOR=vec4(ice,clamp(amount,0.,1.)*(1.-mask.g));
}
