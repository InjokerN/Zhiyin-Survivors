extends RefCounted

const K = preload("res://scripts/enemy_catalog.gd").Kind
const WINDUP := 0.86
const RADIUS := {K.MINE:86.0, K.MAGNETAR:205.0, K.GONG:172.0}
const RANGE_LIMIT := {K.PINWHEEL:380, K.SCISSORS:450, K.SKIPPER:265, K.MINE:470,
	K.MAGNETAR:195, K.SPLITSHOT:480, K.FROST_RAIL:410, K.GONG:160}

static func advance(g, e, dir: Vector2, d: float, walk: float, dt: float) -> void:
	var inside: Vector2 = e.pos.clamp(g.PLAY_MIN, g.PLAY_MAX)
	if e.pos != inside and e.rush <= 0:
		e.pos = e.pos.move_toward(inside, walk)
		return
	if e.kind == K.WEAVER:
		e.pos += dir.rotated(0.98 * sin(e.age * 6.5 + e.phase) if d > 65 else 0.0) * walk
		return
	if e.kind in [K.PATCHER, K.FERRY, K.MARSHAL]:
		_support(g, e, dir, walk)
		return
	if e.rush > 0:
		e.rush -= dt
		if e.rush <= 0:
			_release(g, e)
			e.timer = 3.4 if e.kind != K.SKIPPER else 2.0
	elif e.timer <= 0 and d <= RANGE_LIMIT[e.kind]:
		e.rush = WINDUP
		e.aim = g.player if e.kind in [K.MINE,K.FROST_RAIL] else dir
	elif e.kind in [K.GONG,K.MAGNETAR,K.SKIPPER] or d > 310:
		e.pos += dir * walk
	else:
		e.pos = (e.pos + dir.orthogonal() * walk * (1 if sin(e.phase)>0 else -1)).clamp(g.PLAY_MIN,g.PLAY_MAX)

static func _support(g, e, dir: Vector2, walk: float) -> void:
	var ally = null
	for other in g.enemies:
		if other == e or other == g.boss or other.converted or other.undercover or other.life <= 0: continue
		if e.pos.distance_squared_to(other.pos) > 225.0 * 225.0: continue
		if e.kind == K.PATCHER:
			if other.life == other.max_life: continue
			if ally and other.life * ally.max_life >= ally.life * other.max_life: continue
		elif e.kind == K.MARSHAL:
			if other.kind not in g.RANGED_ATTACKERS or (ally and ally.life >= other.life): continue
		elif ally and other.speed >= ally.speed: continue
		ally = other
	if ally and e.timer <= 0:
		e.timer = 3.8
		match e.kind:
			K.PATCHER:
				ally.life = mini(ally.max_life, ally.life + roundi(ally.max_life * 0.18))
				ally.burn = 0.0
				ally.frozen = 0.0
			K.FERRY:
				ally.drum_boost_left = 2.2
				ally.timer = maxf(0.0, ally.timer - 1.2)
			K.MARSHAL:
				ally.barrier = true
		g._fx("bolt", e.pos, ally.pos, 0, "74ffc6", 0.32)
	if ally and e.kind == K.MARSHAL:
		e.pos = e.pos.move_toward(ally.pos.move_toward(g.player, 85.0), walk)
	else:
		e.pos += dir * walk

static func _release(g, e) -> void:
	match e.kind:
		K.PINWHEEL, K.SCISSORS, K.SPLITSHOT:
			for angle in _angles(e.kind):
				var axis: Vector2 = e.aim.rotated(angle)
				var origin: Vector2 = e.pos
				if e.kind == K.SCISSORS:
					origin = (e.pos + e.aim.orthogonal() * angle * 60.0).clamp(g.PLAY_MIN,g.PLAY_MAX)
					axis = origin.direction_to(e.pos + e.aim * 240.0)
				g._fire(g.ENEMY_PEA_ID, origin, axis)
				g.shots.back().dmg = e.atk
				if e.kind == K.SPLITSHOT: g.shots.back().velocity *= 1.0 + 0.32 * angle
		K.SKIPPER:
			e.pos = (e.pos + e.aim * 145.0).clamp(g.PLAY_MIN,g.PLAY_MAX)
			g._fx("ring",e.pos,e.pos,45,"ff87b0")
		K.FROST_RAIL:
			for p in _rail(g,e): g.ice_fields.append({"p":p, "left":2.8})
		K.MAGNETAR:
			if g.player.distance_to(e.pos) <= RADIUS[e.kind] and g.dash_left <= 0 and g.hype.pose_left <= 0:
				g.player = g.player.move_toward(e.pos, 48.0)
			g._fx("ring",e.pos,e.pos,RADIUS[e.kind],"dd96ff")
		K.MINE, K.GONG:
			var center: Vector2 = e.aim if e.kind == K.MINE else e.pos
			var d: float = g.player.distance_to(center)
			g._fx("ring",center,center,RADIUS[e.kind],"ff6547")
			if d <= RADIUS[e.kind] and (e.kind == K.MINE or d >= 75.0): g._hurt(e.atk)

static func _angles(kind: int) -> Array:
	if kind == K.SCISSORS: return [-1.0,1.0]
	if kind == K.SPLITSHOT: return [-0.38,0.0,0.38]
	return [0.0,PI/2,PI,-PI/2]

static func _rail(g,e) -> Array:
	var side: Vector2 = e.pos.direction_to(e.aim).orthogonal() * 82.0
	return [e.aim,(e.aim-side).clamp(g.PLAY_MIN,g.PLAY_MAX),(e.aim+side).clamp(g.PLAY_MIN,g.PLAY_MAX)]

static func warning(view,e) -> void:
	var ink := Color("ff493d")
	var t := 1.0 - float(e.rush)/WINDUP
	if e.kind in RADIUS:
		var p: Vector2 = e.aim if e.kind == K.MINE else e.pos
		var r: float = RADIUS[e.kind]
		var inner := 75.0 if e.kind == K.GONG else 0.0
		view.draw_arc(p,(r+inner)*0.5,0,TAU,64,Color("ff42302e"),r-inner,true)
		if inner > 0: view.draw_arc(p,inner,0,TAU,48,ink,2,true)
		view.draw_arc(p,r,0,TAU,64,ink,3,true)
		view.draw_arc(p,r,-PI/2,-PI/2+TAU*t,64,Color("fff5b2"),4,true)
	elif e.kind == K.FROST_RAIL:
		for p in _rail(view.game,e): view.draw_arc(p,45,0,TAU,32,Color("83eeff"),3,true)
	elif e.kind == K.SKIPPER:
		view.draw_line(e.pos,e.pos+e.aim*145,ink,4,true)
	else:
		for angle in _angles(e.kind):
			var origin: Vector2 = e.pos
			var end: Vector2 = e.pos+e.aim.rotated(angle)*240.0
			if e.kind == K.SCISSORS:
				origin += e.aim.orthogonal() * angle * 60
				end = e.pos+e.aim*240.0
			view.draw_line(origin,end,Color("ff473493"),2.0+t*2,true)
