extends SceneTree

const MatchSim := preload("res://scripts/match.gd")
const Catalog := MatchSim.Catalog
const Item := Catalog.Item

func _initialize() -> void:
	# 1. Stage 1 & 2 guarantee >= 3 weapons; Stage 3+ guarantees >= 2 weapons; 8 distinct slots
	for s in [0, 1, 2, 5, 10]:
		var g := MatchSim.new(100 + s)
		g.graphics = false
		g.stage = s
		g.shopping = true
		g.shop.enter_shop(g)
		assert(g.shop.offers.size() == 8, "Expected 8 shop offers")
		var weapons := 0
		var seen: Array[int] = []
		for slot in g.shop.offers:
			var id: int = int(slot.id)
			assert(id not in seen, "Duplicate item in shop offers: %d" % id)
			seen.append(id)
			if id in Catalog.WEAPON_IDS:
				weapons += 1
		var min_w := 3 if s <= 1 else 2
		assert(weapons >= min_w, "Stage %d expected >= %d weapons, got %d" % [s, min_w, weapons])

	# 2. Free lock survives reroll AND survives next_stage -> _finish; escalating reroll cost
	var lk := MatchSim.new(202)
	lk.graphics = false
	lk.shopping = true
	lk.money = 100
	lk.shop.enter_shop(lk)
	var locked_id: int = int(lk.shop.offers[0].id)
	assert(lk.shop.toggle_lock(0) and bool(lk.shop.offers[0].locked), "Lock toggle on")
	assert(lk.shop.reroll_cost(0) == 2, "Stage 0 base reroll cost should be 2")
	assert(lk.shop.reroll(lk), "First reroll should succeed")
	assert(lk.money == 98 and lk.shop.reroll_cost(0) == 4, "Escalating reroll cost 2 -> 4")
	assert(lk.shop.reroll(lk), "Second reroll should succeed")
	assert(lk.money == 94 and lk.shop.reroll_cost(0) == 7, "Escalating reroll cost 4 -> 7")
	assert(lk.shop.reroll(lk), "Third reroll should succeed")
	assert(lk.money == 87 and lk.shop.reroll_cost(0) == 11, "Escalating reroll cost 7 -> 11")
	assert(int(lk.shop.offers[0].id) == locked_id and bool(lk.shop.offers[0].locked), "Locked offer persists across reroll")
	lk.next_stage()
	lk.spawn_index = lk.spawn_queue.size()
	lk.elapsed = lk.StageCfg.stage_duration(lk.stage)
	lk._finish()
	assert(lk.shopping and int(lk.shop.offers[0].id) == locked_id and bool(lk.shop.offers[0].locked), "Locked offer persists across stage")
	assert(bool(lk.shop.offers[0].get("carried_lock", false)), "Carried locked offer should be marked carried_lock")
	assert(lk.shop.reroll_cost(lk.stage) == 2 + lk.stage, "Reroll count resets on new shop")

	# 3. 3-tier smart weights statistical verification (600 rolls)
	var wt := MatchSim.new(303)
	wt.graphics = false
	wt.stage = 3
	wt.shopping = true
	# Own only Basketball (SPORT, RANGED, evo mat = NECKLACE 6)
	var counts: Dictionary = {}
	for n in 600:
		wt.shop.roll_shop(wt, false)
		for slot in wt.shop.offers:
			var id: int = int(slot.id)
			counts[id] = int(counts.get(id, 0)) + 1
	var owned_w := int(counts.get(Item.BASKETBALL, 0))
	var other_w_avg := 0.0
	for w in Catalog.WEAPON_IDS:
		if w != Item.BASKETBALL:
			other_w_avg += float(counts.get(w, 0))
	other_w_avg /= float(Catalog.WEAPON_IDS.size() - 1)
	assert(float(owned_w) > other_w_avg * 1.4, "Owned weapon weight boost failed: owned=%d vs avg=%.1f" % [owned_w, other_w_avg])

	var evo_mat := int(counts.get(Item.NECKLACE, 0))
	var match_acc := int(counts.get(Item.TELESCOPE, 0)) + int(counts.get(Item.BATTERY, 0)) + int(counts.get(Item.SNEAKERS, 0))
	var unmatch_acc := int(counts.get(Item.BAND, 0)) + int(counts.get(Item.AMP, 0)) + int(counts.get(Item.CHILI, 0))
	assert(float(evo_mat) > float(unmatch_acc) / 3.0 * 1.5, "Evo material 3x weight failed: mat=%d vs unmatch_avg=%.1f" % [evo_mat, float(unmatch_acc) / 3.0])
	assert(match_acc > unmatch_acc, "Matching synergy/tag 1.8x weight failed: match=%d vs unmatch=%d" % [match_acc, unmatch_acc])

	# 4. Full 4 weapon slots in-place 2-to-1 merge
	var mg := MatchSim.new(404)
	mg.graphics = false
	mg.shopping = true
	mg.money = 500
	mg.gear[Item.BASKETBALL] = 1
	mg.gear[Item.PADDLE] = 1
	mg.gear[Item.SHUTTLECOCK] = 1
	mg.gear[Item.HOOP] = 1
	mg.shop.offers = [
		{"id": Item.BASKETBALL, "tier": 1, "price": 16, "locked": false, "sold": false, "badge": ""},
		{"id": Item.BOWL, "tier": 1, "price": 21, "locked": false, "sold": false, "badge": ""},
		{"id": Item.TELESCOPE, "tier": 1, "price": 16, "locked": false, "sold": false, "badge": ""},
		{"id": Item.SELFIE_POLE, "tier": 1, "price": 18, "locked": false, "sold": false, "badge": ""},
	]
	mg.shop.refresh_offers(mg)
	assert(mg.shop.offers[0].badge == "可合成 ↑", "Owned weapon should show merge badge")
	assert(mg.shop.offer_unavailable(mg, 0) == "", "Full slots must still allow in-place merge")
	assert(mg.shop.offer_unavailable(mg, 1) == "武器已满", "Unowned weapon blocked when full")
	assert(mg.shop.buy_offer(mg, 0) and mg.gear[Item.BASKETBALL] == 2 and bool(mg.shop.offers[0].sold), "In-place 2-to-1 merge failed")

	# 5. Stage 6+ Tier II offers grant tier 2 directly
	var t2 := MatchSim.new(505)
	t2.graphics = false
	t2.stage = 8
	t2.shopping = true
	t2.money = 500
	var saw_tier2 := false
	for n in 80:
		t2.shop.roll_shop(t2, false)
		for i in t2.shop.offers.size():
			var slot: Dictionary = t2.shop.offers[i]
			if int(slot.id) in Catalog.WEAPON_IDS and int(slot.tier) == 2 and t2.gear[int(slot.id)] == 0:
				saw_tier2 = true
				assert(slot.badge == "Ⅱ级成品", "Unowned tier 2 badge missing")
				assert(t2.shop.buy_offer(t2, i) and t2.gear[int(slot.id)] == 2, "Buying tier 2 unowned should grant tier 2")
				break
		if saw_tier2:
			break
	assert(saw_tier2, "Stage 9 should roll Tier II weapon offers")

	# 6. preview_buy_diff accuracy
	var pv := MatchSim.new(606)
	var d_tel := pv.preview_buy_diff(Item.TELESCOPE)
	assert(d_tel.get("ranged_range", 0) == 40, "TELESCOPE preview mismatch")
	var d_pole := pv.preview_buy_diff(Item.SELFIE_POLE)
	assert(d_pole.get("range", 0) == 25 and d_pole.get("haste", 0) == 8, "SELFIE_POLE preview mismatch")
	var d_con := pv.preview_buy_diff(Item.CONTRACT)
	assert(d_con.get("power", 0) == 60 and d_con.get("max_hp", 0) == -35, "CONTRACT preview mismatch")
	var d_wal := pv.preview_buy_diff(Item.WALLET)
	assert(d_wal.get("income", 0) == 80 and d_wal.get("price_up", 0) == 30, "WALLET preview mismatch")

	# Compare rendered purchase projections with real transactions.
	for id in Catalog.WEAPON_IDS + Catalog.ACCESSORY_IDS:
		for tier in ([1,2,3] if id in Catalog.WEAPON_IDS else [1]):
			var run := MatchSim.new(720+id)
			run.shopping = true
			run.money = 44 if id == Item.NECKLACE else 199
			if id != Item.NECKLACE and id != Item.BASKETBALL:
				run.gear[Item.NECKLACE] = 2
				run.gear[Item.WALLET] = 1
			run.shop.offers.append(run.shop._make_offer(run,id,tier))
			var wallet := run.money
			var gear := run.gear.duplicate()
			var forecast := run.projected_purchase(id,tier)
			assert(run.money == wallet and run.gear == gear and run.spent.is_empty())
			if id == Item.NECKLACE: assert(run.preview_buy_diff(id).power == 8)
			if id == Item.BASKETBALL and tier == 2:
				assert(forecast.gear[id] == 2 and forecast.spare.has(id) and forecast.hit_damage(id,false) == 16)
			assert(run.shop.buy_offer(run,0))
			assert(run.panel_stats() == forecast.panel_stats() and run.money == forecast.money and run.gear == forecast.gear)
			if id in Catalog.WEAPON_IDS:
				assert(run.hit_damage(id,false) == forecast.hit_damage(id,false))
				assert(run.interval(id) == forecast.interval(id) and run.reach(id) == forecast.reach(id))

	_test_purchase_with_hype()
	_test_shop_economy_accessories()
	print("PASS: shop (8-slot roll, lock, escalating reroll, 6 shop accessories, 3-tier weights, full-slot merge, tier2, preview_diff, Hype/Pose)")
	quit(0)

func _test_purchase_with_hype() -> void:
	# tier, spotlight, Pose, haste rank, crit rank, item, power, haste, crit, income
	var cases := [
		[1, true, false, 0, 0, Item.CONTRACT, 172, 115, 5, 25],
		[2, false, false, 9, 5, Item.SELFIE_POLE, 100, 250, 90, 55],
		[2, true, true, 0, 0, Item.SUNGLASSES, 100, 130, 100, 55],
		[2, false, false, 0, 0, Item.WALLET, 100, 115, 20, 179],
	]
	for row in cases:
		var run := MatchSim.new(811)
		run.shopping = true
		run.money = 500
		run.hype.tier = row[0]
		run.hype.in_spotlight = row[1]
		run.hype.pose_crit_left = 1.0 if row[2] else 0.0
		run.ranks[Catalog.Talent.HASTE] = row[3]
		run.ranks[Catalog.Talent.CRIT] = row[4]
		var id: int = row[5]
		run.shop.offers.append(run.shop._make_offer(run,id,1))
		var before := run.panel_stats()
		var rng_state := run.rng.state
		var offers := run.shop.offers.duplicate(true)
		var forecast := run.projected_purchase(id)
		var projected := forecast.panel_stats()
		assert(run.panel_stats() == before and run.rng.state == rng_state and run.shop.offers == offers)
		assert(projected.power == row[6] and projected.haste == row[7] and projected.crit_rate == row[8] and projected.income == row[9], str(row))
		assert(run.shop.buy_offer(run,0) and run.panel_stats() == projected)
		assert(run.hit_damage(Item.BASKETBALL,false) == forecast.hit_damage(Item.BASKETBALL,false))
		assert(run.interval(Item.BASKETBALL) == forecast.interval(Item.BASKETBALL))
		assert(run.income(100) == roundi((100 + projected.income)*2.0/3))
		run.hype.tier = 0
		run.hype.in_spotlight = false
		run.hype.pose_crit_left = 0.0
		assert(forecast.panel_stats() == projected)

func _test_shop_economy_accessories() -> void:
	# 1. VIP_PASS grants free refreshes per shop visit without escalating paid reroll count
	var vip := MatchSim.new(901)
	vip.graphics = false
	vip.shopping = true
	vip.money = 50
	vip.gear[Item.VIP_PASS] = 2
	vip.shop.enter_shop(vip)
	assert(vip.shop.free_refreshes == 2 and vip.shop.reroll_cost(0) == 0, "VIP_PASS should grant 2 free refreshes")
	assert(vip.shop.reroll(vip) and vip.money == 50 and vip.shop.free_refreshes == 1 and vip.shop.reroll_count == 0)
	assert(vip.shop.reroll(vip) and vip.money == 50 and vip.shop.free_refreshes == 0 and vip.shop.reroll_count == 0)
	assert(vip.shop.reroll_cost(0) == 2, "First paid reroll after VIP_PASS should still be base 2")
	assert(vip.shop.reroll(vip) and vip.money == 48 and vip.shop.reroll_count == 1)

	# 2. COUPON_BOOK discounts reroll cost (-25% per stack, capped at -75%)
	var cp := MatchSim.new(902)
	cp.graphics = false
	cp.stage = 6
	cp.shopping = true
	cp.shop.enter_shop(cp)
	# stage 6 base = 8
	assert(cp.shop.reroll_cost(6, 0, 0) == 8, "Stage 6 base reroll should be 8")
	assert(cp.shop.reroll_cost(6, 0, 1) == 6, "1x COUPON_BOOK should reduce 8 -> 6")
	assert(cp.shop.reroll_cost(6, 0, 2) == 4, "2x COUPON_BOOK should reduce 8 -> 4")
	assert(cp.shop.reroll_cost(6, 0, 4) == 2, "COUPON_BOOK cap -75% should reduce 8 -> 2")

	# 3. BARGAIN_MIC discounts item purchase prices (-12% per stack, capped at -45%)
	var bm := MatchSim.new(903)
	bm.graphics = false
	var base_price := bm.price(Item.TELESCOPE)
	bm.gear[Item.BARGAIN_MIC] = 2
	assert(is_equal_approx(bm.price_factor(), 0.76), "2x BARGAIN_MIC price_factor should be 0.76")
	assert(bm.price(Item.TELESCOPE) < base_price, "BARGAIN_MIC should reduce item price")
	bm.gear[Item.BARGAIN_MIC] = 5
	assert(is_equal_approx(bm.price_factor(), 0.55), "BARGAIN_MIC discount should cap at -45% (0.55)")

	# 4. CASHBACK_BAG rebates corn on purchases only (15% per stack, cap 50%), floor=0, net spent
	var cb := MatchSim.new(904)
	cb.graphics = false
	cb.shopping = true
	cb.money = 200
	cb.gear[Item.CASHBACK_BAG] = 2 # 30% cashback
	assert(cb.shop_cashback(1) == 0 and cb.shop_cashback(3) == 0, "Small purchase cashback must floor to 0")
	cb.shop.offers = [cb.shop._make_offer(cb, Item.TELESCOPE, 1)]
	var item_cost := int(cb.shop.offers[0].price)
	var rebate := cb.shop_cashback(item_cost)
	assert(rebate == floori(float(item_cost) * 0.30) and rebate > 0, "Expected 30% cashback on purchase")
	assert(cb.shop.buy_offer(cb, 0) and cb.money == 200 - item_cost + rebate, "Purchase cashback mismatch")
	assert(int(cb.spent.get(Item.TELESCOPE, -1)) == item_cost - rebate, "spent must record net cost after cashback")
	cb.stage = 8 # base reroll = 10 -> paid rerolls must NOT trigger cashback
	cb.shop.reroll_count = 0
	cb.shop.free_refreshes = 0
	var pre_reroll := cb.money
	assert(cb.shop.reroll(cb) and cb.money == pre_reroll - 10, "Paid reroll must not grant cashback")
	# 4b. HP-loss gate blocks all 5 HP-loss accessories when max_hp - loss < 35
	var hg := MatchSim.new(907)
	hg.graphics = false
	hg.shopping = true
	hg.money = 999
	hg.gear[Item.CONTRACT] = 1 # 100 -> 65 HP
	assert(hg.max_hp() == 65)
	assert(not hg.can_afford_hp(Item.CONTRACT) and hg.unavailable(Item.CONTRACT) == "生命过低")
	assert(hg.can_afford_hp(Item.BLOOD_OVERTIME) and hg.can_afford_hp(Item.FRAGILE_FINGERS))
	hg.gear[Item.BLOOD_OVERTIME] = 1 # 65 -> 35 HP
	assert(hg.max_hp() == 35)
	for hp_id in [Item.CONTRACT, Item.FRAGILE_FINGERS, Item.GOLDEN_PIGGY, Item.CAFFEINE_SHOT, Item.BLOOD_OVERTIME]:
		assert(not hg.can_afford_hp(hp_id) and hg.unavailable(hp_id) == "生命过低", "HP gate failed for %d" % hp_id)
	# 4c. Merged unique accessories (SPRING / POSE_CAPE) return 已并入 when evolved and 已装备 when held
	var um := MatchSim.new(908)
	um.graphics = false
	um.shopping = true
	um.money = 999
	um.gear[Item.SPRING] = 1
	assert(um.unavailable(Item.SPRING) == "已装备")
	um.gear[Item.SPRING] = 0
	um.evolved[Item.SOCCER] = Item.SPRING
	assert(um.has_spring() and um.unavailable(Item.SPRING) == "已并入")
	um.gear[Item.POSE_CAPE] = 1
	assert(um.unavailable(Item.POSE_CAPE) == "已装备")
	um.gear[Item.POSE_CAPE] = 0
	um.evolved[Item.FLAME_STEP] = Item.POSE_CAPE
	assert(um.has_pose_cape() and um.unavailable(Item.POSE_CAPE) == "已并入")
	# 4d. Soft weights sanity: evo material ladder (32/44/60) & anti-tag
	var sw := MatchSim.new(909)
	sw.graphics = false
	sw.gear.fill(0)
	sw.gear[Item.BASKETBALL] = 1
	var p1 := sw.shop._accessory_pool(sw, [])
	var w1 := 0.0
	for e in p1:
		if int(e.id) == Item.NECKLACE: w1 = float(e.weight)
	sw.gear[Item.BASKETBALL] = 2
	var p2 := sw.shop._accessory_pool(sw, [])
	var w2 := 0.0
	for e in p2:
		if int(e.id) == Item.NECKLACE: w2 = float(e.weight)
	sw.gear[Item.BASKETBALL] = 3
	var p3 := sw.shop._accessory_pool(sw, [])
	var w3 := 0.0
	for e in p3:
		if int(e.id) == Item.NECKLACE: w3 = float(e.weight)
	assert(is_equal_approx(w1, 32.0) and is_equal_approx(w2, 44.0) and is_equal_approx(w3, 60.0), "Evo material ladder mismatch: %f/%f/%f" % [w1, w2, w3])

	# 5. STAGE_SCOUT enables Tier II weapon offers even on Stage 0
	var sc := MatchSim.new(905)
	sc.graphics = false
	sc.stage = 0
	sc.shopping = true
	sc.gear[Item.STAGE_SCOUT] = 2
	var scout_t2 := false
	for n in 60:
		sc.shop.roll_shop(sc, false)
		for slot in sc.shop.offers:
			if int(slot.id) in Catalog.WEAPON_IDS and int(slot.tier) == 2:
				scout_t2 = true
				break
		if scout_t2:
			break
	assert(scout_t2, "STAGE_SCOUT should roll Tier II weapons on Stage 0")

	# 6. LOCK_SAFE applies extra -20% discount per stack to carried-over locked offers
	var ls := MatchSim.new(906)
	ls.graphics = false
	ls.shopping = true
	ls.gear[Item.LOCK_SAFE] = 2 # extra -40%
	var p_regular := ls.shop.offer_price(ls, Item.TELESCOPE, 1, false)
	var p_carried := ls.shop.offer_price(ls, Item.TELESCOPE, 1, true)
	assert(p_carried == maxi(1, floori(float(p_regular) * 0.60)), "LOCK_SAFE carried discount mismatch: %d vs %d" % [p_carried, p_regular])
