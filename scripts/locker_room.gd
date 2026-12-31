extends RefCounted

const Heroes = preload("res://scripts/hero_catalog.gd")
const Art = preload("res://scripts/chick_art.gd")
const SetArt = preload("res://scripts/backstage_set.gd")
const Id = Heroes.Id
const Venues = preload("res://scripts/venues.gd")
const BACK := Rect2(18,15,111,42)
const DANGER_PREV := Rect2(943,551,44,40)
const DANGER_NEXT := Rect2(1193,551,44,40)
const GO := Rect2(935,614,310,74)
const CHANGE := Rect2(833,610,176,56)
const DARK := Color("311e36")
const MILK := Color("fff4da")
const POS := [
	Vector2(264,376),Vector2(92,376),Vector2(733,180),
	Vector2(360,182),Vector2(166,572),Vector2(175,182),
	Vector2(368,572),Vector2(780,376),Vector2(777,572),Vector2(436,376),
	Vector2(545,182),Vector2(608,376),Vector2(570,572),
]
# Spatial order only. Save IDs and number keys keep their original meaning.
const ORDER := [Id.FAN,Id.LEADER,Id.ALCHEMIST,Id.ROCKER, Id.FIGHTER,Id.TRAINEE,Id.ROSE,Id.DJ,Id.STAGEHAND, Id.GRINDER,Id.PHOTOGRAPHER,Id.MARSHAL,Id.PILOT]
const KEYS := ["1","2","3","4","5","6","7","8","9","0","Z","X","C"]
const FRAMES := 8
var backdrop: Texture2D
var seats := SpriteFrames.new()
var mirror := SpriteFrames.new()
var selected := 0
var preview := -1
var focus_since := 0.0

static func slot(i: int) -> Rect2:
	return Rect2(POS[i]-Vector2(83,79),Vector2(166,174))

func focused() -> int:
	return preview if preview>=0 else selected

func point(i: int, t: float) -> void:
	if i==preview: return
	if i!=focused(): focus_since = t
	preview = i

func choose(i: int, t: float) -> void:
	if i!=focused(): focus_since = t
	selected = posmod(i,Heroes.NAMES.size())
	preview = -1

func navigate(step: int, t: float) -> void:
	if absi(step)==3:
		# The middle row has an extra seat. Keep the original vertical lanes.
		var lanes := [[Id.FAN,Id.FIGHTER,Id.GRINDER],[Id.LEADER,Id.TRAINEE,Id.PHOTOGRAPHER],[Id.ALCHEMIST,Id.ROSE,Id.MARSHAL],[Id.ROCKER,Id.STAGEHAND,Id.PILOT]]
		if focused()==Id.DJ:
			choose(Id.ALCHEMIST if step<0 else Id.MARSHAL,t)
			return
		for lane in lanes:
			if focused() in lane:
				choose(lane[posmod(lane.find(focused())+signi(step),3)],t)
				return
	choose(ORDER[posmod(ORDER.find(focused())+step,ORDER.size())],t)

func at(p: Vector2) -> String:
	if BACK.has_point(p): return "back"
	if DANGER_PREV.has_point(p): return "danger-"
	if DANGER_NEXT.has_point(p): return "danger+"
	if GO.has_point(p): return "action"
	for i in Heroes.NAMES.size():
		if slot(i).has_point(p): return "hero"+str(i)
	return ""

func prepare(motion) -> void:
	if backdrop: return
	backdrop = SetArt.texture()
	var art := Art.new()
	for id in Heroes.NAMES.size():
		art.hero_id = id
		for pose in 2:
			for frame in FRAMES:
				var a := frame*TAU/FRAMES
				var s := _figure(art,id,a,pose==1)
				motion._cache("default",art.document(s),0.75,seats)
	motion._flush(seats)
	art.hero_id = Id.FAN
	for frame in FRAMES:
		var a := frame*TAU/FRAMES
		var head := art._hero_head(4*sin(a),float(frame==7),0.6,false)
		motion._cache("default",art.document(head+_brush(art,a)),0.5,mirror)
	motion._flush(mirror)

func _brush(art: Art, a: float) -> String:
	var brush := art._path("M50 176L87 123","#ffb784",13)
	brush += art._path("M71 137L84 119","#ffd179",9)
	brush += art._oval(89,117,17,16,"#ff98aa",4)
	brush += art._oval(93,112,11,7,"#ffded5")
	return art._group(brush,6*cos(a),6*sin(a))

func _figure(art: Art, id: int, a: float, active: bool) -> String:
	if id==Id.ROSE: return Art.Rose.figure(art,"signature" if active else "idle",a/TAU)
	var swing := sin(a)
	var amp := 1.5 if active else 1.0
	var nod := swing*4*amp
	var arm := -16+9*swing
	var other := -14+8*cos(a)
	var prop := Heroes.Style.prop(id,a)
	var feet := art._legs(0,0,0,false)
	if id in [Id.GRINDER,Id.FAN,Id.PILOT]:
		feet = art._foot(172,208+8*swing,143,-28+14*swing,true)
		feet += art._foot(79,213-7*swing,105,-22-15*swing,false)
	match id:
		Id.TRAINEE:
			arm = 17+absf(swing)*24
			other = 17-absf(swing)*35*amp
		Id.FIGHTER:
			arm = 14+swing*16
			other = -5+12*cos(a)
			# A spare varsity jacket on a wire hanger, pulled up for a fitting.
			prop = art._group(Heroes.Style._ink("""
			<path d="M111 136q-2 -16 12 -12q10 6 -2 14l-45 21h89l-43 -21" fill="none"/>
			<path d="M103 143L66 157 47 197 68 207 82 185 79 222H162L160 185 174 206 196 196 176 155 138 143Q119 162 103 143Z" fill="#d64243"/>
			<path d="M102 144L119 168 140 144M119 168V222M80 212H161" fill="none" stroke="#ffcc62"/>
			<path d="M139 171v18m-7 -18h14m-14 18h14" stroke="#fff3d9"/>
			"""),7*swing,6+10*cos(a)*amp)
		Id.ROCKER:
			feet = art._foot(144,220,148,-7,true)+art._foot(165,209+5*swing,97,-16,false)
			arm = 183+4*swing
			other = 173+4*swing
			nod = 6+6*swing*amp
		Id.LEADER:
			prop = art._pivot(prop,63,160,8+10*swing*amp)
			other = -36-16*swing*amp
		Id.GRINDER:
			nod = 9+5*swing
			arm = -10+6*sin(a*3)
		Id.FAN:
			arm = 21+9*swing
			prop = _brush(art,a)
		Id.PHOTOGRAPHER:
			feet = art._foot(174,203,142,-18,true)+art._foot(83,203,113,0,false)
			prop = art._group(prop,35, -15-27*cos(a))
			arm = 5+18*cos(a)
		Id.STAGEHAND:
			other = -40+13*swing*amp
			prop = art._group(prop,5,3+7*swing)
		Id.PILOT:
			arm = 11+18*swing
			prop = art._group(prop,4,-12-19*swing)
	var s := feet
	if id!=Id.ROCKER: s += art._wing(false,true,164,154,other,0.84)
	s += art._jersey()
	var blink := float(a>5 and not active)
	s += art._pivot(art._hero_head(4*swing,blink,0.6+absf(swing)*0.28,false),130,132,nod)
	if id==Id.ROCKER: s += art._wing(false,true,166,173,other,0.95)
	s += art._wing(false,false,85,175 if id==Id.ROCKER else 160,arm,0.91)
	return s+prop

func _actor(c, i: int, t: float) -> void:
	var active := i==focused()
	var beat := t*(5.4 if active else 3.1)+i*1.8
	var k := int(beat*FRAMES/TAU)%FRAMES
	var pos: Vector2 = POS[i]
	var lift := smoothstep(0.0,0.14,t-focus_since) if active else 0.0
	var p := pos+Vector2(0,-lift*5+sin(beat)*2)
	var size := 137.0+lift*16
	var flip := i in [Id.ROCKER,Id.PILOT,Id.STAGEHAND]
	var lean := 0.20 if i==Id.ROCKER else 0.0
	if i==Id.FAN:
		c.xform(Vector2(198,98),0,Vector2(-1,1))
		c.draw_texture_rect(mirror.get_frame_texture("default",k),Rect2(-61,-61,122,122),false,Color("dcfcffcf"))
		c.reset_xform()
	if i not in [Id.PILOT,Id.FAN,Id.GRINDER]:
		c.shadow(pos+Vector2(-9,52),59,15)
		c.shadow(pos+Vector2(0,50),39,9)
	if active:
		c.xform(pos+Vector2(0,47),0,Vector2(1,0.32))
		c.draw_circle(Vector2.ZERO,83,Color("ffda522b"),true,-1,true)
		c.draw_arc(Vector2.ZERO,81,0,TAU,68,c.GOLD,6,true)
		c.reset_xform()
		c.glint(p+Vector2(-68,-40+4*sin(beat)),10,c.GOLD)
		c.glint(p+Vector2(62,-55+4*cos(beat)),7,MILK)
	var frame := (i*2+int(active))*FRAMES+k
	var transform := Transform2D(lean,p).scaled_local(Vector2(-1 if flip else 1,0.96)*size/256.0).translated_local(Vector2(-128,-128))
	c.draw_set_transform_matrix(transform)
	c.draw_texture_rect(seats.get_frame_texture("default",frame),Rect2(0,0,256,256),false)
	if c.wears_crown() and c.profile.is_hero_unlocked(i): c.draw_crown()
	c.reset_xform()
	match i:
		Id.TRAINEE:
			c.pose("ball",0,p+Vector2(68,37-absf(sin(beat))*61),49,false,beat)
		Id.ROCKER:
			c.word("♪",p+Vector2(-59,-38+8*sin(beat)),30,Color("ff98c8"),4)
		Id.GRINDER:
			c.glint(p+Vector2(-31+sin(beat)*10,18),7,c.MINT,beat)
		Id.PHOTOGRAPHER:
			if k==0 and c.fx_enabled: c.glint(p+Vector2(-13,-12),17,MILK,beat)
		Id.FAN:
			if active: c.heart(p+Vector2(61,-42+5*sin(beat)),true)

func _nameplate(c, i: int, p: Vector2, active: bool) -> void:
	var locked: bool = not c.profile.is_hero_unlocked(i)
	var chosen := i==selected
	var tint: Color = c.GOLD if active else (c.MINT if chosen else MILK)
	c.rounded(Rect2(p-Vector2(74,16),Vector2(148,33)),16,tint if active or chosen else DARK,2,DARK if active or chosen else Color("b17166"))
	c.word(Heroes.NAMES[i],p+Vector2(11,0),18,DARK if active or chosen else MILK)
	var badge := p-Vector2(53,0)
	var ink := MILK if active or chosen else DARK
	c.draw_circle(badge,12,DARK if active or chosen else Color("f4c38c"),true,-1,true)
	if locked:
		c.draw_arc(badge-Vector2(0,1),4,PI,TAU,12,ink,2,true)
		c.rounded(Rect2(badge-Vector2(6,1),Vector2(12,8)),2,ink)
	else:
		c.word(KEYS[i],badge,15,ink,0,true)
	if chosen:
		c.draw_circle(p+Vector2(67,-13),11,DARK,true,-1,true)
		c.flat_line(p+Vector2(62,-13),p+Vector2(66,-9),3,c.MINT)
		c.flat_line(p+Vector2(66,-9),p+Vector2(72,-17),3,c.MINT)

func _dossier(c, id: int) -> void:
	var starter: int = Heroes.STARTERS[id]
	var unlocked: bool = c.profile.is_hero_unlocked(id)
	c.draw_rect(Rect2(900,0,380,720),DARK)
	c.draw_rect(Rect2(900,0,4,720),Color("e19961"))
	c.word(Venues.NAMES[id],Vector2(998,26),23,Color(Venues.COLORS[id]))
	c.word("击破%s · %s"%[Venues.SOFT[id],Venues.BONUS[id]],Vector2(998,57),14,MILK)
	c.rounded(Rect2(920,85,340,438),22,Color("ac6359"))
	c.rounded(Rect2(920,80,340,438),22,MILK)
	var tone := Color(Heroes.Style.COLORS[id]).lerp(MILK,0.45)
	c.rounded(Rect2(931,91,318,109),15,tone)
	c.word(Heroes.NAMES[id],Vector2(1023,122),28,DARK)
	c.rounded(Rect2(1110,105,121,36),16,DARK)
	c.word(Heroes.TITLES[id],Vector2(1170,123),18,c.GOLD)
	var stats := ["生命 %d"%Heroes.BASE_HP[id],"防御 %d"%Heroes.BASE_DEF[id],"移速 %d"%roundi(255*Heroes.SPEED[id])]
	for j in stats.size():
		c.word(stats[j],Vector2(987+j*103,170),17,DARK)
	var recipe: Array = Heroes.Gear.RECIPES.get(starter,[])
	var items := [starter]
	if not recipe.is_empty(): items.append(recipe[0])
	for j in items.size():
		var x := 1010+160*j if items.size()>1 else 1090
		c.word("初始武器" if j==0 else "进化饰品",Vector2(x,222),16,c.CARAMEL)
		c.item(items[j],Vector2(x,264),57)
		c.word(Heroes.Gear.NAMES[items[j]],Vector2(x,311),18,DARK)
	if items.size()==2: c.word("+",Vector2(1090,266),27,c.CARAMEL)
	c.draw_dashed_line(Vector2(941,337),Vector2(1239,337),Color("d8a481"),2,7)
	for row in 2:
		var y := 383+77*row
		var cost := row==1 and id!=Id.TRAINEE
		c.rounded(Rect2(939,y-15,53,30),10,Color("ffa28b") if cost else Color("74e5bc"))
		c.word("代价" if cost else "优势",Vector2(966,y),16,DARK)
		var line: String = Heroes.TRADE[id] if row else Heroes.BENEFIT[id]
		var lines: PackedStringArray = c._wrap(line,237,17)
		for j in lines.size():
			c.draw_string(c.font,Vector2(1002,y+6+24*j-12*(lines.size()-1)),lines[j],HORIZONTAL_ALIGNMENT_LEFT,-1,17,DARK)
	c._secondary(DANGER_PREV,"danger-","−",24)
	c._secondary(DANGER_NEXT,"danger+","+",24)
	c.word("出道考核  %d"%c.profile.danger,Vector2(1090,570),21,MILK)
	var caption := "确认出战" if unlocked else "解锁 · %d 羽毛"%int(c.profile.HERO_COSTS[id])
	c.primary_button(GO,caption,c.hover=="action")
	if not unlocked: c.word("持有 %d 金羽毛"%c.profile.feathers,Vector2(1090,705),15,MILK)

func _header(c) -> void:
	c._secondary(BACK,"back","返回首页",17)
	c.word("后台更衣室",Vector2(448,41),32,Color("ffe399"),4)

func draw_actors(c, t:float, with_ui:=false) -> void:
	c.draw_texture_rect(backdrop,Rect2(0,0,900,720),false)
	if with_ui: _header(c)
	if c.fx_enabled:
		for j in 15:
			var a := t*0.8+j*4.13
			var mote := Vector2(448+sin(j*2.31)*84+cos(a)*11,85+fposmod(j*91-t*16,230))
			c.draw_circle(mote,1.6,Color(1,0.96,0.68,0.4+sin(a)*0.33),true,-1,true)
	for i in ORDER:
		_actor(c,i,t)
		if with_ui: _nameplate(c,i,POS[i]+Vector2(0,78),i==focused())

func draw(c, t:float, actors_drawn:=false) -> void:
	if not actors_drawn:
		draw_actors(c,t,true)
	else:
		_header(c)
		for i in ORDER: _nameplate(c,i,POS[i]+Vector2(0,78),i==focused())
	_dossier(c,focused())
