shader_type canvas_item;
render_mode unshaded;
// Insert pairs of matching courses at a surveyed joint. Each pass samples
// at the source aspect ratio. Neither flank of the entrance is squeezed.
uniform vec3 course; // joint, added length, half period (source pixels)
uniform int kind=0; // masonry, foliage, small objects
uniform float cover=0.;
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
	vec4 pix=textureGrad(TEXTURE,uv,vec2(step_uv.x,0.),vec2(0.,step_uv.y));
	if(cover>0. && pix.a>.05){
		// Follow the top silhouette, roof tiles and sunlit foliage. Test the
		// source alpha above a texel so eaves can gather a progressively wider rim.
		vec2 cell=floor(uv*vec2(173.,131.));
		vec3 h=fract(cell.xyx*vec3(.1031,.103,.0973));
		h+=dot(h,h.yzx+33.33);
		float grain=fract((h.x+h.y)*h.z);
		float level=cover*(.84+.22*grain);
		float above=uv.y-(.006+level*(kind==1?.068:.031));
		float rim=above<0.?1.:1.-textureLod(TEXTURE,vec2(uv.x,above),0.).a;
		float crown=1.-smoothstep(.43,.85,UV.y);
		float clay=smoothstep(.07,.22,pix.r-pix.g)*smoothstep(.26,.6,pix.r);
		float stone=smoothstep(.63,.97,pix.r)*.52;
		float leaf=smoothstep(.18,.57,pix.g)*smoothstep(-.08,.11,pix.g-pix.b);
		float cap=kind==1?leaf*crown:(kind==0?max(clay,stone)*(1.-smoothstep(.24,.54,UV.y)):0.);
		float drift=smoothstep(.64,1.16,cap*.62+level*.76+.15*grain)*smoothstep(.03,.23,cap);
		float edge=rim*crown*smoothstep(.01,.35,cover);
		vec3 snow=vec3(.76,.85,.93)+vec3(.22,.15,.07)*pix.g+grain*.039;
		pix.rgb=mix(pix.rgb,snow,clamp(.81*drift+.91*edge,0.,.96));
	}
	COLOR=pix*tint;
}
