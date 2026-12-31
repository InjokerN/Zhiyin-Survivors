extends RefCounted

const Foes := preload("res://scripts/enemy_catalog.gd")

const DURATION := 60.0
const STAGES := [
	"阳光练习场","热身篮球馆","练习生排练厅","中分打磨间","保安巡逻场",
	"落日大排档","黑料茶话会","水军菜市场","流量小吃街","总编编辑部",
	"鬼畜备菜间","电音灶台区","倒放冷库房","鬼畜剪辑室","鬼畜主厨堂",
	"红毯入场口","闪光长廊道","狗仔埋伏圈","星光晚宴厅","巨兽片场区",
	"巅峰彩排台","黑红决胜夜","全网沸腾厅","总决赛前夜","巅峰出道夜"
]
const WALK := [1.0,1.018,1.036]
const BURST := [4,4,4]
const WAVES := []

const BOSS_SPECS := {
	4: {"name":"场馆防伪保安","short":"保安","hp":1620,"def_mult":0.9,"atk_mult":0.9,"speed_mult":1.0,"size_mult":1.0,"entry_at":15.0,"kill_bonus":30,"drop_coins":15},
	9: {"name":"营销号总编","ai":&"editor","short":"总编","hp":4320,"def_mult":1.2,"atk_mult":1.1,"speed_mult":1.08,"size_mult":1.06,"entry_at":14.0,"kill_bonus":45,"drop_coins":20},
	14: {"name":"鬼畜剪辑厨神","ai":&"chef","short":"厨神","hp":7800,"def_mult":1.3,"atk_mult":1.2,"speed_mult":1.14,"size_mult":1.10,"entry_at":14.0,"kill_bonus":60,"drop_coins":25},
	19: {"name":"狗仔巨兽","ai":&"paparazzi","short":"巨兽","hp":12880,"def_mult":1.4,"atk_mult":1.3,"speed_mult":1.20,"size_mult":1.15,"entry_at":13.0,"kill_bonus":75,"drop_coins":30},
	24: {"name":"黑金黑粉王","ai":&"king","short":"黑粉王","hp":21750,"def_mult":1.5,"atk_mult":1.4,"speed_mult":1.26,"size_mult":1.22,"entry_at":12.0,"kill_bonus":100,"drop_coins":40},
}

static func stage_count() -> int:
	return STAGES.size()

static func last_stage() -> int:
	return STAGES.size() - 1

static func is_final_stage(s: int) -> bool:
	return s >= last_stage()

static func is_boss_stage(s: int) -> bool:
	return s >= 0 and s <= last_stage() and (s + 1) % 5 == 0

static func stage_name(s: int) -> String:
	return STAGES[clampi(s, 0, last_stage())]

static func stage_duration(s: int) -> float:
	if s <= 2: return 25.0
	if s == 4: return 40.0
	if s <= 8: return 30.0
	if s == 9: return 45.0
	if s == 24: return 60.0
	if s == 14 or s == 19: return 50.0
	return 45.0

static func act_theme(s: int) -> int:
	return [0,1,2,1,2][clampi(s / 5, 0, 4)]

static func boss_spec(s: int) -> Dictionary:
	return BOSS_SPECS.get(s, BOSS_SPECS[4])

static func boss_name(s: int) -> String:
	return String(boss_spec(s).name)

static func boss_short_name(s: int) -> String:
	return String(boss_spec(s).short)

static func boss_entry_time(s: int) -> float:
	return float(boss_spec(s).entry_at)

static func boss_kill_bonus(s: int) -> int:
	return int(boss_spec(s).kill_bonus)

static func boss_drop_coins(s: int) -> int:
	return int(boss_spec(s).drop_coins)

static func elapsed_total(s: int, cur_elapsed: float) -> float:
	var sum := 0.0
	for i in clampi(s, 0, stage_count()):
		sum += stage_duration(i)
	return sum + cur_elapsed

static func enemy_hp(s: int, kind: int) -> int:
	if kind == Foes.Kind.GUARD:
		return int(boss_spec(s).hp)
	var idx := clampi(s, 0, last_stage())
	return maxi(1, roundi(Foes.BASE_HP[kind] * (1.0 + 0.16 * idx + 0.015 * idx * idx)))

static func walk_scale(s: int) -> float:
	return 1.0 + 0.018 * clampi(s, 0, last_stage())

static func burst_size(s: int) -> int:
	return clampi(4 + clampi(s, 0, last_stage()) / 3, 4, 12)

static func clear_bonus(s: int) -> int:
	return 10 + s * 2

static func can_finish(s: int, elapsed: float, boss_defeated: bool) -> bool:
	if is_boss_stage(s): return boss_defeated or elapsed >= stage_duration(s)
	return elapsed >= stage_duration(s)

static func _weighted_pool(idx: int, period: int) -> Array:
	if idx == 0:
		if period == 0: return [[0, 100]]
		if period == 1: return [[0, 82], [4, 18]]
		return [[0, 58], [1, 24], [4, 10], [5, 8]]
	if idx == 1:
		return [[0, 44], [1, 22], [2, 8], [3, 10], [4, 8], [5, 8]]
	if idx == 2:
		return [[0, 34], [1, 20], [2, 8], [3, 10], [4, 8], [5, 8], [6, 6], [7, 6]]
	var pool := [[0, 22], [1, 16], [2, 6], [3, 7], [4, 6], [5, 6], [6, 5], [7, 5], [8, 5], [9, 4], [10, 4], [11, 4]]
	if idx >= 3:
		pool.append([14, 5])
		pool.append([28, 4])
	if idx >= 4:
		pool.append([15, 5])
		pool.append([29, 4])
	if idx >= 5:
		pool.append([16, 4])
		pool.append([22, 4])
		pool.append([30, 4])
	if idx >= 6:
		pool.append([17, 4])
		pool.append([23, 4])
		pool.append([31, 4])
	if idx >= 7:
		pool.append([18, 4])
		pool.append([32, 4])
	if idx >= 8:
		pool.append([19, 4])
		pool.append([34, 4])
	if idx >= 9:
		pool.append([24, 4])
		pool.append([35, 4])
	if idx >= 10:
		pool.append([20, 4])
		pool.append([36, 4])
	if idx >= 11:
		pool.append([25, 4])
		pool.append([37, 4])
	if idx >= 12:
		pool.append([21, 3])
		pool.append([33, 3])
	if idx >= 13:
		pool.append([26, 3])
		pool.append([38, 3])
	if idx >= 15:
		pool.append([27, 3])
		pool.append([39, 3])
	if idx >= 17:
		pool.append([40, 3])
	# Replace a share of the original wave without increasing its size.
	if idx >= 5: pool.append([Foes.Kind.WEAVER, 4])
	if idx >= 6: pool.append([Foes.Kind.PINWHEEL, 4])
	if idx >= 7: pool.append([Foes.Kind.PATCHER, 4])
	if idx >= 8: pool.append([Foes.Kind.SKIPPER, 4])
	if idx >= 9: pool.append([Foes.Kind.SCISSORS, 4])
	if idx >= 10: pool.append([Foes.Kind.FERRY, 4])
	if idx >= 11: pool.append([Foes.Kind.MINE, 4])
	if idx >= 12: pool.append([Foes.Kind.MAGNETAR, 4])
	if idx >= 13: pool.append([Foes.Kind.SPLITSHOT, 4])
	if idx >= 15: pool.append([Foes.Kind.MARSHAL, 4])
	if idx >= 17: pool.append([Foes.Kind.FROST_RAIL, 4])
	if idx >= 19: pool.append([Foes.Kind.GONG, 4])
	return pool

static func _pick_weighted(pool: Array, wave_rng: RandomNumberGenerator) -> int:
	var total := 0
	for entry in pool:
		total += int(entry[1])
	var roll := wave_rng.randi_range(1, total)
	for entry in pool:
		roll -= int(entry[1])
		if roll <= 0:
			return int(entry[0])
	return int(pool[0][0])

static func enemy_defense(s:int, kind:int, danger:int) -> float:
	return (Foes.BASE_DEF[kind] + floori(s / 6.0) + danger) * 1.2

static func wave_count(s:int) -> int:
	# Boss rounds are longer. A shorter following round must still add enemies.
	var total := 0
	for i in range(clampi(s,0,last_stage())+1):
		var rate := (1.24 + 0.06*i) * (1.0 + 0.015*i)
		var amount := stage_duration(i) * rate * (0.75 if i<5 else 1.0)
		total = maxi(total+2,roundi(amount))
	return total

static func prepare_waves(s: int, wave_rng: RandomNumberGenerator, spawn_queue: Array[int], spawn_times: Array[float]) -> void:
	spawn_queue.clear()
	spawn_times.clear()
	var idx := clampi(s, 0, last_stage())
	var dur := stage_duration(idx)
	var p_len := dur / 4.0
	var total := wave_count(idx)
	var burst := burst_size(idx)
	var weights := [0.20, 0.23, 0.27, 0.30]
	var remaining := total
	for period in 4:
		var count := remaining if period == 3 else maxi(1, roundi(total * weights[period]))
		remaining -= count
		var pool := _weighted_pool(idx, period)
		var batch: Array[int] = []
		if idx>=3 and (period==0 or (period==1 and idx<5)):
			# The shorter first wave may no longer fit the original twelve types.
			for entry in pool:
				if batch.size()>=count: break
				if period==1 and (entry[0]>=12 or entry[0] in spawn_queue): continue
				batch.append(int(entry[0]))
		while batch.size() < count:
			var kind := _pick_weighted(pool, wave_rng)
			batch.insert(wave_rng.randi_range(0, batch.size()), kind)
		var span := maxf(0.1, p_len - 0.15)
		for j in batch.size():
			spawn_queue.append(batch[j])
			var due := (j / burst) * burst * span / maxf(1.0, float(batch.size())) + 0.04 * (j % burst)
			due = minf(due, span)
			spawn_times.append(minf(dur - 0.01, period * p_len + due))
