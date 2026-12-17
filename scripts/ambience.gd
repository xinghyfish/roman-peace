extends Node2D
var room
var time=0.0
var flashes=[]
func flash(at,color):
	flashes.append([at,color,time])
func tick(t):
	time=t
	while not flashes.is_empty() and time-flashes[0][2]>1.25:flashes.pop_front()
	queue_redraw()
func _draw():
	if room!=null:
		if room.id==8:
			for i in 7:
				var u=fposmod(time*1.4+i*.229,1.)
				var p=Vector2(720+sin(i*17.46)*44,330+cos(i*3.87)*13)
				draw_set_transform(p,0.,Vector2(1.,.39))
				draw_arc(Vector2.ZERO,1.+u*11.,0.,TAU,20,Color(.78,1.,1.,(.13+room.floor_art.rain*.77)*(1.-u)),1.)
			draw_set_transform(Vector2.ZERO)
		for s in room.fountains:
			var p=s[1]
			var w=s[2].x
			var h=s[2].y
			var a=p-Vector2(w*.252,h*.61) if s[3]==22 else p-Vector2(0,h*.6)
			var b=p-Vector2(w*.29,h*.27) if s[3]==22 else p-Vector2(0,h*.35)
			draw_line(a,b,Color("6ddee4aa"),3.,true)
			for k in 4:
				var u=fposmod(time*2.+k*.25,1.)
				draw_circle(a.lerp(b,u),.86,Color("e0ffff"))
				var d=Vector2.from_angle(k*1.59)
				draw_circle(b+Vector2(d.x*6*u,-10*u*(1-u)),.88,Color("cbfffc"))
			for j in 2:
				var phase=fposmod(time*1.1+j*.5,1.)
				draw_set_transform(b,0,Vector2(1,.31))
				draw_arc(Vector2.ZERO,phase*13.,0,TAU,26,Color(.86,1,1,1.-phase),.9,true)
			draw_set_transform(Vector2.ZERO)
		for l in room.lamps:
			if not l[2]:continue
			var p=l[1]
			for i in 12:
				draw_circle(p,8+(i+1)*(5.+sin(time*5+p.x)*.29),Color(1.,.65,.15,.019))
			for j in 5:
				var u=fposmod(time*.56+j*.2,1.)
				draw_circle(p+Vector2(5*sin(j*43+time*2),-u*29),1.+.5*sin(j),Color(1.,.87,.41,(1-u)*.87))
		for j in 80:
			var p=Vector2(35+fposmod(j*355.67+time*5,1370),206+fposmod(j*47.23-time*4,635))
			draw_circle(p,1.+sin(j*89.)*.48,Color(1,.99,.79,.34+.22*sin(time*2+j)))
	for f in flashes:
		var u=(time-f[2])/1.25
		var col=Color(f[1],1.-u)
		for j in 5:
			var q=f[0]+Vector2(sin(j*89.)*(8+u*19),-15-u*(26+6*j))
			draw_line(q-Vector2(0,3),q+Vector2(0,3),col,1.5,true)
			draw_line(q-Vector2(2,0),q+Vector2(2,0),col,1.5,true)
