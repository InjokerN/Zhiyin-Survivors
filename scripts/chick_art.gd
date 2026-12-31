extends RefCounted

# Vector artwork in a 256-unit square. Positive X is the direction of travel.
# Select the appearance when building a frame set, never in the draw loop.
const Rose = preload("res://scripts/rose_art.gd")
const Style = preload("res://scripts/hero_style.gd")
const INK := "#341b24"
const DEFS := """<defs>
<linearGradient id="down" x2="0%" y2="100%"><stop stop-color="#fff792"/><stop offset=".42" stop-color="#ffdf39"/><stop offset="1" stop-color="#ffb119"/></linearGradient>
<linearGradient id="hair" x2="15%" y2="100%"><stop stop-color="#fffef9"/><stop offset=".35" stop-color="#e0dfea"/><stop offset=".76" stop-color="#aaa6bc"/><stop offset="1" stop-color="#746981"/></linearGradient>
<linearGradient id="pants" x2="25%" y2="100%"><stop stop-color="#8ae6ff"/><stop offset=".75" stop-color="#519ce7"/><stop offset="1" stop-color="#3765b6"/></linearGradient>
<linearGradient id="plum" x2="10%" y2="100%"><stop stop-color="#f7d7ff"/><stop offset=".48" stop-color="#dc95fb"/><stop offset="1" stop-color="#9962d7"/></linearGradient>
<linearGradient id="comb" x2="25%" y2="100%"><stop stop-color="#ff7852"/><stop offset="1" stop-color="#d41a36"/></linearGradient>
<radialGradient id="leather" cx="30%" cy="21%" r="76%"><stop stop-color="#ffbf50"/><stop offset=".58" stop-color="#ff7519"/><stop offset="1" stop-color="#d93809"/></radialGradient>
</defs>"""
const DOWN := "url(#down)"
const PLUM := "url(#plum)"
const HAIR := "url(#hair)"
const DENIM := "url(#pants)"
const RED := "url(#comb)"
const ORANGE := "#ff8915"
var hero_id := 0
var hair_state := 0
var head_transform := Transform2D.IDENTITY
var training := false
var glasses := false
var sneakers := false
var necklace := false

func _style(fill: String, line: float) -> String:
	if line <= 0:
		return 'fill="%s"' % fill
	return 'fill="%s" stroke="%s" stroke-width="%.2f"' % [fill,INK,line]

func _path(d: String, fill: String, line := 0.0) -> String:
	return '<path d="%s" %s/>' % [d,_style(fill,line)]

func _oval(x: float, y: float, rx: float, ry: float, fill: String, line := 0.0) -> String:
	return '<ellipse cx="%.2f" cy="%.2f" rx="%.2f" ry="%.2f" %s/>' % [x,y,rx,ry,_style(fill,line)]

func _group(s: String, x := 0.0, y := 0.0, angle := 0.0, sx := 1.0, sy := 1.0) -> String:
	return '<g transform="translate(%.2f %.2f) rotate(%.2f) scale(%.3f %.3f)">%s</g>' % [x,y,angle,sx,sy,s]

func _pivot(s: String, x: float, y: float, angle: float, sx := 1.0, sy := 1.0) -> String:
	return _group(_group(s,-x,-y),x,y,angle,sx,sy)

func _foot(x: float, y: float, hip: float, angle: float, far: bool) -> String:
	var s := _path("M%.2f 184 L%.2f %.2f" % [hip,x,y],"none",17)
	s += '<path d="M%.2f 184 L%.2f %.2f" stroke="#ee640e" stroke-width="8"/>' % [hip,x,y]
	var toes := _path("M-9 2 Q-9 -9 2 -9 L18 -13 Q31 -14 27 -5 Q37 -1 29 6 Q20 12 1 10 Q-9 10 -9 2Z","#e96a17" if far else ORANGE,4.8)
	toes += _path("M5 -5 Q15 -9 22 -8 Q18 -4 6 -2Z","#ffd26b")
	toes += _path("M19 -2 Q24 -5 27 -5","none",2.5)
	if sneakers:
		toes = shoe()
	return s + _group(toes,x,y,angle)

func _legs(a: float, stride: float, fly: float, purple: bool) -> String:
	var s := ""
	for side in [1,-1]:
		var reach: float = side*cos(a)*stride
		var lift := maxf(0,-side*sin(a))*stride
		var hip: float = 123 + side*21
		var x: float = 119 + side*19*(1-stride) + 51*reach - fly*26 + 3*lift
		var y := 220.0 - 24*lift - 6*absf(reach) - fly*13
		var ang := -33*reach + 28*lift + 29*fly
		if purple:
			y -= 2
		s += _foot(x,y,hip,ang,side == 1)
	return s

func _wing(purple: bool, far: bool, x: float, y: float, angle: float, length := 1.0) -> String:
	var base := "#9954c0" if purple else DOWN
	var s := _path("M4 -10 C-9 -15 -43 -30 -56 -23 Q-65 -20 -58 -7 Q-73 -3 -60 10 Q-65 22 -42 25 Q-14 29 4 11 Q13 0 4 -10Z", base,5)
	s += _path("M-58 11 Q-36 21 -8 4 L2 8 Q-23 30 -51 21 Q-58 18 -58 11Z", "#763299" if purple else "#f59617")
	s += _path("M-57 -16 Q-53 -26 -27 -15 L-45 -14 L-37 -10 Q-53 -10 -57 -16Z","#dc93ed" if purple else "#fff391")
	s += _path("M-58 -7 L-48 -4 M-60 10 L-48 10","none",2.5)
	return _group(s,x,y,angle, -length if far else length, 1)

func _eye(purple: bool, shut: float, hurt: bool, side: int) -> String:
	var s := ""
	if hurt:
		s = _path("M-11 -10 L5 0 L-12 10","none",6)
		return _group(s,0,0,0,-side,1)
	if shut > 0.88:
		s = _path("M-13 3 Q-1 -6 13 3","none",5)
	else:
		s = _oval(0,1,15,18,"#fffdf3",4)
		s += _oval(4,2,10.5,15,INK)
		s += _oval(5,11,6,3.8,"#a64b1b")
		s += _oval(0,-4,4.5,5,"white")
		s += _oval(8,2,1.9,2.2,"white")
		s = _group(s,0,2*shut,0,1,1-shut)
	var brow := _path("M-21 -12 Q-22 -23 -14 -21 L17 -9 Q22 -4 14 -4 Q-9 -8 -21 -12Z",INK)
	return s + _group(brow,0, -3 if not purple else 1, 0 if not purple else 9,-side,1)

func _face(purple: bool, blink: float, gape: float, hurt: bool) -> String:
	var s := _group(_eye(purple,blink,hurt,-1),119,103)
	s += _group(_eye(purple,blink,hurt,1),181,101,0,0.77,0.94)
	s += _oval(94,126,13,6,"#e56b99" if purple else "#ff8268")
	s += _oval(193,121,7,5,"#ff8f77")
	s += _path("M87 125 l3 -4 M94 126 l3 -4","none",1.6)
	var mouth := _path("M-16 0 Q-10 27 4 24 Q15 20 17 0Z","#7b2436",4.4)
	mouth += _path("M-6 14 Q5 6 11 13 Q6 30 -6 14Z","#ff7d78")
	s += _group(mouth,152,121,0,1,gape)
	s += _path("M133 121 Q146 101 161 111 Q167 115 174 119 Q157 120 147 126Z",ORANGE,4.2)
	s += _path("M140 119 Q150 108 161 115 Q152 114 144 121Z","#ffdb59")
	return s

func _hair(sway: float) -> String:
	var s := _path("M142 49 Q131 16 100 25 Q126 8 154 31 Q174 20 184 33 L159 54Z",HAIR,5)
	s += _path("M146 52 C181 12 202 60 211 72 Q217 80 221 70 Q227 90 206 91 Q210 98 214 97 Q194 108 171 80 L146 58Z",HAIR,5)
	s += _path("M164 46 Q184 36 201 70 L188 59 L192 69 Q178 48 164 46Z","#fffdfb")
	s += _path("M145 51 C126 19 91 22 69 50 Q42 80 29 63 Q26 80 43 89 L33 89 Q46 110 79 104 L69 111 C114 113 129 72 148 59 Q161 66 166 78 Q165 59 145 51Z",HAIR,5.2)
	s += _path("M34 75 Q66 91 92 55 Q84 75 70 82 Q102 78 125 58 Q84 104 42 88 L54 85Z","#9389a4")
	s += _path("M56 71 Q95 17 131 46 L117 43 L122 48 Q99 40 81 63 L87 49 Q72 66 56 71Z","#fffefa")
	s += _path("M83 103 Q109 97 130 66 Q109 90 83 103Z","#615673")
	s += _path("M136 41 Q146 47 148 59 M189 75 Q195 83 204 88","none",2.5)
	return _pivot(s,147,59,sway)

func _overalls() -> String:
	var s := _path("M74 135 Q129 110 172 134 L194 150 L184 173 L176 170 Q190 210 143 211 L103 209 Q66 203 72 172 L63 166 L58 146Z","#272437",5)
	s += _path("M90 130 L106 127 L121 164 L161 161 L160 129 L172 133 L182 168 Q194 194 169 208 L142 213 L122 205 L111 213 Q61 213 71 170 L96 167Z",DENIM,4.5)
	s += _path("M73 184 Q104 210 139 198 Q162 200 183 181 Q180 201 144 209 L122 202 L108 210 Q79 209 73 184Z","#376aae")
	s += _path("M124 176 L162 173 L161 188 Q147 200 127 189Z","#579ee0",2.6)
	s += _path("M130 180 L156 178 M99 152 L102 162 M167 149 L169 156","none",1.7)
	for p in [Vector2(110,166),Vector2(172,163)]:
		s += _oval(p.x,p.y,6.2,6.2,"#ffbb21",2.7)
		s += _oval(p.x-1.5,p.y-2,2,2,"#fff78a")
	return s

func _hero_head(sway: float, blink: float, gape: float, hurt: bool) -> String:
	var s := _path("M52 101 C50 31 189 19 200 92 Q202 104 208 111 L203 112 Q212 140 168 151 Q114 167 69 139 Q49 129 42 117 L52 118 L39 105Z",DOWN,5.4)
	s += _path("M49 110 Q63 126 89 128 L79 132 Q112 151 177 144 Q137 165 84 144 L49 120 L64 122Z","#f3a216")
	s += _face(false,blink,gape,hurt)
	s += Style.face(hero_id,glasses,blink if not hurt else 1.0)
	if glasses:
		s += _pivot(shades(),145,103,-12 if hurt else 0)
	var locks := _hair(sway) if hero_id==0 else _pivot(Style.hair(hero_id),138,70,sway*0.52)
	return s + locks + Style.accent(hero_id,hair_state)

func _jersey() -> String:
	if training: return _tracksuit()+Style.badge(hero_id,necklace)
	if hero_id == 0: return _overalls()
	var shirt := Style.jersey(hero_id)
	if hero_id==Style.Hero.GRINDER: shirt += Style.phones(necklace)
	return shirt

func _around(x: float,y: float,angle: float,scale := Vector2.ONE) -> Transform2D:
	var t := Transform2D(deg_to_rad(angle),Vector2.ZERO).scaled_local(scale)
	var pivot := Vector2(x,y)
	t.origin = pivot - t * pivot
	return t

func _tracksuit() -> String:
	var jacket := _path("M81 133 Q100 123 115 130 L132 141 L155 129 Q174 128 184 147 L180 188 Q156 208 121 204 Q91 201 75 185Z", "#287d71", 6)
	jacket += _path("M94 140 L116 148 L129 145 L132 195 M151 146 L168 136", "none", 4).replace(INK, "#fff1ca")
	jacket += _path("M77 163 L100 168 M75 170 L98 176 M166 166 L181 159 M164 173 L180 166", "none", 4).replace(INK, "#ffbd68")
	jacket += _oval(151,158,8,8,"#ffd881",2)
	return jacket

func hero(action: String, u: float, shot := 0) -> String:
	if hero_id==Style.Hero.ROSE: return Rose.figure(self,action,u,shot)
	var a := TAU*u*0.78 if action in ["hurt","dash"] else TAU*u
	var run := float(action in ["run","menu"])
	var flying := sin(PI*u) if action == "dash" else 0.0
	var hurt := action == "hurt"
	var recoil := sin(PI*u) if hurt else 0.0
	var bounce := run * (absf(cos(a))*10 - 3) + flying*6 + recoil*9
	var tilt := run*4 + flying*21 - recoil*14
	var blink := maxf(0, 1.0-absf(u-0.75)*10) if action == "idle" else 0.0
	var step_swing := cos(a)*run
	var far_angle := -step_swing*35 + sin(a)*6
	if action == "menu":
		far_angle = 13 + 25*cos(a*2)
	if shot > 0:
		far_angle = [0, -12, -52, -27][shot]
	var s := _wing(false,true,165,151,far_angle,0.88)
	s += _jersey()
	var gape := 0.64 + 0.16*sin(2*a) + 0.22*run
	var head := _hero_head(4*sin(a*2-0.6) - 8*flying,blink,1.1 if hurt else gape,hurt)
	var nod := 2*sin(a)-flying*8
	var dy := 2.6*sin(2*a-0.7) if run else 2.6*sin(a)
	head_transform = _around(124,166,tilt).translated(Vector2(recoil*6,-bounce)) * _around(130,140,nod).translated(Vector2(0,dy))
	s += _group(_pivot(head,130,140,nod),0,dy)
	if necklace:
		s += chain(7*sin(a-0.6))
	var wing_angle := 4 + 46*step_swing + 10*sin(a+0.22) + flying*26 + recoil*48
	if shot > 0:
		wing_angle = [0,-70,44,26][shot]
	s += _wing(false,false,85,160,wing_angle)
	if hero_id==Style.Hero.FIGHTER:
		s += _pivot(Style.prop(hero_id,a),85,160,wing_angle)
	else:
		s += Style.prop(hero_id,a)
	var legs := _legs(a,run if not hurt else 0.55, flying,false)
	return legs + _group(_pivot(s,124,166,tilt),recoil*6,-bounce)

# Each spotlight loop is 14 frames. Keep the head-local overlay in sync with the SVG.
func _crew_pose(ph: float) -> String:
	var wave := sin(ph)
	var lift := 0.5 - 0.5*cos(ph)
	var feet: String
	var far: String
	var near: String
	var lean: float
	var nod: float
	var dy: float
	var blink := 0.0
	match hero_id:
		Style.Hero.PHOTOGRAPHER:
			# Raise the camera to the viewfinder, then trip the shutter.
			var focus := smoothstep(0.15,0.9,lift)
			lean = -3.0+7*focus
			nod = -10*focus
			dy = 7*focus
			feet = _foot(163,220,141,-8,true)+_foot(88,222,112,7,false)
			far = _wing(false,true,165,155,18-44*focus,0.82)
			near = _wing(false,false,90,160,-8+104*focus,0.86)
			near += _group(Style.prop(hero_id,ph),56*focus,-66*focus)
			if lift>0.93:
				var flash := 0.88+0.7*wave
				near += Style._star(94,73,flash,"#fff782")+Style._star(65,91,0.53,"#fbffef")
				blink = 1.0
		Style.Hero.STAGEHAND:
			# Brace wide, raise the shield and stamp down twice.
			var slam := pow(absf(cos(ph)),4.0)
			lean = -6+10*slam+3*cos(ph)
			nod = wave*5
			dy = 9*slam
			feet = _foot(167,220,140,-12,true)+_foot(73,210+14*slam,105,10,false)
			far = _wing(false,true,167,145,-50+33*slam,0.88)
			near = _wing(false,false,89,152,29-49*slam,0.84)
			near += _group(_pivot(Style.prop(hero_id,ph),57,165,9,1.18,1.16),19+26*slam,-37+43*slam)
			if slam>0.6:
				near += _path("M45 186L26 177 M47 196L25 201 M55 205L42 217","none",6).replace(INK,"#ffda49")
		_:
			# Bank the glider around the goggles without crossing the eyes.
			lean = wave*6
			nod = -wave*12
			dy = -9*lift
			feet = _foot(152,221-8*lift,136,-9,true)+_foot(88,220-23*lift,115,11*wave,false)
			far = _wing(false,true,168,145,-36+29*wave,0.91)
			near = _wing(false,false,85,152,36+27*wave,0.94)
			var streak := _path("M-74 -9L-45 -9 M-66 5L-50 5","none",6).replace(INK,"#ff7852")
			var glider := streak + _group(Style.prop(hero_id,0),-63,-165)
			var size := 0.72-0.27*lift
			near += _group(glider,126+86*wave,110+74*cos(ph),23-360*ph/TAU,size,size)
	var body := far + _jersey()
	body += _pivot(_hero_head(wave*6,blink,0.75+wave*0.13,false),130,138,nod)
	head_transform = _around(124,166,lean).translated(Vector2(0,dy)) * _around(130,138,nod)
	if necklace: body += chain(wave*5)
	return feet + _group(_pivot(body + near,124,166,lean),0,dy)

func signature(u: float) -> String:
	if hero_id==Style.Hero.ROSE: return Rose.figure(self,"signature",u)
	var frame := clampi(int(floorf(u * 14.0 + 0.0001)), 0, 13)
	var ph := float(frame) * TAU / 14.0
	match hero_id:
		Style.Hero.PHOTOGRAPHER, Style.Hero.STAGEHAND, Style.Hero.PILOT:
			return _crew_pose(ph)
		1:
			var pulse := sin(ph)
			var stance := cos(ph) * 5.0
			var far := _foot(156, 206 + stance * 0.6, 132, -24 + pulse * 6.0, true)
			var near := _foot(92, 224, 116, 12, false)
			var body := _wing(false, true, 162, 146, -42 + pulse * 18, 0.90)
			body += _jersey()
			var face := _hero_head(pulse * 9.0, 0.0, 0.72 + 0.1 * cos(ph), false)
			var nod := -2.0 + pulse * 4.0
			var lean1 := -1.0 + pulse * 4.0
			var torso := _around(124, 168, lean1).translated(Vector2(10.0, 6.0 + absf(pulse) * 4.0))
			head_transform = torso * _around(130, 138, nod)
			body += _pivot(face, 130, 138, nod)
			if necklace: body += chain(pulse * 6.0)
			body += _path("M74 68 Q52 %d 40 %d" % [58 + roundi(pulse * 8), 82 + roundi(cos(ph) * 12)], "none", 6).replace(INK, "#ff4d6d")
			var nx := 178.0 + cos(ph) * 14.0
			var ny := 124.0 + sin(ph) * 14.0
			body += _wing(false, false, 88, 152, 68 + pulse * 26, 0.98)
			body += _path("M%d %d L%d %d" % [roundi(nx - 14), roundi(ny - 18), roundi(nx + 6), roundi(ny + 14)], "none", 7).replace(INK, "#2b2d42")
			body += _path("M%d %d Q%d %d %d %d" % [roundi(nx + 6), roundi(ny + 14), roundi(nx + 24), roundi(ny + 4), roundi(nx + 18), roundi(ny - 20)], "none", 3).replace(INK, "#ffd166")
			body += _path("M190 94 Q218 132 188 176", "none", 5).replace(INK, "#fffbe2")
			return far + near + _group(_pivot(body, 124, 168, lean1), 10.0, 6.0 + absf(pulse) * 4.0)
		2:
			var rock := sin(ph)
			var sway := cos(ph)
			var far := _foot(170, 224, 148, -18, true)
			var near := _foot(74, 220, 102, 16, false)
			var body := _wing(false, true, 160, 152, 34 + rock * 22, 0.88)
			body += _jersey()
			var face := _hero_head(rock * 11.0, 0.0, 0.95 + 0.1 * sway, false)
			var nod := -6.0 + rock * 6.0
			var lean := -2.0 + rock * 4.0
			var torso := _around(125, 171, lean).translated(Vector2(14, 10))
			head_transform = torso * _around(130, 138, nod)
			body += _pivot(face, 130, 138, nod)
			if necklace: body += chain(-8 + rock * 4.0)
			body += _path("M66 154 L176 118 L188 142 L152 156 L140 176 L86 190 Z", "#ff4d6d", 4)
			body += _path("M162 128 L216 106", "none", 6).replace(INK, "#ffd166")
			body += _wing(false, false, 92, 162, -16 + rock * 28, 0.96)
			var ny := 66 + roundi(rock * 10.0)
			var nx := 192 + roundi(sway * 5.0)
			body += _path("M%d %d L%d %d L%d %d L%d %d" % [nx, ny, nx, ny - 24, nx + 16, ny - 30, nx + 16, ny - 6], "none", 4).replace(INK, "#72e5ff")
			body += _oval(nx - 6, ny, 7, 5, "#72e5ff", 2)
			body += _oval(nx + 10, ny - 6, 7, 5, "#72e5ff", 2)
			body += _path("M54 98 L68 76 L58 76 L74 48", "none", 4).replace(INK, "#ffda7a")
			return far + near + _group(_pivot(body, 125, 171, lean), 14, 10)
		3:
			var hop := (0.5 - 0.5 * cos(ph)) * 6.0
			var wave := sin(ph)
			var far := _foot(158, 214 - hop * 0.5, 144, -14, true)
			var near := _foot(84, 224 - hop, 108, 8, false)
			var body := _wing(false, true, 164, 144, -52 + wave * 14, 0.90)
			body += _jersey()
			var face := _hero_head(wave * 6.0, 0.0, 1.05 + 0.1 * cos(ph), false)
			var nod := -4.0 + wave * 4.0
			var torso := _around(124, 166, -2.0 + wave * 3.0).translated(Vector2(0, 6.0 - hop))
			head_transform = torso * _around(130, 138, nod)
			body += _pivot(face, 130, 138, nod)
			if necklace: body += chain(wave * 5.0)
			body += _path("M170 114 L212 88 L218 128 L174 124 Z", "#ffda7a", 4)
			body += _path("M222 88 Q236 106 222 126 M230 80 Q244 106 230 134", "none", 3.5).replace(INK, "#fff7b3")
			body += _wing(false, false, 84, 150, 56 + wave * 24, 0.94)
			body += _path("M52 104 L68 142", "none", 9).replace(INK, "#ff7ac8")
			return far + near + _group(_pivot(body, 124, 166, -2.0 + wave * 3.0), 0, 6.0 - hop)
		4:
			var tap := sin(ph * 2.0)
			var sway := sin(ph) * 4.0
			var drift := cos(ph) * 4.0
			var far := _foot(154, 222, 136, -6, true)
			var near := _foot(88, 222, 114, 6, false)
			var body := _wing(false, true, 160, 150, -28 + tap * 12, 0.90)
			body += _jersey()
			var face := _hero_head(sway, 0.0, 0.62 + 0.08 * drift, false)
			var nod := 6.0 + tap * 3.0
			var torso := _around(124, 168, 4.0 + sway * 0.4).translated(Vector2(0, 2.0 + absf(tap) * 2.0))
			head_transform = torso * _around(130, 138, nod)
			body += _pivot(face, 130, 138, nod)
			if necklace: body += chain(tap * 3.0)
			body += _wing(false, false, 88, 156, 36 - tap * 12, 0.95)
			body += _path("M108 140 H148 V176 H108 Z", "#6effd8", 3)
			body += _path("M42 %d H66 V%d H42 Z" % [112 + roundi(sway * 2), 146 + roundi(sway * 2)], "#72e5ff", 3)
			body += _path("M190 %d H214 V%d H190 Z" % [96 - roundi(drift * 2), 130 - roundi(drift * 2)], "#ffda7a", 3)
			var star := _path("M0 -14 L4 -4 L13 0 L4 4 L0 14 L-4 4 L-13 0 L-4 -4 Z", "#6effd8", 2)
			body += _group(star, 212, 62, frame * 18)
			body += _group(star, 46, 74, -frame * 15)
			return far + near + _group(_pivot(body, 124, 168, 4.0 + sway * 0.4), 0, 2.0 + absf(tap) * 2.0)
		5:
			var bounce := (0.5 - 0.5 * cos(ph)) * 11.0
			var pulse := 0.95 + 0.10 * sin(ph)
			var far := _foot(152, 222 - bounce * 0.6, 138, -8, true)
			var near := _foot(92, 222 - bounce * 0.6, 112, 8, false)
			var body := _wing(false, true, 162, 138, -68 + sin(ph) * 8.0, 0.92)
			body += _jersey()
			var face := _hero_head(sin(ph) * 5.0, 0.0, 0.95, false)
			var nod := -4.0 * sin(ph)
			var torso := _around(124, 166, sin(ph) * 3.0).translated(Vector2(0, -bounce))
			head_transform = torso * _around(130, 138, nod)
			body += _pivot(face, 130, 138, nod)
			if necklace: body += chain(sin(ph) * 4.0)
			body += _wing(false, false, 88, 138, 68 + cos(ph) * 8.0, 0.92)
			var heart_svg := _path("M0 16 C-22 2 -28 -18 -12 -22 C-4 -24 0 -14 0 -8 C0 -14 4 -24 12 -22 C28 -18 22 2 0 16 Z", "#ff6eb4", 3.5)
			body += _group(heart_svg, 128, 44, sin(ph) * 8.0, pulse, pulse)
			var mini := _path("M0 8 C-11 1 -13 -9 -6 -11 C-2 -12 0 -7 0 -4 C0 -7 2 -12 6 -11 C13 -9 11 1 0 8 Z", "#ff94c8", 2)
			body += _group(mini, 56, 76 - bounce * 0.5, -14 + frame * 6)
			body += _group(mini, 200, 72 - bounce * 0.4, 16 - frame * 6)
			return far + near + _group(_pivot(body, 124, 166, sin(ph) * 3.0), 0, -bounce)
		_:
			var comb := sin(PI*clampf(frame/4.0,0,1))
			var drive := clampf((frame-9.0)/2.0,0,1)
			var rebound := maxf(0,(frame-11.0)/2.0)
			var lean := drive*17-rebound*4
			var crouch := 8.0 if frame in [5,6,8,9] else 0.0
			var x: float = [203,205,202,200,195,162,110,54,85,136,108,64,54,51][frame]
			var y: float = [155,151,148,153,169,207,219,171,204,220,196,180,170,164][frame]
			var squash := 0.77 if frame in [6,9] else 1.0
			var basketball := _group(_pivot(_group(ball(),-128,-128),0,0,frame*57),x,y,0,0.247/squash,0.247*squash)
			var far := _foot(165+drive*12,219,150,-9,true)
			var near := _foot(69-drive*16,221,106,10,false)
			var body := _wing(false,true,163,151,18+30*crouch/8-24*drive,0.86)
			body += _jersey()
			var face := _hero_head(-13*comb+lean*0.4,comb,0.45+drive*0.55,false)
			var nod := -9*comb-lean*0.7
			var torso := _around(125,171,lean,Vector2(1.0-drive*0.11,1.0-crouch/110)).translated(Vector2(drive*9-6*comb,crouch))
			if crouch>0: torso = _around(125,171,0,Vector2(1,0.90)).translated(Vector2(0,-5))
			head_transform = torso * _around(132,138,nod)
			body += _pivot(face,132,138,nod)
			if necklace: body += chain(-6*drive)
			var arm := _wing(false,false,83+drive*75,151-drive*7,7+74*comb-36*crouch/8+drive*157,0.94)
			if frame >= 11:
				arm = _wing(false,true,145,156,-14+rebound*7,1.05)
				arm += _path("M208 111 L228 99 M217 129 L241 126 M217 145 L239 155","none",5).replace(INK,"#fff7b3")
			body += arm
			var s := far + near + _group(_pivot(body,125,171,lean,1.0-drive*0.11,1.0-crouch/110),drive*9-6*comb,crouch)
			if frame in [5,6,8,9]:
				s = far + basketball + near + _group(_pivot(body,125,171,0,1,0.90),0,-5)
			else:
				s += basketball
			if frame in [1,2,3,11,12,13]:
				var star := _path("M0 -19 L5 -4 L17 0 L5 5 L0 19 L-5 5 L-17 0 L-5 -4Z","#fffbe2",3)
				s += _group(star,52 if frame<4 else 224,45 if frame<4 else 82,frame*13)
			return s

func rival(action: String, u: float) -> String:
	var a := TAU*u*0.83 if action in ["rush","pop"] else TAU*u
	var run := float(action == "chase")
	var crouch := u if action == "warn" else 0.0
	var rush := float(action == "rush")
	var hit := action == "pop"
	var flap := 42*sin(a+0.4)*run + 58*crouch + (24+9*sin(a))*rush + (45+19*sin(a))*float(hit)
	var s := _wing(true,true,171,133,-flap,0.96)
	var comb := _path("M87 69 Q46 64 55 46 Q60 38 80 43 Q58 19 84 19 Q95 19 104 33 C102 3 142 7 138 41 L135 62Z",RED,5)
	comb += _oval(120,23,6,4,"#ffb1a1") + _oval(82,29,5,3,"#ffb1a1")
	s += _pivot(comb,121,59,10*sin(a-0.5)-14*crouch-9*rush)
	s += _path("M49 124 C40 57 96 38 130 44 Q201 46 202 122 L214 132 L206 135 Q218 177 166 200 Q115 224 63 187 Q41 169 36 146 L45 147 L33 124Z",PLUM,6)
	s += _path("M46 151 Q79 192 147 187 L137 194 Q173 190 196 169 Q176 207 122 207 Q68 207 46 151Z","#9753c4")
	s += _path("M67 88 Q75 58 116 54 L100 64 L107 65Z","#f8ddff")
	s += _group(_face(true,0,1.19-0.91*crouch,hit),-5,16+6*crouch)
	s += _wing(true,false,78,142,flap,0.96)
	var lean := 4 + 12*rush - 9*crouch
	var jump := run*(10*absf(cos(a))-3)+rush*6
	var feet := _legs(a,run,rush,true)
	return feet + _group(_pivot(s,119,196,lean,1+0.09*crouch,1-0.23*crouch),0,-jump)

func ball() -> String:
	var s := _oval(128,128,116,116,"url(#leather)",9)
	s += _path("M22 158 Q97 215 171 183 Q230 149 238 90 Q263 210 138 239 Q48 244 22 158Z","#cc3b0d")
	s += _path("M14 113 Q110 86 239 150 M97 17 Q176 100 147 241 M23 78 C128 88 107 184 39 202 M164 20 C101 52 179 177 235 171","none",9)
	s += _oval(128,128,116,116,"none",10)
	s += _path("M39 64 Q62 30 94 29 Q107 30 91 43 L55 65 Q36 79 39 64Z","#fff0bd")
	return s + _oval(53,83,6,5,"#ffc75f")

func golden_ball() -> String:
	var s := """<defs><linearGradient id="metal" x2="38%" y2="100%">
	<stop stop-color="#ffcf30"/><stop offset=".26" stop-color="#fff892"/>
	<stop offset=".38" stop-color="#fffde2"/><stop offset=".42" stop-color="#ffe84a"/>
	<stop offset=".69" stop-color="#ffbf04"/><stop offset=".87" stop-color="#e4790e"/>
	<stop offset="1" stop-color="#ffed55"/></linearGradient></defs>"""
	s += _oval(128,128,116,116,"url(#metal)",9)
	s += _path("M18 141 Q68 252 188 189 Q226 165 239 117 Q220 219 129 226 Q49 227 18 141Z","#ffad00")
	s += _oval(128,128,109,109,"none",5).replace(INK,"#fff394")
	var seams := "M14 113 Q110 86 239 150 M97 17 Q176 100 147 241 M23 78 C128 88 107 184 39 202 M164 20 C101 52 179 177 235 171"
	s += _group(_path(seams,"none",10).replace(INK,"#fff4a0"),0,4)
	s += _path(seams,"none",9).replace(INK,"#713307")
	s += _oval(128,128,116,116,"none",10)
	s += _path("M39 64 Q62 30 94 29 Q107 30 91 43 L55 65 Q36 79 39 64Z","white")
	s += _oval(142,120,32,32,DOWN,7)
	s += _path("M142 94 L149 112 L168 120 L149 127 L142 146 L135 127 L116 120 L135 112Z","#fffde5",4)
	return s + _path("M188 24 Q191 51 214 54 Q191 57 188 84 Q184 57 162 54 Q184 51 188 24Z","white")

func document(body: String) -> String:
	return '<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256" stroke-linejoin="round" stroke-linecap="round">' + DEFS + body + '</svg>'



func shoe() -> String:
	return _path("M-13 4 L-12 -13 Q-9 -20 2 -14 L11 -14 L19 -8 Q38 -9 34 6 Q15 12 -13 4Z",RED,4)+_path("M-13 2 Q11 6 34 0 L34 8 Q15 14 -13 9Z","#fff9df",3)+_path("M-8 -10 L0 -5 L20 -7 L0 0Z","white")

func shades() -> String:
	var s := _path("M70 95 L113 99 M137 98 Q152 90 163 98","none",7)
	for x in [119,181]:
		var lens := _path("M-26 -12 L26 -12 Q26 18 5 19 Q-22 22 -26 -12Z","#22223e",5)
		lens += _path("M-19 -7 L3 -7 L-12 8Z M10 -7 L15 -7 L-1 10 L-6 10Z","#719ece")
		s += _group(lens,x,102,-4,1 if x==119 else 0.76)
	return s

func chain(dx:float) -> String:
	var s := ""
	for i in 11:
		var t := i*0.1
		s += _oval(95+87*t+dx*sin(t*PI),144+26*sin(t*PI),5.2,5.2,"#ffcc24",2.4)
	s += _oval(139+dx,178,11,11,"#ffc21c",3)
	return s+_oval(137+dx,175,5,5,"#fff6ac")

func item(id:int) -> String:
	match id:
		0: return ball()
		1:
			var s := _path("M110 122 L143 122 L152 232 L108 232Z","#ed9c47",10)
			s += _path("M126 161 L137 224","none",5)
			s += _oval(126,91,77,79,"#48203a",9)
			s += _oval(126,84,76,74,RED,8)
			return s+_path("M66 90 Q63 35 126 26 Q78 49 66 90","#ffc794")
		2:
			var s := _path("M92 176 L31 36 Q39 6 77 31 Q98 1 127 27 Q155 2 179 29 Q215 12 224 37 L164 177Z","#fffbe3",9)
			s += _path("M48 73 L207 73 L197 98 L61 98Z","#68d4e2",5)
			s += _path("M77 31 L110 169 M127 27 L127 166 M179 29 L146 166","none",5)
			return s+_path("M86 162 L169 162 L169 193 C164 251 92 251 86 195Z",RED,9)
		3:
			var s := _oval(128,128,103,80,"none",37)
			s += '<ellipse cx="128" cy="128" rx="103" ry="80" stroke="#54e4e1" fill="none" stroke-width="21"/>'
			for i in 8:
				s += _group(_path("M-9 -12 L12 -12 L6 12 L-16 12Z",RED if i%2 else DOWN),128+103*cos(i*PI/4),128+80*sin(i*PI/4),90+45*i)
			return _pivot(s,128,128,-24)
		4: return _group(_group(shades(),-136,-101),128,128,-8,1.65,2.0)
		5: return _group(_group(shoe(),-10,0),125,134,-16,4.4,4.5)
		6: return _group(_group(chain(0),-139,-163),128,130,-10,2.3,3.5)
		7: return _path("M128 15 C44 16 3 234 128 234 C253 234 212 16 128 15Z","#fff3ce",11)+_oval(104,82,22,29,"white")
		8: return _path("M31 77 Q30 27 87 26 L179 31 Q231 37 225 98 L187 201 Q172 230 111 218 Q77 211 67 175Z",DOWN,13)+_path("M72 170 Q121 191 191 169 L176 200 Q150 220 99 206Z","#fff3a5")+_oval(89,66,30,16,"white")
		9: return _oval(128,128,107,107,"#df3449",9)+_oval(128,128,84,84,"#abda2e",8)+_oval(103,88,31,21,"#f6ffbc")
	return ""

func enemy(kind:int, action:String, u:float) -> String:
	var s := rival(action,u)
	if kind >= 4: return _special_enemy(kind,s,action,u)
	var a := TAU*u
	if kind == 1:
		s = s.replace(PLUM,RED).replace("#9954c0","#b92638").replace("#9753c4","#ce3330").replace("#763299","#971f38").replace("#dc93ed","#ffbe64").replace("#f8ddff","#ffbe64")
		s += _group(_path("M60 48 L51 28 L65 37 L73 12 L78 39 L95 30 L83 54Z","#ffcd1e",4),0,5*cos(a))
		s += _path("M76 97 Q89 96 86 84 M92 84 Q90 94 101 95 M101 100 Q91 100 93 110","none",4)
		return _pivot(s,128,215,4,0.90,1.0)
	if kind == 2:
		s = s.replace(PLUM,HAIR).replace("#9954c0","#686783").replace("#9753c4","#81819d").replace("#763299","#464966")
		var pan := _path("M46 76 Q48 11 83 11 L161 11 Q196 14 201 76Z","#404760",6)
		pan += _path("M58 51 L26 43 Q15 39 12 54 L57 68 M192 52 L218 50 Q242 48 238 63 L193 68","#696782",6)
		pan += _path("M64 56 Q66 21 91 20 L112 20 L91 55Z M118 20 L132 20 L112 55 L101 55Z","#8791a9")
		pan += _path("M40 64 L207 63 Q214 67 208 82 Q126 89 39 80Z","#8f9cb4",6)
		return s+_pivot(pan,120,66,4*sin(a) if action!="pop" else 10*sin(a))
	if kind == 3:
		s = s.replace(PLUM,"#b6da52").replace("#9954c0","#539452").replace("#9753c4","#7bb345").replace("#763299","#2b7348").replace("#f8ddff","#edff7f")
		var band := _path("M61 74 Q9 38 13 62 L43 82 L11 95 L21 111 L71 89Z","#14a97c",5)
		band += _path("M48 63 Q132 41 200 69 L199 92 Q115 77 45 93Z","#1c9566",6)
		band += _path("M55 71 Q113 57 170 71 Q115 66 55 79Z","#8cf897")
		s += _group(band,0,3*sin(a))
		if action=="warn":
			for x in [98,184]:
				s += _oval(x,147+u*10,6+13*u,5+11*u,"#ecf379",3)
			s += _oval(148,153+u*14,12,12,"#214637",4)
		return s
	return s

# Accessories share the body pose clock. Render once per animation frame.
func _special_enemy(kind:int, s:String, action:String, u:float) -> String:
	const K = preload("res://scripts/enemy_catalog.gd").Kind
	var a := TAU*u
	var bob := 3.0-10.0*absf(cos(a)) if action=="chase" else 0.0
	var accent := ""
	var base: String = [DENIM,"#ff9a57","#fff4ea","#ffbb8e","#444160","#70cfdb","#ffeab4","#89db9b",DOWN,DENIM,"#ff70a6","#6be075","#7f8cff","#c978ff","#64e8ff","#b83b5e","#6c757d","#4a586e","#a9d6ff","#ff7d47","#ffd166","#8be9fd","#6d4c9c","#3b314a","#ff9f1c","#3a86ff","#80ed99","#ff006e","#bdb2ff","#5c6b73","#72efdd","#f4a261","#e63946","#457b9d","#f72585","#90e0ef","#2b2d42","#54d4bd","#fda751","#68cfea","#ff89a4","#f48bc9","#68dcb1","#f97845","#9888ef","#e8ca61","#7789a5","#90deff","#ffbe45"][kind-K.SHIELD]
	var edge: String = ["#30659d","#dd483a","#ff98a5","#d96565","#272441","#277aac","#ec9035","#22847a","#f5a029","#30659d","#a92964","#22864b","#3a44a6","#6d2fb8","#207ea6","#631731","#343a40","#222b38","#4a78b5","#c24119","#c48d1b","#2b87a8","#3f2466","#1a1426","#c75c00","#1d4ed8","#2d936c","#9b0042","#6b5ca5","#2f3e46","#2ec4b6","#c45b18","#9d0208","#1d3557","#9d004f","#0077b6","#12131d","#247a88","#c54554","#45529b","#b34568","#834494","#267566","#a13344","#55439d","#9c6035","#374366","#2979be","#b54b36"][kind-K.SHIELD]
	s = s.replace(PLUM,base).replace("#9954c0",edge).replace("#9753c4",edge).replace("#763299",INK).replace("#dc93ed",base)
	match kind:
		K.SHIELD:
			accent = _oval(196,163,45,62,"#456181",7)
			accent += _oval(200,160,39,54,HAIR,5)
			accent += _oval(201,160,29,43,"#a4c8dd",4)
			accent += _path("M177 155 Q180 122 209 122 Q186 134 177 155Z","#ffffff")
			accent += _oval(211,164,13,19,"#495478",5)
			accent += _oval(209,159,5,6,"#faffff")
		K.BOMB:
			s = _group(s,0,18)
			accent = _path("M126 36 Q128 1 163 22","none",9)
			accent += _path("M108 37 L111 21 L138 24 L138 44Z","#ddb14b",5)
			accent += _oval(119,62,42,37,"#3c344e",6)
			accent += _oval(105,48,14,7,"#878aa6")
			accent += _path("M119 49 L107 68 L120 68 L114 85 L137 60 L125 60 L133 49Z","#ffb02e")
			accent += _pivot(_path("M163 2 L171 17 L186 12 L177 25 L187 36 L169 33 L161 45 L156 29 L142 23 L156 17Z","#ffcf27",4),164,23,a*50)
			accent = _group(accent,0,14)
		K.MEDIC:
			accent = _path("M49 36 Q113 -4 194 33 L179 84 Q121 65 66 85Z","#fffef3",6)
			accent += _path("M65 73 Q123 58 182 72 L179 84 Q118 68 66 85Z","#ff91ac",4)
			accent += _path("M122 64 C72 35 111 16 122 37 C145 11 170 41 122 64Z","#e93872",3)
		K.SPLITTER:
			s = _pivot(s,128,194,0,1.07,0.94)
			accent = _path("M37 159 L74 171 L96 154 L117 173 L137 156 L157 172 L179 151 L196 166 L221 147 Q201 224 122 215 Q60 213 37 159Z","#fff3d6",6)
			for x in [92,128,164]: accent += _oval(x,190,9,10,"#eb8067",3)
		K.CHICK:
			accent = _path("M49 48 Q114 -3 194 46 L173 76 L146 57 L120 75 L98 57 L76 78Z","#fff8e2",6)
		K.NINJA:
			accent = _path("M65 87 Q24 93 12 50 L41 59 L20 27 Q56 36 79 72Z","#d72d55",5)
			accent += _path("M42 80 Q118 42 205 82 L205 100 Q140 72 44 104Z","#272237",6)
			accent += _path("M71 139 Q148 150 208 130 Q206 199 130 206 Q86 202 71 139Z","#28233b",5)
			accent += _path("M128 59 L151 77 L130 93 L109 77Z","#ffe595",4)
			accent += _path("M85 152 Q148 170 195 145 Q138 189 85 152Z","#635876")
		K.MAGNET:
			accent = _path("M16 69 L47 69 L47 142 Q63 163 78 141 L78 69 L109 69 L109 141 C109 214 13 214 16 141Z",RED,7)
			accent += _path("M16 69 H47 V101 H16Z M78 69 H109 V101 H78Z",HAIR,5)
			accent += _path("M24 112 H36 V143 L24 132Z","#ffb8a4")
			accent = _group(_pivot(accent,64,147,-12),12,0)
		K.SHOOTER:
			accent = _path("M58 152 Q134 184 206 148 L201 193 Q149 232 74 199Z","#e03d32",6)
			accent += _path("M61 155 Q135 187 203 151","none",8).replace(INK,"#fffbc3")
			accent += _path("M120 177 L152 177 L135 206 L122 206 L138 185 L120 185Z","#fff9dd",3)
			accent += _path("M45 75 Q114 53 204 73 L204 96 Q120 75 44 99Z","#ef5131",5)
			accent += _path("M46 83 Q118 60 204 81","none",5).replace(INK,"#fff9ee")
			accent += _group(ball(),13,122,0,0.32,0.32)
		K.CAPTAIN:
			accent = _path("M55 188 L28 26","none",10)
			accent += _path("M30 31 Q67 4 110 26 L91 48 L111 74 Q72 60 40 91Z","#ff4d39",6)
			accent += _path("M48 41 L61 41 L65 29 L71 40 L85 37 L76 49 L84 59 L69 55 L58 66 L59 52Z","#fff19c")
			accent += _oval(27,21,11,11,DOWN,4)
			accent = _group(_pivot(accent,55,188,5*sin(a)),9,8)
			accent += _path("M106 169 L145 177 L185 159 L163 188 L141 205Z","#ffc635",5)
		K.TROLL:
			accent = _path("M72 78 Q128 52 184 78 L178 136 Q128 152 78 136Z","#ff4d6d",6)
			accent += _path("M128 65 Q156 68 184 78 L178 136 Q152 145 128 144Z","#4cc9f0",0)
			accent += _oval(104,106,10,12,"#fff9dd",4)
			accent += _oval(152,106,10,12,"#fff9dd",4)
			accent += _path("M98 128 Q128 140 158 126","none",5)
		K.LEECH:
			accent = _path("M56 154 L34 86 L62 72 L76 146Z","#2ecc71",6)
			accent += _path("M48 78 Q40 30 92 26 L138 50","none",10).replace(INK,"#5cff8a")
			accent += _oval(140,52,14,14,"#c6ff6b",5)
		K.SPAMMER:
			accent = _path("M42 94 H94 V178 H42 Z","#394378",6)
			accent += _path("M52 110 H84 M52 126 H84 M52 142 H76","none",5).replace(INK,"#64f5ff")
			accent += _path("M68 94 L68 54 L94 40","none",6)
			accent += _oval(96,38,11,11,"#ff5c8a",4)
		K.HECKLER:
			accent = _path("M158 112 L226 76 L232 152 L158 134Z","#9d4edd",6)
			accent += _oval(228,114,12,34,"#ffcf37",5)
			accent += _path("M152 134 L164 166 L146 168 L138 136Z","#4a2c6b",5)
		K.MIMIC:
			accent = _path("M66 64 L92 34 L128 54 L164 34 L190 64 L178 86 H78Z","#64e8ff",5)
			accent += _oval(104,106,12,9,"#ffcf37",4)
			accent += _oval(152,106,12,9,"#ffcf37",4)
		K.VAMPIRE:
			accent = _path("M52 126 Q128 96 204 126 L218 206 Q128 186 38 206Z","#7a1632",6)
			accent += _path("M76 112 L94 74 L118 108 M180 112 L162 74 L138 108","#ff4d6d",5)
		K.SNIPER:
			accent = _path("M64 82 H192 V108 H64 Z","#2b2d42",5)
			accent += _oval(154,95,12,12,"#ff4d6d",4)
			accent += _path("M138 142 L238 136 L238 152 L138 158Z","#495057",5)
		K.TANK:
			accent = _path("M42 154 H214 V206 H42 Z","#343a40",7)
			accent += _path("M54 114 H202 L214 154 H42 Z","#6c757d",6)
			accent += _oval(76,198,14,14,"#ffcf37",4)
			accent += _oval(128,198,14,14,"#ffcf37",4)
			accent += _oval(180,198,14,14,"#ffcf37",4)
		K.PHANTOM:
			accent = _path("M66 54 Q128 18 190 54 L204 176 L176 154 L152 178 L128 156 L104 178 L80 154 L52 176Z","#d8f3ff",5)
			accent += _oval(104,104,10,12,"#4cc9f0",4)
			accent += _oval(152,104,10,12,"#4cc9f0",4)
		K.BOMBER:
			accent = _path("M46 146 H104 V188 H46 Z","#2b2d42",5)
			accent += _oval(186,104,26,26,"#ff595e",6)
			accent += _path("M186 78 Q198 52 214 62","none",6).replace(INK,"#ffcf37")
		K.BUFFER:
			accent = _oval(128,166,44,24,"#ffcf37",6)
			accent += _path("M84 166 V196 Q128 214 172 196 V166","#e85d04",6)
			accent += _path("M64 118 L112 154 M192 118 L144 154","none",6)
		K.FROSTER:
			accent = _path("M72 78 L98 28 L128 58 L158 28 L184 78Z","#90e0ef",5)
			accent += _path("M128 58 L128 96 M104 72 L152 72","none",5).replace(INK,"#ffffff")
		K.SUMMONER:
			accent = _path("M52 88 Q128 38 204 88 L192 116 Q128 94 64 116Z","#7209b7",6)
			accent += _oval(128,74,18,12,"#ffcf37",4)
			accent += _oval(88,88,9,9,"#6effd8",3)
			accent += _oval(168,88,9,9,"#6effd8",3)
		K.JUGGERNAUT:
			accent = _path("M40 88 L76 44 L104 86 M216 88 L180 44 L152 86","#ffcf37",6)
			accent += _path("M44 128 H212 V198 H44 Z","#221b30",7)
			accent += _path("M68 148 H188 M68 172 H188","none",6).replace(INK,"#ff4d6d")
		K.CLICKBAIT:
			accent = _path("M148 34 Q198 18 214 68 Q220 96 192 98 Q174 98 176 78","none",8).replace(INK,"#ffcf37")
			accent += _oval(190,104,16,12,"#ff5260",5)
		K.COPYRIGHT:
			accent = _oval(128,66,34,34,"#fff9dd",6)
			accent += _path("M142 52 A20 20 0 1 0 142 80","none",7).replace(INK,"#ff5260")
		K.TOXIC_CLOUD:
			accent = _oval(76,68,24,20,"#5ae5a5",5) + _oval(128,54,30,24,"#80ed99",5) + _oval(180,68,24,20,"#5ae5a5",5)
		K.DOXXER:
			accent = _path("M66 64 H190 V116 H66 Z","#2b2d42",6)
			accent += _path("M84 84 H172 M84 100 H148","none",5).replace(INK,"#ff006e")
		K.CLONE_BOT:
			accent = _path("M82 42 H174 V84 H82 Z","#bdb2ff",6)
			accent += _oval(108,63,9,9,"#ffcf37",4) + _oval(148,63,9,9,"#ffcf37",4)
		K.ARMOR_BEAR:
			accent = _oval(72,62,22,22,"#5c6b73",6) + _oval(184,62,22,22,"#5c6b73",6)
			accent += _path("M54 134 H202 V198 H54 Z","#343a40",7)
			accent += _path("M88 156 H168","none",6).replace(INK,"#ffcf37")
		K.DRONE_HATER:
			accent = _path("M42 54 H214","none",7)
			accent += _oval(56,54,22,8,"#60d8ff",4) + _oval(200,54,22,8,"#60d8ff",4)
		K.RUMOR_MONGER:
			accent = _path("M164 114 L224 84 L224 148 L164 128Z","#ffcf37",6)
			accent += _path("M92 114 L32 84 L32 148 L92 128Z","#ff943d",6)
		K.CANCEL_MOB:
			accent = _path("M56 76 Q128 38 200 76 L192 98 Q128 74 64 98Z","#e63946",6)
			accent += _path("M108 56 L148 76 M148 56 L108 76","none",5).replace(INK,"#fff9dd")
		K.PAYWALL_SHARK:
			accent = _path("M128 16 L166 74 H90 Z","#457b9d",6)
			accent += _path("M72 156 L96 176 L116 156 L138 176 L160 156 L184 176","none",5).replace(INK,"#fff9dd")
		K.LASER_TROLL:
			accent = _path("M72 86 H184 V114 H72 Z","#342337",5)
			accent += _path("M82 100 H174","none",7).replace(INK,"#ff006e")
		K.ICE_BREAKER:
			accent = _path("M66 74 L96 24 L128 56 L160 24 L190 74 Z","#60d8ff",6)
			accent += _path("M54 142 H202 V196 H54 Z","#90e0ef",6)
		K.MEGA_HATER:
			accent = _path("M48 74 L74 20 L108 62 L128 14 L148 62 L182 20 L208 74 Z","#ffcf37",6)
			accent += _path("M40 124 H216 V206 H40 Z","#1a1426",7)
			accent += _oval(128,166,24,18,"#ff006e",5)
		K.WEAVER:
			accent = _path("M50 56L104 32L140 60L202 32L158 92L110 68L60 90Z","#54d4bd",6)
			accent += _oval(128,56,14,14,"#fff0b0",5)
			accent += _path("M26 160L93 165L64 180L98 195L16 189L44 175Z","#ffea58",5)
		K.PINWHEEL:
			accent = _path("M128 58L66 25L66 66L128 58L184 94L188 52L128 58L160 10L115 10Z","#fda751",6)
			accent += _oval(128,56,14,14,"#fff0b0",5)
			accent += _oval(190,162,35,35,"#5d3348",6) + _pivot(_path("M190 162L164 148L182 133Z M190 162L204 136L218 155Z M190 162L217 176L198 190Z M190 162L176 189L162 170Z","#ffef8e",2),190,162,u*360)
		K.PATCHER:
			accent = _path("M58 80V26H194V80H152V55H106V80Z","#68cfea",6)
			accent += _oval(128,56,14,14,"#fff0b0",5)
			accent += _path("M26 130H100V200H26Z","#fff9cc",6) + _path("M53 142H73V155H86V175H73V188H53V175H40V155H53Z","#fa495f",2)
		K.SKIPPER:
			accent = _path("M54 78L180 60L76 46L172 28L90 12H144L196 30L124 46L202 64L60 94Z","#ff89a4",6)
			accent += _oval(128,56,14,14,"#fff0b0",5)
			accent += _path("M28 170L64 141L88 166L52 186L92 200L52 219","none",10).replace(INK,"#ffe468")
		K.SCISSORS:
			accent = _path("M48 12L128 46L208 12L174 56L202 94L128 66L50 94L84 56Z","#f48bc9",6)
			accent += _oval(128,56,14,14,"#fff0b0",5)
			accent += _path("M166 194L231 98L220 152L155 134L238 128L174 190Z","#ecf9ff",5)+_oval(173,179,15,15,"#fb5a9b",5)+_oval(201,182,15,15,"#fb5a9b",5)
		K.FERRY:
			accent = _path("M34 48H106V10H160V48H222L178 90H70Z","#68dcb1",6)
			accent += _oval(128,56,14,14,"#fff0b0",5)
			accent += _path("M46 222V91L106 111L46 138Z","#ff653e",7) + _path("M54 106L75 112L54 121Z","#fff1bb",2)
		K.MINE:
			accent = _path("M128 10L186 46L160 92H96L70 46Z","#f97845",6)
			accent += _oval(128,56,14,14,"#fff0b0",5)
			accent += _oval(194,168,34,34,"#3c3441",6)+_path("M194 129L202 103L224 119 M194 147V172 M194 184V188","none",9).replace(INK,"#ffe860")
		K.MAGNETAR:
			accent = _path("M54 16H202V84H54ZM78 40V60H178V40Z","#9888ef",6)
			accent += _oval(128,56,14,14,"#fff0b0",5)
			accent += _path("M26 101H91V203H26Z","#312947",6)+_oval(58,169,24,24,"#b99cff",5)+_oval(58,169,10,10,"#5645a7",4)+_oval(58,123,12,12,"#ff708e",4)
		K.SPLITSHOT:
			accent = _path("M48 34H96L108 14H148L156 34H208V84H48Z","#e8ca61",6)
			accent += _oval(128,56,14,14,"#fff0b0",5)
			accent += _path("M125 142H224V201H125Z","#373041",6)+_oval(183,171,27,27,"#4690bd",6)+_oval(190,165,10,10,"#ddffff",3)
		K.MARSHAL:
			accent = _path("M48 80L70 26L128 50L188 26L208 80Z","#7789a5",6)
			accent += _oval(128,56,14,14,"#fff0b0",5)
			accent += _path("M63 90H193L185 123H142L128 103L113 123H77Z","#251c32",6)+_path("M25 127L61 112L97 127V175L61 209L25 175Z","#475479",6)+_path("M39 149L61 170L82 149","none",9).replace(INK,"#ffcd42")
		K.FROST_RAIL:
			accent = _path("M64 84L88 12L116 12L98 84ZM156 84L136 12H166L190 84Z","#90deff",6)
			accent += _oval(128,56,14,14,"#fff0b0",5)
			accent += _path("M158 176L181 115L191 158L227 119L216 177L180 211Z","#befdff",6)+_path("M162 182L196 166L214 179L182 202Z","#52b4ff",3)
		K.GONG:
			accent = _path("M36 80L56 18H200L220 80L190 78L180 44H76L66 78Z","#ffbe45",6)
			accent += _oval(128,155,54,46,"#ffbf42",5)
			accent += _oval(128,155,36,31,"#d77735",5)+_oval(128,155,20,18,"#ffeb78",4)+_pivot(_path("M212 203L171 145","none",10)+_oval(171,145,15,15,"#ff6565",5),212,203,16*sin(a))
	if kind in [K.PINWHEEL, K.FERRY, K.MINE]: bob += 6.0
	return s + _group(accent,0,bob,0)

func guard_cap() -> String:
	var cap:=_path("M47 57 L34 28 Q91 -4 189 17 L212 33 L190 69 L60 74Z","#243455",6)
	cap+=_path("M60 59 Q121 42 191 51 L190 66 L61 73Z","#ffbc31",4)
	cap+=_path("M82 70 Q141 54 200 61 Q242 70 221 81 Q161 91 82 70Z","#172139",5)
	cap+=_path("M117 26 L137 19 L155 26 L152 46 L136 56 L119 46Z","#ffdc48",4)
	cap+=_path("M136 26 L139 33 L147 34 L141 39 L142 46 L136 42 L130 46 L131 39 L125 34 L133 33Z","#b95c14")
	return cap

func guard_body(u:float) -> String:
	var s:=rival("chase",u).replace(PLUM,"#fff0c5").replace("#9753c4","#de823c").replace("#9954c0","#e29b54").replace("#763299","#9e5031")
	s+=_path("M49 147 Q100 194 200 155 L192 190 Q115 232 56 186Z","#334b73",6)
	s+=_path("M70 166 L93 177 L89 189 L65 178Z M179 166 L191 161 L188 173 L177 179Z","#ffbc31",3)
	s+=_path("M84 91 L134 99 L130 114 Q102 137 88 110Z M158 99 L198 88 L195 108 Q181 129 163 112Z","#142038",5)
	s+=_path("M132 102 L161 102","none",5)
	s+=_path("M93 98 L105 100 L94 109Z M167 102 L185 96 L171 110Z","#92ccf1")
	s+=_path("M99 150 L143 181 L174 145","none",4)
	s+=_path("M158 135 L196 137 L201 154 L177 159 L173 147 L158 146Z","#c3e9fc",4)
	s+=_oval(194,147,7,7,"#5182af",3)
	return s

func keeper(u:float) -> String:
	var s := rival("chase",u).replace(PLUM,"#fff1c9").replace("#9954c0","#e89c5a").replace("#9753c4","#ec9948")
	s += _path("M68 186 Q124 199 173 184 L195 221 L70 228Z","#2da795",6)
	s += _path("M133 117 L159 117","none",5)
	for x in [111,178]:
		s += _oval(x,119,24,24,"none",6)
		s += _oval(x-10,109,6,4,"white")
	return s
