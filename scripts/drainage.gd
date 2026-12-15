extends Node2D
# Surface gutters disappear under grates. Only the exposed reaches are visible in street view.
const MASONRY=preload("res://art/life/item10.png")
var water
func _draw():
	if water==null:return
	var t=water.elapsed
	for drain in water.drains:
		var a=drain[0]
		var p=drain[1]
		var flow=water.rate[drain[2]]
		var b=Vector2(p.x-6,p.y)
		draw_line(a,b,Color("775e4d"),5,true)
		draw_line(a,b,Color("68bbbb"),clampf(flow*2.7,1.3,4.6),true)
		for i in 3:
			var u=fposmod(t*flow*.85+.33*i,1.0)
			draw_line(a.lerp(b,u),a.lerp(b,minf(u+.12,1)),Color("c1f6ef"),1,true)
		draw_rect(Rect2(p-Vector2(8,4),Vector2(16,9)),Color("533f37"))
		for i in 5:draw_line(p+Vector2(i*3-6,-4),p+Vector2(i*3-6,4),Color("b99a70"),1.4)
	embankment(t)
	fields(t)

func embankment(t):
	var gate=water.OUTLET
	var start=gate-Vector2(0,4)
	var river=Vector2(649,1706)
	# Low stone retaining walls tie the mouth into the river quay.
	for side in [-1,1]:
		for j in range(4,-1,-1):
			var q=gate+Vector2(side*(46+j*8),-6-j*3.8)
			draw_texture_rect_region(MASONRY,Rect2(q-Vector2(6,17),Vector2(13,20)),Rect2(5,3,51,86))
			draw_line(q+Vector2(-6,3),q+Vector2(6,3),Color("6039279d"),1.4)
	var direction=(river-start).normalized()
	var side=direction.orthogonal()
	var end=start.lerp(river,.63)
	draw_line(start,end,Color("754e3a"),32,true)
	draw_line(start,end,Color("d6af7b"),29,true)
	draw_line(start,end,Color("97634b"),24,true)
	for i in 8:
		var q=start.lerp(end,i/8.)
		for s in [-1,1]:
			draw_line(q+side*s*12,q+side*s*15,Color("775845"),1.2)
			draw_line(q+side*s*12+direction,q+side*s*15+direction,Color("ffdfad"),1.1)
	var c=Color("397778")
	var faded=Color("54b7a728")
	var v=side*11
	draw_polygon([start+v,start-v,end-v,end+v],[c,c,c,c])
	draw_polygon([end+v,end-v,river-v*1.7,river+v*1.7],[c,c,faded,faded])
	for i in 37:
		var u=fposmod(i*.071+t*water.outfall*.77,1.)
		var a=start.lerp(river,u)+side*(9.+6*u*u)*sin(i*12.24)
		var foam=Color(.76,.95,.86,.75-u*.44)
		draw_line(a,a+direction*(4+4*sin(t*2+i)),foam,1.2,true)
	for i in 5:
		var age=fposmod(t*.71+i*.2,1.)
		draw_set_transform(end.lerp(river,age),-.17,Vector2(1,.45))
		draw_arc(Vector2.ZERO,5+age*34,0,TAU,30,Color(.86,1,1,(1.-age)*.54),1.3,true)
	draw_set_transform(Vector2.ZERO)

func channel(a,b,flow,t):
	var d=(b-a).normalized()
	var n=d.orthogonal()
	draw_line(a,b,Color("72452f"),9,true)
	draw_line(a,b,Color("d79e66"),7,true)
	draw_line(a,b,Color("79553f"),5.7,true)
	draw_line(a,b,Color("489b98"),clampf(4.4*flow,1.7,5.2),true)
	var length=a.distance_to(b)
	for j in int(length/14.):
		var p=a+d*(j*14.)
		for side in [-1,1]:
			draw_line(p+n*side*3,p+n*side*4.5,Color("79513b"),1,true)
		var u=fposmod(t*flow*35+j*14,length)
		draw_line(a+d*u,a+d*minf(length,u+6),Color("afeae5"),1.15,true)
func fields(t):
	var flow=water.rate.z
	# Each spout empties into a stone-lined receptacle. The irrigation channel
	# passes beneath a paved crossing and reappears on the south side.
	for i in 3:
		var q=water.TANK+Vector2((i-1)*34,7)
		draw_rect(Rect2(q-Vector2(11,4),Vector2(22,9)),Color("885d40"))
		draw_rect(Rect2(q-Vector2(10,3),Vector2(20,7)),Color("eac28c"))
		draw_rect(Rect2(q-Vector2(8,2),Vector2(16,4)),Color("30585c"))
		if i<2:
			for k in 5:draw_line(q+Vector2(k*3-6,-2),q+Vector2(k*3-6,2),Color("b19575"),1.2)
	channel(Vector2(2600,1992),Vector2(2898,1992),flow,t)
	channel(Vector2(2898,1992),Vector2(2898,2002),flow,t)
	for y in [2002,2051]:
		draw_rect(Rect2(2888,y-3,20,7),Color("704f37"))
		for j in 6:draw_line(Vector2(2890+j*3,y-3),Vector2(2890+j*3,y+3),Color("cdac80"),1.4)
	var a=water.FIELD-Vector2(114,58)
	channel(a,a+Vector2(222,0),flow,t)
	for i in 4:
		var p=a+Vector2(i*74,0)
		channel(p,p+Vector2(0,64),flow,t)
