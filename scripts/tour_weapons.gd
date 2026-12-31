extends RefCounted

const C = preload("res://scripts/gear_catalog.gd")
const I = C.Item

static func eligible(g,e) -> bool:
	return e.life > 0 and not e.undercover_revealed and not e.converted and not (g.guard and g.guard.is_airborne(e))

static func cast(g,id:int) -> bool:
	var p: Vector2 = g.player
	var r: float = g.reach(id)
	var evo: bool = g.evolved.has(id)
	var target = g.weapon_target(p,r,id in [I.ANCHOR,I.LANTERN])
	if not target: return false
	var at: Vector2 = target.pos
	var dir := p.direction_to(at)
	if dir.is_zero_approx(): dir = Vector2.RIGHT
	match id:
		I.BATON, I.RIBBON, I.VACUUM, I.CYMBAL:
			_close(g,id,p,dir,r,evo)
		I.CUE, I.RAIL, I.PRISM_LIGHT, I.POLE:
			_lines(g,id,p,at,dir,r,evo)
		I.KITE, I.LANTERN, I.FAN_MAIL:
			_flock(g,id,p,r,evo)
		I.SNOWGLOBE, I.FIRECRACKER, I.ANCHOR:
			_blast(g,id,at,1.0,evo)
			if id == I.FIRECRACKER and evo:
				for side in [-1,1]:
					_blast(g,id,at + dir.orthogonal()*88*side,0.62,true)
		I.CONDUCTOR:
			var visited := []
			var src := p
			for i in (7 if evo else 4):
				if not target: break
				visited.append(target)
				var dest: Vector2 = target.pos
				g._fx("bolt",src,dest,0,"d4ff77",0.28)
				g._damage(target,id,0,1.0+i*0.17 if evo else (1.0 if i==0 else 0.74),true,src)
				src = dest
				target = g.weapon_target(src,205.0*g.scale_factor(),false,visited)
		I.STAMP:
			var execute: bool = target.life*10 <= target.max_life*(7 if evo else 5)
			g._fx("ring",at,at,48,"ffd161")
			g._damage(target,id,9,2.0 if execute else 1.0)
			if evo and target.obstacle_radius==0 and target.life <= 0: g.income(2,false)
		I.TICKER:
			var seen := []
			for i in (2 if evo else 1):
				target = g.weapon_target(p,r,false,seen)
				if not target: break
				seen.append(target)
				g._fx("bolt",p,target.pos,0,"ffcf47")
				g._damage(target,id,0,1.0 + mini(5,g.money/20)*(0.20 if evo else 0.10))
		I.ROSE_SHEARS:
			# One hit per target even where several blades intersect.
			var axes := 4 if evo else 2
			var inner := r*0.5
			for i in axes:
				var edge := dir.rotated(i*PI/axes)*r
				g._fx("shears",p-edge,p+edge,inner,"ff447b" if evo else "ff89ac",0.29)
			for e in g.weapon_targets():
				if not eligible(g,e): continue
				var delta: Vector2 = e.pos-p
				var distance := delta.length()
				if distance>r+e.radius(): continue
				var close := distance<=inner
				var angle := absf(wrapf(dir.angle_to(delta),-PI/(2*axes),PI/(2*axes)))
				if close or distance*sin(angle)<=r*0.19+e.radius():
					g._damage(e,id,12,1.5 if close else 1.0,true,p,evo and close)
		I.LIGHTNING:
			var best := INF
			for e in g.enemies:
				if not eligible(g,e) or e.cloak>0 or (e!=g.boss and e.affix==0): continue
				var dist := p.distance_to(e.pos)
				if dist <= r and dist < best:
					target = e
					best = dist
			at = target.pos
			g._fx("bolt",at-Vector2(0,390),at,0,"80eeff",0.35)
			g._damage(target,id,0,1.6 if target==g.boss or target.affix!=0 else 1.0,true,p,evo)
			if evo:
				g._fx("ring",at,at,110,"91edff")
				for e in g.weapon_targets():
					if e!=target and eligible(g,e) and at.distance_to(e.pos)<=110+e.radius():
						g._damage(e,id,0,0.75,true,at)
		_: return false
	return true

static func _close(g,id:int,p:Vector2,dir:Vector2,r:float,evo:bool) -> void:
	var cleared := 0
	if id == I.CYMBAL:
		var shield := r * (1.6 if evo else 1.0)
		for j in range(g.shots.size()-1,-1,-1):
			if g.shots[j].id==g.ENEMY_PEA_ID and p.distance_to(g.shots[j].pos)<=shield:
				g.shots.remove_at(j)
				cleared += 1
		if cleared: g.hype.on_deflect(g)
		g._fx("ring",p,p,shield,"ffe593")
	elif id == I.RIBBON or (id == I.BATON and not evo):
		for i in ((4 if evo else 2) if id==I.RIBBON else 1):
			g._fx("arc",p,p+dir.rotated(i*TAU/(4 if evo else 2)),r,"ff83bc")
	else:
		g._fx("ring",p,p,r,"86ffc8")
	for e in g.weapon_targets():
		if not eligible(g,e): continue
		var d := p.distance_to(e.pos)
		if d > r + e.radius(): continue
		var dot := dir.dot(p.direction_to(e.pos))
		match id:
			I.BATON:
				if not evo and dot < 0.25 and d>1: continue
				g._damage(e,id,7)
				if d<=105 and eligible(g,e): g._damage(e,id,18,1.0 if evo else 0.5)
			I.RIBBON:
				if not evo and absf(dot)<0.60 and d>1: continue
				e.fragile = maxf(e.fragile,2.4 if evo else 1.5)
				g._damage(e,id,12,1.35 if evo else 1.0)
			I.VACUUM:
				if e!=g.boss and e.obstacle_radius==0 and d>72: e.pos = e.pos.move_toward(p,minf(d-72,88 if evo else 44))
				var close := p.distance_to(e.pos)<=112
				g._damage(e,id,0,1.55 if close else 1.0)
				if evo and close and eligible(g,e): g._damage(e,id,22,0.80)
			I.CYMBAL:
				g._damage(e,id,34,1.0+0.20*mini(cleared,5),true,p,evo and cleared>0)

static func _lines(g,id:int,p:Vector2,at:Vector2,dir:Vector2,r:float,evo:bool) -> void:
	var n := (5 if evo else 3) if id==I.PRISM_LIGHT else (2 if id==I.RAIL and evo else 1)
	for i in n:
		var start := p
		var end := p+dir*r
		var width := 17.0
		var tint := "ffbf59"
		if id == I.CUE:
			width = 48.0 if evo else 22.0
			tint = "ff7181"
		elif id == I.RAIL:
			var arm: Vector2 = (dir.orthogonal() if i==0 else dir)*r*0.56
			start = at-arm
			end = at+arm
			tint = "6deeff"
		elif id == I.PRISM_LIGHT:
			end = p + dir.rotated((i-n/2)*0.26)*r
			tint = ["ff708e","fadc44","86ffad","77efff","cf8cff"][i]
			width = 10.0
		g._fx("bolt",start,end,0,tint,0.22)
		for e in g.weapon_targets():
			if not eligible(g,e): continue
			if Geometry2D.get_closest_point_to_segment(e.pos,start,end).distance_to(e.pos)>width+e.radius(): continue
			var tip := id==I.POLE and p.distance_to(e.pos)>=r*0.65
			if id==I.CUE: e.fragile = maxf(e.fragile,3.0 if evo else 1.5)
			if id==I.RAIL: e.slow = maxf(e.slow,1.35)
			if id==I.PRISM_LIGHT and evo and i in [0,4] and e!=g.boss: e.frozen = maxf(e.frozen,0.55)
			g._damage(e,id,52 if id==I.POLE and evo else 7,1.65 if tip else 1.0,true,start,tip and evo)

static func _flock(g,id:int,p:Vector2,r:float,evo:bool) -> void:
	var seen := []
	for i in (4 if evo else 2):
		var e = g.weapon_target(p,r,id==I.LANTERN,seen)
		if not e and evo and id==I.KITE:
			seen.clear()
			e = g.weapon_target(p,r)
		if not e: break
		seen.append(e)
		var src := p + Vector2.from_angle(g.elapsed+i*2.4)*82
		var tint := "ff983e" if id==I.LANTERN else ("ff86b3" if id==I.FAN_MAIL else "89ffed")
		g._fx("ring",src,src,18,tint)
		g._fx("bolt",src,e.pos,0,tint)
		if id==I.LANTERN and evo:
			e.burn = maxf(e.burn,g.burn_duration_base())
			e.burn_source = id
		g._damage(e,id,0,0.60 if i>0 and id==I.KITE and evo else 1.0,true,src)
		if id==I.FAN_MAIL and g.can_convert(e) and g.rng.randf() < (0.40 if evo else 0.20):
			g._convert_enemy(e)

static func _blast(g,id:int,p:Vector2,scale:float,evo:bool) -> void:
	var r: float = (95.0 if evo else 73.0) * g.area_scale()
	if C.has_tag(id,C.Tag.EXPLOSIVE): r *= g.explosive_area_scale()
	r *= scale
	var tint := "88eaff" if id==I.SNOWGLOBE else ("ff7c41" if id==I.FIRECRACKER else "ffda63")
	g._fx("ring",p,p,r,tint,0.34)
	for e in g.weapon_targets():
		if not eligible(g,e) or p.distance_to(e.pos)>r+e.radius(): continue
		var mult := scale
		if id==I.ANCHOR:
			if e!=g.boss: g.apply_stun(e,0.85)
			if evo and (e==g.boss or e.affix!=0): mult *= 2
		elif id==I.SNOWGLOBE:
			if e!=g.boss: e.frozen = maxf(e.frozen,0.72)
		else:
			e.burn = maxf(e.burn,g.burn_duration_base())
			e.burn_source = id
		g._damage(e,id,9,mult,true,p)
		if evo and id==I.SNOWGLOBE and eligible(g,e): g._damage(e,id,0,0.72,true,p)
