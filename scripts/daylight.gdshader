shader_type canvas_item;
render_mode unshaded;
uniform sampler2D surface : hint_screen_texture, filter_linear, repeat_disable;
uniform float sunlight=1.;
uniform float twilight=0.;
uniform float cloud=0.;
uniform float rain=0.;
uniform float snow=0.;
uniform float mist=0.;
uniform float bearing=0.;
uniform float hours=12.;
uniform float seconds=0.;
uniform float flash=0.;
uniform float interior=0.;
uniform vec2 origin;
uniform int lamp_count=0;
uniform vec4 lamps[24];
void fragment(){
	vec2 q=UV*vec2(1600.,960.);
	vec2 w=q+origin;
	vec3 paint=textureLod(surface,SCREEN_UV,0.).rgb;
	float luma=dot(paint,vec3(.25,.62,.13));
	float sun=sunlight;
	float dusk=twilight*(1.-.72*cloud);
	float outside=1.-interior;
	float midnight=1.-sun;
	float grey=clamp(cloud*.81+rain*.28,0.,1.)*(1.-interior*.64);
	// An indigo night retains the values and hue separation of the pixel palette.
	vec3 night=paint*vec3(.26,.375,.63)+vec3(.017,.036,.078)+luma*vec3(.034,.038,.065);
	night=mix(night,paint*vec3(.56,.48,.49)+vec3(.075,.051,.059),interior);
	vec3 day=paint*vec3(1.,.997,.982);
	day=mix(day,mix(paint,vec3(luma),.26)*vec3(.64,.755,.86)+vec3(.016,.04,.078),grey);
	day=mix(day,paint*vec3(.79,.88,.97)+vec3(.075,.079,.08),outside*snow*.78);
	vec3 scene=mix(night,day,sun);
	float side=clamp(.5+bearing*(.5-UV.x),0.,1.);
	vec3 amber=paint*vec3(1.10,.705,.485)+vec3(.077,.025,.05);
	vec3 rose=paint*vec3(1.025,.805,.70)+vec3(.063,.032,.048);
	scene=mix(scene,mix(hours<12.?rose:amber,scene,.33*(1.-side)),dusk*.84);
	scene+=vec3(.16,.078,.018)*dusk*pow(max(0.,side-.36*UV.y),3.);
	float wave=sin(w.x*.005+w.y*.004+seconds*.15)+.46*cos(w.x*.009-w.y*.007+seconds*.23);
	scene*=1.-.091*outside*sun*cloud*smoothstep(-.42,.9,wave);
	// Recover local albedo in lamplight, then add a warm centre and soft bloom.
	float glow=0.;
	float light=0.;
	for(int i=0;i<24;i++){
		if(i>=lamp_count)break;
		vec4 l=lamps[i];
		vec2 d=(q-l.xy)/l.z;
		float r2=dot(d,d);
		float power=clamp(1.-r2,0.,1.);
		light+=power*power*l.w;
		glow+=max(0.,1.-sqrt(r2)*2.9)*l.w;
	}
	scene=mix(scene,paint*vec3(1.17,.82,.48)+vec3(.10,.043,.012),clamp(light,0.,.91));
	scene+=min(1.,glow*glow)*vec3(.38,.22,.055);
	float vapour=.55+.16*sin(w.x*.004+w.y*.009-seconds*.15)+.09*cos(w.x*.011+w.y*.005+seconds*.21);
	scene=mix(scene,mix(vec3(.34,.42,.57),vec3(.85,.87,.85),sun),mist*outside*(vapour-.2*UV.y));
	scene+=vec3(.59,.74,1.)*flash*(1.-.82*interior)*(1.-UV.y*.57);
	COLOR=vec4(scene,1.);
}
