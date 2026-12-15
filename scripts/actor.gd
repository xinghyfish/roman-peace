extends Node2D
const BASKET=preload("res://art/life/item5.png")
const CART=preload("res://art/life/item4.png")
const HORSE=[preload("res://art/life/item0.png"),preload("res://art/life/item1.png"),preload("res://art/life/item2.png"),preload("res://art/life/item3.png")]
const JAR=preload("res://art/prop1.png")
const SLOT=Vector2(132,168)
var portrait:Texture2D
var sheet:Texture2D
var high=48.0
var motion=0.0
var step_phase=0.0
var hero=false
var home:Vector2
var spec:Array
var index:int
var visits=0
var face=0
var frames:Array=[]
var clock=0.0
var pose=0
var plan=[]
var task=0
var work_left=0.0
var working=false
var activity=""
var prop=""
var cargo=""
var work_count=0
var path=PackedVector2Array()
var pace=35.0
var wheels=0.0
var heading=1
var completed=0
var resting=false
var pause_at=0.
var waiting_for=""

func setup(info:Array,number:int,is_player:bool=false):
	spec=info
	hero=is_player
	index=number
	if hero:
		for i in 16:frames.append(load("res://art/hero%d.png"%i))
		portrait=frames[0]
		high=57
	else:
		home=Vector2(info[3],info[4])
		position=home
		portrait=load("res://art/npc%d.png"%info[0])
		sheet=load("res://art/life/walk%d.png"%info[0])
		high=42 if info[0] in [8,9] else (56 if info[0] in [0,4] else 52)

# All characters share the same distance-based four-pose gait and cardinal facing.
func advance(t:float,_dt:float,movement:Vector2):
	clock=t
	motion=movement.length()
	if motion>.02:
		step_phase=fposmod(step_phase+motion*.079,4.)
		if absf(movement.x)>=absf(movement.y):
			face=1 if movement.x>0 else 3
			heading=1 if face==1 else -1
		else:face=0 if movement.y>0 else 2
		wheels=fposmod(wheels+motion/14.5,TAU)
	else:step_phase=0
	pose=int(step_phase)
	queue_redraw()

func wagon():
	draw_set_transform(Vector2.ZERO,0,Vector2(heading,1))
	draw_texture_rect(CART,Rect2(-54,-48,80,53),false)
	if not cargo.is_empty():
		draw_texture_rect(BASKET,Rect2(-53,-65,36,32),false)
		draw_texture_rect(BASKET,Rect2(-35,-63,31,29),false)
	var pivot=Vector2(-32,-12)
	for i in 6:
		draw_line(pivot,pivot+Vector2.from_angle(wheels+i*TAU/6)*13,Color("cd8b52"),2,true)
	draw_circle(pivot,3.3,Color("643222"))
	draw_circle(pivot,1.6,Color("ffde78"))
	draw_texture_rect(HORSE[pose],Rect2(10,-59,81,62),false)
	draw_line(Vector2(-1,-32),Vector2(74,-36),Color("653327"),1.0,true)
	draw_set_transform(Vector2.ZERO)

func work_props(bob):
	var beat=sin(clock*5.2+index)
	var item=prop if working and prop!="" else cargo
	var h=Vector2(10,-17+bob+(2.2*beat if working else 0.0))
	draw_set_transform(Vector2.ZERO,0,Vector2(-1 if face==3 else 1,1))
	match item:
		"basket","pick","sell","fruit","serve","sort":
			draw_texture_rect(BASKET,Rect2(h-Vector2(11,7),Vector2(22,19)),false)
		"pour","fill","jar","oil","bath":
			draw_texture_rect_region(JAR,Rect2(h-Vector2(7,9),Vector2(15,19)),Rect2(4,86,116,170))
			if working and item in ["pour","bath","fill"]:
				for j in 12:
					var u=fposmod(clock*1.35+j*.083,1.)
					var p=h+Vector2(7+u*22,-3-6*sin(u*PI)+u*u*17)
					draw_circle(p,1.6,Color("1e8ca9"))
					draw_circle(p-Vector2(0,.65),1,Color("c4fffb"))
		"write","scroll","study","survey","read":
			draw_set_transform(Vector2(h.x*heading,h.y),-.17+.09*beat)
			draw_rect(Rect2(-9,-5,17,11),Color("845337"))
			draw_rect(Rect2(-8,-5,16,9),Color("fff1bf"))
			for j in 3:draw_line(Vector2(-5,-3+j*2.5),Vector2(4,-3+j*2.5),Color("ad7952"),.7)
			if working:draw_line(Vector2(beat*5,1),Vector2(6+beat*5,-11),Color("653538"),1.4,true)
		"flowers","weave","prune":
			for j in 6:
				var p=h+Vector2(sin(j*5)*7,-5-j%3*2)
				draw_line(h+Vector2(-4,7),p,Color("396032"),1.4)
				draw_circle(p,2.9,Color("e44d48") if j%2 else Color("fff2a0"))
		"box","deliver","pack","load","unload":
			draw_rect(Rect2(h-Vector2(10,6),Vector2(20,15)),Color("733922"))
			draw_rect(Rect2(h-Vector2(9,5),Vector2(18,13)),Color("cb7940"))
			for j in [-6,6]:draw_line(h+Vector2(j,-5),h+Vector2(j,8),Color("ffd085"),2)
		"bread","bake","knead","feed":
			draw_circle(h,8,Color("8b3f20"))
			draw_circle(h+Vector2(0,-1),7,Color("f9b951"))
			for j in 4:draw_line(h-Vector2.from_angle(j*PI/4)*6,h+Vector2.from_angle(j*PI/4)*6,Color("be662e"),1)
			if working and item=="bake":
				for j in 3:
					var u=fposmod(clock*.58+j*.33,1.)
					draw_circle(h+Vector2(3*sin(u*9),-9-u*17),2+2*u,Color(1,.98,.90,.72*(1-u)))
		"pot","shape","seal":
			draw_texture_rect(JAR,Rect2(h-Vector2(9,8),Vector2(20,20)),false)
		"wash","cloth","dye":
			draw_rect(Rect2(h-Vector2(12,3),Vector2(24,11)),Color("7b2340"))
			draw_rect(Rect2(h-Vector2(12,3),Vector2(24,7)),Color("cc4057"))
			draw_line(h+Vector2(-10,1),h+Vector2(10,1),Color("ffcf79"),1)
		"stone","repair","dig":
			var end=h+Vector2(8,5-9*beat)
			draw_line(h-Vector2(5,1),end,Color("84452a"),2.6,true)
			draw_line(end-Vector2(3,3),end+Vector2(3,3),Color("575560"),4,true)
			if beat<-.27:
				for j in 4:draw_circle(end+Vector2(j*4,cos(beat*6+j)*4),1.3,Color("ffe8bc"))
		"speak","guide","cheer","watch","teach","greet","call","lead":
			var hand=h+Vector2(6,-10+5*beat)
			draw_line(h,hand,Color("7f3d2c"),4.8,true)
			draw_line(h,hand,Color("eca15c"),2.9,true)
			draw_circle(hand,2.8,Color("ffbf84"))
	draw_set_transform(Vector2.ZERO)

func _draw():
	var bob=.65*sin(clock*2.6+index*5) if motion<=.02 else -abs(sin(step_phase*PI*.5))*2.1
	if working and prop in ["pick","dig","knead","shape","repair","prune"]:bob+=2.6+2.4*sin(clock*5.2+index)
	draw_set_transform(Vector2(1,-2),0,Vector2(.58*high,.15*high))
	draw_circle(Vector2(.09,0),.58,Color("361d3b46"))
	draw_circle(Vector2.ZERO,.395,Color("2e1b403f"))
	draw_set_transform(Vector2.ZERO)
	if hero:
		portrait=frames[face*4+pose]
		var w=high*portrait.get_width()/portrait.get_height()
		draw_set_transform(Vector2(0,-2),0,Vector2(1,.37))
		draw_arc(Vector2.ZERO,19,0,TAU,44,Color("854728a0"),3.0,true)
		draw_arc(Vector2.ZERO,19,0,TAU,44,Color("ffed97"),1.45,true)
		draw_set_transform(Vector2.ZERO)
		draw_texture_rect(portrait,Rect2(-w/2,-high+bob,w,high),false)
	else:
		if index==26:wagon()
		var k=high/160.
		var row=1 if face==3 else face
		draw_set_transform(Vector2.ZERO,0,Vector2(-1 if face==3 else 1,1))
		draw_texture_rect_region(sheet,Rect2(Vector2(-66*k,-165*k+bob),SLOT*k),Rect2(Vector2(pose,row)*SLOT,SLOT))
		draw_set_transform(Vector2.ZERO)
		if index!=26 or working:work_props(bob)
