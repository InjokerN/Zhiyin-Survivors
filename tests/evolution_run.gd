extends SceneTree

# Exercise the real shop hitboxes, earnings, signal handlers and victory screen.
# Add "-- capture" with a rendering driver to save the milestone screenshots.
var court
var capture := false
var seen_evolved_hit := false
var thunder:=false

func _initialize() -> void:
	call_deferred("run")

func snap(label:String) -> void:
	if not capture: return
	await process_frame
	court.queue_redraw()
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	assert(image!=null and image.save_png("res://build/armory-"+("thunder-" if thunder else "gold-")+label+".png")==OK)

func click(rect:Rect2, expected:String) -> void:
	var action:String=court._button_at(rect.get_center())
	assert(action==expected, "Expected %s, got %s"%[expected, action])
	court._activate(action)

const RouteBot = preload("res://tests/recipes.gd")

func _bot_steer(g, seed_id: int) -> Array:
	var cmd := RouteBot._bot_steer(g,seed_id)
	var pose:bool = g.bounty.active_kind==g.bounty.Kind.POSE and not g.bounty.completed and g.hype.pose_cd<=0
	if g.special.available and g.elapsed<7 and g.dash_left<=0:
		cmd[0] = g.player.direction_to(g.special.point) if g.special.hold<=0 else Vector2.ZERO
		cmd[1] = false
	cmd.append(pose)
	return cmd

func run() -> void:
	capture=OS.get_cmdline_user_args().has("capture")
	thunder=OS.get_cmdline_user_args().has("thunder")
	var w:=2 if thunder else 0
	var a:=5 if thunder else 6
	court=load("res://court.tscn").instantiate()
	root.add_child(court)
	court.set_physics_process(false)
	court.set_process(false)
	court.persist=false
	court.sound.muted=true
	court.best=0
	var seed_id:=449
	court._start(seed_id)
	var g=court.game
	var captured_action:=false
	var shops:=0
	var tested_pages:=false
	var fused_done:=false
	var cleared_act1:=false
	for frame in 18000:
		if court.mode==court.Mode.TALENT:
			var pick:=0
			for id in [0,1,5,3,4,6]:
				if g.options.has(id):
					pick=g.options.find(id)
					break
			court._activate("pick"+str(pick))
			continue
		if court.mode==court.Mode.RELIC:
			court._process(1.2)
			court._activate("relic0")
			continue
		if court.mode==court.Mode.SHOP:
			court._process(1.2)
			shops+=1
			print("Shop ",shops," stage=",g.stage+1," earned=",g.stage_earned," balance=",g.money," hp=",g.hp)
			if g.stage == 4:
				cleared_act1 = true
				break
			if not tested_pages:
				tested_pages = true
				assert(not g.can_evolve(w))
				await snap("shop")
				assert(g.shop.offers.size() == 8)
				click(court.lock_rect(0), "lock0")
				assert(bool(g.shop.offers[0].locked))
				var save_m: int = g.money
				g.money = maxi(g.money, g.shop.reroll_cost(g.stage))
				click(court.SHOP_REROLL, "reroll")
				g.money = save_m
				click(court.lock_rect(0), "lock0")
			if not fused_done:
				while g.gear[w] < 3 and g.unavailable(w) == "":
					court._activate("buy"+str(w))
				if g.gear[a] == 0 and g.unavailable(a) == "":
					court._activate("buy"+str(a))
				if g.can_evolve(w):
					var balance:int=g.money
					court._process(2.0)
					await snap("ready")
					var w_idx := 0
					for wid in g.WEAPON_IDS:
						if g.gear[wid] <= 0: continue
						if wid == w: break
						w_idx += 1
					click(court.owned_weapon_rect(w_idx),"evolve_w"+str(w))
					await snap("confirm")
					assert(court._button_at(court.NEXT.get_center())=="")
					click(court.EVOLVE_CANCEL,"cancel")
					assert(not g.evolved.has(w) and g.can_evolve(w))
					click(court.owned_weapon_rect(w_idx),"evolve_w"+str(w))
					click(court.EVOLVE_OK,"fuse")
					assert(g.evolved.has(w) and g.money==balance)
					assert(court._button_at(court.NEXT.get_center())=="")
					court._activate("next")
					assert(g.shopping)
					court._process(1.16)
					await snap("fusion")
					court._process(0.5)
					assert(g.gear[a]==0)
					assert(court._button_at(court.owned_weapon_rect(w_idx).get_center())=="")
					await snap("evolved")
					fused_done = true
			if fused_done:
				for id in ([g.Item.KEVLAR_VEST,1,0,0,4] if thunder else [g.Item.KEVLAR_VEST,g.Item.SHIN_GUARD,4,3]):
					if g.unavailable(id)=="": court._activate("buy"+str(id))
			click(court.NEXT,"next")
		if court.mode!=court.Mode.PLAY: break
		var cmd := _bot_steer(g, seed_id)
		court.clock=frame/60.0
		court._tick(1.0/60,cmd[0],cmd[1],cmd[2])
		court.notice_time=maxf(0,court.notice_time-1.0/60)
		if g.evolved.has(w):
			for spark in court.sparks:
				if spark.get("golden",false): seen_evolved_hit=true
			var lightning:bool=thunder and g.effects.any(func(f):return f.kind=="bolt")
			if lightning: seen_evolved_hit=true
			if not captured_action and (lightning or g.shots.any(func(b): return b.golden and not b.hit.is_empty())):
				await snap("action")
				captured_action=true
	court._process(1.2)
	print("Result: shops=",shops," cleared_act1=",cleared_act1," outcome=",g.stage_outcome," stage=",g.stage," score=",g.score," hp=",g.hp," evolved hits=",seen_evolved_hit)
	assert(cleared_act1 and g.stage_outcome in [&"kill", &"survive"] and g.evolved.has(w) and seen_evolved_hit and captured_action)
	await snap("result")
	court._start(seed_id)
	assert(court.game.evolved.is_empty() and court.game.gear[0]==1 and court.game.gear[6]==0)
	print("PASS: natural income, shop, cancellation, fusion, bound ingredient, evolved combat, act1 boss and restart")
	quit()
