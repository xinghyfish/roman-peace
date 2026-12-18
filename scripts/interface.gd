extends Node2D
const R=preload("res://scripts/rome.gd")
const INK=Color("0b131b")
const GOLD=Color("edc57a")
const PALE=Color("ffe4a7")
const CREAM=Color("fff9e9")
const JADE=Color("82ece9")
const DIM=Color("bcc7c9")
const FAINT=Color("e8ca8a72")
const DETAIL=Rect2(1112,23,198,64)
const MAP=Rect2(1336,23,123,64)
const WATER=Rect2(1205,23,126,64)
const SOUND=Rect2(1462,23,109,64)
const CLOSE=Rect2(1450,25,127,66)
const TANK=Rect2(20,253,330,54)
const FULL=Rect2(0,0,1600,960)
const TITLE_SHORT={0:"斗兽场",3:"朱庇特神庙",4:"元老院",5:"提图斯门",7:"尤利亚大厅",8:"马塞卢斯剧场",9:"图拉真市场",10:"纪功柱",11:"图拉真浴场",15:"高架水渠",16:"皇宫",17:"维纳斯与罗马",19:"玛尔斯神庙",20:"乌尔皮亚大厅",21:"赫拉克勒斯神庙",22:"波图努斯神庙",23:"屋大维娅柱廊",24:"女祭司之家",26:"金字塔",29:"葡萄藤酒馆",36:"农神庙",37:"福斯蒂娜神庙",38:"档案馆",40:"方尖碑",41:"双子神庙",45:"我的家",75:"车马集市",76:"菜圃",78:"分水池",80:"大排水沟"}
var game
var map_focus=0
var map_hover=-1
var title=SystemFont.new()
var textfont=SystemFont.new()
var roman=SystemFont.new()
var action_box=Rect2()
var pointer=Vector2.ZERO
var labels={}
func _ready():
	title.font_names=PackedStringArray(["Songti SC","STSong","Noto Serif CJK SC","SimSun","PingFang SC"])
	title.font_weight=650
	textfont.font_names=PackedStringArray(["PingFang SC","Hiragino Sans GB","Noto Sans CJK SC","Microsoft YaHei","WenQuanYi Micro Hei"])
	textfont.font_weight=500
	roman.font_names=PackedStringArray(["Baskerville","Georgia","Times New Roman","DejaVu Serif"])
	roman.font_weight=650
func txt(s:String,x:float,y:float,size:int=24,color:Color=CREAM,f:Font=null,align=false):
	if f==null: f=textfont
	if align: x-=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2
	draw_string(f,Vector2(roundf(x),roundf(y)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
func line(a:Vector2,b:Vector2,c:Color,w=1.5):draw_line(a,b,c,w,true)
func diamond(p:Vector2,r:float,c:Color,fill=true,w=1.5):
	var pts=PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r,p+Vector2.UP*r])
	if fill:draw_colored_polygon(pts,c)
	else:draw_polyline(pts,c,w,true)
func shade(r:Rect2,top:Color,bottom:Color):
	draw_polygon([r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)],[top,top,bottom,bottom])
func shadow(s,x,y,sz,col=CREAM,f=null,center=false):
	if f==null:f=textfont
	if center:x-=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x*.5
	draw_string_outline(f,Vector2(roundf(x),roundf(y)+1),s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,4,Color("10121695"))
	txt(s,x,y,sz,col,f)
func key(ch,x,y,hover=false):
	var width=maxf(30,roman.get_string_size(ch,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+14)
	var bg=GOLD if hover else Color("19212bba")
	var rect=Rect2(x-width*.5,y-14,width,28)
	draw_rect(rect,bg)
	draw_rect(rect,PALE if hover else Color("fff4d9cc"),false,1.25)
	txt(ch,x,y+6,18,INK if hover else CREAM,roman,true)
func rule(p:Vector2,sz:float,c=GOLD):
	var dir=Vector2.RIGHT*sz
	for j in 18:
		var u=float(j)/18
		line(p+dir*u,p+dir*(j+1)/18,Color(c,c.a*(1.-u)),1.25)
func solar(p,r):
	for i in 24:
		var v=Vector2.from_angle(i*PI/12)
		var inner=p+v*r*.53
		var side=v.orthogonal()*r*.065
		draw_colored_polygon([inner+side,p+v*r*(.97 if i%3==0 else .72),inner-side],PALE)
	draw_arc(p,r*.43,0,TAU,44,GOLD,1.7,true)
	draw_circle(p,r*.31,PALE,true,-1,true)
	for i in [1,-1]:
		draw_arc(p,r*1.11,PI*.5+i*.12,PI*.5+i*1.98,38,FAINT,1.3,true)
		for j in 8:
			var v=Vector2.from_angle(PI*.5+i*(.24+j*.219))
			var q=p+r*1.11*v
			var a=v.orthogonal()*i*r*.17
			draw_colored_polygon([q+a,q-a,q-a*.8+v*r*.134,q+v*r*.139],GOLD)
	diamond(p+Vector2.DOWN*r*1.14,3.4,PALE)
func heading():
	shade(Rect2(0,0,1600,97),Color("080e15da"),Color("0b111927"))
	shade(Rect2(0,97,1600,60),Color("0b111927"),Color("0b111900"))
	var r=R.district(game.player.position)
	if game.current>=0:
		var d=R.SITES[game.current]
		r=[d[5],d[6].to_upper()]
	if game.sky.daylight<.3:
		game.panel.moon(Vector2(70,54),24,PALE)
		diamond(Vector2(53,40),4,GOLD)
		diamond(Vector2(67,32),2.4,CREAM)
	else:solar(Vector2(70,55),29)
	shadow(r[0],120,56,33,CREAM,title)
	shadow(r[1],121,81,15,PALE,roman)
	if game.current<0:
		compass()
		key("R",1232,51,game.water_view or WATER.has_point(pointer))
		shadow("水道",1260,59,22,JADE if game.water_view else CREAM)
		key("M",1365,51,MAP.has_point(pointer))
		shadow("城图",1393,59,22)
	else:
		var space=game.rooms[game.room_id()]
		var zone=0 if game.player.position.x<361 else (2 if game.player.position.x>1079 else 1)
		for j in 3:
			var x=800+(j-1)*155
			var focus=zone==j or room_tab(pointer)==j
			shadow(space.zones[j],x,58,23 if focus else 20,PALE if focus else DIM,title,true)
			if zone==j:
				rule(Vector2(x,72),57.)
				rule(Vector2(x,72),-57.)
				diamond(Vector2(x,72),4,GOLD)
		key("Q",1150,51,DETAIL.has_point(pointer) or game.show_details)
		shadow("互动点",1176,59,21,JADE if game.show_details else CREAM)
		key("Esc",1335,51,MAP.has_point(pointer))
		shadow("回街上",1376,59,22)
	key("V",1482,51,SOUND.has_point(pointer))
	shadow("静音" if game.muted else "声音",1510,59,21,GOLD if game.muted else CREAM)
func room_tab(p):
	if game.current<0 or p.y<21 or p.y>89:return -1
	for j in 3:
		if absf(800+(j-1)*155-p.x)<75:return j
	return -1
func compass():
	var mid=Vector2(800,58)
	for s in [1,-1]:
		rule(mid,s*347.,Color("fff1c9b0"))
		for j in range(1,22):
			var p=mid+Vector2(j*15*s,0)
			line(p,p-Vector2(0,10 if j%5==0 else 4),Color(1,.96,.84,(1.-j*.037)*.79),1.2)
	for j in [-1,0,1]:
		shadow(["W","N","E"][j+1],800+j*276,39,19,PALE if j==0 else CREAM,roman,true)
	diamond(mid,6,GOLD)
	diamond(mid,3,INK)
	draw_colored_polygon([mid+Vector2(-6,13),mid+Vector2(6,13),mid+Vector2(0,20)],PALE)
	var selected=game.nav_label!="" and not game.route.is_empty()
	var dest=game.route[-1] if selected else Vector2.ZERO
	if not selected:
		var best=INF
		for d in R.SITES:
			if d[4]<0:continue
			var p=Vector2(d[1],d[2])
			var dist=p.distance_to(game.player.position)
			if dist<best:
				best=dist
				dest=p
	var diff=dest-game.player.position
	var bearing=atan2(diff.x,-diff.y)
	var at=mid+Vector2(clampf(bearing/PI*552,-319,319),0)
	diamond(at,13,Color("171920"))
	diamond(at,12,GOLD,false,2.)
	diamond(at,6,JADE if selected else PALE)
	if selected:
		shadow("%s   ·   %d 步"%[game.nav_label,ceili(diff.length()/14.)],800,108,20,PALE,textfont,true)
func doorway(p:Vector2):
	var center=p-Vector2(0,22+3*sin(game.clock*2.9))
	if not Rect2(-32,75,1664,935).has_point(center):return
	var glowing=pointer.distance_to(center)<40
	diamond(center,36,Color("341e159c"))
	diamond(center,32,Color("f9cd6d"),false,3.2)
	diamond(center,28,Color("121b23ed"))
	diamond(center,24,PALE,false,1.45)
	var arch=center+Vector2(0,-2)
	draw_arc(arch,7,PI,TAU,18,CREAM,2.6,true)
	for s in [-1,1]:line(arch+Vector2(7*s,0),arch+Vector2(7*s,11),CREAM,2.5)
	line(arch+Vector2(-10,12),arch+Vector2(10,12),PALE,2.7)
	draw_circle(arch+Vector2(2.6,5),1.7,GOLD)
	var bottom=center+Vector2(0,41)
	for k in [0,1]:
		draw_polyline([bottom+Vector2(-9,-7),bottom,bottom+Vector2(9,-7)],INK if k==0 else GOLD,5 if k==0 else 2.5,true)
	for s in [1,-1]:diamond(center+Vector2(34*s,0),3.7,CREAM if glowing else GOLD)
func bubble(a):
	var q=game.world_to_screen(a.position-Vector2(0,a.high+12))
	if not Rect2(4,114,1592,822).has_point(q):return
	if q.distance_to(game.world_to_screen(game.player.position-Vector2(0,28)))<56:return
	if game.talk.pending.has(a.index):
		shadow(a.spec[1],q.x,q.y,22,JADE,textfont,true)
		diamond(q+Vector2(0,14),8,INK)
		diamond(q+Vector2(0,14),6,JADE,false,2)
		return
	var focus=game.target.get("actor")==a or (game.world_to_screen(a.position-Vector2(0,26))).distance_to(pointer)<48
	if focus:
		var t=a.spec[1]
		shadow(t,q.x,q.y+3,22,PALE,textfont,true)
		diamond(q+Vector2(0,12),3,GOLD)
	else:
		draw_circle(q,13,Color("101722b5"),true,-1,true)
		draw_arc(q,12,-PI*.32,PI*1.22,27,Color("fff4dbd6"),1.45,true)
		draw_colored_polygon([q+Vector2(-5,8),q+Vector2(-4,16),q+Vector2(3,9)],Color("131b23c0"))
		for k in [-1,0,1]:draw_circle(q+Vector2(k*5,0),1.6,CREAM,true,-1,true)
func marks():
	if game.player.seated:return
	var world=(pointer-Vector2(800,480))/game.cam.zoom+game.cam.position
	var hover=game.activities.under(world)
	for o in game.activities.things():
		var p=game.world_to_screen(o.p-Vector2(0,o.area.size.y+5))
		if not Rect2(25,116,1550,700).has_point(p):continue
		var over=hover.get("object")==o
		var near=game.player.position.distance_to(o.p)<104
		if not over and not near and not game.show_details and not o.has("done"):continue
		diamond(p,8,Color("171526d8"))
		diamond(p,6.5,GOLD if o.act=="sit" else JADE,false,1.5)
		diamond(p,2.4,CREAM)
		if over:shadow(game.activities.item_target(o).label,clampf(p.x,151,1449),p.y-16,20,PALE,textfont,true)
		if o.act=="bake" and o.has("ready"):draw_arc(p,12,-PI*.5,-PI*.5+TAU*clampf(1.-(o.ready-game.clock)/o.duration,.01,1.),28,GOLD,2.2,true)
	for a in game.activities.animals():
		var q=game.world_to_screen(a.position-Vector2(0,a.size.y+13))
		if not Rect2(15,109,1570,730).has_point(q):continue
		if a.affection>0:continue
		if game.show_details or hover.get("animal")==a or a==game.target.get("animal"):
			shadow(a.nickname,q.x,q.y,21,PALE,textfont,true)
		elif a.species>=2 or a.position.distance_to(game.player.position)<175:diamond(q,5,PALE)
func helper():
	action_box=Rect2()
	if not game.target.is_empty():
		shade(Rect2(0,782,1600,178),Color("0b101600"),Color("0b1016ec"))
		var s=game.target.label
		var w=textfont.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x
		var start=800-w*.5
		var y=877 if game.target.has("actor") else 893
		action_box=Rect2(start-61,y-32,w+120,76)
		key("E",start-24,y,action_box.has_point(pointer))
		shadow(s,start+7,y+9,25,CREAM)
		for u in [1,-1]:
			var p=Vector2(800+u*(w*.5+66),y)
			diamond(p,4.1,GOLD)
			rule(p,92*u)
		if game.player.seated:
			shadow("移动也可起身",800,939,17,PALE,textfont,true)
		if game.target.has("actor"):
			var a=game.target.actor
			shadow(a.spec[2]+"　·　"+a.activity,800,922,20,PALE,textfont,true)
	elif game.help_time>0 or game.notice_time>0:
		shade(Rect2(0,804,1600,156),Color("0b101600"),Color("070e14de"))
		if game.notice_time<=0:
			var keys=[["WASD","移动",222],["Shift","跑步",388],["E","互动",530],["M","城图",650],["R","水道",768],["Q","互动点",883],["F","回家",1026],["T","时间天气",1147],["H","帮助",1322]]
			if game.current>=0:keys=[["WASD","移动",446],["Shift","跑步",614],["E","互动",770],["Q","互动点",902],["Esc","离开",1080]]
			for item in keys:
				key(item[0],item[2],904)
				shadow(item[1],item[2]+(45 if item[0].length()>1 else 27),912,21)
		else:shadow(game.notice,800,912,23,PALE,textfont,true)
	if game.current>=0 and game.room_intro>0 and game.help_time<=0 and game.target.is_empty() and game.notice_time<=0:
		var text=["试着触摸石晷，看看影子落在哪里","去议员席旁坐一坐","东廊有一只喜欢跟人的小狗","在饮泉洗手，取一块干净浴巾","左侧是狮子，右侧是豹。靠近围栏观察","西边可以烤面包，东边可以试铜秤","走到案前，听听两份不同的证词","西边的烤炉能烤面包，餐厅东侧有猫的水碗","欢迎回家。西厢可核对今日的税账，东厢可以睡到明早"][game.room_id()]
		shade(Rect2(0,810,1600,150),Color("0b101600"),Color("0b1016d9"))
		shadow(text,800,913,22,PALE,textfont,true)
	if game.notice_time>0 and not game.target.is_empty():
		shadow(game.notice,800,837,22,PALE,textfont,true)
func paragraph(s,x,y,sz,w,spacing):
	var row=""
	for ch in s:
		if textfont.get_string_size(row+ch,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x>w and ch not in "，。？！、”":
			txt(row,x,y,sz)
			y+=spacing
			row=""
		row+=ch
	txt(row,x,y,sz)
func draw_conversation(d):
	var talk=game.talk
	shade(Rect2(0,501,1600,180),Color("07111b00"),Color("07111bf4"))
	shade(Rect2(0,681,1600,279),Color("07111bf4"),Color("060d16fd"))
	var p=Vector2(129,782)
	var tex=d.image
	var sz=tex.get_size()*(157./maxf(tex.get_width(),tex.get_height()))
	draw_arc(p,90,.75,5.57,80,FAINT,1.4,true)
	draw_arc(p,95,2.36,4.09,50,GOLD,2,true)
	for u in [-1,1]:diamond(p+Vector2(u*90,0),4,GOLD)
	draw_texture_rect(tex,Rect2(p-sz*.5,sz),false)
	shadow(d.title,248,691,32,PALE,title)
	var x=267+title.get_string_size(d.title,HORIZONTAL_ALIGNMENT_LEFT,-1,32).x
	shadow(d.role,x,690,20,CREAM)
	rule(Vector2(252,709),632,FAINT)
	diamond(Vector2(252,709),4,GOLD)
	if d.said!="":txt("你　「"+d.said+"」",248,748,21,JADE)
	paragraph(d.text,248,792 if d.said!="" else 760,25,635,37)
	diamond(Vector2(253,913),4,JADE)
	txt(d.status,268,920,19,DIM)
	line(Vector2(913,668),Vector2(913,920),FAINT)
	diamond(Vector2(944,663),5,GOLD)
	shadow("你的回答",963,671,23,PALE,title)
	shadow("↑ ↓  选择    回车  回应",1338,670,18,DIM)
	for i in d.choices.size():
		var row=d.choices[i]
		var r=talk.rect(i)
		var active=i==talk.focus
		draw_rect(r,Color("d4ac5b35") if active else Color("90b5cb0e"))
		if active:
			draw_rect(Rect2(r.position,Vector2(3,r.size.y)),GOLD)
			line(r.position,r.position+Vector2(r.size.x,0),FAINT,1.)
		key(str(i+1),r.position.x+34,r.position.y+28,active)
		txt(row[0],r.position.x+66,r.position.y+36,22,PALE if active else CREAM)
		if row.size()==4:diamond(Vector2(r.end.x-23,r.position.y+28),6,JADE,false)
		elif talk.heard.has([d.speaker.index,row[0]]):diamond(Vector2(r.end.x-23,r.position.y+28),3,DIM)
	if talk.BYE.has_point(pointer):draw_rect(talk.BYE,Color("efc3782c"))
	key("E",1411,916)
	txt("告辞",1442,923,21,PALE)
	if d.choices.back().size()==4:
		diamond(Vector2(963,916),5,JADE,false)
		txt("捎个口信",983,923,19,JADE)
func draw_dialogue():
	var d=game.dialogue
	if d.has("choices"):draw_conversation(d);return
	shade(Rect2(0,560,1600,223),Color("050c1500"),Color("080e16e8"))
	shade(Rect2(0,783,1600,177),Color("080e16e8"),Color("090f18fc"))
	var p=Vector2(247,814)
	var tex=d.image
	var sz=tex.get_size()*(154./maxf(tex.get_width(),tex.get_height()))
	draw_arc(p,89,.7,5.6,80,FAINT,1.4,true)
	draw_arc(p,94,2.4,4.1,50,GOLD,2,true)
	for u in [-1,1]:diamond(p+Vector2(u*89,0),5,GOLD)
	draw_texture_rect(tex,Rect2(p-sz*.5,sz),false)
	shadow(d.title,381,752,34,PALE,title)
	var x=409+title.get_string_size(d.title,HORIZONTAL_ALIGNMENT_LEFT,-1,34).x
	shadow(d.role,x,751,21,CREAM)
	var bar=Vector2(383,774)
	diamond(bar,4,GOLD)
	rule(bar,1035,Color("f2d79cb5"))
	paragraph(d.text,381,817,26,1040,41)
	if d.get("status","")!="":
		diamond(Vector2(386,901),4,JADE)
		txt(d.status,402,908,20,JADE)
	key("E",1337,901)
	txt("收起",1367,909,20,PALE)
func effects():
	game.atmosphere.precipitation(self)
	var t=game.clock
	if game.current<0:
		if game.player.position.x<1210:
			for j in 84:
				var y=fposmod(j*153.77+t*15,2500.0)
				var x=R.river(y)+sin(j*6.98)*58
				var p=game.world_to_screen(Vector2(x,y))
				var on_bridge=false
				for b in R.BRIDGES:
					if abs(y-b)<50:on_bridge=true
				if not on_bridge:line(p,p+Vector2(8+sin(j+t)*8,0),Color(0.9,1,1,0.45+sin(j+t*3)*0.35),2)
		for j in int(42*game.sky.daylight*(1.-game.sky.cloud)):
			var p=Vector2(fposmod(1007.0*j+t*21+12*sin(t+j),1600.0),fposmod(j*677.55+t*13+sin(t+j*2)*19,960.0))
			draw_circle(p,1.9+sin(j),Color(1,.99,.7,.32+sin(t*1.2+j)*.23))
		for j in (3 if game.sky.daylight>.68 and game.sky.rain<.2 and game.sky.snow<.2 else 0):
			var p=Vector2(fposmod(t*99+605.0,3100)-450+j*35,170+34*j+sin(t*0.8+j)*25)
			var v=Vector2(11,5*sin(t*8+j))
			draw_polyline([p-v,p,p+Vector2(v.x,-v.y)],Color("381d284e"),2.8,true)

	if not game.route.is_empty():
		for i in range(0,game.route.size(),3):
			var p=game.world_to_screen(game.route[i])
			draw_circle(p,4,Color("633b36c0"))
			draw_circle(p,2.6,Color("ffedac"))
		var p=game.world_to_screen(game.route[-1])
		draw_arc(p,19+sin(t*5)*3,0,TAU,30,GOLD,4,true)

func project_map(p:Vector2):
	return p*Vector2(.47,.307)+Vector2(54,114)
func closest_site():
	var best=INF
	var result=0
	for i in R.SITES.size():
		var d=R.SITES[i]
		var dist=game.player.position.distance_to(Vector2(d[1],d[2]))
		if dist<best:
			best=dist
			result=i
	return result
func site_at(p:Vector2):
	for i in labels:
		if labels[i].has_point(p):return i
	return -1

const PINS={
	0:Vector2(1291,545),1:Vector2(513,366),2:Vector2(954,800),3:Vector2(613,474),
	4:Vector2(796,448),5:Vector2(1110,542),6:Vector2(972,544),7:Vector2(719,641),
	8:Vector2(508,640),9:Vector2(1024,254),10:Vector2(817,243),11:Vector2(1347,371),
	12:Vector2(453,183),13:Vector2(466,276),14:Vector2(191,257),15:Vector2(1443,712),
	16:Vector2(920,717),17:Vector2(1108,449),18:Vector2(418,454),19:Vector2(1034,344),
	20:Vector2(816,337),21:Vector2(596,728),22:Vector2(452,728),23:Vector2(436,548),
	24:Vector2(1076,631),25:Vector2(1168,719),26:Vector2(687,799),29:Vector2(1233,254),
	36:Vector2(642,557),37:Vector2(946,450),38:Vector2(661,383),39:Vector2(791,537),
	40:Vector2(630,235),41:Vector2(881,628),
	45:Vector2(1306,632),78:Vector2(1315,714),80:Vector2(365,630),76:Vector2(1496,794),75:Vector2(1220,800)}
func pin(d):
	return PINS.get(d[0],project_map(Vector2(d[1],d[2])))
func pipe_point(p,atlas_mode):
	return project_map(p) if atlas_mode else game.world_to_screen(p)
func water_lines(atlas_mode):
	var net=game.water
	if not atlas_mode:draw_rect(FULL,Color("06172560"))
	for item in net.pipes:
		var pts=item[0]
		var branch=item[1]
		var flow=net.rate[branch] if branch<3 else (net.incoming if branch==3 else net.outfall)
		var c=Color("f8bb63") if branch==4 else JADE
		var width=(1.7 if atlas_mode else 3.7)*clampf(sqrt(flow),.69,1.65)
		var offset=0.
		for i in range(1,pts.size()):
			var a=pipe_point(pts[i-1],atlas_mode)
			var b=pipe_point(pts[i],atlas_mode)
			if branch==3 and not atlas_mode:
				a.y-=game.cam.zoom.y*235.
				b.y-=game.cam.zoom.y*235.
			var d=a.distance_to(b)
			if d<.1:continue
			if not Rect2(a,b-a).abs().grow(12).intersects(FULL):
				offset+=d
				continue
			line(a,b,Color("081823bb"),width+4)
			line(a,b,Color(c,.76),width)
			var direction=(b-a)/d
			var side=direction.orthogonal()*(3 if atlas_mode else 5)
			var period=48. if atlas_mode else 86.
			var first=fposmod(game.clock*(39 if atlas_mode else 82)*flow-offset,period)
			while first<d:
				var dot=a+direction*first
				draw_colored_polygon([dot+direction*side.length()*1.5,dot+side-direction*4,dot-side-direction*4],CREAM)
				first+=period
			offset+=d
		if pts.size()>0 and branch!=3:
			var p=pipe_point(pts[-1],atlas_mode)
			draw_circle(p,4 if atlas_mode else 7,INK)
			draw_circle(p,2.5 if atlas_mode else 4,c)
	for port in net.drains:
		var p=pipe_point(port[0],atlas_mode)
		draw_circle(p,6 if atlas_mode else 10,INK)
		draw_arc(p,5 if atlas_mode else 9,0,TAU,30,JADE,2,true)
		draw_circle(p,2.5 if atlas_mode else 4,JADE)
func water_card():
	var net=game.water
	var rect=Rect2(0,112,405,217)
	draw_polygon([rect.position,Vector2(rect.end.x,112),rect.end,Vector2(0,329)],[Color("081523ee"),Color("08152300"),Color("08152300"),Color("081523ee")])
	shadow(net.PROFILES[net.mode],43,151,25,PALE,title)
	shadow("水渠配水",194,151,18,DIM)
	for j in 3:
		var y=179+j*29
		var t=net.SPLITS[net.mode][j]
		shadow(net.BRANCH[j],44,y+7,19)
		line(Vector2(103,y),Vector2(237,y),Color("253043da"),5)
		line(Vector2(103,y),Vector2(103+134*minf(1,net.delivered[j]),y),JADE,4)
		diamond(Vector2(103+134*t,y),4,CREAM)
		shadow("%d%%"%roundi(t*100),253,y+7,18,CREAM)
	key("G",59,282,TANK.has_point(pointer))
	shadow("前往分水池",85,289,19,PALE)
	shadow("供水",46,335,18,JADE)
	shadow("排水",124,335,18,GOLD)
func rose(p):
	for i in 32:
		var v=Vector2.from_angle(i*TAU/32)
		line(p+v*38,p+v*(47 if i%4==0 else 42),FAINT,1)
		if i%4==0:
			var q=v.orthogonal()*(5 if i%8==0 else 3)
			var top=p+v*(36 if i%8==0 else 20)
			draw_colored_polygon([p-q,p+q,top],PALE if i==24 else GOLD)
			draw_colored_polygon([p,p+q,top],Color("685e48"))
	draw_arc(p,32,0,TAU,60,FAINT,1.2,true)
	draw_circle(p,4,INK)
	diamond(p,2,PALE)
	txt("N",p.x,p.y-55,18,PALE,roman,true)
func atlas():
	labels.clear()
	draw_rect(FULL,Color("0b131bef"))
	shade(Rect2(0,108,1600,742),Color("222e36"),Color("13232c"))
	# Fine survey lines and projected building footprints keep the map aligned with the streets.
	for x in range(28,1600,49):line(Vector2(x,109),Vector2(x,849),Color("e2c98e09"),1)
	for y in range(134,850,49):line(Vector2(0,y),Vector2(1600,y),Color("e2c98e09"),1)
	for o in game.objects:
		var pt=project_map(o[0].position)
		if not Rect2(30,153,1540,689).has_point(pt):continue
		var w=o[1].size.x*.38
		var h=minf(o[1].size.y*.18,38)
		if o[2] in [30,31,32,84,85,86,87,88,89,90,91]:
			draw_circle(pt,w*.25,Color("619a9029"))
			draw_circle(pt,w*.15,Color("75aea433"))
		elif w>18:
			var shape=Rect2(pt-Vector2(w*.5,h),Vector2(w,h))
			draw_rect(shape,Color("bfad8c13"))
			draw_rect(shape,Color("eed5a521"),false,1)
	for road in game.Roads.LANES:
		var pts=game.Roads.points(road)
		for n in range(1,pts.size()):
			var a=project_map(pts[n-1])
			var b=project_map(pts[n])
			line(a,b,Color("cfb89034"),5)
			line(a,b,Color("d2bf9c36"),1.3)
	var river=PackedVector2Array()
	for y in range(-20,2398,7):river.append(project_map(Vector2(R.river(y),y)))
	draw_polyline(river,Color("709d97"),42,true)
	draw_polyline(river,Color("1c5561"),40,true)
	draw_polyline(river,Color("236672"),30,true)
	for y in R.BRIDGES:
		var a=project_map(Vector2(R.river(y),y))
		line(a-Vector2(36,0),a+Vector2(36,0),Color("0d212c"),11)
		line(a-Vector2(36,0),a+Vector2(36,0),Color("c9ac77"),6)
	for i in 3:txt("台伯河"[i],project_map(Vector2(R.river(795+i*92),795+i*92)).x,365+i*28,19,Color("9ed5d3"),title,true)
	rose(Vector2(1491,207))
	if game.water_view:water_lines(true)
	for y in [108,850]:
		line(Vector2(0,y),Vector2(1600,y),Color("c8ab76b2"),1)
		diamond(Vector2(800,y),5,GOLD)
	solar(Vector2(71,54),25)
	txt("罗马城图",121,66,36,CREAM,title)
	txt("R O M A    ·    公元 %d 年"%game.sky.year,303,64,19,GOLD)
	if game.water_view:
		txt("供水",602,63,20,JADE)
		txt("排水",689,63,20,GOLD)
		txt(game.water.PROFILES[game.water.mode],790,63,21,CREAM)
	else:
		diamond(Vector2(629,55),10,GOLD,false,2.3)
		diamond(Vector2(629,55),4,PALE)
		txt("可进入",655,63,21)
		draw_circle(Vector2(791,55),7,JADE,true,-1,true)
		txt("你的位置",815,63,21)
	txt("已到访   %d  /  %d"%[game.seen.size(),R.SITES.size()],982,63,21,PALE)
	key("R",1232,54,game.water_view or WATER.has_point(pointer))
	txt("水道",1260,62,21,JADE if game.water_view else CREAM)
	if not game.talk.pending.is_empty():
		diamond(Vector2(1348,54),7,JADE,false,2)
		txt("口信",1365,62,19,JADE)
	key("Esc",1470,54,CLOSE.has_point(pointer))
	txt("关闭",1512,62,21)
	for i in R.SITES.size():
		var d=R.SITES[i]
		var p=pin(d)
		var active=map_focus==i
		var water_site=d[0] in [15,11,25,75,76,78,80]
		if game.water_view and not water_site and not active:
			diamond(p,5,Color("f5e7bf87"))
			labels[i]=Rect2(p-Vector2(12,12),Vector2(24,24))
			continue
		var name_short=TITLE_SHORT.get(d[0],d[5])
		var width=textfont.get_string_size(name_short,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+18
		var tex=game.site_sprites[d[0]].texture
		var wh=tex.get_size()
		var sz=wh*minf(85./wh.x,44./wh.y)
		var label=Rect2(p+Vector2(-width*.5,2),Vector2(width,26))
		labels[i]=Rect2(p-Vector2(maxf(sz.x,width)*.5,50),Vector2(maxf(sz.x,width),78))
		if active:
			for r in 7:draw_circle(p-Vector2(0,20),53-r*4,Color("ffdb8a0b"),true,-1,true)
			draw_arc(p-Vector2(0,15),47,PI*1.08,PI*1.92,40,GOLD,1.5,true)
		draw_texture_rect(tex,Rect2(p-Vector2(sz.x/2,sz.y),sz),false,Color.WHITE if active or d[4]>=0 or game.water_view else Color("d4c9b4"))
		draw_rect(label,GOLD if active else Color("101c25e0"))
		if d[4]>=0:
			diamond(p+Vector2(0,-43),10,INK)
			diamond(p+Vector2(0,-43),9,GOLD,false,2)
			diamond(p+Vector2(0,-43),4,PALE)
		txt(name_short,p.x,p.y+22,18,INK if active else (PALE if d[4]>=0 else CREAM),textfont,true)
		if game.seen.has(i):draw_circle(label.end,3.5,JADE)
		if game.talk.at_site(d[0]):
			var target=Vector2(label.end.x-3,label.position.y)
			diamond(target,12,INK)
			diamond(target,9,JADE,false,2.5)
			diamond(target,3,CREAM)
	var me=project_map(game.player.position)
	for i in labels:
		if labels[i].grow(6).has_point(me):
			me=Vector2(labels[i].position.x-14,labels[i].position.y+38)
			break
	draw_circle(me,13,INK,true,-1,true)
	draw_arc(me,11,0,TAU,40,JADE,2.6,true)
	draw_circle(me,5.2,JADE,true,-1,true)
	var d=R.SITES[map_focus]
	txt(d[5],55,900,27,PALE,title)
	txt(d[6],55,931,19,DIM,roman)
	paragraph(d[7],408,895,20,831,30)
	key("Enter",1342,901)
	txt("步行前往",1396,909,22,PALE)
func _draw():
	if game==null:return
	pointer=get_viewport().get_mouse_position()
	if game.show_map:atlas()
	else:
		effects()
		if game.dialogue.is_empty():
			if game.current<0:
				if game.water_view:water_lines(false)
				for d in R.SITES:
					if d[4]>=0:doorway(game.world_to_screen(Vector2(d[1],d[2])))
				if game.water_view:
					water_card()
					var p=game.world_to_screen(game.water.TANK)-Vector2(0,42)
					diamond(p,20,INK)
					diamond(p,19,JADE,false,2)
					diamond(p,7,CREAM)
			else:
				var p=game.world_to_screen(game.EXIT).clamp(Vector2(60,120),Vector2(1540,942))
				for pair in [[INK,10],[GOLD,5]]:draw_polyline([p+Vector2(-18,-5),p+Vector2(0,8),p+Vector2(18,-5)],pair[0],pair[1],true)
			marks()
			for a in game.active_people():
				if not game.social.busy(a):bubble(a)
			game.social.draw(game,self)
			helper()
		else:draw_dialogue()
		heading()
		game.panel.chip()
		if game.panel.open:game.panel.draw()
	if game.fade>0:draw_rect(FULL,Color(0.04,0.08,0.1,game.fade))
