extends SceneTree
const Game = preload("res://scripts/match.gd")
const Profile = preload("res://scripts/profile.gd")
const Icons = preload("res://scripts/gear_icons.gd")
const R = Game.Heroes.Id.ROSE
const W = Game.Item.ROSE_SHEARS
const A = Game.Item.LACE_CUFF

func foe(g:Game,delta:Vector2) -> Game.Chick:
	g._spawn(Game.Kind.RED)
	var e:Game.Chick = g.enemies.back()
	e.pos = g.player+delta
	e.life = 1000
	e.max_life = 1000
	e.barrier = false
	e.affix = 0
	return e

func combat(evo:bool) -> void:
	var g := Game.new(111,R)
	g.shopping = true
	g.money = 1000
	assert(g.hero_id==9 and g.hp==85 and g.gear[W]==1)
	assert(g.buy(Game.Item.BASKETBALL) and not g.sell(W))
	var normal := g.hit_damage(W,false)
	assert(g.buy(A) and g.hit_damage(W,false)>normal and is_equal_approx(g.crit_rate(),0.11))
	assert(g.sell(A) and g.hit_damage(W,false)==normal)
	if evo:
		assert(g.buy(W) and g.buy(W) and g.buy(A) and g.can_evolve(W))
		var counts := g.synergy_counts()
		assert(g.evolve(W) and g.gear[A]==0 and g.synergy_counts()==counts)
		assert(not g.evolve(W) and not g.can_sell(W))
	g.shopping = false
	var target := foe(g,Vector2(62,0))
	var side := foe(g,Vector2(0,-160))
	var diagonal := foe(g,Vector2(115,115))
	var friendly := foe(g,Vector2(55,0))
	friendly.converted = true
	var outside := foe(g,Vector2(350,0))
	g.cds.fill(3.0)
	g.cds[W] = 0.0
	g._attack(1.0/60)
	assert(target.hits==1 and side.hits==1 and diagonal.hits==int(evo))
	assert(friendly.hits==0 and outside.hits==0 and g.cds[W]>0)
	if evo: assert(1000-target.life==g.hit_damage(W,true,1.5))
	var cooldown := g.cds[0]
	g.passive.on_dash(g)
	assert(g.cds[W]==0 and g.cds[0]==cooldown)
	assert(target.fragile==2 and friendly.fragile==0 and outside.fragile==0)

func _initialize() -> void:
	var profile := Profile.new()
	profile.enforce_locks = true
	profile._apply_dict({"unlocked_heroes":[0,1,2,4],"feathers":37,"best":123})
	assert(profile.is_hero_unlocked(4) and not profile.is_hero_unlocked(3))
	assert(profile.is_hero_unlocked(R) and profile.feathers==37 and profile.best==123)
	for id in [W,A]:
		var img := Image.new()
		assert(img.load_svg_from_string(Icons.document(id))==OK and img.get_used_rect().has_area())
	var g := Game.new(111,R)
	for stage in 25:
		g.stage=stage
		g.props.setup(g)
		var items := g.props.items
		assert(items.filter(func(p):return p.kind==&"trellis").size()==5)
		assert(items.filter(func(p):return p.kind==&"teacup").size()==4)
		assert(items[4].kind==&"truck")
		g.invincible = 0.0
		g.dash_left = 0.1
		var cup = items[1]
		g.props.adjust_move(g,cup.pos-Vector2(72,0),cup.pos,0.01)
		assert(not cup.used and cup.target.life<cup.target.max_life)
		g._apply_damage(cup.target,-1,cup.target.life,false,0.0,false)
		assert(cup.used and g.invincible==1.5)
		g.invincible = 0.3
		g.props._break_prop(g,cup)
		assert(g.invincible==0.3)
	combat(false)
	combat(true)
	print("PASS: rose (legacy profile, gear, combat, dash, tea garden)")
	quit()
