extends Node2D
var g
func _draw():
	if g.current>=0:return
	var s=g.sky
	var t=g.clock
	var center=g.cam.position
	var visible_area=Rect2(center-Vector2(553,362),Vector2(1106,724))
	var strength=s.daylight*(1.-s.cloud*.95)
	if strength>.04:
		for item in g.objects:
			var p=item[0].position
			if not visible_area.has_point(p):continue
			var size=item[1].size
			var wide=size.x
			var h=size.y
			if item[2] in [30,31,32,84,85,86,87,92]:
				var shaft=Vector2(s.sun_x*h*.83,h*.18)
				draw_line(p,p+shaft,Color(.16,.11,.23,.19*strength),5.,true)
				draw_set_transform(p+shaft*.8,0.,Vector2(wide*.48,h*.13))
				draw_circle(Vector2.ZERO,1,Color(.13,.09,.20,strength*.17))
				draw_set_transform(Vector2.ZERO)
			elif item[2] in [0,1,3,4,6,7,8,9,11,12,14,17,19,21,22,27,28,29,36,37,41,42,43,44,45]:
				var shift=Vector2(s.sun_x*h*.39,h*(.028+.086*absf(s.sun_x)))
				var v=Vector2(wide*.41,0.)
				draw_colored_polygon([p-v,p+v,p+v+shift,p-v+shift],Color(.16,.12,.25,strength*.155))
	if s.wetness<.016:return
	# These ground reflections stay anchored when the camera moves.
	for i in range(90):
		var p=Vector2(fposmod(i*433.29-center.x,962.)-481.,fposmod(i*161.17-center.y,590.)-295.)+center
		if absf(g.R.river(p.y)-p.x)<79:continue
		var width=7+fmod(i*19.52,31.)
		var c=Color(.55,.81,.91,s.wetness*(.09+.06*cos(i)))
		draw_set_transform(p,0,Vector2(width,width*.19))
		draw_circle(Vector2.ZERO,1,c)
		draw_set_transform(Vector2.ZERO)
		draw_line(p+Vector2(-.61*width,-1.),p+Vector2(width*.25,-1.),Color(.72,.89,1.,.24*s.wetness),1.)
	if s.rain<.04:return
	for j in int(135*s.rain):
		var age=fposmod(t*2.45+j*.732,1.)
		var n=j+floor(t*2.45+j*.732)*.346
		var p=Vector2(fposmod(n*173.51-center.x,948.)-474.,fposmod(n*361.21-center.y,581.)-290.)+center
		draw_set_transform(p,0,Vector2(1.,.34))
		draw_arc(Vector2.ZERO,1.+age*7.,0,TAU,13,Color(.84,.92,1.,(1.-age)*.68),1.1)
		draw_set_transform(Vector2.ZERO)
