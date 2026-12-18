extends SceneTree
# Reads the same scene players enter. Run via docs/atlas/build.py --capture.
const OUT="res://.build/atlas/"
var g
func _initialize():call_deferred("capture")
func relative(t):
	return t.resource_path.trim_prefix("res://")
func citizen(a):
	var tasks=[]
	if g.life.ROUNDS.has(a.index):
		for job in g.life.ROUNDS[a.index]:tasks.append(job[2])
	elif a.activity!="":tasks.append(a.activity)
	return {"name":a.spec[1],"role":a.spec[2],"image":relative(a.portrait),"line":a.spec[6],"tasks":tasks,
		"choices":[g.talk.Voices.LINES[a.index][0],g.talk.Voices.LINES[a.index][2]]}
func plate(name):
	g.hud.queue_redraw()
	g.cam.force_update_scroll()
	g.atmosphere.update(0.)
	await process_frame
	await RenderingServer.frame_post_draw
	var path=ProjectSettings.globalize_path(OUT+"captures/"+name+".png")
	if root.get_texture().get_image().save_png(path)!=OK:
		push_error(path)
		quit(1)
func capture():
	DirAccess.make_dir_recursive_absolute(OUT+"captures")
	seed(1450421)
	change_scene_to_file("res://scenes/city.tscn")
	await scene_changed
	g=current_scene
	g.set_process(false)
	var first=[g.sky.year,g.sky.month,g.sky.day,g.sky.minutes]
	g.sky.set_weather(0)
	g.sky.set_time(612)
	g.sky.pace(0)
	g.sky.settle()
	g.daily.update()
	for i in 8:g._process(.05)
	var data={"moments":["greeting","response","choices","dusting","covered","winter_walk"],
	"errands":g.talk.ERRANDS.size(),"depth":g.sky.MAX_DEPTH,"snow_rate":g.sky.SNOW_RATE,"winter_chance":g.sky.COLD_SPELL,
	"captures":[24,45,41,0,9,78,15,29],"start":first,"sites":{},"rooms":{},"people":[],"animals":[],"roads":g.Roads.LANES,
	"river":[],"weather":g.sky.SKY,"speeds":g.sky.SPEEDS,"days":g.sky.RAIN_DAYS,"mm":g.sky.RAIN_MM,
	"branches":g.water.BRANCH,"policies":g.water.PROFILES,"splits":[],"min_door":INF,"profiles":g.doors.size(),
	"street_seats":g.activities.street_props.filter(func(o):return o.act=="sit").size(),"nights":g.daily.NIGHT_TEXT.values()}
	for split in g.water.SPLITS:data.splits.append([roundi(split.x*100),roundi(split.y*100),roundi(split.z*100)])
	for y in range(0,2501,20):data.river.append([roundi(g.R.river(y)),y])
	for door in g.doors:data.min_door=minf(data.min_door,door[2])
	for a in g.citizens:data.people.append(citizen(a))
	for a in g.activities.pet_list:
		data.animals.append({"name":a.nickname,"kind":a.species,"room":a.room.id if a.room else -1,"image":relative(a.frames[0])})
	for i in g.R.SITES.size():
		var s=g.R.SITES[i]
		var t=g.site_sprites[s[0]].texture
		data.sites[str(s[0])]={"name":s[5],"latin":s[6],"x":s[1],"y":s[2],"room":s[4],"image":relative(t),"line":s[7]}
		if s[4]<0:continue
		var r=g.rooms[s[4]]
		var people=[]
		var props=[]
		for a in r.people:people.append(citizen(a))
		for p in r.props:props.append([p.name,p.act,relative(p.texture)])
		data.rooms[str(r.id)]={"site":s[0],"hours":g.daily.OPEN[r.id] if r.id<g.daily.OPEN.size() else [],
			"props":props,"people":people,"zones":r.zones,"seats":props.filter(func(p):return p[1]=="sit").size()}
	var f=FileAccess.open(OUT+"game.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(data,"\t",true)+"\n")
	f.close()
	print("ATLAS sites=",data.sites.size()," rooms=",data.rooms.size()," pets=",data.animals.size())
	if DisplayServer.get_name()!="headless":
		g.hud.hide()
		g.player.hide()
		for i in g.R.SITES.size():
			var s=g.R.SITES[i]
			if s[4]<0:continue
			g.enter(i)
			for n in 4:g._process(.05)
			g.cam.zoom=Vector2.ONE*1.075
			g.cam.position=Vector2(720,447)
			await plate("room%d"%s[4])
			g.enter(-1)
		g.player.show()
		for id in data.captures:
			var pos=g.site_sprites[id].position
			g.player.position=g.nearest_free(pos+Vector2(15,25))
			g.set_view()
			for obj in g.objects:obj[0].modulate.a=1.
			await plate("street%d"%id)
		await moments()
	g.finish()

# The street sequence uses the normal clock, speech and snow simulation.
# Capture it last so that its errands and footsteps cannot affect the site plates.
func moments():
	# Restart the day. Walking through the nine interiors above advances every
	# outdoor route, which would otherwise change who meets at the entrance.
	seed(1450421)
	change_scene_to_file("res://scenes/city.tscn")
	await scene_changed
	g=current_scene
	g.set_process(false)
	g.sky.set_weather(0)
	g.sky.settle()
	g.player.position=g.R.START
	g.help_time=0.
	g.set_view()
	for n in 38:g._process(.05)
	if g.social.pair.is_empty() or g.social.speaker()!=g.citizens[0]:
		push_error("Missing guard's greeting")
		return
	await plate("greeting")
	for n in 65:g._process(.05)
	if g.social.pair.is_empty() or g.social.speaker()!=g.citizens[2]:
		push_error("Missing boy's reply")
		return
	await plate("response")
	var boy=g.citizens[2]
	g.player.position=g.nearest_free(boy.position+Vector2(43,12))
	g.set_view()
	g.nearby()
	g.click(g.world_to_screen(boy.position-Vector2(0,26)))
	if g.dialogue.get("speaker")!=boy:
		push_error("Unable to capture the messenger")
		return
	g.talk.choose(g,0)
	await plate("choices")
	g.interact()
	g.player.position=g.R.START
	g.set_view()
	g.sky.change_month(-3)
	g.sky.set_weather(g.sky.SNOW)
	g.sky.settle()
	g.sky.pace(3)
	for n in 23:g._process(.05)
	await plate("dusting")
	for n in 224:g._process(.05)
	await plate("covered")
	g.sky.pace(1)
	g.navigate(Vector2(2120,1396))
	for n in 23:g._process(.05)
	await plate("winter_walk")
