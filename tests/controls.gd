extends SceneTree

var court

func _initialize() -> void:
	call_deferred("test")

func key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap(code: Key) -> void:
	key(code,true)
	key(code,false)

func test() -> void:
	court = load("res://court.tscn").instantiate()
	root.add_child(court)
	court.persist = false
	court.sound.muted = true
	await process_frame
	assert(court._button_at(court.START.get_center()) == "action")
	tap(KEY_ENTER)
	assert(court.mode == court.Mode.LOCKER)
	tap(KEY_ENTER)
	assert(court.mode == court.Mode.PLAY)
	key(KEY_W,true)
	await physics_frame
	await physics_frame
	key(KEY_W,false)
	assert(court.game.player.y < 860)
	key(KEY_RIGHT,true)
	tap(KEY_SPACE)
	await physics_frame
	await physics_frame
	key(KEY_RIGHT,false)
	assert(court.game.dash_cd > 0 and court.game.player.x > 1450)
	tap(KEY_ESCAPE)
	assert(court.mode == court.Mode.PAUSE)
	assert(court._button_at(court.HOME.get_center())=="back")
	assert(court._button_at(court.RETURN.get_center())=="action")
	assert(court._button_at(court.TRAIT_NEXT.get_center())=="")
	court.game.ranks.fill(1)
	assert(court._trait_pages()==ceili(float(court.game.TRAITS.size())/court.PER_PAGE))
	court._activate(court._button_at(court.TRAIT_NEXT.get_center()))
	assert(court.trait_page==1)
	court._activate(court._button_at(court.TRAIT_BACK.get_center()))
	assert(court.trait_page==0)
	court.game.ranks.fill(0)
	var frozen: float = court.game.elapsed
	await physics_frame
	assert(frozen == court.game.elapsed)
	tap(KEY_P)
	assert(court.mode == court.Mode.PLAY)
	court.game.hp = 1
	court.game.invincible = 0.0
	court.game.enemies[0].pos = court.game.player
	court._tick(1.0/60,Vector2.ZERO,false)
	assert(court.mode == court.Mode.LOST)
	court._activate(court._button_at(court.DETAILS.get_center()))
	assert(court.result_details)
	tap(KEY_ESCAPE)
	assert(not court.result_details and court.mode==court.Mode.LOST)
	court.transition = 0
	tap(KEY_R)
	assert(court.mode == court.Mode.PLAY and court.game.hp == 100 and court.game.score == 0)
	court.game.xp=12
	court._tick(1.0/60,Vector2.ZERO,false)
	assert(court.mode==court.Mode.TALENT and court.game.options.size()==3)
	frozen=court.game.elapsed
	var pos: Vector2=court.game.enemies[0].pos
	key(KEY_D,true)
	tap(KEY_SPACE)
	await physics_frame
	await physics_frame
	key(KEY_D,false)
	assert(court.game.elapsed==frozen and court.game.enemies[0].pos==pos)
	var choice: int =court.game.options[1]
	tap(KEY_2)
	assert(court.game.ranks[choice]==0 and court.game.growth[choice]==court.game.STATS[choice][1] and court.game.invincible>0)
	# Keep the lock-and-purchase fixture independent of the two items bought below.
	court.game.shop.rng.seed=5656
	var last_stage: int = court.game.StageCfg.last_stage()
	for stage in 3:
		if stage == 2:
			court.game.stage = last_stage
			court.game._prepare_waves()
		court.game.elapsed = court.game.StageCfg.boss_entry_time(last_stage) + 1.0 if stage==2 else court.game.StageCfg.stage_duration(stage) - 0.005
		court.game.spawn_index=court.game.spawn_times.size()
		court._tick(1.0/60,Vector2.ZERO,false)
		if stage==2:
			assert(court.game.guard and not court.game.won and court.sweep_time==0)
			court.game.invincible=30
			for frame in 900:
				if court.mode==court.Mode.TALENT: court._activate("pick0")
				if court.game.won: break
				if frame%10==0 and not court.game.boss_defeated: court.game._damage(court.game.boss,0,0,10000)
				court._tick(1.0/60,Vector2.ZERO,false)
			assert(court.game.stage_outcome==&"kill")
		assert(court.sweep_time>0)
		court._process(1.2)
		if stage==2: break
		assert(court.mode==court.Mode.SHOP and court.game.stage==stage)
		court.game.money=160
		if stage==0:
			var slot := 1 if int(court.game.shop.offers[0].id) == 2 else 0
			var lock_act: String = court._button_at(court.lock_rect(slot).get_center())
			assert(lock_act == "lock"+str(slot))
			assert(int(court.game.shop.offers[slot].id) not in [2,5])
			court._activate(lock_act)
			assert(bool(court.game.shop.offers[slot].locked))
			var locked_id: int = int(court.game.shop.offers[slot].id)
			var reroll_act: String = court._button_at(court.SHOP_REROLL.get_center())
			assert(reroll_act == "reroll")
			court._activate(reroll_act)
			assert(int(court.game.shop.offers[slot].id) == locked_id)
			court._activate(court._button_at(court.offer_rect(slot).get_center()))
			assert(bool(court.game.shop.offers[slot].sold))
			court._activate("buy2")
			assert(court.game.gear[2]==1)
			court._activate("sell2")
			assert(court.game.gear[2]==1)
			court._activate("sell2")
			assert(court.game.gear[2]==0)
			court._activate("buy5")
		court._activate("next")
		assert(court.mode==court.Mode.PLAY and court.game.gear[5]==1)
	assert(court.mode==court.Mode.WON)
	court._activate(court._button_at(court.DETAILS.get_center()))
	assert(court.result_details)
	court._activate(court._button_at(court.DETAILS.get_center()))
	assert(not court.result_details)
	court._activate("back")
	assert(court.mode==court.Mode.TITLE)
	tap(KEY_M)
	assert(not court.sound.muted)
	assert(court.sound.clips.has("critical"))
	court._on_impact(Vector2(400,240),0,24,true,true)
	assert(court.sound.voices[1].stream==court.sound.clips["critical"])
	await create_timer(0.55).timeout
	court.queue_free()
	await process_frame
	await process_frame
	court = load("res://court.tscn").instantiate()
	court.persist=false
	court.config_path="user://ui-controls-unused.cfg"
	root.add_child(court)
	# The second fixture only tests inventory and exits immediately.
	court.sound.muted=true
	court._start(909)
	court.game.shopping=true
	court.mode=court.Mode.SHOP
	court.game.money=100
	for id in court.game.ACCESSORY_IDS: court.game.gear[id]=1
	for page_i in ceili(float(court.game.ACCESSORY_IDS.size()) / 45.0):
		court.shop_acc_page = page_i
		var s := page_i * 45
		var e := mini(s + 45, court.game.ACCESSORY_IDS.size())
		for i in range(s, e):
			var slot: Rect2 = court.owned_acc_rect(i - s)
			assert(slot.end.y <= 674 and court._button_at(slot.get_center()) == "sell" + str(court.game.ACCESSORY_IDS[i]))
	court.shop_acc_page = 0
	var action: String=court._button_at(court.owned_acc_rect(2).get_center())
	court._activate(action)
	assert(court.game.gear[6]==1 and court.notice.contains("返 12"))
	court._activate(action)
	assert(court.game.gear[6]==0 and court.game.money==112)
	for size in [16,17]:
		for id in court.game.ACCESSORY_IDS:
			var info: String = court.game.ITEM_INFO[id]
			var lines: PackedStringArray = court._wrap(info,282,size)
			var context: String = "%s / %d px：%s" % [court.game.NAMES[id],size,str(lines)]
			assert(lines.size()<=2,context)
			assert("".join(lines).replace(" ","").replace("　","")==info.replace(" ","").replace("　",""),context)
			for line in lines:
				assert(court.font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x<=282,context)
				assert(not line.begins_with("）") and not line.ends_with("−"),context)
	court.queue_free()
	await process_frame
	print("OK: controls, dash, pause, resume, defeat, restart, upgrade freeze, shop, sale, loadout, victory, mute, critical audio")
	quit()
