extends RefCounted
# Run as a project argument: Godot --path . -- --tour-test
const R=preload("res://scripts/rome.gd")
var g
var failures=0
var shots=false
func check(ok:bool,msg):
	if not ok:
		print("FAIL ",msg)
		failures+=1
func snap(label:String):
	if not shots:return
	g.set_view()
	g.cam.force_update_scroll()
	g.atmosphere.update(.0)
	g.hud.queue_redraw()
	await g.get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img=g.get_viewport().get_texture().get_image()
	img.save_png(ProjectSettings.globalize_path("res://.build/"+label+".png"))
func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._unhandled_input(e)
func movement(k,pressed):
	var e=InputEventKey.new()
	e.keycode=k
	e.physical_keycode=k
	e.pressed=pressed
	Input.parse_input_event(e)
	Input.flush_buffered_events()
func run(world):
	g=world
	g.sky.set_weather(0)
	g.sky.pace(0)
	g.sky.settle()
	g.daily.update()
	shots=DisplayServer.get_name()!="headless"
	await g.get_tree().process_frame
	g.set_process(false)
	g.clock=1.23
	await snap("city")
	key(KEY_M)
	await snap("map")
	if shots:
		for site in R.SITES.size():check(g.hud.site_at(g.hud.pin(R.SITES[site]))==site,"map hit "+R.SITES[site][5])
	key(KEY_R)
	await snap("water_map")
	key(KEY_R)
	key(KEY_ESCAPE)
	check(not g.show_map,"close map")
	key(KEY_V)
	check(g.muted and AudioServer.is_bus_mute(0),"mute")
	key(KEY_V)
	check(not g.muted and not AudioServer.is_bus_mute(0),"unmute")
	movement(KEY_D,true)
	g._process(0.05)
	movement(KEY_D,false)
	check(g.player.position.x>R.START.x+5,"walk right with D")
	g.visit(14)
	check(g.route.size()>170,"cross-city destination")
	movement(KEY_LEFT,true)
	movement(KEY_SHIFT,true)
	var x=g.player.position.x
	g._process(0.05)
	movement(KEY_LEFT,false)
	movement(KEY_SHIFT,false)
	check(g.route.is_empty() and g.player.position.x<x-10,"manual sprint overrides path")
	g.player.position=R.START
	if shots:
		g.map_toggle()
		g.click(g.hud.pin(R.SITES[1]))
		check(not g.show_map and not g.route.is_empty(),"map click to pantheon")
		g.stop_path()
	for i in 6:
		g.player.position=Vector2(2210,1340-i*15)
		check(g.open_cell(g.cell(g.player.position)),"passage under arch")
	g.player.position=Vector2(2580,1198)
	g._process(.05)
	check(g.site_sprites[0].modulate.a<.9,"rear occlusion")
	g.player.position=R.START
	g._process(.05)
	check(g.site_sprites[0].modulate.a>.95,"opacity restored")
	for i in R.SITES.size():
		var d=R.SITES[i]
		g.player.position=R.START
		g.visit(i)
		check(not g.route.is_empty(),"route "+d[5])
		for step in g.route:
			if not g.open_cell(g.cell(step)):
				check(false,"blocked path "+d[5])
				break
		if g.route.is_empty():continue
		g.player.position=g.route[-1]
		g.stop_path()
		g.nearby()
		check(g.target.get("site")==i,"entrance "+d[5]+" "+str(g.target)+" landing "+str(g.player.position))
		if d[4]<0:
			if g.target.get("site")==i:
				g.interact()
				if d[0]==78:
					check(g.water.mode==1,"water control")
					for n in 3:g.interact()
				else:
					check(g.dialogue.get("text")==d[7],"observation "+d[5])
					g.interact()
			continue
		g.enter(i)
		check(g.current==i and g.room_id()==d[4],"room "+d[5])
		if d[4]==R.HOUSE:
			check(g.active_people().is_empty() and g.activities.things().size()>=20,"private residence")
			await snap("room8")
		else:
			check(g.active_people().size()>=4 and g.hosts[d[4]] in g.active_people(),"host and visitors "+d[5])
			await snap("room%d"%d[4])
			var a=g.active_people()[0]
			g.player.position=a.position+Vector2(-30,26)
			g.nearby()
			key(KEY_E)
			check(g.dialogue.get("title")==a.spec[1],"talk "+d[5])
			if d[4] in [1,2,7]:await snap("dialog%d"%d[4])
			key(KEY_SPACE)
		g.player.position=g.EXIT
		g.nearby()
		check(g.target.get("kind")=="leave","exit "+d[5])
		g.enter(-1)
		check(g.current==-1 and g.player.get_parent()==g.city,"return "+d[5])
		check(g.open_cell(g.cell(g.player.position)),"return landing "+d[5])
	for a in g.citizens:
		g.player.position=R.START
		g.navigate(a.position)
		check(not g.route.is_empty(),"citizen path "+a.spec[1])
		g.stop_path()
		g.player.position=a.position
		g.nearby()
		check(g.target.get("actor")==a,"citizen "+a.spec[1])
		if g.target.get("actor")!=a:continue
		for n in 2:
			key(KEY_E)
			check(g.dialogue.get("text")==a.spec[6+n],"line "+a.spec[1])
			key(KEY_ESCAPE)
	for p in [Vector2(2210,1300),Vector2(2430,1427),Vector2(733,545),Vector2(2870,1985)]:
		check(g.open_cell(g.cell(p)),"open arch / street "+str(p))
	for p in [Vector2(2580,1280),Vector2(1594,1100),Vector2(R.river(785),785),Vector2(2222,16)]:
		check(not g.open_cell(g.cell(p)),"solid "+str(p))
	for y in R.BRIDGES:
		check(g.open_cell(g.cell(Vector2(R.river(y),y))),"bridge "+str(y))
	g.help_time=0
	g.notice_time=0
	g.player.face=0
	g.player.advance(0,0,Vector2.ZERO)
	for p in [Vector2(1696,1222),Vector2(1000,957),Vector2(614,575),Vector2(1920,614),Vector2(1910,1998),Vector2(2290,1399),Vector2(2760,945),Vector2(2734,2170),Vector2(765,1716),Vector2(2380,1996),Vector2(2888,2181),Vector2(2672,2086),Vector2(2566,2011),Vector2(805,1700),Vector2(2778,2118)]:
		g.player.position=g.nearest_free(p)
		g.set_view()
		g.nearby()
		await snap("loc%d"%int(p.x))
		if int(p.x)==2734:
			key(KEY_R)
			await snap("water")
			key(KEY_R)
	g.player.position=R.START
	g.set_view()
	g.nearby()
	g.set_process(true)
	g.click(g.world_to_screen(Vector2(2580,1327)))
	await g.get_tree().create_timer(1.55).timeout
	check(g.current==0,"actual mouse entry")
	if g.current>=0:
		key(KEY_ESCAPE)
		await g.get_tree().create_timer(.55).timeout
		check(g.current==-1,"actual keyboard leave")
	var people=g.citizens.size()
	for r in g.rooms:people+=r.people.size()
	print("TOUR sites=",R.SITES.size()," rooms=",g.rooms.size()," actors=",people," errors=",failures)
	g.finish(failures)
