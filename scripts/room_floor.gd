extends Node2D
# The old north elevations are kept as murals and architectural bays.
# Floors, side galleries, pools, wall returns and the entrance have world coordinates.
const TILE=preload("res://art/tile0.png")
const SAND=preload("res://art/tile3.png")
const TRIM=["733733","51313a","6f2438","265560","994127","9f4735","245550","7e382b","81342a"]
const STONE=["f1e6d4","f8e8dc","f7dfc0","cde8eb","ffe2bc","ebb28b","e0e0cb","f4cc99","ead5b8"]
const BAY=[808,738,788,820,830,620,706,406,712]
const CUT=[252,240,249,239,256,261,244,248,492]
const MOSAICS=[
	[144,285,480,148,404,177],[148,267,472,181,350,151],
	[113,275,533,176,376,166],[76,270,610,178,421,163],
	[183,278,391,163,299,142],[173,297,416,124,331,135],
	[197,300,371,121,327,134],[196,303,365,115,288,113],[211,598,1114,340,366,116]]
var room_id
var shadows=[]
var sun_strength=1.
var last_sun=1.
var bearing=1.
var last_bearing=1.
var rain=0.
var phase=0.
var tex
var rim
var stone
func wall(s,id):
	tex=s.texture
	rim=Color(TRIM[id])
	stone=Color(STONE[id])
	var width=float(BAY[id])
	var high=width*CUT[id]/tex.get_width()
	s.centered=false
	s.region_enabled=true
	s.region_rect=Rect2(0,0,tex.get_width(),CUT[id])
	s.position=Vector2(720.-width*.5,212-high)
	s.scale=Vector2.ONE*width/tex.get_width()
func fill(r,c):draw_rect(r,c)
func edge(r,c,w=1.):draw_rect(r,c,false,w)
func ground(r,tile,col,scale=2.6):
	draw_texture_rect_region(tile,r,Rect2(r.position*scale,r.size*scale),col,false,false)
func panel(r,c,k=1.):
	edge(r,c,3.*k)
	edge(r.grow(-4),Color("ffe4a8"),2*k)
	edge(r.grow(-7),c,1.6*k)
func strip(y,x0,x1,pitch):
	fill(Rect2(x0,y-5,x1-x0,10),rim)
	for i in int((x1-x0)/pitch):
		var x=x0+i*pitch+pitch*.5
		draw_colored_polygon([Vector2(x-5,y),Vector2(x,y-3),Vector2(x+5,y),Vector2(x,y+3)],Color("fcdfa4"))
func side_wall(start,end):
	var n=roundi((end-start)/95.)
	var w=(end-start)/n
	var cap=Rect2(start,0,end-start,213)
	ground(cap,TILE,rim.lightened(.14))
	for i in n:
		var x=start+i*w
		var r=Rect2(x+6,55,w-12,127)
		fill(r,rim)
		edge(r.grow(-3),Color("b67e51"),2)
		edge(r.grow(-6),Color("e9be7c"),1)
		var p=r.get_center()
		for j in 8:
			var v=Vector2.from_angle(j*PI/4)
			var f=v.orthogonal()*3
			draw_colored_polygon([p+v*4,p+v*10+f,p+v*23,p+v*10-f],Color("d49358ab"))
		draw_arc(p,26,0,TAU,48,Color("e1ab68af"),1.2,true)
		for j in [0,w-6]:
			ground(Rect2(x+j,44,6,154),TILE,stone)
	for y in [38,183,199,207]:
		fill(Rect2(start,y,end-start,5),Color("5b3226"))
		ground(Rect2(start,y-7,end-start,10),TILE,stone)
		fill(Rect2(start,y-7,end-start,1.8),Color("ffe9b7"))
func mat(p,sz,src,col):
	var r=Rect2(p-sz*.5,sz)
	fill(r.grow(11),rim)
	edge(r.grow(8),Color("e3bb82"),2.)
	edge(r.grow(5),Color("f7e1b4"),1.5)
	draw_texture_rect_region(tex,r,src,col)
	for a in [r.position,r.end,Vector2(r.position.x,r.end.y),Vector2(r.end.x,r.position.y)]:
		draw_circle(a,3.3,Color("ffdf9b"))
func pen(r):
	ground(r.grow(8),TILE,Color("8a654f"))
	ground(r,SAND,Color("dfbd91"))
	edge(r,Color("b58256"),3)
	for i in 100:
		var p=r.position+Vector2(fposmod(i*67.1,r.size.x),fposmod(i*28.7,r.size.y))
		draw_line(p,p+Vector2(3,2),Color("78573948"),1.5)
func pool(r):
	ground(r.grow(13),TILE,Color("f1f4de"))
	panel(r.grow(11),rim)
	fill(r,Color("246372"))
	fill(r.grow(-4),Color("31898b"))
	fill(r.grow(-7),Color("45a8a1"))
	for j in 120:
		var u=fposmod(j*8.747+phase*3.,r.size.x-25)
		var q=r.position+Vector2(5+u,9+fposmod(j*29.92,r.size.y-19))
		draw_line(q,q+Vector2(5+sin(phase*3+j)*4,0),Color(.82,1.,.86,.48+.3*sin(j+phase*2.)),1.4,true)
func _draw():
	if tex==null:return
	fill(Rect2(-180,-260,1800,1500),Color("25191c"))
	ground(Rect2(0,0,1440,884),SAND if room_id==4 else TILE,stone,2.8)
	if room_id in [1,2,3,6,7]:
		var step=48 if room_id!=7 else 28
		var dy=step*.56
		for y in range(0,ceili(640./dy)):
			for x in range(ceili(760./step)):
				var p=Vector2(340+step*x+step*.5*(y%2),218+dy*y)
				if p.x<380 or p.x>1064:continue
				var v=Vector2(step*.43,0)
				var u=Vector2(0,dy*.76)
				if room_id==7:
					if (y+x)%3==0:draw_colored_polygon([p+v*.21,p+u*.23,p-v*.21,p-u*.23],Color(rim,.45))
				else:
					draw_colored_polygon([p+v,p+u,p-v,p-u],Color(rim,.13 if room_id!=6 else .24))
	if room_id==2:
		for y in [232,574]:
			var p=Rect2(649,y,142,192)
			fill(p,Color("922b39"))
			panel(p.grow(-3),Color("dca75e"))
			for side in [1,-1]:fill(Rect2(720+side*54,y+9,2,171),Color("f0bf76"))
	if room_id==3:
		for x in [400,1016]:ground(Rect2(x,262,24,518),TILE,Color("619f9e"),5.1)
	# The peripheral galleries have their own paving and geometric inlay.
	for x in [31,1093]:
		var r=Rect2(x,202,316,651)
		ground(r,TILE,stone.darkened(.094),3.6)
		panel(r.grow(-6),rim,.78)
		for j in 3:
			var q=Rect2(x+30,238+j*195,256,152)
			edge(q,rim.lightened(.29),1.3)
			edge(q.grow(-3),Color("fff1d5ad"),1.0)
			for side in [-1,1]:
				draw_circle(q.get_center()+Vector2(side*115,0),4,rim)
	for x in [361,1079]:
		fill(Rect2(x-10,208,20,657),rim)
		for dx in [-7,7]:fill(Rect2(x+dx,208,2,657),Color("f4c684"))
		for j in 48:
			var p=Vector2(x,216+13*j)
			draw_colored_polygon([p+Vector2(-3,0),p+Vector2(0,-4),p+Vector2(3,0),p+Vector2(0,4)],Color("edbe76"))
	strip(252,378,1062,18)
	strip(783,378,1062,18)
	for x in [395,1045]:
		fill(Rect2(x-1,265,2,505),Color(rim,.48))
		fill(Rect2(x+3,265,2,505),Color("ffffdc93"))
	var m=MOSAICS[room_id]
	if room_id!=4:
		mat(Vector2(720,535 if room_id==8 else 496),Vector2(m[4],m[5]),Rect2(m[0],m[1],m[2],m[3]),Color.WHITE)
	else:
		mat(Vector2(720,667),Vector2(218,92),Rect2(178,274,408,184),Color("ffffffe8"))
		for x in [352,784]:pen(Rect2(x,348,304,192))
	if room_id==3:
		for x in [101,1159]:pool(Rect2(x,342,180,244))
	# Entrance runner and light catching the worn threshold.
	var carpet=Rect2(653,735,134,143)
	fill(carpet.grow(3),Color("4f2822"))
	fill(carpet,rim)
	edge(carpet.grow(-5),Color("f6c875"),2.4)
	edge(carpet.grow(-9),Color("cd9d55"),1.4)
	for j in 3:
		var p=Vector2(720,762+j*29)
		draw_colored_polygon([p+Vector2(-14,0),p+Vector2(0,8),p+Vector2(14,0),p+Vector2(0,4)],Color("ffdd8b"))
	var edge_x=(1440.-BAY[room_id])*.5
	side_wall(0,edge_x+3)
	side_wall(1440-edge_x-3,1440)
	for x in [0,1409]:
		ground(Rect2(x,193,31,683),TILE,rim)
		for y in range(200,862,44):
			ground(Rect2(x+3,y,25,43),TILE,stone.darkened(.18))
			fill(Rect2(x+4,y,22,1),Color("ffe7b9"))
	for x in [0,781]:
		ground(Rect2(x,849,659,36),TILE,stone.darkened(.2))
		for j in 16:ground(Rect2(x+1+j*41.1,845,40,19),TILE,stone)
	for i in 4:
		ground(Rect2(659,850+i*11,122,10),TILE,stone.darkened(.055*i))
	for v in shadows:
		var p=v[0]
		var wh=v[1]
		draw_set_transform(p+Vector2(wh.y*.068,-wh.y*.062),-.06,Vector2(wh.x*.5,clampf(wh.y*.16,5.,17.)))
		draw_circle(Vector2.ZERO,1.,Color("3211263d"))
		draw_circle(Vector2(-.13,.06),.78,Color("3215212a"))
	draw_set_transform(Vector2.ZERO)
	# Angled shafts of light fade into the floor.
	last_sun=sun_strength
	last_bearing=bearing
	for x in [68,380,945]:
		var a=Vector2(x,212)
		var h=Vector2(261*bearing,466)
		var w=Vector2(85,0)
		draw_polygon([a,a+w,a+w*1.6+h,a+h],[Color(1.,.955,.71,.25*sun_strength),Color(1.,.955,.77,.225*sun_strength),Color("fff4c900"),Color("fff4c900")])
