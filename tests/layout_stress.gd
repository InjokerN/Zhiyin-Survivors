extends SceneTree
const Game := preload("res://scripts/match.gd")

func _initialize() -> void:
	var hero := Game.Heroes.Id.ROSE if "--rose" in OS.get_cmdline_user_args() else 0
	var g := Game.new(0,hero)
	var s := g.special
	var seeds := {}
	for i in 32:
		var random_game := Game.new(-1,hero)
		seeds[random_game.props.items[0].pos] = true
	print("Unseeded opening layouts /32: ",seeds.size())
	var sizes := {}
	var fallback := 0
	var layouts := 0
	var kinds := {}
	var trucks := 0
	for seed_id in 1000:
		g.rng.seed = seed_id
		for stage in 25:
			g.stage = stage
			g.props.setup(g)
			s.stages.assign([stage])
			s.setup(g)
			var n := g.props.items.size()
			sizes[n] = sizes.get(n,0)+1
			if n<9 and sizes[n]<4: print("Sparse: ",seed_id," stage ",stage," n=",n)
			if s.point.distance_to(g.player)<=s.RADIUS:
				fallback+=1
				if fallback<5: print("on spawn: ",seed_id," stage ",stage)
			assert(s.available and g.props.free_at(s.point,s.RADIUS))
			assert(g.props.free_at(g.WORLD_CENTER,180))
			var found := {}
			var vehicles := 0
			for prop in g.props.items:
				found[prop.kind]=true
				kinds[prop.kind]=true
				var truck := prop.kind==&"truck"
				if truck: vehicles+=1
				var bounds := Vector2(prop.radius+(153 if truck else 0),prop.radius)
				assert((prop.pos-bounds).min(g.PLAY_MIN)==g.PLAY_MIN and (prop.pos+bounds).max(g.PLAY_MAX)==g.PLAY_MAX)
				prop.used = true
				assert(g.props.free_at(prop.pos,prop.radius+100,153 if truck else 0))
				prop.used = false
			assert(found.size()>=2 and vehicles<=1)
			trucks+=vehicles
			layouts+=1
	print("Layouts=",layouts,"  counts=",sizes,"  trucks=",trucks,"  types=",kinds.size(),"  on spawn=",fallback)
	assert(sizes.keys().min()>=9 and layouts==25000 and kinds.size()==9 and seeds.size()>=30 and fallback==0)
	print("PASS: layout_stress")
	quit()
