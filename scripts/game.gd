extends Node2D
const R=preload("res://scripts/rome.gd")
const People=preload("res://scripts/people.gd")
const Actor=preload("res://scripts/actor.gd")
const Roads=preload("res://scripts/streets.gd")
const Layout=preload("res://scripts/layout.gd")
const Life=preload("res://scripts/life.gd")
const Network=preload("res://scripts/water.gd")
const WaterFX=preload("res://scripts/water_fx.gd")
const Drainage=preload("res://scripts/drainage.gd")
const CELL=8
const EXIT=Vector2(400,454)
@onready var streets=$Streets
@onready var city=$City
@onready var interior=$Interior
@onready var cam=$View
@onready var hud=$Overlay/HUD
var grid=AStarGrid2D.new()
var player=Actor.new()
var texture_cache={}
var objects=[]
var blocks:Array[Rect2]=[]
var owners=[]
var citizens=[]
var site_sprites={}
var hosts=[]
var room_art=Sprite2D.new()
var current=-1
var seen={}
var clock=0.0
var muted=false
var music:AudioStreamPlayer
var air:AudioStreamPlayer
var steps=0.0
var route=PackedVector2Array()
var nav_label=""
var nav_action=false
var target={}
var dialogue={}
var show_map=false
var transition=false
var fade=0.0
var help_time=13.0
var footstep=0
const OUTDOOR_ZOOM=1.80
var travel=0.0

var water=Network.new()
var life=Life.new()
var gutters=Drainage.new()
var water_effects=[]
var bath_fx
var water_view=false
var notice=""
var notice_time=0.0
var boats=[]
var water_sound:AudioStreamPlayer
var wagon_sound:AudioStreamPlayer
var tour
func _ready():
	get_tree().auto_accept_quit=false
	hud.game=self
	Layout.build(self)
	water.connect_city(objects)
	gutters.water=water
	streets.add_child(gutters)
	for o in objects:
		if o[2]==53:boats.append(o[0])
		if o[2] in [15,25,34,78,79]:
			var fx=WaterFX.new()
			fx.bind(o[0],water,o[2])
			water_effects.append(fx)
	build_grid()
	city.add_child(player)
	player.setup([],0,true)
	player.position=R.START
	for i in People.STREETS.size():
		var npc=Actor.new()
		city.add_child(npc)
		npc.setup(People.STREETS[i],i)
		npc.home=nearest_free(npc.home)
		npc.position=npc.home
		citizens.append(npc)
	interior.add_child(room_art)
	room_art.position=Vector2(400,240)
	for i in People.HOSTS.size():
		var npc=Actor.new()
		interior.add_child(npc)
		npc.setup(People.HOSTS[i],i+100)
		npc.hide()
		hosts.append(npc)
	life.setup(self)
	streets.queue_redraw()
	music=sound("sol",-7,true)
	air=sound("air",-6,true)
	water_sound=sound("fountain",-70,true)
	wagon_sound=sound("hooves",-70,true)
	set_view()
	nearby()
	if OS.has_feature("editor") and "--tour-test" in OS.get_cmdline_user_args():
		tour=load("res://tests/tour.gd").new()
		tour.call_deferred("run",self)

func sound(file:String,db:float=-5,loop=false):
	if not loop and (tour!=null or DisplayServer.get_name()=="headless"):return null
	var a=AudioStreamPlayer.new()
	a.stream=load("res://audio/"+file+".wav")
	a.volume_db=db
	add_child(a)
	if DisplayServer.get_name()=="headless":return a
	if loop: a.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	else: a.finished.connect(a.queue_free)
	a.play()
	return a

func toggle_mute():
	muted=not muted
	AudioServer.set_bus_mute(0,muted)
func put(id:int,x:float,y:float,w:float,site=false):
	var p=Vector2(x,y)
	var previous_count=blocks.size()
	if not texture_cache.has(id):
		var file="obj%d"%id if id<50 else "prop%d"%(id-50)
		if id>=70:file="life/item%d"%(id-70)
		if id==75:file="obj33"
		texture_cache[id]=load("res://art/"+file+".png")
	var spr=Sprite2D.new()
	spr.texture=texture_cache[id]
	var sz=spr.texture.get_size()
	var height=sz.y*w/sz.x
	spr.scale=Vector2.ONE*w/sz.x
	if id==78:
		height=258
		spr.scale.y=height/sz.y
	if id==76:
		height=43
		spr.scale.y=height/sz.y
	spr.position=p
	spr.offset=Vector2(0,-sz.y/2)
	city.add_child(spr)
	var building=id<=29 or (id>=36 and id<=44) or id==78
	if site: site_sprites[id]=spr
	if id==53:spr.reparent(streets,false)
	objects.append([spr,Rect2(x-w/2,y-height,w,height),id])
	if id!=53:streets.shadows.append([p,w,height,building and id not in [5,15,40,10]])
	if not R.LIMIT.grow(w/2).has_point(p):return
	if id==5 or id==15:
		var n=1 if id==5 else 3
		var gap=0.286*w if n==1 else 0.19*w
		var pier=(w-gap*n)/(n+1)
		for j in n+1: blocks.append(Rect2(x-w*0.5+j*(pier+gap)-5,y-22,pier+10,26))
	elif building:
		var depth=clampf(height*0.45,35,150)
		var wide=w*0.94
		if id in [0,8,18,12,14,2]:
			blocks.append(Rect2(x-w*0.48,y-depth,w*0.96,depth*0.79))
			wide=w*0.71
		blocks.append(Rect2(x-wide/2,y-depth,wide,depth+3))
	elif id==76:
		blocks.append(Rect2(x-w/2,y-height,w,height))
	elif id!=53:
		var wide=16.0 if id in [30,32,50,58,59] else w*0.76
		var depth=clampf(height*0.24,10,32)
		blocks.append(Rect2(x-wide/2-3,y-depth,wide+6,depth+3))
	for j in range(previous_count,blocks.size()):owners.append([id,x,y])
func cell(p:Vector2) -> Vector2i:
	return Vector2i((p/CELL).floor())
func center(c:Vector2i) -> Vector2:
	return Vector2(c)*CELL+Vector2.ONE*CELL/2.0
func build_grid():
	grid.region=Rect2i(0,0,420,310)
	grid.cell_size=Vector2(CELL,CELL)
	grid.offset=Vector2(4,4)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for y in grid.region.size.y:
		var yy=y*CELL+4
		var rx=R.river(yy)
		var bridge=false
		for b in R.BRIDGES:
			if abs(yy-b)<35: bridge=true
		for x in grid.region.size.x:
			if not R.LIMIT.has_point(Vector2(x*CELL+4,yy)) or (absf(x*CELL+4-rx)<83 and not bridge):
				grid.set_point_solid(Vector2i(x,y))
	# Prefer paved routes over walking straight across lawns.
	for road in Roads.LANES:
		var pts=Roads.points(road)
		for k in range(1,pts.size()):
			var a=pts[k-1]
			var b=pts[k]
			var n=ceili(a.distance_to(b)/5)
			for i in n+1:
				var c=cell(a.lerp(b,float(i)/n))
				for u in range(-2,3):
					for v in range(-2,3):
						var r=c+Vector2i(u,v)
						if grid.is_in_boundsv(r):grid.set_point_weight_scale(r,0.79)
	for b in blocks:
		var start=cell(b.position)
		grid.fill_solid_region(Rect2i(start,cell(b.end)-start+Vector2i.ONE).intersection(grid.region))
func open_cell(c:Vector2i) -> bool:
	return grid.is_in_boundsv(c) and not grid.is_point_solid(c)
func nearest_free(p:Vector2) -> Vector2:
	p=p.clamp(R.LIMIT.position+Vector2.ONE*4,R.LIMIT.end-Vector2.ONE*4)
	var c=cell(p)
	if open_cell(c):return p
	for r in range(1,41):
		for i in range(-r,r+1):
			for offset in [Vector2i(i,r),Vector2i(i,-r),Vector2i(r,i),Vector2i(-r,i)]:
				if open_cell(c+offset):return center(c+offset)
	return R.START
func set_view():
	cam.zoom=Vector2.ONE*(2.0 if current>=0 else OUTDOOR_ZOOM)
	cam.position=Vector2(400,240) if current>=0 else (player.position+Vector2(0,-88)).snapped(Vector2.ONE/OUTDOOR_ZOOM)
func world_to_screen(p:Vector2) -> Vector2:
	return (p-cam.position)*cam.zoom+Vector2(800,480)
func room_id():
	return R.SITES[current][4] if current>=0 else -1
func active_people() -> Array:
	return [hosts[room_id()]] if current>=0 else citizens
func stop_path():
	route.clear()
	nav_label=""
	nav_action=false
func navigate(p:Vector2,label_text="",act=false):
	stop_path()
	if current<0:
		var q=nearest_free(p)
		var start=cell(player.position)
		var dest=cell(q)
		route=grid.get_point_path(start,dest)
		if route.size()>1: route.remove_at(0)
		if not route.is_empty(): route.append(q)
		else:return
	else:
		route.append(room_clamp(p))
	nav_label=label_text
	nav_action=act
	help_time=0
func visit(i:int):
	var d=R.SITES[i]
	show_map=false
	navigate(Vector2(d[1],d[2]+26),d[5])
	sound("map")
func room_clamp(p:Vector2) -> Vector2:
	var margins=[90,167,113,83,78,84,121,110]
	var tops=[265,255,256,259,258,264,286,274]
	var m=margins[room_id()]
	return p.clamp(Vector2(m,tops[room_id()]),Vector2(800-m,461))
func nearby():
	target={}
	var best=1000.0
	var pos=player.position
	for a in active_people():
		var dist=pos.distance_to(a.position)
		if dist<66 and dist<best:
			best=dist
			target={"kind":"talk","actor":a,"label":"交谈 · "+a.spec[1]}
	if current>=0:
		if pos.distance_to(EXIT)<51: target={"kind":"leave","label":"回到街上"}
		return
	for i in R.SITES.size():
		var d=R.SITES[i]
		var delta=pos-Vector2(d[1],d[2]+10)
		if absf(delta.x)<d[3]*0.56 and absf(delta.y)<68: seen[i]=true
		var score=delta.length()-(14 if d[4]>=0 else 0)
		if delta.length()<21 and best>2:score=-20
		if score<best and delta.length()<=61 and delta.y>=-28:
			best=score
			target={"kind":"door" if d[4]>=0 else "look","site":i,"label":("进入 · " if d[4]>=0 else "查看 · ")+d[5]}
			if d[0]==78:target.label="调节分水　·　"+water.PROFILES[water.mode]
func interact():
	stop_path()
	help_time=0.0
	if not dialogue.is_empty():
		dialogue={}
		sound("page",-13)
		return
	if target.is_empty():return
	match target.kind:
		"door": change_room(target.site)
		"leave": change_room(-1)
		"talk":
			var a=target.actor
			var words=a.spec[6+a.visits%2]
			if a.visits%3==2:words=life.context_line(a)
			dialogue={"title":a.spec[1],"role":a.spec[2],"text":words,"image":a.portrait,"status":life.status(a)}
			a.visits+=1
			sound("hello")
		"look":
			var d=R.SITES[target.site]
			if d[0]==78:
				water.change()
				notice=water.summary()
				notice_time=4.2
				nearby()
				sound("map")
				return
			dialogue={"title":d[5],"role":d[6],"text":d[7],"image":site_sprites[d[0]].texture,"status":life.detail(d[0])}
			sound("page")
func change_room(next:int):
	if transition:return
	transition=true
	help_time=0
	stop_path()
	sound("door")
	var tween=create_tween()
	tween.tween_property(self,"fade",1.0,0.16)
	tween.tween_callback(enter.bind(next))
	tween.tween_property(self,"fade",0.0,0.20)
	tween.tween_callback(func():transition=false)
func enter(next:int):
	if next>=0:
		seen[next]=true
		current=next
		room_art.texture=load("res://art/room%d.png"%room_id())
		room_art.scale=Vector2(800,480)/room_art.texture.get_size()
		if room_id()==3:
			bath_fx=WaterFX.new()
			bath_fx.bind(room_art,water,3)
		player.reparent(interior,false)
		player.position=Vector2(400,402)
		player.face=2
		hosts[room_id()].show()
		air.volume_db=-24
	else:
		var d=R.SITES[current]
		hosts[room_id()].hide()
		if bath_fx!=null:
			bath_fx.queue_free()
			bath_fx=null
			room_art.material=null
		player.reparent(city,false)
		player.position=nearest_free(Vector2(d[1],d[2]+32))
		player.face=0
		current=-1
		air.volume_db=-6
	interior.visible=current>=0
	city.visible=current<0
	streets.visible=current<0
	player.advance(clock,0,Vector2.ZERO)
	set_view()
	nearby()
func map_toggle():
	if current>=0:return
	show_map=not show_map
	if show_map:
		stop_path()
		help_time=0
		hud.map_focus=hud.closest_site()
		hud.map_hover=-1
	sound("map")
func _unhandled_input(event):
	if transition:return
	if event is InputEventKey and event.pressed and not event.echo:
		var k=event.keycode
		if k==KEY_F11:
			var mode=DisplayServer.window_get_mode()
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if mode==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
			return
		if k==KEY_V:toggle_mute()
		if not dialogue.is_empty():
			if k in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_ESCAPE]:interact()
			return
		if k in [KEY_M,KEY_TAB]:map_toggle()
		elif k==KEY_R and current<0:toggle_water()
		elif k==KEY_G and current<0:visit(34)
		elif show_map:
			if k==KEY_ESCAPE:map_toggle()
			elif k in [KEY_ENTER,KEY_SPACE,KEY_E]:visit(hud.map_focus)
			elif k in [KEY_RIGHT,KEY_DOWN,KEY_LEFT,KEY_UP]:
				hud.map_focus=posmod(hud.map_focus+(1 if k in [KEY_RIGHT,KEY_DOWN] else -1),R.SITES.size())
				hud.map_hover=-1
		elif k in [KEY_E,KEY_SPACE,KEY_ENTER]:interact()
		elif k==KEY_ESCAPE:
			if current>=0:change_room(-1)
			elif not route.is_empty():stop_path()
			elif water_view:toggle_water()
		elif k in [KEY_H,KEY_SLASH]:
			travel=0
			help_time=0.0 if help_time>0.0 else 10.0
	if event is InputEventMouseMotion and show_map:
		hud.map_hover=hud.site_at(event.position)
		if hud.map_hover>=0:hud.map_focus=hud.map_hover
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_RIGHT:
			if show_map:map_toggle()
			elif not dialogue.is_empty():interact()
			else:stop_path()
		elif event.button_index==MOUSE_BUTTON_LEFT: click(event.position)
func toggle_water():
	water_view=not water_view
	help_time=0
	sound("map",-10)
func click(p:Vector2):
	if not dialogue.is_empty():interact();return
	if current<0 and hud.WATER.has_point(p):toggle_water();return
	if show_map:
		var idx=hud.site_at(p)
		if idx>=0:visit(idx)
		elif hud.CLOSE.has_point(p):map_toggle()
		return
	if current<0 and water_view and hud.TANK.has_point(p):visit(34);return
	if hud.SOUND.has_point(p):toggle_mute();return
	if hud.MAP.has_point(p):
		if current>=0:change_room(-1)
		else:map_toggle()
		return
	var w=(p-Vector2(800,480))/cam.zoom+cam.position
	if current>=0 and w.distance_to(EXIT)<32:
		change_room(-1)
		return
	if hud.action_box.has_point(p) and not target.is_empty():interact();return
	for a in active_people():
		if (a.position-Vector2(0,25)).distance_to(w)<35:
			if player.position.distance_to(a.position)<66:
				target={"kind":"talk","actor":a,"label":"交谈 · "+a.spec[1]}
				interact()
			else: navigate(a.position+Vector2(0,15),a.spec[1],true)
			return
	if current>=0:
		navigate(w)
		return
	for i in R.SITES.size():
		var d=R.SITES[i]
		var s=site_sprites[d[0]]
		if s.modulate.a<0.6:continue
		if w.distance_to(s.position-Vector2(0,18))<34 or s.is_pixel_opaque(s.to_local(w)):
			navigate(s.position+Vector2(0,24),d[5],true)
			return
	navigate(w)

func _process(dt):
	dt=minf(dt,0.05)
	hud.queue_redraw()
	if transition or show_map or not dialogue.is_empty():
		wagon_sound.volume_db=move_toward(wagon_sound.volume_db,-70,dt*130)
		return
	clock+=dt
	notice_time=maxf(0,notice_time-dt)
	water.tick(dt)
	life.tick(dt)
	mix_streets(dt)
	if current<0:
		gutters.queue_redraw()
		for fx in water_effects:
			if fx.parent_sprite.position.distance_squared_to(player.position)<650*650:fx.redraw_water()
		for boat in boats:boat.offset.y=-boat.texture.get_height()/2.+sin(clock*1.6+boat.position.x)*5.
	elif bath_fx!=null:bath_fx.redraw_water()
	help_time=maxf(0,help_time-dt)
	var old=player.position
	var dir=Vector2(float(down(KEY_D,KEY_RIGHT))-float(down(KEY_A,KEY_LEFT)),float(down(KEY_S,KEY_DOWN))-float(down(KEY_W,KEY_UP))).normalized()
	if dir!=Vector2.ZERO:
		stop_path()
		var amount=dir*dt*(239 if Input.is_key_pressed(KEY_SHIFT) else 150)
		if current<0:
			for dv in [Vector2(amount.x,0),Vector2(0,amount.y)]:
				if open_cell(cell(player.position+dv)):player.position+=dv
		else: player.position=room_clamp(old+amount)
	elif not route.is_empty():
		var stride=dt*(228 if current<0 else 162)
		while stride>0 and not route.is_empty():
			var dist=player.position.distance_to(route[0])
			player.position=player.position.move_toward(route[0],stride)
			stride-=dist
			if stride>=-0.0001:route.remove_at(0)
	var diff=player.position-old
	travel+=diff.length()
	if travel>110:help_time=0
	player.advance(clock,dt,diff)
	steps+=diff.length()
	if steps>=27:
		steps=0
		footstep=(footstep+1)%3
		sound("step%d"%footstep,-8)
	set_view()
	if current<0:
		for o in objects:
			var spr=o[0]
			if absf(spr.position.x-player.position.x)>600:continue
			var hide_me=player.position.y<spr.position.y and o[1].has_point(player.position-Vector2(0,25))
			if hide_me and o[2] in [5,15]:
				hide_me=spr.is_pixel_opaque(spr.to_local(player.position-Vector2(0,32)))
			spr.modulate.a=move_toward(spr.modulate.a,0.29 if hide_me else 1.0,dt*6.0)
	nearby()
	if route.is_empty() and not nav_label.is_empty():
		var perform=nav_action
		var label=nav_label
		stop_path()
		# Honour the chosen speaker even if someone else passes the destination.
		for a in active_people():
			if a.spec[1]==label and player.position.distance_to(a.position)<66:
				target={"kind":"talk","actor":a,"label":"交谈 · "+a.spec[1]}
		if perform:interact()

func mix_streets(dt):
	var volume=.0
	var trot=.0
	if current<0:
		for point in water.drains:
			var distance=player.position.distance_to(point[0])
			volume=maxf(volume,maxf(0,1.-distance/266.)*sqrt(water.rate[point[2]]))
		var river=player.position.distance_to(water.OUTLET)
		volume=maxf(volume,maxf(0,1.-river/235.)*water.outfall)
		volume=maxf(volume,maxf(0,1.-player.position.distance_to(water.TANK)/241.))
		var wagon=citizens[26]
		if wagon.motion>.01:trot=maxf(0,1.-player.position.distance_to(wagon.position)/317.)
	elif room_id()==3:volume=.78*sqrt(water.rate.y)
	for item in [[water_sound,volume*.53],[wagon_sound,trot*.43]]:
		var previous=db_to_linear(item[0].volume_db)
		item[0].volume_db=linear_to_db(maxf(.0001,lerpf(previous,item[1],1.-exp(-dt*7.))))
func down(a,b):
	return Input.is_physical_key_pressed(a) or Input.is_key_pressed(b)

var closing=false
func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		finish()

func finish(code=0):
	if closing:return
	closing=true
	set_process(false)
	set_process_unhandled_input(false)
	for child in get_children():
		if child is AudioStreamPlayer:
			child.stop()
			child.queue_free()
	await get_tree().create_timer(0.18).timeout
	get_tree().quit(code)
