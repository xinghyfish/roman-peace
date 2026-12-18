extends RefCounted
const FRONT=preload("res://scripts/frontage.gdshader")
# The cornice, doorway, ornaments and roof are rendered with the same
# isotropic texel scale. Only plain stone / joinery may gain extra courses.
# Source pixels: clear top and sill, doorway centre, optional [joint, sample depth].
# For a row of arches, use the lowest clear opening. Recessed wall niches
# and the back wall of the Vestals' courtyard have no street threshold.
const ARCHES={
	0:[808,1004,742,908,47],1:[353,539,287],2:[622,773,940,703,24],
	3:[307,558,289],4:[217,314,190,236,5],5:[182,322,0,252,6],
	6:[325,524,237,345,8],7:[312,429,399,361,24],8:[319,438,380,354,22],
	9:[330,447,360,358,8],11:[312,465,377],12:[265,465,345],
	13:[187,411,306,258,16],14:[243,323,239,252,6],
	16:[340,474,410,367,5],17:[265,486,327],18:[355,493,343,365,5],
	19:[256,483,290],20:[239,401,379],21:[295,569,282],
	22:[247,558,274],23:[162,271,281,179,7],24:[375,548,355],
	27:[391,558,287,440,9],28:[261,466,376,310,11],29:[311,439,375,332,6],
	36:[221,467,282],37:[251,490,268],38:[287,446,367,325,20],
	41:[265,509,291],42:[360,496,284,409,7],43:[358,542,240,383,9],
	44:[309,530,272,370,18],45:[339,558,282]
}
const REBUILT=[1,3,6,7,8,9,11,12,13,16,17,18,19,20,21,22,24,27,28,29,36,37,38,41,42,43,44,45]
const APERTURE=70.
const WIDTH={0:1.12,1:.92,6:1.22,7:1.05,8:1.04,13:1.05,19:.97,21:1.06,22:1.04,24:1.17,29:1.10,36:1.08,45:.94}
const MIN_WIDTH={27:188.,28:177.,42:195.,43:168.,44:154.}
static func source(id,w):
	# The swallow is the player's own house sign. Narrow lots have vine fronts.
	if id in [27,28,42] and w<155:return 44
	return id

static func fit(s,kind,w,records):
	if kind==15:
		for i in 3:records.append([s,kind,s.scale.y*144.,i])
		return
	if not ARCHES.has(kind):return
	var spec=ARCHES[kind]
	var tw=float(s.texture.get_width())
	var th=float(s.texture.get_height())
	var need=APERTURE+(6 if kind in [0,2,5,7,8,9,11,16,18,20] else 0)
	var opening=float(spec[1]-spec[0])
	var span=maxf(MIN_WIDTH.get(kind,0.),w*WIDTH.get(kind,1.))
	# Small adjustments fit within the eaves. Wider changes would crowd neighbours.
	var sx=clampf(need/opening,span/tw,span*1.052/tw)
	var extra=maxf(0.,need/sx-opening)
	var center=float(spec[2]) if spec[2]>0 else tw*.5
	if extra>.001:
		assert(spec.size()==5 and spec[3]>=spec[0] and spec[3]+spec[4]<=spec[1])
		var material=ShaderMaterial.new()
		material.shader=FRONT
		var half=extra/(2.*ceilf(extra/(2.*spec[4])))
		material.set_shader_parameter("course",Vector3(spec[3],extra,half))
		s.material=material
		s.set_meta("course",Vector3(spec[3],extra,half))
	s.scale=Vector2(sx,(th+extra)*sx/th)
	s.offset.x=tw*.5-center
	s.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var clearance=(opening+extra)*sx
	records.append([s,kind,clearance,0])
	s.set_meta("headroom",clearance)
	s.set_meta("entrance",Vector2(0,-(th-spec[1])*sx))

# Sprite2D reports opacity before the shader. Map the visible joint back
# to its source row for both click detection and player occlusion.
static func opaque_at(s,world):
	var point=s.to_local(world)
	if s.has_meta("course"):
		var c:Vector3=s.get_meta("course")
		var h=float(s.texture.get_height())
		var y=(point.y+h)*(h+c.y)/h
		var d=y-c.x
		if d>=c.y:y-=c.y
		elif d>0.:y=c.x+c.z-absf(fposmod(d,2.*c.z)-c.z)
		point.y=y-h
	return s.is_pixel_opaque(point)

static func hit(s,world):
	if world.distance_to(s.position-Vector2(0,18))<34:return true
	# Open archways show the paving behind the entrance.
	if s.has_meta("headroom"):
		var up=s.get_meta("headroom")
		if Rect2(-18,-up,36,up).has_point(world-s.position-s.get_meta("entrance")):return true
	return opaque_at(s,world)
