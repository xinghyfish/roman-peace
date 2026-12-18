extends RefCounted
# An exchange temporarily borrows the actors' facing and time, never their
# routes, inventory or task index. The first speaker is the first entry.
const PAIRS={
	[0,2]:[["小提图斯，今天也来等你爹？","我还得替他往上送一壶水！"],["别跑，石板边上有个缺口。","知道啦，上回就是它绊掉了我的鞋。"]],
	[0,1]:[["今天留一串给我吧。","你换班前来。散场可就没了。"],["谁把果核扔在过道上了？","我去拿扫帚。你守着这筐！"]],
	[1,2]:[["先说好，最大的那颗归谁？","我妹妹。她又跑赢了我。"]],
	[3,7]:[["这几枝，送到院里去吗？","劳你放在水池旁，别靠近火。"],["明晨还要白花吗？","要，留半束给刚来的孩子。"]],
	[5,6]:[["老师，我又把第二句忘了。","那就停一停。看，人人都在等你。"],["这卷书，您打算送给谁？","给马可。叫他读完再回信！"]],
	[6,17]:[["昨日的诉状誊好了吗？","好了。这回我另拿了一块蜡板。"]],
	[5,17]:[["卷子能让我先看一眼吗？","别拿走最后那一卷，我还没校完。"]],
	[9,26]:[["莱昂，空筐放篱外就好。","好。嫩菜装在最上面，别压坏了。"],["马怎么又往地里瞧？","它惦记着你手上那两片叶子。"]],
	[26,27]:[["维比娅，先把秤腾出来。","放心，空筐也给你留好了。"]],
	[21,9]:[["沟尾也能见水了吗？","再走两步，看那一排新叶子。"]],
	[21,26]:[["马喝够了，叫我一声。","好，你要量水槽，我就让开。"]],
	[10,12]:[["炉边还缺油吗？","留一小罐。今晚要烤薄饼。"]],
	[100,200]:[["把记号留在这条缝边。","等光斑移过去，我就量第二遍。"]],
	[101,211]:[["河岸的请愿书排在第几份？","下一份。两边的街坊都到了。"]],
	[102,220]:[["外省的使者到了吗？","到了，陛下。随身带着桥的图纸。"]],
	[230,231]:[["找你朋友？方才他还在找你。","这次我不动了，就在这儿等。"]],
	[103,232]:[["西廊还缺几条浴巾？","两条。池边那几条全湿透了。"]],
	[104,240]:[["能让孩子们走近些吗？","留在栏杆外头。豹刚睡醒。"]],
	[105,250]:[["这筐挑得好，怎么少了一只？","问趴在篮子里的猫吧！"]],
	[106,260]:[["你猜哪一边会赢？","等两边都说完，您再问我一次。"]],
	[107,270]:[["塔西亚，炉门开了吗？","开了！你闻，边上刚刚烤脆。"]],
	[270,273]:[["面包要掰开吗？","掰开吧，一半拿来蘸汤。"]],
	[271,272]:[["船上缺一只会捉鼠的猫。","蜂蜜可不行，它连船都没见过。"]],
	[240,241]:[["看清豹尾巴尖了吗？","看清了！动一下，我就数一下。"]],
	[221,222]:[["能借窗边的光看看布吗？","来，我把月桂往边上挪挪。"]]
}
const ROOMS=[
	["看，光正落在柱子后面。","站到这边，地上的圆就全了。"],
	["河岸的事议到哪儿了？","别急，档案员刚送来一叠蜡板。"],
	["方才是谁来请愿？","织坊派来的人，带了一封信。"],
	["你也听见隔壁池里的笑声了？","有人穿着两只左脚鞋出来了。"],
	["嘘，听见爪子挠地的声音了吗？","听见了。隔着栏杆也听得清。"],
	["刚才那一篮，称过了没有？","再过一遍秤吧，稳妥些。"],
	["证人到底听见了什么？","一声响。是锤子还是钟，还在争。"],
	["这锅汤里放了什么？","我只尝出了扁豆和一小把葱。"]]
const STREET=[["前头那条路好走吗？","沿着柱廊走，能少绕一个弯。"],["你也听见车轮响了？","听见了。空车才有这动静。"],["井边还排着队吗？","刚散。你现在去，正好。"]]
const SNOW=[["看，雪落到你的肩上了。","先别掸，让我看看有几瓣。"],["脚下小心，缝里结了冰。","我踩着你的脚印走。"],["屋瓦都白了！","小声点，听雪从檐口往下掉。"]]
const TURN=3.25
var pair=[]
var lines=[]
var faces=[]
var elapsed=0.
var wait=.55
var cooldown={}
var encounters={}
var bubble_rect=Rect2()
func busy(a):return a in pair
func speaker():return pair[0 if elapsed<TURN else 1]
func stop(delay=1.6):
	for i in pair.size():
		pair[i].face=faces[i]
		pair[i].conversing=false
		pair[i].queue_redraw()
	pair=[]
	bubble_rect=Rect2()
	wait=delay

func accessible(g,a,b):
	var n=ceili(a.position.distance_to(b.position)/8.)
	for j in range(1,n):
		var point=a.position.lerp(b.position,float(j)/n)
		if g.current<0:
			if not g.open_cell(g.cell(point)):return false
		elif not g.rooms[g.room_id()].is_free(point):return false
	return true

func eligible(g,a):
	if not a.visible or a.spec[1]==g.nav_label or g.daily.itinerary(a)!=a.shift:return false
	if a.shift!="" and not (a.shift in ["lunch","rain","snow"] and a.path.is_empty()):return false
	if a.index==26 and not a.working:return false
	return Rect2(35,252,1530,586).has_point(g.world_to_screen(a.position))

func tick(g,dt):
	if not pair.is_empty():
		elapsed+=dt
		if elapsed>=TURN*2. or not eligible(g,pair[0]) or not eligible(g,pair[1]):
			stop()
		return
	wait-=dt
	if wait>0. or g.panel.open or g.water_view:return
	wait=.5
	var candidates=g.active_people().filter(func(a):return eligible(g,a) and cooldown.get(a.index,0.)<=g.clock)
	var best=INF
	for i in candidates.size():
		var a=candidates[i]
		for j in range(i):
			var b=candidates[j]
			var length=a.position.distance_to(b.position)
			if length<32 or length>148 or not accessible(g,a,b):continue
			var known=PAIRS.has([a.index,b.index]) or PAIRS.has([b.index,a.index])
			var score=length*.45+g.player.position.distance_to((a.position+b.position)*.5)-(145 if known else 0)
			if score<best:
				best=score
				pair=[a,b] if PAIRS.has([a.index,b.index]) else [b,a]
	if pair.is_empty():return
	var ids=[pair[0].index,pair[1].index]
	var count=encounters.get(ids,0)
	encounters[ids]=count+1
	var choices=PAIRS.get(ids,[])
	if g.room_id()>=0 and g.room_id()<ROOMS.size() and (choices.is_empty() or count%2==1):
		if choices.is_empty() and count%2==1:
			lines=["外面还在下雪吗？","刚进来的人，肩头上都是白的。"] if g.sky.weather==g.sky.SNOW else ["你也在等人？","说好在门口见，我却先进来了。"]
		else:lines=ROOMS[g.room_id()]
	elif g.current<0 and g.sky.weather==g.sky.SNOW:lines=SNOW[0 if g.sky.depth<.8 else (count+ids[0])%SNOW.size()]
	elif g.current<0 and g.sky.rain>.2:lines=["这阵雨还得下多久？","等檐下的水断了再走吧。"]
	elif not choices.is_empty() and (choices.size()>1 or count%2==0):lines=choices[count%choices.size()]
	else:lines=STREET[(count+ids[0])%STREET.size()]
	elapsed=0.
	faces=[pair[0].face,pair[1].face]
	for i in 2:
		var a=pair[i]
		var d=pair[1-i].position-a.position
		a.face=(1 if d.x>0 else 3) if absf(d.x)>absf(d.y)*.55 else (0 if d.y>0 else 2)
		a.conversing=true
		cooldown[a.index]=g.clock+16.+posmod(a.index*7,6)
		a.advance(g.clock,0.,Vector2.ZERO)

func draw(g,h):
	bubble_rect=Rect2()
	if pair.is_empty() or g.panel.open or g.water_view:return
	var a=speaker()
	var q=g.world_to_screen(a.position-Vector2(0,a.high+8))
	var j=0 if elapsed<TURN else 1
	var t=elapsed-j*TURN
	var alpha=clampf(minf(t,TURN-t)*5.5,0.,1.)
	var width=maxf(h.textfont.get_string_size(lines[j],0,-1,23).x,h.textfont.get_string_size(a.spec[1],0,-1,18).x)+45
	var x=clampf(q.x-width*.5,17,1583-width)
	var y=q.y-91+(1.-alpha)*6
	if y<97:return
	bubble_rect=Rect2(x,y,width,78)
	var accent=h.GOLD if j==0 else h.JADE
	var ink=Color("091624")
	h.draw_rect(bubble_rect.grow(3.),Color(ink,alpha*.23))
	h.draw_rect(bubble_rect,Color(ink,alpha*.92))
	h.line(Vector2(x,y),Vector2(x+width,y),Color(accent,.84*alpha),1.6)
	h.draw_colored_polygon([Vector2(q.x-10,y+78),Vector2(q.x+10,y+78),Vector2(q.x,y+90)],Color(ink,alpha*.92))
	h.diamond(Vector2(x+21,y+22),3,Color(accent,alpha))
	h.txt(a.spec[1],x+33,y+29,18,Color(accent,alpha))
	h.txt(lines[j],x+21,y+61,23,Color(h.CREAM,alpha))
