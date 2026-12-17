extends SceneTree
# Reproducible live walkthrough. No cuts or overrides of the player position.
var g
func _initialize():
	call_deferred("demo")
func wait_seconds(seconds):
	await create_timer(seconds).timeout
func demo():
	change_scene_to_file("res://scenes/city.tscn")
	await scene_changed
	g=current_scene
	g.sky.set_weather(0)
	g.sky.pace(0)
	g.sky.settle()
	g.daily.update()
	await wait_seconds(1.9)
	g.click(g.world_to_screen(g.citizens[0].position-Vector2(0,25)))
	await wait_seconds(3.3)
	if not g.dialogue.is_empty():g.interact()
	await wait_seconds(.45)
	g.click(g.world_to_screen(Vector2(2580,1322)))
	await wait_seconds(2.2)
	print("Entry ",g.current)
	if g.current==0:
		var keeper=g.hosts[g.room_id()]
		g.click(g.world_to_screen(keeper.position-Vector2(0,24)))
		await wait_seconds(4.5)
		if not g.dialogue.is_empty():g.interact()
		await wait_seconds(.3)
		g.click(g.world_to_screen(g.EXIT).clamp(Vector2(60,120),Vector2(1540,942)))
		for i in 300:
			if g.current<0 and not g.transition:break
			await process_frame
	await wait_seconds(.7)
	g.map_toggle()
	await wait_seconds(.6)
	g.hud.map_focus=11
	await wait_seconds(1.5)
	g.click(g.hud.pin(g.R.SITES[11]))
	await wait_seconds(3.9)
	print("Baths arrival ",g.player.position," ",g.target)
	if g.target.get("site")==11:g.interact()
	await wait_seconds(1.0)
	if g.current==11:g.click(g.world_to_screen(g.hosts[g.room_id()].position-Vector2(0,24)))
	await wait_seconds(1.9)
	g.finish()
