extends SceneTree
const G = preload("res://scripts/match.gd")
const K = G.Kind
var scene

func _initialize() -> void:
	call_deferred("run")

func snap(label:String) -> void:
	scene.queue_redraw()
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	assert(img!=null and img.save_png("res://build/foes-"+label+".png")==OK)

func run() -> void:
	scene=load("res://court.tscn").instantiate()
	root.add_child(scene)
	scene.set_physics_process(false)
	scene.persist=false
	scene.sound.muted=true
	scene._start(2)
	var g:G=scene.game
	g.stage=1
	g.elapsed=21.3
	for i in 8:
		g._spawn(i+4)
		var e:G.Chick=g.enemies.back()
		e.pos=Vector2([178,446,861,1100][i%4],223 if i<4 else 495)
		e.aim=e.pos.direction_to(g.player)
		if e.kind==K.NINJA: e.rush=0.76
		if e.kind==K.MAGNET: e.stolen=3
		if e.kind==K.BOMB: e.rush=0.72
		if e.kind==K.MEDIC: g._heal_allies(e)
		if e.kind==K.SHOOTER: g.lobs.append({"age":0.46,"p":e.pos,"end":Vector2(746,365)})
	g._rally()
	await process_frame
	await snap("lineup")
	g.enemies[4].cloak=0.3
	g._damage(g.enemies[3],0,0,100)
	g._damage(g.enemies[0],0)
	g._damage(g.enemies[5],0,0,100)
	await snap("split")
	scene._start(2)
	g=scene.game
	g.stage=2
	g._prepare_waves()
	g.hp=5
	g.invincible=100
	for i in 1800:
		if not g.options.is_empty(): g.choose(0)
		g.step(1.0/60,Vector2(cos(g.elapsed*0.8),sin(g.elapsed*0.8)),false)
		scene._age_fx(1.0/60)
		if i%300==0: await process_frame
	await snap("crowd")
	print("PASS: lineup, split, 30s wave rendering")
	quit()
