extends SceneTree

const Court := preload("res://court.tscn")
var c

func _initialize() -> void:
	call_deferred("run")

func snap(name: String) -> Image:
	await process_frame
	if c.mode == c.Mode.PAUSE: c._activate("pause")
	c.queue_redraw()
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	assert(img.get_size()==Vector2i(1280,720))
	assert(img.save_png("res://build/v170-"+name+".png")==OK)
	return img

func run() -> void:
	c = Court.instantiate()
	c.persist = false
	root.add_child(c)
	c.sound.muted = true
	c.set_process(false)
	c.set_physics_process(false)
	c.clock = 1.2
	c.profile.achievements["first_stage"] = true
	c.profile.feathers=25
	c.profile.enforce_locks=true
	await snap("title")
	for i in 3:
		assert(c._button_at([c.TITLE_CODEX,c.TITLE_ACHIEVE,c.TITLE_UNLOCK][i].get_center())=="codex"+str(i))
		c._activate("codex"+str(i))
		c.profile.enforce_locks=true
		await snap(["gear","medals","unlock"][i])
		if i<2:
			c._activate("codex_prev")
			assert(c.codex_page==c._pages()-1)
			await snap("last"+str(i))
			c._activate("codex_next")
			assert(c.codex_page==0)
		c._activate("codex_close")
	c._start(42)
	var g = c.game
	g.hp = 12
	g.money = 1234
	g.score = 5678
	g.elapsed = 7
	g.player = g.WORLD_CENTER + Vector2(250,100)
	c.cam_pos = c._target_cam()
	g.hype.has_spot = false
	g.special.available = false
	g._hurt(5)
	var hit := await snap("flash")
	c._process(0.35)
	assert(c.flash==0)
	var normal := await snap("clear")
	for p in [Vector2i(4,420),Vector2i(1275,420)]:
		assert(hit.get_pixelv(p).g<normal.get_pixelv(p).g)
	for i in 12:
		var drop = g.Kernel.new()
		drop.pos = g.player+Vector2.from_angle(i*TAU/12)*Vector2(620,295)
		drop.amount = 3
		g.drops.append(drop)
	g.special.supplies.append({"kind":0,"pos":g.player,"left":1.0})
	g.special.step(g,1.0/60)
	assert(g.money==1258 and g.drops.is_empty() and g.special.flights.size()==12)
	g.special.step(g,0.2)
	await snap("magnet")
	g.special.step(g,1.6)
	assert(g.special.flights.is_empty() and g.money==1258)
	g.score=236
	g.peak_combo=32
	g.elite_kills=7
	g.earned=371
	g.events.combat_time=216.0
	g.hp=0
	c._tick(1.0/60,Vector2.ZERO,false)
	c.transition=0
	assert(c.mode==c.Mode.LOST and c.RETURN.get_center().x==640)
	assert(c._button_at(c.RETURN.get_center())=="action" and c._button_at(c.HOME.get_center())=="back")
	assert(c._button_at(c.Locker.CHANGE.get_center())=="change")
	await snap("lost")
	c._activate(c._button_at(c.DETAILS.get_center()))
	await snap("details")
	c._activate("details")
	c.mode=c.Mode.WON
	g.stage=24
	g.hp=90
	g.won=true
	g.stage_outcome=&"kill"
	await snap("won")
	for i in 9:
		c._start(41,i)
		g = c.game
		g.elapsed=5
		g.hype.has_spot=false
		g.special.available=true
		g.special.point=g.WORLD_CENTER+Vector2(180,0)
		g.player=g.special.point+Vector2(-60,0)
		c.cam_pos=c._target_cam()
		if i==0:
			for j in 3:
				g.special.supplies.append({"kind":j,"pos":g.player+Vector2(-385+j*350,158),"left":13.0})
			g.special.hold=0.85
			await snap("hoop")
		g.special.step(g,2.0)
		assert(g.special.performing)
		g.special.perform(g,0.72)
		await snap("act"+str(i))
	print("PASS: stage_preview")
	quit()
