extends RefCounted

const Catalog := preload("res://scripts/gear_catalog.gd")
const StatHype := preload("res://scripts/hype_system.gd")
const Item := Catalog.Item
const Talent := Catalog.Talent
const WEAPON_IDS := Catalog.WEAPON_IDS
const ACCESSORY_IDS := Catalog.ACCESSORY_IDS
const SHOP_IDS := Catalog.SHOP_IDS
const WEAPON_SLOTS := Catalog.WEAPON_SLOTS
const ACCESSORY_SLOTS := Catalog.ACCESSORY_SLOTS
const NAMES := Catalog.NAMES
const ITEM_INFO := Catalog.ITEM_INFO
const PRICES := Catalog.PRICES
const UPGRADE := Catalog.UPGRADE
const DAMAGE := Catalog.DAMAGE
const GAP := Catalog.GAP
const REACH := Catalog.REACH
const XP := Catalog.XP
const TRAITS := Catalog.TRAITS
const RARITY := Catalog.RARITY
const WEIGHTS := Catalog.WEIGHTS

const Heroes = preload("res://scripts/hero_catalog.gd")
const Relics = preload("res://scripts/relic_catalog.gd")
var hero_id := Heroes.Id.TRAINEE
var combo := 0
var rage_stacks := 0
var pose_speed_left := 0.0
var sport_crit_left := 0.0
var shield_charges := 0
var relics: Array[int] = []
var support_count: int:
	get: return int(hero_id==Heroes.Id.LEADER)

func has_relic(id: int) -> bool:
	return id in relics

func bounce_bonus() -> int:
	return ranks[Talent.BOUNCE]+int(hero_id==Heroes.Id.TRAINEE)

func spotlight_gain() -> float:
	return 1.2 if hero_id==Heroes.Id.TRAINEE else 1.0

var hp := 100
var money := 0
var earned := 0
var score := 0
var xp := 0
var level := 1
var heals := 0
var heal_count := 0
# Two percentage factors and the 2/3 payout share an exact fixed-point ledger.
# Start half a unit ahead to round the cumulative total, never individual drops.
const CORN_DENOM := 30000
var remainder := CORN_DENOM / 2
var gear := _starting_gear()
var ranks := _empty_ranks()
# Level choices and purchased talents are independent progression tracks.
enum Stat { POWER, HASTE, SPEED, HEALTH, DEFENSE, RANGE, CRIT, CRIT_DAMAGE, DODGE }
# Name, amount per level, unit, icon
const STATS := [
	["伤害",12,"%",1], ["攻击速度",10,"%",30], ["移动速度",8,"%",5],
	["最大生命",20,"",7], ["防御力",3,"",97], ["攻击距离",15,"%",39],
	["暴击率",8,"%",4], ["暴击伤害",30,"%",55], ["闪避率",4,"%",31]
]
var growth := PackedInt32Array([0,0,0,0,0,0,0,0,0])
var options: Array[int] = []
# An unmatched tier I is stored alongside the active tier II, never in a second slot.
var spare: Dictionary = {}
var rng := RandomNumberGenerator.new()
var shopping := false
var evolved: Dictionary = {}
var spent: Dictionary = {}
var golden_ball: bool:
	get: return evolved.has(Item.BASKETBALL)
var revived := false
var invincible := 0.0
var bonus_power := 0.0
var bonus_haste := 0.0
var weapon_slots: int = Catalog.WEAPON_SLOTS
var accessory_slots: int = Catalog.ACCESSORY_SLOTS
var peak_weapon_count := 0
var peak_synergy_count := 0

func remember_loadout() -> void:
	peak_weapon_count = maxi(peak_weapon_count, owned_slots(WEAPON_IDS))
	for count in synergy_counts():
		peak_synergy_count = maxi(peak_synergy_count, count)

func configure_slots(weapons: int, accessories: int = -1) -> void:
	weapon_slots = maxi(1, weapons)
	accessory_slots = accessories

func total_accessories() -> int:
	var total := 0
	for id in ACCESSORY_IDS:
		total += gear[id]
	return total

func xp_for_level(lv: int) -> int:
	return Catalog.xp_for_level(lv)

func _starting_gear() -> PackedInt32Array:
	var equipment := PackedInt32Array()
	equipment.resize(int(SHOP_IDS.max()) + 1)
	equipment[Item.BASKETBALL] = 1
	return equipment

func _empty_ranks() -> PackedInt32Array:
	var result := PackedInt32Array()
	result.resize(TRAITS.size())
	return result

func synergy_counts() -> PackedInt32Array:
	var counts := PackedInt32Array()
	counts.resize(Catalog.SYNERGY_NAMES.size())
	for id in WEAPON_IDS:
		if gear[id] <= 0: continue
		for s in weapon_synergies(id):
			counts[s] += 1
		if evolved.has(id) and Catalog.RECIPES.has(id):
			var mat: int = Catalog.RECIPES[id][0]
			var ws: int = Catalog.synergy_of(id)
			if ws > 0 and ws == Catalog.synergy_of(mat):
				counts[ws] += 1
	for id in ACCESSORY_IDS:
		if gear[id] <= 0: continue
		var s: int = Catalog.synergy_of(id)
		if s > 0: counts[s] += 1
	counts[Catalog.Synergy.IKUN] += support_count
	return counts

func synergy_count(s: int) -> int:
	if s <= 0 or s >= Catalog.SYNERGY_NAMES.size(): return 0
	return synergy_counts()[s]

func synergy_tier(s: int) -> int:
	var c := synergy_count(s)
	return 6 if c >= 6 else (4 if c >= 4 else (2 if c >= 2 else 0))

func knockback_scale() -> float:
	return 1.0 + 0.5 * gear[Item.GLOVE] + 0.28 * gear[Item.CHAIN_LOCK] + 0.3 * gear[Item.TRAINER] + 0.28 * gear[Item.CHALK_BAG] + 0.30 * gear[Item.BRASS_RESONATOR] + 0.35 * gear[Item.HEAVY_IRON_BALL] + 0.55 * gear[Item.VELVET_ROPE] + 0.30 * ranks[Talent.KNOCK_UP] + 0.20 * ranks[Talent.BRAWLER_SPEC] + 0.25 * ranks[Talent.TITAN_BLOW] + 0.12 * ranks[Talent.BERSERK_SWING] + (0.25 if synergy_tier(Catalog.Synergy.ANTI_BLACK) >= 2 else 0.0)

func elite_boss_damage_scale() -> float:
	return (1.15 if synergy_tier(Catalog.Synergy.ANTI_BLACK) >= 2 else 1.0) + 0.18 * ranks[Talent.ELITE_SLAY] + 0.14 * gear[Item.CHAIN_LOCK] + 0.15 * gear[Item.HOLO_BADGE] + 0.14 * gear[Item.INK_PAD] + 0.16 * gear[Item.CASE_FOLDER] + 0.16 * gear[Item.ROD] + 0.14 * gear[Item.EXEC_GAVEL_PIN] + 0.22 * ranks[Talent.ELITE_BREAKER] + 0.10 * ranks[Talent.EXEC_EDGE] + 0.12 * gear[Item.BRIEFCASE] + 0.20 * gear[Item.IRON_WILL] + (0.35 if has_relic(Relics.Id.ANTI_HAMMER) else 0.0) + (0.25 if hero_id == Heroes.Id.MARSHAL else 0.0)

func hype_cap_stacks() -> int:
	var t := synergy_tier(Catalog.Synergy.HYPE_CAP)
	if t < 4: return 0
	return mini(15 if t >= 6 else 10, money / 15)

func ikun_duration_scale() -> float:
	return (1.15 if synergy_tier(Catalog.Synergy.IKUN) >= 2 else 1.0) + 0.10 * gear[Item.LIGHTBOARD] + 0.40 * gear[Item.REMOTE_CONCERT] + 0.30 * ranks[Talent.TURRET_LIFE]

func spotlight_radius() -> float:
	return StatHype.SPOT_RADIUS * ((1.2 if synergy_tier(Catalog.Synergy.IKUN) >= 2 else 1.0) + 0.15 * ranks[Talent.SPOT_WIDE] + 0.12 * ranks[Talent.SPOT_MONARCH] + 0.14 * ranks[Talent.SPOT_BOOST] + 0.10 * gear[Item.LIGHTBOARD] + 0.15 * gear[Item.SPOTLIGHT_PRISM] + (0.35 if has_relic(Relics.Id.SPOT_CORE) else 0.0))

func convert_bonus() -> float:
	return 0.10 * ranks[Talent.CONVERT_UP] + 0.09 * gear[Item.SEAL] + 0.08 * gear[Item.FAN_BOOK] + 0.08 * gear[Item.GLITTER_TAPE] + 0.09 * gear[Item.FAN_MEGAPHONE] + 0.12 * ranks[Talent.CONVERT_PRO] + 0.06 * ranks[Talent.FAN_CHORUS] + 0.08 * gear[Item.LIGHTBOARD] + 0.18 * gear[Item.STAGE_DIRECTOR] + (0.18 if has_relic(Relics.Id.TRUE_FAN_AMP) else 0.0) + (0.16 if has_relic(Relics.Id.ETERNAL_FANLIGHT) else 0.0)

func heat_gain_scale() -> float:
	return 1.0 + 0.25 * ranks[Talent.HEAT_GAIN] + 0.18 * gear[Item.SEAL] + 0.3 * gear[Item.LIGHTBOX] + 0.16 * gear[Item.CROWN] + 0.24 * gear[Item.TRANSFORMER_BOX] + 0.40 * gear[Item.HYPE_CONTRACT] + 0.25 * gear[Item.HYPE_BODY] + 0.45 * gear[Item.SPOTLIGHT_EGO] + 0.20 * ranks[Talent.STAR_AURA] + 0.30 * ranks[Talent.SPOT_MONARCH] + 0.18 * ranks[Talent.HYPE_SURGE]

func heat_decay_scale() -> float:
	var syn_mult := 0.7 if synergy_tier(Catalog.Synergy.HYPE_CAP) >= 2 else 1.0
	return maxf(0.25, syn_mult * (1.0 - 0.20 * ranks[Talent.HEAT_HOLD] - 0.10 * ranks[Talent.HYPE_SURGE]))

func pose_cooldown() -> float:
	return StatHype.POSE_CD * maxf(0.30, 1.0 - 0.18 * (ranks[Talent.POSE_CD] + gear[Item.HOURGLASS]) - 0.14 * gear[Item.SILK] - 0.12 * gear[Item.ENCORE_TICKET] - 0.20 * ranks[Talent.POSE_SUPREME] - 0.12 * ranks[Talent.POSE_FLUX])

func pose_crit_duration() -> float:
	return StatHype.POSE_CRIT_DUR + 1.5 * ranks[Talent.POSE_CRIT] + 1.0 * gear[Item.POSE_MIRROR] + 1.2 * gear[Item.SPOTLIGHT_PRISM] + 2.0 * gear[Item.SPOTLIGHT_EGO] + 1.0 * ranks[Talent.STAR_AURA] + 1.0 * ranks[Talent.POSE_SUPREME] + 0.8 * ranks[Talent.POSE_FLUX]

func capture_speed_scale() -> float:
	return 1.0 + 0.25 * ranks[Talent.SPOT_FAST] + 0.12 * ranks[Talent.SPOT_BOOST] + (0.60 if has_relic(Relics.Id.SPOT_CORE) else 0.0)

func dash_distance_scale() -> float:
	return 1.0 + 0.15 * gear[Item.SNEAKERS] + 0.20 * gear[Item.CAFFEINE_SHOT] + 0.16 * gear[Item.SPRINT_ANKLET] + 0.20 * ranks[Talent.DASH_DIST] + 0.14 * ranks[Talent.AGILE_STRIDE]

func xp_scale() -> float:
	return 1.0 + 0.25 * ranks[Talent.XP_UP] + 0.12 * gear[Item.STUB] + 0.1 * gear[Item.COMPASS] + 0.30 * gear[Item.BLOOD_OVERTIME]

func convert_blast_scale() -> float:
	return 1.0 + 0.35 * ranks[Talent.CONVERT_BOOM] + 0.25 * ranks[Talent.CONVERT_PRO] + 0.18 * ranks[Talent.FAN_CHORUS] + 0.30 * gear[Item.FAN_BANNER] + 0.35 * gear[Item.MEGAPHONE_OVERLOAD] + 0.28 * gear[Item.FAN_MEGAPHONE]

func echo_chance() -> float:
	return minf(0.75, 0.22 * gear[Item.ECHO_STONE] + 0.13 * gear[Item.WHISTLE] + 0.12 * gear[Item.SUBWOOFER_COIL] + 0.14 * gear[Item.ENCORE_TICKET] + 0.15 * gear[Item.STAGE_EARPIECE] + 0.12 * ranks[Talent.ECHO_MASTER] + 0.08 * ranks[Talent.ENCORE_BEAT])

func frost_bonus_scale() -> float:
	return 1.0 + 0.35 * gear[Item.FROST_CORE] + 0.25 * gear[Item.SODA] + 0.22 * gear[Item.SKI] + 0.24 * gear[Item.JADE_PENDANT] + 0.20 * gear[Item.TAPIOCA_SCOOP] + 0.42 * gear[Item.FROST_PRISM] + 0.45 * gear[Item.CRYOGENIC_GEL] + 0.22 * ranks[Talent.STUN_EXEC] + 0.30 * ranks[Talent.FROST_LORD] + 0.22 * ranks[Talent.SHATTER_ICE] + 0.12 * ranks[Talent.FROST_SHARD] + (0.55 if has_relic(Relics.Id.ZERO_PRISM) else 0.0)

func burn_mult() -> float:
	return 1.0 + 0.5 * gear[Item.BURN_OIL] + 0.45 * gear[Item.SPICY_HOTPOT] + 0.28 * gear[Item.WICK] + 0.32 * gear[Item.OIL] + 0.24 * gear[Item.TALLOW_BRICK] + 0.26 * gear[Item.CUMIN_JAR] + 0.24 * gear[Item.MAGNESIUM_WIRE] + 0.48 * gear[Item.CHILI_ESSENCE] + 0.20 * gear[Item.ICE_FIRE_FLASK] + 0.35 * ranks[Talent.BURN_SPREAD] + 0.25 * ranks[Talent.SCORCH_PRO] + (0.60 if has_relic(Relics.Id.RED_OIL_CAULDRON) else 0.0) + (0.35 if hero_id == Heroes.Id.ALCHEMIST else 0.0)

func burn_duration_base() -> float:
	return 1.3 * (1.0 + 0.5 * gear[Item.BURN_OIL] + 0.25 * gear[Item.SPICY_HOTPOT]) + 0.8 * ranks[Talent.BURN_SPREAD]

func extra_pierce() -> int:
	return gear[Item.GLASS_PRISM] + gear[Item.LASER_SIGHT] + gear[Item.FROST_PRISM] + ranks[Talent.PIERCE_UP] + ranks[Talent.PIERCE_MASTER] + ranks[Talent.FROST_SHARD] + (2 if has_relic(Relics.Id.ZERO_PRISM) else 0)

func bounce_damage_scale() -> float:
	return 1.0 + 0.15 * gear[Item.GLASS_PRISM] + 0.15 * ranks[Talent.PIERCE_MASTER]

func clear_bonus_scale() -> float:
	return 1.0 + 0.35 * gear[Item.LUCKY_CORN] + 0.22 * gear[Item.STUB] + 0.18 * gear[Item.LIGHTBOX] + 0.20 * gear[Item.GOLDEN_TOKEN] + 0.18 * gear[Item.COUPON_CLIPPER] + 0.45 * gear[Item.GOLDEN_PIGGY] + 0.25 * ranks[Talent.CORN_COMPOUND] + 0.15 * ranks[Talent.GOLD_RUSH] + 0.10 * ranks[Talent.CORN_SAVVY] + (0.50 if has_relic(Relics.Id.STAR_CORNUCOPIA) else 0.0)

func max_shield_charges() -> int:
	return mini(9, 1 + int(hero_id == Heroes.Id.STAGEHAND) + gear[Item.KEVLAR_VEST] + gear[Item.TEMPERED_GLASS] + gear[Item.LAW_BOOKS] + gear[Item.SHIELD_GENERATOR] + gear[Item.AEGIS_BUCKLE] + ranks[Talent.SHIELD_MASTER] + ranks[Talent.BULWARK_PIN] + (2 if has_relic(Relics.Id.HOLO_AEGIS) else 0))

func starting_shields() -> int:
	var charges := int(hero_id == Heroes.Id.STAGEHAND) + int(ranks[Talent.SHIELD_WALL] > 0)
	return mini(max_shield_charges(), charges + gear[Item.KEVLAR_VEST] + gear[Item.TEMPERED_GLASS] + gear[Item.SHIELD_GENERATOR] + gear[Item.AEGIS_BUCKLE] + (2 if has_relic(Relics.Id.HOLO_AEGIS) else 0))

func bounty_reward_scale() -> float:
	return 1.0 + 0.50 * ranks[Talent.BOUNTY_BOOST] + 0.35 * gear[Item.RESERVE] + 0.60 * gear[Item.BOUNTY_MEDAL]

func execute_scale() -> float:
	return minf(2.20, 1.0 + 0.28 * gear[Item.EXEC_LENS] + 0.24 * gear[Item.EXEC_GAVEL_PIN] + 0.18 * ranks[Talent.EXEC_INSTINCT] + 0.16 * ranks[Talent.EXEC_EDGE])

func ice_fire_scale() -> float:
	return minf(2.80, 1.0 + 0.55 * gear[Item.ICE_FIRE_CUP] + 0.45 * gear[Item.ICE_FIRE_FLASK] + 0.30 * ranks[Talent.ICE_FIRE_SYN] + 0.25 * ranks[Talent.DUAL_FLASK])

func explosive_area_scale() -> float:
	return minf(2.40, 1.0 + 0.25 * gear[Item.POPCORN_BUCKET] + 0.18 * gear[Item.WICK] + 0.18 * gear[Item.SUBWOOFER_COIL] + 0.16 * gear[Item.TAPIOCA_SCOOP] + 0.16 * gear[Item.TRANSFORMER_BOX] + 0.35 * gear[Item.DEMOLITION_BELT] + 0.15 * ranks[Talent.PYRO_MANIAC])

func summon_damage_scale() -> float:
	return (1.35 if has_relic(Relics.Id.IKUN_COMMAND) else 1.0) + (0.30 if has_relic(Relics.Id.ETERNAL_FANLIGHT) else 0.0) + 0.25 * gear[Item.SPOOL] + 0.18 * gear[Item.OIL] + 0.24 * gear[Item.FAN_BOOK] + 0.22 * gear[Item.HOLO_BADGE] + 0.22 * gear[Item.GIMBAL_GYRO] + 0.22 * gear[Item.ORIGAMI_FOIL] + 0.18 * gear[Item.CASE_FOLDER] + 0.55 * gear[Item.FAN_CONTRACT] + 0.35 * gear[Item.STAGE_DIRECTOR] + 0.25 * ranks[Talent.SUMMON_LEGION] + 0.15 * ranks[Talent.SWARM_NODE]

func summon_crit_bonus() -> float:
	return minf(0.60, 0.20 * gear[Item.CHEER_BATON])

func summon_crit_mult_bonus() -> float:
	return 0.40 * gear[Item.CHEER_BATON]

func beat_fourth_mult() -> float:
	var base := 2.0 if gear[Item.METRONOME] > 0 else 1.0
	return base + 0.25 * ranks[Talent.BEAT_MASTER] + 0.18 * ranks[Talent.ENCORE_BEAT] + 0.28 * gear[Item.SHEET] + 0.22 * gear[Item.WHISTLE] + 0.26 * gear[Item.GOLD_STYLUS] + 0.35 * gear[Item.RHYTHM_DRUMSTICK] + 0.32 * gear[Item.RHYTHM_GLOVE] + (0.65 if has_relic(Relics.Id.DJ_CORE) else 0.0) + (0.35 if hero_id == Heroes.Id.DJ else 0.0)

func hurt_heat_loss() -> float:
	var base := maxf(5.0, 20.0 - 8.0 * ranks[Talent.FAN_SHIELD] - 5.0 * gear[Item.HYPE_BODY] + 8.0 * gear[Item.SPOTLIGHT_EGO])
	if gear[Item.THICK_MASK] > 0:
		base *= maxf(0.2, 1.0 - 0.40 * gear[Item.THICK_MASK])
	return base + (10.0 if hero_id == Heroes.Id.PILOT else 0.0) + (8.0 if hero_id == Heroes.Id.DJ else 0.0)

func hurt_invincible_time() -> float:
	return 1.2 + 0.6 * ranks[Talent.FAN_SHIELD] + 0.4 * gear[Item.TURTLE_SHELL] + (0.5 if has_relic(Relics.Id.IRON_FORTRESS) else 0.0)

func thorns_damage() -> int:
	var base := 32 * gear[Item.SPIKE] + 38 * gear[Item.SPIKED_PAULDRON]
	if gear[Item.THORNS_BADGE] > 0:
		base += (40 + 4 * maxi(0, defense())) * gear[Item.THORNS_BADGE]
	if ranks[Talent.THORNS_ARMOR] > 0:
		base += 30 * ranks[Talent.THORNS_ARMOR]
	if ranks[Talent.AEGIS_THORN] > 0:
		base += 24 * ranks[Talent.AEGIS_THORN]
	return base

func summon_cap_bonus() -> int:
	return gear[Item.TURRET_CHIP] + gear[Item.REMOTE_CONCERT] + gear[Item.DRONE_DOCK] + ranks[Talent.SUMMON_CAP] + ranks[Talent.SWARM_NODE] + (1 if has_relic(Relics.Id.ETERNAL_FANLIGHT) else 0)

func synergy_tooltip(s: int) -> Dictionary:
	if s <= 0 or s >= Catalog.SYNERGY_NAMES.size(): return {}
	var c := synergy_count(s)
	var t := synergy_tier(s)
	var info: Array = Catalog.SYNERGY_INFO[s]
	var lines := PackedStringArray([
		("✓ " if t >= 2 else "· ") + String(info[0]),
		("✓ " if t >= 4 else "· ") + String(info[1]),
		("✓ " if t >= 6 else "· ") + String(info[2]),
	])
	if s == Catalog.Synergy.HYPE_CAP and t >= 4:
		var st := hype_cap_stacks()
		lines.append("当前 %d 件生效：%d 层（暴击 +%d%%、伤害 +%d%%）" % [t, st, st * 3, st * 4])
	return {
		"title": "%s  (%d/6)" % [Catalog.SYNERGY_NAMES[s], c],
		"badge": "%d 件套生效" % t if t > 0 else "未激活",
		"lines": lines,
	}

static func mitigate(raw_damage: float, def: float) -> int:
	if raw_damage <= 0.0: return 0
	var mult := 20.0 / (20.0 + def) if def >= 0.0 else 1.0 + (-def) / 20.0
	return maxi(1, roundi(raw_damage * mult))

func defense() -> int:
	var fan_bonus := mini(6, synergy_count(Catalog.Synergy.IKUN)) if gear[Item.FAN_WALL_BADGE] > 0 else 0
	var empire_def := mini(15, money / 50) if has_relic(Relics.Id.CORN_EMPIRE) else 0
	return maxi(-15, Heroes.BASE_DEF[hero_id] + growth[Stat.DEFENSE] + 3 * gear[Item.SKI] + 3 * gear[Item.MUFF] + 3 * gear[Item.SPIKE] + 3 * gear[Item.JADE_PENDANT] + 3 * gear[Item.TITAN_RIVET] + 3 * gear[Item.REFLECTIVE_TAPE] \
		+ 3 * ranks[Talent.IRON_SKIN] \
		+ 4 * ranks[Talent.FORTRESS_SKIN] \
		+ 2 * ranks[Talent.STEEL_OVERALLS] \
		+ 6 * ranks[Talent.MOUNTAIN_STANCE] \
		+ 3 * ranks[Talent.THORNS_ARMOR] \
		+ 2 * ranks[Talent.ELITE_BREAKER] \
		+ 2 * ranks[Talent.SHIELD_MASTER] \
		+ 2 * ranks[Talent.AEGIS_THORN] \
		+ 2 * ranks[Talent.BULWARK_PIN] \
		+ 2 * ranks[Talent.IRON_DODGE] \
		+ ranks[Talent.RELIC_AFFINITY] * relics.size() \
		- 2 * ranks[Talent.BERSERK_HEART] \
		+ (12 if has_relic(Relics.Id.IRON_FORTRESS) else 0) + (6 if has_relic(Relics.Id.HOLO_AEGIS) else 0) + empire_def \
		+ 4 * gear[Item.SPIKED_PAULDRON] + 3 * gear[Item.AEGIS_BUCKLE] - 3 * gear[Item.CHILI_ESSENCE] - 3 * gear[Item.FEATHER_CLOAK] \
		+ 4 * gear[Item.KEVLAR_VEST] \
		+ 3 * gear[Item.SHIN_GUARD] \
		+ 4 * gear[Item.BRIEFCASE] \
		+ 5 * gear[Item.THICK_MASK] \
		+ 4 * gear[Item.PADDED_OVERALLS] \
		+ 3 * gear[Item.FAN_WALL_BADGE] + fan_bonus \
		+ 6 * gear[Item.TEMPERED_GLASS] \
		+ 8 * gear[Item.GOLDEN_BELL] \
		+ 5 * gear[Item.PR_ROD] \
		+ 7 * gear[Item.IRON_WILL] \
		+ 9 * (gear[Item.HEAVY_ARMOR_VEST] + int(evolved.has(Item.IRON_SHOULDER))) \
		+ 6 * gear[Item.TURTLE_SHELL] \
		+ 3 * gear[Item.CRYOGENIC_GEL] \
		+ 5 * gear[Item.LAW_BOOKS] \
		+ 3 * gear[Item.WRIST_WEIGHT] \
		+ 4 * gear[Item.SHIELD_GENERATOR] \
		+ 5 * gear[Item.THORNS_BADGE] \
		- 6 * gear[Item.GLASS] \
		- 5 * gear[Item.GLASS_CANNON_MIC] \
		- 2 * gear[Item.FRAGILE_FINGERS] \
		- 5 * gear[Item.GREED_LEDGER] \
		- 3 * gear[Item.SPOTLIGHT_EGO] \
		- 4 * gear[Item.BLAZE_SHOES])

func hp_loss_of(id: int) -> int:
	match id:
		Item.CONTRACT: return 35
		Item.FRAGILE_FINGERS: return 20
		Item.GOLDEN_PIGGY: return 20
		Item.CAFFEINE_SHOT: return 25
		Item.BLOOD_OVERTIME: return 30
		Item.HYPE_CONTRACT: return 20
	return 0

func can_afford_hp(id: int) -> bool:
	var loss := hp_loss_of(id)
	return loss <= 0 or max_hp() - loss >= 35

func has_spring() -> bool:
	return gear[Item.SPRING] > 0 or evolved.has(Item.SOCCER)

func has_pose_cape() -> bool:
	return gear[Item.POSE_CAPE] > 0 or evolved.has(Item.FLAME_STEP)

func defense_reduction_pct() -> int:
	var d := float(defense())
	if d >= 0.0:
		return roundi((1.0 - 20.0 / (20.0 + d)) * 100.0)
	return -roundi((-d / 20.0) * 100.0)

func max_hp() -> int:
	return maxi(20, Heroes.BASE_HP[hero_id] + growth[Stat.HEALTH] + 22 * gear[Item.CUSHION] + 16 * gear[Item.WRAP] + 18 * gear[Item.ORIGAMI_FOIL] + 25 * gear[Item.BRAWLER_BELT] \
		+ 25 * ranks[Talent.HEART] + 15 * ranks[Talent.IRON_SKIN] + 30 * ranks[Talent.STEEL_OVERALLS] + 20 * ranks[Talent.MOUNTAIN_STANCE] + 15 * ranks[Talent.TITAN_GRIP] \
		+ (60 if has_relic(Relics.Id.IRON_FORTRESS) else 0) \
		+ 30 * gear[Item.KEVLAR_VEST] + 15 * gear[Item.SHIN_GUARD] + 25 * gear[Item.PADDED_OVERALLS] + 35 * gear[Item.GOLDEN_BELL] + 45 * gear[Item.HEAVY_ARMOR_VEST] \
		- 35 * gear[Item.CONTRACT] - 20 * gear[Item.FRAGILE_FINGERS] - 20 * gear[Item.GOLDEN_PIGGY] - 25 * gear[Item.CAFFEINE_SHOT] - 30 * gear[Item.BLOOD_OVERTIME] - 20 * gear[Item.HYPE_CONTRACT])

func speed() -> float:
	var pose_spd := 0.30 if pose_speed_left > 0.0 else 0.0
	var penalty := 0.04 * gear[Item.PADDED_OVERALLS] + 0.10 * gear[Item.REMOTE_CONCERT] + 0.08 * gear[Item.SPICY_HOTPOT] \
		+ 0.10 * gear[Item.IRON_WILL] + 0.12 * gear[Item.HEAVY_ARMOR_VEST] + 0.06 * gear[Item.VELVET_ROPE] \
		+ 0.08 * gear[Item.WRIST_WEIGHT] + 0.08 * gear[Item.DRONE_DOCK] + 0.05 * ranks[Talent.MOUNTAIN_STANCE]
	var heavy_mult := maxf(0.55, 1.0 - penalty)
	var bonus := 1.0 + growth[Stat.SPEED]*0.01 + 0.06 * gear[Item.SODA] + 0.08 * gear[Item.SPRINT] + 0.09 * gear[Item.SILK] + 0.07 * gear[Item.RUSH_PASS] + 0.10 * gear[Item.FEATHER_CLOAK] + 0.12 * ranks[Talent.SPEED] + 0.10 * ranks[Talent.SONIC_SPEED] + 0.15 * ranks[Talent.LIGHT_FEET] + 0.06 * ranks[Talent.PHANTOM_STEP] \
		+ 0.15 * gear[Item.SNEAKERS] + 0.05 * gear[Item.BADGE] + 0.12 * gear[Item.SPEED_SKATES] \
		+ 0.22 * gear[Item.BLAZE_SHOES] + 0.18 * gear[Item.CAFFEINE_SHOT] + pose_spd \
		+ (0.10 if synergy_tier(Catalog.Synergy.SPORT) >= 2 else 0.0)
	return clampf(255.0 * Heroes.SPEED[hero_id] * heavy_mult * bonus, 135.0, 460.0)

func cooldown() -> float:
	var slow_mult := 1.0 + 0.08 * gear[Item.GOLDEN_BELL] + 0.12 * gear[Item.LAW_BOOKS]
	return 2.4 * slow_mult * maxf(0.4, 1.0 - 0.15 * ranks[Talent.DASH] - 0.12 * gear[Item.SPRINT] - 0.11 * gear[Item.SPRINT_ANKLET] - 0.09 * gear[Item.CUSHION] - 0.1 * gear[Item.TIMER] - 0.10 * ranks[Talent.SONIC_SPEED] - 0.12 * ranks[Talent.LIGHT_FEET] - 0.08 * ranks[Talent.AGILE_STRIDE] - 0.20 * gear[Item.SNEAKERS] - 0.10 * gear[Item.DASH_SPARK] - 0.20 * gear[Item.BLAZE_SHOES] - (0.15 if synergy_tier(Catalog.Synergy.SPORT) >= 2 else 0.0))

func _active_stat_hype() -> StatHype:
	return null

func crit_rate() -> float:
	var active := _active_stat_hype()
	if active and active.pose_crit_left > 0.0: return 1.0
	var skate_crit := maxf(0.0, (speed() - 260.0) * 0.002 * gear[Item.SPEED_SKATES])
	var sport_c := 0.25 if sport_crit_left > 0.0 else 0.0
	var raw := 0.05 + growth[Stat.CRIT]*0.01 + 0.06 * gear[Item.LACE_CUFF] + 0.06 * gear[Item.RHYTHM_GLOVE] + 0.07 * gear[Item.CRYSTAL_PICK] + 0.05 * gear[Item.PALM] + 0.08 * gear[Item.FILTER] + 0.06 * gear[Item.ROD] + 0.15 * (ranks[Talent.CRIT] + gear[Item.SUNGLASSES]) + 0.08 * ranks[Talent.FROST_LORD] + 0.12 * ranks[Talent.CRIT_FRENZY] + 0.05 * ranks[Talent.SNIPER_DRILL] \
		+ 0.10 * gear[Item.CRIT_RING] + 0.06 * gear[Item.PR_ROD] + 0.20 * gear[Item.GLASS_CANNON_MIC] + 0.18 * gear[Item.LASER_SIGHT] + 0.10 * gear[Item.CRIT_VAMP] \
		+ (0.25 if has_relic(Relics.Id.CRIT_STORM) else 0.0) + 0.03 * hype_cap_stacks() + skate_crit + sport_c \
		- 0.10 * gear[Item.STAGE_EARPIECE] - 0.15 * gear[Item.FAN_CONTRACT] - 0.10 * gear[Item.HEAVY_ARMOR_VEST]
	var base := clampf(raw, 0.0, 0.75)
	return clampf(base + active.crit_bonus(), 0.0, 0.90) if active and active.tier == 2 else base

func crit_multiplier() -> float:
	return 2.0 + growth[Stat.CRIT_DAMAGE]*0.01 + 0.32 * gear[Item.FILTER] + 0.5 * gear[Item.SUNGLASSES] + 1.5 * gear[Item.GLASS] + 0.65 * gear[Item.GLASS_CANNON_MIC] + 0.50 * gear[Item.GREED_LEDGER] + 0.40 * gear[Item.HAWKEYE_VISOR] \
		+ 0.35 * ranks[Talent.CRIT_DMG] + 0.25 * ranks[Talent.CRIT_FRENZY] + 0.45 * ranks[Talent.TITAN_BLOW] + 0.20 * ranks[Talent.SNIPER_DRILL] + (0.80 if has_relic(Relics.Id.CRIT_STORM) else 0.0)

func hit_damage(id:int, critical:bool, multiplier := 1.0) -> int:
	var base:float = DAMAGE[id][maxi(1,gear[id])-1] * power()
	if id == Item.IRON_SHOULDER:
		var def_mult := 6.0 if evolved.has(id) else 3.0
		base += float(maxi(0, defense())) * def_mult * power()
	if Catalog.has_tag(id, Catalog.Tag.MELEE):
		var m_mult := maxf(0.35, 1.0 + 0.30 * gear[Item.BAND] + 0.15 * gear[Item.LACE_CUFF] + 0.18 * gear[Item.PALM] + 0.22 * gear[Item.TRAINER] + 0.20 * gear[Item.CHALK_BAG] + 0.16 * gear[Item.BEARING_OIL] + 0.16 * gear[Item.TITAN_RIVET] + 0.18 * gear[Item.BRASS_RESONATOR] + 0.40 * gear[Item.BRAWLER_BELT] + 0.45 * gear[Item.HEAVY_IRON_BALL] + 0.35 * gear[Item.WRIST_WEIGHT] + 0.25 * gear[Item.BOXING_WRAP] + 0.20 * ranks[Talent.MELEE_UP] + 0.28 * ranks[Talent.BRAWLER_SPEC] + 0.22 * ranks[Talent.BERSERK_SWING] + 0.18 * ranks[Talent.TITAN_GRIP] - 0.30 * gear[Item.SNIPER_MONO] - 0.25 * gear[Item.STAGE_DIRECTOR] - 0.25 * gear[Item.HAWKEYE_VISOR])
		base *= m_mult
		if hero_id==Heroes.Id.FIGHTER: base *= 1.35
		if hero_id==Heroes.Id.MARSHAL: base *= 0.85
	if Catalog.has_tag(id, Catalog.Tag.RANGED):
		var r_mult := maxf(0.35, 1.0 + 0.20 * ranks[Talent.RANGED_UP] + 0.20 * ranks[Talent.EAGLE_EYE] + 0.12 * gear[Item.ZOOM] + 0.22 * gear[Item.AMMO] + 0.18 * gear[Item.RED_TASSEL] + 0.14 * gear[Item.CUMIN_JAR] + 0.36 * gear[Item.HAWKEYE_VISOR] + 0.25 * ranks[Talent.SNIPER_SPEC] + 0.42 * gear[Item.SNIPER_MONO] - 0.25 * gear[Item.BOXING_WRAP])
		base *= r_mult
	if Catalog.has_any_tag(id, Catalog.Tag.EXPLOSIVE | Catalog.Tag.FIRE):
		var f_mult := 1.0 + 0.35 * gear[Item.CHILI] + 0.50 * gear[Item.SPICY_HOTPOT] + 0.25 * gear[Item.CHILI_ESSENCE] + 0.25 * ranks[Talent.FIRE_UP] + 0.25 * ranks[Talent.PYRO_MANIAC] + 0.18 * ranks[Talent.FLAME_CORE]
		if Catalog.has_tag(id, Catalog.Tag.FIRE): f_mult += 0.25 * gear[Item.BLAZE_SHOES]
		if Catalog.has_tag(id, Catalog.Tag.EXPLOSIVE): f_mult += 0.40 * gear[Item.DEMOLITION_BELT]
		if hero_id==Heroes.Id.ALCHEMIST: f_mult *= 1.35
		base *= f_mult
	if id == Item.ABACUS: base *= 1.0 + 0.06 * mini(10, money / 10)
	if id == Item.GOLD_ABACUS: base *= 1.0 + 0.08 * mini(10, money / 15)
	return maxi(1, roundi(base * multiplier * (crit_multiplier() if critical else 1.0)))

func pickup_radius() -> float:
	return maxf(45.0, 100.0 + 100.0 * gear[Item.MAGNET] + 55 * gear[Item.BROOM] + 70 * gear[Item.COMPASS] + 75 * gear[Item.MAGNETIC_BADGE] + 80.0 * gear[Item.MAGNET_FAN] + 90.0 * gear[Item.VELVET_ROPE] + 80.0 * ranks[Talent.PICKUP] - 30.0 * gear[Item.DEMOLITION_BELT])

func projectile_radius(id:int) -> float:
	return float(Catalog.PROJECTILE_RADIUS[id])*scale_factor()

func arc_angle() -> float:
	return deg_to_rad(45+gear[Item.PADDLE]*15)

func missing_hp() -> int:
	return maxi(0, max_hp() - hp)

func power() -> float:
	var greed := minf(0.36, 0.03 * ranks[Talent.GREED_DMG] * (money / 20))
	var blood := (0.18 * gear[Item.BLOOD_MIC] + 0.08 * ranks[Talent.BLOOD_FURY]) * (float(missing_hp()) / 20.0)
	var combo_b := minf(0.40, 0.04 * (combo / 10)) if has_relic(Relics.Id.COMBO_TROPHY) else 0.0
	var empire_b := minf(0.90, 0.06 * (money / 50)) if has_relic(Relics.Id.CORN_EMPIRE) else 0.0
	var relic_aff := 0.08 * ranks[Talent.RELIC_AFFINITY] * relics.size()
	var base := 1.00 + growth[Stat.POWER]*0.01 + 0.12 * gear[Item.CROWN] + 0.6 * gear[Item.CONTRACT] + 0.10 * gear[Item.BADGE] + 0.26 * gear[Item.HYPE_CONTRACT] + 0.38 * gear[Item.BLOOD_OVERTIME] - 0.10 * gear[Item.TAX_AUDITOR] \
		+ 0.15 * ranks[Talent.POWER] + 0.28 * ranks[Talent.BERSERK_HEART] + 0.12 * ranks[Talent.GRAND_FINALE] \
		+ 0.04 * mini(6, money / 10) * gear[Item.NECKLACE] + 0.04 * hype_cap_stacks() + greed + blood + combo_b + empire_b + relic_aff \
		+ (0.35 if has_relic(Relics.Id.TITAN_GLOVE) else 0.0) \
		+ (0.5 * ranks[Talent.LAST_STAND] if hp * 100 <= max_hp() * 35 else 0.0) + bonus_power
	var active := _active_stat_hype()
	return maxf(0.35, base + (active.damage_bonus() if active else 0.0))

func haste() -> float:
	var blood := 0.12 * gear[Item.BLOOD_MIC] * (float(missing_hp()) / 20.0)
	var gloves := gear[Item.RAGE_GLOVE] + int(evolved.has(Item.AXE_GUITAR))
	var rage := minf(0.60, 0.02 * mini(15, rage_stacks) * gloves)
	var hedge := minf(0.60, 0.06 * gear[Item.HEDGE_FUND] * mini(6, money / 30))
	var base := 1.0 + growth[Stat.HASTE]*0.01 + 0.07 * gear[Item.SHEET] + 0.08 * gear[Item.BELL] + 0.1 * gear[Item.TIMER] + 0.06 * gear[Item.AMMO] + 0.07 * gear[Item.RED_TASSEL] + 0.08 * gear[Item.BEARING_OIL] + 0.08 * gear[Item.MAGNESIUM_WIRE] + 0.15 * ranks[Talent.HASTE] + 0.12 * ranks[Talent.QUICK_DRAW] + 0.10 * ranks[Talent.GRAND_FINALE] \
		+ 0.08 * gear[Item.SELFIE_POLE] + 0.06 * gear[Item.HOURGLASS] + 0.08 * gear[Item.BADGE] \
		+ 0.32 * gear[Item.FRAGILE_FINGERS] + 0.22 * gear[Item.CAFFEINE_SHOT] + 0.18 * gear[Item.BOXING_WRAP] + 0.10 * gear[Item.RHYTHM_DRUMSTICK] \
		- 0.12 * gear[Item.TURTLE_SHELL] - 0.10 * gear[Item.CRYOGENIC_GEL] - 0.08 * gear[Item.SECOND_HAND_BAG] - 0.08 * gear[Item.FROST_PRISM] \
		+ (0.18 if has_relic(Relics.Id.DJ_CORE) else 0.0) \
		+ blood + rage + hedge + (0.3 * ranks[Talent.LAST_STAND] if hp * 100 <= max_hp() * 35 else 0.0) + bonus_haste
	var active := _active_stat_hype()
	if hero_id==Heroes.Id.GRINDER: base += 0.03*mini(15,combo)
	return clampf(base + (active.haste_bonus() if active else 0.0), 0.45, 2.5)

func scale_factor() -> float:
	return 1.0+0.25*ranks[Talent.SCALE]

func range_scale(id: int = -1) -> float:
	var scale := 1.0 + growth[Stat.RANGE]*0.01 + 0.14 * gear[Item.ZOOM] + 0.1 * gear[Item.SPOOL] + 0.12 * gear[Item.GOLD_STYLUS] + 0.14 * gear[Item.INK_PAD] + 0.12 * gear[Item.GIMBAL_GYRO] + 0.12 * gear[Item.CRYSTAL_PICK] + 0.14 * gear[Item.REFLECTIVE_TAPE] + 0.25 * ranks[Talent.LONG_ARMS] + 0.12 * ranks[Talent.QUICK_DRAW] + 0.10 * ranks[Talent.EAGLE_EYE] + 0.25 * gear[Item.SELFIE_POLE] + (0.25 if has_relic(Relics.Id.TITAN_GLOVE) else 0.0)
	if id >= 0 and Catalog.has_any_tag(id, Catalog.Tag.RANGED | Catalog.Tag.SUMMON):
		scale += 0.40 * gear[Item.TELESCOPE] + 0.35 * gear[Item.SNIPER_MONO] + 0.15 * ranks[Talent.SNIPER_SPEC] - 0.25 * gear[Item.HEAVY_IRON_BALL] - 0.20 * gear[Item.BRAWLER_BELT]
	if id >= 0 and Catalog.has_tag(id, Catalog.Tag.RANGED):
		if hero_id == Heroes.Id.FIGHTER: scale *= 0.85
		if hero_id == Heroes.Id.PHOTOGRAPHER: scale *= 1.20
		if hero_id == Heroes.Id.ALCHEMIST: scale *= 0.88
	return maxf(0.45, scale)

func summon_attack_scale() -> float:
	var ikun6 := 0.30 if synergy_tier(Catalog.Synergy.IKUN) >= 6 else 0.0
	return ikun_duration_scale() + 0.20 * ranks[Talent.SUMMON_UP] + 0.15 * ranks[Talent.SUMMON_LEGION] + 0.20 * ranks[Talent.DRONE_TUNE] + 0.25 * gear[Item.TURRET_CHIP] + 0.25 * gear[Item.FAN_CONTRACT] + 0.28 * gear[Item.DRONE_DOCK] + ikun6

func interval(id: int) -> float:
	var bat := maxf(0.4, 1.0 - 0.2 * gear[Item.BATTERY]) if Catalog.has_any_tag(id, Catalog.Tag.RANGED | Catalog.Tag.SUMMON) else 1.0
	var is_summon: bool = Catalog.has_tag(id, Catalog.Tag.SUMMON)
	var is_ikun: bool = Catalog.synergy_of(id) == Catalog.Synergy.IKUN
	var summon_div := summon_attack_scale() if is_summon else (1.0 + (0.30 if (is_ikun and synergy_tier(Catalog.Synergy.IKUN) >= 6) else 0.0))
	var smg_div := (1.0 + minf(0.50, 0.05 * (money / 20))) if id == Item.CORN_SMG else 1.0
	return GAP[id][gear[id] - 1] / (haste() * summon_div * smg_div) * bat

func reach(id: int) -> float:
	var area:=Catalog.has_tag(id, Catalog.Tag.AREA)
	return REACH[id][maxi(1,gear[id])-1]*scale_factor()*range_scale(id)*(area_scale() if area else 1.0)

func area_scale() -> float:
	return maxf(0.50, 1.0 + 0.25 * gear[Item.AMP] + 0.12 * gear[Item.BROOM] + 0.13 * gear[Item.MUFF] + 0.35 * gear[Item.STAGE_EARPIECE] + 0.38 * gear[Item.MEGAPHONE_OVERLOAD] - 0.18 * gear[Item.LASER_SIGHT] + 0.18 * ranks[Talent.AREA_UP] + (0.18 if synergy_tier(Catalog.Synergy.IDOL) >= 2 else 0.0) + (0.25 if has_relic(Relics.Id.TITAN_GLOVE) else 0.0))

func body_scale() -> float:
	return Heroes.SIZE[hero_id] * scale_factor() * maxf(0.45, 1.0 - 0.2 * gear[Item.MINI])

func bounce_reach() -> float:
	var extra:float = bounce_bonus() * Catalog.EVOLUTION.reach_per_rank if golden_ball else 0.0
	return (Catalog.BOUNCE_REACH + extra) * scale_factor()

func trait_description(id:int) -> String:
	if id < 0:
		return Catalog.FALLBACK_TRAITS[id][1]
	if id==Talent.BOUNCE and golden_ball:
		return "黄金铁山球弹射距离 +%d" % Catalog.EVOLUTION.reach_per_rank
	return TRAITS[id][1]

func _gear_income_pct() -> int:
	return maxi(-50, 30 * gear[Item.NECKLACE] + 18 * gear[Item.BELL] + 16 * gear[Item.RESERVE] + 15 * gear[Item.MAGNETIC_BADGE] + 80 * gear[Item.WALLET] + 20 * gear[Item.GOLD_MAGNET] \
		+ 25 * gear[Item.GOLDEN_PIGGY] + 65 * gear[Item.GREED_LEDGER] + 20 * gear[Item.BOUNTY_MEDAL] - 15 * gear[Item.UNDERGROUND_PASS] \
		+ (20 if synergy_tier(Catalog.Synergy.HYPE_CAP) >= 2 else 0) + (60 if has_relic(Relics.Id.CORN_EMPIRE) else 0) \
		+ 15 * ranks[Talent.CORN_UP] + 22 * ranks[Talent.GOLD_RUSH] + 16 * ranks[Talent.CORN_SAVVY])

func income(amount: int, bonus := true) -> int:
	var factor := 10000
	if bonus:
		var active := _active_stat_hype()
		var heat_pct := active.corn_bonus_tenths() if active else 0
		factor = (100 + _gear_income_pct()) * (100 + heat_pct)
	remainder += amount * 2 * factor
	amount = remainder / CORN_DENOM
	remainder %= CORN_DENOM
	money += amount
	earned += amount
	return amount

func dodge_pct() -> int:
	var total := growth[Stat.DODGE] + 3 * ranks[Talent.PHANTOM_STEP] + 4 * ranks[Talent.IRON_DODGE]
	for id in Catalog.DODGE_WEAPONS:
		total += Catalog.dodge_bonus(id, gear[id])
	for id in Catalog.DODGE_ACCESSORIES:
		total += Catalog.dodge_bonus(id, gear[id])
	return mini(total, Catalog.DODGE_LIMIT)

func roll() -> void:
	if not options.is_empty() or xp < xp_for_level(level + 1):
		return
	level += 1
	var pool := range(STATS.size())
	if speed() >= 460.0: pool.erase(Stat.SPEED)
	if haste() >= 2.5: pool.erase(Stat.HASTE)
	if crit_rate() >= 0.75: pool.erase(Stat.CRIT)
	if dodge_pct() >= Catalog.DODGE_LIMIT: pool.erase(Stat.DODGE)
	for i in 3:
		options.append(pool.pop_at(rng.randi_range(0,pool.size()-1)))

func choose(index: int) -> void:
	if index < 0 or index >= options.size(): return
	var id := options[index]
	if id<0 or id>=STATS.size(): return
	var value: int = STATS[id][1]
	growth[id] += value
	if id == Stat.HEALTH: hp = mini(max_hp(),hp+value)
	options.clear()
	invincible = maxf(invincible,0.5)
	roll()

func learn_talent(id: int) -> bool:
	if id < 0 or id >= TRAITS.size() or ranks[id] >= TRAITS[id][2]: return false
	var old_max := max_hp()
	ranks[id] += 1
	hp = mini(max_hp(),hp+max_hp()-old_max)
	if id == Talent.SHIELD_WALL: shield_charges = maxi(shield_charges,1)
	return true

func count_slots(first: int,last: int) -> int:
	var n := 0
	for i in range(first,last):
		n += int(gear[i] > 0)
	return n

func owned_slots(ids: Array) -> int:
	var count := 0
	for id in ids:
		count += int(gear[id] > 0)
	return count

func max_tier(id: int) -> int:
	return DAMAGE[id].size() if id in WEAPON_IDS else 1

func price_factor() -> float:
	var disc := 0.10 * float(ranks[Talent.SHOP_DISC]) + 0.08 * float(ranks[Talent.BARGAIN_PRO]) + 0.06 * float(ranks[Talent.SCOUT_EYE]) + 0.05 * float(ranks[Talent.COUPON_MIND]) \
		+ (0.20 if has_relic(Relics.Id.VIP_MALL) else 0.0) \
		+ minf(0.45, 0.12 * float(gear[Item.BARGAIN_MIC])) + minf(0.36, 0.18 * float(gear[Item.TAX_AUDITOR])) + minf(0.30, 0.15 * float(gear[Item.SECOND_HAND_BAG])) + 0.10 * float(gear[Item.GOLD_ABACUS_RING])
	var up := 0.30 * float(gear[Item.WALLET]) + 0.15 * float(gear[Item.MEGAPHONE_OVERLOAD])
	return maxf(0.35, 1.0 + up - disc)

func shop_cashback(cost: int) -> int:
	var pct := minf(0.50, 0.15 * float(gear[Item.CASHBACK_BAG]) + 0.12 * float(gear[Item.TAX_AUDITOR]) + 0.10 * float(gear[Item.GOLD_ABACUS_RING]) + 0.10 * float(ranks[Talent.CASHBACK_PRO]) + 0.08 * float(ranks[Talent.LUCKY_DEAL]))
	if cost <= 0 or pct <= 0.0: return 0
	return floori(float(cost) * pct)

func reroll_discount_pct() -> float:
	return minf(0.75, 0.25 * float(gear[Item.COUPON_BOOK]) + 0.20 * float(gear[Item.UNDERGROUND_PASS]) + 0.20 * float(gear[Item.COUPON_CLIPPER]) + 0.15 * float(ranks[Talent.BARGAIN_PRO]) + 0.12 * float(ranks[Talent.COUPON_MIND]))

func carried_lock_discount_pct() -> float:
	return minf(0.60, 0.20 * float(gear[Item.LOCK_SAFE]) + 0.15 * float(gear[Item.SECOND_HAND_BAG]) + 0.15 * float(ranks[Talent.LOCK_EXPERT]) + 0.10 * float(ranks[Talent.LUCKY_DEAL]))

func free_refresh_bonus() -> int:
	return gear[Item.VIP_PASS] + gear[Item.UNDERGROUND_PASS] + ranks[Talent.VIP_SHOPPER] + (2 if has_relic(Relics.Id.VIP_MALL) else 0) + (1 if has_relic(Relics.Id.STAR_CORNUCOPIA) else 0)

func tier2_scout_bonus() -> float:
	return minf(0.55, 0.15 * float(gear[Item.STAGE_SCOUT]) + 0.12 * float(ranks[Talent.SCOUT_EYE]))

func price(id: int) -> int:
	return maxi(1, ceili(base_price(id) * price_factor())) if base_price(id) > 0 else 0

func base_price(id:int) -> int:
	if id not in SHOP_IDS:
		return 0
	if id in WEAPON_IDS and gear[id] > 0:
		if spare.has(id): return UPGRADE[1]/2
		return UPGRADE[gear[id]-1] if gear[id] < max_tier(id) else 0
	return PRICES[id]

func unavailable(id: int) -> String:
	if id not in SHOP_IDS:
		return "未知物品"
	if id in WEAPON_IDS:
		if gear[id] >= max_tier(id): return "已满级"
		if gear[id] == 0 and owned_slots(WEAPON_IDS) >= weapon_slots: return "武器已满"
	else:
		if id in Catalog.UNIQUE_ACCESSORIES and gear[id] > 0: return "已装备"
		if id == Item.SPRING and has_spring(): return "已并入"
		if id == Item.POSE_CAPE and has_pose_cape(): return "已并入"
		if id == Item.REVIVE and revived: return "已复活"
		if not can_afford_hp(id): return "生命过低"
		if accessory_slots >= 0 and gear[id] == 0 and owned_slots(ACCESSORY_IDS) >= accessory_slots: return "饰品已满"
	if money < price(id): return "玉米不足"
	return ""

func buy(id: int) -> bool:
	if not shopping or unavailable(id) != "":
		return false
	var cost := price(id)
	var net := cost - shop_cashback(cost)
	spent[id]=spent.get(id,0)+net
	# Catalogue purchases request a matching copy. Shelf purchases specify the rolled tier.
	apply_offer(id, maxi(1,gear[id]) if id in WEAPON_IDS else 1, cost)
	return true

func refund(id: int) -> int:
	if id in WEAPON_IDS:
		var cost: int = PRICES[id]
		for tier in gear[id] - 1:
			cost += UPGRADE[tier]
		return int(spent.get(id, cost)) / 2
	var count: int = gear[id]
	var total_spent: int = int(spent.get(id, PRICES[id] * count))
	return int(total_spent / maxi(1, count)) / 2

func can_sell(id: int) -> bool:
	if not shopping or id not in SHOP_IDS:
		return false
	if id == Heroes.STARTERS[hero_id]: return false
	if id in WEAPON_IDS and owned_slots(WEAPON_IDS) <= 1:
		return false
	return gear[id] > 0 and not evolved.has(id)

func sell(id: int) -> bool:
	if not can_sell(id):
		return false
	remember_loadout()
	money += refund(id)
	if id in WEAPON_IDS:
		spent.erase(id)
		spare.erase(id)
		gear[id] = 0
	else:
		var count: int = gear[id]
		var total_spent: int = int(spent.get(id, PRICES[id] * count))
		gear[id] -= 1
		if gear[id] <= 0:
			spent.erase(id)
		else:
			spent[id] = total_spent - int(total_spent / maxi(1, count))
	hp = mini(hp, max_hp())
	shield_charges = mini(shield_charges, max_shield_charges())
	return true

func can_evolve(weapon:int=Item.BASKETBALL) -> bool:
	if not shopping or not Catalog.RECIPES.has(weapon) or evolved.has(weapon): return false
	return gear[weapon]==max_tier(weapon) and gear[Catalog.RECIPES[weapon][0]]>0

func evolve(weapon:int=Item.BASKETBALL) -> bool:
	if not can_evolve(weapon): return false
	remember_loadout()
	var mat: int = Catalog.RECIPES[weapon][0]
	var count: int = gear[mat]
	var total_spent: int = int(spent.get(mat, PRICES[mat] * count))
	gear[mat] = maxi(0, count - 1)
	if gear[mat] <= 0:
		spent.erase(mat)
	else:
		spent[mat] = total_spent - int(total_spent / maxi(1, count))
	evolved[weapon] = mat
	hp = mini(hp, max_hp())
	return true

func weapon_synergies(weapon: int) -> Array[int]:
	var result: Array[int] = []
	var primary: int = Catalog.synergy_of(weapon)
	if primary != 0:
		result.append(primary)
	if evolved.has(weapon):
		var secondary: int = Catalog.synergy_of(evolved[weapon])
		if secondary != 0 and secondary not in result:
			result.append(secondary)
	return result

func display_name(id:int) -> String:
	return Catalog.RECIPES[id][1] if evolved.has(id) else NAMES[id]

func weapon_units(id: int) -> int:
	if gear[id] == 0: return 0
	return (1 << (gear[id]-1)) + int(spare.has(id))

# Shared by the actual shop and the isolated purchase projection.
func apply_offer(id: int, tier: int, cost: int) -> void:
	var rebate := shop_cashback(cost)
	money -= cost
	if rebate > 0:
		money += rebate
	if id in WEAPON_IDS:
		var units := weapon_units(id) + (1 << (tier-1))
		gear[id] = 3 if units >= 4 else (2 if units >= 2 else 1)
		if units == 3: spare[id] = true
		else: spare.erase(id)
	else:
		var old_max := max_hp()
		gear[id] += 1
		var new_max := max_hp()
		if new_max > old_max:
			hp = mini(new_max, hp + (new_max - old_max))
		else:
			hp = mini(hp, new_max)

func panel_stats() -> Dictionary:
	var gear_income := _gear_income_pct()
	var active := _active_stat_hype()
	var heat_income := active.corn_bonus_tenths() if active else 0
	return {
		"max_hp": max_hp(), "power": roundi(power()*100),
		"haste": roundi(haste()*100), "crit_rate": roundi(crit_rate()*100),
		"crit_mult": roundi(crit_multiplier()*100), "range": roundi(range_scale()*100),
		"ranged_range": roundi(range_scale(Item.BASKETBALL)*100),
		"area": roundi(area_scale()*100), "speed": roundi(speed()),
		"cooldown": snappedf(cooldown(), 0.01), "pickup": roundi(pickup_radius()),
		# Heat multiplies drops before equipment applies its own percentage.
		"income": roundi(gear_income+heat_income+gear_income*heat_income/100.0),
		"price_up": roundi(price_factor()*100), "hurt": 1.0+0.5*float(gear[Item.GLASS]),
		"defense": defense(), "dr_pct": defense_reduction_pct(), "dodge": dodge_pct()
	}

func _accessory_total_text(id: int, count: int) -> String:
	match id:
		Item.SUNGLASSES:
			return "当前总生效: 暴击率 +%d%%　暴伤 +%d%%" % [15 * count, 50 * count]
		Item.SNEAKERS:
			return "当前总生效: 移速/冲距 +%d%%　冲刺冷却 −%d%%" % [15 * count, mini(60, 20 * count)]
		Item.NECKLACE:
			return "合计掉落 +%d%%　每 10 玉米伤害 +%d%%（上限 %d%%）" % [30 * count, 4 * count, 24 * count]
		Item.FANG:
			return "当前总生效: 击退回血概率 %d%% (上限30%%)" % mini(30, 3 * count)
		Item.BAND:
			return "当前总生效: 近战武器伤害 +%d%%" % [30 * count]
		Item.AMP:
			return "当前总生效: 范围攻击半径 +%d%%" % [25 * count]
		Item.CLOVER:
			return "当前总生效: 稀有天赋权重 %d (基础28)" % [28 + 20 * count]
		Item.REVIVE:
			return "当前总生效: 致命伤复活一次 (%s)" % ("已触发" if revived else "待命")
		Item.FIRE:
			return "当前总生效: 灼烧概率 %d%% (上限80%%)" % mini(80, 20 * count)
		Item.ICE:
			return "当前总生效: 冻结概率 %d%% (上限50%%)" % mini(50, 12 * count)
		Item.SPRING:
			return "当前总生效: 冲刺结束震退周围黑子"
		Item.BATTERY:
			return "当前总生效: 远程/应援冷却 ×%.2f (下限0.40)" % maxf(0.4, 1.0 - 0.2 * count)
		Item.MINI:
			return "当前总生效: 体型与受击 ×%.2f (下限0.45)" % maxf(0.45, 1.0 - 0.2 * count)
		Item.CONTRACT:
			return "当前总生效: 伤害 +%d%%　生命上限 −%d" % [60 * count, 35 * count]
		Item.GLASS:
			return "当前总生效: 暴击倍率 +%d%%　受伤 ×%.1f" % [150 * count, 1.0 + 0.5 * count]
		Item.WALLET:
			return "当前总生效: 掉落 +%d%%　物价 +%d%%" % [80 * count, 30 * count]
		Item.BOMB:
			return "当前总生效: 每 8 秒定时大瓜爆炸"
		Item.CHILI:
			return "当前总生效: 爆炸与火焰伤害 +%d%%" % [35 * count]
		Item.GLOVE:
			return "当前总生效: 击退力 +%d%%" % [50 * count]
		Item.MAGNET:
			return "当前总生效: 玉米拾取半径 +%d" % [100 * count]
		Item.TELESCOPE:
			return "当前总生效: 远程与应援射程 +%d%%" % [40 * count]
		Item.SELFIE_POLE:
			return "当前总生效: 全武器射程 +%d%%　攻速 +%d%%" % [25 * count, 8 * count]
		Item.HOURGLASS:
			return "当前总生效: 摆 Pose 冷却 −%d%%　全武器攻速 +%d%%" % [mini(65, 18 * count), 6 * count]
		Item.HYPE_BODY:
			return "当前总生效: 热度获取 +%d%%　受伤少扣 %d 热度" % [25 * count, mini(15, 5 * count)]
		Item.BADGE:
			return "当前总生效: 伤害 +%d%%　攻速 +%d%%　移速 +%d%%" % [10 * count, 8 * count, 5 * count]
		Item.LIGHTBOARD:
			return "当前总生效: 黑转粉 +%d%%　聚光灯与应援 +%d%%" % [8 * count, 10 * count]
		Item.CRIT_RING:
			return "当前总生效: 暴击率 +%d%%　暴击回 %d 热度" % [10 * count, 2 * count]
		Item.FROST_CORE:
			return "当前总生效: 对减速/冻结敌伤害 +%d%%" % [35 * count]
		Item.BURN_OIL:
			return "当前总生效: 灼烧跳伤与时长 +%d%%　灼烧死亡爆火星" % [50 * count]
		Item.DASH_SPARK:
			return "当前总生效: 冲刺冷却 −%d%%　冲刺放 %d 道电弧" % [mini(50, 10 * count), 2 + count]
		Item.TURRET_CHIP:
			return "当前总生效: 召唤攻速 +%d%%　上限 +%d" % [25 * count, count]
		Item.BLOOD_MIC:
			return "当前总生效: 每损 1 心伤害 +%d%%　攻速 +%d%%" % [18 * count, 12 * count]
		Item.GOLD_MAGNET:
			return "当前总生效: 掉落 +%d%%　每 10 拾取下次攻击 +%d%%" % [20 * count, 60 * count]
		Item.POSE_MIRROR:
			return "当前总生效: Pose 清 320px 弹幕 +%d 热度　必暴 +%ds" % [15 * count, count]
		Item.ECHO_STONE:
			return "当前总生效: 范围/声波回声触发率 %d%% (上限75%%)" % mini(75, 22 * count)
		Item.GOLDEN_WHISTLE:
			return "当前总生效: 眩晕附加目标 %d%% 当前血量真实伤害" % [8 * count]
		Item.RAGE_GLOVE:
			return "当前总生效: 近战命中叠加攻速最高 +%d%%" % [30 * count]
		Item.HYPE_BATTERY:
			return "当前总生效: 顶流觉醒 +%ds　退出保留 %d 热度" % [3 * count, mini(90, 60 + 15 * count)]
		Item.FAN_BANNER:
			return "当前总生效: 黑转粉爆径 +%d%%　自爆刷新召唤物" % [30 * count]
		Item.GLASS_PRISM:
			return "当前总生效: 远程穿透 +%d　弹射折射伤害 +%d%%" % [count, 15 * count]
		Item.LUCKY_CORN:
			return "当前总生效: 过关玉米 +%d%%　首刷半价" % [35 * count]
		Item.POSE_CAPE:
			return "当前总生效: Pose 后 2.5s 移速 +30% 并获免伤盾"
		Item.KNEE_PAD:
			return "当前总生效: 每移 160px 下次近战 +%d%%" % [45 * count]
		Item.CHEER_BATON:
			return "当前总生效: 召唤暴击 +%d%%　暴伤 +%d%%" % [20 * count, 40 * count]
		Item.SEAL_STAMP:
			return "当前总生效: 精英/Boss 脆弱 3s 承伤 +%d%%" % [20 * count]
		Item.HEDGE_FUND:
			return "当前总生效: 每 30 玉米攻速 +%d%% (上限 +%d%%)" % [6 * count, mini(60, 36 * count)]
		Item.METRONOME:
			return "当前总生效: 每第 4 次武器攻击伤害翻倍"
		Item.KEVLAR_VEST:
			return "当前总生效: 生命上限 +%d　每关开场 +%d 层护盾" % [30 * count, count]
		Item.POPCORN_BUCKET:
			return "当前总生效: 爆炸范围 +%d%%　爆炸掉玉米" % [25 * count]
		Item.SPEED_SKATES:
			return "当前总生效: 移速 +%d%%　超 260 移速转暴击" % [12 * count]
		Item.ICE_FIRE_CUP:
			return "当前总生效: 灼烧且冰控目标承伤 +%d%%" % [55 * count]
		Item.MAGNET_FAN:
			return "当前总生效: 拾取半径 +%d　拾取回 %.1f 热度" % [80 * count, 0.5 * count]
		Item.FIREWORK_TUBE:
			return "当前总生效: 每 10 击杀齐射 %d 枚追踪礼花 (上限12)" % mini(12, 6 + 2 * (count - 1))
		Item.EXEC_LENS:
			return "当前总生效: 对半血以下敌人伤害 +%d%%" % [28 * count]
		Item.VIP_PASS:
			return "当前总生效: 每次进商店免费刷新 +%d 次" % count
		Item.COUPON_BOOK:
			return "当前总生效: 商店刷新费用 −%d%% (上限 75%%)" % mini(75, 25 * count)
		Item.BARGAIN_MIC:
			return "当前总生效: 商店购买折扣 −%d%% (上限 45%%)" % mini(45, 12 * count)
		Item.CASHBACK_BAG:
			return "当前总生效: 商店消费返现 %d%% 玉米 (上限 50%%)" % mini(50, 15 * count)
		Item.STAGE_SCOUT:
			return "当前总生效: 商店刷出 Ⅱ 级武器概率 +%d%% (上限 55%%)" % mini(55, 15 * count)
		Item.LOCK_SAFE:
			return "当前总生效: 带入下关的锁定商品额外 −%d%% 折扣 (上限 60%%)" % mini(60, 20 * count)
	if count > 0 and id >= 0 and id < ITEM_INFO.size():
		var raw_info := String(ITEM_INFO[id])
		var rx := RegEx.new()
		rx.compile("([+−-])(\\d+(?:\\.\\d+)?)(%?)")
		var matches := rx.search_all(raw_info)
		if not matches.is_empty():
			var scaled_text := ""
			var cursor := 0
			for m in matches:
				var prefix_ctx := raw_info.substr(maxi(0, m.get_start() - 6), m.get_start() - maxi(0, m.get_start() - 6))
				scaled_text += raw_info.substr(cursor, m.get_start() - cursor)
				var sign_str := m.get_string(1)
				var num_str := m.get_string(2)
				var pct_str := m.get_string(3)
				var val := float(num_str) * count
				if Catalog.DODGE_ACCESSORIES.has(id) and pct_str == "%" and prefix_ctx.contains("闪避"):
					val = float(mini(Catalog.DODGE_LIMIT, roundi(val)))
				var fmt := ("%.1f" % val) if num_str.contains(".") else str(roundi(val))
				scaled_text += sign_str + fmt + pct_str
				cursor = m.get_end()
			scaled_text += raw_info.substr(cursor)
			return "当前总生效: " + scaled_text
	return "当前总生效: 已叠加 %d 层" % count

func item_tooltip(id: int, dealt: float = 0.0) -> Dictionary:
	if id not in SHOP_IDS or gear[id] <= 0:
		return {}
	var lines := PackedStringArray()
	if id in WEAPON_IDS:
		var roman := ["", "Ⅰ", "Ⅱ", "Ⅲ"]
		var star: String = " ★进化" if evolved.has(id) else (" " + str(roman[mini(3, gear[id])]))
		var syn_names := PackedStringArray()
		for s in weapon_synergies(id):
			syn_names.append(Catalog.SYNERGY_NAMES[s])
		var badge: String = " / ".join(syn_names) if not syn_names.is_empty() else "武器"
		lines.append("伤害 %d   暴击 %d (%d%%)" % [hit_damage(id, false), hit_damage(id, true), roundi(crit_rate() * 100)])
		var range_label := "范围" if Catalog.has_tag(id, Catalog.Tag.AREA) else "射程"
		lines.append("攻速 %.2f 秒/次   %s %d" % [interval(id), range_label, roundi(reach(id))])
		lines.append("本局累计伤害: %d" % roundi(dealt))
		if gear[id] < 3 and spare.has(id):
			lines.append("备用副本: Ⅰ级")
		if evolved.has(id):
			lines.append("进化特效: %s" % Catalog.RECIPES[id][2])
		elif Catalog.RECIPES.has(id):
			var mat: int = Catalog.RECIPES[id][0]
			if can_evolve(id):
				lines.append("★ 可进化：点击武器进化为 %s" % Catalog.RECIPES[id][1])
			else:
				var held := "已持有" if gear[mat] > 0 else "未持有"
				lines.append("进化配方: +%s(%s) → %s（%s）" % [NAMES[mat], held, Catalog.RECIPES[id][1], Catalog.RECIPES[id][2]])
		if Catalog.DODGE_WEAPONS.has(id):
			lines.append("闪避率 +%d%%" % Catalog.dodge_bonus(id,gear[id]))
		return {"title": display_name(id) + star, "badge": badge, "lines": lines, "labels": Catalog.labels(id)}
	var count: int = gear[id]
	var title: String = str(NAMES[id]) + (" ×%d" % count if count > 1 else "")
	var syn_name: String = Catalog.SYNERGY_NAMES[Catalog.synergy_of(id)]
	var badge: String = "%s · %s" % [syn_name, "唯一" if id in Catalog.UNIQUE_ACCESSORIES else ("已持有 %d 件" % count)]
	lines.append(ITEM_INFO[id])
	lines.append(_accessory_total_text(id, count))
	var active_evo := ""
	var any_evo := ""
	for wid in Catalog.RECIPES.keys():
		if int(Catalog.RECIPES[wid][0]) == id and not evolved.has(wid):
			if gear[wid] > 0:
				active_evo = "★ 进化材料：%s Ⅲ → %s" % [NAMES[wid], Catalog.RECIPES[wid][1]]
				break
			elif any_evo == "":
				any_evo = "可用于 %s 进化为 %s" % [NAMES[wid], Catalog.RECIPES[wid][1]]
	if active_evo != "":
		lines.append(active_evo)
	elif any_evo != "":
		lines.append(any_evo)
	return {"title": title, "badge": badge, "lines": lines, "labels": Catalog.labels(id)}
