extends Node2D
const R=preload("res://scripts/rome.gd")
const INK=Color("162e32")
const DEEP=Color("10262bee")
const RED=Color("902f29")
const GOLD=Color("f1c67b")
const PALE=Color("ffe9b6")
const CREAM=Color("fff4d7")
const BRONZE=Color("a97747")
const MAP=Rect2(1342,31,150,64)
const SOUND=Rect2(1506,31,64,64)
const CLOSE=Rect2(1485,36,75,62)
const TITLE_SHORT={0:"斗兽场",3:"朱庇特神庙",4:"元老院",5:"提图斯门",7:"尤利亚大厅",8:"马塞卢斯剧场",10:"纪功柱",11:"图拉真浴场",15:"高架水渠",16:"皇宫",17:"维纳斯与罗马",19:"玛尔斯神庙",20:"乌尔皮亚大厅",21:"赫拉克勒斯神庙",22:"波图努斯神庙",23:"屋大维娅柱廊",24:"女祭司之家",26:"金字塔",29:"葡萄藤酒馆",36:"农神庙",37:"福斯蒂娜神庙",38:"档案馆",40:"方尖碑",41:"双子神庙"}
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
	title.font_weight=750
	textfont.font_names=PackedStringArray(["PingFang SC","Hiragino Sans GB","Noto Sans CJK SC","Microsoft YaHei","WenQuanYi Micro Hei"])
	textfont.font_weight=550
	roman.font_names=PackedStringArray(["Baskerville","Georgia","Times New Roman","DejaVu Serif"])
	roman.font_weight=650
func txt(s:String,x:float,y:float,size:int=24,color:Color=CREAM,f:Font=null,align=false):
	if f==null: f=textfont
	if align: x-=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2
	draw_string(f,Vector2(roundf(x),roundf(y)),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)
func polygon(r:Rect2,k:float):
	var a=r.position
	var b=r.end
	return PackedVector2Array([a+Vector2(k,0),Vector2(b.x-k,a.y),Vector2(b.x,a.y+k),b-Vector2(0,k),b-Vector2(k,0),Vector2(a.x+k,b.y),Vector2(a.x,b.y-k),a+Vector2(0,k),a+Vector2(k,0)])
func panel(r:Rect2,k=10.0,bg=DEEP,outline=GOLD):
	var poly=polygon(r,k)
	draw_colored_polygon(polygon(Rect2(r.position+Vector2(0,5),r.size).grow(2),k),Color("23101d55"))
	draw_colored_polygon(poly,bg)
	draw_polyline(poly,Color("422430"),5,true)
	draw_polyline(poly,outline,2,true)
	draw_polyline(polygon(r.grow(-5),maxf(k-3,1)),Color("ecc7846d"),1.0,true)
func diamond(p:Vector2,r:float,col:Color):
	draw_colored_polygon([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r],col)
func line(a:Vector2,b:Vector2,c:Color,w=2.0):draw_line(a,b,c,w,true)
func badge(at:Vector2):
	draw_circle(at+Vector2(0,3),49,Color("241c28a1"),true,-1,true)
	draw_circle(at,48,Color("36212b"),true,-1,true)
	draw_circle(at,46,GOLD,true,-1,true)
	draw_circle(at,43,RED,true,-1,true)
	draw_arc(at,39,0,TAU,64,Color("d88048"),1.6,true)
	var sun=at+Vector2(0,-4)
	for i in 16:
		var a=Vector2.from_angle(i*PI/8.0)
		var q=a.orthogonal()*2.4
		draw_colored_polygon([sun+a*14+q,sun+a*(26 if i%2==0 else 21),sun+a*14-q],PALE)
	draw_circle(sun,12,GOLD,true,-1,true)
	draw_circle(sun,9,Color("ffe498"),true,-1,true)
	for s in [-1,1]:
		for i in 8:
			var a=Vector2.from_angle(PI/2+s*(0.14+i*0.20))
			var b=a.orthogonal()*s
			var o=at+a*30
			draw_colored_polygon([o+b*5,o-a*4,o-b*7-a*2,o-b*3+a*2],GOLD)
	diamond(at+Vector2(0,30),4,GOLD)
func heading():
	var r=R.district(game.player.position)
	if game.current>=0:
		var d=R.SITES[game.current]
		r=[d[5],d[6].to_upper()]
	var w=maxf(302,136+title.get_string_size(r[0],HORIZONTAL_ALIGNMENT_LEFT,-1,32).x)
	w=maxf(w,139+roman.get_string_size(r[1],HORIZONTAL_ALIGNMENT_LEFT,-1,15).x)
	panel(Rect2(61,30,w-25,85),11)
	badge(Vector2(78,72))
	txt(r[0],143,73,32,CREAM,title)
	txt(r[1],144,99,15,GOLD,roman)
	panel(MAP,10,INK.lightened(.14) if MAP.has_point(pointer) else DEEP)
	panel(SOUND,10,INK.lightened(.14) if SOUND.has_point(pointer) else DEEP)
	if game.current==-1:
		for i in 3:
			var a=Vector2(1360+i*11,50+int(i%2)*5)
			var b=Vector2(a.x+11,50+int((i+1)%2)*5)
			draw_polyline([a,b,b+Vector2(0,23),a+Vector2(0,23),a],GOLD,2.5,true)
		txt("城图",1405,72,23,CREAM)
		txt("M",1467,71,18,GOLD,roman,true)
	else:
		txt("‹  回到街上",1417,72,23,CREAM,textfont,true)
	var q=SOUND.get_center()
	draw_circle(q+Vector2(-10,9),5.8,GOLD,true,-1,true)
	draw_circle(q+Vector2(8,6),5.8,GOLD,true,-1,true)
	draw_polyline([q+Vector2(-6,10),q+Vector2(-6,-10),q+Vector2(12,-14),q+Vector2(12,6)],GOLD,3.0,true)
	if game.muted:
		line(q+Vector2(-16,-16),q+Vector2(17,17),INK,7)
		line(q+Vector2(-16,-16),q+Vector2(17,17),CREAM,3)
func doorway(q:Vector2):
	var t=game.clock
	var p=q-Vector2(0,43+sin(t*3.5)*5)
	for n in range(4,0,-1): draw_circle(p,30+n*5,Color("ffcb3b19"),true,-1,true)
	diamond(p,35,Color("472335"))
	diamond(p,32,Color("ffb934"))
	diamond(p,28,Color("fff4a1"))
	diamond(p,24,Color("03504a"))
	draw_arc(p+Vector2(0,-3),8,PI,TAU,18,PALE,3.5,true)
	draw_polyline([p+Vector2(-8,-3),p+Vector2(-8,10),p+Vector2(8,10),p+Vector2(8,-3)],PALE,3.5,true)
	draw_circle(p+Vector2(3,3),1.8,PALE)
	for k in [-1,1]:
		var star=p+Vector2(k*39,sin(t*4+k)*12)
		var sz=4+sin(t*5+k)*3
		diamond(star,sz+1,Color("df8a20"))
		diamond(star,sz,Color("fffdd0"))
	var c=PackedVector2Array([p+Vector2(-10,35),p+Vector2(0,44),p+Vector2(10,35)])
	draw_polyline(c,Color("69352d"),8,true)
	draw_polyline(c,Color("ffe886"),4,true)
func bubble(a):
	var p=game.world_to_screen(a.position-Vector2(0,a.high+11))
	if p.x<0 or p.x>1600 or p.y<0 or p.y>955:return
	var active=game.target.get("actor")==a
	if game.current<0 and a.position.distance_to(game.player.position)>252 and not active:return
	p.y+=sin(game.clock*2+a.index)*2.0
	var r=Rect2(p-Vector2(19,12),Vector2(38,24))
	var col=GOLD if active else CREAM
	draw_colored_polygon(polygon(r.grow(2),7),Color("57333c"))
	diamond(p+Vector2(-5,10),8,Color("57333c"))
	draw_colored_polygon(polygon(r,6),col)
	diamond(p+Vector2(-5,9),6,col)
	for i in [-1,0,1]: draw_circle(p+Vector2(i*8,0),2.3,INK,true,-1,true)
func plaque(s:String,key:String):
	var w=textfont.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x+114
	var x=800-w/2
	if game.current>=0: x=1500-w if game.player.position.x<490 else 100
	action_box=Rect2(x,846,w,68)
	panel(action_box,12)
	draw_colored_polygon(polygon(Rect2(x+20,861,39,39),6),GOLD)
	txt(key,x+39,889,25,INK,roman,true)
	txt(s,x+77,889,25,CREAM)
func helper():
	action_box=Rect2()
	if not game.route.is_empty():
		if game.nav_label!="":plaque("前往"+game.nav_label+"   ·   取消","Esc")
	elif not game.target.is_empty():
		plaque(game.target.label,"E")
	elif game.help_time>0:
		panel(Rect2(370,861,860,61),10)
		var xx=399
		for item in [["WASD","移动",194],["Shift","跑步",164],["E","互动",139],["M","城图",139],["鼠标","点地行走",184]]:
			var w=82 if item[0]=="WASD" else (63 if item[0].length()>1 else 37)
			draw_colored_polygon(polygon(Rect2(xx,875,w,32),4),Color("ffe1a9"))
			txt(item[0],xx+w/2,898,20,INK,textfont if item[0]=="鼠标" else roman,true)
			txt(item[1],xx+w+12,899,21)
			xx+=item[2]
func draw_dialogue():
	var d=game.dialogue
	panel(Rect2(161,686,1278,227),17,Color("10282bfa"))
	draw_circle(Vector2(293,798),88,Color("6b3f34"),true,-1,true)
	draw_circle(Vector2(293,798),85,GOLD,true,-1,true)
	draw_circle(Vector2(293,798),81,Color("f4d39a"),true,-1,true)
	var tex=d.image
	var k=155.0/maxf(tex.get_width(),tex.get_height())
	var size=tex.get_size()*k
	draw_texture_rect(tex,Rect2(Vector2(293,798)-size/2,size),false)
	txt(d.title,412,747,33,PALE,title)
	var x=438+title.get_string_size(d.title,HORIZONTAL_ALIGNMENT_LEFT,-1,33).x
	txt(d.role,x,746,21,GOLD)
	line(Vector2(411,765),Vector2(1398,765),Color("be90529d"),1)
	var row=""
	var y=807
	for c in d.text:
		if textfont.get_string_size(row+c,HORIZONTAL_ALIGNMENT_LEFT,-1,26).x>966 and not c in "，。！？、”":
			txt(row,411,y,26)
			y+=41
			row=""
		row+=c
	txt(row,411,y,26)
	txt("E    收起   ▾",1280,890,19,GOLD)
func effects():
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
		for j in 45:
			var p=Vector2(fposmod(1007.0*j+t*21+12*sin(t+j),1600.0),fposmod(j*677.55+t*13+sin(t+j*2)*19,960.0))
			draw_circle(p,1.9+sin(j),Color(1,.99,.7,.32+sin(t*1.2+j)*.23))
		for j in 3:
			var p=Vector2(fposmod(t*99+605.0,3100)-450+j*35,170+34*j+sin(t*0.8+j)*25)
			var v=Vector2(11,5*sin(t*8+j))
			draw_polyline([p-v,p,p+Vector2(v.x,-v.y)],Color("381d284e"),2.8,true)
	if game.current<0:shimmer()
	if not game.route.is_empty():
		for i in range(0,game.route.size(),3):
			var p=game.world_to_screen(game.route[i])
			draw_circle(p,4,Color("633b36c0"))
			draw_circle(p,2.6,Color("ffedac"))
		var p=game.world_to_screen(game.route[-1])
		draw_arc(p,19+sin(t*5)*3,0,TAU,30,GOLD,4,true)
func _draw():
	if game==null:return
	pointer=get_viewport().get_mouse_position()
	if game.show_map:
		atlas()
	else:
		effects()
		if game.dialogue.is_empty():
			if game.current<0:
				for d in R.SITES:
					if d[4]>=0:
						var p=game.world_to_screen(Vector2(d[1],d[2]))
						if Rect2(-60,-60,1720,1120).has_point(p):doorway(p)
			else:
				var p=game.world_to_screen(game.EXIT)
				draw_polyline([p+Vector2(-23,-4),p+Vector2(0,10),p+Vector2(23,-4)],INK,11,true)
				draw_polyline([p+Vector2(-23,-4),p+Vector2(0,10),p+Vector2(23,-4)],GOLD,6,true)
			for a in game.active_people():bubble(a)
			helper()
		else: draw_dialogue()
		heading()
	if game.fade>0:draw_rect(Rect2(0,0,1600,960),Color(0.04,0.08,0.1,game.fade))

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
func atlas():
	draw_rect(Rect2(0,0,1600,960),Color("122b2cf3"))
	panel(Rect2(42,105,1516,752),14,Color("e8cc96"))
	txt("罗马城图",62,77,40,CREAM,title)
	txt("R O M A    ·    公元 145 年",265,74,21,GOLD,textfont)
	diamond(Vector2(751,64),11,GOLD)
	txt("可进入",772,73,22)
	draw_circle(Vector2(897,64),8,Color("65d9be"))
	txt("你在这里",916,73,22)
	txt("已到访   %d  /  %d"%[game.seen.size(),R.SITES.size()],1108,74,23,GOLD)
	txt("关闭  ×",1506,74,24,CREAM,textfont,true)
	draw_cartography()
	for i in range(800):
		var q=Vector2(60+fposmod(163.32*i,1470),125+fposmod(557.74*i,704))
		draw_circle(q,2+sin(i),Color("ac6d4518"))
	for x in R.ROADS_X:
		line(project_map(Vector2(x,50)),project_map(Vector2(x,2345)),Color("fff1c28c"),6)
	for y in R.ROADS_Y:
		line(project_map(Vector2(15,y)),project_map(Vector2(3170,y)),Color("fff1c28c"),6)
	var river=PackedVector2Array()
	for y in range(15,2350,8):river.append(project_map(Vector2(R.river(y),y)))
	draw_polyline(river,Color("749b88"),53,true)
	draw_polyline(river,Color("76b7ac"),48,true)
	for y in R.BRIDGES:
		var a=project_map(Vector2(R.river(y),y))
		line(a-Vector2(41,0),a+Vector2(41,0),BRONZE,15)
		line(a-Vector2(41,0),a+Vector2(41,0),PALE,10)
	for i in 3:txt("台伯河"[i],project_map(Vector2(R.river(840+i*79),840+i*79)).x,382+i*24,20,INK,title,true)
	var compass=Vector2(1486,190)
	for i in 8:
		var dir=Vector2.from_angle(i*PI/4)
		draw_colored_polygon([compass-dir.orthogonal()*6,compass+dir*(35 if i%2==0 else 18),compass+dir.orthogonal()*6],RED if i==6 else BRONZE)
	txt("N",1486,149,20,INK,roman,true)
	draw_circle(compass,6,INK)
	for i in R.SITES.size():
		var d=R.SITES[i]
		var p=pin(d)
		var name_short=TITLE_SHORT.get(d[0],d[5])
		var width=textfont.get_string_size(name_short,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+14
		var img=game.site_sprites[d[0]].texture
		var wh=img.get_size()
		var sz=wh*minf(89.0/wh.x,49.0/wh.y)
		var label=Rect2(p+Vector2(-width/2,3),Vector2(width,25))
		labels[i]=Rect2(label.position-Vector2(0,53),Vector2(width,79))
		var active=map_focus==i
		if active:draw_circle(p+Vector2(0,-18),44,Color("ffedb2bf"),true,-1,true)
		draw_texture_rect(img,Rect2(p-Vector2(sz.x/2,sz.y),sz),false)
		draw_colored_polygon(polygon(label,4),RED if active else (INK if d[4]>=0 else Color("fae2b6ee")))
		if d[4]>=0:
			diamond(p+Vector2(0,-41),10,RED)
			diamond(p+Vector2(0,-41),7,Color("ffdc69"))
		txt(name_short,p.x,p.y+22,18,CREAM if active or d[4]>=0 else INK,textfont,true)
		if game.seen.has(i):draw_circle(label.end-Vector2(1,1),4,Color("2da384"))
	var me=project_map(game.player.position)
	var close=R.SITES[closest_site()]
	if game.player.position.distance_to(Vector2(close[1],close[2]))<77:
		me=pin(close)+Vector2(-48,-10)
	draw_circle(me,13,INK,true,-1,true)
	draw_circle(me,10,Color("70ffe0"),true,-1,true)
	draw_circle(me,5,INK,true,-1,true)
	var s=R.SITES[map_focus]
	txt(s[5],60,902,26,PALE,title)
	txt(s[6],60,930,19,GOLD,roman)
	var words=s[7]
	var part=""
	var h=898
	for c in words:
		if part.length()>=ceil(words.length()/2.0) and h==898 and not c in "。，、！？":
			txt(part,419,h,20)
			h+=28
			part=""
		part+=c
	txt(part,419,h,20)
	txt("点击地标  ·  自动步行",1396,912,22,PALE,textfont,true)

# Small displacement of the pins in the dense Forum to protect labels.
const PINS={
	0:Vector2(1291,545),1:Vector2(513,366),2:Vector2(954,800),3:Vector2(613,474),
	4:Vector2(796,448),5:Vector2(1110,542),6:Vector2(972,544),7:Vector2(719,641),
	8:Vector2(508,640),9:Vector2(1024,254),10:Vector2(817,243),11:Vector2(1347,371),
	12:Vector2(453,183),13:Vector2(466,276),14:Vector2(191,257),15:Vector2(1411,739),
	16:Vector2(920,717),17:Vector2(1108,449),18:Vector2(418,454),19:Vector2(1034,344),
	20:Vector2(816,337),21:Vector2(596,728),22:Vector2(452,728),23:Vector2(436,548),
	24:Vector2(1076,631),25:Vector2(1195,719),26:Vector2(687,799),29:Vector2(1233,254),
	36:Vector2(642,557),37:Vector2(946,450),38:Vector2(661,383),39:Vector2(791,537),
	40:Vector2(630,235),41:Vector2(881,628)}
func pin(d):
	return PINS[d[0]]
func draw_cartography():
	# Inked silhouettes on the outskirts of the plan.
	for o in game.objects:
		var id=o[2]
		if id not in [27,28,42,43,44,30,32,31]:continue
		var p=project_map(o[0].position)
		if not Rect2(89,161,1420,638).has_point(p):continue
		if p.x<1430 and p.x>330 and p.y>215:continue
		var avoid=false
		for spot in PINS.values():
			if p.distance_to(spot)<83:avoid=true
		if avoid or p.distance_to(Vector2(1486,190))<80:continue
		var tx=o[0].texture
		var size=tx.get_size().normalized()*(52 if id in [27,28,42,43,44] else 31)
		draw_texture_rect(tx,Rect2(p-size/2,size),false,Color(.72,.62,.41,.45))
func shimmer():
	var t=game.clock
	for o in game.objects:
		if o[2] not in [34,25,57,53]:continue
		var pos=o[0].position
		var sz=o[1].size
		var p=game.world_to_screen(pos)
		if not Rect2(-200,-40,2000,1340).has_point(p):continue
		if o[2]==53:
			o[0].offset.y=-o[0].texture.get_height()/2.0+sin(t*1.6)*6.0
			continue
		if o[2]==57:
			draw_circle(p-Vector2(0,sz.y*1.4),20+sin(t*8)*3,Color("ffd14528"))
			continue
		for i in range(14):
			var a=sin(t*2.7+i*7)
			var q=p+Vector2(sin(i*4.5+t*.32)*sz.x*.68,-sz.y*(.37+.085*cos(i*3+t*3)))
			if o[2]==25:q.y+=sz.y*.17
			if a>.45:
				line(q-Vector2(a*4,0),q+Vector2(a*4,0),Color(.82,1,1,a*.95),1.9)
				line(q-Vector2(0,a*3),q+Vector2(0,a*3),Color(.82,1,1,a*.85),1.3)
