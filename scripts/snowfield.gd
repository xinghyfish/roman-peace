extends Node2D
const GROUND=preload("res://scripts/snow_ground.gdshader")
const FRONT=preload("res://scripts/frontage.gdshader")
var bed=Polygon2D.new()
var layers=[]
var temporary=[]
var last={}
var prints=[]
var depth=0.
var deposition=0.
var materials_ready=false

func setup(g):
	g.streets.add_child(self)
	g.streets.move_child(self,0)
	add_child(bed)
	bed.show_behind_parent=true
	bed.polygon=PackedVector2Array([Vector2(-480,-390),Vector2(3820,-390),Vector2(3820,2900),Vector2(-480,2900)])
	bed.material=ShaderMaterial.new()
	bed.material.shader=GROUND
	hide()

func lane_mask(g):
	# One texel per four world units. Red is foot traffic, green is open water.
	var img=Image.create(900,675,false,Image.FORMAT_RG8)
	for i in 4:
		for lane in g.Roads.LANES:
			var points=g.Roads.points(lane)
			var w=roundi(lane[0]*(.114-.018*i))
			for j in range(1,points.size()):
				var a=points[j-1]/4.
				var b=points[j]/4.
				var n=ceili(a.distance_to(b))
				for k in n+1:
					var q=Vector2i(a.lerp(b,k/float(n)))-Vector2i(w,w)
					img.fill_rect(Rect2i(q,Vector2i.ONE*w*2),Color(.25+i*.25,0.,0.))
	for j in img.get_height():
		var y=j*4.+2.
		var span=roundi(g.R.river(y)/4.)
		var bridge=false
		for at in g.R.BRIDGES:
			if absf(y-at)<41:bridge=true
		if not bridge:img.fill_rect(Rect2i(span-19,j,38,1),Color.GREEN)
	return ImageTexture.create_from_image(img)

func prepare(g):
	bed.material.set_shader_parameter("lanes",lane_mask(g))
	var shared={}
	for o in g.objects:
		var sprite=o[0]
		var id=o[2]
		if sprite.material!=null:
			if sprite.material.shader==FRONT:layers.append(sprite.material)
			continue
		if id in [53,80]:continue
		var kind=1 if id in g.Layout.TREE_IDS or id in [88,89,90,91] else (2 if id>45 or id in [10,26,31,33,35,39,40] else 0)
		if not shared.has(kind):
			var mat=ShaderMaterial.new()
			mat.shader=FRONT
			mat.set_shader_parameter("kind",kind)
			shared[kind]=mat
			layers.append(mat)
		temporary.append([sprite,shared[kind]])
	materials_ready=true

func update(g):
	var s=g.sky
	if depth!=s.depth:
		depth=s.depth
		if depth<=0.:
			hide()
			for obj in temporary:obj[0].material=null
			for mat in layers:mat.set_shader_parameter("cover",0.)
			prints.clear()
			last.clear()
			return
		if not materials_ready:prepare(g)
		if not visible:
			for obj in temporary:obj[0].material=obj[1]
			show()
		var cover=sqrt(depth/s.MAX_DEPTH)
		bed.material.set_shader_parameter("cover",cover)
		for mat in layers:mat.set_shader_parameter("cover",cover)
	if not visible:return
	deposition=s.snowfall
	while not prints.is_empty() and (deposition-prints.front()[3]>2.15 or prints.size()>420):prints.pop_front()
	if g.current>=0:
		last.erase(g.player)
		return
	if depth>.18:
		track(g.player)
		for a in g.citizens:
			if a.visible and a.position.distance_squared_to(g.player.position)<540.*540.:track(a)
			else:last.erase(a)
	queue_redraw()

func track(a):
	var p=a.position
	if not last.has(a) or p.distance_squared_to(last[a][0])>3600.:
		last[a]=[p,1.]
		return
	var state=last[a]
	var delta=p-state[0]
	var cart=not a.hero and a.index==26
	if delta.length()<(7. if cart else 12.):return
	var dir=delta.normalized()
	if cart:
		for sign in [-1,1]:
			var axle=p-Vector2(29*a.heading,0)+Vector2(0,6.*sign)
			prints.append([axle,dir.angle(),true,deposition])
	else:
		prints.append([p+dir.orthogonal()*3.6*state[1],dir.angle()+.09*state[1],false,deposition])
	last[a]=[p,-state[1]]

func _draw():
	for item in prints:
		var alpha=clampf((2.15-deposition+item[3])*.72,0.,1.)*smoothstep(.12,1.3,depth)
		draw_set_transform(item[0],item[1])
		if item[2]:
			draw_rect(Rect2(-6,-1,12,2),Color(.21,.29,.4,.45*alpha))
		else:
			draw_rect(Rect2(-4,-1,7,4),Color(.97,1.,1.,.55*alpha))
			draw_rect(Rect2(-1,-2,5,4),Color(.15,.22,.32,.62*alpha))
			draw_rect(Rect2(-4,-1.5,2,3),Color(.18,.26,.37,.71*alpha))
	draw_set_transform(Vector2.ZERO)
