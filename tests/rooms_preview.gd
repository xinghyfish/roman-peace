extends SceneTree
# Reproduce with --write-movie .build/rooms.avi --fixed-fps 30.
# Walk to each destination with the same controls available in play.
var g
func _initialize():call_deferred("demo")
func wait_for(seconds):await create_timer(seconds).timeout
func key(k):
	var event=InputEventKey.new()
	event.pressed=true
	event.keycode=k
	g._unhandled_input(event)
func arrive():
	for n in 360:
		if g.route.is_empty() and not g.transition:break
		await process_frame
	await wait_for(.23)
func click_at(p):
	g.click(g.world_to_screen(p))
	await arrive()
func click_prop(action,x=0,y=0):
	for o in g.activities.things():
		if o.act==action and (x==0 or o.p==Vector2(x,y)):
			await click_at(o.area.get_center())
			print("VISIT ",action," ",o.n," at ",g.player.position," ",g.dialogue.get("title",""))
			return
func demo():
	change_scene_to_file("res://scenes/city.tscn")
	await scene_changed
	g=current_scene
	g.sky.set_weather(0)
	g.sky.pace(0)
	g.sky.settle()
	g.daily.update()
	await wait_for(1.45)
	var dog=g.activities.street_animals[1]
	await click_at(dog.position-Vector2(0,13))
	print("VISIT street dog ",dog.known)
	await wait_for(1.35)
	await click_at(Vector2(2580,1327))
	if g.room_id()!=4:
		print("FAIL arena entry ",g.current)
		g.finish(1)
		return
	await wait_for(1.8)
	var lion=g.rooms[4].pets[0]
	await click_at(lion.position-Vector2(0,lion.high*.45))
	print("VISIT lion ",g.dialogue.get("title",""))
	await wait_for(2.65)
	if not g.dialogue.is_empty():key(KEY_SPACE)
	await wait_for(1.1)
	key(KEY_ESCAPE)
	await wait_for(.9)
	key(KEY_M)
	g.hud.map_focus=27
	await wait_for(1.75)
	g.click(g.hud.pin(g.R.SITES[27]))
	await arrive()
	key(KEY_E)
	await wait_for(1.25)
	if g.room_id()!=7:
		print("FAIL tavern entry ",g.current," ",g.player.position)
		g.finish(1)
		return
	key(KEY_Q)
	await wait_for(1.)
	await click_prop("bowl")
	var cat=g.rooms[7].pets[0]
	for n in 250:
		if cat.mode=="drink":break
		await process_frame
	print("VISIT drink ",cat.mode)
	key(KEY_Q)
	await wait_for(2.2)
	await click_at(cat.position-Vector2(0,12))
	await wait_for(1.2)
	print("VISIT honey ",cat.follow)
	await click_prop("sit",496,515)
	await wait_for(2.45)
	if g.player.seated:key(KEY_E)
	await wait_for(.3)
	await click_prop("mill")
	await wait_for(1.35)
	await click_prop("bake")
	await wait_for(3.8)
	await click_prop("bake")
	await wait_for(1.8)
	g.click(Vector2(800,51))
	await arrive()
	await click_prop("meal",496,632)
	await wait_for(2.3)
	print("VISIT end ",g.activities.play_count," interactions, ",g.activities.loaves," loaf, ",g.activities.bite," meal")
	g.finish()
