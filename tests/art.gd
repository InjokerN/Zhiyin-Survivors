extends SceneTree
const Art = preload("res://scripts/chick_art.gd")

func _initialize() -> void:
	var art := Art.new()
	var poses := [art.hero("run",0),art.hero("run",0.5),art.hero("idle",0.75),art.hero("hurt",0.5),art.hero("dash",0.5),art.hero("run",0.25,1),art.hero("run",0.25,2),art.hero("menu",0.3),art.rival("chase",0.0),art.rival("chase",0.5),art.rival("warn",1.0),art.rival("rush",0.5),art.ball()]
	var sheet := Image.create(1024,1024,false,Image.FORMAT_RGBA8)
	sheet.fill(Color("ffd68e"))
	for i in poses.size():
		var img := Image.new()
		assert(img.load_svg_from_string(art.document(poses[i])) == OK)
		sheet.blend_rect(img,Rect2i(0,0,256,256),Vector2i(i%4,i/4)*256)
	assert(sheet.save_png("res://build/poses.png")==OK)
	print("PASS: art")
	quit()
