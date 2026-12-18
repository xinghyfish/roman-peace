extends Node2D
var species=0
var nickname=""
var frames=[]
var anchor
var room
var walking=PackedVector2Array()
var patrol=[]
var waypoint=0
var heading=1
var stride=0.
var clock=0.
var timer=1.5
var affection=0.
var drinking=0.
var follow=0.
var size
var known=false
var footprint=[]
var watched=false
var destination
var mode="idle"
var high=22.
var gaze=0.
func setup(kind,n,places,interior):
	species=kind
	nickname=n
	room=interior
	size=[Vector2(28,23),Vector2(37,31),Vector2(85,64),Vector2(76,42)][kind]
	high=size.y
	for j in 4:frames.append(load("res://art/rooms/animals%d.png"%(kind*4+j)))
	for x in range(0,places.size(),2):patrol.append(Vector2(places[x],places[x+1]))
	anchor=patrol[0]
	position=anchor
	destination=anchor
	timer=.6+fmod(anchor.x*.17,3.)
	heading=-1 if kind==3 else 1
func approach(g,p):
	if room!=null:return room.free_point(p)
	return g.nearest_free(p)
func walk(g,p):
	if species>=2:
		walking=PackedVector2Array([p])
		return
	destination=approach(g,p)
	if room!=null:walking=room.route_to(position,destination)
	else:
		walking=g.grid.get_point_path(g.cell(position),g.cell(destination))
		if not walking.is_empty():
			walking.remove_at(0)
			walking.append(destination)
func touch(g):
	known=true
	if species>=2:
		watched=true
		gaze=3.2
		heading=1 if g.player.position.x>=position.x else -1
		g.dialogue={"title":nickname,"role":"观兽通道","image":frames[0],"text":"狮子停下脚步，隔着栏杆朝你望来。它甩了甩沉重的鬃毛，等饲养人经过，又慢慢踱回阴凉处。" if species==2 else "豹几乎没有发出声音。它绕开水盆，在草垛旁停了一会儿，细长的尾巴扫过沙地。","status":"留在围栏外观察"}
		g.sound("page",-12)
		return
	walking.clear()
	affection=2.1
	drinking=0.
	heading=1 if g.player.position.x>=position.x else -1
	if follow>0:
		follow=0.
		mode="idle"
		timer=3.
		var line="在你身边停下，晒起了太阳。" if g.sky.daylight>.55 and g.sky.cloud<.4 else "在你脚边卧了下来，轻轻打了个哈欠。"
		if room==null and g.sky.weather==g.sky.SNOW:line="抖落背上的雪，跑到檐下去了。"
		elif room==null and g.sky.rain>.15:line="甩了甩毛上的水，跑去檐下躲雨。"
		g.tell(nickname+line)
		if room==null and (g.sky.rain>.15 or g.sky.weather==g.sky.SNOW):walk(g,shelter(g))
	else:
		follow=24.
		mode="follow"
		timer=.95
		g.tell(nickname+("轻轻蹭了一下你的手，跟了上来。" if species==0 else "摇着尾巴，准备跟你走一段。"))
	g.sound("purr" if species==0 else "bark",-9)
func drink_at(g,p):
	follow=0.
	affection=0.
	mode="bowl"
	timer=0.
	walk(g,p+Vector2(-21,4))
func shelter(g):
	var nearest=anchor
	var dist=INF
	for d in g.R.SITES:
		var p=Vector2(d[1],d[2]+13)
		if d[4]>=0 and p.distance_to(anchor)<dist:
			nearest=p
			dist=p.distance_to(anchor)
	return nearest+Vector2(38 if species==0 else -41,0)
func tick(g,dt):
	clock+=dt
	affection=maxf(0.,affection-dt)
	gaze=maxf(0.,gaze-dt)
	follow=maxf(0.,follow-dt)
	if mode=="follow" and follow<=0:
		mode="idle"
		walking.clear()
		timer=1.
	if g.nav_label==nickname or gaze>0:
		queue_redraw()
		return
	var old=position
	timer-=dt
	if mode=="drink":
		drinking-=dt
		if drinking<=0:
			mode="idle"
			timer=1.
			affection=1.55
			g.tell(nickname+"喝完了水，抬头看了看你。")
	elif mode=="bowl" and walking.is_empty():
		heading=1
		drinking=3.
		mode="drink"
	elif mode=="follow" and timer<=0:
		var gap=position.distance_to(g.player.position)
		if gap>54:
			var delta=position-g.player.position
			walk(g,g.player.position+delta.normalized()*30.)
		else:
			walking.clear()
			heading=1 if g.player.position.x>position.x else -1
		timer=.32
	elif mode=="idle" and walking.is_empty() and timer<=0:
		if room==null and (g.sky.rain>.27 or g.sky.weather==g.sky.SNOW or g.sky.daylight<.16):
			var rest=shelter(g)
			if position.distance_to(approach(g,rest))>9:walk(g,rest)
			timer=2.
		else:
			waypoint=(waypoint+1)%patrol.size()
			walk(g,patrol[waypoint])
	var pace=[39.,56.,30.,44.][species]
	if mode=="follow":pace=clampf(1.94*position.distance_to(g.player.position),58.,215.)
	if mode=="bowl":pace=87.
	var left=dt*pace
	while left>0 and not walking.is_empty():
		var q=walking[0]
		var dist=q.distance_to(position)
		position=position.move_toward(q,left)
		left-=dist
		if position==q:
			walking.remove_at(0)
			if walking.is_empty() and mode=="idle":timer=1.65+fmod(clock,2.5)
	var delta=position-old
	if absf(delta.x)>.1:heading=signf(delta.x)
	stride=fposmod(stride+delta.length()/(size.x*.17),4.)
	if species>=2 and (footprint.is_empty() or position.distance_to(footprint[-1][0])>16):
		footprint.append([position,clock])
	while footprint.size()>0 and clock-footprint[0][1]>5:footprint.pop_front()
	queue_redraw()
func _draw():
	for j in footprint.size():
		var p=footprint[j][0]-position+Vector2(0,-3-6*(j%2))
		draw_circle(p,2.,Color(.4,.19,.09,maxf(0.,.34-.067*(clock-footprint[j][1]))))
	draw_set_transform(Vector2(0,-2),0,Vector2(size.x*.43,size.y*.135))
	draw_circle(Vector2.ZERO,1,Color("3c193452"))
	draw_set_transform(Vector2.ZERO,-.073*heading*abs(sin(clock*4)) if mode=="drink" else 0.,Vector2(heading,1.))
	var phase=int(stride) if not walking.is_empty() else 0
	var h=size.y+.4*sin(clock*3.)
	draw_texture_rect(frames[phase],Rect2(-size.x*.5,-h,size.x,h),false)
	draw_set_transform(Vector2.ZERO)
	if affection>0:
		var center=Vector2(0,-size.y-15+sin(clock*4)*2)
		for j in [-1,1]:draw_circle(center+Vector2(j*3,-2),4.3,Color("ee6057"),true,-1,true)
		draw_colored_polygon([center+Vector2(-7,0),center+Vector2(7,0),center+Vector2(0,7)],Color("ee6057"))
		draw_circle(center+Vector2(-3,-4),1.4,Color("ffe7bd"))
