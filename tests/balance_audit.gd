extends SceneTree

const Game := preload("res://scripts/match.gd")
const Catalog := Game.Catalog
const Item := Catalog.Item
const Talent := Catalog.Talent
const Foes := preload("res://scripts/enemy_catalog.gd")
const StageCfg := preload("res://scripts/stage_config.gd")

func _initialize() -> void:
	print("=== 1. SYNERGY BALANCE ===")
	for s in range(1, Catalog.SYNERGY_NAMES.size()):
		var wc := 0
		var ac := 0
		for w in Catalog.WEAPON_IDS:
			if Catalog.synergy_of(w) == s: wc += 1
		for a in Catalog.ACCESSORY_IDS:
			if Catalog.synergy_of(a) == s: ac += 1
		print("  Syn %s: %d weapons, %d accessories (total %d)" % [Catalog.SYNERGY_NAMES[s], wc, ac, wc + ac])

	print("=== 2. EVOLUTION RECIPE COLLISIONS & PAIRING ===")
	var mat_used := {}
	for w in Catalog.RECIPES:
		var mat: int = Catalog.RECIPES[w][0]
		if mat_used.has(mat):
			print("  [WARN] Material collision: %s used by both %s and %s" % [Catalog.NAMES[mat], Catalog.NAMES[mat_used[mat]], Catalog.NAMES[w]])
		mat_used[mat] = w
		if mat not in Catalog.ACCESSORY_IDS:
			print("  [ERR] Material %d not in ACCESSORY_IDS" % mat)
	print("  Total recipes: %d (unique materials: %d)" % [Catalog.RECIPES.size(), mat_used.size()])

	print("=== 3. WEAPON DPS & SCALING AUDIT (40 weapons) ===")
	var dps1_list: Array[float] = []
	var rows: Array[Dictionary] = []
	for w in Catalog.WEAPON_IDS:
		var d1 := float(Catalog.DAMAGE[w][0])
		var d3 := float(Catalog.DAMAGE[w][2])
		var g1 := float(Catalog.GAP[w][0])
		var g3 := float(Catalog.GAP[w][2])
		var dps1 := d1 / g1
		var dps3 := d3 / g3
		dps1_list.append(dps1)
		rows.append({"id": w, "name": Catalog.NAMES[w], "dps1": dps1, "dps3": dps3, "ratio": dps3 / dps1, "r1": Catalog.REACH[w][0], "price": Catalog.PRICES[w]})
	dps1_list.sort()
	var med := dps1_list[dps1_list.size() / 2]
	print("  Median T1 single-hit DPS: %.2f" % med)
	for r in rows:
		if r.dps1 > med * 1.9 or r.dps1 < med * 0.45 or r.ratio < 1.8 or r.ratio > 3.2:
			print("  [CHECK] #%d %s: T1=%.1f T3=%.1f (x%.2f) reach=%d price=%d" % [r.id, r.name, r.dps1, r.dps3, r.ratio, r.r1, r.price])

	print("=== 4. SHOP DILUTION SIMULATION (200 runs x 15 shops) ===")
	var got_t3 := 0
	var got_mat := 0
	var runs := 200
	for r_i in runs:
		var sim := Game.new(1000 + r_i)
		sim.graphics = false
		sim.money = 9999
		var starter: int = Item.BASKETBALL
		var mat_id: int = Catalog.RECIPES[starter][0]
		var found_mat := false
		for st in 15:
			sim.stage = st
			sim.shopping = true
			sim.shop.enter_shop(sim)
			for reroll in 2:
				for idx in sim.shop.offers.size():
					var slot: Dictionary = sim.shop.offers[idx]
					if slot.sold: continue
					if int(slot.id) == starter and sim.gear[starter] < 3:
						sim.shop.buy_offer(sim, idx)
					elif int(slot.id) == mat_id and not found_mat:
						sim.shop.buy_offer(sim, idx)
						found_mat = true
				if reroll == 0:
					sim.shop.reroll(sim)
		if sim.gear[starter] >= 3: got_t3 += 1
		if found_mat: got_mat += 1
	print("  Starter reaches Tier 3 by Stage 15: %d/%d (%.1f%%)" % [got_t3, runs, 100.0 * got_t3 / runs])
	print("  Evolution material found by Stage 15: %d/%d (%.1f%%)" % [got_mat, runs, 100.0 * got_mat / runs])

	print("=== 5. EXTREME STACKING & CAP SAFETY ===")
	var ex := Game.new(2026)
	ex.graphics = false
	for a in [Item.KEVLAR_VEST, Item.METRONOME, Item.POPCORN_BUCKET, Item.SPEED_SKATES, Item.ICE_FIRE_CUP, Item.EXEC_LENS, Item.FIREWORK_TUBE, Item.SEAL_STAMP, Item.HEDGE_FUND, Item.RAGE_GLOVE, Item.BLOOD_MIC, Item.ECHO_STONE]:
		ex.gear[a] = 4
	ex.money = 500
	ex.rage_stacks = 15
	ex.hp = 1
	print("  4x stack stats: max_hp=%d speed=%.1f haste=%.2f crit=%.2f power=%.2f echo=%.2f shields_cap=%d" % [
		ex.max_hp(), ex.speed(), ex.haste(), ex.crit_rate(), ex.power(), ex.echo_chance(), ex.max_shield_charges()
	])
	print("  4x POPCORN_BUCKET exp_area=%.2f, 4x ICE_FIRE=%.2f, 4x EXEC=%.2f, 4x FIREWORK bolts=%d" % [
		ex.explosive_area_scale(), ex.ice_fire_scale(), ex.execute_scale(), 6 * ex.gear[Item.FIREWORK_TUBE]
	])

	print("=== 6. ENEMY EFFECTIVE HP vs BOSS SCALING ===")
	for st in [0, 4, 9, 14, 19, 24]:
		var red_hp := StageCfg.enemy_hp(st, Foes.Kind.RED)
		var tank_ehp := roundi(StageCfg.enemy_hp(st, Foes.Kind.TANK) / 0.70)
		var jugg_ehp := roundi(StageCfg.enemy_hp(st, Foes.Kind.JUGGERNAUT) / 0.65)
		var boss_hp := StageCfg.enemy_hp(st, Foes.Kind.GUARD)
		print("  Stage %2d: RED=%d  TANK_eHP=%d  JUGG_eHP=%d  BOSS=%d" % [st + 1, red_hp, tank_ehp, jugg_ehp, boss_hp])

	print("AUDIT_COMPLETE")
	quit(0)
