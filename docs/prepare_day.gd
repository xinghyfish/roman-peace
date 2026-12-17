extends SceneTree
# Slice the two variable-width 4 x 4 atlases in Godot using their alpha contours.
func _init():
	DirAccess.make_dir_recursive_absolute("res://art/day")
	for name in ["domus","hortus"]:
		var sheet=Image.load_from_file("docs/day/%s.png"%name)
		sheet.convert(Image.FORMAT_RGBA8)
		var bits=BitMap.new()
		bits.create_from_image_alpha(sheet,.54)
		var objects=[]
		for polygon in bits.opaque_to_polygons(Rect2i(Vector2i.ZERO,sheet.get_size()),1.):
			var box=Rect2(polygon[0],Vector2.ZERO)
			for p in polygon:box=box.expand(p)
			if box.get_area()>11500:objects.append(Rect2i(box).grow(2))
		if objects.size()!=16:
			print("FAIL ",name," ",objects)
			quit(1)
			return
		objects.sort_custom(func(a,b):return a.get_center().y<b.get_center().y)
		for row in 4:
			var cells=objects.slice(row*4,row*4+4)
			cells.sort_custom(func(a,b):return a.get_center().x<b.get_center().x)
			for col in 4:
				var rect=cells[col].intersection(Rect2i(Vector2i.ZERO,sheet.get_size()))
				var part=sheet.get_region(rect)
				var bytes=part.get_data()
				for k in range(3,bytes.size(),4):bytes[k]=clampi(roundi((bytes[k]-32.)*255./223.),0,255)
				part.set_data(rect.size.x,rect.size.y,false,Image.FORMAT_RGBA8,bytes)
				part.fix_alpha_edges()
				print("CHECK ",name,4*row+col," ",rect)
				part.save_png("art/day/%s%d.png"%[name,4*row+col])
	quit()
