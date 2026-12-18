extends SceneTree
# Godot --headless --path . --script tests/day.gd
# The same suite with a window additionally exercises the drawn calendar buttons.
var g
var errors=0
var checks=0
func _initialize():call_deferred("run")
func check(ok,why):
	checks+=1
	if not ok:
		errors+=1
		if errors<30:print("FAIL ",why)
func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._unhandled_input(e)
func mouse(p):
	var e=InputEventMouseButton.new()
	e.position=p
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	g._unhandled_input(e)
	e.pressed=false
	g._unhandled_input(e)
func frames(count):
	for i in count:g._process(.05)
func profile():
	var actors=g.citizens.duplicate()
	for room in g.rooms:actors.append_array(room.people)
	var tallest=g.player.high+2.1
	for a in actors:tallest=maxf(tallest,a.high*165./160.+2.1)
	var entrances={}
	var min_gap=INF
	var home_signs=0
	for d in g.doors:
		check(d[2]>=g.Front.APERTURE-.01 and d[2]>tallest+8.,"low door "+str(d.slice(1)))
		min_gap=minf(min_gap,d[2])
		entrances[d[0]]=true
		var s=d[0]
		if d[1]==45:home_signs+=1
		if d[1] in g.Front.REBUILT:
			check(s.texture.get_width()>=450 and s.texture.get_height()>=400,"source resolution "+str(d[1]))
		if not s.has_meta("entrance"):continue
		var course=s.get_meta("course",Vector3.ZERO)
		var h=s.texture.get_height()
		check(is_equal_approx(s.scale.x*(h+course.y),s.scale.y*h),"distorted surface "+str(d[1]))
		if d[1] in [3,17,19,21,22,24,36,37,41,45]:
			check(course.y==0 and is_equal_approx(s.scale.x,s.scale.y),"stretched pediment or courtyard "+str(d[1]))
		if course.y>0:
			var spec=g.Front.ARCHES[d[1]]
			check(course.x>=spec[0] and course.x+course.z<=spec[1] and s.material!=null,"course outside opening")
		check(g.Front.hit(s,s.position+s.get_meta("entrance")-Vector2(0,d[2]*.75)),"unresponsive entrance "+str(d[1]))
	check(home_signs==1,"house sign belongs only to the player's home")
	for o in g.objects:
		if o[2] in [0,1,2,3,4,5,6,7,8,9,11,12,13,14,15,16,17,18,19,20,21,22,23,24,27,28,29,36,37,38,41,42,43,44,45]:
			check(entrances.has(o[0]),"unmeasured facade "+str(o[2]))
	check(g.target.is_empty(),"start unobstructed")
	check(g.street_lights.size()>=12,"lamps")
	print("DOOR facades=",entrances.size()," profiles=",g.doors.size()," min=",min_gap," tallest=",tallest," lamps=",g.street_lights.size()," plants=",g.foliage.size())
func climate():
	var c=g.Calendar.new(145)
	c.year=148
	c.month=1
	c.day=31
	c.change_month(1)
	check(c.month==2 and c.day==29,"Julian leap day")
	c.set_time(1439)
	c.pace(2)
	c.tick(1.)
	check(c.month==3 and c.day==1 and c.minutes==3.,"midnight")
	c.set_time(-1)
	check(c.month==2 and c.day==29 and c.minutes==1439.,"rewind")
	c.pause_time()
	c.tick(5.)
	check(c.minutes==1439.,"pause")
	c.pause_time()
	check(c.speed==2,"resume")
	c.year=145
	c.month=1
	c.day=1
	c.change_day(-1)
	check(c.year==144 and c.month==12 and c.day==31,"year")
	var sunset=c.sunset
	c.change_month(6)
	check(c.month==6 and c.sunset>sunset+2. and c.sunrise<5.,"day length")
	var today=[c.clouds.duplicate(),c.wet_day,c.start,c.stop,c.rain_type,c.foggy,c.anomaly]
	c.change_day(-13)
	c.change_day(13)
	check(today==[c.clouds,c.wet_day,c.start,c.stop,c.rain_type,c.foggy,c.anomaly],"stable forecast")
	var means=[]
	var types={}
	const YEARS=400
	for m in range(1,13):
		var wet=0.
		var mm=0.
		c.month=m
		for y in range(145,145+YEARS):
			c.year=y
			for d in range(1,c.day_count(m,y)+1):
				c.day=d
				c.plan_day()
				mm+=c.millimeters
				if c.wet_day:
					wet+=1.
					if c.automatic((c.start+c.stop)*.5)!=c.rain_type:check(false,"wet day missing")
					types[c.rain_type]=true
				else:types[c.automatic(c.sunrise)]=true
		means.append(snappedf(wet/YEARS,.01))
		check(absf(wet/YEARS-c.RAIN_DAYS[m-1])<.56,"monthly wet days "+str(m))
		check(absf(mm/YEARS-c.RAIN_MM[m-1])<c.RAIN_MM[m-1]*.15,"monthly totals "+str(m))
	check(types.size()==c.SKY.size(),"all sky conditions")
	print("DAY wet days, Jan–Dec ",means)
func controls():
	var s=g.sky
	s.set_time(550)
	s.set_weather(0)
	s.pace(1)
	s.settle()
	mouse(Vector2(50,110))
	check(g.panel.open,"click clock")
	frames(10)
	check(s.minutes==550.,"editing freezes clock")
	mouse(Vector2(1271,341))
	check(s.minutes==720 and not g.panel.dragging,"set midday")
	if DisplayServer.get_name()!="headless":
		g.hud.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		check(g.panel.buttons.size()==21,"calendar buttons")
		for j in s.SKY.size()+1:
			mouse(Vector2(1107+j%3*163,546+j/3*58))
			check(s.manual==j-1,"choose forecast "+str(j-1))
		mouse(Vector2(1473,414))
		check(s.speed==4,"24x")
		mouse(Vector2(1060,229))
		check(s.month==3 and s.manual==s.SNOW,"manual mode persists across months")
		mouse(Vector2(1457,229))
		mouse(Vector2(1076,562))
		check(s.month==4 and s.manual==-1,"resume automatic weather")
		mouse(Vector2(1440,823))
		check(not g.panel.open,"done")
		key(KEY_T)
	key(KEY_RIGHT)
	check(s.minutes==735,"15 min")
	key(KEY_ESCAPE)
	key(KEY_BRACKETLEFT)
	check(not g.panel.open and s.minutes==675.,"one hour")
	s.set_weather(-1)
	for i in s.SKY.size()+1:
		key(KEY_Y)
		check(s.manual==(i if i<s.SKY.size() else -1),"cycle "+str(i))
	s.pace(1)
	key(KEY_EQUAL)
	key(KEY_P)
	var now=s.minutes
	frames(14)
	check(s.minutes==now,"manual pause")
	key(KEY_P)
	frames(5)
	check(absf(s.minutes-now-1.)<.01,"resume at 4x")
	s.pace(0)
func stock_ok():
	var l=g.life
	var aboard=1 if g.citizens[26].cargo!="" else 0
	return 1+l.harvests==l.current_yield+l.baskets+aboard+l.deliveries and 1+l.deliveries==l.stock+l.sold
func routines():
	var s=g.sky
	s.set_weather(0)
	s.set_time(560)
	s.settle()
	frames(65)
	var deliveries=g.life.deliveries
	s.set_time(23*60+45)
	frames(620)
	check(g.active_people().size()==4,"night population "+str(g.active_people().size()))
	for a in g.active_people():
		check(a.shift=="watch" and not g.daily.words(a).is_empty(),"night shift")
	check(s.daylight==0 and g.atmosphere.lit>1,"night illumination")
	check(g.life.deliveries==deliveries and stock_ok(),"overnight load")
	g.enter(27)
	check(g.active_people().is_empty(),"tavern closed")
	s.set_time(600.)
	frames(4)
	check(g.active_people().size()==6,"tavern reopened")
	g.enter(-1)
	frames(300)
	check(g.active_people().size()==28 and g.life.deliveries>deliveries,"market resumes")
	var dry=g.water.outfall
	var level=g.activities.cistern
	g.life.soil=.18
	s.set_weather(5)
	frames(150)
	check(s.rain>.98 and g.water.outfall>dry+.29,"storm runoff")
	check(g.life.soil>.44 and g.activities.cistern>level+.18,"irrigation and impluvium")
	check(g.citizens[3].shift=="rain" and g.citizens[26].shift=="rain","shelter")
	s.set_weather(0)
	s.set_time(760)
	frames(6)
	check(g.citizens[1].shift=="lunch","lunch")
	s.set_time(845)
	frames(380)
	check(g.citizens[3].shift=="" and g.life.routes_failed==0 and stock_ok(),"work resumes with cargo intact")
	check(s.wetness<.72,"puddles drain")
	print("DAY deliveries=",g.life.deliveries," market stock=",g.life.stock," wetness=",s.wetness)
func prop(kind):
	for o in g.activities.things():
		if o.act==kind:return o
	return null
func use(kind):
	var o=prop(kind)
	g.player.position=o.at
	g.set_view()
	g.nearby()
	mouse(g.world_to_screen(o.area.get_center()))
	frames(1)
	check(o.n>0,"use "+kind)
func house():
	g.player.position=g.R.START
	key(KEY_F)
	frames(100)
	check(g.target.get("site")==g.R.HOME,"home shortcut")
	key(KEY_E)
	await create_timer(.6).timeout
	check(g.room_id()==g.R.HOUSE,"home entry")
	if g.room_id()!=g.R.HOUSE:return
	var r=g.rooms[g.R.HOUSE]
	check(r.people.is_empty() and r.pets.size()==1,"household")
	for o in r.props:
		var path=r.route_to(g.Room.ENTRY,o.at)
		check(not path.is_empty() and path[-1]==o.at and o.p.distance_to(o.at)<53.,"approach "+o.name)
		g.player.position=o.at
		g.nearby()
		check(g.target.get("object")==o,"reachable "+o.name)
	use("basin")
	use("sit")
	check(g.player.seated,"rest")
	key(KEY_E)
	use("fire")
	check(not r.lamps[0][2],"lamp toggle")
	var today=g.sky.stamp()
	use("seal")
	check(not g.activities.sealed.has(today),"no unsigned deposit")
	use("ledger")
	var received=g.activities.received()
	check(received==g.life.deliveries and received>0,"all shipments recorded")
	g.sky.change_day(1)
	frames(1)
	check(g.activities.received()==0,"separate daily shipments")
	g.sky.change_day(-1)
	frames(1)
	check(g.activities.received()==received,"rewinding preserves the ledger")
	use("count")
	use("seal")
	check(g.activities.sealed.has(today),"sealed account")
	use("archive")
	check(g.dialogue.get("text","").contains("已封存"),"archive")
	key(KEY_E)
	use("sleep")
	await create_timer(1.).timeout
	frames(2)
	check(g.sky.stamp()!=today and g.sky.minutes==420. and not g.transition,"sleep")
	check(g.activities.sealed.has(today) and g.activities.received()==0,"new ledger")
	g.enter(-1)
	print("HOME interactions=",r.props.size()," date=",g.sky.date_text()," time=",g.sky.time_text())
func run():
	change_scene_to_file("res://scenes/city.tscn")
	await scene_changed
	g=current_scene
	g.set_process(false)
	profile()
	climate()
	await controls()
	routines()
	await house()
	print("DAY checks=",checks," errors=",errors)
	g.finish(errors)
