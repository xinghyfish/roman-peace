extends SceneTree
# Start at the temple of Castor and Pollux, then follow actual city paths.
# Godot --path . --write-movie .build/fronts.avi --fixed-fps 30 --script tests/renewal_preview.gd
var g
var errors=0
func _initialize():call_deferred("demo")
func pause_for(seconds):await create_timer(seconds).timeout
func key(k):
	var event=InputEventKey.new()
	event.keycode=k
	event.pressed=true
	g._unhandled_input(event)
func arrive():
	for i in 500:
		if g.route.is_empty() and not g.transition:break
		await process_frame
	await pause_for(.24)
func mark(ok,what):
	if not ok:errors+=1
	print("VISIT " if ok else "FAIL ",what," ",g.player.position," ",g.target.get("label","")," frame ",Engine.get_process_frames())
func walk(p):
	g.navigate(p)
	await arrive()
	mark(g.player.position.distance_to(p)<8,"walk")
func enter_room(id):
	key(KEY_E)
	await arrive()
	mark(g.room_id()==id,"enter "+str(id))
	if g.room_id()!=id:
		g.finish(1)
		return
	await pause_for(1.7)
func demo():
	change_scene_to_file("res://scenes/city.tscn")
	await scene_changed
	g=current_scene
	g.sky.set_weather(0)
	g.sky.settle()
	g.help_time=0
	g.player.position=g.nearest_free(Vector2(1795,1565))
	g.set_view()
	await pause_for(2.3)
	await walk(Vector2(1874,1697))
	g.visit(24)
	await arrive()
	mark(g.target.get("site")==24,"Vestals")
	await pause_for(2.25)
	key(KEY_F)
	await arrive()
	mark(g.target.get("site")==g.R.HOME,"home")
	await pause_for(2.2)
	await enter_room(g.R.HOUSE)
	await walk(Vector2(721,464))
	await pause_for(1.45)
	g.click(Vector2(645,51))
	await arrive()
	mark(g.player.position.x<300,"office")
	await pause_for(1.5)
	key(KEY_ESCAPE)
	await arrive()
	key(KEY_M)
	g.hud.map_focus=27
	await pause_for(1.15)
	g.click(g.hud.pin(g.R.SITES[27]))
	await arrive()
	mark(g.target.get("site")==27,"tavern")
	await pause_for(1.85)
	await enter_room(7)
	g.click(g.world_to_screen(Vector2(488,674)))
	await arrive()
	mark(g.player.seated,"bench")
	await pause_for(2.25)
	if g.player.seated:key(KEY_E)
	await walk(Vector2(712,431))
	await pause_for(1.95)
	g.click(Vector2(955,51))
	await arrive()
	mark(g.player.position.x>1100,"east room")
	await pause_for(2.4)
	g.finish(errors)
