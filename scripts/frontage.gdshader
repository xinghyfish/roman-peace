shader_type canvas_item;
render_mode unshaded;
// Insert pairs of matching courses at a surveyed joint. Each pass samples
// at the source aspect ratio. Neither flank of the entrance is squeezed.
uniform vec3 course; // joint, added length, half period (source pixels)
varying vec4 tint;
void vertex(){tint=COLOR;}
void fragment(){
	float y=UV.y*(1./TEXTURE_PIXEL_SIZE.y+course.y);
	float d=y-course.x;
	if(d>=course.y){
		y-=course.y;
	}else if(d>0.){
		y=course.x+course.z-abs(mod(d,2.*course.z)-course.z);
	}
	vec2 uv=vec2(UV.x,y*TEXTURE_PIXEL_SIZE.y);
	vec2 step_uv=vec2(dFdx(UV.x),dFdy(UV.y)*(1.+course.y*TEXTURE_PIXEL_SIZE.y));
	COLOR=textureGrad(TEXTURE,uv,vec2(step_uv.x,0.),vec2(0.,step_uv.y))*tint;
}
