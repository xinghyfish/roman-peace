extends RefCounted
# Rome, WMO WWIS 1971–2000 normals. Only rainfall, wet days and temperatures
# are observations. Episode shape, fog and thunder are gameplay estimates.
const RAIN_DAYS=[7.,7.6,7.6,9.2,6.2,4.3,2.1,3.3,6.2,8.2,9.7,8.]
const RAIN_MM=[66.9,73.3,57.8,80.5,52.8,34.,19.2,36.8,73.3,113.3,115.4,81.]
const LOW=[3.1,3.5,5.2,7.5,11.6,15.3,18.,18.3,15.2,11.3,6.9,4.2]
const HIGH=[11.9,13.,15.2,17.7,22.8,26.9,30.3,30.6,26.5,21.4,15.9,12.6]
const LENGTH=[31,28,31,30,31,30,31,31,30,31,30,31]
const SNOW=7
const SKY=["晴朗","薄云","阴天","细雨","阵雨","雷雨","雾","雪天"]
# Depth in cm per simulated minute. A playable winter, not period observations.
const MAX_DEPTH=8.
const SNOW_RATE=.045
const COLD_SPELL=.008
const SPEEDS=[0.,1.,4.,12.,24.]
const CLOUD=[0.,.32,.79,.86,.90,1.,.55,.91]
const PRECIP=[0.,0.,0.,.35,.72,1.,0.,0.]
const WIND=[.19,.47,.4,.28,.59,.95,.09,.36]
const LAT=41.9
var year=145
var month=4
var day=21
var minutes=550.
var speed=1
var previous_speed=1
var manual=-1
var weather=0
var sunrise=0.
var sunset=0.
var daylight=1.
var dusk=0.
var sun_x=0.
var cloud=0.
var rain=0.
var snow=0.
var depth=0.
var melt=0.
var snowfall=0.
var wind=0.
var mist=0.
var temp=0.
var wetness=0.
var world_seed=0
var wet_day=false
var millimeters=0.
var rain_type=0
var start=0.
var stop=0.
var clouds=[]
var foggy=false
var anomaly=0.
var rng=RandomNumberGenerator.new()

func _init(fixed_seed=-1):
	world_seed=randi() if fixed_seed<0 else fixed_seed
	plan_day()
	refresh()
	settle()

func day_count(m,y):
	return 29 if m==2 and y%4==0 else LENGTH[m-1]
func stamp():
	return (year*13+month)*32+day
func date_text():
	return "%d 年 %d 月 %d 日"%[year,month,day]
func time_text():
	return "%02d:%02d"%[int(minutes/60.),int(minutes)%60]
func clock_text(h):
	return "%02d:%02d"%[int(h),int(h*60)%60]
func speed_text():
	return "暂停" if speed==0 else "%d×"%int(SPEEDS[speed])
func pace(i):
	speed=clampi(i,0,SPEEDS.size()-1)
	if speed>0:previous_speed=speed
func pause_time():
	pace(previous_speed if speed==0 else 0)
func change_month(delta):
	var m=month-1+delta
	year+=floori(float(m)/12.)
	month=posmod(m,12)+1
	day=mini(day,day_count(month,year))
	plan_day()
	refresh()
func change_day(delta):
	day+=delta
	while day>day_count(month,year):
		day-=day_count(month,year)
		month+=1
		if month>12:month=1;year+=1
	while day<1:
		month-=1
		if month<1:month=12;year-=1
		day+=day_count(month,year)
	plan_day()
	refresh()
func set_time(value):
	var delta=floori(value/1440.)
	minutes=fposmod(value,1440.)
	if delta!=0:change_day(delta)
	refresh()
func set_weather(index):
	manual=clampi(index,-1,SKY.size()-1)
	refresh()
func sleep_until_dawn():
	# Walk through the actual forecast in short intervals, even across midnight.
	var left=1440.-minutes+420.
	while left>.00001:
		var step=minf(left,5.)
		accumulate(step)
		set_time(minutes+step)
		left-=step
	set_time(420.)
func plan_day():
	# Stable within a playthrough, even when the player rewinds the calendar.
	rng.seed=hash([world_seed,year,month,day])
	var i=month-1
	var ordinal=day
	for j in i:ordinal+=day_count(j+1,year)
	var dec=deg_to_rad(23.44)*sin(TAU*(ordinal-80.)/365.25)
	var half=acos(clampf(-tan(deg_to_rad(LAT))*tan(dec),-1.,1.))*12./PI+.08
	sunrise=12.-half
	sunset=12.+half
	wet_day=rng.randf()<RAIN_DAYS[i]/day_count(month,year)
	var summer=clampf((HIGH[i]-13.)/17.,0.,1.)
	anomaly=rng.randf_range(-2.2,2.2)
	# Exponential storm totals average to the observed monthly mm per wet day.
	millimeters=1.+maxf(0.,RAIN_MM[i]/RAIN_DAYS[i]-1.)*(-log(maxf(.000001,rng.randf()))) if wet_day else 0.
	var thunder=clampf(.02+summer*.26+millimeters*.004,0.,.52)
	rain_type=5 if rng.randf()<thunder and millimeters>5. else (3 if millimeters<6. or rng.randf()<.29 else 4)
	var duration=clampf(millimeters/[1.,1.,1.,1.25,3.1,6.2][rain_type],1.4,11.)
	var at=rng.randf_range(11.,19.) if rain_type==5 and summer>.55 else rng.randf_range(0.,24.)
	start=clampf(at-duration*.5,0.,24.-duration)
	stop=start+duration
	# Convert some winter precipitation events, without adding wet days.
	if wet_day and month in [12,1,2] and rng.randf()<COLD_SPELL:rain_type=SNOW
	foggy=not wet_day and rng.randf()<lerpf(.18,.018,summer)
	clouds.clear()
	var cover=rng.randf()
	for j in 4:
		if j>0:cover=lerpf(cover,rng.randf(),.69)
		clouds.append(0 if cover<.34+.34*summer else (1 if cover<.70+.23*summer else 2))

func automatic(h):
	if wet_day:
		if h>=start and h<stop:return rain_type
		if h>=start-1.8 and h<stop+2.:return 2
		if h>=start-3. and h<stop+3.5:return 1
	if foggy and h>=sunrise-1.6 and h<=sunrise+2.4:return 6
	return clouds[clampi(int(h/6.),0,3)]

func refresh():
	var h=minutes/60.
	weather=manual if manual>=0 else automatic(h)
	daylight=smoothstep(sunrise-1.15,sunrise+1.25,h)*(1.-smoothstep(sunset-1.25,sunset+1.1,h))
	dusk=1.-smoothstep(.05,2.25,minf(absf(h-sunset),absf(h-sunrise)))
	sun_x=clampf((12.-h)/(.5*(sunset-sunrise)),-1.,1.)
	var i=month-1
	temp=lerpf(LOW[i],HIGH[i],.5+.5*cos((h-14.5)*TAU/24.))+anomaly-CLOUD[weather]*daylight*2.
	if weather==SNOW:temp=-.3-1.7*(1.-daylight)+minf(0.,anomaly*.35)
func accumulate(elapsed):
	melt=0.
	if elapsed<=0.:return
	if weather==SNOW:
		snowfall+=elapsed*SNOW_RATE
		depth=minf(MAX_DEPTH,depth+elapsed*SNOW_RATE)
	elif depth>0.:
		var rate=maxf(temp,0.)*(.0013+.0015*daylight)+.052*PRECIP[weather]
		var lost=minf(depth,rate*elapsed)
		depth-=lost
		melt=clampf(lost/elapsed*8.,0.,.7)
func runoff():
	return minf(rain+melt,1.)
func settle():
	cloud=CLOUD[weather]
	rain=PRECIP[weather]
	snow=1. if weather==SNOW else 0.
	wind=WIND[weather]
	mist=1. if weather==6 else 0.
	wetness=runoff()
func tick(dt,editing=false):
	var elapsed=0. if editing else dt*SPEEDS[speed]
	accumulate(elapsed)
	if elapsed>0.:set_time(minutes+elapsed)
	var k=1.-exp(-dt*(4.5 if editing else 1.45))
	cloud=lerpf(cloud,CLOUD[weather],k)
	snow=lerpf(snow,1. if weather==SNOW else 0.,k)
	rain=lerpf(rain,PRECIP[weather],k)
	wind=lerpf(wind,WIND[weather],k)
	mist=lerpf(mist,1. if weather==6 else 0.,k)
	wetness=move_toward(wetness,runoff(),dt*(.31 if runoff()>wetness else .017))
func phase():
	var h=minutes/60.
	if h<sunrise-1. or h>sunset+1.:return "夜深"
	if h<sunrise+1.:return "晨曦"
	if h<11.:return "上午"
	if h<14.:return "正午"
	if h<sunset-1.2:return "午后"
	if h<sunset+.6:return "黄昏"
	return "入夜"
