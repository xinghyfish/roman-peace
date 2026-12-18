extends SceneTree
var g
var checks=0
var errors=0
var points=0
var seats=0
var residents=0
func _initialize():call_deferred("run")
func verify(ok,message):
	checks+=1
	if not ok:
		errors+=1
		if errors<27:print("FAIL ",message)
func key(k):
	var event=InputEventKey.new()
	event.keycode=k
	event.pressed=true
	g._unhandled_input(event)
func input(k,state):
	var event=InputEventKey.new()
	event.physical_keycode=k
	event.keycode=k
	event.pressed=state
	Input.parse_input_event(event)
	Input.flush_buffered_events()
func move(k,n):
	input(k,true)
	tick(n)
	input(k,false)
func tick(n):
	for i in n:g._process(.05)
func travel():
	for n in 340:
		g._process(.05)
		if g.route.is_empty():break
func room(i):
	if g.current>=0:g.enter(-1)
	for j in g.R.SITES.size():
		if g.R.SITES[j][4]==i:g.enter(j);return
func prop(action):
	for o in g.activities.things():
		if o.act==action:return o
func place(p):
	g.player.position=p
	g.set_view()
	g.nearby()
func click(o):
	g.click(g.world_to_screen(o.area.get_center()))
	travel()
func layout(r):
	for i in r.blocks.size():
		for j in i:
			if r.blocks[i].intersects(r.blocks[j]):
				verify(false,"overlapping furniture "+str([r.id,r.blocks[i],r.blocks[j]]))
	for p in r.guest_seats:
		verify(r.people.any(func(a):return a.seated and a.position.is_equal_approx(p+Vector2(0,5))),"unoccupied guest bench "+str(p))
	for o in r.props:
		var table=o.act=="meal" and o.k!=6
		if table or o.k in [19,50] and o.p.x!=720:
			verify(r.props.any(func(b):return b.act=="sit" and b.p.distance_to(o.p)<=70) or r.guest_seats.any(func(p):return p.distance_to(o.p)<=70),"no seat near "+o.name+" "+str(o.p))
		if r.id==7 and o.act=="sit":
			verify(r.props.any(func(t):return t.act=="meal" and t.p.distance_to(o.p)<=70),"isolated tavern seat "+str(o.p))
	if r.id in [7,8]:
		for y in range(400,820,8):
			for x in [671,720,769]:
				verify(r.is_free(Vector2(x,y)),"obstructed atrium "+str([r.id,x,y]))

func run():
	change_scene_to_file("res://scenes/city.tscn")
	await scene_changed
	g=current_scene
	g.sky.set_weather(0)
	g.sky.pace(0)
	g.sky.settle()
	g.daily.update()
	g.set_process(false)
	for r in g.rooms:layout(r)
	verify(g.activities.street_animals.size()>=4,"street pets")
	for o in g.activities.street_props:
		place(o.at)
		verify(g.target.get("object")==o,"street interaction "+o.name+" "+str(o.p))
		g.navigate(g.R.START)
		verify(not g.route.is_empty(),"street access "+o.name)
		g.stop_path()
	for i in 8:
		room(i)
		var r=g.rooms[i]
		residents+=r.people.size()
		verify(r.people.size()>3 and r.people[0]==g.hosts[i],"host and guests "+str(i))
		verify(r.is_free(g.player.position) and not g.player.seated,"start "+str(i))
		verify(g.help_time==0 and g.room_intro>0,"entry hint")
		var centers=[]
		for p in [Vector2(90,278),Vector2(1349,265),Vector2(1310,775),Vector2(89,777)]:
			var q=r.free_point(p)
			var path=r.route_to(g.player.position,q)
			verify(not path.is_empty(),"gallery "+str(i))
			for step in path:
				if not r.is_free(step):verify(false,"path obstruction "+str(i));break
			place(q)
			centers.append(g.cam.position)
			var screen=g.world_to_screen(g.player.position)
			verify(Rect2(0,0,1600,960).has_point(screen),"camera clips player")
		verify(centers[1].x-centers[0].x>630 and centers[3].y-centers[0].y>391,"camera travel "+str(i))
		for o in r.props:
			points+=1
			verify(not r.route_to(g.Room.ENTRY,o.at).is_empty() and o.p.distance_to(o.at)<58.,"access to "+str(o.p))
			place(o.at)
			verify(g.target.get("object")==o,"keyboard access "+o.name+" "+str(o.p))
			if o.act=="sit":
				seats+=1
				key(KEY_E)
				verify(g.player.seated and g.player.position.distance_to(o.p)<8 and g.target.kind=="rise","seat "+str(o.p))
				key(KEY_E)
				verify(not g.player.seated and r.is_free(g.player.position),"stand "+str(o.p))
		for a in r.people:
			place(r.free_point(a.position+Vector2(0,24)))
			for n in 2:
				g.click(g.world_to_screen(a.position-Vector2(0,25)))
				verify(g.dialogue.get("title")==a.spec[1] and g.dialogue.get("text")==a.spec[6+n],"visitor dialogue "+a.spec[1])
				if not g.dialogue.is_empty():key(KEY_ESCAPE)
			if a.seated:continue
			verify(r.is_free(a.position),"guest spawn "+a.spec[1])
			if a.index>=200:
				for p in a.plan:verify(not r.route_to(a.position,p).is_empty(),"visitor route "+a.spec[1])
		for j in 460:
			g._process(.05)
			for a in r.people:
				if not a.seated and not r.is_free(a.position):
					verify(false,"person in wall "+a.spec[1]+str(a.position))
					break
			for a in r.pets:
				if a.species<2:verify(r.is_free(a.position),"pet in furniture "+a.nickname)
				else:verify(Rect2(362 if a.species==2 else 793,348,290,192).has_point(a.position),"enclosure "+a.nickname)
		for a in r.people:
			if not a.seated:verify(a.work_count>0 or a.motion>0,"guest waiting forever "+a.spec[1])
		var lamp=prop("fire")
		place(lamp.at)
		for off in [true,false]:
			g.activities.select(g.activities.item_target(lamp))
			tick(2)
			verify(lamp.node.region_enabled==off,"lamp toggle "+str(i))
		g.click(Vector2(645,51))
		travel()
		verify(g.player.position.x<350,"left tab reachable "+str(i))
		g.click(Vector2(955,51))
		travel()
		verify(g.player.position.x>1093,"right tab reachable "+str(i))
		place(g.EXIT)
		verify(g.target.kind=="leave","find exit")
	room(3)
	var washing=prop("water")
	place(washing.at)
	g.activities.select(g.activities.item_target(washing))
	verify(g.activities.wet,"wash")
	var towel=prop("towel")
	place(towel.at)
	g.activities.select(g.activities.item_target(towel))
	verify(not g.activities.wet,"dry")
	room(7)
	place(Vector2(719,684))
	var start=g.cam.position
	move(KEY_A,8)
	verify(g.cam.position.x<start.x-35,"keyboard horizontal")
	move(KEY_W,9)
	verify(g.cam.position.y<start.y-45,"keyboard vertical")
	key(KEY_Q)
	verify(g.show_details,"highlights")
	key(KEY_Q)
	var seat=prop("sit")
	place(seat.at+Vector2(0,15))
	click(seat)
	verify(g.player.seated,"click seat")
	move(KEY_S,3)
	verify(not g.player.seated and g.rooms[7].is_free(g.player.position),"move to stand")
	var food=g.activities
	var mill=prop("mill")
	var oven=prop("bake")
	g.life.stores["谷物"]=2
	place(Vector2(240,608))
	click(mill)
	verify(food.flour==1,"mill grain")
	click(oven)
	verify(oven.get("duration")==3. and food.flour==0,"fresh flour")
	tick(69)
	verify(oven.has("done"),"baking completes")
	click(oven)
	verify(food.bread>0 and not oven.has("ready"),"take bread")
	var meal=prop("meal")
	place(Vector2(715,365))
	click(meal)
	verify(food.bread==0 and food.bite>0,"eat at counter")
	var water=prop("bowl")
	place(Vector2(799,593))
	click(water)
	var drinking=false
	var cat=g.rooms[7].pets[0]
	for j in 350:
		g._process(.05)
		if cat.mode=="drink":
			drinking=true
			verify(cat.position.distance_to(water.p)<37,"cat at water")
			break
	verify(drinking,"cat drinks")
	tick(68)
	place(g.rooms[7].free_point(cat.position+Vector2(0,30)))
	g.click(g.world_to_screen(cat.position-Vector2(0,11)))
	verify(cat.follow>0 and cat.affection>0,"pet starts following")
	g.navigate(Vector2(1159,607))
	travel()
	tick(92)
	verify(cat.position.distance_to(g.player.position)<77,"pet follows around obstacles")
	room(4)
	for a in g.rooms[4].pets:
		place(Vector2(720,610))
		g.click(g.world_to_screen(a.position-Vector2(0,a.high*.5)))
		travel()
		verify(g.dialogue.get("title")==a.nickname and g.rooms[4].is_free(g.player.position),"view "+a.nickname)
		if not g.dialogue.is_empty():key(KEY_SPACE)
	g.enter(-1)
	var street_seats=0
	for o in food.street_props:
		if o.act!="sit":continue
		street_seats+=1
		place(o.at)
		food.select(food.item_target(o))
		verify(g.player.seated,"street bench")
		key(KEY_E)
		verify(g.open_cell(g.cell(g.player.position)),"stand outdoors")
	verify(street_seats>0,"available street benches")
	var dog=food.street_animals[1]
	place(g.nearest_free(dog.position+Vector2(0,31)))
	food.select(food.animal_target(dog))
	verify(dog.follow>0,"dog petting")
	print("ROOMS points=",points," seats=",seats," street_seats=",street_seats," people=",residents," animals=",food.pet_list.size()," checks=",checks," errors=",errors)
	g.finish(errors)
