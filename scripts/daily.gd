extends RefCounted
# Detours retain the job and goods in hand. On return, route from the new
# position before resuming the same stop, so no delivery can occur twice.
const HOURS={
	1:[6.,19.],2:[7.,18.],3:[6.,17.],4:[5.,18.5],5:[7.,17.],6:[8.,16.],
	8:[7.5,17.],9:[5.,18.5],10:[6.,18.],11:[7.,18.],12:[4.,15.5],
	14:[8.,19.],15:[5.,20.],16:[6.,17.],17:[7.,16.],18:[5.5,19.5],
	19:[5.,17.],20:[8.,20.],22:[6.,18.],23:[7.,23.],24:[8.,18.5],
	25:[6.,17.],26:[5.5,19.],27:[6.,19.5]}
const OPEN=[[6.,18.],[7.,16.],[8.,17.],[8.,21.],[7.,18.],[5.,19.],[7.,17.],[6.,23.5]]
const WATCH={
	0:[[2318,1397],[2603,1383],[2788,1411]],
	7:[[1920,1360],[1996,1358],[2009,1410]],
	13:[[1661,1982],[1859,1958],[2030,1984]],
	21:[[2564,2014],[2672,2147],[2854,2065]]}
const SHELTER=[
	[2560,1352],[2310,1355],[2177,1368],[2030,1358],[816,1738],[1615,1135],
	[1540,1146],[1946,1350],[995,895],[2953,2050],[2097,539],[1617,813],
	[2213,557],[1878,1945],[1670,2246],[2197,2251],[1034,1725],[1437,1649],
	[339,500],[188,923],[2726,885],[2569,2009],[1338,2263],[3053,1344],
	[1874,1730],[919,1490],[2663,2180],[2399,2137]]
const NIGHT_TEXT={0:"巡查剧场和圣道",7:"轮值守护圣火",13:"巡查宫墙",21:"夜查分水池"}
const NIGHT_LINES={0:"散场很久了。我得再绕一圈，看看有没有落在看台下的东西。",7:"夜里轮到我照看炉火。听，广场上只剩下水声了。",13:"宫门已经落锁。我去东墙看看，等同伴来换班。",21:"白天被车声盖住的细响，夜里隔着两道拱都听得见。"}
var g
var homes=[]
var mode_by_actor={}
var patrol_points={}
var rest_points={}
var last_key=-1
var scene_hours=[]
func setup(world):
	g=world
	var doors=[]
	for o in g.objects:
		if o[2] in [27,28,42,43,44]:doors.append(o[0].position+Vector2(0,16))
	for a in g.citizens:
		var nearest=doors[0]
		for p in doors:
			if p.distance_squared_to(a.home)<nearest.distance_squared_to(a.home):nearest=p
		var dest=nearest+Vector2((a.index%3-1)*15,3*(a.index%2))
		if a.index==26:dest=Vector2(2676,2180)
		homes.append(g.nearest_free(dest))
		var q=SHELTER[a.index]
		rest_points[a.index]=g.nearest_free(Vector2(q[0],q[1]))
		if WATCH.has(a.index):
			var path=[]
			for point in WATCH[a.index]:path.append(g.nearest_free(Vector2(point[0],point[1])))
			patrol_points[a.index]=path
	update()
func update():
	var s=g.sky
	var key=s.stamp()*14400+int(s.minutes)*10+s.weather
	if key==last_key:return
	last_key=key
	var h=s.minutes/60.
	scene_hours.clear()
	for pair in OPEN:scene_hours.append(h>=pair[0] and h<pair[1])
	for a in g.citizens:
		var i=a.index
		var mode=""
		if WATCH.has(i):
			if h<s.sunrise or h>=s.sunset:mode="watch"
		else:
			var shift=HOURS[i]
			if h<shift[0] or h>=shift[1]:mode="home"
			elif s.weather==s.SNOW and i in [1,2,3,8,11,14,16,19,22,25]:mode="snow"
			elif s.weather in [3,4,5] and (i in [1,2,3,8,11,14,16,19,22,25] or (s.weather==5 and i not in [12,23])):mode="rain"
			elif i in [1,2,3,4,5,6,8,9,10,11,15,16,17,19,22,25,27]:
				var rest=12.0+(i%5)*.18
				if h>=rest and h<rest+(.95 if s.temp>25 else .55):mode="lunch"
		mode_by_actor[i]=mode
func itinerary(a):
	if a.index<100:return mode_by_actor[a.index]
	var rid=(a.index-200)/10 if a.index>=200 else a.index-100
	if scene_hours[rid]:return ""
	if a.index==104 or a.index==103:return "close"
	return "off"
func begin_detour(a,to):
	var trail=g.grid.get_point_path(g.cell(a.position),g.cell(to))
	if not trail.is_empty():
		trail.remove_at(0)
		trail.append(to)
	a.path=trail
func attend(a,dt):
	var mode=itinerary(a)
	if mode!=a.shift:
		if a.shift=="":a.usual=a.activity
		a.shift=mode
		a.visible=true
		a.path.clear()
		a.pause_walk=0.
		a.working=false
		a.resting=false
		a.prop=""
		if mode=="":
			a.activity=a.usual
			if a.index<200:g.life.begin(a)
			elif not a.seated:
				var r=g.rooms[(a.index-200)/10]
				a.path=r.route_to(a.position,a.plan[a.task])
				a.work_left=0.
			return false
		if mode=="off":
			a.visible=false
			a.activity="已离开"
		elif mode=="close":
			a.activity="收拾浴池" if a.index==103 else "闭场值守"
			var r=g.rooms[a.index-100]
			a.path=r.route_to(a.position,Vector2(715,704))
		elif mode=="watch":
			a.stop_number=0
			a.activity=NIGHT_TEXT[a.index]
			begin_detour(a,patrol_points[a.index][0])
		else:
			var dest=homes[a.index] if mode=="home" else rest_points[a.index]
			a.activity={"home":"收工回家","rain":"赶往檐下避雨","snow":"去檐下避雪","lunch":"午间歇脚"}[mode]
			if a.index==26:a.activity="送马回棚" if mode=="home" else "去水槽边避雨"
			begin_detour(a,dest)
	if mode=="":return false
	if not a.visible or a.spec[1]==g.nav_label:return true
	var old=a.position
	var stride=dt*maxf(a.pace,55.)*(1.35 if mode=="rain" else 1.)
	while stride>0. and not a.path.is_empty():
		var p=a.path[0]
		var distance=a.position.distance_to(p)
		a.position=a.position.move_toward(p,stride)
		stride-=distance
		if a.position==p:a.path.remove_at(0)
	if a.path.is_empty():
		if mode=="home":a.visible=false
		elif mode=="rain":a.activity="檐下避雨"
		elif mode=="snow":a.activity="檐下避雪"
		elif mode=="lunch":a.activity="吃午饭，等太阳偏西"
		elif mode=="watch":
			a.pause_walk+=dt
			if a.pause_walk>2.5:
				a.pause_walk=0.
				a.stop_number=(a.stop_number+1)%3
				begin_detour(a,patrol_points[a.index][a.stop_number])
	a.advance(g.clock,dt,a.position-old)
	return true
func words(a):
	match a.shift:
		"watch":return NIGHT_LINES[a.index]
		"snow":return "站过来些。雪刚落在手心就化了，瓦上倒是留得住。等雪小了，我再回去。"
		"rain":return "再等一阵吧。石板湿得发亮，等这阵雨过去，我再回去接着干。"
		"home":return "今天的活儿做完了。我得在家里人睡着前赶回去。"
		"close":return "今天已经散场了。你随意看看，走时记得把门掩好。"
		"lunch":return "我带了一块面包，坐在阴凉处慢慢吃。等太阳偏过去一点，再回去做活。"
	return ""
