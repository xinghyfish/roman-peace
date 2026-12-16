# Rebuild the sprite pack from the five original 4 by 4 sheets.
# Run from the project root with Godot --headless --script docs/prepare_rooms.gd.
extends SceneTree
func _init():
	DirAccess.make_dir_recursive_absolute("res://art/rooms")
	for category in ["tavern","civic","animals","seated","accents"]:
		var sheet=Image.load_from_file("docs/rooms/%s.png"%category)
		sheet.convert(Image.FORMAT_RGBA8)
		var mask=BitMap.new()
		mask.create_from_image_alpha(sheet,.60)
		var squares=[]
		for poly in mask.opaque_to_polygons(Rect2i(Vector2i.ZERO,sheet.get_size()),1.):
			var r=Rect2(poly[0],Vector2.ZERO)
			for p in poly:r=r.expand(p)
			if r.get_area()>6900:squares.append(Rect2i(r).grow(2))
		print(category," parts=",squares.size())
		if squares.size()!=16:
			print(squares)
			quit(1)
			return
		squares.sort_custom(func(a,b):return a.get_center().y<b.get_center().y)
		for row in 4:
			var items=squares.slice(4*row,4*row+4)
			items.sort_custom(func(a,b):return a.get_center().x<b.get_center().x)
			for col in 4:
				var r=items[col].intersection(Rect2i(Vector2i.ZERO,sheet.get_size()))
				var part=sheet.get_region(r)
				var bytes=part.get_data()
				for k in range(3,bytes.size(),4):
					bytes[k]=clampi(roundi((bytes[k]-35.)*255./220.),0,255)
				part.set_data(r.size.x,r.size.y,false,Image.FORMAT_RGBA8,bytes)
				part.fix_alpha_edges()
				var file="art/rooms/%s%d.png"%[category,4*row+col]
				part.save_png(file)
	quit()
