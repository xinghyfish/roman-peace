extends RefCounted
# Each stop specifies the work place, task, time on site, gesture, and what leaves in hand.
# Outside residents use the player's grid. The indoor staff continue working off camera.
const ROUNDS={
0:[[2384,1371,"查验入场牌",4.5,"watch",""],[2537,1382,"疏导观众",4,"guide",""],[2323,1403,"巡视圣道",2,"watch",""]],
1:[[2620,1489,"挑选无花果",3,"sort","fruit"],[2631,1387,"沿看台叫卖",4,"sell",""],[2753,1511,"从摊后补货",3,"fruit","basket"]],
2:[[2224,1537,"在街泉装水",2,"fill","jar"],[2390,1380,"给值勤人送水",2.3,"jar",""],[2284,1438,"等下一趟差事",1.2,"watch",""]],
3:[[2124,1369,"给花枝蘸水",3.2,"flowers","flowers"],[2047,1404,"编新娘的花冠",4.2,"weave","flowers"],[1943,1365,"给女祭司送花",2.5,"flowers",""]],
4:[[793,1845,"从河船上卸货",3.5,"box","box"],[860,1975,"将货箱交给货栈",3,"deliver",""],[876,1848,"清点下一船货",3,"write",""]],
5:[[1660,1180,"收取新誊的卷子",2,"read","scroll"],[1508,1203,"给弗龙托送书",2.7,"scroll",""],[1585,1351,"在讲台边听演说",3,"study","scroll"]],
6:[[1498,1160,"校阅学生的信",3.5,"write","scroll"],[1542,1254,"向学生示范停顿",5,"speak",""],[1630,1208,"听学徒背诵",3.3,"teach",""]],
7:[[1948,1362,"守护圣火",4.5,"watch",""],[1830,1334,"在泉旁汲水",3.3,"fill","jar"],[1980,1364,"净洗供器",3,"pour",""]],
8:[[1060,943,"标记日光落点",3.1,"study","scroll"],[957,913,"测量柱间距",3.3,"survey","scroll"],[1016,963,"记下影长",3.6,"write",""]],
9:[[3002,2133,"收割莴苣",3.3,"pick","basket"],[2938,2140,"把菜装筐放好",2.5,"pack",""],[2884,2118,"从支渠舀水",2.3,"fill","jar"],[2990,2131,"浇灌新苗",3.0,"pour",""],[3059,2132,"松土除草",3.0,"dig",""]],
10:[[1995,600,"给油罐封泥",3.7,"seal","oil"],[1926,574,"把油送到货栈",3.5,"jar",""],[2066,591,"核对货单",2.9,"write",""]],
11:[[1667,911,"揉泥塑灯",4.3,"shape","pot"],[1594,912,"把灯移到阴处晾干",3.2,"pot",""],[1517,927,"在柱廊挑选陶土",2.8,"box","box"]],
12:[[2210,591,"揉面压印",3.2,"knead","bread"],[2250,597,"取出热面包",4,"bake","bread"],[2112,568,"在市场分面包",3.7,"bread",""]],
13:[[1957,1962,"巡查宫门东侧",3.8,"watch",""],[1866,1960,"核对访客名册",3.8,"read",""],[1693,1976,"迎接访客",3.8,"guide",""]],
14:[[1635,2280,"为绿队鼓掌",2.2,"cheer",""],[1776,2272,"追着马车跑",1.2,"cheer",""],[1848,2298,"记下圈数",2.2,"write",""]],
15:[[2095,2290,"分装马料",3,"feed","bread"],[2192,2280,"给马喂食",4,"feed",""],[2247,2304,"牵马散步",3.1,"lead",""]],
16:[[1180,1755,"捶洗亚麻",3.6,"wash","cloth"],[1099,1743,"给戏服染色",4.8,"dye","cloth"],[1005,1744,"把戏服送去剧场",3.8,"cloth",""]],
17:[[1300,1242,"誊写诉状",4,"write","scroll"],[1454,1286,"递交蜡板",2.4,"scroll",""],[1352,1222,"听取证词",3.2,"study","scroll"]],
18:[[338,566,"招呼过河的客人",3.2,"call",""],[482,573,"安放过河货箱",3.2,"box","box"],[426,527,"查验渡资",3.5,"write",""]],
19:[[229,1103,"在街泉提水",2.6,"fill","jar"],[367,1121,"浇灌树畦",4.3,"pour",""],[358,1000,"修剪树枝",4,"prune","flowers"]],
20:[[2749,954,"调配香膏",3.2,"oil","oil"],[2718,909,"给浴客试香",4.4,"jar",""],[2846,936,"挑选香料",2.8,"sort","basket"]],
21:[[2875,2060,"检查拱廊渗漏",3.8,"survey","scroll"],[2610,2014,"抄录分水池水位",4,"survey","scroll"],[2682,2144,"核对水槽流量",3.4,"fill",""]],
22:[[1265,2301,"整理羊毛",3.1,"cloth","cloth"],[1390,2275,"把羊毛交给织户",3.3,"cloth",""],[1213,2286,"向城门外呼唤",2.9,"call",""]],
23:[[2964,1418,"迎接旅客",3.4,"greet",""],[3018,1240,"在街角采购",3.5,"basket","basket"],[3050,1358,"分送晚餐食材",3.1,"serve",""]],
24:[[1800,1728,"读马可的回信",4,"read","scroll"],[1910,1776,"写下回信",4.3,"write","scroll"],[1780,1752,"挑选花冠",3,"weave","flowers"]],
25:[[992,1352,"凿出楔石",3.4,"stone","box"],[1040,1390,"修补柱廊基座",4.7,"repair",""],[952,1333,"检查石缝",2.9,"survey",""]],
26:[[2996,2180,"把菜筐装上马车",2.8,"load","basket"],[2429,2180,"给集市卸货",3,"unload",""],[2676,2180,"停下来饮马",2.4,"jar",""]],
27:[[2415,2142,"核对送到的菜筐",2.7,"write",""],[2465,2144,"摆放新菜",3.2,"sort","basket"],[2375,2144,"称菜收钱",3.8,"sell",""]],
100:[[460,343,"在地上画圆",4,"study","scroll"],[368,314,"讲解穹顶的比例",4.3,"teach",""],[307,365,"观察光斑",3,"survey",""]],
101:[[418,322,"默读发言稿",4,"read","scroll"],[349,356,"向元老陈词",5,"speak",""],[493,347,"记下异议",3.5,"write","scroll"]],
102:[[396,301,"听取请愿",5,"greet",""],[468,329,"批阅供水呈文",4.9,"write","scroll"],[340,328,"召见使者",4,"speak",""]],
103:[[471,355,"整理浴巾",3,"wash","cloth"],[391,293,"为浴池补水",3.5,"bath",""],[316,336,"向浴客递毛巾",3.3,"cloth",""]],
104:[[472,340,"核对座号",3,"read",""],[371,368,"引导观众入席",4,"guide",""],[536,328,"查看空位",3.6,"watch",""]],
105:[[337,319,"分拣无花果",3,"sort","basket"],[460,363,"把鲜果送上柜台",3.6,"sell",""],[521,323,"清点钱币",3,"write",""]],
106:[[490,341,"记下辩词",4,"write","scroll"],[435,359,"旁听诉讼",4.6,"read",""],[308,331,"与学徒讨论",3.6,"speak",""]],
107:[[345,338,"从烤炉取面包",3.1,"bake","bread"],[448,349,"在柜台招呼客人",3.4,"serve",""],[518,320,"洗净陶碗",3.4,"bath",""]]
}
const GROWN=preload("res://art/life/item6.png")
const SEED=preload("res://art/life/item7.png")
const BASKET=preload("res://art/life/item5.png")
var g
var actors=[]
var beds=[]
var growth=[1.,.68,.32]
var soil=.8
var plot=0
var baskets=1
var harvests=0
var deliveries=0
var consignments={}
var sold=0
var stock=1
var measured=0
var displays=[]
var time=0.
var routes_failed=0
var current_yield=0
var market_ready=false
# Supply is accounted for in batches. People carry stock only after collection.
# Entry fields: stop index, input, output, batch size, completed job.
const TRADE={
	4:[1,"","谷物",4,"卸货"],
	10:[1,"陶罐","橄榄油",2,"封罐"],
	11:[1,"","陶罐",2,"晾陶"],
	12:[1,"谷物","面包",4,"出炉"],
	16:[2,"","戏服",1,"交衣"],
	20:[1,"橄榄油","香膏",2,"调香"],
	23:[2,"面包","",1,"备餐"],
	103:[2,"香膏","",1,"接待浴客"],
	107:[1,"面包","",1,"上菜"],
	17:[1,"","诉状",2,"誊写"],
	5:[1,"诉状","书卷",2,"送卷"],
	6:[0,"书卷","批注",2,"批阅"],
	101:[0,"批注","呈文",2,"拟文"],
	102:[1,"呈文","",1,"批复"]
}
var stores={"谷物":2,"陶罐":2,"面包":2,"橄榄油":2,"香膏":2,"诉状":2,"书卷":2,"批注":2,"呈文":2}
var ferry:Sprite2D
var ferry_phase=0.
var stable:Sprite2D
var ferry_from=Vector2(535,700)
var ferry_to=Vector2(587,615)
var ferry_going=true
var ferry_runs=0
func setup(world):
	g=world
	actors=g.citizens+g.hosts
	for o in g.objects:
		if o[2]==76:beds.append(o[0])
		if o[2]==53 and o[0].position.y==752:
			ferry=o[0]
			ferry.position=ferry_from
	stable=Sprite2D.new()
	stable.texture=g.Actor.HORSE[0]
	stable.flip_h=true
	stable.scale=Vector2(74,55)/stable.texture.get_size()
	stable.position=Vector2(2226,2266)
	stable.offset.y=-stable.texture.get_height()/2.
	g.city.add_child(stable)
	for n in 2:
		for i in 3:
			var b=Sprite2D.new()
			b.texture=BASKET
			b.scale=Vector2(24,21)/b.texture.get_size()
			b.offset.y=-b.texture.get_height()*.5
			b.position=Vector2(2897+i*18,2150+i%2*4) if n==0 else Vector2(2488+i*18,2138+i%2*5)
			g.city.add_child(b)
			displays.append(b)
	for a in actors:
		a.plan=ROUNDS[a.index].duplicate(true)
		if a.index>=100:
			var r=g.rooms[a.index-100]
			for j in a.plan.size():
				a.plan[j][0]=r.keeper_route[j][0]
				a.plan[j][1]=r.keeper_route[j][1]
			a.home=Vector2(a.plan[0][0],a.plan[0][1])
			a.position=a.home
		a.pace=a.spec[5]
		a.pause_at=35.+posmod(a.index*29,68)
		if a.index==26:a.heading=-1
		begin(a)
		if a.working:a.work_left*=.62+fmod(.277*a.index,.38)
	update_beds()

func begin(a):
	var job=a.plan[a.task]
	var dest=Vector2(job[0],job[1])
	if a.index==9 and a.task in [0,3,4]:
		dest.x=beds[plot].position.x+(-10 if a.task==3 else 0)
	a.working=false
	a.prop=""
	a.path.clear()
	if a.index<100:
		dest=g.nearest_free(dest)
		a.path=g.grid.get_point_path(g.cell(a.position),g.cell(dest))
		if a.path.is_empty():
			routes_failed+=1
			push_error("No route for "+a.spec[1]+" to "+str(dest))
			return
		a.path.remove_at(0)
		a.path.append(dest)
	else:
		var room=g.rooms[a.index-100]
		a.path=room.route_to(a.position,dest)
		if a.path.is_empty():routes_failed+=1
	if a.index==26:
		a.path=PackedVector2Array([dest])
		a.heading=1 if dest.x>a.position.x else -1
	a.activity="途中　·　"+job[2]
	if a.index==26:a.activity=["空车返回菜圃","将鲜菜运往集市","牵马去水槽"][a.task]
	if a.position.distance_to(dest)<1:arrive(a)

func arrive(a):
	var job=a.plan[a.task]
	a.working=true
	a.work_left=job[3]
	a.activity=job[2]
	a.prop=job[4]
	a.face=0 if a.index!=26 else (1 if a.heading==1 else 3)
	if a.index==9 and a.task==0 and growth[plot]<1.:
		a.activity="给未熟的菜苗松土"
		a.prop="dig"
	if a.index==26 and a.task==0 and baskets==0:
		a.activity="等马罗装好菜筐"
		a.prop="watch"
	if a.index==27 and stock==0:
		a.activity="整理空摊，等车送菜"
		a.prop="write"
		a.cargo=""
	if a.prop=="fill" or a.prop=="bath":
		var branch=1 if a.index==103 else (2 if a.index in [9,21] else 0)
		a.work_left/=clampf(g.water.draw_water(branch,.19),.55,1.65)

func do_trade(a):
	if not TRADE.has(a.index):return true
	var trade=TRADE[a.index]
	if a.task!=trade[0]:return true
	var input=trade[1]
	var output=trade[2]
	if input!="" and stores[input]==0:
		a.waiting_for=input
		a.work_left=.95
		a.activity="等"+input+"送到"
		a.prop="watch"
		return false
	if input!="":stores[input]-=1
	if output!="":stores[output]=mini(30,stores.get(output,0)+trade[3])
	a.waiting_for=""
	a.completed+=1
	return true

func status(a):
	if a.index>=200:return a.activity
	if a.index==9:return a.activity+"　·　收获 %d 筐"%harvests
	if a.index==26:return a.activity+"　·　送达 %d 筐"%deliveries
	if a.index==27:return a.activity+"　·　已售 %d 筐"%sold
	if a.index==21:return a.activity+"　·　"+g.water.PROFILES[g.water.mode]
	if a.index==18:return a.activity+"　·　已渡河 %d 趟"%ferry_runs
	if TRADE.has(a.index) and a.completed>0:return a.activity+"　·　%s %d 次"%[TRADE[a.index][4],a.completed]
	return a.activity

func context_line(a):
	if a.waiting_for!="":return "今天的"+a.waiting_for+"还没送到。手里这点活儿，只好等一会儿再接着做。"
	match a.index:
		9:
			if soil<.42:return "土已经发白了。你要是路过分水池，能不能多引些水到菜圃来？"
			return "你瞧，刚下沟的水已经漫到根边了。再长几片叶子，莱昂就又有活儿了。"
		26:
			if a.cargo!="":return "这一车都是刚摘的。得赶在日头把叶子晒蔫之前，送到维比娅手里。"
			return "又走了一趟。这马可认得路，在水槽前根本不用我叫停。"
		27:
			if stock==0:return "最后一筐也空了。劳驾你往东看一眼，马车来了没有？"
			return "只剩下 %d 筐了。今天的菜，水灵得很。"%stock
		21:return "刚去池子看过，现在是%s。分配一变，河边下水口的水势要迟一会儿才会跟着变。"%g.water.PROFILES[g.water.mode]
		103:
			if g.water.rate.y<.7:return "今天水势弱了些，池子还得等一会儿才满。先坐下歇歇脚吧。"
			return "听见没有？那阵水声从墙后传来。水池满了，就从另一边流走。"
		12:return "今早送到的谷子磨得很细。掰一小块，蒸汽能把指尖都烫红。"
		4:return "河上的浅底船靠了岸，我们就得把谷子搬上去。城里的面包师可等不了。"
		18:return "你看，那条船已经跑了 %d 趟了。回程我还得捎两只空罐子。"%ferry_runs
	return a.spec[6]

func complete(a):
	if a.resting:
		a.resting=false
		begin(a)
		return
	if not do_trade(a):return
	var carry=a.plan[a.task][5]
	match a.index:
		9:
			match a.task:
				0:
					if growth[plot]<1 or baskets>=3:
						if baskets>=3:a.activity="等马车腾出地方"
						a.work_left=.7
						return
					growth[plot]=0.
					harvests+=1
					current_yield=1
				1:
					baskets+=current_yield
					current_yield=0
				3:soil=clampf(soil+.35*g.water.rate.z,0.,1.)
				4:plot=(plot+1)%beds.size()
		18:
			if a.task==1 and ferry_phase<=.0:ferry_phase=.001
		21:measured+=1
		26:
			if a.task==0:
				if baskets<1:
					a.work_left=.65
					a.activity="等马罗装好菜筐"
					a.prop="watch"
					return
				baskets-=1
			elif a.task==1:
				stock+=1
				deliveries+=1
				# Attribute each unloading to its actual calendar day, even after a rewind.
				var stamp=g.sky.stamp()
				consignments[stamp]=consignments.get(stamp,0)+1
			else:g.water.draw_water(2,.22)
		27:
			if stock==0:carry=""
			if a.task==1:market_ready=stock>0
			if a.task==2 and market_ready and stock>0:
				stock-=1
				sold+=1
				market_ready=false
	a.cargo=carry
	a.work_count+=1
	a.task=(a.task+1)%a.plan.size()
	if time>=a.pause_at and a.task==0 and a.cargo=="" and a.index not in [9,26,27]:
		a.working=true
		a.resting=true
		a.pause_at=time+78+posmod(a.index*31,54)
		a.work_left=4.5+posmod(a.index,4)
		a.activity="歇脚喝水"
		a.prop="jar"
		g.water.draw_water(0,.025)
		return
	begin(a)

func update_beds():
	for i in beds.size():
		var spr=beds[i]
		var ready=growth[i]>=1.
		spr.texture=GROWN if ready else SEED
		spr.scale=Vector2(68,43 if ready else 29+growth[i]*12)/spr.texture.get_size()
		spr.offset.y=-spr.texture.get_height()*.5
		spr.self_modulate=Color("c9b478").lerp(Color.WHITE,soil)
	for i in 3:
		displays[i].visible=baskets>i
		displays[i+3].visible=stock>i

func tick(dt):
	time+=dt
	if ferry!=null and ferry_phase>0:
		ferry_phase+=dt/7.0
		var u=smoothstep(0.,1.,ferry_phase)
		ferry.position=ferry_from.lerp(ferry_to,u if ferry_going else 1.-u)
		ferry.flip_h=not ferry_going
		if ferry_phase>=1:
			ferry_going=not ferry_going
			ferry_phase=0.
			ferry_runs+=1
	var groom=g.citizens[15]
	var led=groom.task==2 and not groom.working and groom.shift==""
	stable.position=stable.position.move_toward(groom.position+Vector2(44,-4) if led else Vector2(2226,2266),dt*38)
	stable.texture=g.Actor.HORSE[groom.pose if led else 0]
	stable.scale=Vector2(74,55)/stable.texture.get_size()
	stable.offset.y=-stable.texture.get_height()/2.
	soil=clampf(soil+dt*(.043*g.water.rate.z-.042+.082*g.sky.runoff()),.07,1.)
	for i in 3:growth[i]=minf(1.,growth[i]+dt*(.004+.021*soil*minf(1.5,g.water.rate.z))*(.23+.77*g.sky.daylight))
	for a in actors:
		if g.social.busy(a):
			a.advance(g.clock,dt,Vector2.ZERO)
			continue
		if g.daily.attend(a,dt):continue
		var prev=a.position
		# A selected speaker waits for the player to catch up.
		if a.spec[1]!=g.nav_label:
			if a.working:
				a.work_left-=dt
				if a.work_left<=0:complete(a)
			else:
				var stride=dt*a.pace
				while stride>0.0 and not a.path.is_empty():
					var dest=a.path[0]
					var distance=a.position.distance_to(dest)
					a.position=a.position.move_toward(dest,stride)
					stride-=distance
					if distance<.001 or a.position==dest:a.path.remove_at(0)
				if a.path.is_empty():arrive(a)
		a.advance(time,dt,a.position-prev)
	update_beds()

func detail(id):
	match id:
		75:return "摊上还剩 %d 筐　·　已运到 %d 筐，卖出 %d 筐"%[stock,deliveries,sold]
		76:return "土壤湿度 %d%%　·　已收 %d 筐，等车 %d 筐"%[roundi(soil*100),harvests,baskets]
		78:return g.water.summary()
		80:return "河口排水量相当于当前进水量的 %d%%"%roundi(g.water.outfall*100/g.water.incoming)
		15,25,11:return g.water.summary()
	return ""
