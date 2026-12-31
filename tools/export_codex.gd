extends SceneTree

const Gear = preload("res://scripts/gear_catalog.gd")
const Loadout = preload("res://scripts/loadout.gd")
const Heroes = preload("res://scripts/hero_catalog.gd")
const HeroStyle = preload("res://scripts/hero_style.gd")
const HeroPassives = preload("res://scripts/hero_passives.gd")
const Foes = preload("res://scripts/enemy_catalog.gd")
const StageCfg = preload("res://scripts/stage_config.gd")
const Relics = preload("res://scripts/relic_catalog.gd")
const Hype = preload("res://scripts/hype_system.gd")
const Events = preload("res://scripts/events.gd")
const StageSpecials = preload("res://scripts/stage_specials.gd")
const Profile = preload("res://scripts/profile.gd")
const Synergy = preload("res://scripts/synergy_system.gd")
const ShopState = preload("res://scripts/shop_state.gd")

const OUT_PATH := "res://tools/codex_data.json"

const HERO_FACTIONS := [
	"坤坤", "坤坤", "坤坤",
	"I坤", "I坤", "I坤",
	"幕后组", "幕后组", "幕后组"
]

const ACT_NAMES := [
	"第一幕·练习室",
	"第二幕·大排档",
	"第三幕·鬼畜厨房",
	"第四幕·红毯片场",
	"第五幕·巅峰出道夜"
]

const TAG_INFO := [
	[Gear.Tag.MELEE, "近战", "MELEE"],
	[Gear.Tag.RANGED, "远程", "RANGED"],
	[Gear.Tag.AREA, "范围", "AREA"],
	[Gear.Tag.EXPLOSIVE, "爆炸", "EXPLOSIVE"],
	[Gear.Tag.FIRE, "火焰", "FIRE"],
	[Gear.Tag.SUMMON, "召唤", "SUMMON"],
]

const ENEMY_AI_DESCS := [
	"基础近战小黑子，距离小于 177px 时每 2.0s 触发一次 1.05s 蓄力扑击（380 px/s）。",
	"移速极快（207）但血薄的突袭怪，会周期性蓄力破防冲刺，需及时横向走位或冲刺拉开。",
	"高血量高防御（DEF 5）的缓慢肉盾，正面硬扛能力强，擅长挤压走位空间。",
	"中远距离骚扰怪，会停下脚步向玩家方向发射红色黑弹（ENEMY_PEA），弹幕压力来源之一。",
	"自带前方 60° 扇形盾牌（SHIELD_ARC=π/3）的防弹怪，转向速度较慢，建议绕后或用范围/穿透打击。",
	"自爆型突击怪，接近玩家后触发 1.05s 引信（FUSE），在 115px 半径（BLAST）内引发高额爆炸（基础攻 22）。",
	"辅助治疗怪，每隔 2.8s（HEAL_CD）为 160px（HEAL_RANGE）内的友方敌人恢复生命，建议优先击杀。",
	"分裂母体，被击杀时会分裂出迷你水军（CHICK）继续围攻，需用范围伤害及时清场。",
	"高速隐身刺客，接近时进入 0.68s 隐身（CLOAK），随后 0.54s 预警（TELL）并以 710 px/s 突袭（STRIKE）。",
	"功能型骚扰怪，会吸附 142px（STEAL_RANGE）内掉落的玉米，击杀后才能夺回收益。",
	"远程抛射手，485px 内每 3.1s 向玩家抛射抛物线假篮球（飞行 0.94s，落点半径 72px，伤害 1.15×ATK）。",
	"光环指挥官，为周围 165px（AURA）内的敌人提供 1.28× 强化光环（BOOST），优先集火目标。",
	"由营销号母鸡/批量水军机分裂或 Boss 召唤产生的衍生小怪，体型小（12px）、移速快（143）、血量极低。",
	"第 5 关 Boss「场馆防伪保安」（及各关 Boss 占位模板），免疫普通波次刷怪，拥有独立阶段 AI。",
	"反串弹幕怪，蓄力 0.55s（TROLL_WINDUP）后每 2.7s（TROLL_CD）向玩家发射扇形或连发弹幕。",
	"吸血蹭流怪，在 240px 内每 2.2s 偷取玩家 -5 热度、回复自身 15% 最大生命，并加速 1.35× 持续 0.6s。",
	"高防慢速刷屏机，每 3.4s 在脚下铺设持续 3.5s 的减速区域，且 90px 内扣除玩家 -2 热度。",
	"拉踩喇叭怪，在 310px（HECKLE_RANGE）内蓄力 0.65s（HECKLE_WINDUP），每 3.8s 引爆 110px 声波。",
	"盗版山寨怪，在 360px 内每 3.6s 发射 1 发黑弹并向侧方瞬移 95px。",
	"营销吸血黑，在 220px 内每 3.5s 给自身加护盾，并为 150px 内友军回复 14% 最大生命。",
	"长焦狙击手，蓄力 0.85s（SNIPER_WINDUP）拉出预警线，每 3.1s（SNIPER_CD）发射高速高伤狙击弹。",
	"重甲冲锋车（DEF 7），蓄力 0.70s 后以 460 px/s 直线冲撞 0.45s，冷却 4.0s；撞到场地边界时会眩晕 0.8s。",
	"幽灵突袭怪，每 3.8s（PHANTOM_CD）相位闪烁或高速穿行，难以靠常规减速控制。",
	"键盘轰炸怪，每 3.4s 在玩家两侧（±58px）同时抛射 2 发范围炸弹（1.15×ATK）。",
	"控评鼓手辅助，每 4.2s 强化 180px 内友军并最多为 2 名无盾友军赋予护盾。",
	"冷暴力冰黑，每 3.6s（FROSTER_CD）释放冰霜区域，玩家踩中会减速。",
	"营销号母舰，每 4.8s（SUMMONER_CD）在周围召唤迷你水军等衍生敌人。",
	"资本巨无霸（HP 98 / DEF 8），蓄力 0.72s（JUGG_SLAM_WINDUP）后发动 135px 半径重砸震波。",
	"标题党钓手（冲锋型），320px 内每 3.2s 以 2.1× 移速直线冲刺 0.45s。",
	"版权投诉黑，420px 内每 3.0s 发射 2 发 V 字夹角（±0.16 rad）黑弹。",
	"毒舌烟雾黑，每 3.8s 留下一片持续 3.5s 的减速区，96px 内扣除玩家 -3 热度。",
	"开盒人肉黑，520px 内每 3.1s 发射高速点杀弹（1.2×ATK，1.25× 弹速）。",
	"批量水军机，成群出没，死亡时与营销号母鸡一样会分裂出迷你水军。",
	"铁甲公关熊（DEF 9 / HP 92），全图最高防御梯队之一，极度考验穿甲与暴击。",
	"黑粉无人机，420px 内每 3.0s 射击并沿侧向 0.65 矢量环绕走位。",
	"造谣传话筒，每 4.0s 给 175px 内友军提供强化并回复 12% 最大生命。",
	"网暴冲锋队（冲锋型），320px 内每 3.2s 以 2.1× 移速直线冲刺 0.45s。",
	"流量吸血鲨，会偷取地上玉米（_steal），且 200px 内每 3.2s 自回 15% 最大生命。",
	"杠精激光眼，520px 内每 3.1s 发射高速点杀弹（1.2×ATK，1.45× 弹速）。",
	"冰冷拉黑怪（DEF 6），每 3.2s 在脚下留下 3.2s 寒冰减速区。",
	"终极黑粉巨像（HP 118 / ATK 26 / DEF 10），150px 内每 3.6s 释放 145px 震波重击（1.35×ATK）。",
]

const AFFIX_DESCS := [
	"普通敌人，无额外词缀。",
	"精英基础加成外，血量低于 50% 时移速 ×1.55。",
	"体型放大至 1.44×（GIANT_SCALE），生命上限改为 ×2.0（常规精英为 ×1.35）。",
	"出生自带免责声明护盾，且冷却结束后周期性重新生成护盾。",
	"周身环绕 45px 寒冰光环（ICE_RADIUS），玩家进入后移速降低至 68%（ICE_FACTOR）。",
	"被击杀时会引发临终拉踩爆破或反击弹幕，击杀瞬间注意拉开距离。",
	"死亡时会裂变出额外的迷你水军继续作战。",
	"40–210px 内以 42 px/s 拉扯玩家（冲刺/Pose 免疫），击杀额外掉 5 经验。",
	"每 3.5s 周期性回复自身 12% 最大生命。",
	"血量低于 60% 且距离大于 120px 时，每 4.2s 瞬移到玩家侧翼（±210px）。",
	"铁板一块，在精英基础 +3 防御之外再额外 +8 防（共 +11 防御）。",
	"鬼畜加速，移动速度 ×1.30。",
	"反黑镜盾，出生带盾，且每 5.0s 重新刷盾并向前发射 3 发扇形黑弹（-0.25/0/+0.25 rad）。",
	"吸金黑洞，40–210px 内以 42 px/s 拉扯玩家，击杀额外爆 12 玉米。",
	"彻底红温，攻击力改为 ×1.35（常规精英 ×1.25），血量低于 50% 时移速 ×1.65。",
]

const SYNERGY_MECHANICS := {
	1: "4/6 件套定时及摆 Pose 触发半径 780px 音浪（基础 18×(1+0.06×关卡)×power）；6 件套冷却缩至 4.5s、伤害 ×1.8、眩晕 1.0s 并 +10 热度。",
	2: "2 件移速 +10%、冲刺冷却 -15%；4 件冲刺刷新 1 把随机冷却武器；6 件刷新全部武器并获得 1.5s +25% 暴击。",
	3: "2 件对精英/Boss 伤害 +15%、击退 +25%；4 件每 12 击杀或对精英/Boss 每 15 命中发 1 封追踪律师函；6 件每 8 击杀或每 10 命中齐射 3 封。",
	4: "2 件玉米 +20%、热度衰减 -30%；4 件每 15 玉米 +3% 暴击/+4% 伤害（上限 10 层）；6 件上限升至 15 层且暴击 15% 掉玉米。",
	5: "2 件召唤持续 +15%、聚光灯半径 +20%；4 件召唤 I 坤应援团自动捡玉米/抛灯牌晕怪 0.9s/挡 1 次致命弹；6 件召唤及应援武器攻速 +30%，挡 2 次且晕怪冷却减半。",
}

func _enum_name_map(d: Dictionary) -> Dictionary:
	var out := {}
	for k in d.keys():
		out[int(d[k])] = String(k)
	return out

func _read_project_meta() -> Dictionary:
	var name := "只因幸存者"
	var version := "1.8.1"
	var cfg := ConfigFile.new()
	if cfg.load("res://project.godot") == OK:
		name = str(cfg.get_value("application", "config/name", name))
		version = str(cfg.get_value("application", "config/version", version))
	return {"name": name, "version": version}

func _first_stage_map() -> Dictionary:
	var first := {}
	for k in range(Foes.NAMES.size()):
		first[k] = 0
	first[Foes.Kind.CHICK] = -1 # 衍生
	first[Foes.Kind.GUARD] = 5  # Boss
	for idx in range(StageCfg.stage_count()):
		for period in range(3):
			var pool = StageCfg._weighted_pool(idx, period)
			for entry in pool:
				var kind := int(entry[0])
				if first.get(kind, 0) == 0:
					first[kind] = idx + 1
	return first

func _tag_list(id: int) -> Array:
	var out := []
	for t in TAG_INFO:
		if Gear.has_tag(id, int(t[0])):
			out.append({"zh": t[1], "en": t[2]})
	return out

func _stat_deltas_for_accessory(id: int) -> Dictionary:
	var base_lo = Loadout.new()
	Heroes.equip(base_lo, 0)
	base_lo.gear[id] = 0
	var before: Dictionary = base_lo.panel_stats()

	var test_lo = Loadout.new()
	Heroes.equip(test_lo, 0)
	test_lo.gear[id] = 1
	var after: Dictionary = test_lo.panel_stats()

	var deltas := {}
	for k in before.keys():
		var bv := float(before[k])
		var av := float(after[k])
		var diff := snappedf(av - bv, 0.01)
		if absf(diff) > 0.0001:
			deltas[k] = diff
	return deltas

func _init() -> void:
	var pmeta := _read_project_meta()
	var hero_enum := _enum_name_map(HeroStyle.Hero)
	var foe_enum := _enum_name_map(Foes.Kind)
	var affix_enum := _enum_name_map(Foes.Affix)
	var item_enum := _enum_name_map(Gear.Item)

	var danger_levels := []
	for d in range(Profile.DANGER_MAX + 1):
		danger_levels.append({
			"danger": d,
			"enemy_hp_mult": snappedf(1.0 + 0.12 * d, 0.01),
			"enemy_atk_mult": snappedf(1.0 + 0.12 * d, 0.01),
			"enemy_def_add": d,
			"enemy_speed_mult": snappedf(1.0 + 0.03 * d, 0.01),
			"feather_mult": snappedf(1.0 + 0.25 * d, 0.01),
		})

	var meta := {
		"game_name": pmeta.name,
		"version": pmeta.version,
		"base_global_damage_pct": 100,
		"damage_mode": "原始伤害（100%，无缩放）",
		"defense_formula": "20 / (20 + DEF)",
		"crit_armor_pen_pct": 35,
		"corn_payout_ratio": "2/3",
		"weapon_slots": Gear.WEAPON_SLOTS,
		"weapon_slots_max": Gear.WEAPON_SLOTS + 1,
		"accessory_slots": Gear.ACCESSORY_SLOTS,
		"upgrade_prices": [Gear.UPGRADE[0], Gear.UPGRADE[1]],
		"merge_rule": "两把同阶武器二合一升阶（Ⅰ+Ⅰ→Ⅱ，Ⅱ+Ⅱ→Ⅲ），多余的Ⅰ级暂存于 spare 槽位。",
		"danger_max": Profile.DANGER_MAX,
		"danger_levels": danger_levels,
	}

	# 2. Heroes (9)
	var heroes := []
	var starter_map := {}
	for i in range(HeroStyle.NAMES.size()):
		var lo = Loadout.new()
		Heroes.equip(lo, i)
		var sw_id := int(Heroes.STARTERS[i])
		starter_map[sw_id] = HeroStyle.NAMES[i]
		var evo_mat_id := -1
		var evo_mat_name := ""
		var evo_name := ""
		if Gear.RECIPES.has(sw_id):
			evo_mat_id = int(Gear.RECIPES[sw_id][0])
			evo_mat_name = String(Gear.NAMES[evo_mat_id])
			evo_name = String(Gear.RECIPES[sw_id][1])
		var passive_consts := {}
		match i:
			HeroStyle.Hero.ROCKER: passive_consts = {"WAVE_RADIUS": HeroPassives.WAVE_RADIUS, "BEATS_REQ": 8}
			HeroStyle.Hero.LEADER: passive_consts = {"WALL_RADIUS": HeroPassives.WALL_RADIUS, "INTERVAL": 15.0, "DURATION": 4.0}
			HeroStyle.Hero.FAN: passive_consts = {"FLYER_RADIUS": HeroPassives.FLYER_RADIUS}
			HeroStyle.Hero.PHOTOGRAPHER: passive_consts = {"FOCUS_DISTANCE": HeroPassives.FOCUS_DISTANCE}
			HeroStyle.Hero.STAGEHAND: passive_consts = {"PUSH_RADIUS": HeroPassives.PUSH_RADIUS}
		heroes.append({
			"id": i,
			"enum_name": hero_enum.get(i, ""),
			"name": HeroStyle.NAMES[i],
			"title": Heroes.TITLES[i],
			"faction": HERO_FACTIONS[i] if i < HERO_FACTIONS.size() else "特邀阵容",
			"unlock_cost": int(Profile.HERO_COSTS.get(i, 0)),
			"color": HeroStyle.COLORS[i],
			"base_hp": int(Heroes.BASE_HP[i]),
			"base_def": int(Heroes.BASE_DEF[i]),
			"base_dr_pct": lo.defense_reduction_pct(),
			"speed_mult": float(Heroes.SPEED[i]),
			"speed_px": snappedf(lo.speed(), 0.1),
			"size_mult": float(Heroes.SIZE[i]),
			"starter_weapon_id": sw_id,
			"starter_weapon_name": String(Gear.NAMES[sw_id]),
			"starter_evo_material_id": evo_mat_id,
			"starter_evo_material_name": evo_mat_name,
			"starter_evo_name": evo_name,
			"benefit": Heroes.BENEFIT[i],
			"trade": Heroes.TRADE[i],
			"passive_constants": passive_consts,
			"stage_act_name": StageSpecials.ACTS[i],
		})

	# 3. Enemies (41)
	var first_map := _first_stage_map()
	var enemies := []
	for k in range(Foes.NAMES.size()):
		var cat := "普通"
		if k == Foes.Kind.CHICK:
			cat = "衍生"
		elif k == Foes.Kind.GUARD:
			cat = "Boss"
		var bdef := int(Foes.BASE_DEF[k])
		var dr_pct := roundi((1.0 - 20.0 / (20.0 + float(bdef))) * 100.0)
		var samples := {}
		for st in [1, 5, 10, 15, 20, 25]:
			samples[str(st)] = StageCfg.enemy_hp(st - 1, k)
		enemies.append({
			"id": k,
			"enum_name": foe_enum.get(k, ""),
			"name": Foes.NAMES[k],
			"category": cat,
			"base_hp": int(Foes.BASE_HP[k]),
			"base_atk": int(Foes.BASE_ATK[k]),
			"base_def": bdef,
			"dr_pct": dr_pct,
			"speed": int(Foes.SPEED[k]),
			"size": float(Foes.SIZE[k]),
			"art_size": int(Foes.ART_SIZE[k]),
			"first_stage": int(first_map.get(k, 1)),
			"hp_samples": samples,
			"ai_desc": (ENEMY_AI_DESCS[k] if k < ENEMY_AI_DESCS.size() else "返场巡演新机制小黑子。"),
		})

	# 4. Affixes (14)
	var affixes := []
	for a in range(1, Foes.AFFIX_NAMES.size()):
		affixes.append({
			"id": a,
			"enum_name": affix_enum.get(a, ""),
			"name": Foes.AFFIX_NAMES[a],
			"color": "#" + String(Foes.COLORS[a]),
			"effect_desc": AFFIX_DESCS[a],
		})

	# 5. Bosses (5)
	var boss_details := {
		4: {"ai_script": "scripts/guard.gd", "phases_and_skills": "循环：野蛮冲撞 3 连（预警 0.84s/狂暴 0.61s，速度 800/990）→ 吹哨召水军（最多 3 次，每次最多 4 只）→ 防伪棍蓄力 → 冲击波（半径 250px，带状 12px，0.82s）→ 喘息追击。"},
		9: {"ai_script": "scripts/boss_editor.gd", "phases_and_skills": "技能：电竞椅漂移（930/1140 px/s，1.25×攻）、封边弹幕墙（速度 560，留 3 格缺口）、半血狂暴触发「键盘碎裂」后解锁「空格键横劈」（半径 220px，半角 0.42π）。击败触发「蓝屏」。"},
		14: {"ai_script": "scripts/boss_chef.gd", "phases_and_skills": "技能循环：烫煎蛋（落点半径 53px）、铁锅弹反（持续 1.3s，反弹玩家弹幕 430 px/s）、热油漫地/点名（半径 88px，持续 4.5s，减速 0.67×，0.75×攻）、颠勺抛怪（抓取 280px 内小怪抛向玩家）。"},
		19: {"ai_script": "scripts/boss_paparazzi.gd", "phases_and_skills": "技能：熄灯追光（4.8s，光圈半径 125px，每 1.2s 抓拍半径 68px）、抢拍冲刺（950 px/s，1.25×攻）。核心机制：在光圈内摆 Pose 可触发「颜值反杀」，直接震碎镜头造成 12% 最大生命伤害！"},
		24: {"ai_script": "scripts/boss_king.gd", "phases_and_skills": "三形态切换（每 1/3 血量锁血转阶段）：P1 假球雨/黑粉点名/水军分身（2 只 6% HP 分身）；P2 面具碎裂狂暴，新增黑金冲锋（960 px/s）；P3 开启 5s「资本护盾」（12% 最大生命）。击败触发「真香谢幕」。"},
	}
	var bosses := []
	for s_idx in [4, 9, 14, 19, 24]:
		var spec := StageCfg.boss_spec(s_idx)
		var bd: Dictionary = boss_details[s_idx]
		bosses.append({
			"stage": s_idx + 1,
			"name": String(spec.name),
			"short": String(spec.short),
			"ai_script": String(bd.ai_script),
			"hp": int(spec.hp),
			"base_atk": maxi(14, roundi(24.0 * (1.0 + 0.06 * s_idx))),
			"base_def": 5 + floori(s_idx / 4.0),
			"speed_mult": float(spec.speed_mult),
			"size_mult": float(spec.size_mult),
			"spawn_sec": float(spec.entry_at),
			"kill_reward": int(spec.kill_bonus),
			"corn_drop": int(spec.drop_coins),
			"phases_and_skills": String(bd.phases_and_skills),
		})

	# 6. Stages (25)
	var stages := []
	for s_idx in range(StageCfg.stage_count()):
		var dur := StageCfg.stage_duration(s_idx)
		var per_sec := 1.24 + 0.06 * s_idx
		var total := maxi(4, roundi(dur * per_sec))
		if s_idx < 5:
			total = roundi(total * 0.75)
		var act := int(s_idx / 5) + 1
		var bname := StageCfg.boss_name(s_idx) if StageCfg.is_boss_stage(s_idx) else ""
		stages.append({
			"stage": s_idx + 1,
			"act": act,
			"act_name": ACT_NAMES[act - 1],
			"name": StageCfg.stage_name(s_idx),
			"duration": dur,
			"spawn_budget": total,
			"hp_mult": snappedf(1.0 + 0.16 * s_idx + 0.015 * s_idx * s_idx, 0.001),
			"speed_mult": snappedf(StageCfg.walk_scale(s_idx), 0.001),
			"burst_count": StageCfg.burst_size(s_idx),
			"boss_name": bname,
			"clear_bonus": StageCfg.clear_bonus(s_idx),
		})

	# 7. Weapons (60) + Recipes (46)
	var weapons := []
	var recipes := []
	var used_in_evo := {}
	for wid in Gear.WEAPON_IDS:
		var id := int(wid)
		var raw_dmg := [int(Gear.DAMAGE[id][0]), int(Gear.DAMAGE[id][1]), int(Gear.DAMAGE[id][2])]
		var cd := [float(Gear.GAP[id][0]), float(Gear.GAP[id][1]), float(Gear.GAP[id][2])]
		var rng_arr := [float(Gear.REACH[id][0]), float(Gear.REACH[id][1]), float(Gear.REACH[id][2])]
		var dmg := []
		for lv in range(1, 4):
			var lo = Loadout.new()
			Heroes.equip(lo, 0)
			lo.gear[id] = lv
			dmg.append(lo.hit_damage(id, false))
		var syn_id := Gear.synergy_of(id)
		var wobj := {
			"id": id,
			"enum_name": item_enum.get(id, ""),
			"name": String(Gear.NAMES[id]),
			"info": String(Gear.ITEM_INFO[id]),
			"cost": int(Gear.PRICES[id]),
			"unlock_cost": int(Profile.WEAPON_COSTS.get(id, 0)),
			"tags": _tag_list(id),
			"synergy_id": syn_id,
			"synergy_name": String(Gear.SYNERGY_NAMES[syn_id]),
			"starter_for_hero": String(starter_map.get(id, "")),
			"raw_damage": raw_dmg,
			"damage": dmg,
			"cooldown": cd,
			"range": rng_arr,
			"dps_lv1": snappedf(float(dmg[0]) / cd[0], 0.1),
			"dps_lv2": snappedf(float(dmg[1]) / cd[1], 0.1),
			"dps_lv3": snappedf(float(dmg[2]) / cd[2], 0.1),
		}
		if Gear.RECIPES.has(id):
			var rec: Array = Gear.RECIPES[id]
			var mat_id := int(rec[0])
			var evo_obj := {
				"material_id": mat_id,
				"material_name": String(Gear.NAMES[mat_id]),
				"evo_name": String(rec[1]),
				"evo_desc": String(rec[2]),
			}
			wobj["evolution"] = evo_obj
			recipes.append({
				"weapon_id": id,
				"weapon_name": String(Gear.NAMES[id]),
				"material_id": mat_id,
				"material_name": String(Gear.NAMES[mat_id]),
				"evo_name": String(rec[1]),
				"evo_desc": String(rec[2]),
			})
			if not used_in_evo.has(mat_id):
				used_in_evo[mat_id] = []
			used_in_evo[mat_id].append({"weapon_id": id, "weapon_name": String(Gear.NAMES[id]), "evo_name": String(rec[1])})
		weapons.append(wobj)

	# 8. Accessories (102)
	var accessories := []
	var stat_lo = Loadout.new()
	Heroes.equip(stat_lo, 0)
	for aid in Gear.ACCESSORY_IDS:
		var id := int(aid)
		var syn_id := Gear.synergy_of(id)
		accessories.append({
			"id": id,
			"enum_name": item_enum.get(id, ""),
			"name": String(Gear.NAMES[id]),
			"info": String(Gear.ITEM_INFO[id]),
			"total_text": stat_lo._accessory_total_text(id, 1),
			"cost": int(Gear.PRICES[id]),
			"synergy_id": syn_id,
			"synergy_name": String(Gear.SYNERGY_NAMES[syn_id]),
			"is_unique": id in Gear.UNIQUE_ACCESSORIES,
			"is_tradeoff": id in Gear.TRADEOFF_ACCESSORIES,
			"stat_deltas": _stat_deltas_for_accessory(id),
			"used_in_evolutions": used_in_evo.get(id, []),
		})

	# 9. Relics (18), Talents (86), Fallback (3), Consumables & Growth
	var relics := []
	for i in range(Relics.RELICS.size()):
		var r: Array = Relics.RELICS[i]
		relics.append({
			"id": i,
			"name": String(r[0]),
			"desc": String(r[1]).replace("\n", " "),
			"icon_item_id": int(r[2]),
		})

	var talents := []
	for i in range(Gear.TRAITS.size()):
		var t: Array = Gear.TRAITS[i]
		var r_idx := int(t[3])
		talents.append({
			"id": i,
			"name": String(t[0]),
			"desc": String(t[1]).replace("\n", " "),
			"max_rank": int(t[2]),
			"rarity_id": r_idx,
			"rarity": String(Gear.RARITY[r_idx]),
			"price": int(ShopState.TALENT_PRICES[r_idx]),
		})

	var fallback_talents := []
	for fid in Gear.FALLBACK_IDS:
		var ft: Array = Gear.FALLBACK_TRAITS[fid]
		fallback_talents.append({
			"id": int(fid),
			"name": String(ft[0]),
			"desc": String(ft[1]),
			"rarity": String(Gear.RARITY[int(ft[2])]),
		})

	var growth_stats := []
	for i in range(Loadout.STATS.size()):
		var st: Array = Loadout.STATS[i]
		var cap := "无上限"
		if i == Loadout.Stat.SPEED: cap = "460 px/s"
		elif i == Loadout.Stat.HASTE: cap = "250%"
		elif i == Loadout.Stat.CRIT: cap = "75%"
		growth_stats.append({
			"id": i,
			"name": String(st[0]),
			"per_level": int(st[1]),
			"unit": String(st[2]),
			"cap": cap,
		})

	var consumables_and_growth := {
		"egg": {
			"id": Gear.Item.EGG,
			"name": String(Gear.NAMES[Gear.Item.EGG]),
			"info": String(Gear.ITEM_INFO[Gear.Item.EGG]),
			"cost": int(Gear.PRICES[Gear.Item.EGG]),
			"heal": 35,
			"shop_limit": 2,
		},
		"rare_supplies": [
			{"id": StageSpecials.Supply.MAGNET, "name": StageSpecials.NAMES[0], "drop_chance": StageSpecials.DROP_CHANCE, "weight": "2/4 (50%)", "effect": "瞬间吸附全场地面玉米与回血掉落，并飞向玩家。"},
			{"id": StageSpecials.Supply.HEART, "name": StageSpecials.NAMES[1], "drop_chance": StageSpecials.DROP_CHANCE, "weight": "1/4 (25%)", "effect": "立即恢复 20 点生命值（不超过最大生命）。"},
			{"id": StageSpecials.Supply.HEAT, "name": StageSpecials.NAMES[2], "drop_chance": StageSpecials.DROP_CHANCE, "weight": "1/4 (25%)", "effect": "立即增加 18 点热度（不超过 100）。"},
		],
		"stage_act_formula": "每局随机 2–3 关刷出专属演出点（半径 94px，站定 2.0s 触发，演出 1.4s 无敌），奖励玉米 income(12 + 3*(stage/2), false) 与热度 12 + stage。",
		"growth_stats": growth_stats,
	}

	# 10. Synergies (5), Hype System, Events (24), Bounties (6)
	var synergies := []
	for s_id in [1, 2, 3, 4, 5]:
		var sinfo: Array = Gear.SYNERGY_INFO[s_id]
		var w_ids := []
		var a_ids := []
		for wid in Gear.WEAPON_IDS:
			if Gear.synergy_of(int(wid)) == s_id:
				w_ids.append(int(wid))
		for aid in Gear.ACCESSORY_IDS:
			if Gear.synergy_of(int(aid)) == s_id:
				a_ids.append(int(aid))
		synergies.append({
			"id": s_id,
			"name": String(Gear.SYNERGY_NAMES[s_id]),
			"short_name": String(Gear.SYNERGY_SHORT[s_id]),
			"tier2": String(sinfo[0]),
			"tier4": String(sinfo[1]),
			"tier6": String(sinfo[2]),
			"mechanic_notes": String(SYNERGY_MECHANICS[s_id]),
			"weapon_ids": w_ids,
			"accessory_ids": a_ids,
		})

	var hype_system := {
		"max_heat": Hype.MAX_HEAT,
		"tier_hot": Hype.TIER_HOT,
		"tier_viral": Hype.TIER_VIRAL,
		"tier_names": Hype.TIER_NAMES,
		"spot_chance_per_sec": Hype.SPOT_CHANCE_PER_SEC,
		"spot_radius": Hype.SPOT_RADIUS,
		"spot_heat_per_sec": 10.0,
		"spot_pressure": Hype.SPOT_PRESSURE,
		"capture_time": Hype.CAPTURE_TIME,
		"capture_heat": Hype.CAPTURE_HEAT,
		"overheat_time": Hype.OVERHEAT_TIME,
		"overheat_drop": Hype.OVERHEAT_DROP,
		"pose_cd": Hype.POSE_CD,
		"pose_dur": Hype.POSE_DUR,
		"pose_crit_dur": Hype.POSE_CRIT_DUR,
		"pose_push_r": Hype.POSE_PUSH_R,
		"tiers": [
			{"tier": 0, "name": "路人甲", "range": "0–39", "damage_bonus_pct": 0, "haste_bonus_pct": 0, "crit_bonus_pct": 0, "corn_bonus_pct": 0, "elite_mult": 1.0, "enemy_speed_mult": 1.0},
			{"tier": 1, "name": "冲上热搜", "range": "40–79", "damage_bonus_pct": 12, "haste_bonus_pct": 0, "crit_bonus_pct": 0, "corn_bonus_pct": 25, "elite_mult": 1.0, "enemy_speed_mult": 1.08},
			{"tier": 2, "name": "全网爆红", "range": "80–100", "damage_bonus_pct": 0, "haste_bonus_pct": 15, "crit_bonus_pct": 15, "corn_bonus_pct": 55, "elite_mult": 2.0, "enemy_speed_mult": 1.08},
		],
	}

	var events := []
	for key in Events.EVENTS.keys():
		var ev: Array = Events.EVENTS[key]
		events.append({
			"id": String(key),
			"name": String(ev[0]),
			"desc": String(ev[1]),
			"duration": float(ev[2]),
			"weight": int(ev[3]),
			"trigger": "150s 战斗时间必触发" if String(key) == "awake" else "随机池抽取（权重 %d）" % int(ev[3]),
		})

	var bounties := [
		{"id": "SPOTLIGHT", "name": "C位霸主", "goal": "抢占聚光灯 C 位 1 次（仅本关有聚光灯时出现）", "reward": "玉米 (20+stage) + 热度 +18 + 生命 +15"},
		{"id": "COMBO", "name": "连击狂潮", "goal": "达成连击 min(30, 14 + stage)", "reward": "玉米 (20+stage) + 热度 +18"},
		{"id": "POSE", "name": "铁山舞王", "goal": "释放摆 Pose 2 次", "reward": "玉米 (20+stage) + 热度 +18 + 护盾 +1"},
		{"id": "KILLS", "name": "清场达人", "goal": "击退黑子 min(55, 14 + stage×2)", "reward": "玉米 (20+stage) + 热度 +18 + 经验 +20"},
		{"id": "NO_HIT", "name": "无伤秀场", "goal": "开场无伤坚持 18 秒", "reward": "玉米 (20+stage) + 热度 +18 + 护盾 +1"},
		{"id": "ELITE", "name": "精英猎手", "goal": "击杀精英 1 名（第 2 关起出现）", "reward": "玉米 (20+stage) + 热度 +18 + 生命 +15"},
	]

	var payload := {
		"meta": meta,
		"heroes": heroes,
		"enemies": enemies,
		"affixes": affixes,
		"bosses": bosses,
		"stages": stages,
		"weapons": weapons,
		"recipes": recipes,
		"accessories": accessories,
		"relics": relics,
		"talents": talents,
		"fallback_talents": fallback_talents,
		"consumables_and_growth": consumables_and_growth,
		"synergies": synergies,
		"hype_system": hype_system,
		"events": events,
		"bounties": bounties,
	}

	var f := FileAccess.open(OUT_PATH, FileAccess.WRITE)
	if f == null:
		push_error("Failed to open output: " + OUT_PATH)
		quit(1)
		return
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()
	print("Exported codex data to %s" % OUT_PATH)
	quit(0)
