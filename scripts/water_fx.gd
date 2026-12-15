extends Node2D
const WAVE=preload("res://scripts/water.gdshader")
var network
var kind=0
var parent_sprite:Sprite2D
var volume=1.0
var phase=0.0
var source_size:Vector2
var shader_mat=ShaderMaterial.new()
var branch=0

func bind(s:Sprite2D,water,id:int):
	network=water
	parent_sprite=s
	kind=id
	branch=1 if id==3 else (2 if s.position==Vector2(2669,2113) else 0)
	source_size=s.texture.get_size()
	s.add_child(self)
	position=s.offset-source_size/2.0
	if kind==80:
		# Bank and tailrace are drawn by the ground layer.
		return
	shader_mat.shader=WAVE
	shader_mat.set_shader_parameter("kind",id)
	s.material=shader_mat
	redraw_water()

func redraw_water():
	phase=network.elapsed
	volume=network.incoming if kind in [15,78] else network.rate[branch]
	shader_mat.set_shader_parameter("flow",volume)
	shader_mat.set_shader_parameter("seconds",phase)
	queue_redraw()

func _draw():
	match kind:
		34:
			# Dolphin, upper basin, eight distinct lower curtains.
			draw_set_transform(Vector2.ZERO,0,source_size/Vector2(436,341))
			stream(Vector2(188,23),Vector2(139,128),72,7)
			for x in [114,130,160,176,265,285,304,316]:
				stream(Vector2(x,141),Vector2(x+(x-218)*.24,229+sin(x)*6),8,4)
		25:
			draw_set_transform(Vector2.ZERO,0,source_size/Vector2(505,329))
			for part in [[250,135,183,48],[250,192,239,57],[250,247,296,80],[112,249,299,48],[392,249,299,48]]:
				cascade(part[0],part[1],part[2],part[3])
		3:
			draw_set_transform(Vector2.ZERO,0,source_size/Vector2(762,506))
			cascade(381,129,171,43)
			stream(Vector2(185,135),Vector2(190,179),2,4)
			stream(Vector2(578,135),Vector2(574,179),2,4)
		79:
			draw_set_transform(Vector2.ZERO,0,source_size/Vector2(340,271))
			stream(Vector2(171,98),Vector2(171,164),0,11)
		15:
			var t=phase*104
			for j in 16:
				var x=fposmod(j*77.0-t,source_size.x)
				if x<42 or x>source_size.x-42:continue
				var y=22+4*sin(j*32.0+t*.04)
				draw_line(Vector2(x,y),Vector2(x-13,y+1),Color("a6f9ffd0"),2,true)
		78:
			draw_set_transform(Vector2.ZERO,0,source_size/Vector2(340,340))
			# The last span feeds the open tank from the east.
			draw_line(Vector2(294,31),Vector2(401,31),Color("654835"),22)
			draw_line(Vector2(294,30),Vector2(401,30),Color("e4b882"),19)
			draw_line(Vector2(294,30),Vector2(401,30),Color("238ea2"),13)
			for n in 4:
				var a=Vector2(397-fposmod(phase*93+25*n,101.),29+3*sin(n))
				draw_line(a,a-Vector2(11,0),Color("a5f7ff"),2,true)
			for i in 3:
				var start=Vector2(83+86*i,320)
				var speed=network.rate[i]
				for j in 5:
					var q=start+Vector2((j-2)*3,0)
					draw_line(q,q+Vector2(0,14+8*speed+sin(j*.4+phase*6)*4),Color("75dceae6"),2.8*speed,true)
func cascade(x,y,y2,width):
	var n=int(width/4)
	for i in n:
		var xp=x-width*.5+width*(i+.5)/n
		stream(Vector2(xp,y),Vector2(xp+(xp-x)*.21,y2),1.0,3.8,i%3==0)
func stream(start:Vector2,end:Vector2,bend:float,size:float,splash=true):
	var seed_value=start.x*.883+start.y*.73
	var speed=phase*(1.28+volume*.91)+seed_value
	var w=clampf(size*sqrt(volume),1.0,12.)
	var points=PackedVector2Array()
	for k in 14:
		var u=float(k)/13
		var p=start.lerp(end,u)
		p.y-=bend*4*u*(1-u)*(.8+.2*volume)
		p.x+=sin(u*10-speed*3.1)*u*size*.28
		points.append(p)
	draw_polyline(points,Color(.05,.58,.78,.48),w*1.6,true)
	draw_polyline(points,Color(.45,.91,.99,.68),w*.8,true)
	for j in 3:
		var k=int(fposmod(speed*.85+j*4.38,1.0)*12)
		draw_line(points[k],points[k+1],Color(.96,1,1,.89),maxf(1.3,w*.56),true)
	if not splash:return
	var r=6.0+size*.75
	for j in 5:
		var u=fposmod(speed*.68+j*.2,1.)
		var drop=end+Vector2(cos(j*6.9+seed_value)*r*1.55*u,-4*u*(1-u)*r*volume)
		draw_circle(drop,1.6+size*.10,Color(.9,1,1,.96-u*.61))
	for j in 2:
		var age=fposmod(speed*.38+j*.5,1.0)
		var arc=PackedVector2Array()
		for k in 17:
			var dir=Vector2.from_angle(TAU*k/16)
			arc.append(end+Vector2(dir.x,dir.y*.27)*r*(.5+age*1.42))
		draw_polyline(arc,Color(.78,1,1,(1-age)*.83),1.75,true)
