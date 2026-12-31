extends SceneTree

const Game = preload("res://scripts/match.gd")
const CourtScene = preload("res://court.tscn")
const DT := 1.0 / 60.0

var failures := 0

func check(ok: bool, msg: String) -> void:
	if not ok:
		failures += 1
		push_error("FAIL: " + msg)

func _initialize() -> void:
	var g := Game.new(42)
	check(g.hype.heat == 0.0 and g.hype.tier == 0 and not g.hype.in_spotlight, "initial neutral state")
	var base_power := g.power()
	var base_haste := g.haste()
	var base_crit := g.crit_rate()

	# Spotlight heat gain, haste bonus, pose cd acceleration, decay, vanish on leave
	g.hype.has_spot = true
	g.hype.spot_pos = Vector2(500, 500)
	g.player = g.hype.spot_pos
	var old_spot := g.hype.spot_pos
	g.hype.pose_cd = 10.0
	g.hype.step(g, 1.0)
	check(g.hype.in_spotlight and g.hype.spotlight_posing, "in spotlight and posing")
	check(absf(g.hype.heat - 12.0) < 0.01, "trainee spotlight heat +12.0/s")
	check(absf(g.haste() - (base_haste + 0.15)) < 0.001, "spotlight haste +15%")
	check(absf(g.hype.pose_cd - 8.0) < 0.01, "spotlight pose cd x2")
	check(absf(g.hype.enemy_speed_mult() - 1.5) < 0.001, "spotlight enemy speed x1.5")
	check(absf(g.hype.spawn_rate_mult() - 1.5) < 0.001, "spotlight spawn rate x1.5")
	# Never disappears while player stands inside spotlight.
	g.hype.step(g, 0.5)
	check(g.hype.spot_pos == old_spot and g.hype.has_spot and g.hype.entered_spot, "spotlight stays while inside")
	# Verify match.gd spawn_clock scales by 1.5 inside spotlight.
	var sc_before := g.spawn_clock
	g.step(1.0, Vector2.ZERO, false)
	check(absf((g.spawn_clock - sc_before) - 1.5) < 0.01, "match spawn_clock x1.5 inside spotlight")

	g.player = Vector2(1000, 500)
	var heat_before_leave := g.hype.heat
	g.hype.step(g, 1.0)
	check(not g.hype.in_spotlight and not g.hype.spotlight_posing, "outside spotlight")
	check(absf(g.hype.heat - (heat_before_leave - 3.0)) < 0.01, "heat decays -3/s outside spotlight")
	check(not g.hype.has_spot and not g.hype.entered_spot, "spotlight vanishes immediately after leaving")

	# Tiers and hot topics
	g.hype.heat = 0.0
	g.hype.tier = 0
	g.hype.star_active = false
	g.hype.overheat_timer = 0.0
	g.hype.add_heat(40.0, g)
	check(g.hype.tier == 1, "tier 1 reached")
	check(g.hype.hot_topic == "#坤坤冲上热搜#", "tier 1 hot topic")
	check(absf(g.power() - (base_power + 0.12)) < 0.001, "tier 1 damage +12%")
	check(absf(g.hype.enemy_speed_mult() - 1.08) < 0.001, "tier 1 enemy speed x1.08")
	check(g.income(100, true) == 83, "tier 1 corn +25%")

	g.hype.add_heat(40.0, g)
	check(g.hype.tier == 2, "tier 2 reached")
	check(g.hype.hot_topic == "#全网爆红挡不住#", "tier 2 hot topic")
	check(absf(g.haste() - (base_haste + 0.15)) < 0.001, "tier 2 haste +15%")
	check(absf(g.crit_rate() - (base_crit + 0.15)) < 0.001, "tier 2 crit +15%")
	check(g.income(100, true) == 104, "tier 2 corn +55%")
	check(absf(g.hype.elite_rate_mult() - 2.0) < 0.001, "tier 2 elite rate x2")

	# Anti-collapse rule 1: 60 enemy hard cap
	var cap_g := Game.new(12)
	for i in 65:
		cap_g._spawn(Game.Kind.RED)
	cap_g.spawn_queue = [Game.Kind.RED]
	cap_g.spawn_times = [0.0]
	cap_g.spawn_index = 0
	cap_g.step(DT, Vector2.ZERO, false)
	check(cap_g.enemies.size() == 65 and cap_g.spawn_index == 0, "spawn paused at MAX_ENEMIES")

	# Anti-collapse rule 2: hurt drops heat by 20
	g.hype.heat = 82.0
	g.hype.tier = g.hype.tier_of()
	g.invincible = 0.0
	g._hurt()
	check(absf(g.hype.heat - 62.0) < 0.01 and g.hype.tier == 1, "hurt drops 20 heat and tier")

	# Anti-collapse rule 3: overheat drop after 10s at 100 heat
	g.hype.add_heat(100.0,g)
	check(g.hype.star_active and g.haste()>1.4 and g.power()>1.2,"star bonuses")
	g.hype.captured = true
	g.player = g.hype.spot_pos
	g.drops.clear()
	for i in 10:
		g.hype.heat = 100.0
		g.hype.step(g, 1.0)
	check(absf(g.hype.heat - 60.0) < 0.01 and g.drops.size() == 6, "overheat drops 6 corn and resets heat to 60")
	check(g.hype.hot_topic == "#爆点红包全网疯抢#", "overheat hot topic")

	# Pose skill in spotlight
	var pg := Game.new(99)
	pg.hype.has_spot = true
	pg.hype._place(pg,true)
	pg.player = pg.hype.spot_pos
	pg.hype.in_spotlight = true
	pg.shots.clear()
	pg._fire(pg.ENEMY_PEA_ID, pg.player + Vector2(50, 0), Vector2.RIGHT)
	pg.enemies.clear()
	pg._spawn(Game.Kind.RED)
	var foe := pg.enemies[0]
	foe.pos = pg.player + Vector2(60, 0)
	var ok := pg.hype.try_pose(pg)
	check(ok, "pose triggered")
	check(pg.invincible >= 0.7, "pose invincible")
	check(pg.shots.is_empty(), "pose clears enemy pea")
	check(foe.pos.distance_to(pg.player) > 100.0, "pose pushes enemy back")
	check(pg.crit_rate() == 1.0, "spotlight pose grants guaranteed crit")
	check(pg.drops.size() == 4, "spotlight pose drops 4 corn")
	check(pg.hype.hot_topic == "#这波Pose帅上热搜#", "spotlight pose hot topic")

	var run := Game.new(31,Game.Heroes.Id.FIGHTER) # Baseline heat for the fixed overheat clock.
	var h := run.hype
	h.has_spot = true
	h._place(run,true)
	run.player=h.spot_pos
	h.step(run,3.4)
	run.player+=Vector2(200,0)
	h.step(run,DT)
	check(h.capture_time==0 and not h.captured,"leaving resets progress")
	h.has_spot = true
	run.player=h.spot_pos
	run._spawn(Game.Kind.RED)
	var target := run.enemies[0]
	target.pos=run.player+Vector2(75,0)
	run._fire(run.ENEMY_PEA_ID,target.pos,Vector2.LEFT)
	for i in 209: h.step(run,DT)
	check(not h.captured and run.drops.is_empty(),"209 frames insufficient")
	var before:=h.heat
	h.step(run,DT)
	check(h.captured and h.heat-before>25 and run.drops.size()==6,"capture on frame 210")
	check(run.shots.is_empty() and target.pos.distance_to(run.player)>200,"shock clears and pushes")
	h.step(run,4)
	check(run.drops.size()==6,"one payout per spot")
	run.player = h.spot_pos + Vector2(300, 0)
	h.step(run,DT)
	check(not h.captured and h.capture_time==0,"leaving spot clears capture")
	h.star_active = false
	h.overheat_timer = 0.0
	h.heat = 0.0
	h.tier = 0
	h.add_heat(100,run)
	h.step(run,5)
	h.on_hurt(run)
	check(h.star_active and h.overheat_timer==5,"hit cannot extend star")
	h.step(run,5)
	check(not h.star_active and h.heat<=60,"star expires outside circle")
	run.stage=5
	h.add_heat(100,run)
	run._finish()
	check(run.shop.free_refresh and run.shop.reroll_cost(5)==0 and not h.star_active,"hot shop clears combat buffs")
	run.money=0
	run.shop.toggle_lock(0)
	var locked:=run.shop.offers[0].duplicate()
	check(run.shop.reroll(run) and run.money==0 and run.shop.offers[0]==locked,"free refresh protects lock")
	check(run.shop.reroll_cost(5)==7 and not run.shop.reroll(run),"base price restored")
	var cold:=Game.new(31)
	cold.stage=5
	cold.hype.add_heat(79,cold)
	cold._finish()
	check(not cold.shop.trending and cold.shop.reroll_cost(5)==7,"below threshold")
	run.shop.rng.seed=77
	cold.shop.rng.seed=77
	var extra:=0
	for i in 500:
		extra+=run.shop._roll_tier(run,0)-cold.shop._roll_tier(cold,0)
	check(extra>45 and extra<105,"tier bias")
	run.next_stage()
	check(not h.captured and not h.star_active and h.pose_left==0,"stage reset")
	# Court integration & restart reset
	var court := CourtScene.instantiate()
	court.persist = false
	court.sound.muted = true
	root.add_child(court)
	court._start(7)
	court.game.hype.heat = 50.0
	court.game.hype.tier = 1
	court._tick(DT, Vector2.ZERO, false, true)
	check(court.game.hype.pose_cd > 0.0, "court _tick triggers pose")
	court._start(8)
	check(court.game.hype.heat == 0.0 and court.game.hype.pose_cd == 0.0 and not court.pose_queued, "restart resets hype and pose")
	court.queue_free()

	if failures == 0:
		print("PASS: hype")
		quit(0)
	else:
		quit(1)
