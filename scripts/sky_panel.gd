extends RefCounted
const PANEL=Rect2(985,46,570,863)
const CHIP=Rect2(18,88,310,48)
const SLIDER=Rect2(1031,323,480,37)
const GOLD=Color("efc378")
const IVORY=Color("fff6df")
const DIM=Color("bac8c8")
const MUTED=Color("9bacb7")
const BLUE=Color("87dbd2")
const INK=Color("111d26")
var g
var hud
var s
var open=false
var dragging=false
var buttons=[]
func setup(game):
	g=game
	s=g.sky
	hud=g.hud
func toggle():
	if not g.dialogue.is_empty() or g.show_map or g.transition:return
	open=not open
	dragging=false
	if open:
		g.stop_path()
		g.help_time=0.
		g.notice_time=0.
		g.room_intro=0.
	g.sound("map",-12)
func change(k):
	if g.show_map or not g.dialogue.is_empty():return false
	match k:
		KEY_T:toggle()
		KEY_ESCAPE:
			if not open:return false
			toggle()
		KEY_P:s.pause_time()
		KEY_MINUS,KEY_KP_SUBTRACT:s.pace(s.speed-1)
		KEY_EQUAL,KEY_PLUS,KEY_KP_ADD:s.pace(s.speed+1)
		KEY_BRACKETLEFT:s.set_time(s.minutes-60.)
		KEY_BRACKETRIGHT:s.set_time(s.minutes+60.)
		KEY_Y:s.set_weather((s.manual+2)%(s.SKY.size()+1)-1)
		KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_ENTER,KEY_SPACE:
			if not open:return false
			if k==KEY_LEFT:s.set_time(s.minutes-15.)
			elif k==KEY_RIGHT:s.set_time(s.minutes+15.)
			elif k==KEY_UP:s.change_day(1)
			elif k==KEY_DOWN:s.change_day(-1)
			elif k==KEY_SPACE:s.pause_time()
			else:toggle()
		_:return open
	return true
func slide(p):
	s.set_time(clampf(round((p.x-1031.)/480.*288.)*5.,0.,1439.))
func click(p):
	if not open:
		if CHIP.has_point(p) and not g.show_map and (not g.water_view or g.current>=0):
			toggle()
			return true
		return false
	if not PANEL.has_point(p) or p.distance_to(Vector2(1505,94))<32:
		toggle()
	elif SLIDER.grow(5).has_point(p):
		dragging=true
		slide(p)
	else:
		for b in buttons:
			if not b[0].has_point(p):continue
			match b[1]:
				"month":s.change_month(b[2])
				"day":s.change_day(b[2])
				"time":s.set_time(s.minutes+b[2])
				"speed":s.pace(b[2])
				"weather":s.set_weather(b[2])
				"done":toggle()
			break
	return true
func rule(x,y,w):
	hud.line(Vector2(x,y),Vector2(x+w,y),Color("d3b88155"),1.2)
func label(t,x,y,size=20,c=IVORY,center=false):
	hud.txt(t,x,y,size,c,null,center)
func moon(p,r,col):
	var points=PackedVector2Array()
	for i in 24:
		var a=lerpf(-1.12,2.68,float(i)/23.)
		points.append(p+Vector2.from_angle(a)*r)
	hud.draw_polyline(points,col,2.4,true)
	var c=p+Vector2(-.48,-.5)*r
	hud.draw_arc(c,r*.84,-.495,1.96,24,col,2.4,true)
func icon(k,p,r,c):
	if k<0:
		hud.draw_arc(p,r*.82,-2.45,2.35,26,c,2.,true)
		hud.draw_polyline([p+Vector2(-.44,-.03)*r,p+Vector2(-.66,-.55)*r,p+Vector2(-.12,-.58)*r],c,2.,true)
		hud.diamond(p,r*.25,c)
		return
	if k==s.SNOW:
		for j in 6:
			var dir=Vector2.from_angle(j*PI/3.-PI*.5)
			hud.line(p,p+dir*r,c,1.9)
			for sign in [-1,1]:hud.line(p+dir*r*.55,p+dir.rotated(sign*.36)*r*.85,c,1.55)
		return
	if k<=1:
		var z=p if k==0 else p+Vector2(-.28,-.29)*r
		var d=r*.50 if k==0 else r*.37
		if s.daylight<.34:
			moon(z,d*1.45,c)
			hud.diamond(z+Vector2(-.56,-.43)*r,2,c)
		else:
			hud.draw_arc(z,d,0,TAU,28,c,2.,true)
			for j in 8:
				var a=Vector2.from_angle(j*PI/4.)
				hud.line(z+a*d*1.29,z+a*d*1.77,c,1.9)
	if k==6:
		for j in 4:
			var q=p+Vector2(-.72+.23*(j%2),-.48+j*.32)*r
			hud.line(q,q+Vector2(r*1.28,0),c,2.1)
	elif k>0:
		var center=p+Vector2(0,.30 if k==1 else (-.19 if k>=3 else .05))*r
		var u=r*.86
		var pts=PackedVector2Array()
		for part in [[-.53,.03,.36,1.57,4.46],[0.,-.19,.52,3.47,6.01],[.55,.04,.35,4.37,7.85]]:
			for j in 14:pts.append(center+(Vector2(part[0],part[1])+Vector2.from_angle(lerpf(part[3],part[4],j/13.))*part[2])*u)
		pts.append(pts[0])
		hud.draw_colored_polygon(pts,INK)
		hud.draw_polyline(pts,c,2.,true)
		if k==5:
			hud.draw_polyline([p+Vector2(.07,.04)*r,p+Vector2(-.22,.52)*r,p+Vector2(.16,.5)*r,p+Vector2(-.11,.96)*r],GOLD,2.4,true)
		elif k>=3:
			for j in range(-1,2):
				var q=p+Vector2(j*.4,.37)*r
				hud.line(q,q+Vector2(-.15,.26 if k==3 else .46)*r,c,1.85)
func chip():
	if g.water_view and g.current<0:return
	var x=51.
	var y=112.
	var area=Rect2(18,89,525 if s.depth>0 or s.weather==s.SNOW else 385,45)
	hud.draw_polygon([area.position,Vector2(area.end.x,89),area.end,Vector2(18,134)],[Color("0a1523d4"),Color("0a152300"),Color("0a152300"),Color("0a1523c4")])
	hud.key("T",x,y,CHIP.has_point(hud.pointer))
	hud.shadow(s.time_text(),80,y+8,25,IVORY,hud.roman)
	icon(s.weather,Vector2(171,y),14,GOLD)
	hud.shadow(s.SKY[s.weather],197,y+7,20,IVORY)
	hud.shadow(s.speed_text(),252,y+7,19,BLUE if s.speed!=1 else GOLD)
	if s.manual>=0:hud.diamond(Vector2(306,y),4,BLUE)
	if s.depth>0 or s.weather==s.SNOW:
		hud.shadow("积雪 %.1f 厘米"%s.depth,322,y+7,19,Color("c8f2ff"))
func button(r,t,mode,value,selected=false):
	buttons.append([r,mode,value])
	var focus=r.has_point(hud.pointer)
	var fg=INK if selected else (GOLD if focus else IVORY)
	hud.draw_rect(r,GOLD if selected else (Color("39454a") if focus else Color("263540")))
	hud.draw_rect(r,Color("ffdc96") if selected or focus else Color("7181887f"),false,1.2)
	var x=r.get_center().x
	var y=r.get_center().y
	if mode=="weather":
		icon(value,Vector2(x-37,y),15,fg if selected else (GOLD if value<3 else BLUE))
		label(t,x+16,y+7,20,fg,true)
	else:label(t,x,y+7,20,fg,true)
func draw():
	buttons.clear()
	var l=1031.
	var mid=1271.
	var a=PANEL.position
	var b=PANEL.end
	hud.draw_rect(PANEL.grow(5),Color("0913219f"))
	hud.draw_rect(PANEL,Color("101d27fa"))
	hud.draw_rect(PANEL,GOLD,false,1.7)
	hud.draw_rect(PANEL.grow(-9),Color("b8976555"),false,1.)
	for q in [a,b,Vector2(a.x,b.y),Vector2(b.x,a.y)]:hud.diamond(q,5,GOLD)
	hud.txt("时辰与天气",l,111,33,IVORY,hud.title)
	hud.txt("T E M P U S",1231,108,17,GOLD,hud.roman)
	hud.key("Esc",1505,94,hud.pointer.distance_to(Vector2(1505,94))<32)
	rule(l,137,480)
	label("公元 "+s.date_text(),mid,180,23,IVORY,true)
	for j in 4:button(Rect2(l+j*123,204,111,39),["上个月","前一天","后一天","下个月"][j],"month" if j in [0,3] else "day",-1 if j<2 else 1)
	hud.txt(s.time_text(),l,305,49,GOLD,hud.roman)
	label(s.phase(),1163,299,22)
	button(Rect2(1284,265,109,47),"− 15 分","time",-15)
	button(Rect2(1403,265,108,47),"+ 15 分","time",15)
	hud.line(Vector2(l,341),Vector2(l+480,341),Color("405570"),5)
	hud.line(Vector2(l+20*s.sunrise,341),Vector2(l+20*s.sunset,341),GOLD,5)
	for j in 25:
		var x=l+j*20
		hud.line(Vector2(x,333 if j%6==0 else 337),Vector2(x,348),Color("fff1ceaa"),1.)
	var q=Vector2(l+s.minutes/3.,341)
	hud.diamond(q,13,INK)
	hud.diamond(q,10,IVORY)
	hud.diamond(q,5,Color("c18736"))
	label("日出 "+s.clock_text(s.sunrise),l,374,18,DIM)
	label("日落 "+s.clock_text(s.sunset),l+366,374,18,DIM)
	label("流速",l,423,21)
	for j in s.SPEEDS.size():button(Rect2(l+65+j*85,394,76,43),["暂停","1×","4×","12×","24×"][j],"speed",j,s.speed==j)
	rule(l,463,480)
	label("天空",l,505,24)
	label(("随季节变化" if s.manual<0 else "手动保持")+"   ·   "+s.SKY[s.weather]+"   %d °C"%roundi(s.temp),1290,504,19,BLUE)
	for j in s.SKY.size()+1:
		button(Rect2(l+163*(j%3),522+58*(j/3),153,49),"自动" if j==0 else s.SKY[j-1],"weather",j-1,s.manual==j-1)
	var caption="本月平均约 %.1f 个雨日"%s.RAIN_DAYS[s.month-1]
	if s.depth>0. or s.weather==s.SNOW:
		caption="积雪 %.1f 厘米    ·    "%s.depth+("正在降雪" if s.weather==s.SNOW else "回暖后逐渐融化")
	else:caption+="   ·   "+("家中集雨池" if g.room_id()==8 else "罗马")
	label(caption,l,725,19,DIM)
	var report="晴雨会随日历变化，同一天的天气可以回看。"
	if s.weather==s.SNOW:
		if s.speed==0:report="计时已暂停。选一个流速，关掉面板看积雪。"
		elif s.depth>=s.MAX_DEPTH:report="积雪已到最厚，落雪还会继续填平脚印。"
		else:report="关掉面板，让时间流动，雪会慢慢积起来。"
	elif s.manual>=0:report="已固定天气，选择「自动」恢复当天的天气。"
	elif s.wet_day:report="今日预计 "+s.clock_text(s.start)+" 至 "+s.clock_text(s.stop)+" 有"+s.SKY[s.rain_type]+"。"
	elif s.foggy:report="清早会有薄雾，日出后渐渐散去。"
	label(report,l,761,19,IVORY)
	rule(l,786,480)
	label("拖动时间线调时   ·   P 暂停计时",l,837,18,DIM)
	button(Rect2(1372,805,139,51),"完成","done",0,true)
	label("面板打开时暂停计时，调整立即生效。",l,881,17,MUTED)
