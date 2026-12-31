extends SceneTree

const Motion = preload("res://scripts/motion.gd")
var motion

func _initialize() -> void:
	call_deferred("render")

func render() -> void:
	motion = Motion.new()
	motion.dress(0)
	motion.prepare_training()
	var count := 0
	for clip in motion.get_animation_names():
		var n: int = motion.get_frame_count(clip)
		var unique := {}
		if Motion.CLIPS.has(clip): assert(n == Motion.CLIPS[clip][0])
		for i in n:
			var img: Image = motion.get_frame_texture(clip,i).get_image()
			var rect := img.get_used_rect()
			if rect.position.x < 1 or rect.position.y < 1 or rect.end.x >= img.get_width() or rect.end.y >= img.get_height():
				assert(clip not in ["signature","training_signature"],"Pose clipped")
				print("Check margin: ",clip," #",i," ",rect)
			unique[hash(img.get_data())] = true
			count += 1
		if clip in ["signature","training_signature"]:
			assert(n==14 and unique.size()==14 and motion.get_animation_loop(clip))
			assert(is_equal_approx(motion.get_animation_speed(clip),16.0))
		print(clip," ",unique.size()," unique frames of ",n)
	assert(count == 1294 + 12 * 18 + 49 + 2 + 65)
	print("Total: ",count)
	var poses := Image.create(7*156,4*156,false,Image.FORMAT_RGBA8)
	poses.fill(Color("ffd68e"))
	for j in 2:
		for i in 14:
			_blit(poses,"signature" if j==0 else "training_signature",i,78+(i%7)*156,78+(i/7+j*2)*156,156)
	assert(poses.save_png("res://build/signature.png")==OK)
	var sheet := Image.create(6*192,4*192,false,Image.FORMAT_RGBA8)
	sheet.fill(Color("ffdfa3"))
	var loop := Image.create(768,288*24,false,Image.FORMAT_RGBA8)
	loop.fill(Color("ffdfa3"))
	for i in 24:
		var clip := "run" if i<12 else "chase"
		var img: Image = motion.get_frame_texture(clip,i%12).get_image()
		sheet.blend_rect(img,Rect2i(0,0,192,192),Vector2i(i%6,i/6)*192)
		var y := 288*i
		for x in [143,391,638]:
			for j in range(-12,13):
				var w := int(67*sqrt(1.0-j*j/156.0))
				loop.fill_rect(Rect2i(x-w,y+244+j,w*2,1),Color("eeb778"))
		_blit(loop,"run",i%12,143,y+145,246)
		_blit(loop,"chase",i%12,638,y+145,240,true)
		_blit(loop,"idle",int(i/24.0*20),391,y+145,246)
		_blit(loop,"ball",0,483,y+212-abs(int(60*sin(i*PI/8.0))),74)
	assert(sheet.save_png("res://build/sequence.png")==OK)
	assert(loop.save_png("res://build/loop.png")==OK)
	print("PASS: animation")
	motion = null
	quit()

func _blit(canvas: Image, clip: String, i: int, x: int, y: int, size: int, flip := false) -> void:
	var frame: Image = motion.get_frame_texture(clip,i).get_image()
	frame.clear_mipmaps()
	frame.resize(size,size,Image.INTERPOLATE_LANCZOS)
	if flip:
		frame.flip_x()
	canvas.blend_rect(frame,Rect2i(0,0,size,size),Vector2i(x-size/2,y-size/2))

