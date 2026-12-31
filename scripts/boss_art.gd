extends RefCounted

const RED := Color("ff5d54")
const CREAM := Color("fff3ce")
const INK := Color("27162f")
const MINT := Color("d7ff99")
const VIOLET := Color("ce9aff")
const EditorBoss = preload("res://scripts/boss_editor.gd")
const PaparazziBoss = preload("res://scripts/boss_paparazzi.gd")

# Center and anchor are shared with the existing 256-unit animation atlas.
static func editor(u: float, broken := false) -> String:
	var stride := sin(u * TAU) * 7
	return """
<g stroke="#27162f" stroke-width="6" stroke-linejoin="round">
 <path d="M64 154q-11-4-11-18l4-34q0-8 8-11l14-5 12 85 78-2 16-72 8 7 5 41q2 17-10 24l-29 16H87Z" fill="#673b7a"/>
 <path d="M129 183v24m-38 6 38-6 42 6" fill="none" stroke="#35223e" stroke-width="7" stroke-linecap="round"/>
 <path d="M96 214a6 6 0 1 1-12 0 6 6 0 0 1 12 0m39 2a6 6 0 1 1-12 0 6 6 0 0 1 12 0m41-2a6 6 0 1 1-12 0 6 6 0 0 1 12 0" fill="#a972a6"/>
 <path d="M89 172l-8 28 27 1 9-27m29 1 13 25h27l-8-28" fill="#30243d"/>
 <path d="M68 165Q58 131 86 117h84q31 9 20 47l-14 24H85Z" fill="#493058"/>
 <path d="M91 124l39 21 36-22-12 58h-53Z" fill="#a377ab"/>
 <path d="m118 137 11 8 12-8-4 25-8 15-8-15Z" fill="#f85364"/>
 <path d="M64 83Q62 58 85 54h93q20 0 23 21l-5 35q-2 19-22 21H88q-25-2-26-20Z" fill="#36274e"/>
 <path d="M77 73q2-7 10-7h87q12 0 12 11l-3 24q-1 12-13 12H88q-12 0-12-11Z" fill="#513b78"/>
 <path d="m78 54 13-17h69l24 19M119 39l-10-17m32 17 9-18" fill="none" stroke-linecap="round"/>
 <path d="m93 82 15 5m46 0 15-5m-57 20 7-5 8 5 8-5 8 5" fill="none" stroke="#fbe288" stroke-width="5" stroke-linecap="round"/>
 <path d="M90 75h81m-81 31h81" stroke="#aa82c4" stroke-width="1.6" opacity=".55"/>
</g>
<g transform="translate(0 %.2f)" stroke="#27162f" stroke-width="5" stroke-linejoin="round">
 <path d="M52 147q16-11 29 9l-3 18q-17 10-34-3Z" fill="#b67eac"/>
 <path d="M179 150q16-13 25 0l8 20q-14 13-30 5Z" fill="#b67eac"/>
 %s
</g>
""" % [stride, _keyboard(broken)]

static func _keyboard(broken: bool) -> String:
	if broken:
		return """<path d="M49 151h48l-10 13 14 4-10 15H48l-11-15Zm110 0h40l14 18-10 13h-58l12-12-9-6Z" fill="#c1a6df"/>
<path d="M54 161h14m6 13h11m81-13h18m-18 13h26" stroke="#4f3769" stroke-width="3.5" stroke-linecap="round"/>"""
	return """<path d="m51 150 148 1 14 18-10 13H48l-11-15Z" fill="#c1a6df"/>
<path d="M52 161h14m10 0h14m10 0h14m10 0h14m10 0h14m10 0h14m-85 11h61" stroke="#4f3769" stroke-width="3.5" stroke-linecap="round"/>"""

static func chef(u: float) -> String:
	var stride := sin(u * TAU) * 7
	return """
<g stroke="#34242b" stroke-width="6" stroke-linejoin="round">
 <path d="m79 173-1 23 27 1 11-26m33 1 10 24 25 1-2-24" fill="#554039"/>
 <path d="M72 128q2-14 26-18h63q30 1 34 30l-8 38q-29 15-59 14-34 0-58-15Z" fill="#9c4640"/>
 <path d="m91 129 23 3 21 7 26-11 12 54q-41 13-86-2Z" fill="#fff0c4"/>
 <path d="M100 158h59l-5 18q-25 8-51 1Z" fill="#e4bd86" stroke-width="3"/>
 <path d="m119 139 12 5 16-5-10 16h-13Z" fill="#ff7746"/>
 <path d="M81 88q3-28 45-28 36 0 54 26l-2 18q-9 24-47 25-43-1-53-24Z" fill="#f0a54c"/>
 <path d="M82 76q-20-11-15-28 5-15 25-12 9-23 34-17 20-8 38 8 28-2 31 16 7 18-19 34Z" fill="#fff4d9"/>
 <path d="M83 67q43-8 97 0l-2 15q-45-5-95 0Z" fill="#ca8c68"/>
 <path d="m107 43 4 17m30-22-2 20m23-15-4 16" stroke="#d8a87c" stroke-width="3" stroke-linecap="round"/>
 <path d="m97 94 13-4m42 0 13 5m-55 12q13-9 22-2 11-7 23 3-16 13-24 5-10 8-22-2" fill="#573934" stroke-width="4" stroke-linecap="round"/>
</g>
<g transform="translate(0 %.2f)" stroke="#34242b" stroke-width="5" stroke-linejoin="round">
 <path d="M71 136q-15-1-24 20l13 15q14 2 25-16m93-14q12 2 16 17l-8 15q-11-2-16-10" fill="#f0a54c"/>
 <path d="m180 159 32-27" fill="none" stroke-width="9" stroke-linecap="round"/>
 <path d="M183 121q17-18 41-16 14 2 12 16-8 23-30 23-15 1-23-23Z" fill="#38464d"/>
 <path d="M190 119q17-10 37-8" fill="none" stroke="#9ca8a9" stroke-width="3" stroke-linecap="round"/>
</g>
""" % stride

static func _egg(canvas, p: Vector2, tint: Color) -> void:
	canvas.draw_circle(p, 13, INK, true, -1, true)
	canvas.draw_circle(p, 10, tint, true, -1, true)
	canvas.draw_circle(p + Vector2(-3, -3), 3, CREAM, true, -1, true)

static func _lane(canvas, p: Vector2, tip: Vector2, radius: float) -> void:
	var across := p.direction_to(tip).orthogonal() * radius
	canvas.draw_line(p, tip, Color(RED, 0.23), radius * 2, true)
	canvas.draw_line(p + across, tip + across, RED, 2, true)
	canvas.draw_line(p - across, tip - across, RED, 2, true)

static func _escape_lane(canvas, center: Vector2, direction: Vector2, half: float) -> void:
	var tip := center + direction * 410
	var cross := direction.orthogonal()
	canvas.draw_line(center, tip, Color(MINT, 0.16), 2 * half, true)
	for side in [-1.0, 1.0]:
		var edge: Vector2 = cross * half * side
		canvas.draw_dashed_line(center + edge, tip + edge, INK, 6, 12)
		canvas.draw_dashed_line(center + edge, tip + edge, MINT, 3, 12)
	for i in 4:
		var at := center + direction * (65 + i * 88)
		var tail := at - direction * 13
		canvas.draw_polyline(PackedVector2Array([tail - cross*12, at, tail + cross*12]), MINT, 4, true)
	canvas.word("缺口", center + direction * 32, 19, MINT, 5)

static func warning(canvas, ai, t: float) -> void:
	var remaining := clampf(float(ai.left) / maxf(0.001, float(ai.duration)), 0, 1)
	var p: Vector2 = ai.origin
	var target: Vector2 = ai.target
	var radius: float = ai.radius
	if ai.phase == 1 or ai.phase == 2:
		match ai.attack:
			&"drift", &"lunge", &"crown_dash":
				var start: Vector2 = p if ai.phase == 1 else canvas.game.boss.pos
				var width: float = radius + canvas.game.hero_radius()
				_lane(canvas, start, target, width)
				canvas.draw_circle(target, width, RED, false, 3, true)
				canvas.draw_line(start, target, CREAM, 3, true)
			&"slash":
				if ai.phase == 2:
					var angle := p.angle_to_point(target)
					var half := EditorBoss.SLASH_HALF_ANGLE
					var blade := PackedVector2Array([p])
					for i in 33:
						blade.append(p + Vector2.from_angle(angle - half + 2 * half * i / 32.0) * radius)
					canvas.draw_colored_polygon(blade, Color(VIOLET, 0.2))
					canvas.draw_arc(p, radius, angle - half, angle + half, 32, RED, 5, true)
					canvas.draw_arc(p, radius - 6, angle - half, angle - half + 2 * half * remaining, 32, CREAM, 3, true)
					canvas.draw_line(p, blade[1], RED, 3, true)
					canvas.draw_line(p, blade[-1], RED, 3, true)
					canvas.draw_arc(p, radius * (0.7 + 0.3 * (1 - remaining)), angle - half, angle + half, 32, CREAM, 8, true)
					_spacebar(canvas, p, angle + lerpf(-half, half, 1 - remaining), radius)
			&"pan":
				if ai.phase == 2:
					canvas.draw_arc(canvas.game.boss.pos, radius, 0, TAU, 40, MINT, 4, true)
	for hazard: Dictionary in ai.hazards:
		var at: Vector2 = hazard.p
		var area: float = hazard.radius
		var u := 1.0 - clampf(float(hazard.left) / maxf(0.001, float(hazard.duration)), 0, 1)
		match hazard.kind:
			&"wall":
				var direction: Vector2 = hazard.v.normalized()
				var cross := direction.orthogonal()
				canvas.draw_colored_polygon(PackedVector2Array([at+direction*area, at+cross*area, at-direction*area, at-cross*area]), Color(VIOLET, 0.85))
				canvas.draw_circle(at, area, RED, false, 3, true)
			&"reflect":
				var direction: Vector2 = hazard.v.normalized()
				canvas.draw_line(at - direction * 31, at, RED, 5, true)
				_egg(canvas, at, MINT)
			&"oil":
				canvas.draw_circle(at, area, Color("8d341b8c"), true, -1, true)
				canvas.draw_arc(at, area, 0, TAU, 40, RED, 4, true)
				for i in 6:
					var ripple := at + Vector2.from_angle(i * TAU / 6 + 0.2) * area * 0.64
					canvas.draw_circle(ripple, 5 + 3 * sin(t * 8 + i), Color("ffd55bab"), false, 2, true)
			&"egg", &"toss", &"ball":
				var start: Vector2 = hazard.origin
				var finish: Vector2 = hazard.target
				var projectile := start.lerp(finish, u) - Vector2(0, sin(PI * u) * 112)
				if hazard.kind == &"egg":
					_egg(canvas, projectile, RED)
				elif hazard.kind == &"ball":
					canvas.draw_line(projectile, projectile - Vector2(0, 28), Color(VIOLET, 0.7), 8, true)
					canvas.draw_circle(projectile, 18, Color("f29a71"), true, -1, true)
					canvas.draw_circle(projectile, 18, VIOLET, false, 4, true)
					for i in 2:
						var seam := Vector2.from_angle(t * 8 + i * PI / 2) * 15
						canvas.draw_line(projectile - seam, projectile + seam, INK, 3, true)
				elif ai.captured:
					var clip: String = canvas.motion.TYPES[ai.captured.kind] + ("run" if ai.captured.kind == 0 else "chase")
					canvas.pose(clip, t, projectile, 52, finish.x < start.x, sin(t * 16) * 0.4)

static func _spacebar(canvas, origin: Vector2, angle: float, radius: float) -> void:
	var arm := Vector2.from_angle(angle)
	var side := arm.orthogonal() * 13
	var start := origin + arm * 30
	var tip := origin + arm * radius
	var end := tip - arm * 8
	var corners := PackedVector2Array([start + side, end + side, tip, end - side, start - side])
	canvas.draw_colored_polygon(corners, Color("c1a6df"))
	corners.append(corners[0])
	canvas.draw_polyline(corners, INK, 5, true)
	canvas.draw_line(start + arm * 18 + side * 0.65, end - arm * 9 + side * 0.65, CREAM, 3, true)
	canvas.word("空格", start.lerp(tip, 0.55), 17, INK, 0)

static func body(canvas, ai, boss, t: float) -> void:
	var remaining := clampf(float(ai.left) / maxf(0.001, float(ai.duration)), 0, 1)
	var p: Vector2 = boss.pos
	var size: float = 184 * boss.size_mult
	var face := 1.0 if canvas.game.player.x >= p.x else -1.0
	if ai.phase in [1, 2] and absf(boss.aim.x) > 0.03:
		face = signf(boss.aim.x)
	var intro_height := 160 * remaining * remaining if ai.phase == 0 else 0.0
	var action := 0.0
	var lean := 0.0
	if ai.phase in [1, 2]:
		action = sin(PI * (1 - remaining))
		lean = -0.18 * action if ai.phase == 1 else 0.24 * action
	if ai.attack == &"break":
		lean = sin(t * 40) * 0.13
	var at := p - Vector2(0, intro_height + action * 12)
	canvas.shadow(p + Vector2(0, 40), size * 0.29, 14)
	var tint := Color("ffd3d0") if ai.angry else Color.WHITE
	if boss.stun > 0.08:
		tint = Color(1.36, 1.22, 1.17)
	var clip := String(ai.kind)
	if ai.kind == &"editor" and ai.angry: clip = "editor_broken"
	if ai.kind == &"king" and ai.angry: clip = "king_fan"
	if ai.kind == &"paparazzi" and ai.attack == &"shattered": clip = "paparazzi_broken"
	canvas.pose(clip, t, at, size, face < 0, face * lean, tint)
	if ai.attack == &"break":
		var impact := p + Vector2(face * 50, 39)
		canvas.draw_arc(impact, 15 + (1 - remaining) * 75, PI, TAU, 24, VIOLET, 4, true)
		for i in 8:
			var key := impact + Vector2.from_angle(i * TAU / 8 + 0.3) * (18 + 72 * (1 - remaining))
			canvas.draw_rect(Rect2(key - Vector2(5, 5), Vector2(10, 10)), Color(CREAM, remaining))
	if ai.attack == &"pan" and ai.phase == 2:
		canvas.draw_arc(p - Vector2(0, 18), 41 + action * 9, -0.95, 0.95, 24, MINT, 6, true)
	if ai.attack == &"toss" and ai.phase == 1:
		canvas.draw_arc(at + Vector2(face * 30, 6), 58, PI, TAU, 28, CREAM, 3, true)
	if ai.kind == &"paparazzi" and ai.attack == &"shattered":
		_shatter(canvas, p + Vector2(face * size * 0.34, size * 0.065), remaining, Color("a3eeff"))
		canvas.word("颜值反杀", p - Vector2(0, 95), 21, CREAM, 5)
	if ai.kind == &"king":
		_king_fx(canvas, ai, p, remaining, t)

static func ending(canvas, ai, t: float) -> void:
	var p: Vector2 = ai.hat_origin
	var remaining := clampf(float(ai.left) / maxf(0.001, float(ai.duration)), 0, 1)
	var alpha := minf(1, remaining * 4)
	canvas.shadow(p + Vector2(0, 42), 48, 12)
	canvas.draw_rect(Rect2(p - Vector2(64, 81), Vector2(128, 91)), Color(INK, alpha))
	canvas.draw_rect(Rect2(p - Vector2(54, 71), Vector2(108, 71)), Color(Color("205bdc"), alpha))
	canvas.word(":(", p - Vector2(27, 50), 24, Color(CREAM, alpha), 0)
	canvas.word("编辑器已停止", p - Vector2(0, 20), 13, Color(CREAM, alpha), 0)
	for i in 5:
		var width := 15 + 32 * absf(sin(t * 37 + i * 2.15))
		canvas.draw_line(p + Vector2(57 - width, -65 + i * 11), p + Vector2(57, -65 + i * 11), Color(VIOLET, 0.43 * alpha), 2)
static func paparazzi(u: float, damaged := false) -> String:
	var bob := sin(u * TAU) * 5
	return """
<g transform="translate(0 %.2f)" stroke="#211c3c" stroke-width="6" stroke-linejoin="round">
 <path d="M73 164 66 208h34l15-25h27l14 25h36l-12-45" fill="#354678"/>
 <path d="M64 107q10-31 63-34 49 1 68 40l9 51-27 24H76l-17-19Z" fill="#32254f"/>
 <path d="m91 117-17 56 33 9 18-54m38-15 28 55-20 12-31-42" fill="#bd4b72"/>
 <path d="m78 98-11-27 20-7 7-27 18 9 19-21 15 22 25-9 6 28 17 14-18 21Z" fill="#7e376e"/>
 <path d="M72 100q-3-30 25-38 35-13 62 9l12 22-13 24H98Z" fill="#e5a55e"/>
 <path d="m79 89 27-7 17 9 30-7 7 22-26 8-15-12-17 11-20-5Z" fill="#221a3b"/>
 <path d="m89 94 14-4m31 3 15-5" fill="none" stroke="#e7a8f8" stroke-width="3"/>
 <path d="M55 139q-6-12 9-27l27 8m95-13q16 5 22 19l-6 29-25 4" fill="#a1456a"/>
 <path d="M75 113h31l8-16h53l14 16h15l11 17v34l-13 13H74l-12-10v-42Z" fill="#394465"/>
 <path d="M72 128h30v16H72Z" fill="#fff0b3" stroke-width="3"/>
 <path d="M147 117h44l26 10v37l-26 11h-44Z" fill="#6f789b"/>
 <ellipse cx="215" cy="145" rx="22" ry="26" fill="#a6ddf9"/>
 <ellipse cx="215" cy="145" rx="15" ry="18" fill="#404b8d" stroke-width="4"/>
 %s
 <path d="m150 123-1 44m15-44-1 44m15-44-1 44" stroke-width="3"/>
</g>
""" % [bob, _lens(damaged)]

static func _lens(damaged: bool) -> String:
	if damaged:
		return """<path d="m203 131 13 12-7 6 12 12m6-31-11 13 11 5" fill="none" stroke="#d3f3ff" stroke-width="3" stroke-linecap="round"/>"""
	return """<ellipse cx="219" cy="140" rx="6" ry="8" fill="#c4faff" stroke="none"/>"""

static func king(u: float, revealed: bool) -> String:
	var bob := sin(u * TAU) * 5
	var face := """<path d="M84 78q9-23 40-24 33-4 51 22l3 23q-12 24-46 25-30-1-47-19Z" fill="#ffbc68"/>
<path d="M89 79q2-24 41-24l-15 14-8 18-7-10Zm40-24q32-4 47 24l-21-10 3 17-13-5Z" fill="#9b79d6"/>
<path d="M105 96l8-3m34 0 8 4m-34 8q11 9 22 1" fill="none" stroke-width="4" stroke-linecap="round"/>""" if revealed else """<path d="M81 75q12-22 48-22 35 0 50 23l-3 34-22-3-23 20-22-21-24 5Z" fill="#482e68"/>
<path d="m87 74 21 12 21-20 21 20 22-13m-65 33 23 12 24-12" fill="none" stroke="#edb857" stroke-width="4"/>
<path d="m99 91 17 7m31 0 18-8" stroke="#ff757e" stroke-width="5" stroke-linecap="round"/>"""
	var outfit := """<path d="m96 116 13 3 6 32h30l7-33 15-2-3 69h-66Z" fill="#5d9fe5"/>
<path d="M111 160h39l-4 17h-30Z" fill="#9bdcff" stroke-width="3"/>
<path d="m81 134 8-10 6 11-5 7Z" fill="#fdd86c" stroke-width="2"/>
<circle cx="173" cy="134" r="9" fill="#ff885a" stroke-width="3"/>
<circle cx="174" cy="155" r="7" fill="#ed9ce5" stroke-width="3"/>
<path d="m86 156-3 10 12-2Z" fill="#8fe4d7" stroke-width="2"/>""" if revealed else """<path d="m93 115 34 25 38-25-14 70h-42Z" fill="#513465"/>
<path d="m104 126 24 14 25-15-24 40Z" fill="#edb857" stroke-width="3"/>"""
	return """
<g transform="translate(0 %.2f)" stroke="#291b32" stroke-width="6" stroke-linejoin="round">
 <path d="M77 168l-7 36h31l13-28m34-1 13 29h31l-7-37" fill="#422d4d"/>
 <path d="M87 110q38-16 89 0l30 70-28 12-28-13-21 15-23-15-28 13-25-10Z" fill="#3f3057"/>
 <path d="M78 177l20-63m84 63-18-63" stroke="#d59e53" stroke-width="5"/>
 %s
 %s
 <path d="m95 60-7-30 25 12 16-25 17 25 27-12-8 30Z" fill="#ffcc5e"/>
 <path d="M106 55h49" stroke="#fff0a5" stroke-width="3"/>
 <path d="M74 122q-16 8-22 34l22 12 17-32m91-12q16 1 26 27l-22 18-18-29" fill="#6d426e"/>
</g>
""" % [bob, outfit, face]

static func blackout(canvas, ai, t: float) -> void:
	var center: Vector2 = ai.target
	var radius: float = ai.radius
	var darkness := Color("100d23ea")
	for i in 72:
		var a := Vector2.from_angle(i * TAU / 72)
		var b := Vector2.from_angle((i + 1) * TAU / 72)
		canvas.draw_colored_polygon(PackedVector2Array([center + a * radius, center + a * 6500, center + b * 6500, center + b * radius]), darkness)
	canvas.draw_circle(center, radius, Color(CREAM, 0.11))
	canvas.draw_arc(center, radius, 0, TAU, 72, CREAM, 6, true)
	canvas.draw_arc(center, radius - 10, t * 2, t * 2 + PI * 0.55, 30, MINT, 3, true)
	canvas.word("在光圈内摆 Pose", center + Vector2(0, -radius + 23), 18, CREAM, 5)

static func decoy(canvas, foe, t: float) -> void:
	var p: Vector2 = foe.pos
	canvas.shadow(p + Vector2(0, 24), 33, 8)
	canvas.draw_arc(p, 38, -PI / 2, 3 * PI / 2, 40, Color(VIOLET, 0.68), 3, true)
	canvas.pose("king", t, p, 111, foe.aim.x < 0, 0.06 * sin(t * 8), Color("e6a0ffb8"))
	canvas.word("分身", p + Vector2(0, 34), 15, VIOLET, 4)

static func _shatter(canvas, p: Vector2, remaining: float, hue: Color) -> void:
	for i in 8:
		var d := Vector2.from_angle(i * TAU / 8 + 0.6)
		var cross := d.orthogonal()
		var at := p + d * (33 + (1 - remaining) * 130)
		canvas.draw_colored_polygon(PackedVector2Array([at + cross * 8, at + d * 23, at - cross * 8, at - d * 12]), Color(hue, remaining))
	canvas.draw_arc(p, 25 + (1 - remaining) * 92, 0, TAU, 64, Color(CREAM, remaining), 4, true)

static func _king_fx(canvas, ai, p: Vector2, remaining: float, t: float) -> void:
	if ai.attack == &"mask_break":
		_shatter(canvas, p - Vector2(0, 34), remaining, VIOLET)
		canvas.word("我只是研究对手！", p - Vector2(0, 96), 20, CREAM, 5)
	if ai.shield_time > 0 and ai.shield_hp > 0:
		var shield := PackedVector2Array()
		for i in 7:
			shield.append(p + Vector2.from_angle(i * TAU / 6 - PI * 0.5) * 76)
		canvas.draw_colored_polygon(PackedVector2Array(shield.slice(0, 6)), Color(CREAM, 0.13))
		canvas.draw_polyline(shield, CREAM, 6, true)
		for i in 6:
			canvas.glint(shield[i], 12 + 5 * sin(t * 6 + i), CREAM, t * 3)
		canvas.word("资本护盾", p + Vector2(0, 54), 17, CREAM, 5)

static func king_farewell(canvas, p: Vector2, t: float, won: bool) -> void:
	canvas.pose("king_fan", t, p + Vector2(113, 4), 174, true)
	var sign_at := p + Vector2(90, -54)
	canvas.draw_line(sign_at + Vector2(0, 9), sign_at + Vector2(0, 60), CREAM, 7, true)
	canvas.rounded(Rect2(sign_at - Vector2(48, 18), Vector2(96, 36)), 9, Color("6b386e"), 3, MINT)
	canvas.word("真香" if won else "明天再黑", sign_at, 20, CREAM, 4)
	for i in 4:
		canvas.glint(sign_at + Vector2.from_angle(t * 0.8 + i * TAU / 4) * 57, 8, MINT)