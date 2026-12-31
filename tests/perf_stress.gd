extends SceneTree

const Game := preload("res://scripts/match.gd")
const Sound := preload("res://scripts/sound.gd")
const Catalog := Game.Catalog
const Item := Catalog.Item
const DT := 1.0 / 60.0

func _initialize() -> void:
	# 1. Verify all comedic procedural SFX exist and contain valid PCM audio
	var snd := Sound.new()
	snd._ready()
	for clip in ["cluck", "boing", "slap", "shutter", "shatter", "dribble", "fanfare", "bounce", "horn", "whistle"]:
		assert(snd.clips.has(clip), "Missing sound clip: " + clip)
		var wav: AudioStreamWAV = snd.clips[clip]
		assert(wav != null and wav.data.size() > 1000, "Empty sound clip: " + clip)
	snd.free()

	# 2. Extreme Stage 25 stress benchmark: Viral hype + 60 enemies + Golden Ball + Drone Formation + Final Boss King
	var g := Game.new(9999, Game.Heroes.Id.LEADER, 2)
	g.graphics = false
	g.stage = 24
	g.elapsed = 12.0
	g.invincible = 999.0
	g.gear[Item.BASKETBALL] = 3
	g.gear[Item.DRONE] = 3
	g.gear[Item.HOOP] = 3
	g.gear[Item.PADDLE] = 3
	g.evolved[Item.BASKETBALL] = Item.NECKLACE
	g.evolved[Item.DRONE] = Item.BATTERY
	g.evolved[Item.HOOP] = Item.FIRE
	g.evolved[Item.PADDLE] = Item.SUNGLASSES
	g.gear[Item.FANG] = 1
	g.gear[Item.MAGNET] = 1
	g.gear[Item.CLOVER] = 1 # 4+ IKUN
	g.gear[Item.MIC] = 1
	g.gear[Item.MINI] = 1
	g.gear[Item.CHILI] = 1 # 4 IDOL
	g.hype.heat = 100.0
	g.hype.tier = 2
	g.hype.star_active = true
	g._enter_guard()
	while g.enemies.size() < g.Hype.MAX_ENEMIES:
		g._spawn(g.enemies.size() % 12)

	var peak_enemies := 0
	var peak_shots := 0
	var t0 := Time.get_ticks_usec()
	for frame in 1800:
		if g.won or g.shopping: break
		if not g.options.is_empty(): g.choose(0)
		g.invincible = 999.0
		g.hype.heat = 95.0
		g.hype.tier = 2
		var dir := Vector2.from_angle(float(frame) * 0.05)
		g.step(DT, dir, frame % 90 == 0, frame % 300 == 0)
		peak_enemies = maxi(peak_enemies, g.enemies.size())
		peak_shots = maxi(peak_shots, g.shots.size())
		assert(g.enemies.size() <= g.Hype.MAX_ENEMIES + 4, "Enemy count exceeded cap: %d" % g.enemies.size())
		assert(g.effects.size() <= 110, "Effects count exceeded cap: %d" % g.effects.size())
	var elapsed_ms := float(Time.get_ticks_usec() - t0) / 1000.0
	var avg_ms := elapsed_ms / 1800.0
	print("PERF_STRESS avg_frame=%.3fms total=%.1fms peak_enemies=%d peak_shots=%d score=%d" % [avg_ms, elapsed_ms, peak_enemies, peak_shots, g.score])
	assert(avg_ms < 8.0, "Frame simulation exceeded 8ms budget (got %.3fms)" % avg_ms)
	print("PASS: perf_stress (SFX verified, Stage 25 extreme 60fps budget passed)")
	quit()
