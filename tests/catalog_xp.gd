extends SceneTree

const Catalog := preload("res://scripts/gear_catalog.gd")
const Loadout := preload("res://scripts/loadout.gd")

func _fail(msg: String) -> void:
	printerr("FAIL: " + msg)
	quit(1)

func _collect_tags(flag: int, any_mode: bool = false) -> Array[int]:
	var res: Array[int] = []
	for id in Catalog.WEAPON_IDS:
		var hit := Catalog.has_any_tag(id, flag) if any_mode else Catalog.has_tag(id, flag)
		if hit:
			res.append(id)
	res.sort()
	return res

func _initialize() -> void:
	# 1. All 79 weapons have non-zero item_tags and valid synergy_of; all 134 accessories have valid synergy_of.
	if Catalog.WEAPON_IDS.size() != 103:
		_fail("Expected 103 weapons, got %d" % Catalog.WEAPON_IDS.size())
		return
	if Catalog.ACCESSORY_IDS.size() != 175:
		_fail("Expected 175 accessories, got %d" % Catalog.ACCESSORY_IDS.size())
		return
	for id in Catalog.WEAPON_IDS:
		if Catalog.item_tags(id) == 0:
			_fail("Weapon %d has zero item_tags" % id)
			return
		var syn := Catalog.synergy_of(id)
		if syn <= Catalog.Synergy.NONE or syn >= Catalog.SYNERGY_NAMES.size():
			_fail("Weapon %d has invalid synergy %d" % [id, syn])
			return
	for id in Catalog.ACCESSORY_IDS:
		var syn := Catalog.synergy_of(id)
		if syn <= Catalog.Synergy.NONE or syn >= Catalog.SYNERGY_NAMES.size():
			_fail("Accessory %d has invalid synergy %d" % [id, syn])
			return

	# 2. Exact 4 tag query groups.
	var melee := _collect_tags(Catalog.Tag.MELEE, false)
	var exp_fire := _collect_tags(Catalog.Tag.EXPLOSIVE | Catalog.Tag.FIRE, true)
	var ranged_summon := _collect_tags(Catalog.Tag.RANGED | Catalog.Tag.SUMMON, true)
	var area := _collect_tags(Catalog.Tag.AREA, false)
	if melee != [1, 3, 14, 19, 41, 51, 53, 63, 65, 68, 79, 83, 112, 114, 115, 124, 125, 128, 165, 170, 171, 174, 176, 181, 214, 216, 220, 221, 223, 225, 242, 244, 247, 250]:
		_fail("MELEE mismatch: %s" % str(melee))
		return
	if exp_fire != [16, 18, 42, 64, 66, 78, 83, 84, 114, 117, 122, 126, 129, 168, 175, 179, 216, 220, 225, 226, 241, 243, 245, 248, 249]:
		_fail("EXPLOSIVE|FIRE mismatch: %s" % str(exp_fire))
		return
	if ranged_summon != [0, 2, 10, 11, 13, 16, 17, 20, 21, 43, 49, 50, 52, 54, 64, 66, 67, 77, 80, 82, 84, 111, 113, 117, 118, 119, 121, 123, 127, 129, 130, 166, 167, 169, 172, 173, 175, 177, 178, 180, 182, 217, 218, 219, 222, 224, 226, 227, 240, 241, 242, 243, 246, 247, 248, 249, 251]:
		_fail("RANGED|SUMMON mismatch: %s" % str(ranged_summon))
		return
	if area != [1, 3, 12, 14, 15, 17, 18, 19, 41, 42, 44, 50, 51, 53, 63, 65, 68, 78, 79, 81, 83, 112, 114, 115, 116, 119, 120, 122, 124, 125, 126, 127, 128, 130, 165, 167, 168, 170, 173, 174, 176, 179, 181, 214, 216, 217, 221, 222, 223, 224, 240, 244, 245, 246, 250, 251]:
		_fail("AREA mismatch: %s" % str(area))
		return

	# 3. xp_for_level formula & strict monotonicity.
	for lv in range(1, 11):
		if Catalog.xp_for_level(lv) != Catalog.XP[lv - 1]:
			_fail("xp_for_level(%d)=%d != XP[%d]=%d" % [lv, Catalog.xp_for_level(lv), lv - 1, Catalog.XP[lv - 1]])
			return
	if Catalog.xp_for_level(11) != 873:
		_fail("xp_for_level(11) expected 873, got %d" % Catalog.xp_for_level(11))
		return
	if Catalog.xp_for_level(12) != 1092:
		_fail("xp_for_level(12) expected 1092, got %d" % Catalog.xp_for_level(12))
		return
	if Catalog.xp_for_level(20) != 3924:
		_fail("xp_for_level(20) expected 3924, got %d" % Catalog.xp_for_level(20))
		return
	var prev := -1
	for lv in range(1, 36):
		var cur := Catalog.xp_for_level(lv)
		if cur <= prev:
			_fail("xp_for_level not strictly increasing at lv=%d (%d <= %d)" % [lv, cur, prev])
			return
		prev = cur

	# 4. Level-up progression verification.
	var l := Loadout.new()
	l.rng.seed = 42
	l.xp = 684
	l.roll()
	while not l.options.is_empty():
		l.choose(0)
	if l.level != 10:
		_fail("At xp=684 expected Lv.10, got Lv.%d" % l.level)
		return
	l.xp = 750
	l.roll()
	if l.level != 10 or not l.options.is_empty():
		_fail("At xp=750 expected to stay at Lv.10, got Lv.%d options=%s" % [l.level, str(l.options)])
		return
	l.xp = 873
	l.roll()
	if l.level != 11 or l.options.size() != 3:
		_fail("At xp=873 expected Lv.11 with 3 options, got Lv.%d options=%s" % [l.level, str(l.options)])
		return
	l.choose(0)
	l.xp = 3924
	l.roll()
	while not l.options.is_empty():
		l.choose(0)
	if l.level != 20:
		_fail("At xp=3924 expected Lv.20, got Lv.%d" % l.level)
		return

	# 5. Level choices are independent of the talent pool.
	var total_ranks := 0
	for t in Catalog.TRAITS:
		total_ranks += int(t[2])
	if total_ranks < 80 or Catalog.TRAITS.size() < 36:
		_fail("Expected >=36 talents and >=80 total ranks, got %d talents / %d ranks" % [Catalog.TRAITS.size(), total_ranks])
		return
	var target_lv := total_ranks + 3
	var f := Loadout.new()
	f.rng.seed = 7
	f.xp = Catalog.xp_for_level(target_lv)
	f.roll()
	var guard := 0
	while not f.options.is_empty() and guard < target_lv + 10:
		if f.options.size() != 3:
			_fail("Expected 3 options at Lv.%d, got %d" % [f.level, f.options.size()])
			return
		for id in f.options:
			if id not in range(f.STATS.size()):
				_fail("Level choices must be core attributes")
				return
		f.choose(0)
		guard += 1
	if f.level != target_lv:
		_fail("Expected to reach Lv.%d, got Lv.%d" % [target_lv, f.level])
		return

	# Maxed talents do not affect attribute rolls or their caps.
	var fb := Loadout.new()
	for i in fb.ranks.size(): fb.ranks[i] = int(Catalog.TRAITS[i][2])
	fb.xp = Catalog.xp_for_level(5)
	fb.roll()
	var before := fb.ranks.duplicate()
	while not fb.options.is_empty():
		assert(fb.options.size()==3)
		fb.choose(0)
	assert(fb.ranks==before and fb.level==5)
	fb.bonus_haste=2.0
	assert(is_equal_approx(fb.haste(),2.5))

	# 6. Instantiate court.tscn, start a run, drive to Lv.15 and exhausted fallback state via _activate.
	var packed := load("res://court.tscn") as PackedScene
	if packed == null:
		_fail("Failed to load res://court.tscn")
		return
	var court := packed.instantiate()
	root.add_child(court)
	court.persist = false
	court.sound.muted = true
	court.set_physics_process(false)
	court._start(2026)
	var g = court.game
	g.xp = Catalog.xp_for_level(15)
	g.roll()
	while not g.options.is_empty():
		g.choose(0)
	if g.level != 15:
		_fail("Court game expected Lv.15, got Lv.%d" % g.level)
		return
	for i in g.ranks.size():
		g.ranks[i] = int(Catalog.TRAITS[i][2])
	g.xp = Catalog.xp_for_level(16)
	g.roll()
	assert(g.options.size()==3)
	var id: int = g.options[0]
	var value: int = g.growth[id]
	var ranks: PackedInt32Array = g.ranks.duplicate()
	court.mode = court.Mode.TALENT
	court._activate("pick0")
	assert(court.mode==court.Mode.PLAY and court.notice.begins_with(g.STATS[id][0]))
	assert(g.ranks==ranks and g.growth[id]==value+g.STATS[id][1])
	court.queue_free()

	print("PASS: catalog_xp")
	quit(0)
