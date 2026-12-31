extends SceneTree

const SMOKE := [
	["catalog_xp", ["--headless", "--script", "tests/catalog_xp.gd", "--quit-after", "6"]],
	["rules", ["--headless", "--script", "tests/rules.gd", "--quit-after", "6"]],
	["armory", ["--headless", "--script", "tests/armory.gd", "--quit-after", "6"]],
	["evolution", ["--headless", "--script", "tests/evolution.gd", "--quit-after", "6"]],
	["enemies", ["--headless", "--script", "tests/enemies.gd", "--quit-after", "6"]],
	["elites", ["--headless", "--script", "tests/elites.gd", "--quit-after", "6"]],
	["hype", ["--headless", "--script", "tests/hype.gd", "--quit-after", "10"]],
	["world_camera", ["--headless", "--script", "tests/world_camera.gd", "--quit-after", "10"]],
	["stages25", ["--headless", "--script", "tests/stages25.gd", "--quit-after", "6"]],
	["shop", ["--headless", "--script", "tests/shop.gd", "--quit-after", "6"]]
]

const EXTRA_FULL := [
	["pixel_style", ["--headless", "--script", "tests/pixel_style.gd", "--quit-after", "100"]],
	["difficulty", ["--headless", "--script", "tests/difficulty.gd", "--quit-after", "20"]],
	["rose", ["--headless", "--script", "tests/rose.gd", "--quit-after", "15"]],
	["tour", ["--headless", "--script", "tests/tour.gd", "--quit-after", "15"]],
	["gear183", ["--headless", "--script", "tests/gear183.gd", "--quit-after", "30"]],
	["progression", ["--headless", "--script", "tests/progression.gd", "--quit-after", "20"]],
	["stage_specials", ["--headless", "--script", "tests/stage_specials.gd", "--quit-after", "20"]],
	["spotlight_balance", ["--headless", "--script", "tests/spotlight_balance.gd", "--quit-after", "20"]],
	["backstage_combat", ["--headless", "--script", "tests/backstage_combat.gd", "--quit-after", "20"]],
	["backstage_art", ["--headless", "--script", "tests/backstage_art.gd", "--quit-after", "20"]],
	["audit_fixes", ["--headless", "--script", "tests/audit_fixes.gd", "--quit-after", "20"]],
	["expansion_v114", ["--headless", "--script", "tests/expansion_v114.gd", "--quit-after", "30"]],
	["expansion_v15", ["--headless", "--script", "tests/expansion_v15.gd", "--quit-after", "20"]],
	["expansion_v13", ["--headless", "--script", "tests/expansion_v13.gd", "--quit-after", "20"]],
	["expansion_v12", ["--headless", "--script", "tests/expansion_v12.gd", "--quit-after", "20"]],
	["expansion_v11", ["--headless", "--script", "tests/expansion_v11.gd", "--quit-after", "20"]],
	["perf_stress", ["--headless", "--script", "tests/perf_stress.gd", "--quit-after", "20"]],
	["audio_ui", ["--headless", "--script", "tests/audio_ui.gd", "--quit-after", "20"]],
	["defense_hp", ["--headless", "--script", "tests/defense_hp.gd", "--quit-after", "20"]],
	["save", ["--headless", "--script", "tests/save.gd", "--quit-after", "10"]],
	["extended_gear", ["--headless", "--script", "tests/extended_gear.gd", "--quit-after", "10"]],
	["talents36", ["--headless", "--script", "tests/talents36.gd", "--quit-after", "10"]],
	["conversion", ["--headless", "--script", "tests/conversion.gd", "--quit-after", "10"]],
	["synergies", ["--headless", "--script", "tests/synergies.gd", "--quit-after", "10"]],
	["heroes", ["--headless", "--script", "tests/heroes.gd", "--quit-after", "40"]],
	["hero_art", ["--headless", "--script", "tests/hero_art.gd", "--quit-after", "30"]],
	["motion_cache", ["--headless", "--script", "tests/motion_cache.gd", "--quit-after", "15"]],
	["events", ["--headless", "--script", "tests/events.gd", "--quit-after", "10"]],
	["props", ["--headless", "--script", "tests/props.gd", "--quit-after", "10"]],
	["bosses", ["--headless", "--script", "tests/bosses.gd"]],
	["audit", ["--headless", "--script", "tests/audit.gd", "--quit-after", "6"]],
	["guard", ["--headless", "--script", "tests/guard.gd"]],
	["controls", ["--headless", "--script", "tests/controls.gd", "--quit-after", "200"]],
	["evolution_run", ["--headless", "--script", "tests/evolution_run.gd", "--quit-after", "10"]],
	["recipes", ["--headless", "--script", "tests/recipes.gd"]],
	["art", ["--headless", "--script", "tests/art.gd"]],
	["animation", ["--headless", "--script", "tests/animation.gd", "--quit-after", "10"]]
]

const ERROR_MARKERS := ["ERROR:", "Parse Error:", "Assertion failed", "FAIL:"]

# A frame limit can terminate an unfinished SceneTree with exit code 0.
const COMPLETION := {
	"pixel_style":"PASS: pixel style",
	"difficulty":"PASS: difficulty",
	"rose":"PASS: rose",
	"tour":"PASS: tour",
	"gear183":"PASS: gear183",
	"progression":"PASS: progression",
	"stage_specials":"PASS: stage_specials",
	"spotlight_balance":"PASS: spotlight_balance",
	"backstage_combat":"PASS: backstage_combat",
	"backstage_art":"PASS: backstage_art",
	"audit_fixes":"PASS: audit_fixes",
	"expansion_v114":"PASS: expansion_v114",
	"expansion_v15":"PASS: expansion_v15",
	"expansion_v13":"PASS: expansion_v13",
	"expansion_v12":"PASS: expansion_v12",
	"expansion_v11":"PASS: expansion_v11",
	"perf_stress":"PASS: perf_stress",
	"audio_ui":"PASS: audio_ui",
	"defense_hp":"PASS: defense_hp",
	"save":"PASS: save",
	"extended_gear":"PASS: extended_gear",
	"talents36":"PASS: talents36",
	"conversion":"PASS: conversion",
	"synergies":"PASS: synergies",
	"heroes":"PASS: heroes",
	"hero_art":"PASS: hero_art",
	"motion_cache":"PASS: motion_cache",
	"catalog_xp":"PASS: catalog_xp", "rules":"PASS: ", "armory":"ARMORY checks=",
	"evolution":"PASS: ", "enemies":"FOES checks=", "elites":"ELITES checks=",
	"hype":"PASS: hype", "world_camera":"PASS: world_camera", "stages25":"PASS: stages25",
	"shop":"PASS: shop", "audit":"AUDIT checks=", "controls":"OK: controls",
	"evolution_run":"PASS: natural income", "guard":"GUARD checks=", "bosses":"BOSSES checks=",
	"recipes":"ROUTES reached=", "events":"PASS: events", "props":"PASS: props", "animation":"PASS: animation", "art":"PASS: art"
}

func _initialize() -> void:
	var user_args := OS.get_cmdline_user_args()
	var is_full := "--full" in user_args
	var cases: Array = SMOKE.duplicate()
	if is_full:
		cases.append_array(EXTRA_FULL)
	var total := cases.size()
	var passed := 0
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	var exe := OS.get_executable_path()
	for entry in cases:
		var name: String = entry[0]
		var args: Array = entry[1].duplicate()
		args.append_array(["--log-file",ProjectSettings.globalize_path("res://build/test-"+name+".log")])
		var out := []
		var t0 := Time.get_ticks_msec()
		var exit_code := OS.execute(exe, args, out, true)
		var ms := Time.get_ticks_msec() - t0
		var text := "\n".join(out)
		var bad_marker := ""
		for marker in ERROR_MARKERS:
			if text.contains(marker):
				bad_marker = marker
				break
		if bad_marker.is_empty() and COMPLETION.has(name) and not text.contains(COMPLETION[name]):
			bad_marker = "missing completion message"
		if exit_code == 0 and bad_marker.is_empty():
			passed += 1
			print("[PASS] %s (%d ms)" % [name, ms])
		else:
			print("[FAIL] %s (exit=%d, marker=%s, %d ms)" % [name, exit_code, bad_marker, ms])
			var snippet := text.strip_edges()
			if snippet.length() > 1200:
				snippet = snippet.substr(0, 1200)
			if not snippet.is_empty():
				print(snippet)
	if passed == total:
		print("SUITE PASS (%d/%d)" % [passed, total])
		quit(0)
	else:
		print("SUITE FAIL (%d/%d passed)" % [passed, total])
		quit(1)
