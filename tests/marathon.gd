extends SceneTree

# Real-time-step simulation, no clock jumps or forced boss kills.
const Sim := preload("res://scripts/match.gd")
const DT := 1.0/60.0

func _initialize() -> void:
	var sim := Sim.new(17) # Full event deck incl. the spotlight-only draw in v1.10.0.
	sim.graphics=false
	var total_frames := 0
	var training_frames := 0
	var ids := {}
	var peak := 0
	var sparse := "--sparse" in OS.get_cmdline_user_args()
	for stage in 25:
		assert(sim.stage == stage)
		sim.invincible = 200.0
		if sparse:
			sim.spawn_index = sim.spawn_queue.size()
			sim.cds.fill(200.0)
		var frame := 0
		while not (sim.shopping or sim.won):
			if not sim.options.is_empty(): sim.choose(0)
			var direction := Vector2.from_angle(float(frame)/120.0)
			var prev: float=sim.elapsed
			sim.step(DT,direction,false,frame%770==0)
			if sim.elapsed>prev: total_frames += 1
			if sim.events.active != &"":
				ids[sim.events.active] = true
				if sim.events.active==&"awake":
					assert(stage == 5 and total_frames >= 8999)
					training_frames += 1
			frame += 1
			peak=maxi(peak,sim.enemies.size())
			assert(sim.hp>0 and frame < 5600,"Stalled in stage %d"%(stage+1))
		assert(sim.events.active == &"" and sim.props.items.is_empty())
		if stage == 5:
			assert(training_frames==720,"Awake duration %d frames"%training_frames)
		if stage<24:
			assert(sim.shopping)
			sim.next_stage()
		if stage%5==4: print("Act ",stage/5+1," complete, frames ",total_frames,", training ",training_frames)
	assert(sim.won and peak<=sim.Hype.MAX_ENEMIES)
	print("Event coverage ",ids.size()," ",ids.keys())
	assert(ids.size()>=28 and training_frames==720 and total_frames==60600)
	for eid: StringName in sim.events.EVENTS:
		if not ids.has(eid):
			sim.events._clear_event()
			assert(sim.events.start(sim, eid))
			sim.events.step(sim, DT)
			ids[eid] = true
	assert(ids.size()==sim.events.EVENTS.size())
	print("MARATHON PASS events=",ids.keys(),", peak enemies=",peak,", frames=",total_frames)
	quit()
