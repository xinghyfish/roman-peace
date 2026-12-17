extends SceneTree
# One continuous run using the same movement, map, valve and interaction controls as the player.
var g
func _initialize():call_deferred("show_city")
func pause(seconds):await create_timer(seconds).timeout
func at_destination():
	for i in 450:
		if g.route.is_empty():break
		await process_frame
	await pause(.23)
func press(k):
	var event=InputEventKey.new()
	event.keycode=k
	event.pressed=true
	g._unhandled_input(event)
func show_city():
	change_scene_to_file("res://scenes/city.tscn")
	await scene_changed
	g=current_scene
	g.sky.set_weather(0)
	g.sky.pace(0)
	g.sky.settle()
	g.daily.update()
	await pause(1.5)
	g.navigate(Vector2(2264,1507))
	await at_destination()
	await pause(1.6)
	press(KEY_M)
	g.hud.map_focus=25
	await pause(1.4)
	press(KEY_R)
	await pause(1.8)
	press(KEY_R)
	press(KEY_ENTER)
	await at_destination()
	await pause(1.6)
	press(KEY_G)
	await at_destination()
	press(KEY_R)
	await pause(1.)
	press(KEY_E)
	await pause(1.6)
	press(KEY_E)
	await pause(.82)
	press(KEY_E)
	await pause(1.2)
	press(KEY_R)
	g.navigate(Vector2(2763,2094))
	await at_destination()
	await pause(2.6)
	g.navigate(Vector2(2890,2157))
	await at_destination()
	await pause(2.3)
	g.navigate(Vector2(2606,2149))
	await at_destination()
	await pause(1.)
	g.visit(37)
	await at_destination()
	await pause(.55)
	if g.target.get("site")==37:g.interact()
	await pause(2.5)
	if not g.dialogue.is_empty():g.interact()
	await pause(.5)
	print("WALKTHROUGH water=",g.water.mode," deliveries=",g.life.deliveries," location=",g.player.position)
	g.finish()
