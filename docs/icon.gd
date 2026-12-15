extends SceneTree
func _init():
	var im = Image.create(512,512,false,Image.FORMAT_RGBA8)
	for y in 512:
		for x in 512:
			var d=Vector2(x-256,y-256).length()
			if d<=250: im.set_pixel(x,y,Color("ffda89") if d>238 or (d>222 and d<225) else Color("193638"))
	var portrait=Image.load_from_file("art/hero0.png")
	portrait.resize(385,755,Image.INTERPOLATE_LANCZOS)
	im.blend_rect(portrait,Rect2i(0,0,385,512),Vector2i(62,62))
	for y in 512:
		for x in 512:
			var d=Vector2(x-256,y-256).length()
			if d>250: im.set_pixel(x,y,Color.TRANSPARENT)
			elif d>238: im.set_pixel(x,y,Color("ffda89"))
	im.save_png("art/icon.png")
	quit()
