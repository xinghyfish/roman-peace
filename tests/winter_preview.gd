extends SceneTree
# A continuous take at 30 fps. Use the displayed choices, street and calendar.
var g
var errors=0
func _initialize():call_deferred("demo")
func delay(seconds):await create_timer(seconds).timeout
func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._unhandled_input(e)
func tap(p):
	var e=InputEventMouseButton.new()
	e.position=p
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	g._unhandled_input(e)
	e.pressed=false
	g._unhandled_input(e)
func arrive():
	for j in 500:
		if g.route.is_empty() and not g.transition:break
		await process_frame
	await delay(.25)
func check(ok,title):
	if not ok:errors+=1
	print("VISIT " if ok else "FAIL ",title," ",g.sky.time_text()," ",g.player.position," ",g.sky.depth)
func greet(id):
	var a=g.citizens[id]
	var p=g.world_to_screen(a.position-Vector2(0,28))
	check(Rect2(0,0,1600,960).has_point(p),"in sight")
	tap(p)
	await arrive()
	check(g.dialogue.get("speaker")==a,"talk "+a.spec[1])
func demo():
	seed(1450421)
	change_scene_to_file("res://scenes/city.tscn")
	await scene_changed
	g=current_scene
	g.sky.set_weather(0)
	g.sky.settle()
	await delay(5.98)
	check(g.social.pair.size()==2 and g.social.speaker()==g.citizens[2],"the guard and the boy")
	if g.social.bubble_rect.has_area():
		tap(g.social.bubble_rect.get_center())
		await arrive()
	else:await greet(2)
	check(g.dialogue.get("speaker")==g.citizens[2],"join the conversation")
	await delay(2.65)
	key(KEY_1)
	await delay(3.15)
	tap(g.talk.rect(2).get_center())
	await delay(3.15)
	key(KEY_E)
	await delay(.36)
	await greet(0)
	await delay(2.65)
	key(KEY_3)
	await delay(3.05)
	key(KEY_E)
	await delay(.36)
	await greet(2)
	await delay(1.8)
	key(KEY_3)
	check(g.talk.progress.get(2)==3,"delivered reply")
	await delay(2.9)
	key(KEY_E)
	tap(g.world_to_screen(g.R.START))
	await arrive()
	await delay(.82)
	key(KEY_T)
	await delay(.8)
	for i in 3:
		tap(Vector2(1082,228))
		await delay(.24)
	tap(Vector2(1380,414))
	await delay(.4)
	tap(Vector2(1434,662))
	await delay(1.8)
	check(g.sky.month==1 and g.sky.speed==3 and g.sky.manual==7,"January snow")
	key(KEY_T)
	await delay(1.35)
	check(g.sky.depth>0. and g.sky.depth<1.,"first drift")
	await delay(5.1)
	tap(g.world_to_screen(Vector2(2150,1398)))
	await arrive()
	await delay(1.1)
	tap(g.world_to_screen(Vector2(2454,1402)))
	await arrive()
	await delay(2.4)
	check(g.sky.depth>6.,"snow-covered street")
	key(KEY_MINUS)
	key(KEY_F)
	await arrive()
	check(g.target.get("site")==g.R.HOME,"home in snow")
	await delay(2.4)
	key(KEY_E)
	await arrive()
	check(g.room_id()==g.R.HOUSE,"atrium")
	if g.room_id()==g.R.HOUSE:
		tap(g.world_to_screen(Vector2(703,478)))
		await arrive()
		await delay(2.2)
		key(KEY_ESCAPE)
		await arrive()
	await delay(.9)
	key(KEY_Y)
	key(KEY_Y)
	check(g.sky.manual==0 and g.sky.depth>0.,"snow remains after sunshine")
	await delay(3.1)
	print("DONE winter recording errors=",errors)
	g.finish(errors)
