extends SceneTree

const Motion = preload("res://scripts/motion.gd")
const Style = Motion.Art.Style
const Court = preload("res://court.tscn")

func _initialize() -> void:
	call_deferred("check")

func check() -> void:
	var court := Court.instantiate()
	court.persist = false
	root.add_child(court)
	court.sound.muted = true
	court.set_physics_process(false)
	court._start(735)
	var game = court.game
	var m: Motion = court.motion
	assert(court.hero_look()==Style.Look.NEAT)
	game.invincible = 0
	game._hurt()
	assert(court.hero_look()==Style.Look.RUFFLED)
	game.hp = 30
	court.fx_enabled = false
	assert(court.hero_look()==Style.Look.CRITICAL)
	game.step(1.0/60,Vector2.RIGHT,true)
	assert(court.hero_look()==Style.Look.POLISHED)
	for i in 11: game.step(1.0/60,Vector2.ZERO,false)
	assert(court.hero_look()==Style.Look.CRITICAL)
	game.step(1.0/60,Vector2.ZERO,false,true)
	assert(court.hero_look()==Style.Look.POLISHED)
	for i in 44: game.step(1.0/60,Vector2.ZERO,false)
	assert(court.hero_look()==Style.Look.CRITICAL)
	game.hp = game.max_hp()
	assert(court.hero_look()==Style.Look.NEAT)
	assert(Style.condition(1,1,false)==Style.Look.NEAT and Style.condition(1,2,false)==Style.Look.RUFFLED and Style.condition(30,100,false)==Style.Look.CRITICAL)
	var total := 0
	var clipped := 0
	var unique := {}
	var switch_us := 0
	for id in Style.NAMES.size():
		for mask in [0,7]:
			m.prepare_hero(id,0,mask)
			m.prepare_training()
			var warm := m.generated_frames
			var layers := {}
			var start := Time.get_ticks_usec()
			for k in 1000:
				m.prepare_hero(id,k%4,mask)
				layers[m.accent_texture()] = true
			switch_us += Time.get_ticks_usec()-start
			assert(m.generated_frames==warm and layers.size()==4 and layers.has(null))
			var marks := {}
			for layer in layers:
				if layer:
					var stamp: Image = layer.get_image()
					assert(stamp.get_used_rect().has_area())
					marks[hash(stamp.get_data())] = true
			assert(marks.size()==3)
			for prefix in ["","training_"]:
				for action in Motion.HERO_CLIPS:
					var clip: String = prefix+action
					var frames := {}
					assert(m.get_frame_count(clip)==Motion.CLIPS[action][0])
					for i in m.get_frame_count(clip):
						var img := m.get_frame_texture(clip,i).get_image()
						var rect := img.get_used_rect()
						assert(rect.has_area() and m.head_pose(clip,i).is_finite())
						if rect.position.x<1 or rect.position.y<1 or rect.end.x>=img.get_width() or rect.end.y>=img.get_height():
							print("Margin ",id," ",mask," ",clip," ",i," ",rect)
							clipped += 1
						var key := hash(img.get_data())
						frames[key] = true
						if action=="idle" and i==0: unique[key] = true
						total += 1
					if action=="signature": assert(frames.size()==14)
	print("B frames=",total," distinct outfits=",unique.size()," clipped=",clipped," switch_us=",switch_us)
	assert(clipped==0 and total==404*Style.NAMES.size() and unique.size()==4*Style.NAMES.size())
	court._start(736)
	assert(court.hero_look()==Style.Look.NEAT and m.look==0)
	court.queue_free()
	await process_frame
	print("PASS: hero_art (",Style.NAMES.size()," heroes, 2 masks, 2 costumes, 9 clips)")
	quit()
