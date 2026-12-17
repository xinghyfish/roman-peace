extends RefCounted
const FRONT=preload("res://scripts/frontage.gdshader")
# Measured on the source sprites. Top and foot are INSIDE the narrowest
# street-level opening, excluding trim, arch crowns, thresholds and stairs.
# Fields: top, foot, broad entrance width, arc displacement at the sides,
# horizontal centre. The rear court of the Vestals has its own second doorway.
const ARCHES={
	0:[808,1004,154,0,742],1:[229,288,39,0,195],2:[622,773,127,0,940],
	3:[224,298,42,0,219],4:[217,314,70,0,190],5:[182,322,92,0,0],
	6:[216,281,36,0,161],7:[213,276,53,0,278],8:[260,302,31,-47,252],
	9:[259,288,26,29,256],11:[253,306,32,0,261],12:[265,317,40,0,241],
	13:[141,217,53,0,221],14:[243,323,43,0,239],16:[264,288,58,0,266],
	17:[232,273,48,0,248],18:[263,306,26,0,245],19:[222,292,32,0,213],
	20:[207,251,23,0,252],21:[204,278,29,0,162],22:[177,253,34,0,132],
	23:[162,271,95,0,281],24:[242,303,33,0,251],27:[260,311,57,0,252],
	28:[194,286,62,0,249],29:[233,292,60,0,252],36:[163,219,37,0,233],
	37:[183,257,38,0,206],38:[202,282,34,0,0],41:[186,250,30,0,247],
	42:[278,312,36,0,143],43:[218,297,56,0,170],44:[217,293,51,0,247],
	45:[193,293,60,0,155]
}
const APERTURE=70.
const WIDE={0:1.12,2:1.,8:1.04,6:1.17,19:1.04,21:1.12,22:1.14,29:1.05,36:1.12}
static func source(id,w):
	# Use a one-front residence instead of a whole multi-shop block on narrow plots.
	if id in [27,42] and w<179:return 28 if id==27 else 44
	if id in [43,44] and w<115:return 45
	return id
static func fit(s,kind,w,records):
	if kind==15:
		for i in 3:records.append([s,kind,s.scale.y*144.,i])
		return
	if not ARCHES.has(kind):return
	var spec=ARCHES[kind]
	var tw=float(s.texture.get_width())
	var th=float(s.texture.get_height())
	var sx=maxf(142. if kind in [27,28,42,43,44,45] else 0.,w*WIDE.get(kind,1.))/tw
	var top=float(spec[0])
	var foot=float(spec[1])
	var need=APERTURE+(6 if kind in [0,2,5,7,8,9,11,16,18,20] else 0)
	var extra=maxf(0.,need/sx-(foot-top))
	var back=maxf(0.,APERTURE/sx-29.) if kind==24 else 0.
	var h=(th+extra+back)*sx
	s.scale=Vector2(sx,h/th)
	var shader=ShaderMaterial.new()
	shader.shader=FRONT
	shader.set_shader_parameter("strip",Vector4(top,foot,extra,spec[3]))
	var center=spec[4]/tw if spec[4]>0 else .5
	var old_width=spec[2]*.5/tw
	var new_width=maxf(old_width,19./(tw*sx)) if spec[4]>0 else old_width
	new_width=minf(new_width,old_width*2.15)
	shader.set_shader_parameter("portal",Vector4(center,old_width,new_width,3.7 if kind in [2,9] else 2.7))
	shader.set_shader_parameter("rear",Vector2(104,133))
	shader.set_shader_parameter("rear_extra",back)
	s.material=shader
	var clear=(foot-top+extra)*sx
	records.append([s,kind,clear,0])
	if kind==24:records.append([s,kind,(29.+back)*sx,1])
	s.set_meta("headroom",clear)
	s.set_meta("entrance",Vector2((center-.5)*tw*sx,-(th-foot)*sx))
