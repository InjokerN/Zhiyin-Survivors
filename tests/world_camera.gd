extends SceneTree

const MatchSim := preload("res://scripts/match.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var g := MatchSim.new(12345)
	g.graphics = false

	# 1. World size and spawn center
	assert(g.WORLD_SIZE == Vector2(2880, 1720), "WORLD_SIZE must be 2880x1720")
	assert(g.player == g.WORLD_CENTER, "player must spawn at WORLD_CENTER")

	# 2. Player can move beyond old 1280x720 and is clamped to PLAY_MIN..PLAY_MAX
	for i in 400:
		g.step(1.0 / 60.0, Vector2(1, 0), false)
	assert(g.player.x > 2200.0, "player should move beyond x=2200, got %s" % g.player.x)
	assert(g.player.x <= g.PLAY_MAX.x, "player.x must not exceed PLAY_MAX.x")
	for i in 400:
		g.step(1.0 / 60.0, Vector2(0, 1), false)
	assert(g.player.y > 1300.0, "player should move beyond y=1300, got %s" % g.player.y)
	assert(g.player.y <= g.PLAY_MAX.y, "player.y must not exceed PLAY_MAX.y")

	# 3. Ring spawning around player inside world bounds
	g.enemies.clear()
	g.player = g.WORLD_CENTER
	var spawn_rect := Rect2(g.PLAY_MIN - Vector2(60, 60), g.PLAY_MAX - g.PLAY_MIN + Vector2(120, 120))
	for i in 12:
		g._spawn(0)
		var e = g.enemies.back()
		assert(spawn_rect.has_point(e.pos), "spawned enemy %s out of world spawn bounds" % e.pos)
		assert(e.pos.distance_to(g.player) >= 265.0, "spawned enemy too close: %s" % e.pos.distance_to(g.player))

	# 4. Boss spawns near player when player is in bottom-right corner
	g.stage = 4
	g.enemies.clear()
	g.player = Vector2(2400, 1400)
	g._enter_guard()
	assert(g.boss != null, "boss should spawn")
	var boss_dist := g.boss.pos.distance_to(g.player)
	assert(boss_dist <= 600.0 and boss_dist >= 200.0, "boss spawned at bad distance %s from corner player" % boss_dist)

	# 5. Projectiles fired at x=2200 survive and hit enemies (not culled by old 1410x850 rect)
	g.enemies.clear()
	g.shots.clear()
	g.player = Vector2(2200, 900)
	g._spawn(0)
	var foe = g.enemies.back()
	foe.pos = Vector2(2360, 900)
	var start_life: int = foe.life
	g._fire(0, Vector2(2220, 900), Vector2.RIGHT)
	for i in 40:
		g._projectiles(1.0 / 60.0)
	assert(foe.life < start_life, "projectile at x=2200 should hit enemy at x=2360")

	# 6. Camera follows player smoothly and clamps to (0,0)..(1600,1000)
	var court = load("res://court.tscn").instantiate()
	root.add_child(court)
	court.persist = false
	court.sound.muted = true
	court.set_physics_process(false)
	court._start(12345)
	var expected_init: Vector2 = (court.game.WORLD_CENTER - Vector2(640, 360)).clamp(Vector2.ZERO, court.game.WORLD_SIZE - Vector2(1280, 720))
	assert(court.cam_pos == expected_init, "cam_pos should start aligned with player")
	court.game.player = Vector2(2700, 1550)
	for i in 90:
		court._tick(1.0 / 60.0, Vector2.ZERO, false)
	assert(court.cam_pos.x > expected_init.x and court.cam_pos.y > expected_init.y, "cam_pos should follow player down-right")
	assert(court.cam_pos.x <= 1600.0 and court.cam_pos.y <= 1000.0, "cam_pos must clamp within (0,0)..(1600,1000), got %s" % court.cam_pos)
	court.queue_free()
	await process_frame
	print("PASS: world_camera")
	quit(0)
