extends RefCounted
# Individual articulated parts in the same 256-unit coordinate system as ChickArt.
const INK := "#201d49"
const BLUE := "#27489f"
const SKY := "#71caff"
const PINK := "#ff3761"

static func shape(d:String, fill:String, width:=3.5, stroke:=INK) -> String:
	return '<path d="%s" fill="%s" stroke="%s" stroke-width="%.1f" stroke-linejoin="round" stroke-linecap="round"/>'%[d,fill,stroke,width]

static func oval(x:float,y:float,rx:float,ry:float,color:String) -> String:
	return '<ellipse cx="%.2f" cy="%.2f" rx="%.2f" ry="%.2f" fill="%s" stroke="none"/>'%[x,y,rx,ry,color]

static func at(s:String,x:float,y:float,angle:=0.0,sx:=1.0,sy:=1.0) -> String:
	return '<g transform="translate(%.3f %.3f) rotate(%.3f) scale(%.3f %.3f)">%s</g>'%[x,y,angle,sx,sy,s]

static func rose() -> String:
	var s:=shape("M-7 3Q-22 -4 -24 8Q-17 16 -6 9L-11 19Q0 18 3 8Q13 19 21 11L12 3Z","#36bb8e",2.8)
	s+=shape("M-14 -2Q-21 -13 -9 -15Q-4 -23 5 -17Q16 -20 16 -10Q23 -2 12 5Q6 14 -4 9Q-16 10 -14 -2Z","#c30f4d",3)
	s+=shape("M-13 -8Q-10 4 5 5Q-4 -1 1 -6Q8 -11 11 -6Q13 -13 6 -14Q-5 -17 -13 -8Z",PINK,1.6,"#971441")
	s+=shape("M-10 -10Q-3 -16 6 -11M-2 -6Q-1 -10 4 -8M4 3Q13 0 14 -6","none",2.5,"#ff9ba8")
	return s

static func eye(wink:bool) -> String:
	if wink: return shape("M-15 1Q-2 -9 13 0","none",5)
	var s:=oval(0,0,15,15,"#fff8ff")+oval(1,0,11.9,14.8,"#353175")
	s+=oval(1,6,10.8,8.6,"#5757c8")+oval(1,10,8,4.7,SKY)+oval(2,-2,6.3,10,"#17265d")
	s+=shape("M-16 0L-21 -11L-15 -8Q-6 -19 11 -13L16 -7Q-4 -13 -16 0Z","#361933",2)
	return s+oval(-5,-5,4.6,4.7,"#ffffff")+oval(6,5,2.8,2.8,"#fff0ff")

static func head(a:float,blink:bool,hurt:bool,pose:bool,glasses:bool,training:bool) -> String:
	var col:="#" + ("665bd1" if training else "254399")
	var s:=shape("M56 117Q27 50 97 29Q104 7 68 23Q93 0 117 17L123 24Q190 13 205 88L199 120Z",col,4)
	s+=shape("M60 76Q53 57 65 54Q63 42 77 41Q79 27 95 31Q103 16 118 22Q132 10 145 23Q160 17 170 31Q184 28 190 44Q205 46 201 67L186 78Q130 25 72 83Z","#fff6f0",4)
	s+=shape("M75 49L85 59M96 34L101 48M119 24L121 41M144 26L141 39M167 34L161 48M189 46L177 57","none",3.2,"#d7bedd")
	s+=shape("M57 83L25 92Q40 108 65 103M199 75L229 77Q222 98 198 100","#fff3ef",4)
	s+=shape("M74 85Q74 47 134 50Q192 46 196 88L192 111Q184 145 138 148Q92 147 74 117Z","#ffe0d5",4)
	s+=oval(98,122,13,6,"#ffa7ac")+oval(178,119,12,6,"#ffa7ac")
	s+=at(eye(blink or hurt),109,104,-5)+at(eye(blink or hurt or pose),167,101,1,-1.0,1.0)
	s+=shape("M135 124Q140 128 145 123","none",2.2,"#a33056")
	s+=shape("M68 135Q28 77 81 54Q117 26 164 46Q208 59 200 117Q182 102 178 75Q161 85 151 83L155 91Q133 90 122 72Q118 89 88 94L97 80Q75 96 83 118L87 139L74 125L76 140Z",col,4)
	s+=shape("M70 82Q70 62 98 54L87 68L83 65ZM104 53L125 48L116 60L110 58L104 67ZM147 49L166 56L155 59Z","#507cd6",0)
	s+=shape("M87 72L96 62M136 68Q140 80 151 83M180 62L190 74","none",3,SKY)
	s+=shape("M111 55Q106 70 97 79M125 53Q121 66 122 73M156 53L170 67","none",2,"#1d347e")
	s+=at(shape("M-2 0L-18 -10Q-25 -1 -17 10ZM2 0L15 -10L19 8Z",SKY,3)+oval(0,0,5,6,"#ffe6b3"),62,65,-17+sin(a)*5)
	if glasses:
		s+=shape("M86 94H130L127 113Q107 129 90 111ZM146 94H189L185 111Q169 125 150 113ZM129 99H148","#252650",4)
		s+=shape("M98 105L104 98M158 105L164 98","none",4,SKY)
	s+=shape("M103 130L190 116M151 124Q159 136 168 131Q166 120 151 124Z","#65c06a",2.7,"#275541")
	s+=at(rose(),193,117+sin(a)*1.4,17,0.94,0.94)
	return s

static func arm() -> String:
	var s:=shape("M-11 0Q-18 15 -8 27L-7 44Q-12 59 2 58Q12 57 7 44L10 20Q19 3 8 -5Z","#ffcfbf")
	s+=shape("M-13 20Q-27 -7 -5 -10Q17 -14 16 12L13 21L7 18L2 23L-5 19Z","#fff4f4")
	s+=shape("M-11 23H11V34H-11ZM-10 40H10V46H-10Z","#2b326c",2.6)
	return s+oval(0,28,2.6,2.6,"#ffcc69")

static func leg(shoes:bool) -> String:
	var s:=shape("M-9 0L-8 31Q-7 39 7 38L10 0Z","#393059",3.6)
	s+=shape("M-10 29Q2 23 10 30Q27 31 17 42L-9 42Z","#64dfff" if shoes else "#181a3b")
	return s+shape("M-6 32H6","none",3,"#fff7ed")

static func figure(art,action:String,u:float,shot:int=0) -> String:
	var a:=TAU*u
	var run:=action=="run"
	var pose:=action=="signature"
	var hurt:=action=="hurt"
	var dash:=action=="dash"
	var sway:=sin(a)
	var stride:=sway*(32 if run else 4)
	var hop:=absf(sway)*6 if run else 2*sin(a)
	var toss:float=[0.0,0.35,1.0,0.55][shot]
	var twirl:=sin(PI*u) if pose else 0.0
	var lean:=4.0*sin(a-0.4)+float(dash)*19-10*float(hurt)-twirl*11
	var skirt:=PINK if art.training else "#252853"
	var left:=shape("M90 59Q39 46 56 126Q65 153 19 174Q28 181 44 176Q26 196 12 185Q42 234 90 188L108 117Z",BLUE,4)
	left+=shape("M66 128Q60 165 36 170Q63 168 69 154Q66 186 33 198Q84 204 83 146Z","#4999e9",0)
	left+=shape("M64 161Q63 181 48 189M43 201Q62 205 79 185","none",4,SKY)
	var s:String=art._pivot(left,76,87,6*sin(a-0.7)+5*int(run)+7*int(dash))
	s+=art._pivot(at(left,256,0,0,-1,1),184,86,6*sin(a+0.6)+6*int(run))
	var boot:=leg(art.sneakers)
	s+=at(boot,146,192-hop,(-stride-6 if not dash else 46))
	s+=at(boot,111,192-hop,(stride+8 if not dash else 62),-1,1)
	var body:=at(arm(),157,147,-26+stride*0.9-67*toss-93*twirl-25*int(dash))
	body+=shape("M104 127L93 142L108 166Q83 175 72 192Q80 206 93 202Q104 217 119 207Q130 222 146 208Q160 216 168 201Q182 208 188 194Q173 173 155 162L165 136Z","#fff6fb",4)
	body+=shape("M104 135H156L151 163Q181 173 186 187Q158 206 126 200Q94 205 75 188Q82 175 108 163Z",skirt)
	body+=shape("M115 132L149 132L145 159L161 186Q131 203 100 185L116 159Z","#fff5ef",2.5)
	body+=shape("M112 157H152V166H112Z","#24325e",2)
	body+=shape("M138 147L121 138L121 155L138 148L152 156L154 138Z","#5671cb",2)
	body+=oval(137,147,4,4,"#ffc44c")
	if art.necklace: body+=shape("M108 141Q127 175 155 142","none",4,"#ffca40")
	body+=at(arm(),101,149,20-0.7*stride+16*toss+34*twirl+47*int(dash),-1,1)
	var tilt:=lean*0.65
	var face:=head(a,u>0.85 and u<0.94,hurt,pose and u>0.22 and u<0.77,art.glasses,art.training)
	var off:=Vector2(sin(a)*2,-hop)
	art.head_transform=Transform2D(deg_to_rad(tilt),Vector2.ZERO)
	var center:=Vector2(130,118)
	art.head_transform.origin=center+off-center.rotated(deg_to_rad(tilt))
	s+=at(art._pivot(body,129,150,lean*0.58),0,-hop)
	s+=at(art._pivot(face,130,118,tilt),off.x,off.y)
	if pose or shot==2:
		for i in (7 if pose else 3):
			var theta:=a+i*2.4
			var pos:=Vector2(128+103*cos(theta),131+91*sin(theta))
			s+=at(rose(),pos.x,pos.y,theta*30,0.44,0.44)
	# Allow for the outward swing of the hair and the head tilt during a dash.
	var frame := Transform2D(0.0,Vector2(17,21)).scaled_local(Vector2(0.87,0.87))
	art.head_transform = frame * art.head_transform
	return at(s,17,21,0,0.87,0.87)
