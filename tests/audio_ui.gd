extends SceneTree

func _initialize() -> void:
	call_deferred("test")

func test() -> void:
	var court = load("res://court.tscn").instantiate()
	court.persist = false
	root.add_child(court)
	await process_frame

	# 1. Verify all 23 SFX WAV clips and 4 looping BGM OGG tracks loaded cleanly
	for id in ["hover", "click", "hero_select", "deploy", "bounce", "dribble", "pop", "critical", "clang", "hit", "shatter", "swoosh", "boost", "kernel", "finish", "fanfare", "lose", "horn", "whistle", "slap", "shutter", "boing", "cluck"]:
		assert(court.sound.clips.has(id), "Missing SFX: " + id)
		var wav: AudioStreamWAV = court.sound.clips[id]
		assert(wav != null and wav.data.size() > 1000, "Invalid WAV: " + id)
	for track in ["title", "locker", "battle", "boss"]:
		assert(court.sound.bgm_tracks.has(track), "Missing BGM: " + track)
		var ogg: AudioStreamOggVorbis = court.sound.bgm_tracks[track]
		assert(ogg != null and ogg.loop, "BGM not looping: " + track)

	# 2. Title screen 3 buttons open Codex to respective tabs + Title BGM active
	assert(court.sound.current_bgm == "title", "Expected title BGM, got " + court.sound.current_bgm)
	assert(court._button_at(court.TITLE_CODEX.get_center()) == "codex0")
	assert(court._button_at(court.TITLE_ACHIEVE.get_center()) == "codex1")
	assert(court._button_at(court.TITLE_UNLOCK.get_center()) == "codex2")
	court._activate("codex1")
	assert(court.codex_open and court.codex_tab == 1)
	court._activate("codex_close")
	assert(not court.codex_open)

	# 3. Settings modal: open, switch to Controls tab, adjust audio, close
	assert(court._button_at(court.SETTINGS) == "settings")
	court._activate("settings")
	assert(court.settings_open and court.settings_tab == 0)
	court._activate("settings_minus0")
	assert(is_equal_approx(court.sound.bgm_volume, 0.65))
	court._activate("settings_toggle0")
	assert(court.sound.bgm_muted)
	court._activate("settings_toggle0")
	assert(not court.sound.bgm_muted)
	court._activate("settings_tab1")
	assert(court.settings_tab == 1)
	court._activate("settings_close")
	assert(not court.settings_open)

	# 4. Locker room BGM + distinct hover vs hero_select sounds
	court.sound.muted = false
	court._activate("action")
	assert(court.mode == court.Mode.LOCKER)
	assert(court.sound.current_bgm == "locker", "Expected locker BGM, got " + court.sound.current_bgm)
	var before_idx: int = court.sound.index
	court.locker.point(2, court.clock)
	court.sound.play("hover")
	var hover_stream = court.sound.voices[before_idx].stream
	assert(hover_stream == court.sound.clips["hover"])
	var sel_idx: int = court.sound.index
	court._activate("hero2")
	var select_stream = court.sound.voices[sel_idx].stream
	assert(select_stream == court.sound.clips["hero_select"])
	assert(hover_stream != select_stream, "Hover and hero_select must be distinct clips")

	# 5. Battle & Boss BGM switching + deploy SFX
	var dep_idx: int = court.sound.index
	court._activate("action")
	assert(court.mode == court.Mode.PLAY)
	assert(court.sound.voices[dep_idx].stream == court.sound.clips["deploy"])
	assert(court.sound.current_bgm == "battle", "Expected battle BGM, got " + court.sound.current_bgm)
	court.game.stage = 4
	court.game._enter_guard()
	court._sync_bgm()
	assert(court.sound.current_bgm == "boss", "Expected boss BGM, got " + court.sound.current_bgm)
	court._activate("back")
	assert(court.mode == court.Mode.TITLE)
	assert(court.sound.current_bgm == "title")

	court.queue_free()
	await process_frame
	await process_frame
	print("PASS: audio_ui (23 SFX, 4 looping BGMs, Title 3-buttons, Settings & Controls, Locker hover/select, Battle/Boss BGM)")
	quit()
