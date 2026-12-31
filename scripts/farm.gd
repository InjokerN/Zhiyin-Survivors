extends RefCounted

# Full field rendered once from shapes. Moving props are separate sprites.
var rng := RandomNumberGenerator.new()
var base: Texture2D
var leaves: Texture2D
var flower: Texture2D
var grass: Texture2D
var cloud: Texture2D
var lantern: Texture2D
var tufts: Array[Vector2] = []
var crowns: Array[Vector2] = []
var blossoms := [Vector2(192,58),Vector2(910,50),Vector2(1034,60),Vector2(199,674),Vector2(1085,670)]
const StageCfg = preload("res://scripts/stage_config.gd")
const TINT := [Color.WHITE,Color("ffb88d"),Color("a09acc"),Color("eda096"),Color("909be9")]
const WOOD := "#63351f"
const WORLD_SIZE := Vector2(2880, 1720)
const WORLD_SCALE := Vector2(2880.0 / 1280.0, 1720.0 / 720.0)

func svg(w:int,h:int,body:String,scale:=1.0) -> Texture2D:
	var doc := '<svg xmlns="http://www.w3.org/2000/svg" width="%s" height="%s" viewBox="0 0 %s %s" stroke-linejoin="round" stroke-linecap="round">'%[w,h,w,h]
	var img := Image.new()
	var err := img.load_svg_from_string(doc+body+'</svg>',scale)
	if err != OK: push_error("Farm drawing error")
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func g(s:String,x:float,y:float,a:=0.0,scale:=1.0) -> String:
	return '<g transform="translate(%.1f %.1f) rotate(%.1f) scale(%.2f)">%s</g>'%[x,y,a,scale,s]

func oval(x:float,y:float,w:float,h:float,col:String) -> String:
	return '<ellipse cx="%.1f" cy="%.1f" rx="%.1f" ry="%.1f" fill="%s"/>'%[x,y,w,h,col]

func path(d:String,c:String,stroke:="none",width:=1.0) -> String:
	return '<path d="%s" fill="%s" stroke="%s" stroke-width="%.1f"/>'%[d,c,stroke,width]

func pick(colors:Array) -> String:
	return colors[rng.randi_range(0,colors.size()-1)]

func fence(y:float) -> String:
	var s := ""
	for j in 2:
		var bar := path("M0 2 Q490 -2 1280 3 L1280 14 L0 16Z","#ad602e",WOOD,2)
		bar += path("M0 4 L1280 6","none","#fac06d",3)
		bar += path("M0 14 L1280 12","none","#804024",3)
		s += g(bar,0,j*24)
	for i in 14:
		var post := path("M-10 58 L-11 -8 L-1 -15 L11 -9 L10 58Z","#bf7234",WOOD,2.8)
		post += path("M-8 -7 L0 -11 L6 -7 L-5 -4 L-7 50Z","#ffe18d")
		post += path("M5 -5 L9 -7 L8 54 L1 55Z","#8c452b")
		post += path("M-3 20 Q3 25 -1 34","none","#8b4523",1.6)
		for k in [8,33]:
			post += oval(0,k,3.8,3.8,WOOD)+oval(-1,k-1,1.7,1.7,"#fff5b9")
		s+=g(post,i*98+4,rng.randf_range(-3,3),rng.randf_range(-4,4))
	return g(s,0,y)

func coop() -> String:
	var s := oval(6,45,86,34,"#966432")
	s += path("M-60 0 L4 -44 L67 -6 L66 49 L-58 62Z","#ca5b30",WOOD,4)
	for x in range(-45,60,14):
		s+=path("M%d 2 l0 46"%x,"none","#8c3a23",3)
	s += path("M-58 56 L64 43 L63 52 L-58 66Z","#ffcb70",WOOD,2)
	s += path("M-24 58 L-24 23 Q-9 -8 14 17 L14 55Z","#42251f","#ffe194",6)
	s += path("M-24 57 L15 52 L4 83 L-44 87Z","#f4bc65",WOOD,3)
	s += path("M-28 64 l38 -4 M-34 73 l40 -4","none",WOOD,2)
	s += path("M-83 2 L-37 -52 L32 -67 L90 -9 L67 7 L-4 -35 L-71 15Z","#ea5931",WOOD,4)
	s += path("M-76 7 L-4 -41 L68 3","none","#ffe7a6",7)
	s += path("M-2 -45 L49 -55 M14 -32 L62 -42 M32 -19 L74 -29","none","#963326",4)
	return s+path("M30 11 l24 -3 v25 l-24 3Z","#ffdf70",WOOD,3)+path("M42 10 l0 24 M31 23 l23 -2","none",WOOD,2)

func hay() -> String:
	var s := path("M0 2 L18 -10 L65 -9 L77 6 L72 36 L11 39 L-1 29Z","#e79b2e","#914d20",2.5)
	s += path("M1 3 L18 -9 L65 -8 L76 5 L56 13 L13 12Z","#ffe675")
	for j in 23:
		s+=g(path("M0 0 l-3 5","none","#ffda52",2),rng.randi_range(6,72),rng.randi_range(1,35))
	s += path("M31 -9 L18 9 L19 39 M58 -7 L48 11 L46 39","none","#9f602a",3)
	return s

func canopy() -> String:
	var s := ""
	for i in 14:
		var a := i*TAU/14
		s+=oval(86+cos(a)*54,86+sin(a)*51,27,26,"#375c31")
	for i in 35:
		var a := i*2.4
		var d := 62*sqrt(1.0-i/36.0)
		var x := 83+cos(a)*d
		var y := 80+sin(a)*d
		var col := pick(["#aecd22","#92b621","#bbd72c","#66911c"]) if y<100 else pick(["#40762a","#588e21","#769c1f"])
		var leaf := path("M-20 6 Q-25 -24 1 -18 Q19 -19 20 7 L11 4 Q14 25 -4 12 L-7 20Z",col,"#507628",1.3)
		leaf+=path("M-18 -3 Q-12 -21 4 -15 L-6 -10 L-1 -7 L-10 -6Z","#f0e94b" if y<89 else "#98c234")
		s+=g(leaf,x,y,rng.randf_range(-70,65),rng.randf_range(0.72,1.12))
	return s

func _init() -> void:
	rng.seed = 2928
	var s := """<defs>
	<radialGradient id="sand" cx="46%" cy="42%" r="65%"><stop stop-color="#ffdc94"/><stop offset=".72" stop-color="#ffc672"/><stop offset="1" stop-color="#df9647"/></radialGradient>
	<linearGradient id="turf" x2="5%" y2="100%"><stop stop-color="#608322"/><stop offset=".22" stop-color="#b8c731"/><stop offset=".8" stop-color="#cadf4e"/><stop offset="1" stop-color="#7eab27"/></linearGradient>
	</defs><rect width="1280" height="720" fill="url(#turf)"/>"""
	s+=path("M28 209 Q39 97 209 91 Q562 48 1010 86 Q1239 91 1255 220 Q1283 394 1246 522 Q1229 609 1046 618 Q759 679 245 628 Q38 617 23 487 Q7 348 28 209Z","url(#sand)","#d5ad45",12)
	var grit := ""
	for i in 3700:
		var x := rng.randf_range(0,1280)
		var y := rng.randf_range(0,720)
		if i<1550:
			grit+=oval(x,y,rng.randf_range(2,18),rng.randf_range(1,6),pick(["#ea8f30","#fff5c8","#ffce6f"]))
		else:
			grit+=oval(x,y,rng.randf_range(0.6,3),rng.randf_range(0.4,1.7),pick(["#a45c27","#fff7df","#e87c1a"]))
	s+='<g opacity=".145">'+grit+'</g>'
	var chalk := path("M640 75 L639 644","none","#fff9d8",6)
	chalk += '<circle cx="640" cy="360" r="105" fill="none" stroke="#fff9d8" stroke-width="6"/>'
	var key := path("M30 123 Q316 159 325 358 Q322 560 30 596 M30 274 L226 274 L226 446 L31 446 M226 274 C338 276 338 445 226 446 M67 263 L67 275 M120 263 L120 275 M67 446 L67 457 M120 446 L120 457","none","#fffae2",6)
	chalk+=key+g(key,1280,720,180)
	s+='<g opacity=".5">'+chalk+'</g>'
	for i in 630:
		var x := rng.randf_range(0,1280)
		var y := rng.randf_range(0,720)
		var edge := minf(x,1280-x)
		var ground := 72+maxf(0,210-edge)*0.27
		if i%3==0:
			x = rng.randf_range(-8,29) if i%2 else rng.randf_range(1251,1288)
		else:
			y = rng.randf_range(28,ground+5)
			if i%2: y = 720-y
		var col := pick(["#8aae29","#bfd137","#94bc30","#759c22","#dbe456"])
		s+=g(path("M-15 3 L-20 -5 L-8 -2 L-9 -12 L-3 -10 L2 -17 L7 -5 L15 -9 L12 4 L3 2 L0 7Z",col),x,y,rng.randf_range(-25,25),rng.randf_range(0.5,1.3))
		if i%4==0: tufts.append(Vector2(x,y))
		if i%7==0:
			for j in 5: s+=oval(x+4*cos(j*TAU/5),y+4*sin(j*TAU/5),3.2,3.2,"#fffee4")
			s+=oval(x,y,2.5,2.5,"#ffa824")
	for i in 60:
		var x:=rng.randf_range(55,1220)
		var y:=rng.randf_range(110,602)
		if i<30: y= rng.randf_range(90,135) if i%2 else rng.randf_range(586,625)
		s+=g(path("M-6 0 L-1 -3 L5 -2 L8 1 L3 3 L-5 2Z","#d38f47")+oval(0,-1,4,1.2,"#ffe1a4"),x,y,0,rng.randf_range(0.4,1.2))
	s+=fence(9)+fence(677)
	s+=g(coop(),1170,34,-4,0.92)
	for p in [Vector2(124,45),Vector2(1032,646),Vector2(1092,638)]: s+=g(hay(),p.x,p.y,-9,0.93)
	for x in [0,1280]:
		for y in [0,720]:
			var dx := 1 if x==0 else -1
			var dy := 1 if y==0 else -1
			if x==1280 and y==0: continue
			s+=g(path("M-19 0 L-27 -90 L-7 -63 L28 -108 L18 -43 L17 -13 L34 12 L0 4 L-36 16Z","#935024",WOOD,4),x+dx*42,y+dy*91)
			crowns.append(Vector2(x+dx*13,y+dy*76))
			crowns.append(Vector2(x+dx*82,y+dy*5))
			crowns.append(Vector2(x+dx*9,y+dy*2))
	base = svg(1280,720,s,1.25)
	leaves = svg(172,172,canopy(),1.5)
	grass = svg(32,24,path("M9 22 Q8 12 2 7 L14 16 Q13 7 17 2 L19 15 L29 8 L22 22Z","#99be28","#648722",1.4)+path("M17 8 L16 18 L10 13 L15 21Z","#ffe976"),1.5)
	var petals := path("M30 24 L32 68 M30 58 Q9 55 11 45 Q26 45 30 58 M32 51 Q48 50 51 39 Q36 38 32 51","#a9c428","#557f23",3)
	for j in 12: petals+=g(oval(0,0,5,10,"#ffbe14")+oval(0,-3,3,6,"#ffed59"),30+16*cos(j*PI/6),29+16*sin(j*PI/6),90+j*30)
	flower=svg(60,72,petals+oval(30,29,13,13,"#7b3a20")+oval(29,27,9,9,"#a85e21"),2)
	cloud=svg(340,185,'<defs><radialGradient id="shade"><stop stop-color="#462c58" stop-opacity=".12"/><stop offset="1" stop-color="#462c58" stop-opacity="0"/></radialGradient></defs>'+oval(170,92,169,91,"url(#shade)"))
	lantern=svg(128,128,'<defs><radialGradient id="lamp"><stop stop-color="#fffbc0"/><stop offset=".20" stop-color="#ffce48" stop-opacity=".65"/><stop offset="1" stop-color="#ffaa33" stop-opacity="0"/></radialGradient></defs>'+oval(64,64,64,64,"url(#lamp)"))

func _prop(c:Node2D,tex:Texture2D,p:Vector2,w:float,h:float,ang:float,tint:Color) -> void:
	c.xform(p,ang)
	c.draw_texture_rect(tex,Rect2(-w*0.5,-h*0.5,w,h),false,tint)
	c.reset_xform()

func draw(c:Node2D,stage:int,t:float,player:Vector2,full_world:=true) -> void:
	var mood := StageCfg.act_theme(stage)
	var act := clampi(floori(stage / 5.0), 0, 4)
	var tint: Color = TINT[act] if full_world else TINT[mood]
	var sz := WORLD_SIZE if full_world else Vector2(1280, 720)
	var sc := WORLD_SCALE if full_world else Vector2.ONE
	c.draw_texture_rect(base,Rect2(Vector2.ZERO,sz),false,tint)
	if full_world and act >= 2:
		var wash: Color = [Color("492f7c60"), Color("631d4f44"), Color("22266076")][act - 2]
		c.draw_rect(Rect2(Vector2.ZERO, sz), wash)
	elif mood == 2:
		c.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.12, 0.14, 0.48, 0.41))
	if full_world:
		var court_rect := Rect2(100, 120, 2680, 1480)
		c.draw_line(Vector2(WORLD_SIZE.x * 0.5, court_rect.position.y), Vector2(WORLD_SIZE.x * 0.5, court_rect.end.y), Color(1, 0.98, 0.85, 0.45), 6.0, true)
		c.draw_arc(WORLD_SIZE * 0.5, 160.0, 0, TAU, 64, Color(1, 0.98, 0.85, 0.45), 6.0, true)
		c.draw_rect(court_rect, Color(0.96, 0.26, 0.27, 0.85), false, 8.0)
		c.draw_rect(court_rect.grow(6.0), Color(1, 0.98, 0.9, 0.85), false, 4.0)
	for p in tufts:
		if p.y<47 or p.y>674 or (p.x>1090 and p.y<104): continue
		var wp := p * sc
		var angle:=0.24*sin(t*2.8+wp.x*0.036)
		if wp.distance_squared_to(player)<80*80:
			angle += signf(wp.x-player.x)*0.74
		_prop(c,grass,wp,26,18,angle,tint)
	for p in blossoms:
		var wind:=sin(t*2+p.x)*0.15
		_prop(c,flower,p*sc+Vector2(wind*32,0),51,61,wind,tint)
	for j in 3:
		var at:=Vector2(fmod(71+j*590+t*18,1870)-240,180+170*j+55*sin(t*0.35+j)) * sc
		_prop(c,cloud,at,530,275,0.23,Color.WHITE)
	for p in crowns:
		var d:=Vector2(72,76) if mood==1 else Vector2(12,24)
		_prop(c,leaves,p*sc+d,180,175,sin(t+p.y)*0.05,Color(0.22,0.1,0.21,0.21))
	for p in crowns:
		_prop(c,leaves,p*sc+Vector2(sin(1.9*t+p.y)*4,0),184,173,sin(t*1.9+p.x)*0.075,tint)
	for j in 2:
		var start := (216+j*480) * sc.x
		for i in 9:
			var a:=Vector2(start+44*i*sc.x,(18+22*sin(i*PI/9))*sc.y)
			var b:=Vector2(start+44*(i+1)*sc.x,(18+22*sin((i+1)*PI/9))*sc.y)
			c.draw_line(a,b,Color("532419"),3,true)
			var v:=(a+b)*0.5
			var end:=v+Vector2(10*sin(t*3+i),27+3*sin(t*4+i))
			var col:Color=[Color("f45936"),Color("ffda57"),Color("42cab3")][(i+j)%3]
			var pts:=PackedVector2Array([a.lerp(b,0.12),b.lerp(a,0.12),end,a.lerp(b,0.12)])
			c.draw_colored_polygon(pts,col*tint)
			c.draw_polyline(pts,Color("71321c"),1.7,true)
			if mood>0 and i%2==0:
				var lit := end+Vector2(0,7)
				c.draw_circle(lit,6,Color("ffb933"))
				_prop(c,lantern,lit,88,88,0,Color.WHITE)
	if mood>0:
		_prop(c,lantern,Vector2(1207,51)*sc,134,134,0,Color.WHITE)
	if mood==2:
		for p in [Vector2(75,198),Vector2(1206,478),Vector2(179,604),Vector2(980,95)]:
			_prop(c,lantern,p*sc,235,235,0,Color(1,0.83,0.56,0.33))
	for i in (32 if mood==2 else 16):
		var u:=t*0.09+i*0.17
		var pos:=Vector2(fposmod(88+i*287+t*18+28*cos(u*29),sz.x+40)-20,fposmod(u,1)*(sz.y+34)-16)
		if mood==2:
			pos.y+=28*cos(i+t*2)
			var size:=15+9*sin(i+t*2)
			_prop(c,lantern,pos,size,size,0,Color("ecff85"))
		else:
			c.xform(pos,u*19)
			var col:=Color(1,0.98,0.85,0.8) if mood==0 else Color("da5828")
			c.draw_colored_polygon(PackedVector2Array([Vector2(-7,0),Vector2(-2,-3),Vector2(6,-2),Vector2(4,2),Vector2(-1,3)]),col)
			c.reset_xform()
	var drift:=fmod(t,6.0)
	if drift<3:
		var p:=Vector2((1162-drift*42)*sc.x,(78+sin(t*5)*9+19*drift)*sc.y)
		c.xform(p,cos(t*4)*0.6)
		c.draw_colored_polygon(PackedVector2Array([Vector2(-10,5),Vector2(-7,-2),Vector2(-4,1),Vector2(-4,-4),Vector2(10,-5),Vector2(3,3)]),Color.WHITE)
		c.reset_xform()
