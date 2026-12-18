extends Node2D
const LOAVES=preload("res://art/rooms/tavern10.png")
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
var shift=""
var usual=""
var pause_walk=0.
var stop_number=0
var face=0
var frames:Array=[]
var clock=0.0
var pose=0
var seated=false
var seat_type=0
var seat_frames=[]
var plan=[]
var task=0
var work_left=0.0
var working=false
var conversing=false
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
	var item=prop if working and not conversing and prop!="" else cargo
	var h=Vector2(9,-17+bob)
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
		"bread","bake":
			draw_texture_rect(LOAVES,Rect2(h-Vector2(11,7),Vector2(21,16)),false)
		"stone","repair","dig":
			var end=h+Vector2(8,5-9*beat)
			draw_line(h-Vector2(5,1),end,Color("84452a"),2.6,true)
			draw_line(end-Vector2(3,3),end+Vector2(3,3),Color("575560"),4,true)
			if beat<-.27:
				for j in 4:draw_circle(end+Vector2(j*4,cos(beat*6+j)*4),1.3,Color("ffe8bc"))
	draw_set_transform(Vector2.ZERO)

func sit(which:int):
	seated=true
	seat_type=which
	face=0
	seat_frames.clear()
	for i in 4:seat_frames.append(load("res://art/rooms/seated%d.png"%(which*4+i)))
	queue_redraw()

func _draw():
	var bob=.65*sin(clock*2.6+index*5) if motion<=.02 else -abs(sin(step_phase*PI*.5))*2.1
	if working and not conversing and prop in ["pick","dig","knead","shape","repair"]:bob+=1.5+1.4*sin(clock*3.6+index)
	draw_set_transform(Vector2(1,-2),0,Vector2(.58*high,.15*high))
	draw_circle(Vector2(.09,0),.58,Color("361d3b46"))
	draw_circle(Vector2.ZERO,.395,Color("2e1b403f"))
	draw_set_transform(Vector2.ZERO)
	if seated:
		var moment=fposmod(clock+index*.84,9.0)
		var frame=2 if moment<.13 else (1 if moment>3.2 and moment<4.5 else (3 if moment>7 else 0))
		var tex=seat_frames[frame]
		var h=high*.90
		var w=h*float(tex.get_width())/tex.get_height()
		draw_texture_rect(tex,Rect2(-w/2,-h-1.5+bob*.4,w,h),false)
		return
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
		if shift=="watch":
			var hand=Vector2(-14 if face==3 else 14,-21+bob)
			draw_arc(hand,4.,PI,TAU,8,Color("633621"),1.35)
			draw_rect(Rect2(hand-Vector2(4,0),Vector2(8,8)),Color("774122"))
			draw_rect(Rect2(hand-Vector2(2,-1),Vector2(4,5)),Color("ffcf56"))
			draw_circle(hand+Vector2(0,3),1.65,Color("fff7c2"))
		if index<100 and index!=26 and spec[0] not in [5,6,15]:work_props(bob)
