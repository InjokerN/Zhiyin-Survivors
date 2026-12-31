extends RefCounted

const AWAKEN_AT := 150.0
const AWAKEN_DURATION := 12.0
const EVENTS := {
	&"awake": ["两年半觉醒", "攻速提升，攻击追加弹射篮球", 12.0, 0],
	&"bus": ["两年半应援大巴", "拾取沿途爱心玉米回血", 6.0, 8],
	&"rescue": ["粉丝接机救援", "接触粉丝回血，黑子被晕", 5.0, 9],
	&"viral": ["热搜爆了", "精英率、掉落和热度翻倍", 15.0, 8],
	&"shoulder": ["铁山靠日", "冲刺加快，撞墙眩晕", 12.0, 9],
	&"corn": ["玉米雨·真香", "拾取周围洒落的玉米", 8.0, 12],
	&"echo": ["全场大合唱", "歌声驱散围攻的黑子", 8.0, 11],
	&"blackout": ["舞台停电", "灯光熄灭，注意攻击预警", 8.0, 8],
	&"mini": ["迷你练习生", "缩小身形，跑得更快", 10.0, 11],
	&"storm": ["篮球风暴", "增援篮球持续弹射", 9.0, 9],
	&"airdrop": ["应援空投", "落点领取玉米与回血", 8.0, 10],
	&"whistle": ["黑哨吹哨", "冲刺暂停，跑速提升", 7.0, 9],
	&"golden_hour": ["黄金档期", "暴击倍率飙升，火力全开", 10.0, 8],
	&"fan_rush": ["应援狂潮", "全武攻速大增，黑转粉飙升", 8.0, 8],
	&"tax_raid": ["黑粉查税", "黑子减速，攻击持续爆玉米", 9.0, 8],
	&"meteor_show": ["热搜陨石雨", "天降烈焰陨石砸爆敌群", 8.0, 8],
	&"iron_wall": ["铁壁护体日", "我方防御大幅提升并触发反伤", 10.0, 9],
	&"flash_sale": ["限时大甩卖", "击杀额外爆玉米，本关收官更肥", 10.0, 9],
	&"crit_fever": ["全网爆梗潮", "全武器暴击率飙升 +45%", 9.0, 9],
	&"gravity_flip": ["引力反转", "敌群大减速且击退翻倍", 8.0, 9],
	&"spotlight_boom": ["双倍追光", "聚光灯扩宽且热度翻倍", 10.0, 9],
	&"shield_rain": ["应援护盾雨", "立获护盾，四周洒下回血玉米", 8.0, 9],
	&"overclock": ["鬼畜二倍速", "全武攻速大增、冲刺冷却减半", 9.0, 9],
	&"fan_parade": ["铁粉大游行", "友方粉丝穿梭撞晕黑子并回血", 8.0, 9],
	&"mute": ["静音彩排", "每秒消除身边敌弹，成功清弹加热度", 8.0, 9],
	&"collect": ["散场收票", "全场玉米自动飞向你", 7.0, 8],
	&"encore": ["返场倒数", "每两秒刷新冲刺，缩短武器冷却", 8.0, 9],
	&"checkin": ["巡演打卡", "跑进金圈领玉米，每圈一次", 10.0, 9],
	&"thaw": ["冰火彩排", "交替冻结和点燃周围敌人", 9.0, 8],
	&"crack": ["滤镜碎了", "周期击碎附近敌盾，附加易伤", 8.0, 9],
	&"relay": ["荧光接力", "电光在敌群间跳跃，逐跳增伤", 9.0, 8],
	&"hotpot_boil": ["红油沸腾夜", "周围敌人持续被红油点燃", 9.0, 8],
	&"dj_drop": ["电音狂欢节", "全武攻速与暴击率大增", 9.0, 9],
	&"holo_sweep": ["全网清朗行动", "周期消除敌弹并击碎敌盾", 8.0, 8],
	&"corn_jackpot": ["玉米头奖雨", "双倍掉落并洒落金玉米", 8.0, 10],
	&"shield_relay": ["场务护盾接力", "立获 1 层护盾并强化防御", 9.0, 9],
	&"crit_spotlight": ["闪光暴击秀", "暴击倍率与聚光灯范围提升", 9.0, 8],
	&"speed_runway": ["极速T台秀", "移速大增且冲刺冷却减半", 9.0, 9],
	&"frost_breeze": ["冷气全开", "敌群减速且周期冻结周围敌人", 8.0, 8],
	&"summon_encore": ["应援返场潮", "全武冷却缩减且黑转粉飙升", 8.0, 8],
}

var active: StringName = &""
var left := 0.0
var duration := 0.0
var combat_time := 0.0
var zones: Array[Dictionary] = []
var serial := 0
var random_count := 0
var awake_triggered := false
var awake_saved := 0.0
var random_due := 18.0
var pulse_left := 0.0
var pool: Array[StringName] = []
var choose_rng := RandomNumberGenerator.new()
var effect_rng := RandomNumberGenerator.new()

func title() -> String:
	return "" if active == &"" else EVENTS[active][0]

func description() -> String:
	return "" if active == &"" else EVENTS[active][1]

func seed_run(seed_value: int) -> void:
	choose_rng.seed = seed_value ^ 0x1A46C50
	effect_rng.seed = seed_value ^ 0x32B9F42
	_refill_pool()

func clear_stage(_game) -> void:
	if active == &"awake": awake_saved = left
	elif active != &"": random_due -= left
	_clear_event()

func _clear_event() -> void:
	active = &""
	left = 0.0
	duration = 0.0
	pulse_left = 0.0
	zones.clear()

func start(game, id: StringName) -> bool:
	if not EVENTS.has(id) or active != &"" or (id == &"awake" and awake_triggered): return false
	_clear_event()
	active = id
	duration = float(EVENTS[id][2])
	left = duration
	serial += 1
	if id == &"awake":
		awake_triggered = true
		awake_saved = 0.0
	else:
		random_count += 1
	random_due = combat_time + duration + choose_rng.randf_range(15.0, 24.0)
	match id:
		&"bus":
			var y := clampf(game.player.y, game.PLAY_MIN.y + 62.0, game.PLAY_MAX.y - 62.0)
			var entrance := Vector2(game.PLAY_MIN.x - 100, y)
			var exit := Vector2(game.PLAY_MAX.x + 100, y)
			if effect_rng.randi_range(0, 1): _zone(id, exit, entrance, 4.7, 76.0)
			else: _zone(id, entrance, exit, 4.7, 76.0)
			pulse_left = 0.32
		&"rescue":
			var hero: Vector2 = game.player
			var gates := [Vector2(game.PLAY_MIN.x - 20, hero.y), Vector2(game.PLAY_MAX.x + 20, hero.y),
				Vector2(hero.x, game.PLAY_MIN.y - 20), Vector2(hero.x, game.PLAY_MAX.y + 20)]
			for i in gates.size():
				_zone(id, gates[i], hero, 2.45 + i * 0.13, 48.0)
				zones.back().healed = false
		&"airdrop":
			var at := _nearby(game, game.player, 85.0, 160.0)
			_zone(id, at, at, 2.0, 76.0)
		&"blackout":
			_zone(id, game.player, game.player, duration, 245.0)
		&"shield_rain":
			var shields: int = game.shield_charges
			game.shield_charges = mini(game.max_shield_charges() + 2, game.shield_charges + 2)
			game.reward_pulse("79eaff","护盾 +%d"%(game.shield_charges-shields))
			pulse_left = 0.8
		&"fan_parade":
			pulse_left = 0.2
		&"shield_relay":
			var s_before: int = game.shield_charges
			game.shield_charges = mini(game.max_shield_charges() + 1, game.shield_charges + 1)
			game.reward_pulse("79eaff", "护盾 +%d" % (game.shield_charges - s_before))
			pulse_left = 1.0
		&"hotpot_boil", &"holo_sweep", &"corn_jackpot", &"frost_breeze":
			pulse_left = 0.9
	game.hype.push_topic("#练习时长两年半#" if id == &"awake" else "#" + title() + "#", game)
	if game.graphics and game.has_signal("event_started"): game.emit_signal("event_started", id)
	return true

func step(game, dt: float) -> void:
	combat_time += dt
	if not awake_triggered and combat_time + 0.00001 >= AWAKEN_AT:
		_clear_event()
		if game.elapsed + dt + 0.00001 >= game.StageCfg.stage_duration(game.stage):
			# The fourth shop opens on this tick. Save the reveal for the next battle.
			awake_triggered = true
			awake_saved = AWAKEN_DURATION
		else:
			start(game, &"awake")
		return
	if active == &"":
		if awake_saved > 0:
			var remaining := awake_saved
			awake_triggered = false
			start(game, &"awake")
			left = remaining
			return
		elif combat_time + 0.00001 >= random_due and game.StageCfg.stage_duration(game.stage) - game.elapsed >= 5.0:
			start(game, _pick(game.hype.has_spot))
			return
		else:
			return
	var portion := minf(dt, left)
	left -= portion
	pulse_left -= portion
	_step_zones(game, portion)
	match active:
		&"collect":
			for drop in game.drops:
				drop.pos = drop.pos.move_toward(game.player, portion * 820.0)
		&"mute", &"encore", &"checkin", &"thaw", &"crack", &"relay", &"hotpot_boil", &"holo_sweep", &"corn_jackpot", &"frost_breeze":
			if pulse_left <= 0.0:
				pulse_left += _tour_pulse(game)
		&"corn":
			if pulse_left <= 0:
				pulse_left += 1.1
				var at := _nearby(game, game.player, 24.0, 132.0)
				_drop(game, at, 2)
				_zone(active, at, at, 0.72, 42.0)
		&"echo":
			if pulse_left <= 0:
				pulse_left += 1.7
				_zone(active, game.player, game.player, 0.75, 295.0)
				for foe in game.enemies:
					if not foe.undercover and foe != game.boss and foe.pos.distance_to(game.player) <= 295.0:
						foe.frozen = maxf(foe.frozen, 0.75)
		&"storm":
			if pulse_left <= 0:
				pulse_left += 0.85
				var at := _nearby(game, game.player, 70.0, 160.0)
				var foe = game._nearest(at, 910.0)
				if foe:
					game._event_basketball(at, foe.pos)
					_zone(active, at, foe.pos, 0.60, 35.0)
		&"meteor_show":
			if pulse_left <= 0:
				pulse_left += 0.90
				var foe = game._nearest(game.player, 680.0)
				var at: Vector2 = foe.pos if foe else _nearby(game, game.player, 90.0, 260.0)
				_zone(active, at, at, 0.65, 96.0)
				for e in game.enemies.duplicate():
					if e.undercover or e.converted or e.life <= 0: continue
					if e.pos.distance_to(at) <= 96.0 + e.radius():
						if e != game.boss: game.apply_stun(e, 0.55)
						game._apply_damage(e, -1, maxi(1, roundi(26.0 * game.power())), false, 24.0, false)
		&"shield_rain":
			if pulse_left <= 0:
				pulse_left += 1.45
				var at := _nearby(game, game.player, 35.0, 140.0)
				_drop(game, at, 2, true)
				_zone(&"corn", at, at, 0.70, 42.0)
		&"fan_parade":
			if pulse_left <= 0:
				pulse_left += 2.2
				var hero: Vector2 = game.player
				var left_p := Vector2(game.PLAY_MIN.x - 20, clampf(hero.y + effect_rng.randf_range(-120, 120), game.PLAY_MIN.y + 50, game.PLAY_MAX.y - 50))
				var right_p := Vector2(game.PLAY_MAX.x + 20, left_p.y)
				_zone(&"rescue", left_p, right_p, 2.3, 54.0)
				zones.back().healed = false
	if left <= 0.00001: _clear_event()

func _tour_pulse(game) -> float:
	match active:
		&"mute":
			var removed := 0
			for i in range(game.shots.size()-1,-1,-1):
				var shot = game.shots[i]
				if shot.id == game.ENEMY_PEA_ID and shot.pos.distance_to(game.player) <= 240.0:
					game.shots.remove_at(i)
					removed += 1
			if removed > 0: game.hype.add_heat(mini(8,removed*2),game)
			game._fx("ring",game.player,game.player,240,"8affee",0.42)
			return 1.0
		&"encore":
			game.dash_cd = 0.0
			for id in game.WEAPON_IDS:
				if game.gear[id]: game.cds[id] = maxf(0.0,game.cds[id]-0.55)
			game._fx("ring",game.player,game.player,96,"ffcb73",0.4)
			return 2.0
		&"checkin":
			var p := _nearby(game,game.player,135,255)
			_zone(active,p,p,2.45,58.0)
			return 2.5
		&"relay":
			var visited := []
			var at: Vector2 = game.player
			for i in 5:
				var foe = game._nearest(at,430 if i==0 else 230,false,visited)
				if not foe: break
				visited.append(foe)
				game._fx("bolt",at,foe.pos,0,"baff51",0.35)
				at = foe.pos
				game._apply_damage(foe,-1,roundi((15+6*i)*game.power()),false,0.0,false)
			return 1.5
		&"hotpot_boil":
			game._fx("ring",game.player,game.player,280,"ff6b35",0.45)
			for foe in game.enemies:
				if foe.undercover or foe.converted or foe.pos.distance_to(game.player)>280: continue
				foe.burn = maxf(foe.burn,2.2)
				foe.burn_source = -1
			return 1.4
		&"holo_sweep":
			for i in range(game.shots.size()-1,-1,-1):
				if game.shots[i].id == game.ENEMY_PEA_ID and game.shots[i].pos.distance_to(game.player) <= 280.0:
					game.shots.remove_at(i)
			for foe in game.enemies:
				if not foe.undercover and not foe.converted and foe.pos.distance_to(game.player)<=280.0:
					foe.barrier = false
					foe.fragile = maxf(foe.fragile,1.5)
			game._fx("ring",game.player,game.player,280,"8affee",0.45)
			return 1.5
		&"corn_jackpot":
			var at := _nearby(game,game.player,30.0,150.0)
			_drop(game,at,3)
			_zone(&"corn",at,at,0.75,44.0)
			return 1.2
		&"frost_breeze":
			game._fx("ring",game.player,game.player,280,"91edff",0.45)
			for foe in game.enemies:
				if not foe.undercover and foe != game.boss and foe.pos.distance_to(game.player)<=280.0:
					foe.frozen = maxf(foe.frozen,0.9)
			return 1.6
	var frost := int(round((duration-left)/1.5)) % 2 == 0
	var tint := "ff85ed" if active == &"crack" else ("91edff" if frost else "ff813e")
	game._fx("ring",game.player,game.player,300,tint,0.5)
	for foe in game.enemies:
		if foe.undercover or foe.converted or foe.pos.distance_to(game.player)>300: continue
		if active == &"crack":
			foe.barrier = false
			foe.aura_cd = maxf(foe.aura_cd,2.0)
			foe.fragile = maxf(foe.fragile,2.0)
		elif frost:
			if foe != game.boss: foe.frozen = maxf(foe.frozen,0.8)
		else:
			foe.burn = maxf(foe.burn,2.0)
			foe.burn_source = -1
	return 2.0 if active == &"crack" else 1.5

func _refill_pool() -> void:
	pool.clear()
	for id in EVENTS:
		if int(EVENTS[id][3]) > 0: pool.append(id)

func _pick(has_spot := true) -> StringName:
	if pool.is_empty() or (not has_spot and pool.size() == 1 and pool[0] == &"spotlight_boom"):
		_refill_pool()
	var total := 0
	for id in pool:
		if has_spot or id != &"spotlight_boom": total += int(EVENTS[id][3])
	var roll := choose_rng.randi_range(1, total)
	for id in pool:
		if not has_spot and id == &"spotlight_boom": continue
		roll -= int(EVENTS[id][3])
		if roll <= 0:
			pool.erase(id)
			return id
	return &"corn"

func _zone(id: StringName, at: Vector2, to: Vector2, seconds: float, radius: float) -> void:
	zones.append({"kind": id, "p": at, "origin": at, "target": to, "left": seconds,
		"duration": seconds, "radius": radius, "hit": []})

func _step_zones(game, dt: float) -> void:
	for i in range(zones.size() - 1, -1, -1):
		var zone := zones[i]
		var before: Vector2 = zone.p
		zone.left = maxf(0.0, zone.left - dt)
		match zone.kind:
			&"checkin":
				if game.player.distance_to(zone.p) <= zone.radius:
					var got: int = game.income(9,false)
					game.reward_pulse("ffde73","打卡 · 玉米 +%d"%got)
					zone.left = 0.0
			&"bus", &"rescue":
				zone.p = zone.origin.lerp(zone.target, 1.0 - zone.left / zone.duration)
				_sweep(game, zone, before)
				if zone.kind == &"bus" and pulse_left <= 0:
					pulse_left += 0.44
					var at: Vector2 = zone.p.clamp(game.PLAY_MIN, game.PLAY_MAX)
					_drop(game, at, 1, true)
			&"airdrop":
				if zone.left <= 0.00001:
					_drop(game, zone.p, 7)
					if game.player.distance_to(zone.p) <= float(zone.radius) + game.hero_radius():
						var old_hp: int = game.hp
						game.hp = mini(game.hp + 30, game.max_hp())
						game.reward_pulse("80ffbc","空投 · 生命 +%d"%(game.hp-old_hp) if game.hp>old_hp else "空投 · 生命已满")
						if game.graphics: game.bonus_taken.emit()
			&"blackout":
				zone.p = game.player
		if zone.left <= 0.00001: zones.remove_at(i)

func _sweep(game, zone: Dictionary, before: Vector2) -> void:
	var at: Vector2 = zone.p
	for foe in game.enemies.duplicate():
		if foe == game.boss or zone.hit.has(foe) or foe.get("undercover"): continue
		if _distance_to_segment(foe.pos, before, at) > float(zone.radius) + foe.radius(): continue
		zone.hit.append(foe)
		if zone.kind == &"bus":
			foe.barrier = false
			game._apply_damage(foe, -1, foe.life, false, 0.0, false)
		else:
			foe.frozen = maxf(foe.frozen, 1.25)
	if zone.kind == &"rescue" and not zone.healed and _distance_to_segment(game.player, before, at) <= float(zone.radius) + game.hero_radius():
		zone.healed = true
		var old_hp: int = game.hp
		var old_heat := roundi(game.hype.heat)
		game.hp = mini(game.max_hp(), game.hp + 20)
		game.hype.add_heat(10.0, game)
		game.reward_pulse("78ffd7","生命 +%d   热度 +%d"%[game.hp-old_hp,roundi(game.hype.heat)-old_heat])
		if game.graphics: game.bonus_taken.emit()

func _distance_to_segment(point: Vector2, from: Vector2, to: Vector2) -> float:
	var near := from if from.is_equal_approx(to) else Geometry2D.get_closest_point_to_segment(point, from, to)
	return point.distance_to(near)

func _drop(game, at: Vector2, amount: int, heal := false) -> void:
	var corn = game.Kernel.new()
	corn.pos = at if game.props.free_at(at,18.0) else _nearby(game,at,30,115)
	corn.amount = amount
	corn.heal = heal
	game.drops.append(corn)

func _nearby(game, at: Vector2, minimum: float, maximum: float) -> Vector2:
	for trial in 20:
		var offset := Vector2.from_angle(effect_rng.randf_range(0.0, TAU)) * effect_rng.randf_range(minimum, maximum)
		var p := (at + offset).clamp(game.PLAY_MIN, game.PLAY_MAX)
		if game.props.free_at(p,28.0): return p
	return at.clamp(game.PLAY_MIN, game.PLAY_MAX)

func on_attack(game) -> void:
	if active != &"awake": return
	var foe = game._nearest(game.player, 810.0)
	if foe: game._event_basketball(game.player, foe.pos)

func attack_rate() -> float:
	if active == &"awake": return 1.75
	if active == &"overclock": return 1.45
	if active == &"fan_rush": return 1.35
	if active == &"dj_drop": return 1.35
	if active == &"summon_encore": return 1.25
	return 1.0

func crit_bonus_mult() -> float:
	if active == &"golden_hour": return 0.80
	return 0.60 if active == &"crit_spotlight" else 0.0

func crit_rate_bonus() -> float:
	if active == &"crit_fever": return 0.45
	return 0.25 if active == &"dj_drop" else 0.0

func defense_bonus() -> int:
	if active == &"iron_wall": return 12
	return 8 if active == &"shield_relay" else 0

func spotlight_mult() -> float:
	return 1.50 if active in [&"spotlight_boom", &"crit_spotlight"] else 1.0

func convert_bonus() -> float:
	return 0.25 if active in [&"fan_rush", &"summon_encore"] else 0.0

func enemy_speed_factor() -> float:
	if active == &"gravity_flip": return 0.65
	if active == &"frost_breeze": return 0.72
	return 0.75 if active == &"tax_raid" else 1.0

func tax_drop_active() -> bool:
	return active in [&"tax_raid", &"flash_sale"]

func dash_cooldown_factor() -> float:
	return 0.5 if active in [&"shoulder", &"overclock", &"speed_runway"] else 1.0

func enemy_dash_factor() -> float:
	return dash_cooldown_factor()

func force_factor() -> float:
	return 2.0 if active in [&"shoulder", &"gravity_flip"] else 1.0

func elite_factor() -> float:
	return 2.0 if active == &"viral" else 1.0

func corn_factor() -> int:
	return 2 if active in [&"viral", &"flash_sale", &"corn_jackpot"] else 1

func heat_factor() -> float:
	return 2.0 if active in [&"viral", &"spotlight_boom"] else 1.0

func hero_size_factor() -> float:
	return 0.65 if active == &"mini" else 1.0

func move_factor() -> float:
	return 1.18 if active in [&"mini", &"whistle", &"speed_runway"] else 1.0

func can_dash() -> bool:
	return active != &"whistle"

func wall_stun() -> float:
	return 0.6 if active == &"shoulder" else 0.0
