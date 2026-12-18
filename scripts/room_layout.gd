extends RefCounted
# Furniture dimensions are world units. Adult height 52–57, stools 21, counters 39.
const ZONES=[
	["供奉廊","圆厅","日影廊"],["档案席","议事厅","旁听席"],["内庭","接见厅","花园廊"],
	["凉水池","沐浴大厅","温水池"],["饲养场","观兽通道","引座廊"],["面包铺","市集大厅","香料铺"],
	["卷宗室","审判大厅","辩论廊"],["炉灶间","葡萄藤餐厅","旅人歇脚处"],["账房","双燕中庭","卧房"]]
const ROUTES=[
	[[749,452],[964,352],[590,615]],[[773,365],[572,494],[848,607]],[[720,310],[840,407],[623,386]],
	[[856,360],[714,229],[368,491]],[[753,467],[729,310],[938,623]],[[737,368],[574,593],[886,579]],
	[[792,395],[643,625],[488,451]],[[749,347],[437,529],[850,589]]]
static func bench(r,x,y,k=1):
	var dims={0:[77,26],1:[80,28],4:[24,22],8:[94,46],30:[92,44]}
	var s=dims[k]
	return r.put(k,x,y,s[0],s[1],14,"sit","坐下")
static func lamp(r,x,y):r.put(14,x,y,31,51,13,"fire","火盆")
static func plant(r,x,y,k=12):r.put(k,x,y,41,51 if k==12 else 65,13)
static func book(r,x,y,name,words):r.put(19,x,y,76,46,23,"read",name,words)
static func table(r,x,y,k=2):r.put(k,x,y,79 if k==2 else 56,43,24,"meal","餐桌")
static func spring(r,x,y):r.put(22,x,y,73,67,22,"water","海豚饮泉")
static func seat_guest(r,x,y,k=30):
	r.guest_seats.append(Vector2(x,y))
	r.put(k,x,y,88,43 if k==30 else 26,15)
static func desk(r,x,y,title,text):
	book(r,x,y,title,text)
	bench(r,x,y+60,30)
static func configure(r):
	if r.id<ROUTES.size():r.keeper_route=ROUTES[r.id]
	r.zones=ZONES[r.id]
	for s in [-1,1]:
		var x=720+s*359
		if r.id!=4:
			for y in [312,522,756]:
				r.put(13 if r.id in [5,7] else 16,x,y,40 if r.id in [5,7] else 46,99 if r.id in [5,7] else 139,21)
		for y in [244,440,659,831]:
			r.put(13 if r.id in [5,7] else 16,720+s*666,y,43,106 if r.id in [5,7] else 137,21)
		# Keep the doorway visible, without repeating an entire furniture set
		# at the foot of every hall. Each room supplies its own seating groups.
		lamp(r,720+s*92,785)
		if r.id in [0,1,2,3,6]:
			lamp(r,720+s*221,264)
		if r.id in [0,2]:
			r.put(17,720+s*531,273,63,119,23)
		if r.id in [1,6]:
			r.put(18,720+s*285,703,41,80,13)
		if r.id in [0,2,6]:
			plant(r,720+s*605,720,23)
	match r.id:
		8:domus(r)
		0:
			r.put(17,475,441,61,116,23,"read","白石衣褶","雕像的衣角垂在脚边。走近一点，石头上还能看见一排细密的凿痕。")
			r.put(27,962,454,64,71,23,"sun","石晷")
			desk(r,181,409,"奉献簿","有人留下了一篮葡萄，在名字后面又补上了全家人的名字。")
			desk(r,1247,408,"圆与直径","一根紧绷的细绳，一端绕着木钉，就能在地上画出圆来。")
			lamp(r,117,408)
			lamp(r,1314,407)
			seat_guest(r,973,593)
			bench(r,469,593)
		1:
			for x in [471,969]:
				for y in [380,456,532]:
					if x==471 and y==456:seat_guest(r,x,y)
					else:bench(r,x,y,30)
			for x in [146,222,1211,1287]:r.put(20,x,379,67,91,24)
			desk(r,184,478,"会议记录","一位议员要求修缮台伯河畔的石阶。下一项是核对粮船的到港日期。")
			desk(r,1249,478,"旁听名册","今天的末席留给了来自奥斯蒂亚的使者，他的靴子上还带着港口的泥。")
			r.put(19,720,278,98,50,26,"read","发言蜡板","最后一句已被抹平。蜡还软着，大概有人临上台时改了主意。")
		2:
			for x in [470,970]:
				bench(r,x,512,8)
				lamp(r,x-66 if x<720 else x+66,503)
			book(r,218,428,"行省来信","总督呈报了一座新修的小桥。桥名仍留白，旁边夹着当地孩子画的小鱼。")
			r.put(20,123,419,69,97)
			seat_guest(r,218,492)
			spring(r,1249,466)
			bench(r,1246,577,8)
			for x in [1166,1325]:plant(r,x,571,23)
			r.put(27,723,242,54,58,21,"read","帝国日程","接见请愿者，听取工程汇报，与家人用午餐。晚些时候，给旧友回一封信。")
		3:
			for x in [101,1159]:
				r.blocks.append(Rect2(x-15,327,210,273))
				r.put(26,x+41,686,75,45,23,"towel","干净浴巾")
				bench(r,x+136,688)
			for x in [468,960]:
				r.put(26,x,405,74,44,22,"towel","浴巾架")
				r.put(25,x-72 if x<720 else x+72,412,45,33,17,"scent","香油木匣")
			r.put(22,720,311,70,63,25,"water","浴场引水口")
			seat_guest(r,960,466)
			bench(r,468,466)
		4:
			for x in [352,784]:
				r.blocks.append(Rect2(x-9,331,322,226))
				for j in 4:
					r.put(28,x+38+j*76,353,79,41,0)
					r.put(28,x+38+j*76,553,79,40,0)
				for side in [x,x+304]:
					for j in 6:r.put(28,side,374+j*32,17,44,0)
				r.put(29,x+42,393,49,32,0)
				r.put(15,x+257,392,43,25,0)
				for xx in [x-16,x+320]:r.put(18,xx,323,42,80,16)
				bench(r,x+148,704,0)
			for x in [126,236]:
				r.put(29,x,274,72,45,25)
				r.put(11,x,346,57,49,23)
			r.put(29,153,439,86,49,24,"read","饲养人留下的草料","草料扎得很紧。草茎中藏着几根长长的马毛，角落里留下了一枚猫爪印。")
			book(r,1236,387,"入场名册","铜牌上的数字指向不同的拱门。引座员把同一排的号码刻在一根木条上。")
			seat_guest(r,1236,447)
			bench(r,1236,519,30)
			spring(r,220,685)
			for x in [291,1141]:lamp(r,x,602)
		5:
			# Each stall faces the aisle. Merchandise sits alongside its own
			# awning, so the goods no longer disappear behind another counter.
			for x in [179,482,958,1253]:
				r.put(24,x,355,129,111,33,"market","沿街铺面")
				var west=x<720
				var local_stall=x<300 or x>1140
				var left=x-38
				var right=x+38
				if local_stall:
					r.put(10 if west else 25,left,409,52,36,20,"bread" if west else "scent","圆面包" if west else "香料匣")
					r.put(11,right,402,43,38,18)
				else:
					r.put(9,left,409,47,34,22,"fruit","鲜果筐")
					r.put(41,right,411,46,38,20,"fruit","葡萄篮")
			r.put(7,151,600,88,81,33,"bake","烤炉")
			r.put(21,1217,601,61,63,22,"weigh","铜秤")
			r.put(21,720,310,53,52,22,"weigh","公平秤")
			seat_guest(r,1235,684)
			bench(r,196,685,0)
		6:
			for x in [158,235,1208,1285]:r.put(20,x,361,70,104,23)
			for x in [473,967]:
				desk(r,x,413,"证人的口供","卖面包的说钟响之前就已开门，磨坊主却说那时河面还浓雾弥漫。")
			desk(r,197,468,"卷宗","合伙人的两份账本摊在一起。一个用红墨水标日期，一个只记集市逢几。")
			r.put(21,1246,470,61,59,22,"weigh","商人的铜秤")
			r.put(21,722,303,63,65,22,"weigh","庭前铜秤")
			seat_guest(r,1246,537)
		7:
			# North service counter, one shared table and two smaller parties.
			# The fish mosaic and the east–west aisle are kept free.
			for x in [130,226,1188,1284]:r.put(5,x,246,88,88,19)
			for x in [659,781]:r.put(6,x,303,122,40,21,"meal","热食柜台")
			for x in [543,897]:r.put(47,x,282,25,55,11)
			for x in [455,534]:
				table(r,x,427)
				bench(r,x,473,0)
			seat_guest(r,488,596,0)
			r.put(46,488,639,76,44,24,"meal","旅人餐桌")
			bench(r,488,686,0)
			table(r,960,427)
			bench(r,960,473,0)
			bench(r,899,417,4)
			bench(r,1021,417,4)
			# Pantry west of the kitchen door. Keep a lane between oven and mill.
			r.put(7,158,393,100,99,33,"bake","面包炉")
			r.put(10,239,382,47,33,20,"bread","面包篮")
			r.put(11,121,446,45,38,19)
			r.put(9,177,448,47,33,21,"fruit","无花果筐")
			r.put(5,143,703,98,88,18)
			# In the quiet east bay the traveller sits at the head of the table.
			seat_guest(r,1243,350,0)
			table(r,1243,395)
			bench(r,1243,442,0)
			bench(r,1180,383,4)
			bench(r,1306,383,4)
			bench(r,1240,650,8)
			table(r,1240,704,3)
			plant(r,1157,651)
			plant(r,1321,651)
			r.put(15,886,596,32,21,13,"bowl","猫的水碗")
			for x in [298,1143]:lamp(r,x,551)
	accents(r)
	r.build_grid()

static func accents(r):
	match r.id:
		0:
			for x in [450,990]:
				r.put(32,x,311,85,56,17)
				r.put(47,x,690,29,62,13)
			r.put(39,196,666,53,83,24,"read","哲人的半身像","鼻梁有一道细小的裂纹。雕像旁放着一枝刚剪下的月桂。")
			r.put(33,1247,664,74,79,23)
			r.put(35,517,687,63,39,18,"flowers","花瓮")
			r.put(35,923,687,63,39,18,"flowers","花瓮")
		1:
			for x in [437,1003]:
				r.put(39,x,309,51,73,20)
				r.put(47,x,599,34,68,15)
			r.put(37,720,649,91,52,23,"read","待决提案","粮商希望在台伯河边另设卸货台。有人在旁边加了一行小字，提醒不要动那棵老树。")
			r.put(38,124,238,84,84,25)
			r.put(38,1315,238,84,84,25)
		2:
			for s in [1,-1]:
				var x=720+s*272
				r.put(36,x,351,120,102,0)
				r.put(35,x,365,60,37,16,"flowers","御苑花瓮")
				r.put(34,720+s*155,661,77,87,24)
				r.put(32,720+s*267,786,69,42,21)
			r.put(37,209,666,83,55,21,"read","使者的地图","山川的轮廓由细小的红点连成。你顺着它找到一条通往海边的路。")
			r.put(33,1285,353,79,81,24)
		3:
			for x in [475,965]:
				r.put(34,x,316,73,82,24)
				r.put(45,x,649,49,43,17,"towel","浴巾篮")
			for x in [191,1249]:r.put(44,x,278,92,81,25,"water","狮首泉")

		4:
			for x in [380,1060]:
				r.put(18,x,692,43,77,16)
				r.put(29,x,503,36,23,0)
			r.put(42,240,434,63,52,20)
			r.put(44,1268,259,78,73,23,"water","狮首泉")
			r.put(35,1153,765,70,44,20)
			for x in [294,1146]:r.put(47,x,323,30,67,13)
		5:
			for x in [475,965]:
				r.put(40,x,662,110,95,34,"pots","陶器铺")
				r.put(42,x+91 if x<720 else x-91,677,47,41,19)
			r.put(43,243,608,56,58,26,"mill","手磨")
			r.put(42,120,701,44,39,19)
			r.put(41,1301,602,44,39,15,"fruit","葡萄篮")
		6:
			for x in [497,944]:
				r.put(39,x,307,57,77,22)
				r.put(37,x,607,80,47,24,"read","辩护状","两个人对同一袋麦子的重量各执一词。审判官要求当庭重称一次。")
			for x in [218,1218]:r.put(38,x,704,92,94,25)
			r.put(47,272,476,30,65,15)
			r.put(47,1179,471,30,65,15)
		7:
			for x in [476,964]:
				r.put(32,x,322,79,49,21)
			r.put(43,215,559,64,56,23,"mill","石磨")
			r.put(42,147,559,54,43,22)
			r.put(11,225,699,46,46,19)
			for x in [567,873]:r.put(41,x,312,39,31,13,"fruit","葡萄篮")
			r.put(11,1022,638,46,46,19)
			r.put(35,955,644,60,36,16,"flowers","花瓮")

static func domus(r):
	# The atrium shares the front door axis. Work and private rooms flank it.
	r.put(60,720,379,151,89,73,"basin","中庭集雨池")
	r.put(52,466,333,54,91,19,"read","家神龛","两尊小铜像看守着家里的炉火。陶盘里搁着几颗麦粒，还有昨晚留下的一小杯酒。")
	r.put(62,967,325,46,83,20,"read","家族肖像","雕像鼻尖有个小缺口。小时候，你和表兄在这里抛球，母亲让你们一起守了三天的门。")
	for x in [577,863]:
		r.put(61,x,293,52,61,18,"flowers","月桂")
		r.put(59,x,421,29,66,11,"fire","青铜灯")
	r.put(56,480,573,103,57,20,"sit","青皮卧榻")
	r.put(57,480,624,54,53,20,"meal","家常晚饭")
	r.put(56,963,571,103,57,20,"sit","青皮卧榻")
	r.put(57,963,622,53,51,18,"fruit","无花果盘")
	for x in [447,993]:r.put(61,x,713,55,67,17)
	for x in [148,244]:
		r.put(51,x,285,87,94,22,"archive","卷宗格")
	r.put(50,204,424,104,64,33,"ledger","核对征收蜡板")
	r.put(59,129,425,28,63,11,"fire","账房灯")
	r.put(58,154,598,88,58,28,"count","算筹与钱币")
	r.put(63,248,595,73,66,25,"weigh","校银铜秤")
	r.put(49,202,675,68,46,22,"seal","封存钱箱")
	bench(r,204,480,4)
	r.put(53,1297,278,87,98,27,"read","衣橱","羊毛托加折了两层，旁边挂着一件旧束腰衣。去码头清点货物，穿旧衣反倒自在。")
	r.put(55,1182,299,54,41,18,"towel","亚麻布篮")
	r.put(48,1245,475,132,78,49,"sleep","休息至次晨")
	r.put(59,1134,470,28,62,10,"fire","床头灯")
	r.put(54,1302,338,59,62,21,"water","盥洗壶")
	r.put(50,1204,643,85,53,21,"read","家书","妹妹来信说，河对岸的橄榄快熟了。她托船夫捎来一小罐新油，叫你留一半给邻居。")
	bench(r,1204,693,0)
	r.put(61,1300,653,54,61,16)
