extends SceneTree

# Real encounter state transitions, shortened travel between samples.
var court
var game
var seen := {}

func _initialize() -> void:
	call_deferred("run")

func capture(label: String) -> void:
	if seen.has(label): return
	seen[label] = true
	await process_frame
	# Off-screen fixtures can receive a window focus loss between captures.
	if court.mode==court.Mode.PAUSE: court._activate("pause")
	assert(court.mode in [court.Mode.PLAY,court.Mode.WON])
	court.queue_redraw()
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image and image.get_size() == Vector2i(1280,720))
	assert(image.save_png("res://build/r4-"+label+".png") == OK)

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	court = load("res://court.tscn").instantiate()
	court.persist = false
	court.config_path = "res://build/unused-preview.cfg"
	root.add_child(court)
	court.set_physics_process(false)
	court.set_process(false)
	court.sound.muted = true
	for stage in [4,9,14,19,24]:
		court._start(3434+stage)
		game = court.game
		game.stage = stage
		game._prepare_waves()
		game.spawn_index = game.spawn_queue.size()
		game.elapsed = game.StageCfg.boss_entry_time(stage)-0.001
		game.invincible = 120
		game.cds.fill(120)
		court._tick(1.0/60,Vector2.ZERO,false)
		assert(game.guard and game.boss)
		var ai = game.guard
		game.boss.pos = game.player + Vector2(260,50)
		var prefix := str(stage+1)+"-"
		await capture(prefix+"entry")
		if stage == 4: continue
		if stage == 19:
			for f in 560:
				court._tick(1.0/60,Vector2.ZERO,false,f==198)
				if f==180: await capture("20-light")
				if f==210: await capture("20-shattered")
			assert(game.boss.life < game.boss.max_life)
			continue
		if stage == 24:
			for f in 1260:
				if f in [600,830,1090,1110,1170] and not game.boss_defeated: game._damage(game.boss,0,0,100000)
				court._tick(1.0/60,Vector2.ZERO,false)
				court.clock=game.elapsed
				if ai.phase == ai.Phase.DASH or ai.attack in [&"mask_break",&"capital",&"encore"]:
					await capture("25-"+str(ai.attack))
				if game.won: break
			assert(game.won and game.stage_outcome==&"kill")
			court._process(1.2)
			await capture("25-win")
			court._start(101)
			game = court.game
			game.stage = 24
			game.elapsed = game.StageCfg.stage_duration(24)-0.01
			game.spawn_index = game.spawn_queue.size()
			for i in 2: court._tick(1.0/60,Vector2.ZERO,false)
			assert(game.won and game.stage_outcome==&"survive")
			court._process(1.2)
			await capture("25-survive")
			continue
		for frame in 1250:
			if stage == 9 and frame == 388:
				game.boss.life = game.boss.max_life / 2
				game.boss.pos = game.player+Vector2(150,50)
				game._damage(game.boss,0)
			if stage == 14 and frame % 90 == 0:
				game._spawn(0)
				game.enemies.back().pos = game.boss.pos+Vector2(0,85)
			court._tick(1.0/60,Vector2.ZERO,false)
			court.clock = game.elapsed
			if ai.phase in [ai.Phase.AIM,ai.Phase.DASH] and ai.left < ai.duration*0.66:
				await capture(prefix+str(ai.attack)+("-aim" if ai.phase==ai.Phase.AIM else "-cast"))
			if ai.attack==&"break" and ai.left < 0.6: await capture(prefix+"break")
		game._damage(game.boss,0,0,100000)
		if ai.death_left>0:
			await capture(prefix+"ending")
	for label in ["20-light","20-shattered","25-mask_break","25-capital","25-encore","25-win","25-survive","5-entry","10-drift-aim","10-wall-aim","10-slash-aim","10-break","10-ending","15-egg-cast","15-pan-cast","15-oil-cast","15-toss-cast"]:
		assert(seen.has(label),label)
	print("BOSS PREVIEW PASS ",seen.keys())
	quit()
