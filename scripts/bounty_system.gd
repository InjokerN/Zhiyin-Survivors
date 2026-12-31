extends RefCounted

enum Kind { SPOTLIGHT, COMBO, POSE, KILLS, NO_HIT, ELITE }

var active_kind := -1
var target := 0
var progress := 0
var completed := false
var failed := false
var completed_total := 0
var stage_hits := 0
var start_kills := 0
var start_poses := 0
var start_captures := 0
var start_elites := 0
var rng := RandomNumberGenerator.new()

func seed_run(seed_val: int) -> void:
	rng.seed = seed_val ^ 0x55B0A71
	completed_total = 0

func start_stage(sim) -> void:
	completed = false
	failed = false
	stage_hits = 0
	start_kills = sim.score
	start_poses = sim.pose_count
	start_captures = sim.capture_count
	start_elites = sim.elite_kills
	var pool: Array[int] = [Kind.SPOTLIGHT, Kind.COMBO, Kind.POSE, Kind.KILLS, Kind.NO_HIT]
	if not sim.hype.has_spot: pool.erase(Kind.SPOTLIGHT)
	if sim.stage >= 2:
		pool.append(Kind.ELITE)
	active_kind = pool[rng.randi_range(0, pool.size() - 1)]
	progress = 0
	match active_kind:
		Kind.SPOTLIGHT: target = 1
		Kind.COMBO: target = mini(30, 14 + sim.stage)
		Kind.POSE: target = 2
		Kind.KILLS: target = mini(55, 14 + sim.stage * 2)
		Kind.NO_HIT: target = 18
		Kind.ELITE: target = 1

func title() -> String:
	match active_kind:
		Kind.SPOTLIGHT: return "C位霸主"
		Kind.COMBO: return "连击狂潮"
		Kind.POSE: return "铁山舞王"
		Kind.KILLS: return "清场达人"
		Kind.NO_HIT: return "无伤秀场"
		Kind.ELITE: return "精英猎手"
	return ""

func status_text() -> String:
	if active_kind < 0: return ""
	if completed: return "悬赏达成  已领奖!"
	if failed: return "悬赏失败"
	match active_kind:
		Kind.SPOTLIGHT: return "抢占 C 位  %d/%d" % [progress, target]
		Kind.COMBO: return "达成连击  %d/%d" % [progress, target]
		Kind.POSE: return "释放 Pose  %d/%d" % [progress, target]
		Kind.KILLS: return "击退黑子  %d/%d" % [progress, target]
		Kind.NO_HIT: return "无伤坚持  %d/%ds" % [progress, target]
		Kind.ELITE: return "击杀精英  %d/%d" % [progress, target]
	return ""

func on_hurt() -> void:
	stage_hits += 1
	if active_kind == Kind.NO_HIT and not completed:
		failed = true

func step(sim) -> void:
	if active_kind < 0 or completed or failed:
		return
	match active_kind:
		Kind.SPOTLIGHT:
			progress = maxi(0, sim.capture_count - start_captures)
		Kind.COMBO:
			progress = maxi(progress, sim.combo)
		Kind.POSE:
			progress = maxi(0, sim.pose_count - start_poses)
		Kind.KILLS:
			progress = maxi(0, sim.score - start_kills)
		Kind.NO_HIT:
			progress = mini(target, floori(sim.elapsed))
		Kind.ELITE:
			progress = maxi(0, sim.elite_kills - start_elites)
	if progress >= target:
		_complete(sim)

func _complete(sim) -> void:
	completed = true
	completed_total += 1
	var boost: float = sim.bounty_reward_scale()
	var corn := roundi((20 + sim.stage) * boost)
	corn = sim.income(corn, false)
	sim.hype.add_heat(18.0 * boost, sim)
	match active_kind:
		Kind.SPOTLIGHT, Kind.ELITE:
			sim.hp = mini(sim.max_hp(), sim.hp + 15)
		Kind.POSE, Kind.NO_HIT:
			sim.shield_charges = mini(sim.max_shield_charges(), sim.shield_charges + 1)
		Kind.KILLS:
			sim.xp += roundi(20.0 * sim.xp_scale())
	sim._fx("ring", sim.player, sim.player, 110.0, "ffd84d", 0.42)
	sim.hype.push_topic("#悬赏达成 +%d玉米#" % corn, sim)
