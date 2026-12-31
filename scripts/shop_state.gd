extends RefCounted

const Catalog := preload("res://scripts/gear_catalog.gd")
const Item := Catalog.Item

const SLOT_COUNT := 8
const T := Catalog.Talent
const Tag := Catalog.Tag
const TALENT_PRICES := [36,56,84]
var talents: Array[int] = []
var purchased: Array[int] = []
var talent_rng := RandomNumberGenerator.new()

var offers: Array[Dictionary] = []
var reroll_count := 0
var trending := false
var free_refreshes := 0
var free_refresh := false
var rng := RandomNumberGenerator.new()

func reset(seed_val := -1) -> void:
	offers.clear()
	talents.clear()
	purchased.clear()
	trending = false
	free_refreshes = 0
	free_refresh = false
	reroll_count = 0
	if seed_val >= 0:
		rng.seed = seed_val
		talent_rng.seed = hash([seed_val, &"talents"])

func reroll_cost(stage: int, lucky_corn := 0, coupon := 0, extra_disc := 0.0) -> int:
	if free_refreshes > 0 or free_refresh: return 0
	var escalate := 2 * reroll_count + maxi(0, (reroll_count * (reroll_count - 1)) / 2)
	var base := 2 + stage + escalate
	var disc := minf(0.75, 0.25 * float(coupon) + extra_disc)
	if disc > 0.0:
		base = maxi(1, roundi(float(base) * maxf(0.25, 1.0 - disc)))
	if reroll_count == 0 and lucky_corn > 0:
		return maxi(1, base / 2)
	return base

func reroll_cost_for(sim) -> int:
	return reroll_cost(sim.stage, sim.gear[Item.LUCKY_CORN], 0, sim.reroll_discount_pct())

func enter_shop(sim) -> void:
	reroll_count = 0
	trending = sim.hype.heat >= sim.Hype.TIER_VIRAL
	free_refreshes = (1 if trending else 0) + int(sim.free_refresh_bonus())
	free_refresh = free_refreshes > 0
	for slot in offers:
		if not slot.is_empty() and bool(slot.locked) and not bool(slot.sold):
			slot.carried_lock = true
	roll_shop(sim, true)

func _is_weapon(id: int) -> bool:
	return id in Catalog.WEAPON_IDS

func _wallet_mult(sim) -> float:
	return 1.0 + 0.3 * sim.gear[Item.WALLET]

func offer_price(sim, id: int, tier: int = 1, carried_lock := false) -> int:
	var cost: int = sim.price(id)
	if _is_weapon(id):
		# Two I copies make II, two II copies make III. Charge only for missing units.
		var units: int = sim.weapon_units(id)
		var next := mini(4,units+(1 << (tier-1)))
		var base: int = Catalog.PRICES[id]
		var second: int = base + Catalog.UPGRADE[0]
		var ladder := [0,base,second,second+Catalog.UPGRADE[1]/2,second+Catalog.UPGRADE[1]]
		cost = maxi(1,ceili(float(ladder[next]-ladder[units])*sim.price_factor()))
	if carried_lock:
		var ldisc: float = float(sim.carried_lock_discount_pct())
		if ldisc > 0.0:
			cost = maxi(1, floori(float(cost) * maxf(0.40, 1.0 - ldisc)))
	return cost

func _has_burn(sim) -> bool:
	if sim.gear[Item.FIRE] > 0 or sim.has_relic(sim.Relics.Id.FLAME_SPOT):
		return true
	for id in [Item.FIRECRACKER, Item.HOT_WOK, Item.PEPPER_SPRAY, Item.FLAME_STEP, Item.VIRAL_ROCKET, Item.HOTPOT_LADLE, Item.FLAME_YO_YO, Item.SPICY_SKEWER, Item.SPARKLER_WAND]:
		if sim.gear[id] > 0: return true
	for id in [Item.LANTERN, Item.DRUM, Item.DISCO_ORB]:
		if sim.evolved.has(id): return true
	return false

func _has_ice(sim) -> bool:
	if sim.has_relic(sim.Relics.Id.FROST_STAGE) or sim.ranks[T.CRIT_STUN] > 0:
		return true
	for id in [Item.SNOWGLOBE, Item.RAIL, Item.ICE, Item.FROST_DISC, Item.FROST_BEAM, Item.COLA, Item.FLASH, Item.GLOW, Item.DRUM,
			Item.ICE_SKATE, Item.TAPE_WHIP, Item.DUNK_HOOP, Item.GAVEL_SLAM, Item.REPORT, Item.CHAIN_WHIP, Item.FROST_FAN, Item.BUBBLE_TEA_GUN]:
		if sim.gear[id] > 0: return true
	for id in [Item.PRISM_LIGHT, Item.MIC_FLAIL, Item.LAW_CANNON, Item.TRUTH_SCROLL, Item.SYNTH_DECK]:
		if sim.evolved.has(id): return true
	return false

func _shop_profile(sim) -> Dictionary:
	var owned_w := 0
	var upgradable_w := 0
	var tag_counts := {Tag.MELEE: 0, Tag.RANGED: 0, Tag.SUMMON: 0, Tag.AREA: 0, Tag.EXPLOSIVE: 0, Tag.FIRE: 0}
	var non_melee_area := 0
	for w in Catalog.WEAPON_IDS:
		if sim.gear[w] <= 0: continue
		owned_w += 1
		if sim.gear[w] < 3 and not sim.evolved.has(w):
			upgradable_w += 1
		for t in tag_counts.keys():
			if Catalog.has_tag(w, int(t)):
				tag_counts[t] = int(tag_counts[t]) + 1
		if Catalog.has_tag(w, Tag.AREA) and not Catalog.has_tag(w, Tag.MELEE):
			non_melee_area += 1
	var denom := maxf(1.0, float(owned_w))
	var tag_share := {}
	for t in tag_counts.keys():
		tag_share[t] = float(tag_counts[t]) / denom
	return {
		"owned_w": owned_w,
		"upgradable_w": upgradable_w,
		"full_slots": owned_w >= sim.weapon_slots,
		"tag_share": tag_share,
		"non_melee_area_share": float(non_melee_area) / denom,
		"syn_cnt": sim.synergy_counts(),
		"hero_decay": maxf(0.0, 1.0 - float(maxi(0, owned_w - 1)) / 3.0),
		"hero_aff": sim.Heroes.HERO_SHOP_AFFINITY.get(sim.hero_id, {}),
		"has_burn": _has_burn(sim),
		"has_ice": _has_ice(sim),
	}

func _evo_material_tier_for_owned(sim, id: int) -> int:
	var best_tier := 0
	for w in Catalog.RECIPES:
		if sim.gear[w] > 0 and not sim.evolved.has(w) and int(Catalog.RECIPES[w][0]) == id:
			best_tier = maxi(best_tier, int(sim.gear[w]))
	return best_tier

func _is_evo_material_for_owned(sim, id: int) -> bool:
	return _evo_material_tier_for_owned(sim, id) > 0

func _weapon_pool(sim, excluded: Array[int], profile: Dictionary = {}) -> Array[Dictionary]:
	if profile.is_empty(): profile = _shop_profile(sim)
	var pool: Array[Dictionary] = []
	var full_slots: bool = bool(profile.full_slots)
	var tag_share: Dictionary = profile.tag_share
	var syn_cnt: PackedInt32Array = profile.syn_cnt
	var hero_decay: float = float(profile.hero_decay)
	var hero_aff: Dictionary = profile.hero_aff
	var boost_tag := int(hero_aff.get("boost", 0))
	var boost_w := float(hero_aff.get("boost_w", 0.0))
	var pen_tag := int(hero_aff.get("pen", 0))
	var pen_w := float(hero_aff.get("pen_w", 0.0))
	for w in Catalog.WEAPON_IDS:
		if w in excluded or w in sim.locked_items:
			continue
		if sim.gear[w] >= 3 or sim.evolved.has(w):
			continue
		if sim.gear[w] > 0:
			pool.append({"id": w, "weight": 65.0 if full_slots else 55.0})
			continue
		var weight := 10.0
		var main_p := 0.0
		for t in [Tag.MELEE, Tag.RANGED, Tag.SUMMON]:
			if Catalog.has_tag(w, t):
				main_p = maxf(main_p, float(tag_share[t]))
		if main_p > 0.0:
			weight *= 1.0 + 0.45 * main_p
		var opp := 0.0
		if Catalog.has_tag(w, Tag.MELEE) and not Catalog.has_tag(w, Tag.RANGED):
			opp = float(tag_share[Tag.RANGED])
		elif Catalog.has_tag(w, Tag.RANGED) and not Catalog.has_tag(w, Tag.MELEE):
			opp = float(tag_share[Tag.MELEE])
		if opp > 0.0:
			weight *= 1.0 - 0.35 * opp
		var hit_boost := boost_tag != 0 and Catalog.has_tag(w, boost_tag)
		if hit_boost and hero_decay > 0.0:
			weight *= 1.0 + boost_w * hero_decay
		elif pen_tag != 0 and Catalog.has_tag(w, pen_tag) and hero_decay > 0.0:
			weight *= 1.0 - pen_w * hero_decay
		var sec := 0.0
		if Catalog.has_tag(w, Tag.EXPLOSIVE): sec = maxf(sec, float(tag_share[Tag.EXPLOSIVE]))
		if Catalog.has_tag(w, Tag.FIRE): sec = maxf(sec, float(tag_share[Tag.FIRE]))
		if sec > 0.0:
			weight *= 1.0 + 0.25 * sec
		if Catalog.has_tag(w, Tag.AREA) and not Catalog.has_tag(w, Tag.MELEE):
			var nma := float(profile.non_melee_area_share)
			if nma > 0.0:
				weight *= 1.0 + 0.15 * nma
		var s: int = Catalog.synergy_of(w)
		if s > 0 and s < syn_cnt.size() and syn_cnt[s] > 0:
			weight *= 1.0 + minf(0.30, 0.15 * float(syn_cnt[s]))
		weight = maxf(5.0, weight)
		if full_slots:
			weight *= 0.35
		pool.append({"id": w, "weight": weight})
	return pool

func _accessory_pool(sim, excluded: Array[int], profile: Dictionary = {}) -> Array[Dictionary]:
	if profile.is_empty(): profile = _shop_profile(sim)
	var pool: Array[Dictionary] = []
	var tag_share: Dictionary = profile.tag_share
	var syn_cnt: PackedInt32Array = profile.syn_cnt
	var has_burn: bool = bool(profile.has_burn)
	var has_ice: bool = bool(profile.has_ice)
	for a in Catalog.ACCESSORY_IDS:
		if a in excluded:
			continue
		if a in Catalog.UNIQUE_ACCESSORIES and sim.gear[a] > 0:
			continue
		if (a == Item.SPRING and sim.has_spring()) or (a == Item.POSE_CAPE and sim.has_pose_cape()):
			continue
		if a == Item.REVIVE and sim.revived:
			continue
		if not sim.can_afford_hp(a):
			continue
		if sim.gear[a] == 0:
			var evo_tier := _evo_material_tier_for_owned(sim, a)
			if evo_tier > 0:
				var evo_w := 60.0 if evo_tier >= 3 else (44.0 if evo_tier == 2 else 32.0)
				pool.append({"id": a, "weight": evo_w})
				continue
		var weight := 10.0
		var is_spec: bool = Catalog.ACCESSORY_AFFINITY.has(a) or (a in Catalog.ACCESSORY_BURN_IDS) or (a in Catalog.ACCESSORY_ICE_IDS)
		var match_score := 0.0
		if is_spec:
			if Catalog.ACCESSORY_AFFINITY.has(a):
				var mask := int(Catalog.ACCESSORY_AFFINITY[a])
				for t in [Tag.MELEE, Tag.RANGED, Tag.SUMMON, Tag.AREA, Tag.EXPLOSIVE, Tag.FIRE]:
					if (mask & t) != 0:
						match_score = maxf(match_score, float(tag_share[t]))
			if (a in Catalog.ACCESSORY_BURN_IDS) and has_burn:
				match_score = maxf(match_score, 1.0)
			if (a in Catalog.ACCESSORY_ICE_IDS) and has_ice:
				match_score = maxf(match_score, 1.0)
		var allow_syn := true
		if is_spec:
			if match_score > 0.0:
				weight *= 1.0 + 0.70 * match_score
			else:
				weight *= 0.55
				allow_syn = false
		if match_score <= 0.0 and Catalog.ACCESSORY_ANTI_TAG.has(a):
			var anti := int(Catalog.ACCESSORY_ANTI_TAG[a])
			var anti_share := 0.0
			if a == Item.LASER_SIGHT:
				if float(tag_share[Tag.RANGED]) <= 0.0 and float(tag_share[Tag.AREA]) > 0.0:
					anti_share = float(tag_share[Tag.AREA])
			else:
				anti_share = float(tag_share.get(anti, 0.0))
			if anti_share > 0.0:
				weight *= 1.0 - 0.55 * anti_share
		if allow_syn:
			var s: int = Catalog.synergy_of(a)
			if s > 0 and s < syn_cnt.size() and syn_cnt[s] > 0:
				weight *= 1.0 + minf(0.30, 0.15 * float(syn_cnt[s]))
		pool.append({"id": a, "weight": maxf(2.5, weight)})
	return pool

func _pick_weighted(pool: Array[Dictionary]) -> int:
	if pool.is_empty():
		return -1
	var total := 0.0
	for entry in pool:
		total += float(entry.weight)
	if total <= 0.0:
		return int(pool[0].id)
	var r := rng.randf() * total
	for entry in pool:
		r -= float(entry.weight)
		if r <= 0.0:
			return int(entry.id)
	return int(pool[pool.size() - 1].id)

func _roll_tier(sim, id: int) -> int:
	if not _is_weapon(id): return 1
	var wave: int = sim.stage + 1
	var boost: float = sim.tier2_scout_bonus() + (0.15 if trending else 0.0)
	var chance := 0.0 if wave<=5 else minf(1.0,0.25+0.075*(wave-6))
	if wave>=11 and not sim.gear[id]:
		if rng.randf() < minf(0.75,0.10+0.045*(wave-11)+boost*0.5): return 3
	if wave>=16 or (chance+boost>0.0 and rng.randf()<chance+boost): return 2
	return 1

func _roll_talents(sim) -> void:
	var tags := 0
	for w in Catalog.WEAPON_IDS:
		if sim.gear[w]: tags |= int(Catalog.ITEM_TAGS.get(w,0))
	# Burning and direct fire damage are separate effects.
	var burn: bool = _has_burn(sim)
	var ice: bool = _has_ice(sim)
	var pools := [[],[],[]]
	var previous := talents.duplicate()
	talents.clear()
	purchased.clear()
	for id in Catalog.TRAITS.size():
		var info: Array = Catalog.TRAITS[id]
		if sim.ranks[id] >= info[2]: continue
		match id:
			T.RELIC_AFFINITY:
				if sim.relics.is_empty(): continue
			T.FIRE_UP,T.PYRO_MANIAC:
				if not (tags & (Tag.FIRE|Tag.EXPLOSIVE)): continue
			T.BURN_SPREAD:
				if not burn: continue
			T.STUN_EXEC,T.FROST_LORD:
				if not ice: continue
			T.ICE_FIRE_SYN:
				if not (ice and burn): continue
			T.SUMMON_UP,T.SUMMON_LEGION,T.SUMMON_CAP,T.TURRET_LIFE:
				if not (tags & Tag.SUMMON): continue
			T.MELEE_UP,T.BRAWLER_SPEC:
				if not (tags & Tag.MELEE): continue
			T.RANGED_UP,T.SNIPER_SPEC,T.PIERCE_UP,T.PIERCE_MASTER:
				if not (tags & Tag.RANGED): continue
			T.AREA_UP,T.ECHO_MASTER:
				if not (tags & (Tag.AREA|Tag.EXPLOSIVE)): continue
			T.BOUNCE:
				if not sim.gear[Item.BASKETBALL]: continue
			T.EXTRA_SHOT:
				if not (sim.gear[Item.BASKETBALL] or sim.gear[Item.SHUTTLECOCK]): continue
		pools[info[3]].append(id)
	var weights := [65,28+20*sim.gear[Item.CLOVER],7]
	var pool_size: int = pools[0].size()+pools[1].size()+pools[2].size()
	if pool_size>=6:
		for group in pools:
			for old in previous: group.erase(old)
	for i in 3:
		var total := 0
		for k in 3:
			if not pools[k].is_empty(): total += weights[k]
		if total==0: break
		var draw := talent_rng.randi_range(1,total)
		for k in 3:
			if pools[k].is_empty(): continue
			draw -= weights[k]
			if draw<=0:
				talents.append(pools[k].pop_at(talent_rng.randi_range(0,pools[k].size()-1)))
				break

func talent_price(sim, id:int) -> int:
	return maxi(1,ceili(TALENT_PRICES[Catalog.TRAITS[id][3]]*sim.price_factor()))

func buy_talent(sim, index:int) -> bool:
	if not sim.shopping or index<0 or index>=talents.size(): return false
	var id := talents[index]
	if id in purchased: return false
	var cost := talent_price(sim,id)
	var rebate: int = sim.shop_cashback(cost)
	if sim.money < cost or not sim.learn_talent(id): return false
	sim.money -= cost-rebate
	purchased.append(id)
	refresh_offers(sim)
	return true

func _make_offer(sim, id: int, tier: int) -> Dictionary:
	return {
		"id": id,
		"tier": tier,
		"price": offer_price(sim, id, tier, false),
		"locked": false,
		"carried_lock": false,
		"sold": false,
		"badge": ""
	}

func roll_shop(sim, keep_locked := false) -> void:
	var used_ids: Array[int] = []
	var weapon_count := 0
	var profile := _shop_profile(sim)
	var full_slots: bool = bool(profile.full_slots)
	var need_weapons := 3 if sim.stage <= 1 else 2
	if full_slots and int(profile.upgradable_w) < 2:
		need_weapons = 1
	var extra_weapon_chance := 0.15 if full_slots else 0.25
	var new_offers: Array[Dictionary] = []
	new_offers.resize(SLOT_COUNT)

	for i in SLOT_COUNT:
		if keep_locked and i < offers.size() and bool(offers[i].locked) and not bool(offers[i].sold):
			var slot: Dictionary = offers[i].duplicate()
			new_offers[i] = slot
			var sid: int = int(slot.id)
			used_ids.append(sid)
			if _is_weapon(sid):
				weapon_count += 1
		else:
			new_offers[i] = {}

	for i in SLOT_COUNT:
		if not new_offers[i].is_empty():
			continue
		var picked := -1
		var want_weapon := weapon_count < need_weapons
		if want_weapon:
			picked = _pick_weighted(_weapon_pool(sim, used_ids, profile))
			if picked < 0:
				picked = _pick_weighted(_accessory_pool(sim, used_ids, profile))
		else:
			var want_extra_w := rng.randf() < extra_weapon_chance
			if want_extra_w:
				picked = _pick_weighted(_weapon_pool(sim, used_ids, profile))
				if picked < 0:
					picked = _pick_weighted(_accessory_pool(sim, used_ids, profile))
			else:
				picked = _pick_weighted(_accessory_pool(sim, used_ids, profile))
				if picked < 0:
					picked = _pick_weighted(_weapon_pool(sim, used_ids, profile))
		if picked < 0:
			var fallback: Array[Dictionary] = []
			fallback.append_array(_weapon_pool(sim, [], profile))
			fallback.append_array(_accessory_pool(sim, [], profile))
			picked = _pick_weighted(fallback)
		if picked < 0:
			picked = Item.BASKETBALL
		var tier := _roll_tier(sim, picked)
		new_offers[i] = _make_offer(sim, picked, tier)
		used_ids.append(picked)
		if _is_weapon(picked):
			weapon_count += 1

	# Never change carried locks. Promote newly rolled weapons as the run progresses.
	var needs_rare: bool = sim.stage>=10
	var needs_epic: bool = sim.stage>=19
	for slot in new_offers:
		if slot.locked or not _is_weapon(slot.id): continue
		if needs_rare: slot.tier = maxi(2,slot.tier)
		needs_rare = false
		if needs_epic and not sim.gear[slot.id]:
			slot.tier = 3
			needs_epic = false
	offers = new_offers
	_roll_talents(sim)
	refresh_offers(sim)

func refresh_offers(sim) -> void:
	for i in offers.size():
		var slot: Dictionary = offers[i]
		if slot.is_empty():
			continue
		var id: int = int(slot.id)
		var tier: int = int(slot.tier)
		var carried := bool(slot.get("carried_lock", false))
		slot.price = offer_price(sim, id, tier, carried)
		if _is_weapon(id):
			if sim.gear[id] > 0 and sim.gear[id] < 3 and not sim.evolved.has(id):
				slot.badge = "可合成 ↑" if sim.gear[id]==tier or sim.spare.has(id) else "保留副本"
			elif sim.gear[id] == 0 and tier >= 2:
				slot.badge = "Ⅲ级成品" if tier==3 else "Ⅱ级成品"
			else:
				slot.badge = ""
		elif _is_evo_material_for_owned(sim, id):
			slot.badge = "进化料 ★"
		elif carried and float(sim.carried_lock_discount_pct()) > 0.0:
			slot.badge = "留货折"
		else:
			slot.badge = ""

func toggle_lock(idx: int) -> bool:
	if idx < 0 or idx >= offers.size():
		return false
	var slot: Dictionary = offers[idx]
	if slot.is_empty() or bool(slot.sold):
		return false
	slot.locked = not bool(slot.locked)
	return true

func reroll(sim) -> bool:
	if not sim.shopping:
		return false
	var cost := reroll_cost_for(sim)
	if sim.money < cost:
		return false
	sim.money -= cost
	sim.total_rerolls += 1
	if free_refreshes > 0 or free_refresh:
		free_refreshes = maxi(0, free_refreshes - 1)
		free_refresh = free_refreshes > 0
	else:
		reroll_count += 1
	roll_shop(sim, true)
	return true

func offer_unavailable(sim, idx: int) -> String:
	if idx < 0 or idx >= offers.size():
		return "已售出"
	var slot: Dictionary = offers[idx]
	if slot.is_empty() or bool(slot.sold):
		return "已售出"
	var id: int = int(slot.id)
	var tier: int = int(slot.tier)
	var carried := bool(slot.get("carried_lock", false))
	if _is_weapon(id):
		if sim.gear[id] >= 3 or sim.evolved.has(id):
			return "已满级"
		if sim.gear[id] == 0 and sim.owned_slots(Catalog.WEAPON_IDS) >= sim.weapon_slots:
			return "武器已满"
	else:
		if id in Catalog.UNIQUE_ACCESSORIES and sim.gear[id] > 0:
			return "已装备"
		if (id == Item.SPRING and sim.has_spring()) or (id == Item.POSE_CAPE and sim.has_pose_cape()):
			return "已并入"
		if id == Item.REVIVE and sim.revived:
			return "已复活"
		if not sim.can_afford_hp(id):
			return "生命过低"
		if sim.accessory_slots >= 0 and sim.gear[id] == 0 and sim.owned_slots(Catalog.ACCESSORY_IDS) >= sim.accessory_slots:
			return "饰品已满"
	if sim.money < offer_price(sim, id, tier, carried):
		return "玉米不足"
	return ""

func buy_offer(sim, idx: int) -> bool:
	if not sim.shopping or offer_unavailable(sim, idx) != "":
		return false
	var slot: Dictionary = offers[idx]
	var id: int = int(slot.id)
	var tier: int = int(slot.tier)
	var carried := bool(slot.get("carried_lock", false))
	var cost := offer_price(sim, id, tier, carried)
	var rebate: int = sim.shop_cashback(cost)
	sim.spent[id] = sim.spent.get(id, 0) + (cost - rebate)
	sim.apply_offer(id, tier, cost)
	slot.sold = true
	slot.locked = false
	slot.carried_lock = false
	refresh_offers(sim)
	return true
