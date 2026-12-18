extends SceneTree
# Godot --path . --script tests/winter.gd
var g
var checks=0
var errors=0
var residents={}
func _initialize():call_deferred("run")
func check(ok,label):
	checks+=1
	if not ok:
		errors+=1
		if errors<20:print("FAIL ",label)
func key(k):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._unhandled_input(e)
func frames(n):
	for j in n:g._process(.05)
func talk(a):
	g.target={"kind":"talk","actor":a,"label":a.spec[1]}
	g.interact()
func converse():
	for a in residents.values():
		var id=a.index
		talk(a)
		var d=g.dialogue
		check(d.speaker==a and d.choices.size()>=2,"options "+str(id))
		check(d.choices[0][0]!=d.choices[1][0] and d.choices[0][1]!=d.choices[1][1],"different branches "+str(id))
		key(KEY_DOWN)
		key(KEY_ENTER)
		check(d.said==d.choices[1][0] and d.text==d.choices[1][1] and not d.text.is_empty(),"keyboard "+str(id))
		key(KEY_1)
		check(d.said==d.choices[0][0] and d.text==d.choices[0][1] and not d.text.is_empty(),"number "+str(id))
		key(KEY_T)
		check(not g.panel.open and d.speaker==a,"modal")
		g.click(g.talk.rect(1).get_center())
		check(g.talk.focus==1 and d.said==d.choices[1][0] and a.visits==1,"mouse "+str(id))
		if DisplayServer.get_name()!="headless":
			for row in d.choices:
				check(g.hud.textfont.get_string_size(row[0],0,-1,22).x<501,"option width "+str(id))
				check(g.hud.textfont.get_string_size(row[1],0,-1,25).x<1750,"answer height "+str(id))
		g.click(g.talk.BYE.get_center())
		check(g.dialogue.is_empty(),"goodbye")
	for src in g.talk.ERRANDS:
		var trip=g.talk.ERRANDS[src]
		var to=trip[0]
		talk(residents[to])
		check(g.dialogue.choices.size()==2,"no premature message")
		key(KEY_ESCAPE)
		for step in 3:
			var a=residents[to if step==1 else src]
			talk(a)
			check(g.dialogue.choices.size()==3 and g.dialogue.choices[2][0]==trip[1+2*step],"messenger "+str(src))
			key(KEY_3)
			check(g.talk.pending.has(to if step==0 else src)==(step!=2),"map hint")
			check(g.dialogue.text==trip[2+2*step] and g.talk.progress[src]==step+1,"reply "+str(src))
			key(KEY_3)
			check(g.talk.progress[src]==step+1,"no duplicate")
			key(KEY_E)
		talk(residents[src])
		check(g.dialogue.choices.size()==2,"completed "+str(src))
		key(KEY_E)
	print("VOICES residents=",residents.size()," messages=",g.talk.progress.size())
func exchange():
	var s=g.social
	frames(22)
	check(s.pair.size()==2,"two residents meet")
	if s.pair.is_empty():return
	var a=s.speaker()
	var b=s.pair[1]
	var work=[a.position,b.position,a.task,b.task,a.work_left,b.work_left,a.cargo,b.cargo]
	check(s.accessible(g,a,b) and a.conversing and b.conversing and a.face!=b.face,"stop and turn")
	frames(66)
	check(s.speaker()==b and s.lines[0]!=s.lines[1],"alternate")
	check(work==[a.position,b.position,a.task,b.task,a.work_left,b.work_left,a.cargo,b.cargo],"do not skip any work")
	if DisplayServer.get_name()!="headless":
		await process_frame
		await RenderingServer.frame_post_draw
		check(s.bubble_rect.has_area(),"speech is visible")
		g.click(s.bubble_rect.get_center())
		frames(50)
		check(g.dialogue.get("speaker")==b,"catch a speaking resident")
	else:talk(b)
	check(s.pair.is_empty() and not a.conversing and not b.conversing,"interrupt")
	key(KEY_ESCAPE)
	frames(45)
	check(b.position!=work[1] or b.work_left!=work[5],"resume")
	g.player.position=g.R.START
	g.set_view()
	var inside=0
	for i in g.R.SITES.size():
		var rid=g.R.SITES[i][4]
		if rid<0 or rid>=8:continue
		g.enter(i)
		# Stay in the entrance hall while the actual visitors do their rounds.
		for frame in 1500:
			g.clock+=.05
			g.social.tick(g,.05)
			g.life.tick(.05)
			g.Visitors.tick(g.rooms[rid],g,.05)
			if not s.pair.is_empty():break
		if s.pair.size()==2:
			inside+=1
			check(s.pair.all(func(c):return c in g.rooms[rid].people),"same room")
			var old=s.pair.duplicate()
			g.sky.set_time(1438.)
			frames(2)
			check(s.pair.is_empty() and not old[0].conversing and not old[1].conversing,"closing time")
			g.sky.set_time(550.)
			frames(2)
		g.enter(-1)
		check(s.pair.is_empty(),"reset on exit")
	print("SOCIAL public rooms with encounters=",inside)
	check(inside==8,"encounters in every public building")
func weather():
	var s=g.sky
	var field=g.atmosphere.snowfield
	var c=g.Calendar.new(145)
	var count=0
	for y in range(145,245):
		c.year=y
		for m in range(1,13):
			c.month=m
			for d in range(1,c.day_count(m,y)+1):
				c.day=d
				c.plan_day()
				if c.rain_type==c.SNOW:
					count+=1
					c.set_time((c.start+c.stop)*30.)
					check(c.weather==c.SNOW and m in [1,2,12] and c.wet_day and c.temp<=0.,"winter only")
	check(count>0 and count<100,"rare winter forecast")
	g.player.position=g.R.START
	g.set_view()
	s.set_weather(s.SNOW)
	s.pace(3)
	key(KEY_T)
	frames(20)
	check(s.depth==0 and s.snow>.9 and s.rain<.01,"flakes but no accumulation while editing")
	key(KEY_T)
	frames(20)
	var first=s.depth
	check(g.atmosphere.flurry.visible and g.atmosphere.flurry.multimesh.visible_instance_count==670,"outdoor flakes")
	check(absf(first-.54)<.001 and field.visible and field.layers.size()>=3,"thin snow")
	check(g.citizens[2].shift=="snow","shelter")
	g.navigate(Vector2(2270,1396))
	frames(30)
	check(s.depth>first and field.prints.size()>=5,"growing snow and tracks")
	var held=s.depth
	key(KEY_P)
	frames(30)
	check(s.depth==held,"pause")
	s.set_time(620.)
	check(s.depth==held,"slider does not create snow")
	key(KEY_P)
	g.enter(g.R.HOME)
	frames(60)
	check(g.atmosphere.flurry.multimesh.visible_instance_count==64,"limited to atrium")
	check(s.depth>held and not field.is_visible_in_tree(),"outside accumulation indoors")
	g.enter(-1)
	frames(300)
	check(is_equal_approx(s.depth,s.MAX_DEPTH) and field.is_visible_in_tree(),"full cover")
	var last=s.snowfall
	frames(84)
	check(s.snowfall>last+2.15 and field.prints.all(func(p):return p[3]>last),"bury old prints")
	s.set_weather(0)
	frames(10)
	check(s.depth>0 and s.depth<s.MAX_DEPTH and s.melt>0 and g.water.rain>0,"retention and runoff")
	check(g.citizens[2].shift=="","back from shelter")
	s.pace(4)
	frames(480)
	check(not g.atmosphere.flurry.visible,"snow stops")
	check(s.depth==0 and field.prints.is_empty() and not field.visible,"thaw")
	for entry in field.temporary:check(entry[0].material==null,"no permanent material")
	s.set_weather(s.SNOW)
	s.sleep_until_dawn()
	check(s.minutes==420 and s.depth==s.MAX_DEPTH,"overnight snow")
	s.set_weather(4)
	s.sleep_until_dawn()
	check(s.depth==0.,"overnight thaw")
	print("SNOW forecasts /100 years=",count," first cm=",first," cap=",s.MAX_DEPTH)
func run():
	seed(1450421)
	change_scene_to_file("res://scenes/city.tscn")
	await scene_changed
	g=current_scene
	g.set_process(false)
	g.sky.pace(0)
	g.sky.set_weather(0)
	g.sky.settle()
	g.daily.update()
	for a in g.citizens:residents[a.index]=a
	for r in g.rooms:
		for a in r.people:residents[a.index]=a
	check(residents.size()==69 and g.talk.Voices.LINES.size()==69,"resident coverage")
	converse()
	await exchange()
	weather()
	print("WINTER checks=",checks," errors=",errors)
	g.finish(errors)
