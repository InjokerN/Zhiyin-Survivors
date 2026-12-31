extends SceneTree

const MatchSim := preload("res://scripts/match.gd")
const StageCfg := preload("res://scripts/stage_config.gd")
const Catalog := MatchSim.Catalog
const Motion := preload("res://scripts/motion.gd")
const K := MatchSim.Kind
const DT := 1.0 / 60.0

func _initialize() -> void:
	# 1. 25 stages & 1010s total duration & Boss stages [4, 9, 14, 19, 24]
	assert(StageCfg.stage_count() == 25, "Expected 25 stages, got %d" % StageCfg.stage_count())
	var expected_dur := [25,25,25,30,40,30,30,30,30,45,45,45,45,45,50,45,45,45,45,50,45,45,45,45,60]
	var total_dur := 0.0
	var bosses: Array[int] = []
	for s in StageCfg.stage_count():
		var d := StageCfg.stage_duration(s)
		assert(is_equal_approx(d, float(expected_dur[s])), "Stage %d duration mismatch: got %f" % [s, d])
		total_dur += d
		if StageCfg.is_boss_stage(s):
			bosses.append(s)
	assert(is_equal_approx(total_dur, 1010.0), "Expected total duration 1010.0, got %f" % total_dur)
	assert(bosses == [4, 9, 14, 19, 24], "Expected bosses [4,9,14,19,24], got %s" % str(bosses))

	# 2. Range accessories & LONG_ARMS talent & Motion icon check
	var g := MatchSim.new(101)
	g.graphics = false
	var base_ranged := g.reach(Catalog.Item.BASKETBALL)
	g.gear[Catalog.Item.PADDLE] = 1
	var base_melee := g.reach(Catalog.Item.PADDLE)
	var base_haste := g.haste()
	g.gear[Catalog.Item.TELESCOPE] = 1
	assert(is_equal_approx(g.reach(Catalog.Item.BASKETBALL), base_ranged * 1.40), "TELESCOPE ranged boost")
	assert(is_equal_approx(g.reach(Catalog.Item.PADDLE), base_melee), "TELESCOPE should not boost melee")
	g.gear[Catalog.Item.SELFIE_POLE] = 1
	assert(is_equal_approx(g.reach(Catalog.Item.BASKETBALL), base_ranged * 1.65), "SELFIE_POLE + TELESCOPE ranged boost")
	assert(is_equal_approx(g.reach(Catalog.Item.PADDLE), base_melee * 1.25), "SELFIE_POLE melee boost")
	assert(is_equal_approx(g.haste(), base_haste + 0.08), "SELFIE_POLE haste boost")
	g.ranks[Catalog.Talent.LONG_ARMS] = 2
	assert(is_equal_approx(g.reach(Catalog.Item.BASKETBALL), base_ranged * 2.15), "LONG_ARMS ranged boost")
	assert(is_equal_approx(g.reach(Catalog.Item.PADDLE), base_melee * 1.75), "LONG_ARMS melee boost")

	var motion := Motion.new()
	assert(not motion.has_animation("idle") and motion.has_animation("menu"), "No hero set before selection")
	assert(motion.has_animation("item39") and motion.get_frame_texture("item39", 0) != null, "item39 texture should load")
	assert(motion.has_animation("item40") and motion.get_frame_texture("item40", 0) != null, "item40 texture should load")

	# 3. Run stages 0..24 with fixed seed
	var run := MatchSim.new(2026)
	run.graphics = false
	for s in 25:
		assert(run.stage == s, "Expected stage %d, got %d" % [s, run.stage])
		var dur := StageCfg.stage_duration(s)
		assert(not run.spawn_queue.is_empty(), "Stage %d spawn_queue empty" % s)
		assert(run.spawn_queue.size() == run.spawn_times.size(), "Stage %d queue/times mismatch" % s)
		var prev_t := -1.0
		for i in run.spawn_queue.size():
			var kind := run.spawn_queue[i]
			var t := run.spawn_times[i]
			assert(kind != K.CHICK, "CHICK must not spawn in waves")
			assert(t >= prev_t and t < dur, "Stage %d wave time out of order/range: %f" % [s, t])
			prev_t = t
		var theme := StageCfg.act_theme(s)
		assert(theme >= 0 and theme <= 2, "Stage %d invalid act_theme %d" % [s, theme])

		if StageCfg.is_boss_stage(s):
			run.spawn_index = run.spawn_queue.size()
			run.cds.fill(999.0)
			run.elapsed = StageCfg.boss_entry_time(s) - 0.01
			run.step(DT, Vector2.ZERO, false)
			assert(run.guard != null and run.boss != null, "Boss should spawn on stage %d" % s)
			if s in [4, 14, 24]:
				var before_money := run.money
				run.invincible=30
				for frame in 900:
					if run.shopping or run.won: break
					if not run.options.is_empty(): run.choose(0)
					if frame%10==0 and not run.boss_defeated: run._damage(run.boss,0,0,100000.0)
					run.step(DT,Vector2.ZERO,false)
				assert(run.stage_outcome == &"kill", "Stage %d should finish with kill" % s)
				var expected_bonus := StageCfg.boss_kill_bonus(s) + (StageCfg.clear_bonus(s) if s < 24 else 0)
				assert(run.money >= before_money + floori(expected_bonus*2.0/3), "Stage %d kill bonus mismatch" % s)
			else:
				run.elapsed = dur - 0.01
				run.step(DT, Vector2.ZERO, false)
				run.step(DT, Vector2.ZERO, false)
				assert(run.stage_outcome == &"survive", "Stage %d should finish with survive" % s)
		else:
			run.spawn_index = run.spawn_queue.size()
			run.elapsed = dur
			run._finish()

		if s == 24:
			assert(run.won, "Clearing stage 25 must set won = true")
		else:
			assert(run.shopping and not run.won, "Clearing stage %d must enter shop" % s)
			run.next_stage()

	print("PASS: stages25 (25 stages, 1010s, bosses, range items/talent, full run)")
	quit(0)
