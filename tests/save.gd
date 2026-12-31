extends SceneTree

const Profile := preload("res://scripts/profile.gd")
const Game := preload("res://scripts/match.gd")
const Catalog := Game.Catalog
const Item := Catalog.Item

func _temp_dir(tag: String) -> String:
	var dir := ProjectSettings.globalize_path("res://build/.test-save-" + tag)
	DirAccess.make_dir_recursive_absolute(dir)
	return dir

func _cleanup(dir: String) -> void:
	var d := DirAccess.open(dir)
	if d:
		for f in d.get_files():
			d.remove(f)
		DirAccess.remove_absolute(dir)

func _test_fresh_and_migration() -> void:
	var dir := _temp_dir("mig")
	var legacy := dir.path_join("court.cfg")
	var save := dir.path_join("save.json")
	if FileAccess.file_exists(save): DirAccess.remove_absolute(save)
	var cfg := ConfigFile.new()
	cfg.set_value("stats", "best3", 321)
	cfg.set_value("audio", "mute", true)
	cfg.set_value("display", "shake", false)
	cfg.set_value("display", "numbers", false)
	cfg.set_value("display", "effects", false)
	assert(cfg.save(legacy) == OK)

	var p := Profile.new()
	p.save_path = save
	p.legacy_path = legacy
	p.load_data(true)
	assert(p.migrated_legacy and p.best == 321 and p.muted and not p.shake and not p.numbers and not p.effects)
	assert(FileAccess.file_exists(save))
	assert(not p.is_hero_unlocked(3) and p.is_hero_unlocked(0))
	for id in [6,7,8,Game.Heroes.Id.ROSE]: assert(p.is_hero_unlocked(id) and not p.unlock_hero(id, false))
	assert(not p.is_hero_unlocked(-1) and not p.is_hero_unlocked(Game.Heroes.NAMES.size()))
	assert(not p.is_weapon_unlocked(Item.ROPE) and p.locked_shop_weapons().size() == 4)
	_cleanup(dir)

func _test_corrupted_recovery() -> void:
	var dir := _temp_dir("corrupt")
	var save := dir.path_join("save.json")
	var f := FileAccess.open(save, FileAccess.WRITE)
	f.store_string("{not valid json!!!")
	f.close()
	var p := Profile.new()
	p.save_path = save
	p.legacy_path = dir.path_join("none.cfg")
	p.load_data(true)
	assert(p.corrupted_recovered and p.version == Profile.SAVE_VERSION and p.feathers == 0 and p.best == 0)
	assert(FileAccess.get_file_as_string(save) == "{not valid json!!!")
	p.feathers = 127
	assert(p.save_data())
	assert(FileAccess.get_file_as_string(save + ".corrupt") == "{not valid json!!!")
	p.feathers = 200
	assert(p.save_data())
	for bad in ['{"best":[]}', '{"unlocked_heroes":[null]}', '{"other":1}', '{"feathers":127']:
		f = FileAccess.open(save, FileAccess.WRITE)
		f.store_string(bad)
		f.close()
		p.load_data()
		assert(p.corrupted_recovered and p.recovered_backup and p.feathers == 127)
		assert(FileAccess.get_file_as_string(save) == bad)
	assert(p.save_data())
	assert(FileAccess.get_file_as_string(save + ".corrupt.1") == '{"feathers":127')
	p.save_path = save.path_join("unwritable.json")
	assert(not p.save_data() and p.save_failed and not p.storage_notice.is_empty())
	p.save_path = save
	assert(p.save_data() and not p.save_failed)
	_cleanup(dir)

func _test_feathers_unlocks_and_no_duplicate() -> void:
	var dir := _temp_dir("unlock")
	var save := dir.path_join("save.json")
	if FileAccess.file_exists(save): DirAccess.remove_absolute(save)
	var p := Profile.new()
	p.save_path = save
	p.legacy_path = dir.path_join("none.cfg")
	p.load_data(true)

	var g := Game.new(601, Game.Heroes.Id.TRAINEE, 0, p.locked_shop_weapons())
	g.graphics = false
	g.stage = 10
	g.score = 150
	g.bosses_killed = [4, 9]
	var gained := p.settle_run(g, true)
	assert(gained > 0 and p.feathers == gained and p.total_runs == 1)
	# Settling the SAME run a second time MUST grant 0 feathers!
	var dup := p.settle_run(g, true)
	assert(dup == 0 and p.feathers == gained and p.total_runs == 1, "Anti-duplicate payout failed")

	# Unlock hero, weapon, skin, danger and verify reload persistence
	p.feathers = 200
	assert(p.unlock_hero(3, true) and p.is_hero_unlocked(3))
	assert(not p.unlock_hero(3, true), "Duplicate hero unlock must fail")
	assert(p.unlock_weapon(Item.ROPE, true) and p.is_weapon_unlocked(Item.ROPE))
	assert(p.unlock_skin(1, true) and p.is_skin_unlocked(1) and p.equipped_skin == 1)
	assert(p.unlock_next_danger(true) and p.max_danger_unlocked == 1 and p.danger == 1)

	var p2 := Profile.new()
	p2.save_path = save
	p2.legacy_path = dir.path_join("none.cfg")
	p2.load_data(true)
	assert(p2.is_hero_unlocked(3) and p2.is_weapon_unlocked(Item.ROPE) and p2.equipped_skin == 1 and p2.max_danger_unlocked == 1)
	for id in [6,7,8,Game.Heroes.Id.ROSE,10,11,12]: assert(p2.is_hero_unlocked(id))
	_cleanup(dir)

func _test_all_20_achievements() -> void:
	var dir := _temp_dir("ach")
	var save := dir.path_join("save.json")
	if FileAccess.file_exists(save): DirAccess.remove_absolute(save)
	var p := Profile.new()
	p.save_path = save
	p.legacy_path = dir.path_join("none.cfg")
	p.load_data(true)
	assert(Profile.ACHIEVEMENTS.size() == 39)

	# Run 1: kill ending on danger 3 with all milestones
	var g := Game.new(602, Game.Heroes.Id.TRAINEE, 3)
	g.graphics = false
	g.stage = 24
	g.won = true
	g.stage_outcome = &"kill"
	g.events.awake_triggered = true
	g.events.random_count = 12
	g.capture_count = 1
	g.star_count = 1
	g.pose_count = 3
	g.evolved[Item.BASKETBALL] = Item.NECKLACE
	g.evolved[Item.PADDLE] = Item.SUNGLASSES
	g.evolved[Item.SHUTTLECOCK] = Item.SNEAKERS
	g.evolved[Item.HOOP] = Item.FIRE
	g.weapon_slots = 5
	for w in [Item.PADDLE, Item.SHUTTLECOCK, Item.HOOP, Item.BOWL]: g.gear[w] = 1
	g.gear[Item.SNEAKERS] = 1
	g.gear[Item.BAND] = 1
	g.gear[Item.GLOVE] = 1
	g.gear[Item.SPRING] = 1 # 6 SPORT synergy (Basketball + Bowl + 4 accessories)
	g.gear[Item.HEAVY_ARMOR_VEST] = 4 # high defense + high max HP + tradeoff
	g.gear[Item.IRON_WILL] = 2
	g.gear[Item.BURN_OIL] = 3
	g.gear[Item.MINI] = 6
	g.gear[Item.FROST_CORE] = 3
	g.gear[Item.KEVLAR_VEST] = 4
	g.gear[Item.HYPE_BODY] = 4
	g.gear[Item.SHIN_GUARD] = 30 # >=45 total accessories
	g.total_rerolls = 10
	g.earned = 650
	g.score = 1000
	g.converted_detonations = 10
	g.bosses_killed = [4, 9, 14, 19, 24]
	g.bounty.completed_total = 3
	g.relics = [0, 1, 2, 3, 4]
	g.peak_combo = 100
	p.settle_run(g, true)
	assert(p.achievement_count() == 38, "Expected 38/39 after kill ending, got %d" % p.achievement_count())
	# Run 2: survive ending grants the 39th achievement
	var g2 := Game.new(603, Game.Heroes.Id.TRAINEE, 0)
	g2.graphics = false
	g2.stage = 24
	g2.won = true
	g2.stage_outcome = &"survive"
	p.settle_run(g2, true)
	assert(p.achievement_count() == 39, "Expected 39/39 achievements, got %d" % p.achievement_count())
	# Re-evaluating must award 0 new achievements
	assert(p.evaluate_achievements(g2).is_empty())
	_cleanup(dir)

func _initialize() -> void:
	_test_fresh_and_migration()
	_test_corrupted_recovery()
	_test_feathers_unlocks_and_no_duplicate()
	_test_all_20_achievements()
	print("PASS: save (versioned save, legacy migration, corrupt fallback, feathers, unlocks, 30 achievements)")
	quit()
