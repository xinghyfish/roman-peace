extends Node2D
const Roads=preload("res://scripts/streets.gd")
const Data=preload("res://scripts/rome.gd")
const TILE=[preload("res://art/tile0.png"),preload("res://art/tile1.png"),preload("res://art/tile2.png"),preload("res://art/tile3.png")]
const BANK=Color("c3a27e")
const STONE=Color("f7dba6")
const BORDER=Color("92674c")
const PLACES=[
	[712,225,617,761],[1210,388,1040,520],[1423,936,910,786],[1084,1064,426,447],
	[2072,1135,788,391],[2330,361,552,274],[2510,707,441,276],
	[790,1370,408,405],[822,1770,420,257],[1496,1750,605,259],[1312,2104,1100,217],
	[151,339,326,245],[2278,1800,390,202],[2310,2040,423,113],[577,1038,418,222],[1910,971,416,162]]
var shadows=[]
func cobble(r:Rect2,t:int,scale_factor:float,tint=Color.WHITE):
	draw_texture_rect_region(TILE[t],r,Rect2(r.position*scale_factor,r.size*scale_factor),tint,false,false)

func plaza(r:Rect2):
	draw_rect(r.grow(3),BORDER)
	draw_rect(r.grow(2),STONE)
	cobble(r,0,2.18)
	draw_rect(r.grow(-5),Color("a98266"),false,1.3)
	draw_rect(r.grow(-8),Color("fff1c2"),false,1.2)

func band(pts:PackedVector2Array, width:float):
	draw_polyline(pts,Color("95684f"),width+11)
	draw_polyline(pts,Color("eec894"),width+8)
	draw_polyline(pts,Color("b68e72"),width+3)
	var right=PackedVector2Array()
	var left=PackedVector2Array()
	for i in pts.size():
		var v=pts[mini(i+1,pts.size()-1)]-pts[maxi(i-1,0)]
		var shift=v.normalized().orthogonal()*width/2
		right.append(pts[i]+shift)
		left.append(pts[i]-shift)
	left.reverse()
	right.append_array(left)
	var uv=PackedVector2Array()
	for p in right: uv.append(p/362.0)
	draw_polygon(right,[Color("f8ecdc")],uv,TILE[2])

func _draw():
	cobble(Rect2(-480,-390,4300,3290),1,1.5)
	for i in [[135,606,300,415],[152,1470,290,780],[2620,1548,487,374],[2950,237,368,838],[1000,1983,507,311],[2263,270,898,670],[1321,148,724,218]]:
		cobble(Rect2(i[0],i[1],i[2],i[3]),3,1.7)
	for road in Roads.LANES: band(Roads.points(road),road[0]-8)
	for a in PLACES: plaza(Rect2(a[0],a[1],a[2],a[3]))
	# A narrow stone path runs from the street to the mosaic doorstep.
	plaza(Rect2(2535,1667,175,58))
	for i in 3:
		var p=Vector2(2596,1714+i*9)
		draw_rect(Rect2(p-Vector2(1,1),Vector2(56,11)),BORDER)
		cobble(Rect2(p,Vector2(54,8)),0,2.18)
	for x in [2576,2670]:
		draw_arc(Vector2(x,1703),8,0,TAU,28,Color("a46b52"),1.4)
		for i in 4:
			draw_line(Vector2(x,1703),Vector2(x,1703)+Vector2.from_angle(PI*.5*i)*6,Color("8c5747"),2.)
	# Borders of the Via Sacra and the ceremonial approach.
	for y in [1362,1430]:
		draw_line(Vector2(1496,y),Vector2(2830,y),Color("ae775b"),3)
		draw_line(Vector2(1496,y+3),Vector2(2830,y+3),Color("fff2c0"),1)
		for x in range(1503,2830,24):
			draw_colored_polygon([Vector2(x-5,y),Vector2(x,y-3),Vector2(x+5,y),Vector2(x,y+3)],Color("a86344"))
	for x in [2410,2748,1560,2232,1262]:
		for y in [1348,1447]:
			draw_circle(Vector2(x,y),6,BORDER)
			draw_circle(Vector2(x,y),4,STONE)
	for loc in [Vector2(1715,1249),Vector2(1578,601),Vector2(986,964),Vector2(2728,911),Vector2(2472,1397)]:
		seal(loc)
	draw_river()
	for sh in shadows:
		var p=sh[0]
		var w=sh[1]
		var h=sh[2]
		if sh[3]:
			draw_colored_polygon([p+Vector2(-w*0.46,1),p+Vector2(w*0.45,1),p+Vector2(w*0.52+18,-h*0.22),p+Vector2(w*0.47+22,-h*0.51),p+Vector2(-w*0.4,-h*0.54)],Color("492f5442"))
			draw_line(p+Vector2(-w*0.43,1),p+Vector2(w*0.43,1),Color("562e425a"),3)
		else:
			draw_set_transform(p+Vector2(w*0.06,-2),-0.09,Vector2(w*0.42,clampf(h*0.13,4,14)))
			draw_circle(Vector2.ZERO,1,Color("4124454a"))
			draw_set_transform(Vector2.ZERO)
func draw_river():
	var line=PackedVector2Array()
	for i in range(-500,2890,10): line.append(Vector2(Data.river(i),i))
	for pair in [[198,"a27a5c"],[193,"f3d395"],[180,"d8af7c"],[162,"927259"],[155,"654e4d"],[150,"2a887f"],[134,"47ada0"],[117,"43b9ae"],[88,"38a9a5"],[63,"339da4"]]:
		draw_polyline(line,Color(pair[1]),pair[0])
	var rnd=RandomNumberGenerator.new()
	rnd.seed=8861
	for i in 2400:
		var y=rnd.randf_range(-400,2810)
		var p=Vector2(Data.river(y)+rnd.randf_range(-64,55),y)
		draw_line(p,p+Vector2(rnd.randf_range(2,15),0),Color("dbfff434") if i%2 else Color("11547720"),rnd.randf_range(1,2))
	for y in Data.BRIDGES:
		var x=Data.river(y)
		plaza(Rect2(x-127,y-41,254,82))
		for a in [-1,1]:
			var p=Vector2(x-128,y+40*a)
			draw_rect(Rect2(p,Vector2(257,8)),BORDER)
			for i in range(0,257,16):
				draw_rect(Rect2(p+Vector2(i,-5),Vector2(15,9)),STONE)
				draw_rect(Rect2(p+Vector2(i,-5),Vector2(15,2)),Color("fff2c8"))
				if i%64==0:
					draw_rect(Rect2(p+Vector2(i-4,-12),Vector2(11,18)),BORDER)
					draw_rect(Rect2(p+Vector2(i-5,-13),Vector2(13,7)),STONE)

func seal(p:Vector2):
	draw_set_transform(p,0,Vector2(1.0,.57))
	for pair in [[49,2.0],[46,1.5],[37,2.0],[12,2.0]]:
		draw_arc(Vector2.ZERO,pair[0],0,TAU,80,Color("ac654694"),pair[1],true)
	for i in range(24):
		var v=Vector2.from_angle(i*TAU/24)
		var n=v.orthogonal()
		draw_colored_polygon([v*38,v*42+n*4,v*45,v*42-n*4],Color("a85f417c"))
		if i%2==0: draw_colored_polygon([v*13,v*18+n*4,v*34,v*18-n*4],Color("bb714986"))
	draw_set_transform(Vector2.ZERO)
