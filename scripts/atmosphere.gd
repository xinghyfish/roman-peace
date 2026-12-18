extends Node2D
const SKY_SHADER=preload("res://scripts/daylight.gdshader")
const WEATHER_FLOOR=preload("res://scripts/weather_floor.gd")
var g
var s
var grade=ShaderMaterial.new()
var flurry=MultiMeshInstance2D.new()
var floor_fx=WEATHER_FLOOR.new()
var snowfield=preload("res://scripts/snowfield.gd").new()
var light_data=PackedVector4Array()
var lit=0
var storm_clock=4.
var thunder_delay=-1.
var burst=0.
var rain_audio
var crickets
var lamp_sites=[]
var wind_clock=0.
var wind_step=0.
func setup(game):
	g=game
	s=g.sky
	snowfield.setup(g)
	build_flurry()
	g.streets.add_child(floor_fx)
	floor_fx.g=g
	g.get_node("Overlay").add_child(self)
	g.get_node("Overlay").move_child(self,0)
	grade.shader=SKY_SHADER
	material=grade
	light_data.resize(24)
	for p in g.street_lights:lamp_sites.append(p.position+Vector2(12,-47))
	for d in g.R.SITES:
		if d[4]>=0:lamp_sites.append(Vector2(d[1],d[2]-39))
	for o in g.objects:
		if o[2] in [27,28,42,43,44]:
			lamp_sites.append(o[0].position+o[0].get_meta("entrance")+Vector2(0,-29))
	rain_audio=g.sound("rain",-70,true)
	crickets=g.sound("night",-70,true)
	queue_redraw()
	update(.0)
func _draw():
	draw_rect(Rect2(0,0,1600,960),Color.WHITE)
func light(p,r,energy):
	if lit>=24 or energy<.01:return
	var q=g.world_to_screen(p)
	if not Rect2(-r,-r,1600+r*2,960+r*2).has_point(q):return
	var flicker=.95+.035*sin(p.x+g.clock*10.)+.025*sin(p.y+g.clock*15.)
	light_data[lit]=Vector4(q.x,q.y,r,energy*flicker)
	lit+=1
func update(dt):
	snowfield.update(g)
	update_flurry()
	var outside=g.current<0
	var t=g.clock
	var dark=clampf(1.-s.daylight+.46*s.dusk+.23*s.cloud,.0,1.)
	var thunder=s.weather==5
	burst=maxf(.0,burst-dt*.98)
	if thunder:
		storm_clock-=dt
		if storm_clock<=0.:
			storm_clock=8.+fmod(t,7.)
			thunder_delay=1.15
			burst=.36
	else:
		storm_clock=3.
		thunder_delay=-1.
	if thunder_delay>0.:
		thunder_delay-=dt
		if thunder_delay<=0.:g.sound("thunder",-8 if outside else -16)
	var origin=g.cam.position*g.cam.zoom
	for pair in [["sunlight",s.daylight],["twilight",s.dusk],["cloud",s.cloud],["rain",s.rain],["snow",s.snow],["mist",s.mist],["bearing",s.sun_x],["hours",s.minutes/60.],["seconds",t],["flash",burst],["interior",0. if outside else 1.],["origin",origin]]:
		grade.set_shader_parameter(pair[0],pair[1])
	lit=0
	if outside:
		for p in lamp_sites:light(p,224.,dark*.94)
		for a in g.citizens:
			if a.shift=="watch":light(a.position+Vector2(-14 if a.face==3 else 14,-23),106.,dark*.9)
		floor_fx.queue_redraw()
		wind_clock+=dt*(.27+s.wind*1.7)
		wind_step+=dt
		if wind_step>=.055:
			wind_step=0.
			var view=Rect2(g.cam.position-Vector2(550,384),Vector2(1100,768))
			for plant in g.foliage:
				if view.has_point(plant.position):
					plant.skew=(.006+.028*s.wind)*sin(wind_clock*2.15+plant.position.x*.06)+.01*s.wind
	else:
		var room=g.rooms[g.room_id()]
		for l in room.lamps:
			if l[2]:light(l[1],219.,.27+dark*.70)
		if room.id==8:
			for x in [535,905]:light(Vector2(x,72),181.,.4+.55*dark)
			room.floor_art.rain=s.rain
		room.floor_art.sun_strength=s.daylight*(1.-s.cloud*.86)
		room.floor_art.bearing=s.sun_x
		var floor_art=room.floor_art
		if absf(floor_art.last_sun-floor_art.sun_strength)>.008 or absf(floor_art.last_bearing-s.sun_x)>.005:
			floor_art.queue_redraw()
	light(g.player.position-Vector2(0,23),143.,dark*.48)
	grade.set_shader_parameter("lamp_count",lit)
	grade.set_shader_parameter("lamps",light_data)
	var shelter=1. if outside else .31
	for mix in [[rain_audio,s.rain*.85*shelter],[crickets,.68*dark*(1.-s.rain)*(1.-s.snow)*shelter],[g.air,(.12+.38*s.daylight)*(1.-s.rain*.89)*(1.-s.snow*.76)*(1. if outside else .15)]]:
		mix[0].volume_db=linear_to_db(maxf(.0001,lerpf(db_to_linear(mix[0].volume_db),mix[1],1.-exp(-dt*3.))))
func build_flurry():
	var mesh=MultiMesh.new()
	mesh.transform_format=MultiMesh.TRANSFORM_2D
	mesh.mesh=QuadMesh.new()
	mesh.instance_count=670
	for i in mesh.instance_count:mesh.set_instance_transform_2d(i,Transform2D.IDENTITY)
	flurry.multimesh=mesh
	flurry.material=ShaderMaterial.new()
	flurry.material.shader=preload("res://scripts/flurry.gdshader")
	flurry.position=Vector2(800,480)
	flurry.show_behind_parent=true
	g.hud.add_child(flurry)
func update_flurry():
	var inside=g.room_id()==g.R.HOUSE
	flurry.visible=s.snow>.015 and (g.current<0 or inside) and not g.show_map
	if not flurry.visible:return
	flurry.multimesh.visible_instance_count=64 if inside else 670
	flurry.material.set_shader_parameter("seconds",g.clock)
	flurry.material.set_shader_parameter("amount",s.snow)
	flurry.material.set_shader_parameter("atrium",inside)
	flurry.material.set_shader_parameter("origin",g.world_to_screen(Vector2(720,337)) if inside else g.cam.position*g.cam.zoom)
func precipitation(hud):
	if s.rain<.015:return
	var t=g.clock
	var inside=g.room_id()==8
	if not inside and g.current>=0:return
	var drift=90.+s.wind*120.
	var offset=g.cam.position*g.cam.zoom
	var count=int(s.rain*(100 if inside else 625))
	for j in count:
		var speed=605.+fmod(j*357.27,357.)
		var p=Vector2(fposmod(j*317.915-drift*t-offset.x,1690.)-45.,fposmod(j*101.921+speed*t-offset.y,1020.)-30.)
		var alpha=.16+fmod(j*4.813,.27)
		if inside:
			p=g.world_to_screen(Vector2(720,337))+Vector2(fposmod(j*107.21,221.)-110.,fposmod(j*29.92+t*621.,451.)-413.)
			alpha*=.59
		var v=Vector2(-drift/speed,1.)*(9.+fmod(j*27.31,16.))
		hud.draw_line(p-v,p,Color(.78,.90,1.,alpha),1.15,true)
