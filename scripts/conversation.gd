extends RefCounted
const Voices=preload("res://scripts/voices.gd")
# Sender → recipient, offer, acceptance, message, reply, return, thanks.
# Visiting someone by itself never advances a conversation.
const ERRANDS={
	2:[0,"要我替你跟卢基乌斯打声招呼吗？","告诉门前的卫兵，我在等我爹，他一散场就赶我走。","提图斯在等他爹下桅杆。","原来是那孩子！叫他守在我身边，别往人堆里钻。","卢基乌斯让你跟着他等。","太好了！站在他旁边，爹从最顶上也能找着我。"],
	1:[12,"我替你问问面包师要不要葡萄。","去找普布利乌斯吧。若他肯收，我就把熟透的那筐留给他。","萨比娜有筐熟葡萄，你收吗？","收！告诉她，给我留半筐就够。那孩子想吃的葡萄面包有着落了。","普布利乌斯要半筐。","那我得先把弟弟那份挑出来，免得他又守着人家的炉子不走。"],
	9:[26,"见到莱昂，我替你捎句话吧。","告诉他空筐叠起来倒扣着放。山羊又学会踩着筐翻篱笆了。","马罗说，空筐别给山羊当梯子。","难怪！上回我只看到篱笆上露出两只耳朵。告诉他，我把筐收到车底下。","莱昂说空筐都放车底下。","这下可好。它要再想吃我的菜，就得先学会拉车。"],
	24:[101,"要我去元老院给马可捎话吗？","就提醒他一件事。写好的回信，千万别又夹在书卷里。","福斯蒂娜请你翻翻书卷。","……果然在这里。替我告诉她，信封上粘的那片花瓣我也找着了。","他连那片花瓣都找到了。","亏他还记得。那是我们一起从花冠上取下来的第一片。"],
	102:[21,"我去替您问问测量员。","去分水池附近找维特鲁斯。问他，隔街的两座喷泉，怎样才算各得其所？","皇帝想知道怎样公平分水。","请告诉陛下，把两只一样的罐子同时放到水口。先别比满得快慢，先数数后面各排了多少人。","维特鲁斯说，也要数排队的人。","说得好。如果一边要供养两倍的人，分到一样多的水，反倒不公。"],
	107:[270,"我去问塔西亚面包好了没。","去西边炉旁找她。问问第一炉能不能赶上这锅汤。","女主人问，面包赶得上热汤吗？","赶得上。告诉她先别撒胡椒，等我把最脆的那一只留给她。","塔西亚给你留了最脆的一只。","她还记得！我也给她留一碗锅底的豆子，那儿最稠。"]
}
const BYE=Rect2(1377,888,164,58)
var progress={}
var heard={}
var focus=0
# Hints identify a district or a workplace. Residents still walk and go home.
const PLACES={0:0,2:0,1:0,12:9,9:76,26:75,24:16,101:4,102:16,21:78,107:29,270:29}
var pending={}
func at_site(id):
	return id in pending.values()
func hand_off(g,d,sender,stage):
	progress[sender]=stage+1
	pending.erase(d.speaker.index)
	if stage==2:
		d.status="口信已送达　·　"+d.title+"收到了回话"
		return
	var next=ERRANDS[sender][0] if stage==0 else sender
	pending[next]=PLACES[next]
	var person=g.citizens[next] if next<100 else (g.hosts[next-100] if next<200 else g.rooms[(next-200)/10].people[1+next%10])
	var place=g.hud.TITLE_SHORT[PLACES[next]]
	d.status=("捎话给" if stage==0 else "回话给")+person.spec[1]+"　·　"+place+("附近" if next<100 else "内")

func options(g,a):
	var lines=Voices.LINES[a.index]
	var reply=lines[3]
	if reply=="":
		match a.index:
			26:reply="已经卸下 %d 筐。"%g.life.deliveries+("这一筐还得过了路口才算。" if a.cargo!="" else "等马歇一口气，我再去菜圃。")
			27:reply="摊上还有 %d 筐，已经卖出 %d 筐。"%[g.life.stock,g.life.sold]+("莱昂该到了。" if g.life.stock==0 else "你慢慢挑。")
			_:reply=g.life.context_line(a)
	var rows=[[lines[0],lines[1]],[lines[2],reply]]
	for sender in ERRANDS:
		var step=progress.get(sender,0)
		var trip=ERRANDS[sender]
		if step<3 and a.index==(trip[0] if step==1 else sender):
			rows.append([trip[1+step*2],trip[2+step*2],sender,step])
			break
	if rows.size()==2 and g.sky.weather==g.sky.SNOW:
		var snow="屋里暖和，进来先把鞋底的雪蹭一蹭吧。"
		if g.current<0:
			snow=["踩着我的脚印走吧。石缝都叫雪盖住了。","雪落在瓦上还没声，檐下滴水才知道它要化了。","听，街上安静了，连木轮压雪都能听见。"][a.index%3]
			if g.sky.depth<.3:snow="刚才有一片落在我眼睫毛上。一眨眼，就成了水珠。"
		elif a.index in [100,200,201,202,203]:snow="站在穹顶的圆孔下面抬头看。满天的雪，到了这里就只剩圆圆的一小片。"
		rows.append(["这场雪真难得。",snow])
	return rows

func begin(g,a,words):
	focus=0
	g.dialogue={"title":a.spec[1],"role":a.spec[2],"text":words,"image":a.portrait,
		"status":g.life.status(a),"speaker":a,"choices":options(g,a),"said":""}
	a.visits+=1

func choose(g,i):
	var d=g.dialogue
	if i<0 or i>=d.choices.size():return
	var row=d.choices[i]
	d.said=row[0]
	d.text=row[1]
	heard[[d.speaker.index,row[0]]]=true
	if row.size()==4:
		hand_off(g,d,row[2],row[3])
		d.choices=options(g,d.speaker)
	focus=mini(i,d.choices.size()-1)
	g.sound("page",-14)

func key(g,k):
	match k:
		KEY_W,KEY_UP,KEY_S,KEY_DOWN:
			focus=posmod(focus+(-1 if k in [KEY_W,KEY_UP] else 1),g.dialogue.choices.size())
		KEY_1,KEY_2,KEY_3:choose(g,k-KEY_1)
		KEY_KP_1,KEY_KP_2,KEY_KP_3:choose(g,k-KEY_KP_1)
		KEY_ENTER,KEY_KP_ENTER:choose(g,focus)
		KEY_ESCAPE,KEY_E,KEY_SPACE:g.interact()
func rect(i):
	return Rect2(944,689+64*i,600,56)
func hover(d,p):
	for i in d.choices.size():
		if rect(i).has_point(p):
			focus=i
			return i
	return -1
func click(g,p):
	if BYE.has_point(p):g.interact()
	else:choose(g,hover(g.dialogue,p))
