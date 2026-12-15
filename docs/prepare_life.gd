# Godot 4.8 --headless --script docs/prepare_life.gd
# Use the large connected alpha islands, not nominal cell boundaries.
extends SceneTree
const SLOT=Vector2i(132,168)
func _init():
	for i in 9:
		var sheet=Image.load_from_file("docs/life/%s.png"%i)
		sheet.convert(Image.FORMAT_RGBA8)
		var mask=BitMap.new()
		mask.create_from_image_alpha(sheet,0.7)
		var rects=[]
		for poly in mask.opaque_to_polygons(Rect2i(Vector2i.ZERO,sheet.get_size()),1.0):
			var r=Rect2(poly[0],Vector2.ZERO)
			for p in poly:r=r.expand(p)
			if r.get_area()>2850:rects.append(Rect2i(r).grow(2))
		assert(rects.size()==(12 if i==8 else 24))
		rects.sort_custom(func(a,b):return a.get_center().y<b.get_center().y)
		for who in (1 if i==8 else 2):
			var out=Image.create(4*SLOT.x,3*SLOT.y,false,Image.FORMAT_RGBA8)
			var biggest=0
			for r in rects.slice(12*who,12*who+12):biggest=maxi(biggest,r.size.y)
			for row in 3:
				var start=who*12+row*4
				var cells=rects.slice(start,start+4)
				cells.sort_custom(func(a,b):return a.get_center().x<b.get_center().x)
				for col in 4:
					var rect=cells[col].intersection(Rect2i(Vector2i.ZERO,sheet.get_size()))
					var tile=sheet.get_region(rect)
					var bytes=tile.get_data()
					for k in range(3,bytes.size(),4):
						bytes[k]=clampi((bytes[k]-151)*3,0,255) if i==0 else clampi(int((bytes[k]-28)*1.17),0,255)
					tile.set_data(rect.size.x,rect.size.y,false,Image.FORMAT_RGBA8,bytes)
					tile.fix_alpha_edges()
					if i==8:
						tile.save_png("art/life/item%d.png"%(4*row+col))
						continue
					var wh=Vector2i((Vector2(rect.size)*160.0/biggest).round())
					assert(wh.x<=SLOT.x)
					tile.resize(wh.x,wh.y,Image.INTERPOLATE_LANCZOS)
					out.blit_rect(tile,Rect2i(Vector2i.ZERO,wh),SLOT*Vector2i(col,row)+Vector2i((SLOT.x-wh.x)/2,SLOT.y-3-wh.y))
			if i!=8:out.save_png("art/life/walk%d.png"%(i*2+who))
	print("192 directional poses, 12 city objects")
	quit()
