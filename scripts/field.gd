extends "res://scripts/paint.gd"

const TIER_COLORS := [Color("fff4d6"),Color("fff4d6"),Color("72e2ff"),Color("d193ff"),Color("ffd044")]

func _tier_color(id:int) -> Color:
	return TIER_COLORS[4 if game.evolved.has(id) else game.gear[id]]

const MatchSim = preload("res://scripts/match.gd")
const SpecialArt = preload("res://scripts/special_art.gd")
const Sound = preload("res://scripts/sound.gd")
const START := Rect2(691, 419, 302, 80)
const FLOAT_TIME := 0.64
const SETTINGS := Vector2(1115, 42)
const AUDIO := Vector2(1173, 42)
const SECOND := Vector2(1231, 42)
const Farm = preload("res://scripts/farm.gd")
var farm = Farm.new()
const CARD_COLORS := [Color("8be4a1"),Color("75cbff"),Color("d5a1ff")]
var page:=0
var recipe_id:=0
var sell_pending := -1
var notice := ""
var notice_time := 0.0
var last_hit := 0.0
var dust: Array[Dictionary] = []

var inspect_shop := false
enum Mode { TITLE, PLAY, PAUSE, TALENT, SHOP, WON, LOST, LOCKER, RELIC }
var mode := Mode.TITLE
var game: MatchSim
var clock := 0.0
var dash_queued := false
var sparks: Array[Dictionary] = []
var flash := 0.0
var shake_enabled := true
var numbers_enabled := true
var fx_enabled := true
var shake_left := 0.0
var stop_left := 0.0
var stop_cd := 0.0

var recoil := 0.0
var stride_time := 0.0
var transition := 0.0
var best := 0
var persist := true
var hover := ""
var cam_pos := Vector2(800, 500)
var spot_dim := 0.0


func item(id:int,p:Vector2,size:float,rot:=0.0) -> void:
	if id==0 and game!=null and game.golden_ball:
		golden_icon(p,size,rot)
		return
	pose("ball" if id==0 else "item"+str(id),0,p,size,false,rot)

func golden_icon(p:Vector2,size:float,rot:=0.0) -> void:
	pose("golden_ball",0,p,size,false,rot)
	glint(p+Vector2(-0.34,-0.31)*size,size*0.16,GOLD)
	glint(p+Vector2(-0.34,-0.31)*size,size*0.11,Color.WHITE)

func evolved_icon(id:int,p:Vector2,size:float,rot:=0.0) -> void:
	if id==0:
		golden_icon(p,size,rot)
		return
	var tint:=Color("72e5ff") if id==2 else GOLD
	draw_circle(p,size*0.48,Color(tint,0.26))
	draw_arc(p,size*0.48,0,TAU,48,tint,size*0.037,true)
	item(id,p,size*0.87,rot)
	for i in [-1,1]:
		glint(p+Vector2(i*0.38,-0.29)*size,size*0.14,tint)
	if id==2:
		flat_line(p+Vector2(0.23,-0.33)*size,p+Vector2(0.05,0.01)*size,size*0.066,tint)
		flat_line(p+Vector2(0.05,0.01)*size,p+Vector2(0.24,0.01)*size,size*0.066,tint)
		flat_line(p+Vector2(0.24,0.01)*size,p+Vector2(0.04,0.38)*size,size*0.066,tint)

func _draw_evolution(progress:float) -> void:
	var c:=Vector2(640,307)
	var fade:=1.0-smoothstep(0.90,1.0,progress)
	var enter:=smoothstep(0.0,0.15,progress)
	var merge:=smoothstep(0.23,0.46,progress)
	var burst:=smoothstep(0.44,0.66,progress)
	var light:=enter*fade
	if light<0.005: return
	draw_rect(Rect2(0,0,1280,720),Color(0.12,0.055,0.16,0.89*light))
	for i in 18:
		var a:=i*TAU/18+progress*0.72
		var length:=(165+burst*(245 if i%2 else 120))*light
		var ray:=PackedVector2Array([c,c+Vector2.from_angle(a)*length,c+Vector2.from_angle(a+0.14)*length])
		draw_colored_polygon(ray,Color(GOLD,light*(0.05+0.10*burst)))
	if progress<0.46:
		var offset:=Vector2(166*(1-merge),sin(progress*TAU*2)*14*(1-merge))
		var size:=(124+26*enter)*(1-0.42*merge)
		pose("ball" if recipe_id==0 else "item"+str(recipe_id),0,c-offset,size,false,progress*4,Color(Color.WHITE,light))
		pose("item"+str(game.Catalog.RECIPES[recipe_id][0]),0,c+offset,size,false,0.28-merge*0.6,Color(Color.WHITE,light))
		if merge<0.5:
			var plus:=19*enter*(1-2*merge)
			flat_line(c-Vector2.RIGHT*plus,c+Vector2.RIGHT*plus,8,GOLD)
			flat_line(c-Vector2.UP*plus,c+Vector2.UP*plus,8,GOLD)
	if progress<=0.44: return
	var pop:=smoothstep(0.44,0.55,progress)
	var flash_size:=sin(PI*burst)
	if burst<1:
		draw_circle(c,212*flash_size,Color(PAPER,0.84*flash_size),true,-1,true)
		draw_circle(c,80+220*burst,Color(GOLD,1-burst),false,9,true)
	if pop*fade<0.01: return
	for i in 24:
		var a:=i*TAU/24+progress*0.36
		var at:=c+Vector2.from_angle(a)*Vector2(1.38,0.93)*(86+burst*(78+37*(i%4)))
		glint(at,(8+6*(i%3))*pop*fade,PAPER if i%2 else GOLD,a)
	var size:=(210*pop+45*flash_size)*fade
	if size<1: return
	evolved_icon(recipe_id,c,size,-0.65*(1-pop)+0.08*sin(progress*TAU*2))
	var title_scale:=smoothstep(0.50,0.59,progress)*fade
	if title_scale<0.01: return
	xform(Vector2(640,514),0,Vector2.ONE*title_scale)
	rounded(Rect2(-162,-45,324,90),39,INK,5,GOLD)
	word(game.display_name(recipe_id),Vector2.ZERO,53,GOLD)
	word("武器进化",Vector2(0,-68),25,PAPER,7)
	for side in [-1,1]:
		glint(Vector2(side*185,0),16,GOLD)
		flat_line(Vector2(side*209,0),Vector2(side*255,0),4,GOLD)
	reset_xform()

const Foes = MatchSim.Foes
const K = Foes.Kind

func _danger_zone(p:Vector2, r:float, remaining:float) -> void:
	var f := clampf(remaining,0,1)
	draw_circle(p,r,Color(1,0.13,0.03,0.15+0.20*(1-f)))
	draw_arc(p,r,0,TAU,60,Color("9a2133"),5,true)
	draw_arc(p,r,-PI/2,TAU*f-PI/2,60,Color("fff1a2"),3,true)
	draw_arc(p,r*f,0,TAU,48,Color(1,0.37,0.17,0.8),2,true)

func _foe_marks(e:MatchSim.Chick,t:float) -> void:
	if e.kind >= K.WEAVER and e.rush > 0 and not e.converted:
		MatchSim.TourFoes.warning(self, e)
	if e.boosted:
		for i in 2:
			var at := e.pos + Vector2(-19+7*i,18)
			flat_line(at+Vector2(-4,-5),at,3,GOLD)
			flat_line(at+Vector2(-4,5),at,3,GOLD)
	match e.kind:
		K.SHIELD:
			var a := e.aim.angle()
			draw_arc(e.pos,32,a-Foes.SHIELD_ARC,a+Foes.SHIELD_ARC,22,Color("305171"),7,true)
			draw_arc(e.pos,32,a-Foes.SHIELD_ARC,a+Foes.SHIELD_ARC,22,Color("abf3ff"),3,true)
		K.CAPTAIN:
			if e.frozen>0: return
			draw_circle(e.pos,Foes.AURA,Color(1,0.7,0.03,0.07))
			for j in 18:
				var angle := t*0.54+j*TAU/18
				draw_arc(e.pos,Foes.AURA,angle,angle+0.21,6,Color(1,0.77,0.14,0.68),3,true)
		K.BUFFER:
			if e.frozen <= 0:
				draw_arc(e.pos, Foes.BUFFER_RANGE, 0, TAU, 36, Color("ffd16655"), 2, true)

const BossArt = preload("res://scripts/boss_art.gd")
const WorldArt = preload("res://scripts/world_art.gd")
const Guard = MatchSim.Guard
const Phase = Guard.Phase

func _guard_warning() -> void:
	var ai := game.guard as Guard
	var b:=game.boss
	var p:=b.pos
	match ai.phase:
		Phase.AIM,Phase.DASH:
			var half:=b.radius()+game.hero_radius()
			flat_line(p,ai.target,half*2,Color(1,0.12,0.09,0.24))
			for side in [-1,1]:
				var edge:Vector2=b.aim.orthogonal()*half*side
				flat_line(p+edge,ai.target+edge,3,Color("ff7760"))
				flat_line(ai.target,ai.target-b.aim.rotated(0.58*side)*25,6,GOLD)
			draw_arc(ai.target,half,0,TAU,48,Color("ff9374"),3,true)
			flat_line(p,ai.target,4,Color("fff2a3"))
		Phase.WAVE:
			draw_arc(p,ai.radius,0,TAU,96,Color("cc273e"),Guard.BAND*2,true)
			draw_arc(p,ai.radius,0,TAU,96,Color("ffef98"),6,true)

func _guard_art(t:float) -> void:
	var ai:=game.guard
	var b:=game.boss
	var u:=1.0-ai.left/ai.duration
	var p:=b.pos
	var side:=1 if (b.aim.x if ai.phase in [Phase.AIM,Phase.DASH] else game.player.x-p.x)>=0 else -1
	var size:=float(Foes.ART_SIZE[K.GUARD])
	shadow(p+Vector2(0,50),54,15)
	if ai.phase==Phase.ENTRY: p.y-=220*pow(1-u,3)
	var lean:=0.22 if ai.phase==Phase.DASH else -0.12 if ai.phase==Phase.AIM else 0.0
	var tint:=Color("ff7871") if ai.angry else Color.WHITE
	if b.stun>0.08: tint=Color(1.5,1.35,1.25)
	var tilt:=lean*side
	pose("guard",t,p,size,side<0,tilt,tint)
	if not ai.angry:
		pose("guard_cap",0,p-Vector2(0,absf(cos(t*TAU))*4),size,side<0,tilt)
	else:
		if ai.hat_time>0:
			var f:=1-ai.hat_time/0.95
			pose("guard_cap",0,ai.hat_origin+Vector2(145*f,80*f-sin(PI*f)*145),size,false,f*6,Color(1,1,1,1-f))
		var crown:=p+Vector2(0,-size*0.30)
		xform(crown,tilt,Vector2(1.0,0.48))
		draw_circle(Vector2.ZERO,size*0.21,Color("ffe0c4"),true,-1,true)
		draw_arc(Vector2.ZERO,size*0.21,0,TAU,24,INK,2,true)
		reset_xform()
		glint(crown+Vector2(sin(t*5.0)*10.0,-4.0),12.0+sin(t*9.0)*3.0,Color.WHITE,t*3.0)
	var grip:=p+Vector2(-side*31,20)
	var angle:=-1.98+0.15*sin(t*7)
	if ai.phase==Phase.WINDUP: angle-=u*1.1
	if ai.phase==Phase.WAVE: angle+=u*TAU-1.1
	if ai.phase==Phase.DASH: angle=-0.24
	var baton:=Vector2.from_angle(angle)*Vector2(side,1)
	flat_line(grip-baton*10,grip+baton*70,17,INK)
	flat_line(grip-baton*9,grip+baton*69,12,Color("263654"))
	flat_line(grip+baton*23,grip+baton*64,4,Color("768aaa"))
	flat_line(grip+baton*10,grip+baton*14,13,GOLD)
	if ai.phase==Phase.CALL:
		for j in 3:
			var a:=0.45*(j-1)
			var ray:=Vector2.from_angle(a)*Vector2(side,1)
			flat_line(p+ray*50,p+ray*(68+sin(t*20)*7),4,GOLD)

func _health_line(a:Vector2,b:Vector2,width:float,tint:Color) -> void:
	flat_line(a,b,width,tint)

func _blackout(t:float) -> void:
	BossArt.blackout(self,game.guard,t)

func _arena(t:float) -> void:
	var p := game.player
	var boss_blackout := game.guard and not game.boss_defeated and game.guard.kind == &"paparazzi" and game.guard.attack == &"blackout" and game.guard.phase == Phase.DASH
	if game.events.active == &"blackout" and not boss_blackout: WorldArt.dim_stage(self)
	WorldArt.props(self, game.props, t)
	WorldArt.event_ground(self, game.events, t)
	_ground_effects(t)
	var spot_r: float = game.spotlight_radius()
	var h := game.hype
	if h.has_spot and not boss_blackout:
		_spotlight_atmosphere(h.spot_pos,spot_r,t)
	if fx_enabled and h.flash_left>0:
		var fade := h.flash_left / 0.42
		draw_arc(game.player,245-125*fade,0,TAU,80,Color(PAPER,fade),8*fade,true)
		for i in 10: glint(game.player+Vector2.from_angle(TAU*i/10)*(240-100*fade),20*fade,GOLD,t)
	for ice in game.ice_fields:
		draw_circle(ice.p,Foes.ICE_RADIUS,Color(0.35,0.85,1,0.26))
		draw_arc(ice.p,Foes.ICE_RADIUS,0,TAU,32,Color("acf6ff"),2,true)
		for j in 3:
			var tip := Vector2.from_angle(j*PI/3)*14
			flat_line(ice.p-tip,ice.p+tip,3,Color("cffaff"))
	if game.guard and not game.boss_defeated:
		if game.guard.kind == &"guard": _guard_warning()
		elif game.guard.kind in [&"editor", &"chef", &"paparazzi", &"king"]: BossArt.warning(self, game.guard, t)
	SpecialArt.ground(self,game,t)
	for d in game.drops:
		var hop:=absf(sin(d.age*PI/0.21))*maxf(0,1-d.age/0.42)*29 if d.age<0.42 else 2*sin(t*5+d.pos.x)
		shadow(d.pos+Vector2(0,8),10,4)
		item(8,d.pos-Vector2(0,hop+3),24 if d.amount==1 else 31,0.28*sin(d.age*5))
		if d.heal:
			var mark := d.pos + Vector2(10, -13 - hop)
			draw_circle(mark, 8, INK, true, -1, true)
			draw_circle(mark, 6, MINT, true, -1, true)
			draw_line(mark - Vector2(3, 0), mark + Vector2(3, 0), INK, 2, true)
			draw_line(mark - Vector2(0, 3), mark + Vector2(0, 3), INK, 2, true)
		elif d.amount>1: glint(d.pos+Vector2(9,-13-hop),5,PAPER)
	for puff in dust:
		var r:float=puff.life
		draw_circle(puff.p+Vector2(0,-14*(1-r)),3+7*(1-r),Color(1,0.91,0.68,r*0.67),true,-1,true)
	for e in game.enemies:
		_foe_marks(e,t)
	if game.gear[3]:
		var radius:=game.reach(3)
		var tier:=game.gear[3]
		draw_arc(p,radius,0,TAU,72,Color(0.34,0.15,0.25,0.60),9,true)
		for i in 16:
			var a:=t*3.8+i*TAU/16
			var color:=Color.from_hsv(i/16.0,0.72,1.0) if tier==3 else (MINT if i%2 else Color("ff7758"))
			draw_arc(p,radius,a,a+TAU/16,7,color,5,true)
			if tier>=2 and i%4==0:
				glint(p+Vector2.from_angle(a)*radius,8,PAPER,t*2)
			if tier==3: draw_arc(p,radius-7,a,a+0.32,6,Color(color,0.48),3,true)
	var bubbles:=0
	for e in game.enemies:
		if e.kind==K.GUARD: continue
		if game.guard and game.guard.kind == &"king" and game.guard.decoys.has(e):
			BossArt.decoy(self, e, t)
			continue
		if game.guard and game.guard.kind == &"chef" and game.guard.phase == Phase.DASH and game.guard.attack == &"toss" and e == game.guard.captured: continue
		var size:float=Foes.ART_SIZE[e.kind]*e.scale_factor()
		shadow(e.pos+Vector2(0,size*0.37),size*0.34,size*0.115)
		var flip:=e.pos.x>p.x
		if e.kind==K.SHIELD: flip=e.aim.x<0
		var clip: String = motion.TYPES[e.kind]
		var anim:="chase"
		var local:=t*clampf(e.speed/112.0,0.65,1.45)+e.phase
		var tint:=Color.WHITE
		if (e.kind==0 and e.rush>0.50) or (e.kind==3 and e.rush>0):
			anim="warn"
			flip=e.aim.x<0
			local=(1.05-e.rush)*0.87 if e.kind==0 else (0.70-e.rush)*0.68
			tint=Color("ffaaa0") if e.kind==0 else Color.WHITE
		elif e.kind==K.NINJA and e.rush>0:
			flip=e.aim.x<0
			anim="warn" if e.rush>Foes.STRIKE else "rush"
			local=(Foes.STRIKE+Foes.TELL-e.rush)*0.85 if anim=="warn" else Foes.STRIKE-e.rush
		elif e.kind==K.BOMB and e.rush>0:
			tint=Color(1.7,0.75+0.25*sin(t*25),0.68)
		elif e.rush>0 and motion.has_animation(clip+"rush"):
			anim="rush"
			if e.kind==0: flip=e.aim.x<0
			local=0.50-e.rush
			if e.kind==1:
				for j in 3:
					var spot:=e.pos+p.direction_to(e.pos)*(30+j*10)+Vector2(0,18-j*2)
					draw_circle(spot,6-j,Color(1,0.85,0.61,0.6-j*0.12))
		var wobble:=0.0
		if e.stun>0:
			wobble=sin(e.stun*96)*e.stun
			tint=Color(1.7,1.5,1.4)
			if e.kind==2: glint(e.pos+Vector2(13,-31),12,GOLD,t*4)
		if e.frozen>0: tint=Color(0.48,1.1,1.55)
		elif e.slow>0: tint=Color(0.73,0.85,1.3)
		if e.burn>0: glint(e.pos+Vector2(17,-12),14,Color("ff7222"),t*7)
		if e.cloak>0: tint.a=0.18
		if e.stolen>0:
			item(8,e.pos+Vector2(-11,-46),21)
			word(str(e.stolen),e.pos+Vector2(8,-46),17,GOLD,4,true)
		var stretch := Vector2.ONE
		if fx_enabled and e.stun>0:
			stretch = Vector2(1.0+e.stun*2.2,maxf(0.45,1.0-e.stun*2.2))
		var elite := e.affix!=MatchSim.Affix.NONE and e.cloak<=0
		var col := Color(Foes.COLORS[e.affix])
		if elite:
			# Bright offsets follow the current animation. Pulse into a contact attack.
			if fx_enabled and (e.rush>0 or e.pos.distance_to(p)<e.radius()+56):
				var pulse:=sin(t*20+e.phase)
				stretch+=Vector2(0.09,-0.07)*pulse
				wobble+=pulse*0.1
			for j in 6:
				var offset:=Vector2.from_angle(j*TAU/6)*3.5
				pose(clip+anim,local,e.pos+offset,size,flip,wobble,Color(col.r*6,col.g*6,col.b*6),stretch)
			if e.barrier:
				draw_circle(e.pos,size*0.5,Color(col,0.27))
				draw_arc(e.pos,size*0.5,0,TAU,36,col,3,true)
			if e.affix==MatchSim.Affix.RAGE and e.life*2<e.max_life: tint=Color(1.7,0.5,0.4)
		if e.converted:
			tint = Color(1.25, 0.82, 1.18)
		pose(clip+anim,local,e.pos,size,flip,wobble,tint,stretch)
		if e.converted:
			var prog := clampf(1.0 - e.convert_fuse / 0.55, 0.0, 1.0)
			draw_arc(e.pos, 32.0 + 110.0 * prog, 0, TAU, 32, Color("ff7ac8aa"), 3.0, true)
			var badge := e.pos - Vector2(0, size * 0.62 + 12)
			rounded(Rect2(badge - Vector2(14, 12), Vector2(28, 24)), 8, Color("ff5ca8"), 2, GOLD)
			word("I", badge, 16, PAPER, 2)
			var stick := e.pos + Vector2(18 * (-1 if flip else 1), -10)
			flat_line(stick, stick + Vector2(sin(t * 28.0) * 8, -22), 5, Color("ff7ac8"))
			draw_circle(stick + Vector2(sin(t * 28.0) * 8, -22), 5, GOLD)
		if e.frozen>0:
			var brow:=e.pos-Vector2(0,size*0.30)
			for side_b in [-1,1]:
				draw_arc(brow+Vector2(side_b*8,0),9.0,PI*1.1 if side_b<0 else PI*0.05,PI*1.9 if side_b<0 else PI*0.95,10,INK,4.0,true)
		if e.undercover_revealed:
			WorldArt.undercover(self, e.pos, t)
		elif e.undercover or (e.kind < 2 and int(e.phase * 10.0) % 4 == 0):
			WorldArt.disguise(self, e, size, flip)
		if fx_enabled and bubbles<2:
			var btext:=""
			if e.kind==K.POT and e.stun>0: btext="我不听"
			elif e.kind==K.MEDIC and e.stun>0: btext="群解散"
			elif e.kind==K.MAGNET and e.stolen>0: btext="白嫖中"
			elif e.kind==K.SHIELD and e.stun>0: btext="拉黑!"
			if btext!="":
				var bp:=e.pos-Vector2(0,size*0.66+14)
				rounded(Rect2(bp-Vector2(30,11),Vector2(60,22)),10,PAPER,2,INK)
				word(btext,bp,13,INK,0)
				bubbles+=1
		var ratio:=float(e.life)/e.max_life
		if elite:
			var at:=e.pos-Vector2(0,size*0.54)
			_health_line(at-Vector2(24,0),at+Vector2(24,0),9,INK)
			_health_line(at-Vector2(24,0),at+Vector2(48*ratio-24,0),5,col)
			word(Foes.AFFIX_NAMES[e.affix],at-Vector2(0,16),15,col,4)
		elif e.cloak<=0 and (e.life < e.max_life or e.kind==2):
			var a:=e.pos+Vector2(-15,-size*0.48)
			_health_line(a,a+Vector2(30,0),6,INK)
			_health_line(a,a+Vector2(30*ratio,0),3,RED if ratio<0.35 else MINT)
	if game.guard:
		if not game.boss_defeated:
			if game.guard.kind == &"guard": _guard_art(t)
			elif game.guard.kind in [&"editor", &"chef", &"paparazzi", &"king"]: BossArt.body(self, game.guard, game.boss, t)
		elif game.guard.kind == &"editor" and game.guard.attack == &"blue_screen" and game.guard.left > 0:
			BossArt.ending(self, game.guard, t)
		elif game.guard.kind == &"king" and game.guard.attack == &"encore" and game.guard.left > 0:
			BossArt.king_farewell(self, game.guard.origin - Vector2(113, 4), t, true)
	_passive_art(t)
	if not game.special.performing: _hero(t)
	if fx_enabled and game.hype.pose_left <= 0:
		WorldArt.hero_event(self, game.events, p, t)
	if game.gear[1]:
		var scale_up:=game.scale_factor()
		var tilt:=sin(t*4)*0.2
		var loc:=p+Vector2(-game.face*43,7)*scale_up
		var tier:=game.gear[1]
		if game.swing>0:
			var arc:=game.arc_angle()
			var start:=game.swing_dir.angle()-arc
			var angle:=start+2*arc*(1-game.swing/0.23)
			var dist:=game.reach(1)
			for i in 4:
				draw_arc(p,dist-i*9,maxf(start,angle-1.68+i*0.15),angle,25,Color(1,1,0.8,0.83-i*0.16),5,true)
			tilt=angle+PI/2
			loc=p+Vector2.from_angle(angle)*(dist-25*scale_up)
			if tier>1: glint(loc,14,GOLD,t)
		item(1,loc,(52+4*tier)*scale_up,tilt)
	for b in game.shots:
		if b.age<0:
			var end:=b.pos+b.velocity.normalized()*68
			flat_line(b.pos,end,4,Color("f597ff"))
			draw_circle(end,5,PAPER)
			continue
		shadow(b.pos+Vector2(0,17),12,4)
		if b.id==0 and game.golden_ball:
			var k:=game.scale_factor()
			for i in range(b.trail.size()-1,-1,-1):
				var spot:=b.trail[i]
				draw_circle(spot,(17-i*2)*k,Color(GOLD,0.74-i*0.09),true,-1,true)
				if i%2:
					glint(spot+Vector2.from_angle(t*8+i)*11,(10-i)*k,PAPER,t*5)
			draw_circle(b.pos,25*k,Color("fff792"),true,-1,true)
			if b.squash>0 and fx_enabled:
				_ball_impact(b,46*k,"golden_ball")
			else: golden_icon(b.pos,46*k,b.age*9)
			continue
		if b.id>=10:
			var col:Color={10:Color("b49bf7"),11:PAPER,13:Color("ed82e6"),20:MINT,21:GOLD,111:GOLD,113:MINT,117:GOLD,118:Color("77ecff"),121:Color("60d8ff"),123:GOLD,129:Color("ff6137"),130:PAPER}.get(b.id, GOLD)
			if b.id<game.gear.size() and game.gear[b.id]>=2: col = _tier_color(b.id)
			if b.trail.size()>1: flat_line(b.pos,b.trail.back(),6,col)
			if b.id in [10,11] or b.id >= 41:
				item(b.id,b.pos,game.projectile_radius(b.id)*2.1,t*8)
			elif b.id==13:
				var a:=b.velocity.angle()
				draw_arc(b.pos,23,a-0.91,a+0.91,14,col,8,true)
			else:
				draw_circle(b.pos,10,INK)
				draw_circle(b.pos,7,col)
			continue
		var danger:=b.id==game.ENEMY_PEA_ID
		var tier:=1 if danger else game.gear[b.id]
		var trail:=Color("ff9b74") if danger else (Color("ff9a18") if b.id==0 else Color("80efff"))
		if not danger and tier>=2: trail = _tier_color(b.id)
		for i in range(b.trail.size()-1,-1,-1):
			draw_circle(b.trail[i], 7+tier*2-i,Color(trail,0.6-0.08*i),true,-1,true)
		if tier==3:
			glint(b.pos,31,Color(trail,0.82),t*12)
		if danger:
			item(9,b.pos,28)
		else:
			var spin:=b.age*13 if b.id==0 else b.velocity.angle()-PI*0.5
			if b.id==0 and b.squash>0 and fx_enabled:
				_ball_impact(b,(39+2*tier)*game.scale_factor(),"ball")
			elif game.evolved.has(b.id): evolved_icon(b.id,b.pos,50*game.scale_factor(),spin)
			else: item(b.id,b.pos,(39+2*tier)*game.scale_factor(),spin)
	_extra_effects(t)
	_effects()
	if boss_blackout:
		_blackout(t)
		WorldArt.alert_over_blackout(self, game.props)
	SpecialArt.flight(self,game)
	if game.special.performing: SpecialArt.performance(self,game)

# Draw lighting below the actors, enemy fire and warnings. The edge of the
# cached radial gradient matches four adjoining shadow rectangles exactly.
var light_map: GradientTexture2D
const NIGHT := Color("110f2e")

func _spotlight_atmosphere(center: Vector2, radius: float, t: float) -> void:
	if light_map == null:
		var ramp := Gradient.new()
		ramp.offsets = PackedFloat32Array([0.0,0.46,0.62,0.69,0.75,0.86,1.0])
		ramp.colors = PackedColorArray([Color("fffee1"),Color("ffef97e6"),Color("ffde72c4"),
			Color("ffe06b85"),Color(NIGHT,0.54),Color(NIGHT,0.94),NIGHT])
		light_map = GradientTexture2D.new()
		light_map.width = 512
		light_map.height = 512
		light_map.gradient = ramp
		light_map.fill = GradientTexture2D.FILL_RADIAL
		light_map.fill_from = Vector2(0.5,0.5)
		light_map.fill_to = Vector2(1,0.5)
	var dim := 0.62 * spot_dim
	if dim > 0.005:
		var shade := Color(NIGHT,dim)
		var r := radius*1.45
		var low := center-Vector2.ONE*r
		var high := center+Vector2.ONE*r
		draw_rect(Rect2(low.x-3000,low.y-1800,r*2+6000,1800),shade)
		draw_rect(Rect2(low.x-3000,high.y,r*2+6000,1800),shade)
		draw_rect(Rect2(low.x-3000,low.y,3000,r*2),shade)
		draw_rect(Rect2(high.x,low.y,3000,r*2),shade)
		draw_texture_rect(light_map,Rect2(low,Vector2.ONE*r*2),false,Color(Color.WHITE,dim))
	else:
		draw_circle(center, radius, Color(1.0, 0.94, 0.56, 0.22))
		draw_arc(center, radius, 0.0, TAU, 48, Color(1.0, 0.92, 0.48, 0.62), 3.0, true)
	var top := center+Vector2(-145,-770)
	var glow := 0.88+0.12*spot_dim
	for slice in 16:
		var a := slice/8.0-1.0
		var b := a+0.125
		var va: float = (1.0-pow(absf(a),3.0))*glow
		var vb: float = (1.0-pow(absf(b),3.0))*glow
		draw_polygon(PackedVector2Array([top+Vector2(28*a,0),top+Vector2(28*b,0),
			center+Vector2(b*radius,36*(1-b*b)),center+Vector2(a*radius,36*(1-a*a))]),
			PackedColorArray([Color(1,0.95,0.76,0.63*va),Color(1,0.95,0.76,0.63*vb),
			Color(1,0.91,0.49,0.25*vb),Color(1,0.91,0.49,0.25*va)]))
	if not fx_enabled: return
	for i in 20:
		var ang := t*0.42+i*TAU/20
		var lift := fposmod(t*33+i*47,196)
		var dust := center+Vector2(cos(ang)*radius*0.8-lift*0.18,sin(ang)*radius*0.48-lift)
		var fade := sin(PI*lift/196)
		glint(dust,2.5+i%4,Color(1,1,0.83,fade*0.92),ang)

func _ball_impact(b:MatchSim.Shot,size:float,clip:String) -> void:
	var deform:=sin(b.squash*PI/0.1)*0.21
	pose(clip,0,b.pos,size,false,b.velocity.angle(),Color.WHITE,Vector2(1-deform,1+deform))

func _passive_art(t: float) -> void:
	for tr in game.turrets:
		var tp: Vector2 = tr.pos
		shadow(tp + Vector2(0, 18), 16, 6)
		item(54, tp, 42)
		var bar := clampf(float(tr.life) / (9.0 * game.ikun_duration_scale()), 0.0, 1.0)
		flat_line(tp + Vector2(-14, -26), tp + Vector2(14, -26), 5, INK)
		flat_line(tp + Vector2(-14, -26), tp + Vector2(-14 + 28 * bar, -26), 3, MINT)
	if game.gear[65] > 0:
		var m_cnt := 4 if game.evolved.has(65) else 2
		var m_r: float = game.reach(65)
		for k in m_cnt:
			var mp: Vector2 = game.player + Vector2.from_angle(t * 4.5 + k * TAU / m_cnt) * m_r
			item(65, mp, 32, t * 4.0)
	if game.shield_charges > 0:
		draw_arc(game.player, game.hero_radius() + 19.0, 0, TAU, 36, Color("6effd8aa"), 4.0, true)
	var passive := game.passive
	if game.synergy_tier(game.Catalog.Synergy.IKUN) >= 4:
		var sp: Vector2 = game.synergy.ikun_pos
		shadow(sp + Vector2(0, 14), 13, 5)
		draw_circle(sp, 14, Color("fff3c4"))
		draw_arc(sp, 14, 0, TAU, 24, INK, 2.5, true)
		rounded(Rect2(sp + Vector2(-13, -24), Vector2(26, 14)), 4, INK, 1.5, MINT)
		word("I坤", sp + Vector2(0, -17), 10, GOLD)
		if not game.synergy.ikun_shield_used:
			draw_arc(game.player, game.hero_radius() + 14.0, 0, TAU, 36, Color(MINT, 0.55 + 0.2 * sin(t * 6.0)), 3.0, true)
	if passive.wall_left>0:
		var radius := passive.WALL_RADIUS
		draw_arc(game.player,radius,0,TAU,64,INK,8,true)
		draw_arc(game.player,radius,0,TAU,64,MINT,4,true)
		for i in 8:
			var p := game.player + Vector2.from_angle(i*TAU/8+t*0.4)*radius
			rounded(Rect2(p-Vector2(17,12),Vector2(34,24)),6,INK,2,MINT)
			word("挺",p,15,GOLD)
	if passive.flyers_left>0 and fx_enabled:
		var u := 1.0-passive.flyers_left/0.68
		for i in 9:
			var a := i*TAU/9+u*0.47
			var p := passive.flyers_at+Vector2.from_angle(a)*passive.FLYER_RADIUS*sqrt(u)
			xform(p,a+u*4)
			draw_rect(Rect2(-9,-12,18,24),PAPER)
			draw_rect(Rect2(-9,-12,18,24),INK,false,2)
			draw_circle(Vector2(0,-4),5,RED)
			draw_line(Vector2(-5,5),Vector2(5,5),INK,2)
			reset_xform()
	if game.hero_id==game.Heroes.Id.GRINDER and passive.timer>=19:
		word("Zzz",game.player+Vector2(33,-65),19,PAPER,4)

func hero_look() -> int:
	return Motion.Art.Style.condition(game.hp,game.max_hp(),game.dash_left>0 or game.hype.pose_left>0)

func _hero(t:float) -> void:
	motion.look = hero_look()
	var prefix := "training_" if game.events.active == &"awake" else ""
	var p := game.player
	var k: float = game.body_scale() * game.events.hero_size_factor()
	shadow(p+Vector2(0,35*k),31*k,9*k)
	var clip := "run" if game.moving else "idle"
	var step_time := stride_time if game.moving else t
	var armed := game.gear[0]>0 and game.cds[0] <= 0.085
	if game.hype.star_active:
		draw_arc(p,48*k,0,TAU,48,GOLD,3,true)
		var c := p-Vector2(0,56*k)
		var crown := PackedVector2Array([c+Vector2(-15,-8),c+Vector2(-6,-2),c+Vector2(0,-13),c+Vector2(6,-2),c+Vector2(15,-8),c+Vector2(11,5),c+Vector2(-11,5),c+Vector2(-15,-8)])
		draw_colored_polygon(crown,GOLD)
		draw_polyline(crown,INK,2,true)
	if game.hype.pose_left > 0:
		clip = "signature"
		step_time = game.Hype.POSE_DUR - game.hype.pose_left
	elif game.hype.in_spotlight and not game.moving and game.dash_left <= 0 and flash <= 0.02:
		clip = "signature"
		step_time = game.elapsed
	elif game.dash_left > 0:
		clip = "dash"
		step_time = 0.16 - game.dash_left
		for i in ([3,2,1] if fx_enabled else []):
			player_pose(prefix+clip, step_time-i*0.02,p-game.heading*i*17,96*k,game.face<0,Color(1,1,1,0.48-i*0.1))
	elif flash > 0.02:
		clip = "hurt"
		step_time = 0.31 - flash
	elif recoil > 0 or (armed and game.cds[0] > 0):
		if game.moving:
			clip = "gather" if recoil <= 0 else ("release" if recoil > 0.085 else "follow")
		else:
			clip = "stand_shot"
			step_time = 0.085-game.cds[0] if recoil <= 0 else 0.255-recoil
	if game.dash_cd > 0:
		rounded(Rect2(p.x-27,p.y+43*k,54,9),4,INK)
		var bar := 50 * (1 - game.dash_cd/game.cooldown())
		if bar > 2:
			rounded(Rect2(p.x-25,p.y+43*k+2,bar,5),2,MINT)
	var alpha := 0.50 if clip!="signature" and game.invincible > 0 and sin(t*34) > 0 else 1.0
	player_pose(prefix+clip,step_time,p,98*k,game.face < 0,Color(1,1,1,alpha))
	if game.hype.pose_left > 0.0 or game.hype.pose_crit_left > 0.0 or (game.hype.in_spotlight and clip == "signature"):
		if fx_enabled:
			for i in 5:
				var star_p := p + Vector2.from_angle(t * 2.8 + i * TAU / 5.0) * (54.0 * k) + Vector2(0, sin(t * 4.0 + i) * 6.0)
				glint(star_p, 9.0 + (i % 2) * 3.0, GOLD if i % 2 == 0 else PAPER, t * 2.5 + i)
	if game.gear[0]>0 and game.cds[0] <= 0.16 and clip not in ["hurt","dash","signature"]:
		item(0,p+Vector2(game.face*34,9+13*absf(sin(t*10)))*k,34*k,t*3)

func _effects() -> void:
	for fx in sparks:
		if not fx_enabled: break
		var u:float=1-fx.life/FLOAT_TIME
		var at:Vector2=fx.p
		if fx.get("golden",false) and u<0.42:
			var fade:=1-u/0.42
			draw_circle(at,16+84*u,Color(GOLD,fade),false,6*fade,true)
			for i in 4:
				var ray:=Vector2.from_angle(fx.angle+i*PI/2)
				draw_line(at+ray*(17+82*u),at+ray*(43+38*u),Color(PAPER,fade),4*fade,true)
		if fx.kind>=0 and fx.dead and u<0.4:
			for j in 4:
				var a:float=fx.angle+j*1.57
				var tip:=at+Vector2.from_angle(a)*(12+130*u)+Vector2(0,200*u*u-55*u)
				var vane:=Vector2.from_angle(a+u*7)
				flat_line(tip-vane*5,tip+vane*5,6,Color(PAPER,1-u*2.5))
				flat_line(tip-vane*10,tip,1.5,Color(GOLD,1-u*2.5))
			u*=1.6
			var side:float=signf(sin(fx.angle))
			var clip: String = motion.TYPES[fx.kind] + "pop" if fx.kind != K.GUARD else "guard"
			if fx.kind == K.GUARD and game.guard: clip = String(game.guard.kind)
			if fx.kind != K.GUARD or clip in ["guard", "chef", "paparazzi"]:
				pose(clip,u*0.4,at+Vector2(side*28*u,-sin(u*PI)*27),(143 if fx.kind==K.GUARD else 59)*(1-u),side<0,side*u*3,Color(1,1,1,1-u*1.56))
		if u<0.64:
			for i in 5:
				var spin:float=fx.angle+i*TAU/5
				glint(at+Vector2.from_angle(spin)*(14+u*42),(1-u*1.5)*12,PAPER if i%2 else GOLD,spin+u)
	# Draw text after every flash and particle so a later impact never covers an earlier number.
	for fx in sparks:
		var u:float=1-fx.life/FLOAT_TIME
		if fx.kind>=0 and not numbers_enabled: continue
		var loc:Vector2=fx.anchor-Vector2(0,40*u)
		var pop:=1.0+0.18*sin(PI*minf(1.0,u*4))
		if fx.kind<0:
			item(8,loc-Vector2(18,0),19)
			word(fx.label,loc+Vector2(7,0),17,GOLD,4,true)
		elif fx.crit:
			glint(loc+Vector2(-41,-3),19*pop,Color("ff6032"),0.27)
			word("暴击",loc+Vector2(-41,-1),15,GOLD,5)
			word(fx.label,loc+Vector2(15,-3),roundi(29*pop),Color("ffb529"),8,true)
		else:
			word(fx.label,loc,roundi(20*pop),Color.WHITE,5,true)
		if fx_enabled:
			var stamp:String=fx.get("stamp","")
			if stamp!="":
				var sp:=loc+Vector2(28,-22)
				if stamp=="已存证":
					rounded(Rect2(sp-Vector2(24,9),Vector2(48,18)),5,PAPER,2,INK)
					word(stamp,sp,11,INK,0)
				elif stamp=="函!":
					word(stamp,sp,16,RED,4)
				else:
					word(stamp,sp,17,GOLD,4)

func _hit_flash() -> void:
	if flash <= 0 or not fx_enabled: return
	var intensity := pow(flash/0.31,2.0)
	var view := Rect2(-position,Vector2(1280,720))
	draw_rect(view,Color(1,0.07,0.05,intensity*0.13))
	for i in 10:
		draw_rect(view.grow(-3-i*6),Color(1,0.055,0.08,intensity*0.045*(10-i)),false,6)

func _label_origin(at:Vector2,critical:bool) -> Vector2:
	# Slots move at the same speed. Keep them within the arena and clear of the HUD.
	var margin:=70 if critical else 28
	var start:Vector2=(at-cam_pos-Vector2(0,58)).clamp(Vector2(margin,156),Vector2(1280-margin,599))
	var best:=start
	var best_space:=0.0
	for delta in [Vector2.ZERO,Vector2(0,-42),Vector2(0,42),Vector2(-65,0),Vector2(65,0),Vector2(-70,-44),Vector2(70,-44),Vector2(-70,43),Vector2(70,43),Vector2(0,-83),Vector2(0,83)]:
		var loc:Vector2=start+delta
		if loc.y<156 or loc.y>601 or loc.x<margin or loc.x>1280-margin: continue
		var space:=INF
		for f in sparks:
			var rel:Vector2=loc+cam_pos-f.anchor+Vector2(0,40*(1-f.life/FLOAT_TIME))
			var w:=margin+(70 if f.crit else 28)
			space=minf(space,maxf(absf(rel.x)/w,absf(rel.y)/41))
		if space>=1.0: return loc+cam_pos
		if space>best_space:
			best=loc
			best_space=space
	return best+cam_pos

func _ground_effects(t:float) -> void:
	for patch in game.patches:
		var col:=Color("ff762e")
		var r:float=patch.r*(0.96+0.04*sin(t*9))
		draw_circle(patch.p,r,Color(col,0.26))
		draw_arc(patch.p,r,0,TAU,36,col,2,true)
		for j in 6:
			glint(patch.p+Vector2.from_angle(j*1.047+t)*r*0.62,8+4*sin(t*6+j),GOLD)
	if game.bomb_armed:
		var radius:=175.0*game.area_scale()
		draw_circle(game.bomb_pos,radius,Color(RED,0.22))
		draw_arc(game.bomb_pos,radius,0,TAU,64,RED,5,true)
		draw_arc(game.bomb_pos,radius*game.bomb_cd/1.2,0,TAU,64,PAPER,3,true)
		word("快离开！",game.bomb_pos-Vector2(0,55),23,PAPER,6)
	if game.evolved.has(3):
		draw_arc(game.player,game.reach(3)*0.8,0,TAU,60,Color("ff7326"),7,true)

func _extra_effects(t:float) -> void:
	for fx in game.effects:
		if not fx_enabled: break
		var u:float=1.0-fx.life/fx.total
		var shade:=Color(fx.color,1-u)
		if fx.kind=="pickup":
			var radius: float = fx.r*(1.0-pow(1.0-u,3))
			var center: Vector2 = fx.p+Vector2(0,8)
			draw_arc(center,radius,0,TAU,48,shade,4.5-3*u,true)
			for i in 7:
				var at := center+Vector2.from_angle(TAU*i/7+u*0.45)*radius*1.15
				glint(at,8*(1-u),shade,u*2)
		elif fx.kind=="dodge":
			word("闪避",fx.p-Vector2(0,55+30*u),21,Color(fx.color,minf(1,(1-u)*3)),4)
		elif fx.kind=="reward":
			word(fx.label,fx.p-Vector2(0,70+32*u),17,Color(fx.color,minf(1,(1-u)*3)),4)
		elif fx.kind=="heal":
			var pos:Vector2=fx.p-Vector2(0,22+u*36)
			flat_line(pos-Vector2(9,0),pos+Vector2(9,0),6,shade)
			flat_line(pos-Vector2(0,9),pos+Vector2(0,9),6,shade)
		elif fx.kind=="dmg":
			var pos:Vector2=fx.p.lerp(fx.end, u)
			word("-%d" % roundi(fx.r), pos, 23, Color(fx.color, 1.0 - u * 0.7), 5, true)
		elif fx.kind=="steal":
			item(8,fx.p.lerp(fx.end,u),24,u*TAU)
		elif fx.kind=="shears":
			var center: Vector2 = (fx.p+fx.end)*0.5
			var edge: Vector2 = (fx.end-center)*minf(1.0,0.55+u*2.8)
			# Keep the middle of the cross clear so the character stays visible.
			var axis := edge.normalized()
			var normal := axis.orthogonal()
			var width := 15.0*(1-u)
			for side in [-1,1]:
				var tip: Vector2 = center+edge*side
				var base: Vector2 = center+axis*side*minf(39,edge.length()*0.48)
				var mid := base.lerp(tip,0.55)
				var points := PackedVector2Array([base,mid+normal*width,tip,mid-normal*width*0.45])
				draw_colored_polygon(points,shade)
				flat_line(base,tip,3.5*(1-u),Color(Color.WHITE,1-u))
				glint(tip,11*(1-u),shade,PI*u)
				for j in [-1,1]:
					var petal: Vector2 = mid+normal*j*(width+u*37)+axis*j*17
					draw_circle(petal,5*(1-u),shade,true,-1,true)
		elif fx.kind=="bolt":
			var last:Vector2=fx.p
			for j in range(1,7):
				var point:Vector2=fx.p.lerp(fx.end,j/6.0)
				if j<6: point+=Vector2.from_angle(j*2.7)*11
				flat_line(last,point,8,shade)
				flat_line(last,point,3,Color(Color.WHITE,1-u))
				last=point
		else:
			var a:float=fx.p.angle_to_point(fx.end)
			var arc:=PI if fx.kind=="ring" else 0.91
			draw_arc(fx.p,fx.r*(0.32+u*0.68),a-arc,a+arc,44,shade,7,true)
	for b in game.lobs:
		var u:float=b.age/Foes.LOB_TIME
		var pos:Vector2=b.p.lerp(b.end,u)-Vector2(0,sin(PI*u)*104)
		draw_circle(pos,21,Color("bb183b"))
		pose("ball",0,pos,39,false,u*TAU*2,Color("ff9796"))
	for b in game.buckets:
		var k:float=b.age/MatchSim.Catalog.BUCKET_FLIGHT
		item(16,b.p.lerp(b.end,k)-Vector2(0,sin(k*PI)*76),25 if b.small else 42,TAU*k)
	if game.gear[20]:
		for i in game.drone_count(): item(20,game.drone_position(i),45)
	if game.gear[14]: item(14,game.player+Vector2.from_angle(t*7)*58,46,t*7)
	if game.gear[19]: item(19,game.player+Vector2.from_angle(-t*6)*50,43,-t*9)
	for id in [12,13,15,17]:
		if not game.gear[id]: continue
		var u:float=(game.interval(id)-game.cds[id])/0.25
		if u<0 or u>=1: continue
		var offset:=Vector2.from_angle((id-12)*1.8)*(48+sin(PI*u)*21)
		item(id,game.player+offset,48,-0.4+0.6*sin(u*PI))
