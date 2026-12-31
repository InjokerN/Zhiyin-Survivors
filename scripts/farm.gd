extends RefCounted

# Venue paintings use half-world coordinates. Only the current map is rasterized.
const Venues = preload("res://scripts/venues.gd")
const Hero = Venues.Hero
const INK := "#302037"
const MILK := "#fff3d2"
const GOLD := "#ffcf51"
const WORLD := Vector2(2880,1720)
var current := -1
var floor_tex: Texture2D
var art := {}
var rng := RandomNumberGenerator.new()

func texture(w:int,h:int,body:String,scale:float) -> Texture2D:
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" stroke-linecap="round" stroke-linejoin="round">%s</svg>'%[w,h,body]
	var img := Image.new()
	if img.load_svg_from_string(svg,scale)!=OK:
		push_error("Invalid venue painting for hero %d"%current)
		return null
	return ImageTexture.create_from_image(img)

func rect(x,y,w,h,col,r=0,edge="none",sw=0) -> String:
	return '<rect x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" stroke="%s" stroke-width="%s"/>'%[x,y,w,h,r,col,edge,sw]

func dot(x,y,r,col,edge="none",sw=0) -> String:
	return '<circle cx="%s" cy="%s" r="%s" fill="%s" stroke="%s" stroke-width="%s"/>'%[x,y,r,col,edge,sw]

func path(d,col,edge="none",sw=0) -> String:
	return '<path d="%s" fill="%s" stroke="%s" stroke-width="%s"/>'%[d,col,edge,sw]

func line(d,col,w=2) -> String:
	return path(d,"none",col,w)

func at(body,x=0,y=0,rot=0,scale=1,opacity=1) -> String:
	return '<g transform="translate(%s %s) rotate(%s) scale(%s)" opacity="%s">%s</g>'%[x,y,rot,scale,opacity,body]

func shine(col) -> String:
	return path("M0 -12 Q2 -1 10 0 Q2 1 0 12 Q-2 1 -10 0 Q-2 -1 0 -12",col)

func star(col) -> String:
	return path("M0 -19 L6 -6 20 -5 10 5 13 19 0 12 -13 19 -10 5 -20 -5 -6 -6Z",col)

func wheels() -> String:
	var s := ""
	for x in [-25,25]: s += dot(x,22,11,INK)+dot(x,22,5,MILK)+dot(x,22,2,INK)
	return s

func prepare(id:int) -> void:
	if current==id: return
	current=id
	art.clear()
	rng.seed=9407+id
	var data: Array
	match id:
		Hero.TRAINEE: data = court()
		Hero.FIGHTER: data = dojo()
		Hero.ROCKER: data = club()
		Hero.LEADER: data = parade()
		Hero.GRINDER: data = server_room()
		Hero.FAN: data = garden()
		Hero.PHOTOGRAPHER: data = studio()
		Hero.STAGEHAND: data = depot()
		Hero.PILOT: data = runway()
		Hero.ROSE: data = tea_garden()
		Hero.ALCHEMIST: data = night_market()
		Hero.DJ: data = rooftop_dj()
		Hero.MARSHAL: data = holo_hall()
	var trim: String = data[1]
	var s: String = rect(-720,-430,1440,860,data[0])+data[2]
	# Distinctive edge decorations stay outside the walkable rectangle.
	s += rect(-674,-374,1348,748,"none",14,INK,8)+rect(-674,-374,1348,748,"none",14,trim,3)
	for i in 19:
		for side in [-1,1]: s += at(data[3],(i-9)*74,side*405,180 if side==1 else 0)
	for i in 10:
		for side in [-1,1]: s += at(data[3],side*700,(i-4.5)*73,-90*side,0.76)
	for i in 670:
		s+=at(rect(0,0,rng.randf_range(0.6,3),1,MILK if i%2 else INK),rng.randi_range(-662,662),rng.randi_range(-360,360),rng.randi_range(-30,30),1,0.13)
	floor_tex = texture(1440,860,at(s,720,430),1.5)
	for j in 3:
		var kind: StringName = [Venues.ANCHOR[id],Venues.CACHE[id],&"truck"][j]
		art[kind] = texture(104,112,at(data[4+j],52,63),1.5)

func draw(c,stage:int,t:float) -> void:
	prepare(c.game.hero_id)
	var wash: Color = [Color.WHITE,Color("ffedda"),Color("dedcff"),Color("ffdae2"),Color("c2ceff")][clampi(stage/5,0,4)]
	c.draw_texture_rect(floor_tex,Rect2(Vector2.ZERO,WORLD),false,wash)
	if not c.fx_enabled: return
	var bounds := Rect2(c.cam_pos-Vector2(20,20),Vector2(1320,760))
	var tint := Color(Venues.COLORS[current])
	for i in 90:
		var a := t*0.56+i*2.41
		var p := Vector2(fposmod(i*273.0+sin(a)*29,2880),fposmod(i*197.0-t*13,1720))
		if not bounds.has_point(p): continue
		match current:
			Hero.FIGHTER,Hero.FAN,Hero.ROSE:
				c.draw_line(p,p+Vector2(cos(a),sin(a))*7,Color(tint,0.55),3,true)
			Hero.PILOT: c.draw_line(p,p+Vector2(27,-4),Color(Color.WHITE,0.38),1.6,true)
			_: c.glint(p,2.8+sin(a*3)*1.6,Color(tint,0.38),a)

func draw_prop(c,prop,t:float) -> void:
	var p: Vector2 = prop.pos
	var r: float = prop.radius
	var soft: bool = prop.kind == Venues.CACHE[current]
	var moving: bool = prop.kind == &"truck"
	var tint := Color(Venues.COLORS[current])
	if moving:
		c.draw_dashed_line(prop.origin-Vector2(153,0),prop.origin+Vector2(153,0),Color(Color(INK),0.46),3,10)
		for side in [-1,1]:
			var end: Vector2 = prop.origin+Vector2(153*side,0)
			c.draw_circle(end,5,Color(INK))
			c.draw_circle(end,3,tint)
	c.shadow(p+Vector2(2,r*0.52),r,0.33*r)
	if soft:
		c.draw_arc(p,r+3,0,TAU,40,Color(Color("fff4ac"),0.84),2,true)
		var bob := sin(t*3+prop.phase)*3 if c.fx_enabled else 0.0
		c.glint(p-Vector2(-17,r+5+bob),10,Color(INK))
		c.glint(p-Vector2(-17,r+5+bob),7,Color(GOLD))
	var scale := r/36
	c.draw_texture_rect(art[prop.kind],Rect2(p-Vector2(52,63)*scale,Vector2(104,112)*scale),false)

func court() -> Array:
	var s := ""
	for i in 35:
		var y := i*22-385
		s += rect(-675,y,1350,21,rng_pick(["#dc8958","#e39761","#e89d65","#e49a65"]))
		for j in 8:
			s += line("M%d %d v21 m15 -6 h51"%[-671+171*j+(i*53)%157,y],"#d58453",1)
	for side in [-1,1]:
		var key := rect(-136,-108,184,216,"#bc5345",1,MILK,3)
		key += dot(-136,0,78,"none",MILK,3)+line("M-302 -231 Q20 0 -302 231 M-307 0 h28",MILK,3)
		key += line("M12 -39 v78 M-9 -10 v20",MILK,6)+dot(-12,0,12,"none",GOLD,4)
		s+=at(key,side*586,0,0 if side>0 else 180)
	s += rect(-634,-333,1268,666,"none",1,MILK,4)+line("M0 -332 V332",MILK,4)
	s += dot(0,0,126,"#c66147",MILK,4)+dot(0,0,112,"none","#eea763",3)
	var ball := dot(0,0,32,"#ff812a",INK,4)+line("M-31 0 H31 M0 -31 V31 M-22 -23 Q0 0 -22 23 M22 -23 Q0 0 22 23",INK,3)
	s+=at(ball,0,0,-24,2.85,0.41)
	for x in [-200,200]: s+=at(star(MILK),x,0,0,1.15,0.6)
	var rim := rect(-36,-24,72,48,"#673640",5)+rect(-33,-20,66,18,"#26425d",6,INK,3)+rect(-33,1,66,17,"#f36a42",6,INK,3)
	var board := line("M-23 23 V-12 M23 23 V-12",INK,9)+rect(-38,-42,76,54,"#254055",8,INK,5)
	board += line("M-31 -32 H31",GOLD,4)+line("M-27 -22 h15 v10 h-15 v10 h15 M11 -22 h15 v20 H11 v-20 M-2 -17 h2 M-2 -9 h2",MILK,4)
	var bin := at(ball,-13,-11,22,0.63)+at(ball,14,-14,-42,0.65)+rect(-33,0,66,30,"#5193af",5,INK,4)
	bin+=line("M-25 9 H25 M-25 18 H25 M-16 5 v21 M0 5 v21 M16 5 v21",MILK,3)
	var cart := rect(-39,-17,78,37,"#207e98",6,INK,4)+line("M-38 -12 l-7 -13",INK,6)
	for x in [-23,0,23]: cart+=at(ball,x,-15,24,0.39)
	cart+=line("M-29 7 H29",GOLD,5)+wheels()
	return ["#255871",MILK,s,rim,board,bin,cart]

func rng_pick(colors:Array) -> String:
	return colors[rng.randi_range(0,colors.size()-1)]


func dojo() -> Array:
	var s := rect(-680,-380,1360,760,"#697e63")
	for j in 7:
		for i in 7:
			var slab := rect(-108,-54,216,108,"#a6b879" if (i+j)%2 else "#b6bf82",2,"#516f5b",3)
			slab+=line("M-104 -47 H104 M-104 47 H104","#81995d",3)
			for k in 13: slab+=rect(-99+k*16,-44,1,88,"#a1af70")
			s+=at(slab,(i-3)*216,(j-3)*108)
	var jade := "#32665b"
	var seal := dot(0,0,123,"#dcdc9b",jade,6)+dot(0,0,93,"none",jade,2)
	seal+=path("M0 -75 A75 75 0 0 1 0 75 A38 38 0 0 1 0 0 A38 38 0 0 0 0 -75",jade)
	seal+=dot(0,-38,10,jade)+dot(0,38,10,"#eee4ad")
	for j in 8: seal+=at(line("M-16 -103 h32 M-16 -111 h12 m8 0 h12",jade,4),0,0,45*j)
	s+=at(seal,0,0,-26,1,0.48)
	var leaf := path("M0 0 Q18 -25 52 -20 Q38 -4 0 0","#3a7458")
	for side in [-1,1]:
		for x in range(-615,616,156):
			s+=at(leaf+at(leaf,10,-6,59)+at(leaf,18,-4,-36),x,side*299,x%66-90*side,1.4,0.36)
	var rim := rect(-36,-23,72,48,"#295344",4)+line("M-34 15 H34","#b78c4f",6)+at(leaf,-31,7)+at(leaf,7,9,-9)
	var dummy := rect(-34,12,68,17,"#82503f",6,INK,4)+rect(-14,-48,28,67,"#b96639",9,INK,5)
	dummy+=line("M-7 -40 V9","#ffc072",5)+line("M-35 -25 L33 -10 M-30 4 L30 -30",INK,12)+line("M-35 -25 L33 -10 M-30 4 L30 -30","#efa355",6)+line("M-11 3 h22","#d9413a",8)
	var tiles := ""
	for y in [20,7,-6,-19]: tiles+=at(path("M-34 0 Q0 -13 34 0 L31 12 Q0 3 -31 12Z","#68878c",INK,4)+line("M-26 0 Q0 -8 26 0",MILK,3),0,y)
	var lion := rect(-40,11,80,19,"#658c7a",5,INK,4)
	for j in 10: lion+=dot(26*cos(j*TAU/10),-12+24*sin(j*TAU/10),11,"#54857c",INK,3)
	lion+=dot(0,-11,24,"#aad5ad",INK,3)+line("M-17 -20 l12 4 M17 -20 l-12 4",INK,5)+dot(0,-2,11,GOLD,INK,3)+line("M-8 21 h16",GOLD,4)
	return ["#29463c","#ffeab1",s,rim,dummy,tiles,lion]

func club() -> Array:
	var cyan := "#62e4fa"
	var pink := "#ff6ad3"
	var s := rect(-676,-376,1352,752,"#443466")
	for j in range(-7,8):
		s += line("M-674 %d h1348"%(52*j),"#604477")
	for i in range(-12,13): s+=line("M%d -374 v748"%(i*52),"#604477")
	for i in range(-54,55):
		var h := 14+absf(sin(i*0.27))*rng.randf_range(20,166)
		s+=rect(i*12-4,-h*0.5,8,h,"#714c92",3)
	var disc := dot(0,0,150,"#2f264f","#a05dba",4)
	for i in 9: disc+=dot(0,0,78+i*8,"none","#594275",2)
	disc+=path("M-142 -26 L-123 -76 -66 -40 -75 -13Z M142 26 L123 76 66 40 75 13Z","#7855a1")
	disc+=dot(0,0,68,"#ac4787")+dot(0,0,18,"#30234f")
	s+=at(disc,0,0,0,1,0.78)
	for side in [-1,1]:
		s+=at(line("M-668 -240 H-220 L-155 -180 H155 L220 -240 H668 M-650 -255 H-235",cyan if side>0 else pink,4),0,0,90*(1-side),1,0.45)
	var rim := rect(-35,-17,70,36,"#21182f",7,INK,3)
	for j in 5: rim+=dot(-24+12*j,0,4,pink if j%2 else cyan)
	var amp := rect(-33,-48,66,78,"#352a55",7,INK,5)+line("M-21 -37 H21",pink,4)
	for y in [-21,7]: amp+=dot(0,y,12 if y<0 else 19,INK,cyan,3)+dot(0,y,6,pink)
	var vinyl := dot(0,0,33,"#26223a",INK,5)+dot(0,0,26,"none",cyan,2)+dot(0,0,15,pink)+dot(0,0,5,MILK)+line("M-25 -13 l10 -10 M15 21 l9 -10",MILK,4)
	var drum := rect(-39,6,78,20,pink,6,INK,4)+wheels()
	for x in [-26,26]: drum+=rect(x-12,-26,24,26,cyan,4,INK,4)
	drum+=dot(0,-4,25,pink,INK,5)+dot(0,-4,19,MILK,INK,3)+at(star("#a958bb"),0,-5,0,0.8)
	return ["#251c39",pink,s,rim,amp,vinyl,drum]

func parade() -> Array:
	var mint := "#80efca"
	var s := rect(-674,-375,1348,750,"#30797d")
	for j in range(-10,11): s+=line("M%d -376 l-384 752"%(j*90+192),"#388686",36)
	var ribbon := "M-675 0 C-425 -230 -239 127 0 0 S425 -230 675 0"
	s+=line(ribbon,"#205d71",224)+line(ribbon,"#e4c476",208)+line(ribbon,"#38858a",201)+line(ribbon,"#4b9691",177)
	for side in [-1,1]:
		for i in range(-10,11):
			s+=at(star("#fde895" if i%2 else mint),i*65,side*270+52*sin(0.63*i),i*13,0.72,0.52)
	var badge := dot(0,0,101,"#236476",mint,4)
	for i in 24: badge+=at(rect(-3,-125,6,14,GOLD,2),0,0,15*i)
	s+=at(badge+at(star("#e9d896"),0,0,0,4),0,0,0,1,0.55)
	var flags := line("M-37 -17 H37",INK,4)+path("M-31 -16 L-13 19 0 -16Z","#fd7381",INK,2)+path("M4 -16 L18 17 33 -16Z",GOLD,INK,2)
	var wall := line("M-23 18 V-19 M23 18 V-19",INK,9)+rect(-38,-38,76,52,"#20546b",8,INK,5)+rect(-32,-32,64,40,"none",5,mint,3)+at(star(GOLD),0,-13,0,0.8)
	for x in [-23,23]: wall+=dot(x,-12,4,MILK)
	var lights := ""
	for i in [-1,0,1]: lights+=at(rect(-6,-32,12,53,[mint,GOLD,"#ff82af"][i+1],6,INK,3)+rect(-6,6,12,20,MILK,3,INK,3)+line("M-1 -24 v18",MILK,3),i*13,0,22*i)
	var cart := wheels()+rect(-38,-9,76,29,"#ea587a",9,INK,4)+line("M-27 5 H27",GOLD,6)
	for j in [-1,1]: cart+=at(flags,j*19,-18,j*10,0.56)
	cart+=at(star(INK),0,-12,0,1.45)+at(star(GOLD),0,-12,0,1.17)
	return ["#21405c",mint,s,flags,wall,lights,cart]

func server_room() -> Array:
	var cyan := "#61e3ff"
	var s := rect(-674,-374,1348,748,"#273f64")
	for j in range(-4,5):
		for i in range(-7,8):
			s+=rect(90*i-44,90*j-44,87,87,"#334e76",6)+rect(90*i-36,90*j-36,4,4,"#567399",2)
	var trace := ""
	for i in 6:
		trace+=at(line("M-660 0 H-220 L-157 -63 H-66","#4a8fac" if i%2 else "#41678c",3)+dot(-65,-63,5,"#78b3d3"),0,10*i-24)
	for i in 4:
		s+=at(trace,0,0,90*i)
	var chip := rect(-92,-92,184,184,"#24365c",16,"#639bb8",4)+rect(-75,-75,150,150,"#305179",9)
	for j in 9: chip+=rect(-82+j*19,-111,10,19,"#76b6ba")+rect(-82+j*19,92,10,19,"#76b6ba")
	s+=at(chip+path("M12 -56 L-40 9 H-4 L-16 54 41 -15 H6Z","#569cbd"),0,0,0,1,0.86)
	var edge := rect(-37,-21,74,42,"#142740",5,INK,2)
	for i in 5: edge+=rect(-28+12*i,-13,6,26,"#436380",2)+dot(-25+12*i,-8,2,cyan)
	var server := rect(-31,-49,62,78,"#5e779c",6,INK,5)
	for j in 4: server+=at(rect(-24,-7,48,14,"#132942",3)+dot(-15,0,3,cyan)+line("M-5 0 h20","#79a1b8",3),0,-36+17*j)
	var bolt := path("M5 -20 L-13 3 H-2 L-6 19 14 -5 H3Z",MILK,INK,2)
	var cell := rect(-11,-40,22,14,MILK,4,INK,4)+rect(-25,-30,50,61,"#1a6a91",9,INK,5)+rect(-19,-23,38,47,"#45e6ba",4)+bolt
	var bot := wheels()+rect(-34,-28,68,48,"#9cd4ef",13,INK,5)+rect(-26,-20,52,26,"#172443",8)+line("M-12 -12 v8 M12 -12 v8",cyan,6)+line("M0 -28 v-10",INK,5)+dot(0,-40,6,"#ff6078",INK,3)
	return ["#13203d",cyan,s,edge,server,cell,bot]

func garden() -> Array:
	var rose := "#c85b68"
	var heart := path("M0 24 C-56 -10 -18 -39 0 -16 C18 -39 56 -10 0 24Z",rose)
	var flower := ""
	for i in 5: flower+=at(dot(0,-12,10,"#ffe6cd"),0,0,i*72)
	flower+=dot(0,0,7,"#eda643")
	var s := rect(-675,-376,1350,752,"#ecb797")
	for j in range(-7,8):
		for i in range(-9,10):
			s+=path("M%d %d l40 -26 40 26 -40 26Z"%[i*80-40,j*52],"#f1c4a2")
	var walk := "M-681 -166 Q-343 -277 0 0 T681 166 M-681 166 Q-343 277 0 0 T681 -166"
	s+=line(walk,"#cc826c",122)+line(walk,"#ffe1b3",116)+line(walk,"#df9982",106)
	for j in range(-9,10):
		for side in [-1,1]:
			s+=at(flower,j*69,side*(308+23*sin(j)),j*13,rng.randf_range(0.55,1.42),0.7)
	s+=at(rect(-118,-76,236,152,"#ffe5be",10,rose,6)+line("M-110 69 L-12 -5 M110 69 L12 -5 M-112 -70 L0 14 112 -70",rose,6)+at(heart,0,8,0,1.7),0,0,-9,1,0.52)
	var hedge := dot(-15,0,26,"#477959")+dot(17,-1,25,"#6b995f")+at(flower,-4,0,0,0.85)
	var box := rect(-33,17,66,12,"#814055",5,INK,4)+rect(-25,-40,50,60,rose,9,INK,5)+rect(-32,-32,64,12,"#fc8492",4,INK,4)+line("M-14 -9 h28",INK,6)+at(heart,0,6,0,0.38)
	var gift := rect(-30,-17,60,45,"#ec6780",6,INK,4)+rect(-35,-24,70,14,"#ff9bb4",4,INK,4)+rect(-6,-21,12,48,MILK)+line("M0 -23 Q-31 -48 -24 -28 Q-20 -21 0 -23 Q31 -48 24 -28 Q20 -21 0 -23",GOLD,6)
	var van := wheels()+path("M-40 18 V-25 H10 V-12 H26 L40 4 V18Z",rose,INK,4)+rect(-33,-18,36,27,MILK,4)+at(heart,-15,-4,0,0.45)+path("M16 -7 H24 L32 3 H16Z","#a9efed")
	return ["#86516a","#ffefbf",s,hedge,box,gift,van]

func studio() -> Array:
	var sand := "#f9db9d"
	var s := rect(-674,-374,1348,748,"#646179")
	for i in range(-9,10): s+=rect(i*78,-375,2,750,"#6f6c82")
	for j in range(-5,6): s+=rect(-675,j*78,1350,2,"#6f6c82")
	var strip := rect(-705,-43,1410,86,"#363644")
	for x in range(-698,699,22):
		strip+=rect(x,-36,12,7,sand,2)+rect(x,29,12,7,sand,2)
	for i in range(-7,8): strip+=rect(i*100-46,-23,92,46,"#8d8192",3)
	for side in [-1,1]: s+=at(strip,0,245*side,-8,1,0.62)
	var frame := line("M-257 -69 v-48 h71 M257 -69 v-48 h-71 M-257 69 v48 h71 M257 69 v48 h-71",sand,5)
	var aperture := dot(0,0,102,"none",sand,4)+dot(0,0,95,"none",sand,2)
	for i in 6: aperture+=at(path("M-42 -85 Q1 -110 42 -85 L-31 -8Z",sand),0,0,i*60)
	s+=at(frame+aperture,0,0,0,1,0.43)
	var edge := rect(-35,-23,70,46,"#303043",6,INK,3)
	for x in [-19,0,19]: edge+=dot(x,0,8,"#ffae55")+dot(x,0,5,MILK)
	var lens := dot(0,0,22,"#23628a",INK,5)+dot(0,0,14,"#263451",MILK,2)+dot(-6,-6,5,"#8ffafa")
	var camera := line("M-26 27 L0 -10 26 27 M0 -10 V27",INK,7)+rect(-35,-39,70,44,"#b0a5a4",7,INK,5)+rect(-16,-48,32,11,INK,3)+at(lens,0,-16)+dot(25,-29,4,"#ff554a")
	var flash := rect(-18,-5,36,34,"#50547b",6,INK,5)+rect(-32,-30,64,34,sand,8,INK,5)+rect(-22,-22,44,18,MILK,3)+at(shine("#fffdf4"),0,-16,0,1.85)+dot(0,16,6,GOLD)
	var dolly := wheels()+rect(-40,3,80,16,"#e87f4e",5,INK,4)+rect(-24,-24,41,27,sand,4,INK,3)+path("M17 -16 L37 -28 V0 L17 -6Z","#627091",INK,4)
	for x in [-14,10]: dolly+=dot(x,-30,12,"#878391",INK,4)+dot(x,-30,4,INK)
	return ["#342f47",sand,s,edge,camera,flash,dolly]

func depot() -> Array:
	var amber := "#efa749"
	var s := rect(-675,-375,1350,750,"#786862")
	var plate := rect(-68,-51,136,102,"#897872",6,"#66595a",2)+line("M-58 -46 H57","#a08d81",2)
	for x in [-57,57]:
		for y in [-40,40]: plate+=dot(x,y,2.4,"#5b5052")
	for j in range(-4,5):
		for i in range(-5,6): s+=at(plate,138*i,j*104)
	var stripe := rect(-673,-14,1346,28,"#413747")
	for i in range(-23,23): stripe+=path("M%d 12 l12 -24 h16 l-12 24Z"%(i*28),amber)
	for side in [-1,1]:
		s+=at(stripe,0,201*side,0,1,0.65)
		for i in range(-5,6): s+=rect(i*121-51,side*292-48,102,96,"none",3,"#ba986e",3)
		for i in 6:
			s+=at(path("M-26 -33 L0 0 -26 33 -7 33 19 0 -7 -33Z",amber),side*(175+i*67),0,90*(1+side),1,0.45)
	var badge := path("M0 -104 L87 -71 V0 Q80 69 0 104 Q-80 69 -87 0 V-71Z","#5b5357",amber,7)
	s+=at(badge+line("M-39 -4 L-7 28 40 -34",amber,17),0,0,0,1,0.52)
	var edge := rect(-35,-22,70,44,"#55454a",5,INK,3)+rect(-29,-16,58,9,amber,2)+line("M-19 3 h38 M-19 11 h38",INK,4)
	var rack := rect(-33,-45,66,68,"#64596b",3,INK,5)+line("M-25 -40 L24 18 M25 -40 L-24 18",MILK,5)+rect(-38,-16,76,18,amber,2,INK,4)
	for x in [-26,-6,14]: rack+=path("M%d 0 l8 -14 h10 l-8 14Z"%x,INK)
	var shield := rect(-30,-26,60,55,"#477e99",5,INK,5)+line("M-22 -18 H22",MILK,4)+at(badge,0,4,0,0.22)+line("M-9 3 h18 M0 -6 v18",MILK,4)
	var lift := rect(-32,-30,36,44,"#88c9d2",3,INK,5)+rect(-39,-4,59,26,amber,6,INK,4)+line("M21 -30 V17 H43",INK,7)+line("M-36 -30 H8",amber,6)+wheels()
	return ["#463945",amber,s,edge,rack,shield,lift]

func runway() -> Array:
	var white := "#eaffff"
	var puff := dot(-17,3,17,white)+dot(0,-7,23,white)+dot(19,3,16,white)+rect(-24,0,49,19,white,9)
	var s := rect(-674,-374,1348,748,"#63a7c0")
	for i in 47:
		s+=at(puff,rng.randi_range(-655,655),rng.randi_range(-360,360),0,rng.randf_range(0.6,2.1),0.24)
	var lane := rect(-715,-107,1430,214,"#457ca2",2,white,4)
	for i in range(-9,10):
		lane+=rect(i*82-24,-3,48,6,white,1)
		for side in [-1,1]: lane+=rect(i*82,-3+side*91,26,5,GOLD,1)
	for side in [-1,1]:
		for j in 5: lane+=rect(500*side-42,-75+30*j,86,19,white,2)
	s+=at(lane,0,0,5,1,0.8)
	var plane := path("M-35 -20 L40 -4 -17 30 -13 5Z",white,"#26557e",4)+path("M-13 5 L40 -4 -5 13 -17 30Z","#87c8ec","#26557e",2)
	s+=dot(0,0,110,"#5594b4",white,3)+at(plane,0,0,-22,2.28,0.62)
	var rim := at(puff,0,7,0,1.2,0.86)+dot(0,-14,7,GOLD,INK,3)
	var tower := rect(-32,17,64,13,"#59788c",5,INK,4)+path("M-23 17 L-13 -27 H13 L23 17Z",white,INK,4)+line("M-14 6 H14 M-11 -12 H11","#ef6150",9)
	tower+=rect(-24,-43,48,20,"#6bdddf",4,INK,4)+line("M-26 -44 H26 M0 -44 v-10",INK,5)+dot(0,-53,5,GOLD,INK,3)
	var sock := rect(-30,18,47,12,"#44789a",4,INK,4)+line("M-15 17 V-37",INK,6)+path("M-15 -34 L39 -21 V-8 L-15 -4Z","#ff6045",INK,4)+line("M-3 -27 V-8 M18 -23 v12",MILK,8)
	return ["#4593b9",white,s,rim,tower,sock,at(plane,0,-5,-10,1.1)]

func tea_garden() -> Array:
	var rose := preload("res://scripts/rose_art.gd").rose()
	var tile := path("M0 -27L54 0 0 27 -54 0Z","#77aaa5","#5b9796",1.2)
	tile += path("M0 -6L10 0 0 6 -10 0Z","#9cc0b2")
	var floor_art := ""
	for row in range(-14,15):
		for col in range(-6,7):
			floor_art += at(tile,108*col+54*(row%2),27*row)
	# Four curved promenades surround a rose window.
	for angle in [0,180]:
		var route := "M-700 -206C-452 -285 -369 -36 -175 -133Q0 -221 175 -133C369 -36 452 -285 700 -206"
		floor_art += at(line(route,"#508989",77)+line(route,"#e4bc97",70)+line(route,"#ba8a7d",60)+line(route,"#d5a08a",56),0,0,angle)
		for side in [-1,1]:
			var bed := rect(-89,-38,178,76,"#397677",38,"#ffe4a5",3)
			bed += rect(-82,-31,164,62,"none",30,"#72a77d",7)
			for i in 5: bed += at(rose,31*i-62,6*sin(i*4),23*i,0.67)
			floor_art += at(bed,side*345,-290,angle+side*14,1,0.78)
	var medallion := dot(0,0,121,"#568592","#ffe2a1",3)+dot(0,0,114,"none","#ffe2a1",1.5)
	for i in 12:
		medallion += at(path("M0 0Q-48 -59 0 -108Q48 -59 0 0Z","#9e889a" if i%2 else "#c28798","#ecc5a6",1.8),0,0,30*i)
	medallion += dot(0,0,43,"#527787","#ffda98",3)+at(rose,0,3,-12,1.55)
	floor_art += at(medallion,0,0,0,1,0.76)
	var border := path("M-38 1Q0 43 38 1L38 -6H-38Z","#344e65",INK,3)+at(rose,0,1,0,0.92)
	var arch := line("M-27 16V-20Q0 -59 27 -20V16M-26 -12L24 14M24 -12L-26 14",INK,12)
	arch += line("M-27 16V-20Q0 -59 27 -20V16M-26 -12L24 14M24 -12L-26 14",GOLD,5)
	arch += rect(-35,5,70,19,"#4b618c",6,INK,4)+line("M-28 13H28",MILK,3)
	for side in [-1,1]: arch += at(rose,side*24,-20,side*28,0.87)
	arch += at(rose,0,-37,0,1.12)
	var cup := dot(26,-8,14,GOLD,INK,4)+dot(26,-8,6,"#43777b",INK,2)
	cup += rect(-35,12,70,12,MILK,6,INK,4)+rect(-28,-25,55,42,"#fff4f1",14,INK,4)
	cup += rect(-29,-29,57,14,"#c16145",7,INK,4)+at(rose,0,1,0,0.58)
	cup += line("M-7 -34Q-14 -39 -6 -46M8 -34Q1 -41 9 -48",MILK,4)
	var cart := wheels()+rect(-40,3,80,13,"#ee6182",5,INK,4)
	cart += line("M-36 6V-26H-45M34 6V-25",INK,6)+rect(-40,-25,80,9,GOLD,4,INK,3)
	for i in 3:
		cart += rect(-31+i*22,-11,19,12,["#ffb8ca","#97ddc9","#fda956"][i],5,INK,2)
		cart += dot(i*22-22,-13,4,"#ff4063",INK,2)
	cart += at(cup,0,-38,0,0.48)
	return ["#48727b","#ffdb9a",floor_art,border,arch,cup,cart]

func night_market() -> Array:
	var f := rect(-660,-360,1320,720,"#3a2320",18,"#ff7849",4)
	for i in range(-5,6): f += line("M%d -350V350"%(i*120),"#4f2e28",2)
	var rim := rect(-28,-4,56,12,"#ff7849",5,INK,3)
	var stove := rect(-34,-28,68,54,"#8a3827",10,INK,4)+dot(0,-4,22,"#ff5436",GOLD,3)
	var jar := rect(-20,-24,40,48,"#c73a25",12,INK,4)+rect(-14,-30,28,10,GOLD,4,INK,3)
	var cart := wheels()+rect(-38,-14,76,26,"#e6683c",6,INK,4)
	return ["#2d1918","#ff7849",f,rim,stove,jar,cart]

func rooftop_dj() -> Array:
	var f := rect(-660,-360,1320,720,"#241b3f",18,"#c77dff",4)
	for i in range(-5,6): f += line("M%d -350V350"%(i*120),"#36285c",2)
	var rim := rect(-28,-4,56,12,"#60f9f1",5,INK,3)
	var tower := rect(-26,-38,52,64,"#1c1330",8,INK,4)+dot(0,-12,16,"#c77dff",MILK,2)
	var tube := rect(-10,-32,20,56,"#60f9f1",10,INK,4)
	var rig := wheels()+rect(-38,-14,76,26,"#8d4be6",6,INK,4)
	return ["#1a122e","#c77dff",f,rim,tower,tube,rig]

func holo_hall() -> Array:
	var f := rect(-660,-360,1320,720,"#1c2f4a",18,"#60d8ff",4)
	for i in range(-5,6): f += line("M%d -350V350"%(i*120),"#2b456b",2)
	var rim := rect(-28,-4,56,12,"#ffda49",5,INK,3)
	var pillar := rect(-24,-40,48,66,"#27496d",6,INK,4)+rect(-16,-28,32,20,"#60d8ff",4,INK,2)
	var box := rect(-26,-20,52,40,"#d8e8f8",6,INK,4)+line("M-26 0H26","#ff5458",5)
	var car := wheels()+rect(-38,-14,76,26,"#3d7ea6",6,INK,4)
	return ["#132238","#60d8ff",f,rim,pillar,box,car]
