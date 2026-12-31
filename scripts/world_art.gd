extends RefCounted

const INK := Color("302339")
const GOLD := Color("ffda7a")
const PAPER := Color("fff1cf")
const RED := Color("ff5d62")
const MINT := Color("9ff1cc")
const BLUE := Color("9bd9ff")
const LILAC := Color("d4a2ff")
const COURT_PALETTES := [
	[Color("9c664d"), Color("f6db9a")],
	[Color("9d4345"), Color("f1a767")],
	[Color("653770"), Color("ac86d1")],
	[Color("841e4e"), Color("ff94b0")],
	[Color("343876"), Color("aba3ff")],
]

static func theme(canvas, stage: int) -> void:
	var act := clampi(floori(stage / 5.0), 0, 4)
	var palette: Array = COURT_PALETTES[act]
	var extent: Vector2 = canvas.game.WORLD_SIZE
	var lane_top := extent.y * 0.27
	var lane_bottom := extent.y * 0.73
	match act:
		0:
			# Paint only the lane boundaries so the existing court texture shows through.
			for y in [lane_top, lane_bottom]:
				canvas.draw_line(Vector2(100, y), Vector2(extent.x - 100, y), Color(PAPER, 0.14), 3)
		1:
			for x in range(160, int(extent.x), 235):
				canvas.draw_rect(Rect2(x, lane_top - 10, 116, 20), Color(palette[0], 0.18))
				canvas.draw_rect(Rect2(x + 116, lane_bottom - 10, 116, 20), Color(palette[1], 0.16))
			for x in range(260, int(extent.x) - 140, 482):
				_awning(canvas, Vector2(x, lane_top - 165), palette[0], palette[1])
		2:
			for x in range(150, int(extent.x) - 80, 170):
				var midpoint := Vector2(x, lane_bottom)
				canvas.draw_line(midpoint - Vector2(70, 6), midpoint + Vector2(60, -6), Color(palette[1], 0.2), 5, true)
			for x in range(220, int(extent.x) - 100, 340):
				var lamp := Vector2(x, lane_top - 90)
				canvas.draw_arc(lamp, 25, 0, TAU, 22, Color(palette[1], 0.18), 3, true)
				canvas.draw_arc(lamp, 13, 0, TAU, 18, Color(palette[1], 0.34), 5, true)
		3:
			var carpet := Rect2(95, extent.y / 2.0 - 82, extent.x - 190, 164)
			canvas.draw_rect(carpet, Color(palette[0], 0.30))
			canvas.draw_rect(carpet, Color(palette[1], 0.32), false, 3)
			for x in range(190, int(extent.x) - 120, 215):
				for y in [carpet.position.y, carpet.end.y]:
					var at := Vector2(x, y)
					canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(-7, 0), at + Vector2(0, -7), at + Vector2(7, 0), at + Vector2(0, 7)]), Color(palette[1], 0.58))
		4:
			var center := extent * 0.5
			for i in 4:
				canvas.draw_arc(center, 230 + i * 42, 0, TAU, 72, Color(palette[1], 0.14), 2, true)
			for side in [-1, 1]:
				var y := center.y + float(side) * 270
				canvas.draw_line(Vector2(92, y), Vector2(extent.x - 92, y), Color(palette[1], 0.24), 5, true)
				for i in 11:
					var bulb := Vector2(300 + i * 228, y)
					canvas.draw_circle(bulb, 8, Color(palette[1], 0.24), true, -1, true)
					canvas.draw_circle(bulb, 3, Color(palette[1], 0.63), true, -1, true)

static func _awning(canvas, p: Vector2, shade: Color, trim: Color) -> void:
	canvas.draw_rect(Rect2(p - Vector2(61, 6), Vector2(122, 53)), Color(INK, 0.22))
	canvas.draw_rect(Rect2(p - Vector2(70, 21), Vector2(140, 39)), Color(shade, 0.46))
	for i in 5:
		canvas.draw_rect(Rect2(p + Vector2(-66 + i * 28, -19), Vector2(12, 34)), Color(trim, 0.61))

static func _ring(canvas, p: Vector2, radius: float, tint: Color) -> void:
	canvas.draw_circle(p, radius, Color(tint, 0.12), true, -1, true)
	canvas.draw_arc(p, radius, 0, TAU, 48, Color(INK, 0.84), 5, true)
	canvas.draw_arc(p, radius, 0, TAU, 48, tint, 2, true)

static func props(canvas, props_state, t: float) -> void:
	var bounds := Rect2(canvas.cam_pos - Vector2(180, 180), Vector2(1640, 1080))
	for prop in props_state.items:
		var p: Vector2 = prop.pos
		var r: float = prop.radius
		if not bounds.has_point(p): continue
		if prop.used:
			canvas.draw_line(p - Vector2(13, 0), p + Vector2(13, 0), Color(INK, 0.29), 3, true)
			continue
		match prop.kind:
			&"crate":
				canvas.shadow(p + Vector2(0, 16), 26, 7)
				canvas.rounded(Rect2(p - Vector2(23, 20), Vector2(46, 38)), 4, Color("a16646"), 4, INK)
				canvas.draw_line(p - Vector2(16, 12), p + Vector2(16, 12), GOLD, 5, true)
				canvas.draw_line(p + Vector2(-16, 12), p + Vector2(16, -12), GOLD, 5, true)
			&"speaker":
				canvas.shadow(p+Vector2(0,23),35,10)
				canvas.rounded(Rect2(p-Vector2(26,37),Vector2(52,65)),8,Color("544675"),4,INK)
				canvas.flat_line(p+Vector2(-17,-29),p+Vector2(17,-29),3,LILAC)
				for y in [-15,9]:
					var q := p+Vector2(0,y)
					var size := 9 if y<0 else 15
					canvas.draw_circle(q,size,INK)
					canvas.draw_arc(q,size-2,0,TAU,32,LILAC,2,true)
					canvas.draw_circle(q,size*0.44,MINT)
			&"drum":
				canvas.shadow(p+Vector2(0,17),33,10)
				canvas.rounded(Rect2(p-Vector2(27,16),Vector2(54,39)),11,RED,4,INK)
				for dx in [-18,0,18]:
					canvas.flat_line(p+Vector2(dx-5,6),p+Vector2(dx,16),3,PAPER)
					canvas.flat_line(p+Vector2(dx,16),p+Vector2(dx+5,6),3,PAPER)
				canvas.xform(p-Vector2(0,10),0,Vector2(1,0.57))
				canvas.draw_circle(Vector2.ZERO,29,INK)
				canvas.draw_circle(Vector2.ZERO,25,GOLD)
				canvas.draw_circle(Vector2.ZERO,21,PAPER)
				canvas.reset_xform()
				canvas.glint(p-Vector2(0,10),10,RED)
			&"plant":
				canvas.shadow(p+Vector2(0,20),29,8)
				canvas.rounded(Rect2(p-Vector2(19,9),Vector2(38,34)),7,Color("d8774a"),3,INK)
				canvas.flat_line(p+Vector2(-16,8),p+Vector2(16,8),4,GOLD)
				for j in 5:
					var a := -2.9+j*0.66
					var tip := p+Vector2.from_angle(a)*(27+9*(j%2))
					canvas.flat_line(p,tip,17,INK)
					canvas.flat_line(p,tip,11,Color("69be68") if j%2 else Color("319879"))
				canvas.glint(p-Vector2(1,20),11,GOLD)
			&"cone":
				canvas.shadow(p+Vector2(0,16),26,7)
				canvas.rounded(Rect2(p+Vector2(-21,6),Vector2(42,14)),5,Color("ff8726"),3,INK)
				for j in 2:
					var d := 3*j
					canvas.draw_colored_polygon(PackedVector2Array([p+Vector2(-18+d,12-d),p+Vector2(-5+d,-27+d),p+Vector2(5-d,-27+d),p+Vector2(18-d,12-d)]),INK if j==0 else Color("ff7126"))
				canvas.flat_line(p+Vector2(-7,-5),p+Vector2(7,-5),6,PAPER)
			&"truck":
				_vehicle(canvas, p, "餐车", Color("d38455"), 1)
			&"barrier":
				canvas.draw_line(p + Vector2(-r, 6), p + Vector2(r, 6), GOLD, 7, true)
				for i in 3:
					var x := -r * 0.78 + i * r * 0.78
					canvas.flat_line(p + Vector2(x, -10), p + Vector2(x, 15), 5, INK)

static func alert_over_blackout(canvas, props_state) -> void:
	for prop in props_state.items:
		if prop.kind != &"flash" or prop.used or not (prop.warning or prop.active): continue
		var p: Vector2 = prop.pos
		var radius: float = prop.radius
		var tint := RED if prop.active else GOLD
		canvas.draw_arc(p, radius, 0, TAU, 48, tint, 3, true)
		canvas.word("快门" if prop.active else "快门预警", p - Vector2(0, 19), 15, PAPER, 4)

static func _vehicle(canvas, p: Vector2, label: String, tint: Color, direction: float) -> void:
	canvas.shadow(p + Vector2(0, 20), 50, 10)
	canvas.rounded(Rect2(p - Vector2(46, 23), Vector2(92, 45)), 10, tint, 4, INK)
	var cabin := p + Vector2(26 * direction, -5)
	canvas.rounded(Rect2(cabin - Vector2(11, 10), Vector2(22, 18)), 4, BLUE, 2, INK)
	canvas.rounded(Rect2(p + Vector2(-19 - direction * 12, -12), Vector2(36, 21)), 4, PAPER, 2, INK)
	canvas.word(label, p - Vector2(12 * direction, 2), 13, INK, 0)
	for shift in [-27, 27]:
		canvas.draw_circle(p + Vector2(shift, 21), 9, INK, true, -1, true)
		canvas.draw_circle(p + Vector2(shift, 21), 4, PAPER, true, -1, true)

static func event_ground(canvas, events, t: float) -> void:
	for zone: Dictionary in events.zones:
		var at: Vector2 = zone.p
		var radius: float = zone.radius
		var ratio := clampf(float(zone.left) / maxf(0.001, float(zone.duration)), 0, 1)
		match zone.kind:
			&"bus", &"rescue":
				var origin: Vector2 = zone.origin
				var destination: Vector2 = zone.target
				canvas.draw_line(origin, destination, Color(MINT, 0.15), radius * 2, true)
				canvas.draw_dashed_line(origin, destination, MINT, 3, 13)
				var dx := signf(destination.x - origin.x)
				if zone.kind == &"bus":
					_vehicle(canvas, at, "应援", MINT, dx if dx != 0 else 1.0)
				else:
					_rescue_fan(canvas, at, t, dx < 0)
			&"airdrop":
				_ring(canvas, at, radius, BLUE)
				canvas.draw_arc(at, radius, -PI / 2, -PI / 2 + TAU * ratio, 48, PAPER, 4, true)
				var crate := at - Vector2(0, 24 + 100 * ratio)
				canvas.rounded(Rect2(crate - Vector2(13, 10), Vector2(26, 21)), 4, GOLD, 3, INK)
				canvas.draw_line(crate - Vector2(10, 9), crate - Vector2(18, 27), PAPER, 2, true)
				canvas.draw_line(crate + Vector2(10, -9), crate + Vector2(18, -27), PAPER, 2, true)
				canvas.draw_arc(crate - Vector2(0, 26), 19, PI, TAU, 18, BLUE, 5, true)
			&"corn":
				for i in 4:
					var glint := at + Vector2.from_angle(i * TAU / 4 + t) * radius * 0.45
					canvas.glint(glint, 9, GOLD, t * 2)
			&"echo", &"storm":
				var tint := LILAC if zone.kind == &"echo" else BLUE
				canvas.draw_arc(at, radius * lerpf(0.42, 1, 1 - ratio), 0, TAU, 40, Color(tint, ratio), 3, true)
			&"meteor_show":
				canvas.draw_circle(at, radius * (1.0 - 0.3 * ratio), Color("ff613748"), true, -1, true)
				canvas.draw_arc(at, radius, 0, TAU, 36, Color("ff943d"), 3, true)

static func hero_event(canvas, events, p: Vector2, t: float) -> void:
	match events.active:
		&"awake":
			canvas.draw_arc(p + Vector2(0, 16), 50, 0, TAU, 40, GOLD, 3, true)
			for i in 3:
				var at := p + Vector2.from_angle(t * 3 + i * TAU / 3) * 56
				canvas.pose("ball", t, at, 25, false, t * 5)
		&"shoulder":
			canvas.draw_arc(p + Vector2(0, 11), 42, t * 4, t * 4 + PI, 26, MINT, 4, true)
		&"viral":
			for i in 3:
				canvas.glint(p + Vector2.from_angle(t * 4 + i * TAU / 3) * 42, 9, LILAC, t)
		&"mini":
			canvas.draw_arc(p + Vector2(0, 16), 32, t, t + PI, 22, LILAC, 2, true)
		&"whistle":
			canvas.draw_arc(p, 46, 0, TAU, 32, RED, 2, true)
		&"golden_hour":
			canvas.draw_arc(p + Vector2(0, 14), 48, 0, TAU, 36, GOLD, 3, true)
		&"fan_rush":
			canvas.draw_arc(p + Vector2(0, 14), 48, t * 5, t * 5 + TAU * 0.75, 32, MINT, 3, true)
		&"tax_raid":
			canvas.draw_arc(p + Vector2(0, 14), 44, 0, TAU, 32, GOLD, 2, true)

static func _rescue_fan(canvas, p: Vector2, t: float, flip: bool) -> void:
	canvas.shadow(p + Vector2(0, 21), 25, 7)
	canvas.draw_arc(p, 36, 0, TAU, 36, MINT, 3, true)
	canvas.pose("run", t, p, 76, flip, 0, Color("eaffdc"))
	var at := p + Vector2(-24 if flip else 24, -42 + sin(t * 10) * 6)
	canvas.draw_line(at + Vector2(0, 9), p + Vector2(-14 if flip else 14, 3), PAPER, 4, true)
	canvas.rounded(Rect2(at - Vector2(20, 9), Vector2(40, 18)), 5, Color("32565a"), 2, MINT)
	canvas.word("接机", at, 13, PAPER, 0)

static func disguise(canvas, foe, size: float, flip: bool) -> void:
	var at: Vector2 = foe.pos + Vector2(-size * 0.09 if flip else size * 0.09, -size * 0.24)
	var width := size * 0.29
	var height := size * 0.13
	canvas.draw_colored_polygon(PackedVector2Array([at + Vector2(-width, -height), at + Vector2(width, -height * 0.7), at + Vector2(width * 0.78, height), at + Vector2(width * 0.07, height * 0.62), at + Vector2(-width * 0.7, height)]), INK)
	for side in [-1.0, 1.0]:
		var eye: Vector2 = at + Vector2(float(side) * width * 0.47, 0.0)
		canvas.draw_line(eye - Vector2(width * 0.16, 0), eye + Vector2(width * 0.16, -1), LILAC, 2, true)

static func undercover(canvas, p: Vector2, t: float) -> void:
	var at := p + Vector2(16, -40 + sin(t * 6) * 4)
	canvas.draw_line(at + Vector2(0, 8), p + Vector2(13, -7), PAPER, 4, true)
	canvas.rounded(Rect2(at - Vector2(23, 9), Vector2(46, 19)), 6, Color("3b4e62"), 2, MINT)
	canvas.word("I 坤", at + Vector2(0, 1), 13, MINT, 0)
	canvas.draw_colored_polygon(PackedVector2Array([p + Vector2(-18, -33), p + Vector2(-29, -22), p + Vector2(-23, -12), p + Vector2(-10, -22)]), Color(INK, 0.74))
	canvas.glint(at - Vector2(17, 9), 9, MINT, t * 4)

static func dim_stage(canvas) -> void:
	# Applied beneath collision telegraphs, actors, and projectiles.
	canvas.draw_rect(Rect2(canvas.cam_pos, Vector2(1280, 720)), Color("1813318a"))
