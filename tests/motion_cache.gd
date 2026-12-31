extends SceneTree

const Motion = preload("res://scripts/motion.gd")
const Court = preload("res://court.tscn")

func _initialize() -> void:
	call_deferred("check_cache")

func texture_bytes(frames: SpriteFrames) -> int:
	var size := 0
	for clip in frames.get_animation_names():
		for i in frames.get_frame_count(clip):
			size += frames.get_frame_texture(clip,i).get_image().get_data_size()
	return size

func check_cache() -> void:
	var start := Time.get_ticks_usec()
	var court := Court.instantiate()
	court.persist = false
	root.add_child(court)
	court.sound.muted = true
	court.set_physics_process(false)
	var m: Motion = court.motion
	var init_ms := (Time.get_ticks_usec()-start)/1000.0
	# Wall-clock budgets are opt-in for the benchmark machine.
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--init-ms="):
			var budget := arg.trim_prefix("--init-ms=").to_int()
			assert(budget>0 and init_ms<budget,"Court initialization: %.1f ms"%init_ms)
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		print("TITLE first_frame_ms=",(Time.get_ticks_usec()-start)/1000.0)
	var base := Vector2i.ZERO
	assert(m._heroes.keys()==[base] and not m.has_animation("training_idle"))
	assert(m.generated_frames==1196+12*18+49+2+65 and not m.has_animation("training_signature"))
	print("TITLE init_ms=",init_ms," frames=",m.generated_frames," bytes=",texture_bytes(m)+texture_bytes(m._heroes[base].accents))
	var shared := m.sample_frame("menu",0)
	var normal := m.sample_frame("idle",0)
	var cold := m.generated_frames
	court._start(777)
	assert(m.generated_frames==cold and m.sample_frame("idle",0)==normal)
	for i in 1000:
		for action in Motion.HERO_CLIPS:
			assert(m.sample_frame(action,i/60.0)!=null)
	assert(m.generated_frames==cold,"Sampling regenerated SVGs")
	# Simulate the real fourth shop transition and verify training prewarm.
	court.game.stage=3
	court.game.events.combat_time=150.0
	court.game.events.awake_triggered=true
	court.game.events.awake_saved=12.0
	court.game._finish()
	court.game.next_stage()
	court._enter_court()
	assert(m.generated_frames==cold+101 and m.has_animation("training_signature"))
	var training := m.sample_frame("training_signature",0.25)
	court._tick(1.0/60,Vector2.ZERO,false,true)
	assert(court.game.events.active==&"awake" and m.generated_frames==cold+101)
	assert(m.sample_frame("training_signature",0.25)==training)
	m.dress(7)
	var dressed := m.sample_frame("idle",0)
	assert(dressed!=normal and not m.has_animation("training_idle"))
	assert(hash(dressed.get_image().get_data())!=hash(normal.get_image().get_data()))
	var old_bank: WeakRef = weakref(m._heroes[Vector2i(0,7)])
	var generated := m.generated_frames
	for i in 100:
		m.dress(0)
		assert(m.sample_frame("idle",0)==normal and m.sample_frame("training_signature",0.25)==training)
		m.dress(7)
		assert(m.sample_frame("idle",0)==dressed and not m.has_animation("training_idle"))
	m.dress(0)
	assert(m.generated_frames==generated,"LRU hits created new textures")
	# A, B, A, C must evict B. The extra IDs only probe key isolation.
	m.prepare_hero(1,0,0)
	assert(m._heroes.keys()==[base,Vector2i(1,0)] and old_bank.get_ref()==null)
	assert(m.sample_frame("idle",0)!=normal)
	generated = m.generated_frames
	m.prepare_hero(1,1,0)
	assert(m._heroes.keys()==[base,Vector2i(1,0)] and m.generated_frames==generated)
	assert(m.accent_texture()!=null)
	for id in [4,5,6]: court.game.gear[id]=1
	court._sync_appearance()
	assert(m._heroes.keys()==[Vector2i(1,0),Vector2i(1,7)] and m.look==1)
	assert(m.sample_frame("idle",0)!=dressed and m.sample_frame("menu",0)==shared)
	m.prepare_hero(0,0,0)
	assert(m.sample_frame("idle",0)!=normal and m._heroes.size()==Motion.HERO_LIMIT)
	assert(hash(m.sample_frame("idle",0).get_image().get_data())==hash(normal.get_image().get_data()))
	m.prepare_hero(1,1,7)
	court._start(778)
	assert(m.outfit==0 and m._active==base and m.look==0 and m._heroes.size()==2)
	court.queue_free()
	await process_frame
	print("PASS: motion_cache (lazy training, 9000 samples, 200 switches, key isolation, eviction, restart)")
	quit()
