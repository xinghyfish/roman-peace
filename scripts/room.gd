extends Node2D
# One local navigation grid per building. The player, visitors and pets share it.
const CELL=8
const BOUNDS=Rect2(48,216,1344,624)
const EXIT=Vector2(720,822)
const ENTRY=Vector2(720,683)
const DIM=Vector2(1440,902)
const FloorPlan=preload("res://scripts/room_floor.gd")
var id:int
var nav=AStarGrid2D.new()
var props=[]
var blocks=[]
var people=[]
var guest_seats=[]
var pets=[]
var floor_art
var backdrop
var lamps=[]
var fountains=[]
var large=[]
var art={}
var keeper_route=[]
var zones=[]

func init_room(number,kit):
	id=number
	art=kit
	y_sort_enabled=true
	floor_art=FloorPlan.new()
	floor_art.z_index=-4
	floor_art.room_id=id
	floor_art.texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED
	add_child(floor_art)
	backdrop=Sprite2D.new()
	backdrop.texture=load("res://art/room%d.png"%id)
	backdrop.z_index=-3
	add_child(backdrop)
	floor_art.wall(backdrop,id)

func cell(p):return Vector2i((p/CELL).floor())
func center(c):return Vector2(c)*CELL+Vector2(4,4)
func is_free(p):
	var c=cell(p)
	return nav.is_in_boundsv(c) and not nav.is_point_solid(c)
func put(k,x,y,w,h,depth=18,action="",title="",words=""):
	var p=Vector2(x,y)
	var tex=art[k]
	var size=Vector2(w,h)
	var sp=Sprite2D.new()
	sp.texture=tex
	sp.scale=size/tex.get_size()
	sp.offset.y=-tex.get_height()*.5
	sp.position=p
	add_child(sp)
	if depth>0:
		var radius=w*.45+7
		# Joined benches and counter sections meet at the seam.
		if k in [0,2,6]:radius=w*.5
		if k in [16,18,14,13,12,23]:radius=w*.29+6
		blocks.append(Rect2(x-radius,y-depth-1,radius*2,depth+6))
	floor_art.shadows.append([p,size])
	if h>42:large.append([sp,Rect2(p-Vector2(w/2,h),size)])
	if k in [22,44]:fountains.append([sp,p,size,k])
	if k in [14,7,47,59]:lamps.append([sp,p-Vector2(0,h*(.77 if k in [14,47,59] else .42)),true])
	if action!="":
		var prop={"node":sp,"p":p,"at":p+Vector2(0,21),"area":Rect2(p-Vector2(w/2,h),size),"name":title,"words":words,"act":action,"key":"%d-%d"%[id,props.size()],"texture":tex,"n":0,"k":k}
		props.append(prop)
		return prop
	return null

func build_grid():
	nav.region=Rect2i(cell(BOUNDS.position),cell(BOUNDS.size))
	nav.cell_size=Vector2(8,8)
	nav.offset=Vector2(4,4)
	nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	nav.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	nav.update()
	for b in blocks:
		var first=cell(b.position)
		var rect=Rect2i(first,cell(b.end)-first+Vector2i.ONE).intersection(nav.region)
		if rect.has_area():nav.fill_solid_region(rect)
	for o in props:
		o.at=free_point(o.at)
		if o.at.distance_to(o.p)>44.:o.at=free_point(o.p-Vector2(0,31))
	floor_art.queue_redraw()
func free_point(p):
	p=p.clamp(BOUNDS.position+Vector2.ONE*4,BOUNDS.end-Vector2.ONE*4)
	if is_free(p):return p
	var c=cell(p)
	for r in range(1,64):
		var best=INF
		var match_point=p
		for j in range(-r,r+1):
			for offset in [Vector2i(j,r),Vector2i(j,-r),Vector2i(-r,j),Vector2i(r,j)]:
				var q=center(c+offset)
				if is_free(q) and p.distance_squared_to(q)<best:
					match_point=q
					best=p.distance_squared_to(q)
		if best<INF:return match_point
	return ENTRY
func route_to(origin,p):
	var end=free_point(p)
	var path=nav.get_point_path(cell(origin),cell(end))
	if not path.is_empty():
		path.remove_at(0)
		path.append(end)
	return path

func update_view(clock,player,dt):
	for o in large:
		var behind=player.position.y<o[0].position.y and o[1].has_point(player.position-Vector2(0,26))
		o[0].modulate.a=move_toward(o[0].modulate.a,.28 if behind else 1.,dt*7.)
	for v in lamps:
		var c=.97+.027*cos(clock*10.3+v[1].x)
		var lamp=v[0]
		lamp.self_modulate=Color(1,c,c*.94) if v[2] else Color(.60,.58,.63)
		if lamp.region_enabled==v[2]:
			var size=lamp.texture.get_size()
			lamp.region_enabled=not v[2]
			lamp.region_rect=Rect2(0,size.y*.275,size.x,size.y*.725)
			lamp.offset.y=-size.y*(.5 if v[2] else .3625)
	floor_art.phase=clock
	if id==3:floor_art.queue_redraw()
