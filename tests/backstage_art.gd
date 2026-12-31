extends SceneTree

const Art = preload("res://scripts/chick_art.gd")
const Hero = Art.Style.Hero
const CREW := [Hero.PHOTOGRAPHER, Hero.STAGEHAND, Hero.PILOT]

func _initialize() -> void:
	var all_frames := {}
	var preview := "--preview" in OS.get_cmdline_user_args()
	var sheet := Image.create(8*192,CREW.size()*192,false,Image.FORMAT_RGBA8)
	sheet.fill(Color("ffe7c9"))
	var art := Art.new()
	for id in CREW:
		art.hero_id = id
		assert(not Art.Style.prop(id,0.0).is_empty())
		assert(not Art.Style.badge(id,false).is_empty())
		for i in 18:
			art.hair_state = i if i<4 else Art.Style.Look.NEAT
			var drawing := art.hero("idle",0) if i<4 else art.signature((i-4)/14.0)
			assert(art.head_transform.is_finite())
			var image := Image.new()
			assert(image.load_svg_from_string(art.document(drawing),0.75)==OK)
			var used := image.get_used_rect()
			assert(used.has_area() and Rect2i(1,1,190,190).encloses(used))
			var key := hash(image.get_data())
			assert(not all_frames.has(key))
			all_frames[key] = true
			if preview:
				var col := [0,1,2,3,4,7,11,15].find(i)
				if col>=0: sheet.blend_rect(image,Rect2i(0,0,192,192),Vector2i(col,CREW.find(id))*192)
	if preview:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
		assert(sheet.save_png("res://build/backstage-art.png")==OK)
	print("PASS: backstage_art ",all_frames.size()," distinct crew looks and spotlight frames")
	quit()
