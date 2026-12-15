shader_type canvas_item;
render_mode unshaded;
uniform float seconds = 0.0;
uniform float flow = 1.0;
uniform int kind = 34;
varying vec4 tint;
void vertex(){ tint=COLOR; }
void fragment(){
	vec2 p = UV;
	vec4 paint = texture(TEXTURE,p);
	float water = smoothstep(0.04,0.24,min(paint.g,paint.b)-paint.r);
	bool channel = kind == 15;
	bool bath = kind == 3;
	bool tank = kind == 78;
	if(channel) water *= 1.0 - step(.13,p.y);
	if(tank) water *= 1.0 - step(.32,p.y);
	if(bath) water *= step(.216,p.y)*(1.0-step(.46,p.y));
	float t=seconds*(0.35+flow*.68);
	vec2 shift=vec2(sin(p.y*105.+t*4.+cos(p.x*74.)),cos(p.x*84.-t*3.));
	shift *= vec2(.003,.0045)*clamp(flow,.35,1.3);
	float ripples=sin(p.y*211.+sin(p.x*75.+t*2.2)+t*5.6+sin(p.x*110.-t));
	vec4 shimmer=texture(TEXTURE,clamp(p+shift,vec2(0.),vec2(1.)));
	vec3 result=mix(paint.rgb,shimmer.rgb,.39*water);
	result+=vec3(.13,.25,.28)*water*(.27*ripples+smoothstep(.82,.99,ripples)*.65)*flow;
	result=mix(result,vec3(.31,.39,.36),water*.56*clamp(1.-flow,0.,1.));
	COLOR=vec4(result,paint.a)*tint;
}
