extends SceneTree
const Court = preload("res://court.tscn")
var court
func _initialize() -> void:
	call_deferred("render")

func capture(label: String) -> void:
	await process_frame
	if court.mode==court.Mode.PAUSE: court._activate("pause")
	court.queue_redraw()
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	assert(img.get_size()==Vector2i(1280,720))
	assert(img.save_png("res://build/r5-"+label+".png")==OK)

func render() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	court = Court.instantiate()
	court.persist = false
	root.add_child(court)
	court.set_process(false)
	court.set_physics_process(false)
	court.sound.muted = true
	var started := Time.get_ticks_msec()
	court._activate("action")
	print("Locker first preparation ms=",Time.get_ticks_msec()-started)
	var count: int = court.locker.Heroes.NAMES.size()
	var frames: int = count*2*court.locker.FRAMES
	assert(court.locker.seats.get_frame_count("default")==frames)
	assert(court.locker.mirror.get_frame_count("default")==court.locker.FRAMES)
	for i in frames:
		var image: Image = court.locker.seats.get_frame_texture("default",i).get_image()
		var rect := image.get_used_rect()
		assert(rect.has_area())
		if rect.position.x<=0 or rect.position.y<=0 or rect.end.x>=192 or rect.end.y>=192: print("MARGIN ",i," ",rect)
	court.profile.enforce_locks=true
	court._activate("hero5")
	await capture("locked")
	court.profile.enforce_locks=false
	for i in count:
		court._activate("hero"+str(i))
		court.clock += 0.6
		await capture("locker-"+str(i+1))
		for line in [court.locker.Heroes.BENEFIT[i],court.locker.Heroes.TRADE[i]]:
			var lines: PackedStringArray = court._wrap(line,237,17)
			assert(lines.size()<=3)
			for part in lines: assert(court.font.get_string_size(part,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x<=237)
		court._activate("action")
		var g = court.game
		assert(g.hero_id==i)
		g.cds.fill(2.0)
		g._spawn(g.Kind.RED)
		g.enemies[0].pos = g.player + Vector2.RIGHT*100
		if i==3: g.passive.timer = 14.999
		if i==4: g.passive.timer = 19.2
		if i==5:
			g._hurt()
			g.passive.flyers_left=0.38
			court.flash=0.0
		court._tick(1.0/60,Vector2.ZERO,false)
		await capture("court-"+str(i+1))
		if i==3:
			g._finish()
			court.mode=court.Mode.SHOP
			court.sweep_time=0
			await capture("shop-hero")
		court.mode=court.Mode.LOST
		court.transition=0
		if i==5: await capture("result-hero")
		court._activate("change")
		assert(court.mode==court.Mode.LOCKER)
	print("PASS: locker_preview")
	quit()
