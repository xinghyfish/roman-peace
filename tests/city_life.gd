extends SceneTree
# Deterministic city checks. Run with Godot --headless --path . --script tests/city_life.gd
var g
var errors=0
var checks=0
func _initialize():call_deferred("run")
func check(ok,msg):
	checks+=1
	if not ok:
		errors+=1
		if errors<35:print("FAIL ",msg)
func run():
	change_scene_to_file("res://scenes/city.tscn")
	await scene_changed
	g=current_scene
	g.sky.set_weather(0)
	g.sky.pace(0)
	g.sky.settle()
	g.daily.update()
	g.set_process(false)
	roads()
	verges()
	water()
	life()
	controls()
	print("CITY roads=",g.Roads.LANES.size()," actors=",g.life.actors.size()," harvests=",g.life.harvests," delivered=",g.life.deliveries," sold=",g.life.sold," checks=",checks," errors=",errors)
	g.finish(errors)

func verges():
	for i in g.blocks.size():
		var owner=g.owners[i]
		if owner[0] not in g.Layout.TREE_IDS:continue
		var p=Vector2(owner[1],owner[2])
		check(g.R.LIMIT.has_point(p) and g.Roads.clearance(p)>=g.Layout.VERGE,"trunk on street "+str(p))
		var gap=INF
		for j in g.blocks.size():
			if i==j:continue
			var b=g.blocks[j]
			gap=minf(gap,p.distance_to(p.clamp(b.position,b.end)))
		check(gap>=g.Layout.PASSAGE,"confined passage "+str(p))
	# Walk through the former trunks as well as testing the road centre lines.
	var reopened=[[2785,1306],[2823,1615],[2750,1675],[2082,1548],[1998,1564],
		[1512,1711],[1568,1715],[1874,1697],[2357,2230],[2720,2252],[2982,1812],
		[156,1494],[392,1791],[1356,1181],[1435,1942],[1929,901],[2667,527],[2947,1350],[2982,728]]
	for xy in reopened:
		var dest=g.cell(Vector2(xy[0],xy[1]))
		check(g.open_cell(dest) and not g.grid.get_point_path(g.cell(g.R.START),dest).is_empty(),"former tree blocked "+str(xy))

func roads():
	for idx in g.Roads.LANES.size():
		var road=g.Roads.LANES[idx]
		var pts=g.Roads.points(road)
		var hits={}
		for j in range(1,pts.size()):
			var a=pts[j-1]
			var b=pts[j]
			var n=ceili(a.distance_to(b)/4)
			for i in n+1:
				var p=a.lerp(b,float(i)/n)
				for k in g.blocks.size():
					if g.blocks[k].grow(road[0]*.5).has_point(p):hits[str(g.owners[k])]=true
				for off in [-1,0,1]:
					var q=p+(b-a).normalized().orthogonal()*off*minf(14,road[0]*.5-7)
					if not g.open_cell(g.cell(q)):hits["grid"]=q
		check(hits.is_empty(),"street %d blocked at %s"%[idx,hits])
	for d in g.R.SITES:
		var approach=Vector2(d[1],d[2]+26)
		check(g.open_cell(g.cell(approach)),"entrance "+d[5])
	for j in range(2324,3100,4):
		check(g.open_cell(g.cell(Vector2(j,2180))),"wagon road "+str(j))
	for i in g.blocks.size():
		for j in range(i):
			if g.owners[i]==g.owners[j] or not g.blocks[i].intersects(g.blocks[j]):continue
			# The reservoir and neighboring spans share a supporting wall at each joint.
			check(g.owners[i][0] in [15,78] and g.owners[j][0] in [15,78],"overlap "+str([g.owners[i],g.owners[j]]))
	for a in g.citizens:
		for stop in a.plan:
			var p=Vector2(stop[0],stop[1])
			check(g.open_cell(g.cell(p)),a.spec[1]+" work stop "+str(p))

func water():
	var w=g.Network.new()
	w.connect_city(g.objects)
	var basins=0
	for o in g.objects:
		if o[2] in [25,34,79]:basins+=1
	check(basins==w.intakes and basins>10,"all basins drain")
	for item in w.drains:
		var supply=false
		var drain=false
		for p in w.pipes:
			if p[1]==item[2] and item[0] in p[0]:supply=true
			if p[1]==4 and p[0][0]==item[0] and p[0][1]==item[1]:drain=true
		check(supply and drain,"inlet and outlet at "+str(item[0]))
	var level=w.storage
	w.draw_water(0,.3)
	w.tick(.5)
	check(w.storage<level,"withdrawal depletes tank")
	for mode in 4:
		check(is_equal_approx(w.SPLITS[mode].dot(Vector3.ONE),1.),"conservation at valve")
		var before=w.outfall
		w.change()
		check(w.outfall==before,"drainage lag")
		for j in 220:w.tick(.05)
		check(w.delivered.max_axis_index()==[0,1,2,0][mode],"mode "+str(mode))
		if w.mode==3:check(w.outfall<.53,"soil absorbs water")
		check(w.storage>0 and w.storage<=10,"storage stays bounded")
	check(w.sprayed>0,"river outfall")
	var fx=g.water_effects[0]
	var phase=fx.phase
	g.water.tick(.15)
	fx.redraw_water()
	check(fx.phase>phase,"animated water")

func life():
	var l=g.life
	var pos={}
	var frames={}
	var movement={}
	var blocked={}
	var resting={}
	var outages=[]
	var min_stock=0
	for a in l.actors:
		pos[a.index]=a.position
		frames[a.index]={}
		movement[a.index]=0.
		check(a.plan.size()>=3,"complete routine "+a.spec[1])
	for step in 1800:
		g.water.tick(.10)
		l.tick(.10)
		if step==130:g.enter(11)
		if step==230:
			check(g.bath_fx!=null and g.room_art.material!=null,"bath running")
			g.enter(-1)
			check(g.bath_fx==null and g.room_art.material==null,"indoor material reset")
		for a in l.actors:
			var dist=pos[a.index].distance_to(a.position)
			if dist>a.pace*.1+.1:blocked[a.index]=["jump",dist]
			movement[a.index]+=dist
			pos[a.index]=a.position
			if a.index<100 and not g.open_cell(g.cell(a.position)):blocked[a.index]=a.position
			if a.motion>.02:frames[a.index][a.pose]=true
			if a.resting:resting[a.index]=true
		var aboard=1 if g.citizens[26].cargo!="" else 0
		if 1+l.harvests!=l.current_yield+l.baskets+aboard+l.deliveries:outages.append(step)
		if 1+l.deliveries!=l.stock+l.sold:outages.append(step)
		for s in l.stores.values():min_stock=mini(min_stock,s)
	check(min_stock>=0,"trade inventories")
	check(l.routes_failed==0 and blocked.is_empty(),"walkable routes "+str(blocked))
	check(resting.size()>12,"staggered rests")
	check(outages.is_empty(),"produce conserved in every step")
	check(l.harvests>=5 and l.deliveries>=5 and l.sold>=4,"market chain")
	check(l.ferry_runs>2 and l.measured>3,"ferry and maintenance")
	check(g.water.deposits>40,"water use")
	for a in l.actors:
		check(movement[a.index]>90 and a.work_count>5,"activity "+a.spec[1])
		check(frames[a.index].size()==4,"all four poses "+a.spec[1])
		if l.TRADE.has(a.index):check(a.completed>1,"supply "+a.spec[1])
	# Isolate a shortage, then have the porter replenish the baker's input.
	var baker=g.citizens[12]
	var porter=g.citizens[4]
	baker.task=1
	porter.task=1
	l.stores["谷物"]=0
	var bread=l.stores["面包"]
	check(not l.do_trade(baker) and baker.waiting_for=="谷物" and l.stores["面包"]==bread,"cannot bake without grain")
	check(l.do_trade(porter) and l.do_trade(baker) and baker.waiting_for=="" and l.stores["谷物"]==3,"unload grain and resume baking")

func press(k):
	var event=InputEventKey.new()
	event.keycode=k
	event.pressed=true
	g._unhandled_input(event)
func controls():
	g.player.position=g.R.START
	g.set_view()
	press(KEY_R)
	check(g.water_view,"water overlay")
	press(KEY_G)
	for step in 220:g._process(.05)
	check(g.route.is_empty() and g.target.get("site")==34,"G reaches tank")
	press(KEY_E)
	check(g.water.mode==1,"E changes water split")
	var out=g.water.outfall
	for j in 90:g._process(.05)
	check(g.water.rate.x>1.3 and g.water.outfall>out,"fountain response")
	press(KEY_E)
	press(KEY_E)
	for j in 180:g._process(.05)
	check(g.water.rate.z>1.8 and g.water.outfall<.55,"field response")
	press(KEY_R)
	check(not g.water_view,"water overlay off")
	g.player.position=g.R.START
	g.set_view()
	var a=g.citizens[2]
	g.click(g.world_to_screen(a.position-Vector2(0,23)))
	for j in 180:g._process(.05)
	check(g.dialogue.get("title")==a.spec[1],"click catches moving citizen")
