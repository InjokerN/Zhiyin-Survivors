extends SceneTree

# Deterministic scene fixtures. All damage goes through the regular Match implementation.
var court
var game

func _initialize():
	call_deferred("run")

func snap(label:String):
	await process_frame
	court.queue_redraw()
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	img.save_png("res://build/"+label+".png")
	return img

func press_pick(id:int):
	assert(game.learn_talent(id))
	court.notice_time=0
	game.invincible=0

func target(kind:int, p:Vector2):
	game._spawn(kind)
	var e=game.enemies.back()
	e.pos=p
	return e

func run():
	court=load("res://court.tscn").instantiate()
	root.add_child(court)
	court.persist=false
	court.sound.muted=true
	court.set_physics_process(false)
	court._start(2026)
	game=court.game
	var noncrit_kills:=0
	var noncrit_survive:=0
	var crits:=0
	for i in 1000:
		var e=target(i%2,Vector2(300,300))
		game._damage(e,0)
		assert(court.sparks.size()==1)
		var f=court.sparks[0]
		assert(f.label==("20!" if f.crit else "10"))
		assert(e.life==maxi(0,e.max_life-(20 if f.crit else 10)))
		if f.crit: crits+=1
		elif f.dead: noncrit_kills+=1
		else: noncrit_survive+=1
		court.sparks.clear()
		game.enemies.clear()
	print("1000 first hits normal KO=",noncrit_kills," normal surviving=",noncrit_survive," crit=",crits," missing labels=0")
	court._start(2026)
	game=court.game
	game.elapsed=12.5
	game.cds[0]=0
	var strip:Image
	for i in 3:
		if i>0: press_pick(9)
		assert(game.scale_factor()==1+i*0.25)
		var sample:Image=await snap("size-"+str(i))
		if i==0: strip=Image.create_empty(720,200,false,sample.get_format())
		strip.blit_rect(sample,Rect2i(520,235,240,200),Vector2i(i*240,0))
	strip.save_png("res://build/growth.png")
	# Reroll a single target-agnostic test stream until the next hit matches each desired class.
	for row in [[0,false,game.player+Vector2(-316,-70),false],[2,true,game.player+Vector2(239,-65),false],[1,false,game.player+Vector2(-255,154),true],[0,true,game.player+Vector2(338,140),true]]:
		var e=target(row[0],row[2])
		e.defense=0
		if row[3]: e.life = 20 if row[1] else 10
		while true:
			var before=game.rng.state
			if (game.rng.randf()<game.crit_rate())==row[1]:
				game.rng.state=before
				break
		game._damage(e,0)
	assert(court.sparks.size()==4)
	assert(court.sparks[0].label=="10" and not court.sparks[0].dead)
	assert(court.sparks[1].label=="20!" and not court.sparks[1].dead)
	assert(court.sparks[2].label=="10" and court.sparks[2].dead)
	assert(court.sparks[3].label=="20!" and court.sparks[3].dead)
	court._age_fx(0.11)
	await snap("feedback")
	court._on_impact(Vector2(460,225),0,24,true,true)
	court._on_impact(Vector2(460,225),0,12,false,false)
	assert(court.sparks[4].anchor!=court.sparks[5].anchor)
	court._collect(2)
	assert(court.sparks[6].label=="+2" and not court.sparks[6].crit)
	court._age_fx(0.66)
	assert(court.sparks.size()==0)
	# Shop -> choose -> combat -> pause, including attire and modifiers.
	game.shopping=true
	game.money=120
	court.mode=court.Mode.SHOP
	for id in [4,5,1,3]: court._activate("buy"+str(id))
	court._activate("next")
	assert(court.motion.outfit==3)
	press_pick(6)
	press_pick(1)
	game.elapsed=9.25
	game.cds.fill(0.0)
	game._fire(0,game.player+Vector2(134,-49),Vector2.RIGHT)
	target(2,game.player+Vector2(246,-67))
	await snap("gear-growth")
	court._activate("pause")
	await snap("audit-stats")
	assert(court.game.crit_rate()==0.35 and court.game.hit_damage(0,true)==30)
	print("PASS: signal text, normal/crit lethal and surviving, pickups, stacked damage, growth, gear, stats")
	quit()
