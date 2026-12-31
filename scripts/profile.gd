extends RefCounted

const Catalog := preload("res://scripts/gear_catalog.gd")
const Item := Catalog.Item

const SAVE_VERSION := 1
const DANGER_MAX := 5
const HERO_COSTS := {3: 20, 4: 30, 5: 40}
const WEAPON_COSTS := {Item.ROPE: 15, Item.DUNK_HOOP: 20, Item.REPORT: 20, Item.STATEMENT: 25}
const SKIN_COSTS := {1: 30}
const DANGER_UNLOCK_COST := 25
const ACHIEVEMENT_BONUS := 10

# [id, name, desc]
const ACHIEVEMENTS := [
	["first_stage", "初登练习室", "通过第 1 关"],
	["two_half", "练习时长两年半", "单局触发 150 秒「两年半觉醒」"],
	["c_spot", "舞台绝对 C 位", "单局成功抢占聚光灯 C 位"],
	["viral", "全网爆红", "单局热度满 100 触发顶流觉醒"],
	["pose_master", "铁山定格大师", "单局释放 3 次摆 Pose"],
	["first_evo", "黄金进化", "完成任意一把武器进化"],
	["synergy4", "羁绊全开", "激活任意 4 件套主题羁绊"],
	["fan_convert", "真香安利王", "单局触发至少 1 次黑转粉自爆"],
	["boss_guard", "掀翻保安帽", "正面击杀第 5 关场馆防伪保安"],
	["boss_editor", "总编蓝屏了", "正面击杀第 10 关营销号总编"],
	["boss_chef", "厨神翻锅", "正面击杀第 15 关鬼畜剪辑厨神"],
	["boss_paparazzi", "颜值反杀镜头", "正面击杀第 20 关狗仔巨兽"],
	["true_ending", "登顶顶流", "击杀第 25 关黑金黑粉王达成真结局"],
	["survive_ending", "体面守擂", "守满 25 关达成普通结局"],
	["debut_exam", "出道考核通过", "在危险度 ≥ 1 下通关全部 25 关"],
	["bounty_hunter", "热搜悬赏王", "单局完成至少 3 次舞台悬赏"],
	["relic_collector", "顶流圣物收藏家", "单局收集至少 3 件 Boss 圣物"],
	["synergy6", "六件套封神", "激活任意 6 件套终极主题羁绊"],
	["arsenal_master", "五武齐鸣", "通过圣物同时装备 5 把武器"],
	["combo_king", "百连唱跳神", "单局达成 100 连击"],
	["iron_defense", "铜墙铁壁", "单局防御力达到 25 及以上"],
	["shopaholic", "小卖部大户", "单局累计刷新商店 10 次"],
	["hoarder_30", "饰品百宝箱", "单局持有至少 30 件饰品"],
	["tradeoff_master", "极致流派", "携带 ≥3 件权衡饰品并过关"],
	["evo_trio", "三武超进化", "单局完成至少 3 把武器进化"],
	["rich_tycoon", "玉米大富翁", "单局累计赚取 600 玉米"],
	["danger3", "高危出道", "在危险度 ≥ 3 下通关全部 25 关"],
	["tank_survivor", "血牛练习生", "单局最大生命达到 260 及以上"],
	["kill_1000", "千黑斩", "单局击退至少 1000 名小黑子"],
	["event_veteran", "热搜常客", "单局经历至少 12 次随机事件"],
	["hotpot_chef", "火锅大厨", "灼烧倍率达到 2.0 以上"],
	["evo_master", "超进化大师", "单局完成至少 4 把武器进化"],
	["dodge_master", "闪避达人", "单局闪避率达到 30% 及以上"],
	["relic_hoarder", "圣物大藏家", "单局收集至少 5 件 Boss 圣物"],
	["frost_control", "极寒控场", "冰控增伤倍率达到 2.0 以上"],
	["convert_frenzy", "黑转粉狂潮", "单局触发至少 10 次黑转粉自爆"],
	["shield_captain", "满盾场务", "护盾上限达到 5 层及以上"],
	["viral_star", "高热顶流", "单局热度获取倍率达到 1.8 以上"],
	["all_round_idol", "全能练习生", "单局持有至少 45 件饰品"],
]

var save_path := "user://save.json"
var legacy_path := "user://court.cfg"
var enforce_locks := true

var version := SAVE_VERSION
var best := 0
var muted := false
var bgm_volume := 0.75
var sfx_volume := 0.85
var bgm_muted := false
var sfx_muted := false
var shake := true
var numbers := true
var effects := true
var pixel_mode := false
var pixel_size := 1
var retro_color := true
var feathers := 0
var total_runs := 0
var total_wins := 0
var max_danger_unlocked := 0
var danger := 0
var unlocked_heroes: Array[int] = [0, 1, 2]
var unlocked_weapons: Array[int] = []
var unlocked_skins: Array[int] = [0]
var equipped_skin := 0
var achievements: Dictionary = {}
var _settled_runs: Dictionary = {}

var last_feathers := 0
var last_new_achievements: Array[String] = []
var corrupted_recovered := false
var storage_notice := ""
var recovered_backup := false
var save_failed := false
var migrated_legacy := false

func reset_defaults() -> void:
	version = SAVE_VERSION
	best = 0
	muted = false
	bgm_volume = 0.75
	sfx_volume = 0.85
	bgm_muted = false
	sfx_muted = false
	shake = true
	numbers = true
	effects = true
	pixel_mode = false
	pixel_size = 1
	retro_color = true
	feathers = 0
	total_runs = 0
	total_wins = 0
	max_danger_unlocked = 0
	danger = 0
	unlocked_heroes = [0, 1, 2]
	unlocked_weapons = []
	unlocked_skins = [0]
	equipped_skin = 0
	achievements = {}

func _int_list(raw, fallback: Array[int]) -> Array[int]:
	if typeof(raw) != TYPE_ARRAY:
		return fallback.duplicate()
	var out: Array[int] = []
	for v in raw:
		var iv := int(v)
		if iv not in out:
			out.append(iv)
	return out

func _valid_number(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT, TYPE_FLOAT] and is_finite(float(value)) and float(value) == floorf(float(value)) and absf(float(value)) < 9.0e15

func _read_checked(path: String) -> Variant:
	if not FileAccess.file_exists(path): return null
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK or typeof(parser.data) != TYPE_DICTIONARY:
		return null
	var data: Dictionary = parser.data
	# Unknown fields alone cannot establish that this is a player save.
	var recognized := false
	for key in to_dict():
		if data.has(key):
			recognized = true
			break
	if not recognized: return null
	for key in ["version","best","feathers","total_runs","total_wins","max_danger_unlocked","danger","equipped_skin"]:
		if data.has(key) and not _valid_number(data[key]): return null
	for key in ["muted","bgm_muted","sfx_muted","shake","numbers","effects"]:
		if data.has(key) and typeof(data[key]) != TYPE_BOOL: return null
	for key in ["unlocked_heroes","unlocked_weapons","unlocked_skins"]:
		if not data.has(key): continue
		if typeof(data[key]) != TYPE_ARRAY: return null
		for value in data[key]:
			if not _valid_number(value): return null
	if data.has("achievements"):
		if typeof(data.achievements) != TYPE_DICTIONARY: return null
		for key in data.achievements:
			if typeof(data.achievements[key]) != TYPE_BOOL: return null
	return data

func load_data(persist := true) -> void:
	reset_defaults()
	corrupted_recovered = false
	recovered_backup = false
	storage_notice = ""
	save_failed = false
	migrated_legacy = false
	if not persist:
		return
	if FileAccess.file_exists(save_path) or FileAccess.file_exists(save_path + ".bak"):
		var data: Variant = _read_checked(save_path)
		if data != null:
			_apply_dict(data)
			return
		corrupted_recovered = true
		data = _read_checked(save_path + ".bak")
		if data != null:
			_apply_dict(data)
			recovered_backup = true
			storage_notice = "主存档异常，已读取上一次备份"
		else:
			storage_notice = "存档异常，已保留原件，暂用初始进度"
		return
	if FileAccess.file_exists(legacy_path):
		var cfg := ConfigFile.new()
		if cfg.load(legacy_path) == OK:
			var legacy_best: Variant = cfg.get_value("stats", "best3", 0)
			if _valid_number(legacy_best): best = maxi(0, int(legacy_best))
			muted = bool(cfg.get_value("audio", "mute", false))
			shake = bool(cfg.get_value("display", "shake", true))
			numbers = bool(cfg.get_value("display", "numbers", true))
			effects = bool(cfg.get_value("display", "effects", true))
			_read_style({"pixel_mode":cfg.get_value("display","pixel_mode",false),
				"pixel_size":cfg.get_value("display","pixel_size",1),
				"retro_color":cfg.get_value("display","retro_color",true)})
			migrated_legacy = true
			save_data(true)

# Cosmetic settings must never invalidate the rest of a player's progress.
func _read_style(d:Dictionary) -> void:
	if typeof(d.get("pixel_mode"))==TYPE_BOOL: pixel_mode = d.pixel_mode
	if _valid_number(d.get("pixel_size")): pixel_size = clampi(int(d.pixel_size),0,2)
	if typeof(d.get("retro_color"))==TYPE_BOOL: retro_color = d.retro_color

func _apply_dict(d: Dictionary) -> void:
	_read_style(d)
	version = maxi(1, int(d.get("version", SAVE_VERSION)))
	best = maxi(0, int(d.get("best", 0)))
	muted = bool(d.get("muted", false))
	bgm_volume = clampf(float(d.get("bgm_volume", 0.75)), 0.0, 1.0)
	sfx_volume = clampf(float(d.get("sfx_volume", 0.85)), 0.0, 1.0)
	bgm_muted = bool(d.get("bgm_muted", false))
	sfx_muted = bool(d.get("sfx_muted", false))
	shake = bool(d.get("shake", true))
	numbers = bool(d.get("numbers", true))
	effects = bool(d.get("effects", true))
	feathers = maxi(0, int(d.get("feathers", 0)))
	total_runs = maxi(0, int(d.get("total_runs", 0)))
	total_wins = maxi(0, int(d.get("total_wins", 0)))
	max_danger_unlocked = clampi(int(d.get("max_danger_unlocked", 0)), 0, DANGER_MAX)
	danger = clampi(int(d.get("danger", 0)), 0, max_danger_unlocked)
	unlocked_heroes = _int_list(d.get("unlocked_heroes", [0, 1, 2]), [0, 1, 2])
	for base_h in [0, 1, 2]:
		if base_h not in unlocked_heroes: unlocked_heroes.append(base_h)
	unlocked_weapons = _int_list(d.get("unlocked_weapons", []), [])
	unlocked_skins = _int_list(d.get("unlocked_skins", [0]), [0])
	if 0 not in unlocked_skins: unlocked_skins.append(0)
	equipped_skin = int(d.get("equipped_skin", 0))
	if equipped_skin not in unlocked_skins: equipped_skin = 0
	var ach = d.get("achievements", {})
	achievements = {}
	if typeof(ach) == TYPE_DICTIONARY:
		for k in ach:
			if bool(ach[k]): achievements[String(k)] = true

func to_dict() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"best": best,
		"muted": muted,
		"bgm_volume": bgm_volume,
		"sfx_volume": sfx_volume,
		"bgm_muted": bgm_muted,
		"sfx_muted": sfx_muted,
		"shake": shake,
		"numbers": numbers,
		"effects": effects,
		"pixel_mode": pixel_mode,
		"pixel_size": pixel_size,
		"retro_color": retro_color,
		"feathers": feathers,
		"total_runs": total_runs,
		"total_wins": total_wins,
		"max_danger_unlocked": max_danger_unlocked,
		"danger": danger,
		"unlocked_heroes": unlocked_heroes,
		"unlocked_weapons": unlocked_weapons,
		"unlocked_skins": unlocked_skins,
		"equipped_skin": equipped_skin,
		"achievements": achievements,
	}

func save_data(persist := true) -> bool:
	if not persist: return false
	save_failed = not _write_verified()
	if save_failed:
		storage_notice = "进度保存失败，请检查磁盘空间和目录权限"
	elif not corrupted_recovered or storage_notice.begins_with("进度保存失败"):
		storage_notice = ""
	return not save_failed

func _write_verified() -> bool:
	var path := ProjectSettings.globalize_path(save_path)
	var dir := path.get_base_dir()
	if DirAccess.make_dir_recursive_absolute(dir) != OK: return false
	var temp := path + ".tmp"
	var f := FileAccess.open(temp, FileAccess.WRITE)
	if f == null: return false
	var payload := JSON.stringify(to_dict(), "\t")
	f.store_string(payload)
	f.flush()
	var written := f.get_error() == OK
	f.close()
	if not written or FileAccess.get_file_as_string(temp) != payload or _read_checked(temp) == null:
		return false
	if FileAccess.file_exists(path):
		if _read_checked(path) != null:
			var backup := path + ".bak"
			if DirAccess.copy_absolute(path, backup + ".tmp") != OK: return false
			if _read_checked(backup + ".tmp") == null: return false
			if DirAccess.rename_absolute(backup + ".tmp", backup) != OK: return false
		else:
			var bad := path + ".corrupt"
			var n := 0
			while FileAccess.file_exists(bad):
				n += 1
				bad = path + ".corrupt." + str(n)
			if DirAccess.copy_absolute(path, bad) != OK: return false
	return DirAccess.rename_absolute(temp, path) == OK

func is_hero_unlocked(id: int) -> bool:
	if id < 0 or id >= preload("res://scripts/hero_style.gd").NAMES.size(): return false
	return not enforce_locks or not HERO_COSTS.has(id) or id in unlocked_heroes

func is_weapon_unlocked(id: int) -> bool:
	if not enforce_locks or not WEAPON_COSTS.has(id): return true
	return id in unlocked_weapons

func is_skin_unlocked(id: int) -> bool:
	if not enforce_locks: return true
	return id in unlocked_skins

func locked_shop_weapons() -> Array[int]:
	var out: Array[int] = []
	if not enforce_locks: return out
	for w in WEAPON_COSTS:
		if w not in unlocked_weapons:
			out.append(int(w))
	return out

func unlock_hero(id: int, persist := true) -> bool:
	if not HERO_COSTS.has(id) or id in unlocked_heroes: return false
	var cost := int(HERO_COSTS[id])
	if feathers < cost: return false
	feathers -= cost
	unlocked_heroes.append(id)
	save_data(persist)
	return true

func unlock_weapon(id: int, persist := true) -> bool:
	if not WEAPON_COSTS.has(id) or id in unlocked_weapons: return false
	var cost := int(WEAPON_COSTS[id])
	if feathers < cost: return false
	feathers -= cost
	unlocked_weapons.append(id)
	save_data(persist)
	return true

func unlock_skin(id: int, persist := true) -> bool:
	if not SKIN_COSTS.has(id) or id in unlocked_skins: return false
	var cost := int(SKIN_COSTS[id])
	if feathers < cost: return false
	feathers -= cost
	unlocked_skins.append(id)
	equipped_skin = id
	save_data(persist)
	return true

func unlock_next_danger(persist := true) -> bool:
	if max_danger_unlocked >= DANGER_MAX: return false
	if feathers < DANGER_UNLOCK_COST: return false
	feathers -= DANGER_UNLOCK_COST
	max_danger_unlocked += 1
	danger = max_danger_unlocked
	save_data(persist)
	return true

func select_danger(level: int) -> void:
	var cap := DANGER_MAX if not enforce_locks else max_danger_unlocked
	danger = clampi(level, 0, cap)

func _grant_achievement(id: String) -> bool:
	if achievements.get(id, false): return false
	achievements[id] = true
	feathers += ACHIEVEMENT_BONUS
	last_new_achievements.append(id)
	return true

func achievement_count() -> int:
	return achievements.size()

func evaluate_achievements(sim) -> Array[String]:
	last_new_achievements = []
	if sim.stage >= 1 or sim.shopping or sim.won: _grant_achievement("first_stage")
	if sim.events.awake_triggered: _grant_achievement("two_half")
	if sim.capture_count > 0: _grant_achievement("c_spot")
	if sim.star_count > 0: _grant_achievement("viral")
	if sim.pose_count >= 3: _grant_achievement("pose_master")
	if not sim.evolved.is_empty(): _grant_achievement("first_evo")
	sim.remember_loadout()
	if sim.peak_synergy_count >= 4: _grant_achievement("synergy4")
	if sim.converted_detonations > 0: _grant_achievement("fan_convert")
	if 4 in sim.bosses_killed: _grant_achievement("boss_guard")
	if 9 in sim.bosses_killed: _grant_achievement("boss_editor")
	if 14 in sim.bosses_killed: _grant_achievement("boss_chef")
	if 19 in sim.bosses_killed: _grant_achievement("boss_paparazzi")
	if sim.won and sim.stage_outcome == &"kill": _grant_achievement("true_ending")
	if sim.won and sim.stage_outcome == &"survive": _grant_achievement("survive_ending")
	if sim.won and sim.danger >= 1: _grant_achievement("debut_exam")
	if sim.bounty.completed_total >= 3: _grant_achievement("bounty_hunter")
	if sim.relics.size() >= 3: _grant_achievement("relic_collector")
	if sim.peak_synergy_count >= 6: _grant_achievement("synergy6")
	if sim.peak_weapon_count >= 5: _grant_achievement("arsenal_master")
	if sim.peak_combo >= 100: _grant_achievement("combo_king")
	if sim.defense() >= 25: _grant_achievement("iron_defense")
	if sim.total_rerolls >= 10: _grant_achievement("shopaholic")
	if sim.total_accessories() >= 30: _grant_achievement("hoarder_30")
	var trade_cnt := 0
	for tid in Catalog.TRADEOFF_ACCESSORIES:
		trade_cnt += int(sim.gear[tid])
	if trade_cnt >= 3 and (sim.stage >= 1 or sim.shopping or sim.won): _grant_achievement("tradeoff_master")
	if sim.evolved.size() >= 3: _grant_achievement("evo_trio")
	if sim.earned >= 600: _grant_achievement("rich_tycoon")
	if sim.won and sim.danger >= 3: _grant_achievement("danger3")
	if sim.max_hp() >= 260: _grant_achievement("tank_survivor")
	if sim.score >= 1000: _grant_achievement("kill_1000")
	if sim.events.random_count >= 12: _grant_achievement("event_veteran")
	if sim.burn_mult() >= 2.0: _grant_achievement("hotpot_chef")
	if sim.evolved.size() >= 4: _grant_achievement("evo_master")
	if sim.dodge_pct() >= 30: _grant_achievement("dodge_master")
	if sim.relics.size() >= 5: _grant_achievement("relic_hoarder")
	if sim.frost_bonus_scale() >= 2.0: _grant_achievement("frost_control")
	if sim.converted_detonations >= 10: _grant_achievement("convert_frenzy")
	if sim.max_shield_charges() >= 5: _grant_achievement("shield_captain")
	if sim.heat_gain_scale() >= 1.8: _grant_achievement("viral_star")
	if sim.total_accessories() >= 45: _grant_achievement("all_round_idol")
	return last_new_achievements

func settle_run(sim, persist := true) -> int:
	var rid: String = str(sim.run_uid)
	if _settled_runs.has(rid):
		return 0
	_settled_runs[rid] = true
	total_runs += 1
	best = maxi(best, int(sim.score))
	var cleared: int = int(sim.stage) + (1 if sim.won else 0)
	var base: int = cleared * 3 + int(sim.bosses_killed.size()) * 8
	if sim.won:
		total_wins += 1
		base += 30 if sim.stage_outcome == &"kill" else 15
		if sim.danger >= max_danger_unlocked and max_danger_unlocked < DANGER_MAX:
			max_danger_unlocked += 1
	var mult := 1.0 + 0.25 * float(sim.danger)
	var gained := maxi(5, roundi(base * mult))
	feathers += gained
	evaluate_achievements(sim)
	last_feathers = gained + last_new_achievements.size() * ACHIEVEMENT_BONUS
	save_data(persist)
	return last_feathers
