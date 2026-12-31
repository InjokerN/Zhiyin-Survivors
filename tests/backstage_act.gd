extends "res://tests/recipes.gd"

# Diagnostic, not a win-rate threshold. Use the recipe bot with the crew's
# actual starter, real drops, and direct purchases at catalogue prices.
func _initialize() -> void:
	for hero in [Game.Heroes.Id.PHOTOGRAPHER, Game.Heroes.Id.STAGEHAND, Game.Heroes.Id.PILOT]:
		for danger in [0,5]:
			var g := Game.new(2,hero,danger)
			var w: int = Game.Heroes.STARTERS[hero]
			var material: int = C.RECIPES[w][0]
			g.graphics = false
			for frame in 15000:
				if g.hp<=0 or (g.shopping and g.stage>=4): break
				if not g.options.is_empty():
					g.choose(0)
					continue
				if g.shopping:
					while g.gear[w]<3 and g.buy(w): pass
					if not g.evolved.has(w):
						if not g.gear[material]: g.buy(material)
						if g.can_evolve(w): g.evolve(w)
					else:
						for item in [Game.Item.BASKETBALL,Game.Item.SUNGLASSES,Game.Item.EGG]:
							g.buy(item)
					g.next_stage()
				var cmd := _bot_steer(g,2)
				g.step(1.0/60,cmd[0],cmd[1])
			var cleared := g.shopping and g.stage>=4
			assert(g.hp<=0 or cleared)
			print("hero=",hero," danger=",danger," stage=",g.stage+1," cleared=",cleared," hp=",g.hp," evolved=",g.evolved.has(w)," kills=",g.score)
	print("PASS: backstage_act")
	quit()
