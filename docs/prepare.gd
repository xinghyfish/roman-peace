# Offline asset importer. Run from the project root in Godot with --headless -s docs/prepare.gd
extends SceneTree

func _init():
	for i in range(11):
		if not FileAccess.file_exists("docs/sources/%s.png" % i): continue
		var im = Image.load_from_file("docs/sources/%s.png" % i)
		im.convert(Image.FORMAT_RGBA8)
		if i in [4,5,8]:
			var s=im.get_size()/2
			for q in 4:
				var r = Rect2i(Vector2i(q%2, q/2)*s,s).grow(-3)
				var piece=im.get_region(r)
				var file = "room%d" % ((i-4)*4+q)
				if i == 8:
					file="tile%d" % q
					piece.resize(512,512,Image.INTERPOLATE_LANCZOS)
				piece.save_png("art/"+file+".png")
			continue
		var bits=BitMap.new()
		bits.create_from_image_alpha(im,0.87 if i>=9 else 0.42)
		var polys=bits.opaque_to_polygons(Rect2i(Vector2i.ZERO,im.get_size()),0.75)
		var cols=4 if i in [6,7,9] else 3
		var rows=4 if i in [6,7] else 3
		var rects={}
		for p in polys:
			var r=Rect2(p[0],Vector2.ZERO)
			for pt in p: r=r.expand(pt)
			if r.get_area()<5000: continue
			var off=r.get_center()/Vector2(im.get_size())
			var idx=int(off.x*cols)+int(off.y*rows)*cols
			if not rects.has(idx) or r.get_area()>rects[idx].get_area(): rects[idx]=r
		assert(rects.size()==cols*rows,"check atlas "+str(i)+" "+str(rects))
		for j in cols*rows:
			var r=Rect2i(rects[j]).grow(2).intersection(Rect2i(Vector2i.ZERO,im.get_size()))
			var f=im.get_region(r)
			var data=f.get_data()
			for k in range(3,data.size(),4):
				var a = data[k]
				data[k]=clampi((a-211)*8,0,255) if i>=9 else clampi(roundi((a-22)*1.12),0,255)
			f.set_data(r.size.x,r.size.y,false,Image.FORMAT_RGBA8,data)
			f.fix_alpha_edges()
			var path="obj%d" % (9*i+j)
			if i == 9: path="prop%d"%j
			if i == 10: path="obj%d"%(36+j)
			if i == 6 or i == 7:
				path = ("hero" if i==6 else "npc")+str(j)
				f.resize(roundi(r.size.x*160.0/r.size.y),160,Image.INTERPOLATE_LANCZOS)
			f.save_png("art/"+path+".png")
	quit()
