extends Node2D
var portrait:Texture2D
var high=48.0
var motion=0.0
var step_phase=0.0
var hero=false
var flip=false
var talkable=false
var home:Vector2
var spec:Array
var index:int
var visits=0
var face=0
var frames:Array=[]
var clock=0.0
func setup(info:Array,number:int,is_player:bool=false):
	spec=info
	hero=is_player
	index=number
	if hero:
		for i in 16: frames.append(load("res://art/hero%d.png"%i))
		portrait=frames[0]
		high=57
	else:
		home=Vector2(info[3],info[4])
		position=home
		portrait=load("res://art/npc%d.png"%info[0])
		high=39 if info[0] in [8,9] else (54 if info[0] in [0,4] else 49)

func advance(t:float,dt:float,movement:Vector2):
	clock=t
	motion=movement.length()
	if motion>0.02:
		step_phase+=motion*0.079
		if abs(movement.x)>abs(movement.y):
			face=1 if movement.x>0 else 3
		else: face=0 if movement.y>0 else 2
		flip=movement.x<0
	else: step_phase=0.0
	queue_redraw()

func _draw():
	var bob=0.7*sin(clock*2.6+index*5) if motion<=0.02 else -abs(sin(step_phase*PI*0.5))*2.1
	if hero:
		var f=[0,1,2,3][int(step_phase)%4] if motion>0.02 else 0
		portrait=frames[face*4+f]
	var w=high*portrait.get_width()/portrait.get_height()
	draw_set_transform(Vector2(1,-2),0,Vector2(0.58*high,0.15*high))
	draw_circle(Vector2(0.09,0),0.58,Color("361d3b46"))
	draw_circle(Vector2.ZERO,0.395,Color("2e1b403f"))
	draw_set_transform(Vector2.ZERO)
	if hero:
		draw_set_transform(Vector2(0,-2),0,Vector2(1,0.37))
		draw_arc(Vector2.ZERO,19,0,TAU,44,Color("854728a0"),3.0,true)
		draw_arc(Vector2.ZERO,19,0,TAU,44,Color("ffed97"),1.45,true)
		draw_set_transform(Vector2.ZERO)
	elif flip: draw_set_transform(Vector2.ZERO,0,Vector2(-1,1))
	draw_texture_rect(portrait,Rect2(-w/2,-high+bob,w,high),false)
	draw_set_transform(Vector2.ZERO)
