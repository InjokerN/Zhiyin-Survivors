extends SceneTree
const G = preload("res://scripts/match.gd")
const Guard = G.Guard
const P = Guard.Phase
const DT := 1.0/60
var checks := 0
var failed := 0
var court
var capture := false

func check(ok:bool, label:String) -> void:
	checks+=1
	if not ok:
		failed+=1
		push_error(label)

func setup(g:G, at:=-1.0) -> void:
	g.stage=4
	g._prepare_waves()
	g.spawn_index=g.spawn_queue.size()
	g.cds.fill(300)
	var entry: float = g.StageCfg.boss_entry_time(g.stage) if at < 0.0 else at
	g.elapsed=entry-0.01
	g.step(DT,Vector2.ZERO,false)

func exercise() -> void:
	var g:=G.new(5)
	setup(g)
	var b:=g.boss
	var ai:=g.guard
	check(b!=null and ai.phase==P.ENTRY and b.pos.distance_to(g.player)>300,"entrance")
	g._damage(b,0,0,500)
	check(b.life==b.max_life and not g.boss_defeated,"entry protection")
	ai.advance(g,b,1.4)
	var mark:=ai.target
	g.player.y+=120
	ai.advance(g,b,0.4)
	check(ai.target==mark and ai.phase==P.AIM,"locked lane")
	g.invincible=200
	for cycle in 4:
		for i in 3:
			check(ai.phase==P.AIM and ai.charges==i,"consecutive charge")
			ai.advance(g,b,ai.left)
			check(ai.phase==P.DASH,"dash phase")
			var endpoint:=ai.target
			ai.advance(g,b,ai.left)
			check(b.pos.distance_to(endpoint)<0.01,"dash endpoint")
		if cycle<3:
			check(ai.phase==P.CALL and ai.marks.size()==4,"summon warning")
			ai.advance(g,b,ai.left)
		check(ai.phase==P.WINDUP and g.summon_count==4*mini(cycle+1,3),"summon count")
		ai.advance(g,b,ai.left)
		check(ai.phase==P.WAVE and ai.radius==0,"wave begins")
		ai.advance(g,b,ai.left)
		check(ai.phase==P.REST,"rest")
		ai.advance(g,b,ai.left)
	check(g.enemies.size()==13 and g.enemies[1].summoned,"call cap")
	g.invincible=0
	var add:=g.enemies[1]
	add.pos=g.player
	g._advance(add,DT)
	check(g.hp==g.max_hp(),"summon grace")
	g._damage(add,0,0,500)
	check(g.score==1 and g.xp==1,"summon reward")
	b.life=int(b.max_life*0.30)+1
	var pos:=b.pos
	g._damage(b,0,100)
	check(ai.angry and ai.hat_time>0 and b.pos==pos,"enrage and displacement immunity")
	ai.advance(g,b,0.1)
	var hat:=ai.hat_time
	g._damage(b,0)
	check(ai.hat_time==hat,"single enrage")
	g._damage(b,0,0,500)
	g._damage(b,0,0,500)
	var expected_drop: int = g.StageCfg.boss_drop_coins(g.stage) + 1 # score==2 also triggers score%2==0 corn drop
	check(g.score==2 and g.boss_defeated and g.drops.back().amount==expected_drop,"boss reward once")
	g.hp = 2
	g.step(DT,Vector2.ZERO,false)
	var kill_total: int = g.StageCfg.boss_kill_bonus(g.stage)
	check(g.shopping and not g.won and g.stage_outcome==&"kill" and g.hp==g.max_hp() and g.money==roundi((kill_total+g.StageCfg.clear_bonus(g.stage))*2.0/3) and g.enemies.is_empty(),"stage 5 early kill and shop")
	g=G.new(11)
	var last_dur: float = g.StageCfg.stage_duration(4)
	setup(g,last_dur-0.5)
	g.hp = 30
	for i in 45: g.step(DT,Vector2.ZERO,false)
	check(g.shopping and not g.won and not g.boss_defeated and g.stage_outcome==&"survive" and g.hp==55 and g.money==roundi(g.StageCfg.clear_bonus(g.stage)*2.0/3),"stage 5 survive and shop")
	g=G.new(13)
	setup(g,g.StageCfg.boss_entry_time(4))
	ai = g.guard
	b = g.boss
	ai.advance(g,b,Guard.INTRO+0.1)
	check(not ai.frenzied,"not frenzied early")
	ai.advance(g,b,Guard.FRENZY_AFTER)
	check(ai.frenzied,"frenzy after 15s no hit")
	g._damage(b,0)
	check(not ai.frenzied and ai.idle_hit==0.0,"hit clears frenzy")
	g.hype.in_spotlight=true
	ai.idle_hit=Guard.FRENZY_AFTER
	ai.advance(g,b,DT)
	check(not ai.frenzied and ai.idle_hit==0.0,"spotlight clears frenzy")
	while g.enemies.size()<g.Hype.MAX_ENEMIES-1: g._spawn(0)
	ai._call(g,b)
	check(ai.marks.size()==1,"only preview available summons")
	g._spawn(0)
	ai.advance(g,b,ai.left)
	check(g.enemies.size()==g.Hype.MAX_ENEMIES,"summon respects cap after warning")
	for dodge in [false,true]:
		g=G.new(45)
		setup(g)
		g.boss.pos=g.player+Vector2(92,0)
		g.guard._begin(g,P.WAVE,Guard.WAVE_TIME)
		g.invincible=0.6 if dodge else 0.0
		for i in 55: g.step(DT,Vector2.ZERO,false)
		check((g.hp==g.max_hp()) if dodge else (g.hp<g.max_hp()),"shockwave once or evade")

func snap(label:String) -> void:
	if not capture: return
	court.queue_redraw()
	await RenderingServer.frame_post_draw
	var img:=root.get_texture().get_image()
	check(img!=null and img.save_png("res://build/guard-"+label+".png")==OK,"capture "+label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	exercise()
	capture=OS.get_cmdline_user_args().has("capture")
	court=load("res://court.tscn").instantiate()
	var temp_dir := DirAccess.create_temp("zhiyin-guard-")
	if temp_dir == null:
		push_error("Cannot create isolated guard test directory")
		quit(1)
		return
	var path:=temp_dir.get_current_dir().path_join("guard-test-%d-%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()])
	var old:=ConfigFile.new()
	old.set_value("stats","best3",77)
	old.set_value("audio","mute",true)
	check(old.save(path)==OK,"isolated config fixture")
	court.config_path=path
	root.add_child(court)
	check(court.best==77 and court.sound.muted and court.fx_enabled and court.shake_enabled and court.numbers_enabled,"legacy defaults")
	court.set_physics_process(false)
	court.set_process(false)
	court.sound.muted=true
	court._start(4)
	var g:G=court.game
	setup(g)
	var ai:=g.guard
	var b:=g.boss
	ai.advance(g,b,0.92)
	await snap("intro")
	ai.advance(g,b,ai.left)
	for i in 5:
		g._spawn(i)
		var e:G.Chick=g.enemies.back()
		e.pos=Vector2(189+214*i,520)
		g._promote(e,i+1)
	g.ice_fields.append({"p":Vector2(760,510),"left":1.0})
	await snap("elite")
	court._activate("pause")
	var left:=ai.left
	court._physics_process(0.2)
	check(left==ai.left and court.mode==court.Mode.PAUSE,"pause freezes guard")
	for i in 3:
		var action:String=court._button_at(court.preference_rect(i).get_center())
		check(action=="pref"+str(i),"setting hitbox")
		court._activate(action)
	check(not court.fx_enabled and not court.shake_enabled and not court.numbers_enabled and not g.extra_fx,"feedback toggles")
	court.fx_enabled=true
	court.numbers_enabled=true
	court.shake_enabled=true
	court._load_config()
	check(not court.fx_enabled and not court.numbers_enabled and not court.shake_enabled and court.best==77,"settings persist")
	court.persist=false
	check(DirAccess.remove_absolute(ProjectSettings.globalize_path(path))==OK,"test cleanup")
	await snap("settings")
	court._activate("pause")
	g.hp=1
	# Jumping to 25s would hand out a no-hit bounty shield before the lethal dash.
	g.bounty.active_kind=-1
	g.elapsed=25.0
	await snap("reduced")
	ai._call(g,b)
	await snap("call")
	ai.advance(g,b,ai.left)
	b.life=440
	g._damage(b,0)
	ai.advance(g,b,0.27)
	await snap("sweep")
	ai.advance(g,b,ai.left)
	ai.advance(g,b,0.45)
	await snap("wave")
	ai._aim(g,b)
	ai.advance(g,b,ai.left)
	for i in 60:
		court._tick(DT,Vector2.ZERO,false)
		if court.mode!=court.Mode.PLAY: break
	check(court.mode==court.Mode.LOST and not g.won,"charge defeat")
	court.transition=0
	court._activate("action")
	check(court.game.guard==null and court.game.summon_count==0 and court.game.hp==court.game.max_hp() and not court.game.extra_fx,"restart resets encounter")
	print("GUARD checks=",checks," failures=",failed)
	quit(int(failed>0))
