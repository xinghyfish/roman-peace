shader_type canvas_item;
render_mode unshaded;
// Keep the entire flurry in a single draw. Game time stops with dialogue.
uniform vec2 origin;
uniform float seconds;
uniform float amount;
uniform bool atrium;
varying vec3 shape;
void vertex(){
	float j=float(INSTANCE_ID);
	float t=seconds;
	float z=fract(j*.618034);
	float drift=(27.+z*46.)*t+sin(t*1.43+j*4.13)*(8.+z*16.)+sin(t*.41+j*.81)*17.;
	float fall=t*(42.+z*z*105.)+6.*sin(j*3.13+t*1.68);
	vec2 p=mod(vec2(j*317.97-drift,j*107.72+fall)-origin,vec2(1660.,1010.))-vec2(30.,25.);
	float opacity=amount*(.43+.47*z)*(.91+.09*cos(t*2.7+j));
	if(atrium){
		p=origin+mod(vec2(j*47.91-drift*.41,j*103.2+fall),vec2(215.,438.))-vec2(107.,403.);
		opacity*=.82;
	}
	vec2 corner=UV*2.-1.;
	float style=mod(j,27.)<.5?2.:(z<.55?0.:1.);
	float radius=style<.5?1.24:1.+z*z*2.45;
	if(style>1.5){
		float a=t*.48+j;
		corner=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*corner;
		radius+=3.;
	}
	shape=vec3(style,radius,opacity);
	VERTEX=p-vec2(800.,480.)+corner*(radius+.7);
}
void fragment(){
	vec2 q=abs(UV*2.-1.)*(shape.y+.7);
	float d=(shape.x<.5?max(q.x,q.y):length(q))-shape.y;
	if(shape.x>1.5){
		float arm=min(q.y,abs(q.x*.8660254-q.y*.5));
		d=max(d,arm-.69);
	}
	COLOR=vec4(.98,.995,1.,shape.z*(1.-smoothstep(-.68,.68,d)));
}
