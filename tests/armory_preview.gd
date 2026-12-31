extends SceneTree

# Synthetic full inventory. See recipes.gd for runs with natural income.
var scene
func _initialize() -> void:
	call_deferred("run")

func snap(label:String) -> void:
	await process_frame
	scene.queue_redraw()
	await RenderingServer.frame_post_draw
	var im:=root.get_texture().get_image()
	assert(im.save_png("res://build/armory-"+label+".png")==OK)

func run() -> void:
	scene=load("res://court.tscn").instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.set_process(false)
	scene.persist=false
	scene.sound.muted=true
	var batches:=[[0,1,2,3],[10,11,12],[13,16,17],[20,21],[14,15,18],[19,22,25]]
	for index in batches.size():
		scene._start(5)
		scene.game._finish()
		scene._tick(1.0/60,Vector2.ZERO,false)
		scene._process(2.0)
		var game=scene.game
		game.money=1500
		for id in batches[index]:
			if id in game.ACCESSORY_IDS:
				scene._activate("buy"+str(id))
				continue
			while game.gear[id]<3:
				var previous:int=game.gear[id]
				scene._activate("buy"+str(id))
				assert(game.gear[id]>previous)
			if not game.Catalog.RECIPES.has(id): continue
			var mat:int=game.Catalog.RECIPES[id][0]
			scene._activate("buy"+str(mat))
			assert(scene.recipe_id==id)
			scene._activate(scene._button_at(scene.EVOLVE.get_center()))
			assert(scene.confirm_evolution)
			scene._activate(scene._button_at(scene.EVOLVE_OK.get_center()))
			assert(game.evolved.has(id))
			scene._process(1.15)
			await snap("fuse"+str(id))
			scene._process(0.6)
		if index==0:
			scene._activate("stats")
			await snap("full")
			scene._activate("action")
		scene._activate("next")
		for i in 15:
			game._spawn(2)
			game.enemies.back().pos=game.player+Vector2.from_angle(TAU*i/15)*float(70+i*14)
		for i in 30:
			scene._tick(1.0/60,Vector2.RIGHT,false)
			if i==7: await snap("set"+str(index))
		print("Rendered ",index," evolved=",game.evolved)
	print("PASS: all evolution animations, 4+4 panel, weapon batches")
	quit()
