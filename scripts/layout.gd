extends RefCounted
const R=preload("res://scripts/rome.gd")
const Roads=preload("res://scripts/streets.gd")
const DISTRICT_HOUSES=[
[27,201,898,153],[44,201,726,159],[28,201,1192,154],[43,213,1565,164],
[42,216,1770,190],[28,285,2014,199],[44,264,2226,195],[27,595,2232,142],
[42,1302,303,210],[44,1650,321,196],[27,1880,302,190],[43,2080,300,176],
[28,2391,305,196],[27,2692,304,220],[42,2940,307,224],[44,3154,315,166],
[42,3050,549,212],[43,3090,832,178],[28,3036,1136,184],[27,3060,1322,153],
[44,3016,1536,190],[43,3016,1690,175],[43,2414,1656,134],
[44,2947,2262,96],[42,2560,2262,94],[27,840,2213,162],[43,1062,2125,97],
[44,1380,1910,198],[28,1343,544,185],[42,2420,868,161]]
# Street furniture sits in dedicated forecourts. 70+ are the new work props.
const FURNITURE=[
# Resting places face the forecourts and leave the road's full width open.
[56,2627,907,72],[56,2799,907,72],[56,1722,1310,76],[56,2598,2108,71],
[56,2286,1960,74],[56,2450,1960,74],[56,223,934,73],[56,825,1330,73],
[50,2355,1342,45],[50,2800,1342,45],[54,2333,1302,34],[54,2764,1328,41],
[58,2124,1344,50],[89,2388,1352,28],[90,2406,1354,21],[88,2371,1352,25],
[88,2726,1353,29],[91,2708,1356,18],
[90,2494,1695,32],[88,2509,1692,43],[89,2514,1700,23],[91,2530,1694,22],
[91,2720,1697,23],[89,2738,1684,36],[90,2755,1697,38],[88,2783,1687,24],
[33,2697,1484,116],[51,2764,1490,38],[61,2816,1484,79],[52,2129,1520,94],
[34,2216,1514,108],[55,2424,1532,53],[56,2521,1525,76],[58,2578,1530,56],
[54,2158,1537,49],[50,2277,1104,36],[50,2139,1104,36],
[34,1825,1307,98],[33,1263,1530,81],[57,1524,1141,29],[57,1661,1141,29],
[60,1935,1150,42],[34,1342,741,105],[35,873,900,63],[35,1107,900,63],
[54,800,896,45],[56,1102,1016,74],[35,1080,550,51],
[34,215,1078,99],[52,204,1126,67],[61,184,1365,94],[33,268,1365,82],
[53,531,752,104],[53,458,1172,105],[53,532,1588,95],[53,759,2158,103],
[33,1388,570,107],[61,1912,551,92],[52,2244,570,77],[51,2182,565,48],[34,2460,730,103],
[60,2373,579,49],[58,2598,576,55],[33,3030,1215,101],[51,3109,1230,50],
[34,3025,1628,92],[50,1660,1955,53],[50,1983,1955,53],[34,2128,1916,98],
[33,1062,2210,88],[61,864,2102,63],[61,1349,1711,95],
[35,1991,848,53],[35,2111,848,53],[35,2542,899,74],[35,2866,899,72],
[34,794,506,86],[81,1608,891,109],[79,2669,2113,76],
[79,686,1601,59],[79,237,1448,77],[51,2517,2118,48],
[15,3298,1985,482],[15,3726,1985,482],[76,2929,2110,68],[76,3075,2110,68]]
# Anchor points, not a grid. One tall silhouette, a companion crown and a loose
# low drift give each garden an edge without taking away the footpath.
const GARDENS=[
	# Pine shade on the Via Sacra, an olive near the animal keepers.
	[86,2282,1322,124],[84,2785,1306,33],[85,2867,1282,98],
	[85,2339,1520,105],[86,2876,1595,139],[84,2823,1615,24],
	[85,2371,1652,110],[84,2750,1675,34],[86,2405,1859,141],
	[84,2082,1548,31],[85,1998,1564,105],[30,2204,1579,107],
	# Hill gardens, a short formal line only at the palace.
	[84,1512,1711,33],[84,1568,1715,29],[85,1687,1698,96],
	[84,2003,1704,32],[87,2075,1707,70],[85,1874,1697,94],
	[30,1482,2214,133],[86,2290,2242,128],[85,2251,1924,84],
	[84,2357,2230,26],[85,2464,2242,91],[86,2720,2252,112],[32,2855,2222,80],
	[86,2982,1812,124],[85,3078,1845,103],[84,3109,1796,28],
	# West bank gardens.
	[84,177,476,32],[85,444,477,86],[30,386,697,112],[84,413,783,26],
	[85,401,823,90],[86,155,873,113],[85,159,1113,76],[84,374,1205,27],
	[86,444,1396,124],[84,392,1464,29],[85,156,1494,77],[84,384,1576,29],
	[85,401,1691,87],[86,392,1791,107],[84,154,2088,36],[85,342,2110,115],
	[87,156,2283,79],[32,284,2299,78],[85,752,2097,116],[84,819,2128,33],
	# Field of Mars, theatres, market shade.
	[85,762,360,97],[84,1081,365,34],[84,747,873,26],[86,699,1038,121],
	[85,801,1035,82],[30,1327,1106,97],[84,1356,1181,27],[85,832,1538,100],
	[84,921,1534,27],[86,1184,1967,109],[85,1435,1942,95],
	[87,1492,545,75],[84,1616,552,32],[85,1827,559,91],[84,1929,901,31],
	[86,2156,888,118],[32,2226,866,92],[85,2291,524,102],
	[86,2667,527,117],[84,2694,565,25],[85,2802,554,87],[84,2816,465,30],
	[85,2947,1350,78],[84,2982,728,27],[87,2916,877,64]]
const STREETWARE=[
	[93,2253,1345,36],[95,2792,1483,41],[93,2385,1534,42],
	[93,2542,1708,46],[95,2769,1718,34],[93,1375,1175,40],[95,281,928,38],
	[95,2320,2104,51],[93,2084,1950,40],[95,2036,566,42],[93,1089,900,40],
	[93,761,1223,37],[95,1299,974,43],[93,1176,1970,39],[95,2630,585,41]]
const LANTERNS=[
	[2300,1355],[2741,1354],[2312,1494],[2596,1468],[2698,1719],
	[1870,1323],[1497,1160],[1768,1150],[1438,1638],[2208,1636],[1593,1960],
	[2033,1969],[2305,1946],[2710,2125],[2338,2125],[3105,2144],
	[888,893],[1108,890],[773,575],[1269,582],[1868,565],[2396,579],[2586,574],
	[2537,877],[2800,887],[3072,1241],[1401,823],[1964,863],[994,1718],
	[150,519],[401,513],[405,1215],[263,1173],[773,1811],[1012,1973],[1396,2271]]
static func clear(g,p,wide,depth):
	if absf(p.x-R.river(p.y))<95+wide*.5:return false
	for t in [p,p-Vector2(wide*.5,depth),p+Vector2(wide*.5,-depth)]:
		if Roads.clearance(t)<11:return false
	var rect=Rect2(p.x-wide*.5-4,p.y-depth-4,wide+8,depth+10)
	for b in g.blocks:
		if b.grow(4).intersects(rect):return false
	for d in R.SITES:
		if absf(p.x-d[1])<wide*.5+47 and absf(p.y-d[2])<70:return false
	return true
static func plants(g,id,x,y,w,rng):
	var p=Vector2(x,y)
	if not clear(g,p,20,26 if id in [30,32] else 14):return
	for d in R.SITES:
		if absf(p.x-d[1])<w*.43+22 and p.y>d[2] and p.y-d[2]<w+46:return
	g.put(id,x,y,w)
	g.objects[-1][0].flip_h=rng.randf()<.5
	# Seeded for repeatable collision tests. Wild herbs can be walked through.
	var sign_x=1 if rng.randf()<.5 else -1
	for j in rng.randi_range(2,5):
		var q=p+Vector2(sign_x*(j*13+rng.randf_range(-19.,9.)),rng.randf_range(1.,17.))
		if Roads.clearance(q)<10 or absf(q.x-R.river(q.y))<88:continue
		var safe=true
		for b in g.blocks:
			if b.has_point(q) and q.distance_to(p)>17:safe=false;break
		if safe:g.put([88,89,90,90,91][rng.randi_range(0,4)],q.x,q.y,rng.randf_range(15.,33.) if j==0 else rng.randf_range(12.,27.))
static func build(g):
	for b in R.SITES:g.put(b[0],b[1],b[2],b[3],true)
	for v in DISTRICT_HOUSES+FURNITURE:g.put(v[0],v[1],v[2],v[3])
	var rng=RandomNumberGenerator.new()
	rng.seed=1450421
	for v in LANTERNS:
		var p=Vector2(v[0],v[1])
		for delta in [Vector2.ZERO,Vector2(-27,0),Vector2(29,-3),Vector2(0,25),Vector2(-45,15),Vector2(43,-17)]:
			var q=p+delta
			if not clear(g,q,18,15):continue
			if g.street_lights.any(func(l):return l.position.distance_to(q)<121):continue
			g.put(92,q.x,q.y,52)
			break
	for v in STREETWARE:
		if clear(g,Vector2(v[1],v[2]),v[3]*.85,18):g.put(v[0],v[1],v[2],v[3])
	for v in GARDENS:plants(g,v[0],v[1],v[2],v[3],rng)
	# Distant uneven canopies soften the horizon beyond the walkable boundary.
	for y in [103,2492]:
		for i in 46:
			var x=i*90-334+rng.randi_range(-36,36)
			if absf(x-R.river(y))>117:
				var kind=[30,84,85,86][rng.randi_range(0,3)]
				g.put(kind,x,y+rng.randi_range(-34,32),rng.randf_range(24,36) if kind==84 else rng.randf_range(84,164))
	for edge in [46,3310]:
		var y=132
		while y<2490:
			if edge==46 or y<1770 or y>2110:
				var kind=[30,84,85,85,86,87][rng.randi_range(0,5)]
				var span=rng.randf_range(26,39) if kind==84 else rng.randf_range(76,146)
				g.put(kind,edge+rng.randi_range(-23,20),y,span)
				g.objects[-1][0].flip_h=rng.randf()<.5
			y+=rng.randi_range(55,184)
	# Small patches of river herbs grow alongside the stone banks, clear of the quays.
	for side in [-1,1]:
		for n in 25:
			var y=rng.randf_range(203.,2310.)
			var p=Vector2(R.river(y)+side*96.,y)
			if Roads.clearance(p)<34. or absf(y-1670)<71.:continue
			for j in rng.randi_range(2,5):
				var q=p+Vector2(side*rng.randf_range(-3,9),rng.randf_range(-17,17))
				if not g.blocks.any(func(b):return b.grow(7).has_point(q)):
					g.put(rng.randi_range(88,91),q.x,q.y,rng.randf_range(13.,31.))
