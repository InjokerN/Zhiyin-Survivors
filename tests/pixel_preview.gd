extends SceneTree

const Court := preload("res://court.tscn")
const Game := preload("res://scripts/match.gd")
var c

func _initialize() -> void:
	call_deferred("run")

func snap(label:String) -> Image:
	await process_frame
	if c.mode==c.Mode.PAUSE and label!="pause": c._activate("pause")
	c.queue_redraw()
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	assert(img.get_size()==Vector2i(1280,720))
	if not label.is_empty():
		assert(img.save_png("res://build/v113-"+label+".png")==OK)
	return img

func scene(hero:int) -> void:
	c._start(113,hero)
	c.transition = 0
	var g:Game = c.game
	g.special.available = false
	g.hype.has_spot = false
	g.elapsed = 6.3
	g.money = 48
	g.score = 26
	g.level = 3
	g.xp = 54
	g.gear[3] = 2
	g.gear[1] = 1
	c.cam_pos = c._target_cam()
	for i in 13:
		g._spawn([0,1,3,4,2,0,1,2,0,5,4,1,0][i])
		var e:Game.Chick = g.enemies.back()
		e.pos = g.player + Vector2.from_angle(i*TAU/13+0.29)*Vector2(182+i%4*84,142+i%3*49)
		if i==12: e.pos += Vector2(176,-16)
		if i==4: e.pos += Vector2(-90,5)
		if i==3: e.pos += Vector2(46,-40)
		if i%3==1: e.life = maxi(1,e.max_life/2)
	if hero==0: g._fire(0,g.player+Vector2(108,-39),Vector2.RIGHT)
	g._fire(g.ENEMY_PEA_ID,g.player-Vector2(215,81),Vector2.RIGHT)
	c._on_impact(g.enemies[0].pos,0,128,true,false)
	c.sparks.back().life = 0.48
	c.sparks.back().angle = 1.4
	g._fx("ring",g.enemies[0].pos,g.enemies[0].pos,86,"ff9327",0.4)

func run() -> void:
	c = Court.instantiate()
	c.persist = false
	root.add_child(c)
	c.sound.muted = true
	c.set_physics_process(false)
	c.set_process(false)
	c.clock = 1.2
	c._activate("style_toggle")
	await snap("title")
	c._activate("settings")
	await snap("settings")
	c._activate("settings_close")
	c._locker()
	c.locker.choose(9,0.0)
	await snap("locker")
	c._activate("style_toggle")
	scene(0)
	var orig := await snap("original")
	c._activate("style_toggle")
	var pixel := await snap("standard")
	c.profile.pixel_size = 0
	var fine := await snap("fine")
	c.profile.pixel_size = 2
	var coarse := await snap("retro")
	c.profile.retro_color = false
	var plain := await snap("plain")
	c._activate("style_toggle")
	var restored := await snap("")
	assert(orig.get_data()==restored.get_data())
	assert(orig.get_data()!=pixel.get_data() and pixel.get_data()!=fine.get_data())
	assert(coarse.get_data()!=fine.get_data() and coarse.get_data()!=plain.get_data())
	c._activate("style_toggle")
	c.profile.pixel_size = 1
	c.profile.retro_color = true
	scene(9)
	await snap("rose")
	c.mode = c.Mode.PAUSE
	await snap("pause")
	c.mode = c.Mode.PLAY
	for hero in 10:
		scene(hero)
		c.cam_pos += Vector2(17.5,23.8)
		c.game.stage = 4+(hero%5)*5
		c.game._enter_guard()
		await snap("")
		assert(c.pixel_stage.motion==c.motion and not c.pixel_stage.bars.is_empty())
		assert(c.pixel_stage.words.any(func(label):return label[0]=="128!"))
		if hero==3:
			var ai = c.game.guard
			ai.phase = c.Phase.DASH
			ai.attack = &"blackout"
			ai.target = c.game.player
			ai.radius = 90
			await snap("blackout")
			assert(c.pixel_stage.bars.is_empty())
	c.mode = c.Mode.SHOP
	c.sweep_time = 0.5
	await snap("")
	scene(9)
	c.game.money = 153
	c.game._finish()
	c.game.relic_options.clear()
	c.mode = c.Mode.SHOP
	c.sweep_time = 0.0
	c.notice_time = 0.0
	await snap("shop")
	c.mode = c.Mode.PLAY
	c.game.next_stage()
	for i in 24:
		if i%3==0: c._activate("style_toggle")
		c.game.step(1.0/60.0,Vector2.RIGHT,false)
		c.cam_pos = c._target_cam()
		await process_frame
		c.queue_redraw()
		await RenderingServer.frame_post_draw
		assert(c.pixel_stage.display.visible==c.profile.pixel_mode)
		assert(c.pixel_stage.labels.visible==c.profile.pixel_mode)
		assert(c.pixel_stage.viewport.render_target_update_mode==(SubViewport.UPDATE_ALWAYS if c.profile.pixel_mode else SubViewport.UPDATE_DISABLED))
	assert(c.game.elapsed>0.3)
	print("PASS: pixel preview")
	quit()

