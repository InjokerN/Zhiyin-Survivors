extends SceneTree

# Sample real event state on all five acts, including when combat feedback is disabled.
const IDS := [&"awake",&"bus",&"rescue",&"viral",&"shoulder",&"corn",&"echo",&"blackout",&"mini",&"storm",&"airdrop",&"whistle"]
var court
var game

func _initialize() -> void:
	call_deferred("run")

func capture(label: String) -> void:
	await process_frame
	if court.mode==court.Mode.PAUSE: court._activate("pause")
	assert(court.mode in [court.Mode.PLAY,court.Mode.SHOP])
	court.queue_redraw()
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	assert(image and image.get_width()>=800)
	assert(image.save_png("res://build/r4-"+label+".png") == OK)

func setup(stage:int) -> void:
	court._start(440+stage)
	game = court.game
	game.stage = stage
	game._prepare_waves()
	game.invincible = 120
	game.cds.fill(120)
	court._tick(1.0/60,Vector2.ZERO,false)

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	court = load("res://court.tscn").instantiate()
	court.persist = false
	court.config_path = "res://build/unused-preview.cfg"
	root.add_child(court)
	court.set_physics_process(false)
	court.set_process(false)
	court.sound.muted = true
	for act in 5:
		setup(act*5)
		await capture("act-"+str(act+1))
	for i in IDS.size():
		setup(i%5*5)
		var id: StringName = IDS[i]
		court.fx_enabled=id!=&"blackout"
		game.extra_fx=court.fx_enabled
		game.events.start(game,id)
		assert(game.events.active==id)
		for frame in (124 if id==&"bus" else (136 if id==&"rescue" else 54)):
			court._tick(1.0/60,Vector2.ZERO,false)
		assert(game.events.active==id and game.events.left>0)
		assert(court.font.get_string_size(game.events.description(),HORIZONTAL_ALIGNMENT_LEFT,-1,13).x<=270)
		await capture("event-"+str(id))
	court._activate("pause")
	var remaining: float = game.events.left
	court._physics_process(1.0)
	assert(court.mode==court.Mode.PAUSE and game.events.left==remaining)
	court._start(42)
	assert(court.game.events.active==&"" and court.game.events.combat_time==0)
	setup(5)
	game.spawn_index=game.spawn_queue.size()
	game.hype.has_spot = true
	game.hype._place(game,true)
	game.player=game.hype.spot_pos
	game.hype.add_heat(55,game)
	for frame in 209: court._tick(1.0/60,Vector2.ZERO,false)
	await capture("hype-charge")
	court._tick(1.0/60,Vector2.ZERO,false)
	assert(game.hype.captured and game.hype.star_active)
	await capture("hype-burst")
	game.events.start(game,&"awake")
	for i in 42:
		court._tick(1.0/60,Vector2.ZERO,false,i==0)
		if i in [5,18,36]:
			assert(game.hype.pose_left>0 and game.events.active==&"awake")
			await capture("hype-pose-"+str(i))
	game.elapsed=game.StageCfg.stage_duration(5)
	court._tick(1.0/60,Vector2.ZERO,false)
	court._process(1.2)
	assert(game.shop.free_refresh)
	await capture("hype-shop")
	court._activate("reroll")
	assert(not game.shop.free_refresh and game.shop.trending)
	await capture("hype-paid")
	print("EVENT PREVIEW PASS 5 acts, ",IDS.size()," events and 7 hype captures")
	court.queue_free()
	await process_frame
	quit()
