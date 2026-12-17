shader_type canvas_item;
render_mode unshaded;
// The extra height belongs to the entrance storey. Preserve roofs, pediments,
// bases and steps. Curved amphitheatre arcades have a varying starting height.
uniform vec4 strip; // source top, bottom, extra, arc rise, in source pixels
uniform vec4 portal; // centre, half width, new half width (u), curve power
uniform vec2 rear;
uniform float rear_extra;
varying vec4 tint;
void vertex(){tint=COLOR;}
float compress(float y,float top,float foot,float extra) {
	return y-extra*clamp((y-top)/(foot-top+extra),0.,1.);
}
void fragment(){
	float x=UV.x;
	float dx=x-portal.x;
	float w=dx<0.?portal.x:1.-portal.x;
	float xx=abs(dx);
	float u=portal.x+sign(dx)*(xx<portal.z ? xx*portal.y/portal.z : portal.y+(xx-portal.z)*(w-portal.y)/(w-portal.z));
	float y=UV.y*(1./TEXTURE_PIXEL_SIZE.y+strip.z+rear_extra);
	if(rear_extra>0.)y=compress(y,rear.x,rear.y,rear_extra);
	float curve=strip.w*pow(abs(2.*x-1.),portal.w);
	y=compress(y,strip.x+curve,strip.y+curve,strip.z);
	vec2 p=vec2(u,y*TEXTURE_PIXEL_SIZE.y);
	vec2 texel=p/TEXTURE_PIXEL_SIZE;
	vec2 snap=(floor(texel)+smoothstep(vec2(.12),vec2(.88),fract(texel)))*TEXTURE_PIXEL_SIZE;
	COLOR=texture(TEXTURE,snap)*tint;
}
