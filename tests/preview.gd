extends SceneTree

var scene

func _initialize() -> void:
	call_deferred("run")

func snap(label: String) -> void:
	await process_frame
	scene.queue_redraw()
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	assert(picture != null)
	picture.save_png(ProjectSettings.globalize_path("res://build/"+label+".png"))

func run() -> void:
	scene = load("res://court.tscn").instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.sound.muted = false
	scene.best = 0
	scene.persist = false
	scene.clock = 0.33
	await process_frame
	await snap("title")
	var seed_id:=2
	scene._start(seed_id)
	scene.sound.muted=true
	var got:={}
	for frame in 11500:
		if scene.mode==scene.Mode.TALENT:
			if not got.has("talent"):
				await snap("talent")
				got.talent=true
			var pick=0
			for id in [0,10,1,3,7]:
				if scene.game.options.has(id):
					pick=scene.game.options.find(id)
					break
			scene._activate("pick"+str(pick))
		if scene.mode==scene.Mode.SHOP:
			scene._process(1.1)
			if scene.game.stage==0:
				await snap("shop")
				for id in [2,0]: scene._activate("buy"+str(id))
			else:
				for id in [3,4,5,0,2,7]: scene._activate("buy"+str(id))
				await snap("shop2")
			scene._activate("stats")
			await snap("stats"+str(scene.game.stage))
			scene._activate("action")
			scene._activate("next")
		if scene.mode!=scene.Mode.PLAY: break
		var t:float=scene.game.elapsed*0.78+seed_id
		var goal:=Vector2(640+390*sin(t),360+190*cos(t))
		scene.clock=frame/60.0
		scene._tick(1.0/60,scene.game.player.direction_to(goal),false)
		if scene.mode==scene.Mode.PLAY: scene.notice_time=maxf(0,scene.notice_time-1.0/60)
		if scene.game.stage==0 and scene.game.elapsed>10 and not got.has("early") and scene.mode==scene.Mode.PLAY:
			await snap("early")
			scene._activate("pause")
			await snap("pause")
			scene._activate("pause")
			got.early=true
		if scene.game.stage==2 and scene.game.elapsed>45.1 and scene.game.elapsed<49.2 and frame%5==0 and scene.mode==scene.Mode.PLAY and OS.get_cmdline_user_args().has("clip"):
			await process_frame
			scene.queue_redraw()
			await RenderingServer.frame_post_draw
			var img:=root.get_texture().get_image()
			img.resize(768,432,Image.INTERPOLATE_BILINEAR)
			img.save_png("res://tools/clip%05d.png"%frame)
		var key:="stage"+str(scene.game.stage)
		if scene.game.elapsed>47 and not got.has(key) and scene.mode==scene.Mode.PLAY:
			await snap(key)
			if scene.game.stage==2: await snap("gameplay")
			got[key]=true
	print("preview mode ",scene.mode," stage ",scene.game.stage, " frames ",got)
	scene._process(1.1)
	await snap("result")
	quit()
