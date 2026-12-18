extends RefCounted
const Pet=preload("res://scripts/animal.gd")
var g
var street_props=[]
var street_animals=[]
var pet_list=[]
var seat={}
var bread=0
var wet=false
var fruit=0
var bite=0
var loaves=0
var seats_tried=0
var play_count=0
var flour=0
var entries={}
var sealed={}
var cistern=0.25
func setup(world):
	g=world
	for item in g.objects:
		var k=item[2]
		if k not in [56,34,79,55,33,81]:continue
		var node=item[0]
		var p=node.position
		var act={56:"sit",34:"water",79:"water",55:"flowers",33:"fruit",81:"pots"}[k]
		var label={56:"石凳",34:"海豚泉",79:"饮水槽",55:"花盆",33:"鲜果摊",81:"陶器摊"}[k]
		var at=g.nearest_free(p+Vector2(0,23))
		street_props.append({"node":node,"p":p,"at":at,"area":item[1],"name":label,"words":"","act":act,"key":"s%d"%street_props.size(),"texture":node.texture,"n":0,"k":k})
	adopt(0,"栗子",[2320,1490,2395,1450,2594,1438,2460,1490])
	adopt(1,"小麦",[2520,1416,2649,1394,2472,1443,2328,1398])
	adopt(0,"月桂",[1781,1340,1862,1393,1720,1305])
	adopt(1,"胡椒",[995,952,1123,951,1007,903])
	adopt(0,"杏仁",[2088,585,2190,643,1920,630])
	adopt(1,"阿尔巴",[2572,2147,2736,2176,2840,2142])
	adopt(0,"蜂蜜",[789,524,664,605,390,524,214,526,732,391],7)
	adopt(1,"小橄榄",[1182,629,1255,519,983,560,807,652],2)
	adopt(0,"黑枣",[601,426,415,525,294,634,539,588],5)
	adopt(0,"琥珀",[817,605,568,544,280,454,535,360,841,387,1138,569,1242,689],8)
	adopt(2,"努比亚狮",[424,477,601,471,582,416,413,427],4)
	adopt(3,"斑点豹",[1012,444,833,479,846,408,1022,465],4)
func adopt(species,name,path,rid=-1):
	var r=null if rid<0 else g.rooms[rid]
	var a=Pet.new()
	if r==null:
		g.city.add_child(a)
		street_animals.append(a)
	else:
		r.add_child(a)
		r.pets.append(a)
	a.setup(species,name,path,r)
	if species<2:a.position=a.approach(g,a.position)
	pet_list.append(a)
func things():
	return street_props if g.current<0 else g.rooms[g.room_id()].props
func animals():
	return street_animals if g.current<0 else g.rooms[g.room_id()].pets
func received():
	return g.life.consignments.get(g.sky.stamp(),0)
func tick(dt):
	cistern=clampf(cistern+dt*(g.sky.runoff()*.037-.00047*g.sky.daylight),0.,1.)
	for a in animals():a.tick(g,dt)
	for o in things():
		if o.act=="bake" and o.has("ready") and g.clock>=o.ready and not o.has("done"):
			o.done=true
			g.tell("面包出炉了，回烤炉取一只吧。")
			g.sound("page",-10)
func animal_target(a):
	var label="观察 · "+a.nickname if a.species>=2 else ("让"+a.nickname+"歇脚" if a.follow>0 else "摸摸"+a.nickname)
	var at=a.position
	if a.species>=2:at=Vector2(504 if a.species==2 else 936,576)
	return {"kind":"animal","animal":a,"label":label,"at":at}
func item_target(o):
	var word=o.name
	match o.act:
		"sleep":word="睡到次日 07:00"
		"basin":word="查看集雨池"
		"ledger":word="核对今天的货单"
		"seal":word="给钱箱加封"
		"archive":word="翻阅已封账目"
		"count":word="清点账款"
		"sit":word="坐下休息"
		"fire":word=("熄灭" if o.n%2==0 else "点燃")+o.name
		"water":word="捧水洗手 · "+o.name
		"bake":word="取出面包" if o.has("done") else ("查看火候" if o.has("ready") else "烤一只面包")
		"bowl":word="给蜂蜜添水"
		"meal":word="尝一碗热汤"
		"towel":word="取用浴巾"
		"bread":word="取一块面包"
		"fruit":word="尝一串葡萄" if o.k==41 else "挑一颗无花果"
		"mill":word="把麦粒磨成面粉"
		"weigh":word="试一试铜秤"
		"sun":word="辨认日影"
		"scent":word="试闻香油"
		"flowers":word="闻花香"
		"pots":word="轻敲陶罐"
		_:word="查看 · "+word
	return {"kind":"prop","object":o,"label":word,"at":o.at}
func near(p,dist):
	if not seat.is_empty():
		g.target={"kind":"rise","label":"起身"}
		return
	for a in animals():
		var obj=animal_target(a)
		var d=obj.at.distance_to(p)
		if d<dist and d<(110 if a.species>=2 else 55):
			g.target=obj
			dist=d
	for o in things():
		var d=p.distance_to(o.p)
		if d<dist and d<59:
			g.target=item_target(o)
			dist=d
func under(w):
	for a in animals():
		if Rect2(a.position-Vector2(a.size.x*.5,a.size.y),a.size).grow(6).has_point(w):return animal_target(a)
	var result={}
	var depth=-INF
	for o in things():
		if o.node.modulate.a>.45 and o.area.grow(2).has_point(w) and o.p.y>depth:
			depth=o.p.y
			result=item_target(o)
	return result
func select(t):
	var pet=t.kind=="animal"
	var name=t.animal.nickname if pet else t.object.name
	if g.player.position.distance_to(t.at)<(95 if pet and t.animal.species>=2 else 43):
		g.target=t
		g.interact()
	else:
		g.navigate(t.at,name,true)
		if not g.route.is_empty():g.chosen=t
func rise():
	if seat.is_empty():return
	g.player.seated=false
	g.player.position=seat.at
	seat={}
	g.player.advance(g.clock,0,Vector2.ZERO)
	g.set_view()
	g.nearby()
func inspect(o,line):
	g.dialogue={"title":o.name,"role":g.R.SITES[g.current][5] if g.current>=0 else "街市","text":line,"image":o.texture,"status":""}
	g.sound("page",-11)
func activate(o):
	o.n+=1
	play_count+=1
	var msg=""
	match o.act:
		"sleep":
			g.sleep_home()
			return
		"basin":
			msg="雨滴在天井下溅开。" if g.sky.rain>.1 else "檐下的水正慢慢渗入蓄水井。"
			if g.sky.weather==g.sky.SNOW:msg="雪片从天井落下来，一碰水面就消失了。"
			elif g.sky.melt>0.:msg="檐下的融雪正滴落池中。"
			msg+="池中已有 %d%% 的水。"%roundi(cistern*100)
		"ledger":
			var today=g.sky.stamp()
			if sealed.has(today):
				var later=received()-entries[today]
				msg="今天的钱箱已封，明早再开新账。" if later==0 else "封账后又到了 %d 筐菜。你把货单夹在账册的附页里。"%later
			else:
				var crates=received()
				entries[today]=crates
				msg="已核对今天到市集的 %d 筐菜。带着蜡板去钱箱加封吧。"%crates
				g.sound("page",-9)
		"count":
			msg="今天共到货 %d 筐。你在算板上把每一批的筹码排成一列。"%received()
		"seal":
			var today=g.sky.stamp()
			if sealed.has(today):msg="印蜡完好，今天的账目已经封存。"
			elif not entries.has(today):msg="先在账房的蜡板上核对今天的货单。"
			elif entries[today]!=received():msg="又有新货到了，请重新核对蜡板。"
			else:
				sealed[today]=g.sky.date_text()+"　共 %d 筐"%entries[today]
				msg="印章压进温热的蜡里。今日的账目已收入卷宗格。"
				g.sound("pot",-13)
		"archive":
			var records="卷宗格里还有不少空位，先核账，再给钱箱加封。"
			if not sealed.is_empty():records="已封存 %d 日账目。最后一份记录于 %s。"%[sealed.size(),sealed.values()[-1]]
			inspect(o,records)
			return
		"sit":
			seat=o
			seats_tried+=1
			g.player.position=o.p+Vector2(0,5 if o.k not in [8,30] else 4)
			g.player.sit(0)
			g.set_view()
			g.nearby()
			g.sound("seat",-9)
			return
		"fire":
			for l in g.rooms[g.room_id()].lamps:
				if l[0]==o.node:l[2]=o.n%2==0
			msg=(o.name+"熄了，周围暗了下来。") if o.n%2 else (o.name+"又亮了起来。")
		"water":
			g.water.draw_water(1 if g.room_id()==3 else 0,.23)
			wet=true
			msg="清水从指缝间流过。"
			g.sound("splash",-7)
		"towel":
			msg="用亚麻巾擦干了手。" if wet else "你理好了一叠晒得暖暖的亚麻巾。"
			wet=false
		"mill":
			if flour<3 and g.life.stores["谷物"]>0:
				g.life.stores["谷物"]-=1
				flour+=1
				msg="磨好了一袋面粉。用它烤面包，只需等三秒。"
			elif flour>=3:msg="已经带上三袋面粉，先把它们拿到烤炉边吧。"
			else:msg="麦粒用完了，要等码头的谷物入库。"
		"bake":
			if o.has("done"):
				o.erase("done")
				o.erase("ready")
				bread+=1
				loaves+=1
				msg="取出热面包。带到餐桌旁，可以蘸汤吃。"
			elif o.has("ready"):msg="还有 %d 秒，面包皮就烤脆了。"%maxi(1,ceili(o.ready-g.clock))
			else:
				o.duration=3. if flour>0 else 7.
				if flour>0:flour-=1
				o.ready=g.clock+o.duration
				msg="面团送进了炉里。%d 秒后回来取面包吧。"%int(o.duration)
		"bowl":
			g.water.draw_water(0,.14)
			g.rooms[7].pets[0].drink_at(g,o.p)
			msg="水碗盛满了。蜂蜜听见声音，跑过来喝水。"
			g.sound("splash",-8)
		"bread":
			if g.life.stores["面包"]>0:
				g.life.stores["面包"]-=1
				bread+=1
				msg="掰下一块圆面包。带到餐桌旁试试。"
			else:msg="篮子已经空了。可以在旁边的烤炉烤上一只。"
		"meal":
			bite+=1
			if bread>0:
				bread-=1
				msg="面包蘸着扁豆汤，碗底最后一滴也没剩。"
			elif fruit>0:
				fruit-=1
				msg="一碗热汤过后，无花果格外清甜。"
			else:msg="热汤里有洋葱和小茴香。带块面包来，味道会更好。"
		"fruit":
			if o.k==41:msg="葡萄皮微酸，咬开后是满口的甜汁。"
			elif fruit<3:
				fruit+=1
				msg="挑了一颗熟透的无花果。随身带着 %d 颗。"%fruit
			else:msg="手里已有三颗，把余下的留给下一位客人吧。"
		"weigh":
			msg="两枚银币压低了左盘。你拣出一枚磨薄的，单独搁在蜡板旁。" if g.room_id()==g.R.HOUSE else "铜盘平衡了。你称了称随身的 %d 块面包和 %d 颗无花果。"%[bread,fruit]
			var rocking=o.node.create_tween()
			rocking.tween_property(o.node,"rotation",.06,.18).set_trans(Tween.TRANS_SINE)
			rocking.tween_property(o.node,"rotation",0.,.65).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		"sun":
			var sky=g.sky
			var hour=sky.minutes/60.
			if hour<sky.sunrise or hour>=sky.sunset:msg="太阳已在地平线下，石晷上看不见日影。"
			elif sky.weather>=2:msg="云雾遮住了阳光，晷针的影子淡得看不清。"
			else:
				var mark=clampi(1+floori(12.*(hour-sky.sunrise)/(sky.sunset-sky.sunrise)),1,12)
				msg="从日出算起，晷影落在白昼的第 %d 时。"%mark
		"scent":msg=["松脂的气味里混着一点迷迭香。","你闻到一阵淡淡的玫瑰香。","瓶塞下藏着温暖的桂皮香。"][o.n%3]
		"flowers":msg="轻轻拨开枝叶，指尖还留着花香。"
		"market":inspect(o,"摊主正等下一批货。市集还存有 %d 份面包、%d 罐橄榄油和 %d 瓶香膏。"%[g.life.stores["面包"],g.life.stores["橄榄油"],g.life.stores["香膏"]]);return
		"pots":
			g.sound("pot",-5)
			msg="陶罐响了一声，尾音还在罐肚里打转。"
		_:inspect(o,o.words);return
	g.effects.flash(o.p-Vector2(0,o.area.size.y*.56),Color("ffdc84") if o.act not in ["water","bowl"] else Color("a6fffe"))
	g.tell(msg)
	g.nearby()
