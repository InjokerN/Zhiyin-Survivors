extends SceneTree

const Court = preload("res://court.tscn")
const Game = preload("res://scripts/match.gd")
const K = Game.Kind
var c

func _initialize() -> void:
	call_deferred("run")

func snap(label:String) -> void:
	await process_frame
	if c.mode==c.Mode.PAUSE: c._activate("pause")
	c.queue_redraw()
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("res://build/v110-"+label+".png")==OK)

func run() -> void:
	c = Court.instantiate()
	c.persist = false
	root.add_child(c)
	c.sound.muted = true
	c.set_process(false)
	c.set_physics_process(false)
	c._start(110,4)
	var g:Game=c.game
	c.transition=0
	c.cam_pos=c._target_cam()
	g.stage=19
	g.elapsed=4
	g.special.available=false
	g.hype.has_spot=false
	g.props.items.clear()
	g.events.start(g,&"checkin")
	g.events.step(g,0.01)
	g.events.zones[0].p=g.player+Vector2(170,-10)
	for i in 12:
		g._spawn(K.WEAVER+i)
		var e = g.enemies.back()
		e.pos = g.player+Vector2(-490+(i%6)*186, -142 if i<6 else 182)
		e.aim=e.pos.direction_to(g.player)
		if e.kind in [K.SCISSORS,K.GONG,K.MINE,K.SKIPPER]:
			if e.kind==K.MINE: e.aim=e.pos+Vector2(90,-86)
			e.rush=0.48
	await snap("tour")
	g.events.clear_stage(g)
	g.gear[165]=3
	g.gear[170]=1
	g.gear[175]=2
	for i in range(183,214): g.gear[i]=1
	g.money=366
	g._finish()
	g.relic_options.clear()
	c.mode=c.Mode.SHOP
	c.sweep_time=0
	c.notice_time=0
	for i in 8: g.shop.offers[i]=g.shop._make_offer(g,166+i,2)
	await snap("shop")
	print("PASS: tour_preview")
	quit()
