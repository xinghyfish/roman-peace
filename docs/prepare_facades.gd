extends SceneTree
# Godot --headless --path . --script docs/prepare_facades.gd
# Keep the source pixels: no scaling, perspective correction or in-game padding.
const SHEETS={
	"sanctuaries":[24,6,3,41],
	"homes":[45,44,43,27],
	"temples":[17,37,36,13],
	"civic":[16,18,20,9],
	"street":[42,28,29,8],
	"arcades":[7,12,38,11],
	"porticoes":[1,19,21,22],
}
func _init():
	DirAccess.make_dir_recursive_absolute("res://art/facades")
	for name in SHEETS:
		var sheet=Image.load_from_file("docs/facades/"+name+".png")
		sheet.convert(Image.FORMAT_RGBA8)
		var mask=BitMap.new()
		mask.create_from_image_alpha(sheet,.59)
		var bounds=Rect2i(Vector2i.ZERO,sheet.get_size())
		var objects=[]
		for poly in mask.opaque_to_polygons(bounds,1.):
			var rect=Rect2(poly[0],Vector2.ZERO)
			for p in poly:rect=rect.expand(p)
			if rect.get_area()>50000.:objects.append(Rect2i(rect).grow(2).intersection(bounds))
		if objects.size()!=4:
			push_error("Expected four silhouettes in "+name+"; got "+str(objects))
			quit(1)
			return
		objects.sort_custom(func(a,b):return a.get_center().y<b.get_center().y)
		for row in 2:
			var pair=objects.slice(row*2,row*2+2)
			pair.sort_custom(func(a,b):return a.get_center().x<b.get_center().x)
			for col in 2:
				var id=SHEETS[name][row*2+col]
				var rect=pair[col]
				var part=sheet.get_region(rect)
				var pixels=part.get_data()
				# Discard stray transparent speckles outside the antialiased edges.
				for i in range(3,pixels.size(),4):
					pixels[i]=clampi(roundi((pixels[i]-43.)*(255./212.)),0,255)
				part.set_data(rect.size.x,rect.size.y,false,Image.FORMAT_RGBA8,pixels)
				part.fix_alpha_edges()
				print("CHECK ",id," ",rect)
				if part.save_png("art/facades/obj%d.png"%id)!=OK:
					quit(1)
					return
	quit()
