extends "res://scripts/loadout.gd"

signal impact(at: Vector2, kind: int, amount: int, crit: bool, killed: bool)
signal hurt
signal thrown(id: int)
signal dashed
signal collected(value: int)
signal event_started(id: StringName)
signal sweeping
signal bonus_taken
const Specials = preload("res://scripts/stage_specials.gd")
var special := Specials.new()
var missed_corn := 0
signal guard_cue(phase:int)
signal pose_triggered(in_spotlight: bool)
signal hot_topic(text: String)
const Guard = preload("res://scripts/guard.gd")
const BossAI := preload("res://scripts/boss_ai.gd")
const BossEditor := preload("res://scripts/boss_editor.gd")
const BossChef := preload("res://scripts/boss_chef.gd")
const BossPaparazzi := preload("res://scripts/boss_paparazzi.gd")
const BossKing := preload("res://scripts/boss_king.gd")
const Hype := preload("res://scripts/hype_system.gd")
const Weapons := preload("res://scripts/combat_weapons.gd")
const StageCfg := preload("res://scripts/stage_config.gd")
const Loadout := preload("res://scripts/loadout.gd")
const ShopState := preload("res://scripts/shop_state.gd")
const Bounty := preload("res://scripts/bounty_system.gd")

const DURATION := StageCfg.DURATION
const STAGES := StageCfg.STAGES
const WORLD_SIZE := Vector2(2880, 1720)
const WORLD_CENTER := Vector2(1440, 860)
const PLAY_MIN := Vector2(100, 120)
const PLAY_MAX := Vector2(2780, 1600)
const Foes = preload("res://scripts/enemy_catalog.gd")
const Kind = Foes.Kind
const Affix = Foes.Affix
const HP := Foes.HP
const WALK := StageCfg.WALK
const HERO_RADIUS := 16.0
const PEA_RADIUS := 11.0
const SPEED := Foes.SPEED
const SIZE := Foes.SIZE
# Four 15-second periods. Columns follow Foes.Kind, excluding offspring.
const WAVES := StageCfg.WAVES
const PEA_CAP := 5
const ENEMY_PEA_ID := 4
const ENEMY_PEA_SPEED := 215.0
const LUNGE := 0.50

class Chick:
	var kind: int
	var pos: Vector2
	var speed: float
	var phase: float
	var life: int
	var max_life: int
	var atk := 12
	var defense := 0.0
	var obstacle_radius := 0.0
	var hits := 0
	var age := 0.0
	var rush := 0.0
	var aim := Vector2.ZERO
	var timer := 0.0
	var ring := 0.0
	var frozen:=0.0
	var slow:=0.0
	var burn:=0.0
	var burn_tick:=0.0
	var burn_source:=0
	var stun := 0.0
	var cloak := 0.0
	var stolen := 0
	var boosted := false
	var drum_boost_left := 0.0
	var affix := Affix.NONE
	var aura_cd := 0.0
	var barrier := false
	var undercover := false
	var undercover_hits := 0
	var undercover_revealed := false
	var converted := false
	var convert_fuse := 0.0
	var summoned := false
	var size_mult := 1.0
	var fragile := 0.0
	var jugg_hits := 0

	func scale_factor() -> float:
		return Foes.GIANT_SCALE if affix == Affix.GIANT else 1.0

	func radius() -> float:
		if obstacle_radius>0: return obstacle_radius
		return SIZE[kind] * scale_factor() * size_mult

class Shot:
	var beat_scale := 1.0
	var dmg := 12
	var id: int
	var pos: Vector2
	var velocity: Vector2
	var age := 0.0
	var hit: Array[Chick] = []
	var trail: Array[Vector2] = []
	var bounces:=0
	var split:=false
	var event_ball := false
	var homing := false
	var returning := false
	var golden := false
	var squash := 0.0
	var bounce_left := 0.0
	var bounce_target: Chick

class Kernel:
	var pos: Vector2
	var velocity: Vector2
	var amount: int
	var heal := false
	var age := 0.0

var player := WORLD_CENTER
var heading := Vector2.RIGHT
var face := 1.0
var moving := false
var elapsed := 0.0
var stage := 0
var won := false
var guard: BossAI
var boss: Chick
var boss_defeated := false
var stage_outcome: StringName = &""
var summon_count := 0
var dash_left := 0.0
var dash_cd := 0.0
var cds := _weapon_values(0.22)
var swing := 0.0
var swing_dir := Vector2.RIGHT
var enemies: Array[Chick] = []
var shots: Array[Shot] = []
var drops: Array[Kernel] = []
var spawn_queue: Array[int] = []
var spawn_times: Array[float] = []
var spawn_index := 0
var boss_reward := 0
var spawn_clock := 0.0
const RANGED_ATTACKERS := [Kind.PEA,Kind.SHOOTER,Kind.TROLL,Kind.MIMIC,Kind.SNIPER,
	Kind.BOMBER,Kind.FROSTER,Kind.COPYRIGHT,Kind.DRONE_HATER,Kind.DOXXER,Kind.LASER_TROLL,
	Kind.PINWHEEL,Kind.SCISSORS,Kind.MINE,Kind.SPLITSHOT,Kind.FROST_RAIL]
var last_hurt_damage := 0
var frame := 0
var effects:Array[Dictionary]=[]
var patches:Array[Dictionary]=[]
var lobs: Array[Dictionary] = []
var buckets:Array[Dictionary]=[]
var turrets: Array[Dictionary] = []
var drum_pulses: Array[Dictionary] = []
var pickup_charge := 0
var gold_charged := false
var rage_time := 0.0
var dash_heal_count := 0
var vamp_hits := 0
var attack_counter := 0
var attack_scale := 1.0
var move_dist := 0.0
var knee_charged := false
var firework_kills := 0
var shield_kills := 0
var tax_drop_cd := 0.0
var vinyl_timer := 0.0
var frost_relic_timer := 0.0
var relic_options: Array[int] = []
var relic_rng := RandomNumberGenerator.new()
var bounty := Bounty.new()
var fire_cd:=0.0
var bomb_cd:=8.0
var bomb_armed:=false
var bomb_pos:=Vector2.ZERO
var heal_cd:=0.0
var bead_hits:=0
var pea_count := 0
var hit_count := 0
var crit_count := 0
var first_hit_kills := 0
var kills_by_kind := _enemy_counts()
var singles_by_kind := _enemy_counts()
var damage_done := _weapon_values()
var impact_weapon_id: int
var start_earned := 0
var stage_earned := 0
var graphics := true
var wave_rng := RandomNumberGenerator.new()
var elite_rng := RandomNumberGenerator.new()
var convert_rng := RandomNumberGenerator.new()
var converted_count := 0
var converted_detonations := 0
var danger := 0
var locked_items: Array[int] = []
var pose_count := 0
var capture_count := 0
var star_count := 0
var bosses_killed: Array[int] = []
var run_uid := ""
var ice_fields: Array[Dictionary] = []
var chilled := false
var elite_kills := 0
var passive := preload("res://scripts/hero_passives.gd").new()
var synergy := preload("res://scripts/synergy_system.gd").new()
var combo_time := 0.0
var peak_combo := 0
var total_rerolls := 0
var second_wind_used := false
var crit_vamp_cd := 0.0
var vamp_rhythm_count := 0
var extra_fx := true
var events := preload("res://scripts/events.gd").new()
var props := preload("res://scripts/stage_props.gd").new()
var hype := Hype.new()
var shop := ShopState.new()

func haste() -> float:
	return minf(2.5,super.haste()*events.attack_rate())

func defense() -> int:
	return super.defense() + events.defense_bonus()

func crit_rate() -> float:
	return clampf(super.crit_rate() + events.crit_rate_bonus(), 0.0, 1.0)

func spotlight_radius() -> float:
	return super.spotlight_radius() * events.spotlight_mult()

func cooldown() -> float:
	return super.cooldown()*events.dash_cooldown_factor()

func speed() -> float:
	return super.speed()*events.move_factor()*props.speed_boost_factor()

func area_scale() -> float:
	return super.area_scale()*props.amp_multiplier(player)

func crit_multiplier() -> float:
	return super.crit_multiplier()+events.crit_bonus_mult()

func next_beat_scale() -> float:
	var period := 3 if hero_id == Heroes.Id.DJ else 4
	return beat_fourth_mult() if (attack_counter + 1) % period == 0 else 1.0

func note_weapon_attack() -> void:
	attack_scale = next_beat_scale()
	attack_counter += 1

func choose_relic(index: int) -> bool:
	if index < 0 or index >= relic_options.size(): return false
	var id := relic_options[index]
	relic_options.clear()
	if id in relics: return false
	relics.append(id)
	if id == Relics.Id.GOLDEN_OVERALLS:
		weapon_slots += 1
	elif id == Relics.Id.IRON_FORTRESS:
		hp = mini(max_hp(), hp + 60)
	elif id == Relics.Id.HYPE_ENGINE and hype.heat < 40.0:
		hype.heat = 40.0
		hype.tier = hype.tier_of()
	elif id == Relics.Id.HOLO_AEGIS:
		shield_charges = mini(max_shield_charges(), shield_charges + 2)
	elif id == Relics.Id.STAR_CORNUCOPIA:
		income(12, false)
	return true

func _event_basketball(at: Vector2, target: Vector2) -> void:
	var dir := at.direction_to(target)
	_fire(Item.BASKETBALL,at,heading if dir.is_zero_approx() else dir)
	shots.back().event_ball=true

func _active_stat_hype() -> Hype:
	return hype

func _drop_corn(count: int) -> void:
	for i in count:
		var d := Kernel.new()
		var angle := TAU * i / maxf(1.0, float(count))
		d.pos = (player + Vector2.from_angle(angle) * 26.0).clamp(PLAY_MIN, PLAY_MAX)
		d.velocity = Vector2.from_angle(angle) * 140.0
		d.amount = 1
		drops.append(d)

func _init(seed_value := -1, character := Heroes.Id.TRAINEE, danger_level := 0, locked: Array[int] = []) -> void:
	danger = clampi(danger_level, 0, 5)
	locked_items = locked.duplicate()
	run_uid = "%d_%d_%d" % [Time.get_ticks_usec(), character, randi()]
	Heroes.equip(self,character)
	shield_charges = starting_shields()
	cds.fill(0.0)
	cds[Heroes.STARTERS[hero_id]] = 0.22
	if seed_value >= 0:
		rng.seed = seed_value
		wave_rng.seed = seed_value + 4182
		elite_rng.seed = seed_value + 7001
		convert_rng.seed = seed_value + 8821
		relic_rng.seed = seed_value + 9511
	dodge_rng.seed = rng.seed ^ 0x5D0D63
	special.seed_run(rng.seed,StageCfg.stage_count())
	bounty.seed_run(rng.seed)
	passive.flyers_sent.connect(_on_flyers_sent)
	events.seed_run(rng.seed)
	shop.reset(seed_value + 9137 if seed_value >= 0 else -1)
	synergy.reset(player)
	_prepare_waves()
	hype.start_stage(self)
	bounty.start_stage(self)

func _enemy_counts() -> PackedInt32Array:
	var counts := PackedInt32Array()
	counts.resize(Foes.NAMES.size())
	return counts

func _weapon_values(basketball := 0.0) -> PackedFloat32Array:
	var values := PackedFloat32Array()
	values.resize(int(WEAPON_IDS.max()) + 1)
	values[Item.BASKETBALL] = basketball
	return values

func learn_talent(id:int) -> bool:
	var previous_rate := haste()
	var previous_cd := cooldown()
	if not super.learn_talent(id): return false
	dash_cd *= cooldown()/previous_cd
	_rescale_attack(previous_rate)
	return true

func choose(index:int) -> void:
	var previous_rate:=haste()
	var previous_cd:=cooldown()
	super.choose(index)
	dash_cd *= cooldown()/previous_cd
	_rescale_attack(previous_rate)

func _rescale_attack(previous_rate:float) -> void:
	var ratio:=previous_rate/haste()
	if is_equal_approx(ratio,1.0): return
	for id in WEAPON_IDS:
		if cds[id]>0: cds[id]*=ratio
	for e in weapon_targets():
		if e.ring>0: e.ring*=ratio

func _prepare_waves() -> void:
	props.setup(self)
	special.setup(self)
	spawn_index = 0
	spawn_clock = 0.0
	StageCfg.prepare_waves(stage, wave_rng, spawn_queue, spawn_times)

func next_stage() -> void:
	if not shopping or StageCfg.is_final_stage(stage):
		return
	stage += 1
	missed_corn = 0
	boss_reward = 0
	start_earned = earned
	shopping = false
	heals = 0
	elapsed = 0
	player = WORLD_CENTER
	heading = Vector2.RIGHT
	face = 1
	moving = false
	dash_left = 0
	dash_cd = 0
	swing = 0
	invincible = 0
	guard = null
	boss = null
	boss_defeated = false
	summon_count = 0
	stage_outcome = &""
	pose_speed_left = 0.0
	sport_crit_left = 0.0
	vinyl_timer = 0.0
	frost_relic_timer = 0.0
	second_wind_used = false
	relic_options.clear()
	shield_charges = starting_shields()
	cds.fill(0.0)
	hype.on_stage_reset()
	if has_relic(Relics.Id.HYPE_ENGINE):
		hype.heat = maxf(40.0, hype.heat)
		hype.tier = hype.tier_of()
	synergy.clear_stage(player)
	_prepare_waves()
	hype.start_stage(self)
	bounty.start_stage(self)
	if has_relic(Relics.Id.IKUN_COMMAND):
		turrets.append({"pos": player + Vector2(60, 0), "life": 20.0 * ikun_duration_scale(), "cd": 0.25, "gift":true})

func _enter_guard() -> void:
	var spec := StageCfg.boss_spec(stage)
	match spec.get("ai", &"guard"):
		&"editor": guard = BossEditor.new()
		&"chef": guard = BossChef.new()
		&"paparazzi": guard = BossPaparazzi.new()
		&"king": guard = BossKing.new()
		_: guard = Guard.new()
	guard.speed_mult = float(spec.speed_mult) * (1.0 + 0.03 * danger)
	boss = Chick.new()
	boss.kind = Kind.GUARD
	boss.size_mult = float(spec.size_mult)
	boss.pos = (player + Vector2(460 if player.x < WORLD_SIZE.x - 560 else -460, 0)).clamp(PLAY_MIN, PLAY_MAX)
	boss.max_life = roundi(int(spec.hp) * (1.0 + 0.12 * danger))
	boss.life = boss.max_life
	boss.atk = maxi(14, roundi(24.0 * float(spec.atk_mult) * (1.0 + 0.06 * stage) * (1.0 + 0.12 * danger)))
	boss.defense = (5 + floori(stage / 4.0) + danger) * float(spec.def_mult)
	enemies.append(boss)
	if graphics: guard_cue.emit(Guard.Phase.ENTRY)

func _summon(kind:int,at:Vector2) -> void:
	var e:=Chick.new()
	e.kind=kind
	e.speed=SPEED[kind]*StageCfg.walk_scale(stage)
	e.max_life=StageCfg.enemy_hp(stage, kind)
	e.life=e.max_life
	e.atk = maxi(4, roundi(Foes.BASE_ATK[kind] * (1.0 + 0.055 * stage) * (1.0 + 0.12 * danger)))
	e.defense = StageCfg.enemy_defense(stage,kind,danger)
	e.pos=at
	e.timer=0.7
	e.summoned=true
	enemies.append(e)
	summon_count+=1

func _can_finish() -> bool:
	if guard and guard.death_left > 0.0: return false
	return StageCfg.can_finish(stage, elapsed, boss_defeated)

func _finish() -> void:
	if shopping or won or hp <= 0: return
	missed_corn = 0
	for d in drops: missed_corn += d.amount
	for e in enemies:
		missed_corn += e.stolen
		e.stolen = 0
	special.clear()
	events.clear_stage(self)
	props.clear()
	if guard: guard.clear()
	if graphics: sweeping.emit()
	drops.clear()
	enemies.clear()
	shots.clear()
	patches.clear()
	effects.clear()
	buckets.clear()
	turrets.clear()
	drum_pulses.clear()
	lobs.clear()
	ice_fields.clear()
	chilled = false
	passive.clear_stage()
	synergy.clear_stage(player)
	combo = 0
	combo_time = 0
	bomb_armed=false
	bomb_cd=8.0
	fire_cd=0.0
	pea_count = 0
	if StageCfg.is_boss_stage(stage):
		if boss_defeated:
			stage_outcome = &"kill"
			boss_reward = income(StageCfg.boss_kill_bonus(stage), false)
			hp = max_hp()
		else:
			stage_outcome = &"survive"
			hp = mini(max_hp(), hp + maxi(25, roundi(max_hp() * 0.25)))
	else:
		stage_outcome = &""
		hp = mini(max_hp(), hp + maxi(15, roundi(max_hp() * 0.15)))
	if not StageCfg.is_final_stage(stage):
		income(roundi(StageCfg.clear_bonus(stage) * clear_bonus_scale()),false)
		if has_relic(Relics.Id.BLACK_CARD):
			var interest := mini(45, money / 5)
			if interest > 0: income(interest, false)
		if StageCfg.is_boss_stage(stage):
			relic_options = Relics.roll_choices(relics, relic_rng, 3)
		shopping = true
		heals = 0
		hype.on_stage_reset()
		shop.enter_shop(self)
	else:
		won = true
	stage_earned = earned-start_earned

func _spawn(kind: int) -> void:
	var e := Chick.new()
	e.kind = kind
	e.speed = SPEED[kind]*StageCfg.walk_scale(stage)*(1.0 + 0.03 * danger)
	e.max_life = roundi(StageCfg.enemy_hp(stage, kind) * (1.0 + 0.12 * danger))
	e.life = e.max_life
	e.atk = maxi(4, roundi(Foes.BASE_ATK[kind] * (1.0 + 0.055 * stage) * (1.0 + 0.12 * danger)))
	e.defense = StageCfg.enemy_defense(stage,kind,danger)
	e.phase = wave_rng.randf_range(0,TAU)
	e.timer = wave_rng.randf_range(0.9,1.6) if kind != 1 else wave_rng.randf_range(0.25,0.52)
	var spawn_min := PLAY_MIN - Vector2(60, 60)
	var spawn_max := PLAY_MAX + Vector2(60, 60)
	var cam := (player - Vector2(640, 360)).clamp(Vector2.ZERO, WORLD_SIZE - Vector2(1280, 720))
	for attempt in 12:
		match wave_rng.randi_range(0, 3):
			0: e.pos = Vector2(cam.x - 20, cam.y + wave_rng.randf_range(110, 600))
			1: e.pos = Vector2(cam.x + 1300, cam.y + wave_rng.randf_range(110, 600))
			2: e.pos = Vector2(cam.x + wave_rng.randf_range(80, 1200), cam.y - 20)
			3: e.pos = Vector2(cam.x + wave_rng.randf_range(80, 1200), cam.y + 740)
		e.pos = e.pos.clamp(spawn_min, spawn_max)
		if e.pos.distance_squared_to(player) >= 265.0 * 265.0:
			break
	if kind == Kind.SHIELD: e.aim = e.pos.direction_to(player)
	if kind == Kind.BOMB: e.timer = 0
	if kind == Kind.PEA: pea_count += 1
	enemies.append(e)

func _promote(e: Chick, affix: int) -> void:
	if e.affix != Affix.NONE or e.kind in [Kind.CHICK, Kind.GUARD] or e.summoned: return
	e.affix = affix
	e.max_life = ceili(e.max_life * (2.0 if affix == Affix.GIANT else 1.35))
	e.life = e.max_life
	e.atk = roundi(e.atk * (1.35 if affix == Affix.BERSERK else 1.25))
	e.defense += 1.2 * (3 + (8 if affix == Affix.ARMORED else 0))
	if affix == Affix.HASTE: e.speed *= 1.30
	if affix in [Affix.BARRIER, Affix.MIRROR]: e.barrier = true

func _roll_elite(e: Chick) -> void:
	if e.undercover: return
	if stage == 0: return
	var rate := minf(0.14, 0.04 + 0.005 * stage) * hype.elite_rate_mult() * events.elite_factor()
	var rolled := elite_rng.randf() < rate
	# Use an eligible scheduled spawn, never add an extra enemy or exceed the cap.
	var needs_target := bounty.active_kind == Bounty.Kind.ELITE and elapsed >= 8.0 and elite_kills == bounty.start_elites
	if not rolled and not needs_target: return
	var count := 0
	for other in enemies:
		if other.affix != Affix.NONE: count += 1
	if (rolled or count == 0) and count < hype.elite_cap(guard != null and not boss_defeated):
		_promote(e, elite_rng.randi_range(Affix.RAGE, Affix.BERSERK))

func _ice(dt: float) -> void:
	chilled = false
	for i in range(ice_fields.size()-1,-1,-1):
		var ice := ice_fields[i]
		ice.left -= dt
		if ice.left <= 0: ice_fields.remove_at(i)
		elif player.distance_to(ice.p) <= Foes.ICE_RADIUS: chilled = true

# Only weapon queries include scenery. AI, waves, health bars and kill rewards use enemies.
func weapon_targets() -> Array[Chick]:
	var targets := enemies.duplicate()
	for prop in props.items:
		if not prop.used: targets.append(prop.target)
	return targets

func weapon_target(p: Vector2, radius: float, heavy := false, skip: Array = []) -> Chick:
	var target := _nearest(p,radius,heavy,skip)
	if target: return target
	var best := radius*radius
	for prop in props.items:
		if prop.used or prop.target in skip: continue
		var d := p.distance_squared_to(prop.pos)
		if d<=best:
			best = d
			target = prop.target
	return target

func _nearest(p: Vector2, radius: float, heavy := false, skip: Array = []) -> Chick:
	var best := radius*radius
	var high := -1.0
	var target: Chick
	for e in enemies:
		var d := e.pos.distance_squared_to(p)
		if e==boss and guard.phase==Guard.Phase.ENTRY: continue
		if e.undercover_revealed or e.converted or (guard and guard.is_airborne(e)): continue
		if e.cloak > 0 or d > radius*radius or (not skip.is_empty() and skip.has(e)):
			continue
		if heavy and e.life < high:
			continue
		if not target or d < best or (heavy and e.life > high):
			target = e
			best = d
			high = e.life
	return target

func apply_stun(e: Chick, dur: float) -> void:
	if not e or e.obstacle_radius>0 or e.life <= 0 or e == boss or e.converted or e.undercover: return
	var was_frozen := e.frozen > 0.0
	e.frozen = maxf(e.frozen, dur)
	if not was_frozen and gear[Item.GOLDEN_WHISTLE] > 0:
		var pct := minf(0.20, 0.08 * gear[Item.GOLDEN_WHISTLE])
		var tdmg := clampi(roundi(e.life * pct), 1, mini(240, 120 * gear[Item.GOLDEN_WHISTLE]))
		_apply_damage(e, -1, tdmg, false, 0.0, false)

func _damage(e: Chick, id: int, force := 0.0, multiplier := 1.0, apply_status:=true, source:=Vector2.INF, force_crit := false) -> void:
	if e.life <= 0: return
	if e==boss and guard.phase==Guard.Phase.ENTRY: return
	if guard and guard.is_airborne(e): return
	if e.barrier:
		e.barrier = false
		e.aura_cd = 4.0
		_fx("ring",e.pos,e.pos,55,"5affe2")
		return
	var crit_chance := crit_rate() + (0.20 * ranks[Talent.BOSS_HUNTER] if e == boss else 0.0) + (summon_crit_bonus() if (id >= 0 and Catalog.has_tag(id, Catalog.Tag.SUMMON)) else 0.0) + (0.12 if hero_id == Heroes.Id.ALCHEMIST and e.burn > 0.0 else 0.0)
	var crit := force_crit or (rng.randf() < minf(1.0, crit_chance))
	if id==Item.BASKETBALL: multiplier *= props.basketball_multiplier(player)
	if id in [Item.BASKETBALL, Item.MIRROR_SHARD, Item.STAR_DISC, Item.FROST_DISC]: multiplier *= bounce_damage_scale()
	if id >= 0 and Catalog.has_tag(id, Catalog.Tag.SUMMON): multiplier *= summon_damage_scale()
	if hero_id == Heroes.Id.PHOTOGRAPHER and id >= 0 and Catalog.has_tag(id, Catalog.Tag.RANGED):
		if player.distance_squared_to(e.pos) >= passive.FOCUS_DISTANCE * passive.FOCUS_DISTANCE:
			multiplier *= 1.40
	if e == boss or e.affix != Affix.NONE: multiplier *= elite_boss_damage_scale()
	if e == boss and ranks[Talent.BOSS_HUNTER] > 0: multiplier *= 1.0 + 0.20 * ranks[Talent.BOSS_HUNTER]
	if e.slow > 0.0 or e.frozen > 0.0:
		multiplier *= frost_bonus_scale()
	if e.burn > 0.0 and (e.slow > 0.0 or e.frozen > 0.0) and (gear[Item.ICE_FIRE_CUP] > 0 or ranks[Talent.ICE_FIRE_SYN] > 0):
		multiplier *= ice_fire_scale()
	if e.life * 2 <= e.max_life and (gear[Item.EXEC_LENS] > 0 or ranks[Talent.EXEC_INSTINCT] > 0):
		multiplier *= execute_scale()
	if e.fragile > 0.0:
		var stamp_bonus := maxf(0.25 if evolved.has(Item.REPORT) else 0.20, 0.20 * float(maxi(1, gear[Item.SEAL_STAMP])))
		multiplier *= minf(1.60, 1.0 + stamp_bonus)
	if id >= 0: multiplier *= attack_scale
	if e.obstacle_radius>0:
		props.hit(self,e,hit_damage(id,crit,multiplier))
		return
	if apply_status and knee_charged and id >= 0 and Catalog.has_tag(id, Catalog.Tag.MELEE):
		knee_charged = false
		multiplier *= minf(2.35, 1.0 + 0.45 * gear[Item.KNEE_PAD])
	if apply_status and gold_charged and id >= 0:
		gold_charged = false
		multiplier *= 1.0 + 0.60 * gear[Item.GOLD_MAGNET]
	var dmg := hit_damage(id,crit,multiplier)
	if crit and id >= 0 and Catalog.has_tag(id, Catalog.Tag.SUMMON) and gear[Item.CHEER_BATON] > 0:
		dmg = roundi(dmg * (1.0 + summon_crit_mult_bonus() / maxf(1.0, crit_multiplier())))
	if crit and (e == boss or e.affix != Affix.NONE) and ranks[Talent.GIANT_CRIT] > 0:
		dmg = roundi(dmg * (1.0 + 0.45 * ranks[Talent.GIANT_CRIT] / maxf(1.0, crit_multiplier())))
	if id >= 0 and gear[Item.SEAL_STAMP] > 0 and (e == boss or e.affix != Affix.NONE):
		e.fragile = maxf(e.fragile, 3.0)
	var axe_rage := id == Item.AXE_GUITAR and evolved.has(id)
	if axe_rage or (id >= 0 and gear[Item.RAGE_GLOVE] > 0 and Catalog.has_tag(id, Catalog.Tag.MELEE)):
		rage_stacks = mini(15, rage_stacks + (2 if axe_rage else 1))
		rage_time = 3.0
	if crit and gear[Item.CRIT_RING] > 0:
		hype.add_heat(2.0 * gear[Item.CRIT_RING], self)
	if crit and has_relic(Relics.Id.FLAME_SPOT):
		e.burn = maxf(e.burn, 2.0)
		e.burn_source = maxi(0, id)
	if crit and ranks[Talent.CRIT_STUN] > 0 and e != boss:
		apply_stun(e, 0.35)
	if crit and ranks[Talent.CAPITAL_CRIT] > 0 and rng.randf() < 0.20 * ranks[Talent.CAPITAL_CRIT]:
		income(1, false)
	if crit and gear[Item.CRIT_VAMP] > 0 and crit_vamp_cd <= 0.0 and rng.randf() < minf(0.45, 0.12 * gear[Item.CRIT_VAMP]):
		hp = mini(max_hp(), hp + 3)
		crit_vamp_cd = 0.6
		_fx("heal", player, player, 0, "68ffa5", 0.35)
	if crit and has_relic(Relics.Id.CRIT_STORM) and apply_status:
		var z := _nearest(e.pos, 220.0, false, [e])
		if z:
			_fx("bolt", e.pos, z.pos, 0, "60d8ff", 0.20)
			_apply_damage(z, -1, maxi(1, roundi(dmg * 0.45)), false, 0.0, false)
	if crit and synergy_tier(Catalog.Synergy.HYPE_CAP) >= 6 and rng.randf() < 0.15:
		income(1, false)
	if events.tax_drop_active() and tax_drop_cd <= 0.0 and id >= 0:
		tax_drop_cd = 0.40
		income(1, false)
	if crit and id == Item.VIP_CARD:
		income(1, false)
		if evolved.has(Item.VIP_CARD): hype.add_heat(3.0, self)
	if e.kind == Kind.SHIELD and apply_status:
		var incoming := e.pos.direction_to(player if source == Vector2.INF else source)
		if incoming.dot(e.aim) >= cos(Foes.SHIELD_ARC):
			dmg = maxi(1, roundi(dmg * 0.4))
			_fx("ring", e.pos + e.aim * 22, e.pos, 20, "99edff", 0.14)
	if e.kind == Kind.TANK and apply_status:
		dmg = maxi(1, roundi(dmg * 0.75))
	if e.kind == Kind.JUGGERNAUT and apply_status:
		dmg = maxi(1, roundi(dmg * 0.72))
		e.jugg_hits += 1
		if e.jugg_hits >= 5 and e.rush <= 0.0:
			e.jugg_hits = 0
			e.rush = Foes.JUGG_SLAM_WINDUP
	_apply_damage(e, id, dmg, crit, force, apply_status)

func can_convert(e: Chick) -> bool:
	if not e or e.obstacle_radius>0 or e.life <= 0 or e.converted or e == boss or e.undercover: return false
	if e.affix != Affix.NONE: return false
	if guard and guard.captured == e: return false
	if has_relic(Relics.Id.TRUE_FAN_AMP):
		return e.life * 20 <= e.max_life * 13
	return e.life * 2 <= e.max_life

func convert_chance() -> float:
	var viral := hype.tier == 2
	var spot_combo := hype.in_spotlight and combo >= 8
	var ev_bonus := events.convert_bonus()
	if not viral and not spot_combo and ev_bonus <= 0.0: return 0.0
	var base := 0.22 if (viral and spot_combo) else (0.14 if viral else (0.12 if spot_combo else 0.0))
	return minf(0.85, base + convert_bonus() + ev_bonus)

func _convert_enemy(e: Chick) -> bool:
	if not can_convert(e): return false
	e.converted = true
	e.convert_fuse = 0.55
	e.rush = 0.0
	e.cloak = 0.0
	e.frozen = 0.0
	e.burn = 0.0
	e.barrier = false
	converted_count += 1
	_fx("ring", e.pos, e.pos, 52.0, "ff7ac8", 0.32)
	if hype.hot_topic_time <= 0.0:
		hype.push_topic("#黑转粉真香#", self)
	return true

func _on_flyers_sent(at: Vector2, radius: float) -> void:
	var chance := minf(0.95, 0.55 + convert_bonus())
	for e in enemies:
		if not can_convert(e): continue
		if e.pos.distance_to(at) <= radius + e.radius() and convert_rng.randf() < chance:
			_convert_enemy(e)

var xp_remainder := 0

func _record_kill(e: Chick) -> void:
	score += 1
	combo += 1
	hype.on_kill(e.affix != Affix.NONE, self)
	synergy.on_kill(self)
	peak_combo = maxi(peak_combo,combo)
	combo_time = 3.0 if has_relic(Relics.Id.COMBO_TROPHY) else 1.5
	kills_by_kind[e.kind] += 1
	xp_remainder += (3 if e.kind == 2 else 1) * roundi(100 * xp_scale())
	xp += xp_remainder / 100
	xp_remainder %= 100
	if ranks[Talent.REGEN] > 0:
		heal_count += 1
		if heal_count == 55:
			hp = mini(max_hp(), hp + 12)
			heal_count = 0
	if ranks[Talent.VAMP_RHYTHM] > 0:
		vamp_rhythm_count += 1
		if vamp_rhythm_count >= 45:
			vamp_rhythm_count -= 45
			hp = mini(max_hp(), hp + 12 * ranks[Talent.VAMP_RHYTHM])
			_fx("heal", player, player, 0, "ff5ca8", 0.4)
	if gear[Item.FIREWORK_TUBE] > 0:
		firework_kills += 1
		if firework_kills >= 10:
			firework_kills -= 10
			var bolts := mini(12, 6 + 2 * (gear[Item.FIREWORK_TUBE] - 1))
			for k in bolts:
				_fire(Item.DRONE, e.pos, Vector2.from_angle(k * TAU / bolts))
				shots.back().beat_scale = 1.0 # A kill reward is not part of the triggering attack.
				shots.back().bounce_target = _nearest(e.pos, 420.0)
	if ranks[Talent.SHIELD_RECHARGE] > 0:
		shield_kills += 1
		if shield_kills >= 60:
			shield_kills -= 60
			shield_charges = mini(max_shield_charges(), shield_charges + 1)
			_fx("ring", player, player, 64.0, "6effd8", 0.28)

func _detonate_converted(e: Chick) -> void:
	if e.life <= 0 or not enemies.has(e): return
	e.life = 0
	enemies.erase(e)
	if e.kind == Kind.PEA: pea_count -= 1
	converted_detonations += 1
	_record_kill(e)
	var base_coin := maxi(1, int(score % 2 == 0) + 2 * int(e.kind == 2))
	var coins := e.stolen + roundi(base_coin * 2 * events.corn_factor())
	e.stolen = 0
	if coins > 0:
		var d := Kernel.new()
		d.pos = e.pos.clamp(PLAY_MIN, PLAY_MAX)
		d.velocity = Vector2.from_angle(e.phase) * 145
		d.amount = coins
		drops.append(d)
	var blast_r := 145.0 * convert_blast_scale()
	_fx("ring", e.pos, e.pos, blast_r, "ff7ac8", 0.36)
	for other in enemies.duplicate():
		if other.life <= 0 or other.converted or other.undercover: continue
		if guard and guard.is_airborne(other): continue
		if other.pos.distance_to(e.pos) > blast_r + other.radius(): continue
		if other != boss:
			other.frozen = maxf(other.frozen, 1.1)
		var mult := elite_boss_damage_scale() if (other == boss or other.affix != Affix.NONE) else 1.0
		var dmg := maxi(1, roundi(16.0 * power() * convert_blast_scale() * mult))
		_apply_damage(other, -1, dmg, false, 36.0, false)
	if gear[Item.FAN_BANNER] > 0:
		for tr in turrets: tr.cd = 0.0
		for weapon in WEAPON_IDS:
			if Catalog.has_tag(weapon, Catalog.Tag.SUMMON): cds[weapon] = 0.0

func _apply_damage(e: Chick, id: int, dmg: int, crit: bool, force: float, apply_status: bool) -> void:
	if e.life <= 0 or e.converted: return
	if e.obstacle_radius>0:
		props.hit(self,e,dmg)
		return
	if e.undercover:
		props.hit_undercover(self,e)
		return
	if e.defense != 0 and id >= 0:
		var eff_def := float(e.defense) * (0.65 if crit else 1.0)
		dmg = mitigate(float(dmg), eff_def)
	if e == boss:
		dmg = guard.modify_damage(self, e, dmg)
		if dmg <= 0: return
	if id >= 0:
		hit_count += 1
		crit_count += int(crit)
		damage_done[id] += mini(e.life,dmg)
	e.hits += 1
	e.life = maxi(0, e.life-dmg)
	if dmg > 0 and (e == boss or e.affix != Affix.NONE) and synergy:
		synergy.on_boss_or_elite_hit(self)
	e.stun = maxf(e.stun, 0.14)
	impact_weapon_id = id
	if graphics: impact.emit(e.pos,e.kind,dmg,crit,e.life==0)
	if e==boss:
		if guard: guard.note_hit()
		if e.life<=0:
			boss_defeated=true
			if stage not in bosses_killed: bosses_killed.append(stage)
			guard.on_defeated(self, e)
		else:
			guard.on_health_changed(self, e)
	if e.life > 0:
		if apply_status and gear[Item.FIRE] and rng.randf() < minf(0.80, 0.20 * gear[Item.FIRE]):
			e.burn=maxf(e.burn, burn_duration_base())
			e.burn_source=id
		elif apply_status and id >= 0 and has_relic(Relics.Id.RED_OIL_CAULDRON) and rng.randf() < 0.25:
			e.burn=maxf(e.burn, burn_duration_base())
			e.burn_source=id
		if e==boss: return
		if apply_status and gear[Item.ICE] and rng.randf() < minf(0.50, 0.12 * gear[Item.ICE]): apply_stun(e, 0.55)
		force*=knockback_scale()
		if force > 0:
			e.pos += player.direction_to(e.pos)*force*events.force_factor()*(0.25 if e.kind==2 else 1.0)
			if events.active == &"shoulder" and e.pos != e.pos.clamp(PLAY_MIN, PLAY_MAX):
				e.pos = e.pos.clamp(PLAY_MIN,PLAY_MAX)
				e.frozen=maxf(e.frozen,events.wall_stun())
			if e.kind == Kind.BOMB and e.rush > 0:
				e.rush = 0
				e.timer = 0.65
		if apply_status and can_convert(e):
			var c_rate := convert_chance()
			if c_rate > 0.0 and convert_rng.randf() < c_rate:
				_convert_enemy(e)
		return
	enemies.erase(e)
	if e.burn > 0.0 and gear[Item.BURN_OIL] > 0:
		_fx("ring", e.pos, e.pos, 115.0, "ff7533", 0.28)
		for other: Chick in enemies.duplicate():
			if other.life <= 0 or other.converted or other.undercover: continue
			if other.pos.distance_to(e.pos) <= 115.0 + other.radius():
				var odmg := maxi(1, roundi(14.0 * power() * burn_mult()))
				_apply_damage(other, -1, odmg, false, 20.0, false)
	if e.kind == Kind.PEA: pea_count -= 1
	if e.kind in [Kind.SPLITTER, Kind.CLONE_BOT]: _split(e)
	_record_kill(e)
	if e.affix != Affix.NONE:
		elite_kills += 1
		var elite_xp := 5 if e.affix == Affix.GRAVITY else 2
		xp += elite_xp * (2 if has_relic(Relics.Id.ANTI_HAMMER) else 1)
		if e.affix == Affix.REVENGE:
			for i in 8:
				var dir := Vector2.from_angle(i * TAU / 8)
				_fire(ENEMY_PEA_ID,e.pos,dir)
				shots.back().age = -0.42
				shots.back().dmg = e.atk
		elif e.affix == Affix.SPLIT:
			for i in 4:
				var dir := Vector2.from_angle(i * PI / 2.0 + PI / 4.0)
				_fire(ENEMY_PEA_ID, e.pos, dir)
				shots.back().age = -0.35
				shots.back().dmg = e.atk
			e.stolen += 2
	if id >= 0 and gear[Item.FANG] and heal_cd<=0 and hp<max_hp() and rng.randf() < minf(0.30, 0.03 * gear[Item.FANG]):
		hp = mini(max_hp(), hp + 8)
		heal_cd=3
	if e.hits==1:
		first_hit_kills += 1
		singles_by_kind[e.kind] += 1
	var coins := e.stolen + roundi((int(score%2==0) + 2*int(e.kind==2) + (12 if e.affix==Affix.MAGNETIC else 3*int(e.affix!=Affix.NONE)))*events.corn_factor())
	if e==boss: coins+=StageCfg.boss_drop_coins(stage)
	if coins > 0:
		var d := Kernel.new()
		d.pos = e.pos.clamp(PLAY_MIN,PLAY_MAX)
		d.velocity = Vector2.from_angle(e.phase)*145
		d.amount = coins
		drops.append(d)

func _wave_cap() -> int:
	var reserve := guard.spawn_reserve() if guard else int(StageCfg.is_boss_stage(stage))
	return Hype.MAX_ENEMIES-reserve

func _split(parent: Chick) -> void:
	for i in 3:
		if enemies.size()>=_wave_cap(): break
		var child := Chick.new()
		child.kind = Kind.CHICK
		child.speed = SPEED[Kind.CHICK] * StageCfg.walk_scale(stage)
		child.max_life = StageCfg.enemy_hp(stage, Kind.CHICK)
		child.life = child.max_life
		child.atk = maxi(4, roundi(Foes.BASE_ATK[Kind.CHICK] * (1.0 + 0.055 * stage) * (1.0 + 0.12 * danger)))
		child.defense = StageCfg.enemy_defense(stage,Kind.CHICK,danger)
		child.phase = parent.phase + TAU * i / 3
		child.pos = (parent.pos + Vector2.from_angle(child.phase) * 32).clamp(PLAY_MIN, PLAY_MAX)
		enemies.append(child)
	_fx("ring", parent.pos, parent.pos, 48, "ffcc6c")

func _heal_allies(medic: Chick) -> void:
	medic.timer = Foes.HEAL_CD
	for ally in enemies:
		if ally == boss or ally == medic or ally.converted or ally.life >= ally.max_life or ally.pos.distance_to(medic.pos) > Foes.HEAL_RANGE:
			continue
		ally.life = mini(ally.max_life, ally.life + ceili(ally.max_life * 0.18))
		_fx("heal", ally.pos, ally.pos, 0, "68ffa5", 0.55)
	_fx("ring", medic.pos, medic.pos, Foes.HEAL_RANGE, "72ffbd", 0.42)

func _pickup(dt: float) -> void:
	var radius := pickup_radius()
	for i in range(drops.size()-1,-1,-1):
		var d := drops[i]
		d.age += dt
		if d.age < 0.28:
			d.pos = (d.pos+d.velocity*dt).clamp(PLAY_MIN,PLAY_MAX)
			d.velocity *= 0.91
		elif d.pos.distance_squared_to(player)<radius*radius:
			d.pos = d.pos.move_toward(player,655*dt)
			if d.pos.distance_squared_to(player)<22*22:
				collect_drop(i)

func collect_drop(index: int, notify := true) -> void:
	var d := drops[index]
	drops.remove_at(index)
	var previous_hp := hp
	if d.heal: hp=mini(max_hp(),hp+15)
	if notify and graphics:
		if hp>previous_hp: reward_pulse("68ffa5","生命 +%d"%(hp-previous_hp))
		else: _fx("pickup",player,player,38,"ffda49",0.32)
	var amount := income(d.amount)
	if gear[Item.MAGNET_FAN] > 0:
		hype.add_heat(0.5 * gear[Item.MAGNET_FAN], self)
	if gear[Item.GOLD_MAGNET] > 0:
		pickup_charge += 1
		if pickup_charge >= 10:
			pickup_charge -= 10
			gold_charged = true
			_fx("ring", player, player, 64.0, "ffcf37", 0.28)
	if graphics and notify: collected.emit(amount)

func reward_pulse(color:String, label := "") -> void:
	if not graphics or not extra_fx: return
	_fx("pickup",player,player,74,color,0.52)
	if not label.is_empty() and effects.size()<110:
		for fx in effects:
			if fx.kind == "reward" and fx.life>0.55:
				fx.p.y -= 23
		effects.append({"kind":"reward","p":player,"color":Color(color),"label":label,"life":0.85,"total":0.85})

func _new_shot() -> Shot: return Shot.new()

func _swing() -> void: Weapons._attack_paddle(self)

func _fire(id: int, p: Vector2, dir: Vector2) -> void: Weapons.fire(self, id, p, dir)

func _attack(dt: float) -> void: Weapons.attack(self, dt)

var dodge_rng := RandomNumberGenerator.new()
var dodge_count := 0

func _hurt(raw_damage := 14) -> void:
	if invincible > 0: return
	var chance := dodge_pct()
	if chance > 0 and dodge_rng.randi_range(0,99) < chance:
		dodge_count += 1
		last_hurt_damage = 0
		invincible = 0.35
		_fx("dodge", player, player, 0, "81ffdf", 0.52)
		return
	if shield_charges > 0:
		shield_charges -= 1
		passive.on_shield_block(self)
		last_hurt_damage = 0
		invincible = 0.65
		_fx("ring", player, player, 72.0, "6effd8", 0.30)
		return
	var glass_mult := 1.0 + 0.5 * float(gear[Item.GLASS])
	var taken := mitigate(float(raw_damage) * glass_mult, float(defense()))
	last_hurt_damage = taken
	hp = maxi(0, hp - taken)
	if hp<=0 and has_relic(Relics.Id.SECOND_WIND) and not second_wind_used:
		second_wind_used = true
		hp = ceili(max_hp() * 0.5)
		for s in shots:
			if s.id == ENEMY_PEA_ID: s.age = 999.0
		_fx("ring", player, player, 220, "ffcf37", 0.55)
	if hp<=0 and gear[Item.REVIVE] and not revived:
		remember_loadout()
		hp=ceili(max_hp()/2.0)
		revived=true
		gear[Item.REVIVE]=0
		_fx("ring",player,player,150,"a4ff9d",0.55)
	var th := thorns_damage()
	if events.active == &"iron_wall": th = maxi(th * 2, 40)
	if th > 0:
		var tr := 155.0 * (1.0 + 0.30 * ranks[Talent.THORNS_ARMOR])
		_fx("ring", player, player, tr, "ff943d", 0.30)
		for foe in enemies.duplicate():
			if foe.life > 0 and not foe.converted and not foe.undercover and foe.pos.distance_to(player) <= tr + foe.radius():
				_apply_damage(foe, -1, th, false, 36.0, false)
	if gear[Item.PR_ROD] > 0:
		_drop_corn(2 * gear[Item.PR_ROD])
	invincible = hurt_invincible_time()
	bounty.on_hurt()
	hype.on_hurt(self)
	passive.on_hit(self)
	if hp <= 0:
		events.clear_stage(self)
		events.awake_saved = 0.0
	if graphics: hurt.emit()
	for e in enemies:
		if e!=boss and e.pos.distance_squared_to(player)<105*105:
			e.pos += player.direction_to(e.pos)*(30 if e.kind==2 else 88)

func _projectiles(dt: float) -> void: Weapons.step_projectiles(self, dt)

func hero_radius() -> float:
	return HERO_RADIUS * Heroes.SIZE[hero_id] * events.hero_size_factor() * maxf(0.45, 1.0 - 0.2 * gear[Item.MINI])

class PurchaseProjection extends Loadout:
	var stat_hype := StatHype.new()

	func _active_stat_hype() -> StatHype:
		return stat_hype

func projected_purchase(id: int, tier := 1, carried := false) -> Loadout:
	# Never mutate the running match, roll the shop or advance its RNG during drawing.
	var result := PurchaseProjection.new()
	result.hero_id = hero_id
	result.combo = combo
	result.configure_slots(weapon_slots,accessory_slots)
	result.stat_hype.tier = hype.tier
	result.stat_hype.in_spotlight = hype.in_spotlight
	result.stat_hype.pose_crit_left = hype.pose_crit_left
	result.gear = gear.duplicate()
	result.ranks = ranks.duplicate()
	result.growth = growth.duplicate()
	result.spare = spare.duplicate()
	result.relics = relics.duplicate()
	result.money = money
	result.hp = hp
	result.bonus_haste = bonus_haste
	result.bonus_power = bonus_power
	result.evolved = evolved.duplicate()
	result.apply_offer(id, tier, mini(money, shop.offer_price(self, id, tier, carried)))
	return result

func preview_buy_diff(id: int, tier := 1) -> Dictionary:
	if id not in SHOP_IDS or id == Item.EGG: return {}
	var before := panel_stats()
	var after := projected_purchase(id, tier).panel_stats()
	var diff := {}
	for key in before:
		if before[key] != after[key]:
			diff[key] = after[key] - before[key]
	return diff

func item_tooltip(id: int, dealt: float = -1.0) -> Dictionary:
	if dealt < 0.0 and id in WEAPON_IDS and id < damage_done.size():
		dealt = damage_done[id]
	return super.item_tooltip(id, maxf(0.0, dealt))

func _rally() -> void:
	for e in enemies:
		e.boosted = e.drum_boost_left > 0.0
	for captain in enemies:
		if captain.undercover or captain.converted or captain.kind != Kind.CAPTAIN or captain.frozen > 0: continue
		for e in enemies:
			if e != boss and e != captain and not e.converted and e.pos.distance_squared_to(captain.pos) <= Foes.AURA * Foes.AURA:
				e.boosted = true

func _steal(e: Chick) -> void:
	if e.timer > 0: return
	e.timer = 0.35
	for i in range(drops.size()-1,-1,-1):
		var d := drops[i]
		if d.age < 0.35 or d.pos.distance_to(e.pos) > Foes.STEAL_RANGE: continue
		e.stolen += d.amount
		_fx("steal", d.pos, e.pos, 0, "ffd537", 0.3)
		drops.remove_at(i)
		break

func _ninja(e: Chick, dt: float, dir: Vector2, d: float, walk: float) -> void:
	if e.cloak > 0:
		e.cloak -= dt
		e.pos += dir.rotated(0.75) * walk
		if e.cloak <= 0:
			e.aim = e.pos.direction_to(player)
			if e.aim.is_zero_approx(): e.aim = Vector2.RIGHT
			e.rush = Foes.TELL + Foes.STRIKE
	elif e.rush > 0:
		var active := minf(e.rush,Foes.STRIKE)
		e.rush = maxf(0,e.rush-dt)
		e.pos += e.aim * Foes.STRIKE_SPEED * hype.pressure() * (active - minf(e.rush,Foes.STRIKE))
	elif e.timer <= 0 and d < 275:
		e.cloak = Foes.CLOAK
		e.timer = 3.6
	else:
		e.pos += dir * walk

func _landings(dt: float) -> void:
	for i in range(lobs.size()-1,-1,-1):
		var ball: Dictionary = lobs[i]
		ball.age += dt
		if ball.age < Foes.LOB_TIME: continue
		lobs.remove_at(i)
		_fx("ring",ball.end,ball.end,Foes.LANDING,"ff4424",0.25)
		if player.distance_to(ball.end) <= Foes.LANDING: _hurt(int(ball.get("dmg", 14)))

const TourFoes = preload("res://scripts/tour_foes.gd")

func _advance(e: Chick, dt: float) -> void:
	e.fragile = maxf(0.0, e.fragile - dt)
	e.drum_boost_left = maxf(0.0, e.drum_boost_left - dt)
	if e.converted:
		e.convert_fuse -= dt
		if e.convert_fuse <= 0.0:
			_detonate_converted(e)
			return
		var foe := _nearest(e.pos, 220.0)
		if foe:
			e.pos = e.pos.move_toward(foe.pos, e.speed * 0.9 * dt).clamp(PLAY_MIN, PLAY_MAX)
		return
	if e.undercover:
		e.ring -= dt
		if props.advance_undercover(self,e,dt):
			enemies.erase(e)
			if e.kind==Kind.PEA: pea_count -= 1
		return
	if guard and guard.captured == e: return
	if e==boss:
		e.stun=maxf(0,e.stun-dt)
		e.ring-=dt
		e.frozen=0
		e.slow=0
		guard.advance(self,e,dt)
		return
	if e.frozen>0:
		e.frozen-=dt
		return
	if e.slow>0:
		e.slow-=dt
		dt*=0.5
	e.age += dt
	var attack_dt := dt * hype.pressure() if e.kind in RANGED_ATTACKERS else dt
	e.timer -= dt / events.enemy_dash_factor() if e.kind in [0,1,Kind.NINJA] else attack_dt
	e.ring -= dt
	e.stun -= dt
	var d := e.pos.distance_to(player)
	var dir := e.pos.direction_to(player)
	var walk := e.speed * dt * (Foes.BOOST if e.boosted else 1.0) * hype.enemy_speed_mult() * events.enemy_speed_factor()
	e.aura_cd -= dt * hype.pressure() if e.affix == Affix.MIRROR else dt
	if e.affix == Affix.RAGE and e.life*2 < e.max_life: walk *= 1.55
	if e.affix == Affix.BERSERK and e.life*2 < e.max_life: walk *= 1.65
	if e.affix == Affix.BARRIER and e.aura_cd <= 0: e.barrier = true
	if e.affix == Affix.MIRROR and e.aura_cd <= 0.0:
		e.barrier = true
		e.aura_cd = 5.0
		for ang in [-0.25, 0.0, 0.25]:
			_fire(ENEMY_PEA_ID, e.pos, dir.rotated(ang))
			shots.back().dmg = e.atk
	if e.affix in [Affix.GRAVITY, Affix.MAGNETIC] and d <= 210.0 and d > 40.0 and dash_left <= 0 and hype.pose_left <= 0:
		player = (player - dir * 42.0 * dt).clamp(PLAY_MIN, PLAY_MAX)
	if e.affix == Affix.VAMPIRIC and e.aura_cd <= 0.0:
		e.aura_cd = 3.5
		if e.life < e.max_life:
			e.life = mini(e.max_life, e.life + maxi(1, roundi(e.max_life * 0.12)))
		_fx("ring", e.pos, e.pos, 140.0, "ff5ca8", 0.30)
	if e.affix == Affix.TELEPORT and e.aura_cd <= 0.0 and e.life * 5 < e.max_life * 3 and d > 120.0:
		e.aura_cd = 4.2
		var flank := dir.orthogonal() * (210.0 if wave_rng.randf() < 0.5 else -210.0)
		e.pos = (player + flank).clamp(PLAY_MIN, PLAY_MAX)
		_fx("ring", e.pos, e.pos, 52.0, "74f6ff", 0.28)
	if e.kind >= Kind.WEAVER:
		TourFoes.advance(self, e, dir, d, walk, attack_dt)
	elif e.kind == Kind.NINJA:
		var was_hidden := e.cloak > 0
		_ninja(e,dt,dir,d,walk)
		if was_hidden or e.cloak > 0 or e.rush > Foes.STRIKE: return
	elif e.kind == Kind.MAGNET:
		_steal(e)
		e.pos += dir * walk
	elif e.kind == Kind.SHOOTER:
		var inside := e.pos.clamp(PLAY_MIN,PLAY_MAX)
		if inside != e.pos:
			e.pos = e.pos.move_toward(inside,walk)
		elif e.timer <= 0 and d < 485 and lobs.size() < 3:
			lobs.append({"p":e.pos,"end":player,"age":0.0,"dmg":roundi(e.atk * 1.15)})
			e.timer = 3.1
		elif d > 275: e.pos += dir * walk
		elif d < 185: e.pos = (e.pos - dir * walk).clamp(PLAY_MIN,PLAY_MAX)
	elif e.kind == Kind.SHIELD:
		e.aim = Vector2.from_angle(rotate_toward(e.aim.angle(), dir.angle(), Foes.SHIELD_TURN * dt))
		e.pos += e.aim * walk
	elif e.kind == Kind.BOMB:
		if e.rush > 0:
			e.rush -= dt
			if e.rush <= 0:
				enemies.erase(e)
				e.life = 0
				_fx("ring", e.pos, e.pos, Foes.BLAST, "ff6137", 0.33)
				if d <= Foes.BLAST: _hurt(roundi(e.atk * 1.4))
		elif d <= 88 and e.timer <= 0:
			e.rush = Foes.FUSE
		else:
			e.pos += dir * walk
		return # Only detonation hurts. Knockback interrupts the fuse.
	elif e.kind == Kind.MEDIC:
		if e.timer <= 0: _heal_allies(e)
		if d > 145: e.pos += dir * walk
	elif e.kind == Kind.TROLL:
		var inside := e.pos.clamp(PLAY_MIN, PLAY_MAX)
		if e.rush > 0:
			e.rush -= attack_dt
			if e.rush <= 0:
				for ang in [-0.22, 0.0, 0.22]:
					_fire(ENEMY_PEA_ID, e.pos, e.aim.rotated(ang))
					shots.back().dmg = e.atk
				e.timer = Foes.TROLL_CD
		elif inside != e.pos:
			e.pos = e.pos.move_toward(inside, walk)
		elif e.timer <= 0 and d < 420:
			e.rush = Foes.TROLL_WINDUP
			e.aim = dir
		elif d > 310: e.pos += dir * walk
		elif d < 210: e.pos = (e.pos - dir * walk).clamp(PLAY_MIN, PLAY_MAX)
	elif e.kind == Kind.LEECH:
		e.rush = maxf(0.0, e.rush - dt)
		if e.timer <= 0 and d <= Foes.LEECH_RANGE:
			e.timer = Foes.LEECH_CD
			e.rush = 0.6
			hype.add_heat(-5.0, self)
			e.life = mini(e.max_life, e.life + maxi(1, roundi(e.max_life * 0.15)))
			_fx("bolt", e.pos, player, 0.0, "5cff8a", 0.35)
		e.pos += dir * walk * (1.35 if e.rush > 0 else 1.0)
	elif e.kind == Kind.SPAMMER:
		if e.timer <= 0 and e.pos == e.pos.clamp(PLAY_MIN, PLAY_MAX):
			e.timer = Foes.SPAM_CD
			ice_fields.append({"p": e.pos, "left": 3.5})
			_fx("ring", e.pos, e.pos, 52.0, "8a92ff", 0.30)
			if d <= 90.0:
				hype.add_heat(-2.0, self)
		e.pos += dir * walk
	elif e.kind == Kind.HECKLER:
		if e.rush > 0:
			e.rush -= dt
			if e.rush <= 0:
				_fx("ring", e.pos, e.pos, Foes.HECKLE_BLAST, "d06bff", 0.34)
				if d <= Foes.HECKLE_BLAST: _hurt(e.atk)
				e.timer = Foes.HECKLE_CD
		elif e.timer <= 0 and d <= Foes.HECKLE_RANGE:
			e.rush = Foes.HECKLE_WINDUP
		else:
			e.pos += dir * walk
	elif e.kind == Kind.MIMIC:
		if e.timer <= 0 and d <= 360.0:
			e.timer = Foes.MIMIC_CD
			_fire(ENEMY_PEA_ID, e.pos, dir)
			shots.back().dmg = e.atk
			var side := dir.orthogonal() * (95.0 if wave_rng.randf() < 0.5 else -95.0)
			e.pos = (e.pos + side).clamp(PLAY_MIN, PLAY_MAX)
			_fx("ring", e.pos, e.pos, 42.0, "64e8ff", 0.25)
		else:
			e.pos += dir * walk
	elif e.kind == Kind.VAMPIRE:
		if e.timer <= 0 and d <= 220.0:
			e.timer = Foes.VAMPIRE_CD
			e.barrier = true
			for ally in enemies:
				if ally != boss and not ally.converted and ally.life > 0 and ally.pos.distance_to(e.pos) <= 150.0:
					ally.life = mini(ally.max_life, ally.life + maxi(1, roundi(ally.max_life * 0.14)))
			_fx("ring", e.pos, e.pos, 150.0, "ff4d6d", 0.30)
		e.pos += dir * walk
	elif e.kind == Kind.SNIPER:
		var inside := e.pos.clamp(PLAY_MIN, PLAY_MAX)
		if e.rush > 0:
			e.rush -= attack_dt
			if e.rush <= 0:
				_fire(ENEMY_PEA_ID, e.pos, e.aim)
				shots.back().velocity *= 1.55
				shots.back().dmg = roundi(e.atk * 1.25)
				e.timer = Foes.SNIPER_CD
		elif inside != e.pos:
			e.pos = e.pos.move_toward(inside, walk)
		elif e.timer <= 0 and d <= 560.0:
			e.rush = Foes.SNIPER_WINDUP
			e.aim = dir
		elif d > 420.0: e.pos += dir * walk
		elif d < 300.0: e.pos = (e.pos - dir * walk).clamp(PLAY_MIN, PLAY_MAX)
	elif e.kind == Kind.TANK:
		if e.rush > 0:
			var was_ram := e.rush <= Foes.TANK_RAM
			e.rush -= dt
			if was_ram:
				var dest := e.pos + e.aim * Foes.TANK_SPEED * hype.pressure() * dt
				e.pos = dest.clamp(PLAY_MIN, PLAY_MAX)
				if dest != e.pos:
					e.rush = 0.0
					e.frozen = maxf(e.frozen, 0.8)
					e.timer = Foes.TANK_CD
			elif e.rush <= Foes.TANK_RAM:
				_fx("ring", e.pos, e.pos, 48.0, "ff943d", 0.22)
		elif e.timer <= 0 and d <= 340.0:
			e.aim = dir
			e.rush = Foes.TANK_WINDUP + Foes.TANK_RAM
			e.timer = Foes.TANK_CD
		else:
			e.pos += dir * walk
	elif e.kind == Kind.PHANTOM:
		if e.cloak > 0.0:
			e.cloak -= dt
			if e.cloak <= 0.0:
				var side := dir.orthogonal() * (145.0 if wave_rng.randf() < 0.5 else -145.0)
				e.pos = (player + side).clamp(PLAY_MIN, PLAY_MAX)
				e.rush = 0.45
				_fx("ring", e.pos, e.pos, 44.0, "a9d6ff", 0.26)
			return
		elif e.timer <= 0.0 and d <= 360.0 and d > 90.0:
			e.cloak = 0.65
			e.timer = Foes.PHANTOM_CD
			return
		else:
			e.rush = maxf(0.0, e.rush - dt)
			e.pos += dir * walk * (1.45 if e.rush > 0.0 else 1.0)
	elif e.kind == Kind.BOMBER:
		var inside := e.pos.clamp(PLAY_MIN, PLAY_MAX)
		if inside != e.pos:
			e.pos = e.pos.move_toward(inside, walk)
		elif e.timer <= 0.0 and d < 480.0 and lobs.size() < 4:
			for shift: float in [-58.0, 58.0]:
				var end: Vector2 = (player + dir.orthogonal() * shift).clamp(PLAY_MIN, PLAY_MAX)
				lobs.append({"p": e.pos, "end": end, "age": 0.0, "dmg": roundi(e.atk * 1.15)})
			e.timer = Foes.BOMBER_CD
		elif d > 300.0: e.pos += dir * walk
		elif d < 200.0: e.pos = (e.pos - dir * walk).clamp(PLAY_MIN, PLAY_MAX)
	elif e.kind == Kind.BUFFER:
		if e.timer <= 0.0:
			e.timer = Foes.BUFFER_CD
			_fx("ring", e.pos, e.pos, Foes.BUFFER_RANGE, "ffd166", 0.34)
			var shielded := 0
			for ally in enemies:
				if ally != boss and ally != e and not ally.converted and ally.pos.distance_to(e.pos) <= Foes.BUFFER_RANGE:
					ally.drum_boost_left = Foes.BUFFER_CD
					ally.boosted = true
					if not ally.barrier and shielded < 2:
						ally.barrier = true
						shielded += 1
		if d > 175.0: e.pos += dir * walk
	elif e.kind == Kind.FROSTER:
		if e.timer <= 0.0 and d <= 380.0:
			e.timer = Foes.FROSTER_CD
			var drop_at := (player + dir * 24.0).clamp(PLAY_MIN, PLAY_MAX)
			ice_fields.append({"p": drop_at, "left": 3.5})
			_fx("bolt", e.pos, drop_at, 0.0, "8be9fd", 0.25)
			_fx("ring", drop_at, drop_at, Foes.ICE_RADIUS, "8be9fd", 0.30)
		elif d > 250.0: e.pos += dir * walk
		elif d < 160.0: e.pos = (e.pos - dir * walk).clamp(PLAY_MIN, PLAY_MAX)
	elif e.kind == Kind.SUMMONER:
		if e.timer <= 0.0 and enemies.size() + 2 <= _wave_cap():
			e.timer = Foes.SUMMONER_CD
			for s: float in [-1.0, 1.0]:
				var pos: Vector2 = (e.pos + dir.orthogonal() * (34.0 * s)).clamp(PLAY_MIN, PLAY_MAX)
				_summon(Kind.CHICK, pos)
			_fx("ring", e.pos, e.pos, 64.0, "a663cc", 0.32)
		if d > 280.0: e.pos += dir * walk
	elif e.kind == Kind.JUGGERNAUT:
		if e.rush > 0.0:
			e.rush -= dt
			if e.rush <= 0.0:
				_fx("ring", e.pos, e.pos, Foes.JUGG_SLAM_R, "ff4d6d", 0.35)
				if d <= Foes.JUGG_SLAM_R: _hurt(roundi(e.atk * 1.35))
		else:
			e.pos += dir * walk
	elif e.kind in [Kind.CLICKBAIT, Kind.CANCEL_MOB]:
		if e.rush > 0.0:
			e.rush -= dt
			e.pos = (e.pos + e.aim * (e.speed * 2.1) * hype.pressure() * dt).clamp(PLAY_MIN, PLAY_MAX)
		elif e.timer <= 0.0 and d <= 320.0:
			e.aim = dir
			e.rush = 0.45
			e.timer = 3.2
		else:
			e.pos += dir * walk
	elif e.kind in [Kind.COPYRIGHT, Kind.DRONE_HATER]:
		var inside := e.pos.clamp(PLAY_MIN, PLAY_MAX)
		if inside != e.pos:
			e.pos = e.pos.move_toward(inside, walk)
		elif e.timer <= 0.0 and d <= 420.0:
			e.timer = 3.0
			for ang in ([-0.16, 0.16] if e.kind == Kind.COPYRIGHT else [0.0]):
				_fire(ENEMY_PEA_ID, e.pos, dir.rotated(ang))
				shots.back().dmg = e.atk
		else:
			var strafe := dir.orthogonal() * (0.65 if e.kind == Kind.DRONE_HATER else 0.0)
			e.pos = (e.pos + (dir + strafe).normalized() * walk).clamp(PLAY_MIN, PLAY_MAX)
	elif e.kind == Kind.TOXIC_CLOUD:
		if e.timer <= 0.0 and e.pos == e.pos.clamp(PLAY_MIN, PLAY_MAX):
			e.timer = 3.8
			ice_fields.append({"p": e.pos, "left": 3.5})
			_fx("ring", e.pos, e.pos, 68.0, "5ae5a5", 0.30)
			if d <= 96.0: hype.add_heat(-3.0, self)
		e.pos += dir * walk
	elif e.kind in [Kind.DOXXER, Kind.LASER_TROLL]:
		var inside := e.pos.clamp(PLAY_MIN, PLAY_MAX)
		if inside != e.pos:
			e.pos = e.pos.move_toward(inside, walk)
		elif e.timer <= 0.0 and d <= 520.0:
			e.timer = 3.1
			_fire(ENEMY_PEA_ID, e.pos, dir)
			shots.back().velocity *= 1.45 if e.kind == Kind.LASER_TROLL else 1.25
			shots.back().dmg = roundi(e.atk * 1.2)
		elif d > 360.0: e.pos += dir * walk
		elif d < 240.0: e.pos = (e.pos - dir * walk).clamp(PLAY_MIN, PLAY_MAX)
	elif e.kind == Kind.RUMOR_MONGER:
		if e.timer <= 0.0:
			e.timer = 4.0
			_fx("ring", e.pos, e.pos, 175.0, "ff943d", 0.30)
			for ally in enemies:
				if ally != boss and ally != e and not ally.converted and ally.pos.distance_to(e.pos) <= 175.0:
					ally.drum_boost_left = 4.0
					ally.boosted = true
					ally.life = mini(ally.max_life, ally.life + maxi(1, roundi(ally.max_life * 0.12)))
		if d > 170.0: e.pos += dir * walk
	elif e.kind == Kind.PAYWALL_SHARK:
		_steal(e)
		if e.timer <= 0.0 and d <= 200.0:
			e.timer = 3.2
			e.life = mini(e.max_life, e.life + maxi(1, roundi(e.max_life * 0.15)))
			_fx("ring", e.pos, e.pos, 52.0, "457b9d", 0.25)
		e.pos += dir * walk
	elif e.kind == Kind.ICE_BREAKER:
		if e.timer <= 0.0 and e.pos == e.pos.clamp(PLAY_MIN, PLAY_MAX):
			e.timer = 3.2
			ice_fields.append({"p": e.pos, "left": 3.2})
		e.pos += dir * walk
	elif e.kind == Kind.MEGA_HATER:
		if e.timer <= 0.0 and d <= 150.0:
			e.timer = 3.6
			_fx("ring", e.pos, e.pos, 145.0, "ff006e", 0.36)
			if d <= 145.0: _hurt(roundi(e.atk * 1.35))
		e.pos += dir * walk
	elif e.kind == Kind.PEA:
		var inside := e.pos.clamp(PLAY_MIN, PLAY_MAX)
		if e.rush>0:
			e.rush -= attack_dt
			if e.rush<=0:
				_fire(ENEMY_PEA_ID,e.pos,e.aim)
				shots.back().dmg = e.atk
				e.timer = 2.1
		elif inside != e.pos:
			e.pos = e.pos.move_toward(inside,walk)
		elif e.timer<=0 and d<560:
			e.rush = 0.7
			e.aim = dir
		elif d>300: e.pos += dir*walk
		elif d<230: e.pos = (e.pos-dir*walk).clamp(PLAY_MIN, PLAY_MAX)
	elif e.kind==0 and e.rush>0:
		e.rush -= dt
		var active := clampf(LUNGE-e.rush,0,dt)
		e.pos += e.aim*380*hype.pressure()*minf(active,maxf(0,e.rush+dt))
	elif e.kind==0 and d<177 and e.timer<=0:
		e.rush = 1.05
		e.timer = 2.0
		e.aim = dir
	else:
		if e.kind==1 and e.timer <= 0 and d<280:
			e.rush = 0.36
			e.timer = 2.1
		e.rush = maxf(0,e.rush-dt)
		e.pos += dir*walk*(1.55 if e.rush>0 else 1.0)
	if (e.kind == Kind.CHICK or e.summoned) and e.age < 0.38: return
	if invincible<=0 and e.pos.distance_squared_to(player)<pow(hero_radius()+e.radius(),2):
		_hurt(e.atk)

func _space_crowd() -> void:
	for i in enemies.size():
		var e := enemies[i]
		for j in i:
			var other := enemies[j]
			if e==boss or other==boss or (guard and (e == guard.captured or other == guard.captured)): continue
			var delta := e.pos-other.pos
			if delta.length_squared()>=84*84: continue
			var depth: float = e.radius()+other.radius()-delta.length()-3
			if depth>0:
				var push := (delta.normalized() if not delta.is_zero_approx() else Vector2.RIGHT)*depth*0.43
				e.pos += push
				other.pos -= push

func _step_boss_death(dt: float) -> bool:
	if not guard or guard.death_left <= 0.0: return false
	# The killing frame can return before the regular bounty update.
	bounty.step(self)
	guard.death_left = maxf(0.0, guard.death_left - dt)
	guard.left = guard.death_left
	if guard.death_left <= 0.0: _finish()
	return true

func step(dt: float, move: Vector2, dash: bool, pose := false) -> void:
	if hp<=0 or won or shopping or not options.is_empty(): return
	if special.performing:
		special.perform(self,dt)
		return
	if _step_boss_death(dt): return
	if _can_finish():
		_finish()
		return
	var rate_at_start:=haste()
	var old_cooldown := cooldown()
	events.step(self,minf(dt,StageCfg.stage_duration(stage)-elapsed))
	_rescale_attack(rate_at_start)
	if old_cooldown != cooldown(): dash_cd *= cooldown() / old_cooldown
	elapsed += dt
	if elapsed + 0.000001 >= StageCfg.stage_duration(stage): elapsed = StageCfg.stage_duration(stage)
	if StageCfg.is_boss_stage(stage) and not guard and elapsed >= StageCfg.boss_entry_time(stage): _enter_guard()
	frame += 1
	combo_time = maxf(0,combo_time-dt)
	if combo_time <= 0 and combo>0:
		var before_combo := haste()
		combo = 0
		_rescale_attack(before_combo)
	_ice(dt)
	invincible = maxf(0,invincible-dt)
	pose_speed_left = maxf(0.0, pose_speed_left - dt)
	sport_crit_left = maxf(0.0, sport_crit_left - dt)
	tax_drop_cd = maxf(0.0, tax_drop_cd - dt)
	crit_vamp_cd = maxf(0.0, crit_vamp_cd - dt)
	if rage_time > 0.0:
		rage_time = maxf(0.0, rage_time - dt)
		if rage_time <= 0.0: rage_stacks = 0
	if has_relic(Relics.Id.VINYL_CLOCK):
		vinyl_timer += dt
		if vinyl_timer >= 8.0:
			vinyl_timer -= 8.0
			for id in WEAPON_IDS:
				if cds[id] > 0.0: cds[id] *= 0.60
			_fx("ring", player, player, 84.0, "ffcf37", 0.30)
	if has_relic(Relics.Id.FROST_STAGE):
		frost_relic_timer += dt
		if frost_relic_timer >= 6.0:
			frost_relic_timer -= 6.0
			var cands: Array[Chick] = []
			for e in enemies:
				if e != boss and not e.converted and not e.undercover and e.life > 0: cands.append(e)
			for k in mini(4, cands.size()):
				var pick: Chick = cands.pop_at(rng.randi_range(0, cands.size() - 1))
				apply_stun(pick, 1.2)
				_fx("ring", pick.pos, pick.pos, 42.0, "77ecff", 0.28)
	dash_cd = maxf(0,dash_cd-dt)
	var dash_ended:=dash_left>0 and dash_left<=dt
	if dash_ended and has_relic(Relics.Id.IRON_SEAL):
		_fx("ring", player, player, 180.0, "ffd84d", 0.34)
		for e in weapon_targets():
			if e.converted or e.undercover or e.life <= 0: continue
			if e.pos.distance_to(player) <= 180.0 + e.radius():
				if e != boss: apply_stun(e, 0.8)
				_apply_damage(e, -1, maxi(1, roundi(26.0 * power())), false, 45.0, false)
	dash_left = maxf(0,dash_left-dt)
	var pre_hype_rate := haste()
	hype.in_spotlight = hype.contains_player(self)
	if pose and hype.try_pose(self):
		if hero_id == Heroes.Id.DJ:
			for wid in WEAPON_IDS:
				if gear[wid] > 0 and Catalog.has_tag(wid, Catalog.Tag.AREA):
					cds[wid] = 0.0
		synergy.on_pose(self)
		if guard: guard.on_pose(self)
		if _step_boss_death(0.0): return
	hype.step(self, dt)
	_rescale_attack(pre_hype_rate)
	moving = move.length_squared()>0.01 and hype.pose_left <= 0.0
	if moving and dash_left<=0:
		heading = move.normalized()
		if absf(heading.x)>0.1: face=signf(heading.x)
	var sleepy := passive.step(self,dt)
	if sleepy or (dash and events.can_dash() and dash_cd<=0 and hype.pose_left<=0):
		if not sleepy: dash_cd = cooldown()
		passive.bumped.clear()
		dash_left = 0.16
		invincible = maxf(invincible,0.32)
		synergy.on_dash(self)
		passive.on_dash(self)
		if ranks[Talent.DASH_HEAL] > 0:
			dash_heal_count += 1
			if dash_heal_count >= 12:
				dash_heal_count -= 12
				hp = mini(max_hp(), hp + 12)
				_fx("heal", player, player, 0, "68ffa5", 0.5)
		if gear[Item.DASH_SPARK] > 0:
			var seen: Array = []
			var at := player
			for arc_i in (2 + gear[Item.DASH_SPARK]):
				var nxt := weapon_target(at, 260.0, false, seen)
				if not nxt: break
				seen.append(nxt)
				_fx("bolt", at, nxt.pos, 0.0, "65edff", 0.22)
				_apply_damage(nxt, -1, maxi(1, roundi(18.0 * power())), false, 24.0, false)
				at = nxt.pos
		if graphics: dashed.emit()
	if hype.pose_left <= 0.0 and (moving or dash_left>0):
		var distance := 875.0*dash_distance_scale()*minf(dt,dash_left) if dash_left>0 else speed()*dt
		if dash_left <= 0:
			if chilled: distance *= Foes.ICE_FACTOR
			if guard and guard.in_oil(player): distance *= BossChef.OIL_FACTOR
		var dash_start := player
		player=props.adjust_move(self,player,(player+heading*distance).clamp(PLAY_MIN,PLAY_MAX),dt)
		if gear[Item.KNEE_PAD] > 0:
			move_dist += dash_start.distance_to(player)
			if move_dist >= 160.0:
				move_dist -= 160.0
				knee_charged = true
		if dash_left>0: passive.shoulder(self,dash_start)
	props.step(self,dt)
	if hp <= 0: return
	spawn_clock += dt * hype.spawn_rate_mult()
	# Standing under the light can advance the wave clock by up to half a stage.
	# Replay the late waves only when needed, without consuming another RNG stream.
	var duration := StageCfg.stage_duration(stage)
	if spawn_clock >= duration and elapsed < duration and not spawn_times.is_empty() and spawn_times.back() < duration:
		var half := duration * 0.5
		for i in range(spawn_times.bsearch(half), spawn_times.size()):
			spawn_times.append(spawn_times[i] + half)
			spawn_queue.append(spawn_queue[i])
	while spawn_index<spawn_times.size() and spawn_clock>=spawn_times[spawn_index]:
		if enemies.size() >= _wave_cap():
			break
		var kind := spawn_queue[spawn_index]
		_spawn(0 if kind==3 and pea_count>=PEA_CAP else kind)
		props.consider_spawn(enemies.back())
		_roll_elite(enemies.back())
		spawn_index+=1
	var rate_before:=haste()
	_passives(dt,dash_ended)
	synergy.step(self, dt)
	if _step_boss_death(0.0): return
	if hp<=0: return
	_attack(dt)
	if _step_boss_death(0.0): return
	_projectiles(dt)
	if hp <= 0: return
	if _step_boss_death(0.0): return
	if frame%4==0: _space_crowd()
	_landings(dt)
	_rally()
	# Detonations and fan conversions may remove multiple enemies during traversal.
	for foe: Chick in enemies.duplicate():
		if not enemies.has(foe) or foe.life <= 0: continue
		var start: Vector2 = foe.pos
		_advance(foe,dt)
		if foe.life > 0 and foe.affix == Affix.FROST and foe.aura_cd <= 0 and foe.pos != start:
			ice_fields.append({"p":start,"left":2.2})
			foe.aura_cd = 0.45
	if hp <= 0: return
	special.step(self,dt)
	_pickup(dt)
	bounty.step(self)
	_rescale_attack(rate_before)
	if hp>0:
		roll()
		if _can_finish() and options.is_empty(): _finish()

# Attack effects use the same source weapon and damage pipeline as direct hits.
func _fx(kind:String,p:Vector2,end:Vector2,r:float,color:String,life:=0.26) -> void:
	if graphics and extra_fx and effects.size()<110:
		effects.append({"kind":kind,"p":p,"end":end,"r":r,"color":Color(color),"life":life,"total":life})

func _burst(p: Vector2, r: float, id: int, strength: float, color: String, force := 0.0) -> void: Weapons.burst(self, p, r, id, strength, color, force)

func drone_count() -> int: return Weapons.drone_count(self)

func drone_position(index: int) -> Vector2: return Weapons.drone_position(self, index)

func _passives(dt: float, ended_dash: bool) -> void: Weapons.step_passives(self, dt, ended_dash)
