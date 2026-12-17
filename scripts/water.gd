extends RefCounted
# A compressed gravity network. Flow units are gameplay units, not Roman measurements.
const TANK=Vector2(2566,1985)
const OUTLET=Vector2(758,1670)
const FIELD=Vector2(3002,2110)
const MARKET=Vector2(2421,2118)
const PROFILES=["均衡分水","街泉优先","浴场优先","菜圃优先"]
const SPLITS=[Vector3(.46,.31,.23),Vector3(.72,.17,.11),Vector3(.23,.65,.12),Vector3(.23,.17,.60)]
const BRANCH=["街泉","浴场","菜圃"]
# Each branch starts at the settling tank. Small lateral pipes are built to every public basin.
const MAIN=[TANK,Vector2(2368,1926),Vector2(2230,1762),Vector2(2216,1514),Vector2(1830,1514),Vector2(1825,1307),Vector2(1342,1248),Vector2(1342,741),Vector2(794,741),Vector2(794,506)]
const BATH=[TANK,Vector2(2870,1762),Vector2(2870,1396),Vector2(2894,968),Vector2(2713,864)]
const IRRIGATION=[TANK,Vector2(2600,1992),Vector2(2898,1992),Vector2(2898,2052),Vector2(3002,2052),FIELD]
const DRAIN=[Vector2(2713,864),Vector2(2460,968),Vector2(2254,968),Vector2(1840,1134),Vector2(1700,1248),Vector2(1650,1520),Vector2(1452,1615),Vector2(1158,1762),Vector2(950,1762),OUTLET,Vector2(649,1706)]
const SUPPLY=[Vector2(3490,1985),TANK]
var pipes=[]
var mode=0
var rain=0.
var storage=8.0
var delivered=Vector3(.46,.31,.23)
var rate=Vector3.ONE
var incoming=1.0
var outfall=0.73
var demand=Vector3.ZERO
var total_flow=Vector3.ZERO
var sprayed=0.0
var drains=[]
var elapsed=0.0
var intakes=0
var deposits=0

func connect_city(objects):
	pipes=[[SUPPLY,3],[MAIN,0],[BATH,1],[IRRIGATION,2],[DRAIN,4]]
	for o in objects:
		if o[2] not in [34,79,25]:continue
		var p=o[0].position
		var branch=2 if p==Vector2(2669,2113) else 0
		var supply_line=IRRIGATION if branch==2 else MAIN
		var join=nearest_junction(supply_line,p)
		if join!=p:pipes.append([[join,Vector2(p.x,join.y),p],branch])
		var grate=p+Vector2(o[1].size.x*.38,12)
		var sink=nearest_junction(DRAIN,grate)
		if p.x<460:
			sink=Vector2(460,1300)
		pipes.append([[p,grate,Vector2(grate.x,sink.y),sink],4])
		drains.append([p,grate,branch])
	intakes=drains.size()

func nearest_junction(points:Array,p:Vector2):
	var q=points[0]
	for i in range(1,points.size()):
		var pt=Geometry2D.get_closest_point_to_segment(p,points[i-1],points[i])
		if p.distance_squared_to(pt)<p.distance_squared_to(q):q=pt
	return q

func change():
	mode=(mode+1)%PROFILES.size()

func draw_water(branch:int,amount:float):
	demand[branch]=minf(demand[branch]+amount,1.5)
	deposits+=1
	return clampf(rate[branch],0.22,1.65)

func tick(dt:float):
	elapsed+=dt
	# A shallow reserve smooths changes. Demand drains it, inlet refills it.
	incoming=1.0+.045*sin(elapsed*.23)+.18*clampf((8-storage)*.7,0,1)
	var use=demand*(1.0-exp(-dt*.6))
	demand-=use
	var head=clampf(storage/8.0,.35,1.10)
	var discharge=head
	storage=clampf(storage+dt*(incoming-discharge)-use.x-use.y-use.z,0,10)
	var target=SPLITS[mode]*discharge
	delivered=delivered.lerp(target,1.0-exp(-dt*.84))
	rate=delivered/SPLITS[0]
	total_flow+=delivered*dt
	# Street overflow and spent bath water drain away. Most irrigation soaks into soil.
	var waste=delivered.dot(Vector3(.90,.85,.09))+.64*rain
	outfall=lerpf(outfall,waste,1.0-exp(-dt*.28))
	sprayed+=outfall*dt
func summary():
	return "%s　·　街泉 %d%%　浴场 %d%%　菜圃 %d%%" % [PROFILES[mode],roundi(100*SPLITS[mode].x),roundi(100*SPLITS[mode].y),roundi(100*SPLITS[mode].z)]
