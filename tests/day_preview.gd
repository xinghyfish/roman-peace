extends SceneTree
# A walk in a single take. After loading, time, weather, walking and props all
# use the same buttons a player sees. Run with --write-movie and --fixed-fps 30.
var g
var errors=0
func _initialize():call_deferred("demo")
func delay(n):await create_timer(n).timeout
func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._unhandled_input(e)
func tap(x,y):
	var e=InputEventMouseButton.new()
	e.position=Vector2(x,y)
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	g._unhandled_input(e)
	e.pressed=false
	g._unhandled_input(e)
func arrive():
	for i in 400:
		if g.route.is_empty() and not g.transition:break
		await process_frame
	await delay(.23)
func mark(ok,action):
	if not ok:errors+=1
	print("VISIT " if ok else "FAIL ",action," ",g.sky.time_text()," ",g.player.position," ",g.notice)
func use(action):
	for o in g.activities.things():
		if o.act!=action:continue
		var p=g.world_to_screen(o.area.get_center())
		mark(Rect2(0,0,1600,960).has_point(p),"view "+action)
		tap(p.x,p.y)
		await arrive()
		mark(o.n>0,action)
		return
	mark(false,"missing "+action)
func demo():
	change_scene_to_file("res://scenes/city.tscn")
	await scene_changed
	g=current_scene
	g.sky.set_weather(0)
	g.sky.settle()
	await delay(2.15)
	var dog=g.activities.street_animals[1]
	var dog_pos=g.world_to_screen(dog.position-Vector2(0,14))
	tap(dog_pos.x,dog_pos.y)
	await arrive()
	mark(dog.known,"greet dog")
	await delay(2.4)
	key(KEY_T)
	await delay(1.2)
	tap(1460,411)
	tap(1336,341)
	await delay(.95)
	mark(g.sky.speed==4 and g.sky.minutes==915.,"accelerate")
	tap(1445,831)
	await delay(13.2)
	mark(g.life.deliveries>0,"market delivery")
	key(KEY_T)
	await delay(.45)
	tap(1208,416)
	tap(1206,649)
	await delay(1.45)
	mark(g.sky.manual==4 and g.sky.speed==1,"shower")
	key(KEY_T)
	await delay(2.1)
	key(KEY_F)
	await arrive()
	mark(g.target.get("site")==g.R.HOME,"return")
	await delay(1.15)
	key(KEY_E)
	await arrive()
	if g.room_id()!=g.R.HOUSE:
		mark(false,"enter")
		g.finish(1)
		return
	await delay(1.6)
	var dest=g.world_to_screen(Vector2(704,474))
	tap(dest.x,dest.y)
	await arrive()
	await use("basin")
	await delay(2.1)
	tap(645,51)
	await arrive()
	await use("ledger")
	await delay(2.1)
	tap(645,51)
	await arrive()
	await use("seal")
	mark(g.activities.sealed.has(g.sky.stamp()),"record")
	await delay(2.1)
	tap(955,51)
	await arrive()
	await delay(.75)
	await use("sleep")
	mark(g.sky.time_text()=="07:00","sunrise")
	await delay(.75)
	key(KEY_T)
	await delay(.65)
	tap(1206,568)
	await delay(.65)
	key(KEY_T)
	tap(800,51)
	await arrive()
	await delay(1.95)
	print("DONE day recording errors=",errors)
	g.finish(errors)
