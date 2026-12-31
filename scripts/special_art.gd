extends RefCounted

const INK := Color("402135")
const PAPER := Color("fff7d9")
const AQUA := Color("4bffea")
const GOLD := Color("ffda49")
const RED := Color("ff5458")
const BLUE := Color("4296dd")
const PINK := Color("ff89bd")

static func ground(c,g,t: float) -> void:
	var s = g.special
	if s.available:
		var p: Vector2 = s.point
		var rad: float = s.RADIUS
		c.draw_circle(p,rad,Color(AQUA,0.14))
		c.draw_arc(p,rad,0,TAU,64,INK,5,true)
		c.draw_arc(p,rad,0,TAU,64,AQUA,2,true)
		for i in 12:
			var start := t*0.55+i*TAU/12
			c.draw_arc(p,rad-6,start,start+0.23,12,Color(PAPER,0.85),3,true)
		if s.hold>0.0:
			c.draw_arc(p,rad,-PI/2,-PI/2+TAU*s.hold/s.HOLD,72,GOLD,8,true)
		_station(c,g,p-Vector2(0,61),0.0)
		var hint: String = s.ACTS[g.hero_id]+"  ·  "+("%.1f 秒"%maxf(0.0,s.HOLD-s.hold) if s.hold>0 else "停留 2 秒")
		c.rounded(Rect2(p+Vector2(-86,69),Vector2(172,29)),13,INK,2,AQUA)
		c.word(hint,p+Vector2(0,83),15,PAPER)
	for d in s.supplies:
		var q: Vector2 = d.pos
		var tint: Color = [AQUA,RED,GOLD][d.kind]
		c.shadow(q+Vector2(0,13),23,6)
		q.y -= 7+sin(t*4+q.x)*5
		c.draw_circle(q,33,Color(tint,0.23))
		c.draw_circle(q,24,INK)
		c.draw_circle(q,21,PAPER)
		c.draw_arc(q,26,-PI/2,-PI/2+TAU*d.left/15.0,48,tint,3,true)
		match int(d.kind):
			0:
				c.draw_arc(q,10,0,PI,16,INK,10,true)
				c.draw_arc(q,10,0,PI,16,RED,6,true)
				for sign_x in [-1,1]:
					var v := q+Vector2(sign_x*10,0)
					c.flat_line(v,v-Vector2(0,11),10,INK)
					c.flat_line(v,v-Vector2(0,10),6,RED if sign_x<0 else BLUE)
			1:
				c.flat_line(q+Vector2(-10,0),q+Vector2(10,0),9,RED)
				c.flat_line(q-Vector2(0,10),q+Vector2(0,10),9,RED)
			2:
				c.glint(q,18,RED,t)
				c.glint(q,13,GOLD,t)
		c.word(s.NAMES[d.kind],q+Vector2(0,39),14,tint,4)
		c.glint(q+Vector2(19,-18),7,PAPER,t*3)

static func flight(c,g) -> void:
	var s = g.special
	for i in s.flights.size():
		var u := clampf((0.72-float(s.flight_left)-0.014*(i%9))/0.59,0,1)
		if u>=1: continue
		var q: Vector2 = s.flights[i].lerp(g.player,1.0-pow(1.0-u,2))
		q.y -= 72*sin(u*PI)
		c.item(8,q,27-u*9,u*TAU)

static func _station(c,g,q: Vector2,u: float) -> void:
	c.shadow(q+Vector2(0,44),38,10)
	c.rounded(Rect2(q+Vector2(-33,30),Vector2(66,16)),7,BLUE,3,INK)
	c.flat_line(q+Vector2(0,32),q-Vector2(0,18),12,INK)
	c.flat_line(q+Vector2(0,32),q-Vector2(0,18),6,PAPER)
	match int(g.hero_id):
		0:
			c.rounded(Rect2(q-Vector2(48,44),Vector2(96,58)),9,PAPER,4,INK)
			c.draw_rect(Rect2(q-Vector2(18,27),Vector2(36,26)),RED,false,3)
			for j in 5:
				c.flat_line(q+Vector2(-21+j*10.5,0),q+Vector2(-12+j*6,27),4,INK)
				c.flat_line(q+Vector2(-21+j*10.5,0),q+Vector2(-12+j*6,27),2,PAPER)
			for j in 2: c.flat_line(q+Vector2(-16+j*4,14+j*12),q+Vector2(16-j*4,14+j*12),3,PAPER)
			c.flat_line(q-Vector2(23,0),q+Vector2(23,0),10,INK)
			c.flat_line(q-Vector2(23,0),q+Vector2(23,0),6,RED)
		1:
			for j in 3:
				var v := q+Vector2(-29,-34+j*19)
				if u>0.48: v += Vector2((-1 if j%2 else 1)*135*(u-0.48),160*pow(u-0.48,2))
				c.rounded(Rect2(v,Vector2(58,19)),5,Color("ed9153"),3,INK)
				c.flat_line(v+Vector2(10,7),v+Vector2(31,7),2,GOLD)
		2:
			c.rounded(Rect2(q-Vector2(36,40),Vector2(72,71)),9,INK,3,PINK)
			for dx in [-20,-10,0,10,20]: c.draw_circle(q+Vector2(dx,-30),3,AQUA)
			c.draw_circle(q,23,PINK)
			c.draw_circle(q,19,INK)
			c.draw_circle(q,9,GOLD)
		3:
			c.rounded(Rect2(q-Vector2(44,36),Vector2(88,48)),10,AQUA,4,INK)
			c.word("I KUN",q-Vector2(0,11),20,INK,0,true)
			for j in [-1,1]:
				c.flat_line(q+Vector2(j*34,11),q+Vector2(j*55,-28),8,INK)
				c.flat_line(q+Vector2(j*40,0),q+Vector2(j*55,-28),5,PINK)
		4:
			c.rounded(Rect2(q-Vector2(45,39),Vector2(90,61)),8,INK,3,GOLD)
			c.word("TOP %02d"%maxi(1,25-roundi(u*32)),q-Vector2(0,21),16,GOLD,0,true)
			for i in 7:
				var h := 5+((i+int(u*30))%5)*4
				c.rounded(Rect2(q+Vector2(-34+i*10,13-h),Vector2(7,h)),2,AQUA)
		5:
			c.rounded(Rect2(q-Vector2(32,36),Vector2(64,60)),13,RED,4,INK)
			c.rounded(Rect2(q-Vector2(22,21),Vector2(44,9)),4,INK)
			c.heart(q+Vector2(0,5),true)
		6:
			c.rounded(Rect2(q-Vector2(27,42),Vector2(54,67)),6,PAPER,3,INK)
			c.rounded(Rect2(q-Vector2(20,35),Vector2(40,41)),3,BLUE)
			c.glint(q-Vector2(0,14),18,GOLD)
			c.flat_line(q+Vector2(-15,14),q+Vector2(15,14),3,RED)
		7:
			for dx in [-34,34]:
				c.rounded(Rect2(q+Vector2(dx-6,-32),Vector2(12,66)),5,INK)
				c.draw_circle(q+Vector2(dx,-32),9,GOLD)
			c.rounded(Rect2(q+Vector2(-45,-19),Vector2(90,29)),5,GOLD,4,INK)
			for dx in [-32,-12,8,28]: c.flat_line(q+Vector2(dx,-13),q+Vector2(dx+7,3),6,INK)
		9:
			c.rounded(Rect2(q+Vector2(-45,5),Vector2(90,13)),6,PAPER,3,INK)
			c.draw_arc(q+Vector2(27,-15),14,0,TAU,24,INK,10,true)
			c.draw_arc(q+Vector2(27,-15),14,0,TAU,24,GOLD,4,true)
			c.rounded(Rect2(q-Vector2(31,32),Vector2(62,41)),15,PAPER,4,INK)
			c.rounded(Rect2(q-Vector2(29,34),Vector2(58,12)),6,Color("bc5637"),3,INK)
			for k in 5:
				c.draw_circle(q+Vector2(0,-9)+Vector2.from_angle(k*TAU/5+u*TAU)*6,5,PINK)
			c.draw_circle(q-Vector2(0,9),4,GOLD)
		8:
			c.draw_circle(q,37,INK)
			c.draw_circle(q,32,BLUE)
			c.draw_arc(q,26,0,TAU,48,PAPER,4,true)
			c.draw_arc(q,15,0,TAU,40,RED,6,true)
			c.draw_circle(q,5,GOLD)

static func performance(c,g) -> void:
	var s = g.special
	var u: float = s.time/s.DURATION
	var p: Vector2 = s.point
	var sign_x := 1.0 if g.player.x<=p.x else -1.0
	var q := p+Vector2(94*sign_x,-40)
	var h := p+Vector2(-76*sign_x,34)
	var hero: int = g.hero_id
	var tone: Color = [GOLD,RED,PINK,AQUA,GOLD,PINK,AQUA,GOLD,BLUE,PINK,RED,PINK,AQUA][hero]
	c.draw_rect(Rect2(c.cam_pos-Vector2(10,10),Vector2(1300,740)),Color("221738ad"))
	c.draw_colored_polygon(PackedVector2Array([p+Vector2(-50,-800),p+Vector2(50,-800),p+Vector2(195,82),p+Vector2(-195,82)]),Color(tone,0.15))
	c.xform(p+Vector2(0,80),0,Vector2(1,0.22))
	c.draw_circle(Vector2.ZERO,195,Color(tone,0.31))
	c.reset_xform()
	_station(c,g,q,u)
	var k := clampf((u-0.2)/0.52,0,1)
	var at: Vector2 = g.player.lerp(h,smoothstep(0,0.2,u)*(1.0-smoothstep(0.86,1.0,u)))
	if hero==1: at += (q-at)*sin(PI*clampf((u-0.2)/0.57,0,1))*0.76
	if hero==0: at.y -= 28*sin(k*PI)
	var clip := "signature"
	if hero==0: clip = "gather" if u<0.2 else ("release" if u<0.44 else "follow")
	if hero==1: clip = "dash"
	c.shadow(at+Vector2(0,40),39,9)
	c.player_pose(clip,s.time,at,118,sign_x<0)
	match hero:
		0:
			var ball := (at+Vector2(35*sign_x,-31)).lerp(q,k)
			ball.y -= 82*4*k*(1-k)
			ball.y += pow(maxf(0,u-0.72)*4.0,2)*78
			if u<0.92: c.pose("ball",0,ball,38,false,u*TAU*2)
		1,7:
			for j in 3:
				var v := fposmod(u*1.5+j/3.0,1)
				c.draw_arc(q,15+v*70,0,TAU,48,Color(tone,1.0-v),5,true)
			if hero==7: c.item(g.Heroes.STARTERS[hero],at+Vector2(42*sign_x,0),59)
		2,3,4,5:
			for j in 7:
				var v := fposmod(u*1.5-j/7.0,1.0)
				var a := at.lerp(q,v)+Vector2(0,-sin(PI*v)*(45+13*(j%3)))
				if hero==5: c.heart(a,true)
				elif hero==4: c.item(8,a,25,v*TAU)
				elif hero==3: c.glint(a,10,tone,u*TAU)
				else: c.word("♪" if j%2 else "♫",a,25,PINK,4)
		6:
			for dx in [-1,1]:
				for dy in [-1,1]:
					var corner := q+Vector2(dx,dy)*(76-25*k)
					c.flat_line(corner,corner-Vector2(dx*20,0),4,PAPER)
					c.flat_line(corner,corner-Vector2(0,dy*20),4,PAPER)
			c.draw_circle(q,90,Color(1,1,1,maxf(0,1-absf(u-0.56)*10)))
		9:
			for j in 9:
				var angle := j*TAU/9+u*TAU
				var point := at.lerp(q,k)+Vector2.from_angle(angle)*Vector2(80,57)*sin(PI*u)
				c.draw_circle(point,6,PINK,true,-1,true)
				c.glint(point+Vector2(3,-4),5,PAPER,angle)
		8:
			var plane := at.lerp(q,k)+Vector2(0,-sin(PI*k)*53)
			c.item(g.Heroes.STARTERS[hero],plane,60,-0.5+k)
	if u>0.65:
		for j in 12:
			c.glint(q+Vector2.from_angle(j*TAU/12)*(u-0.65)*225,8,tone,u*5)
	c.word(s.ACTS[hero]+"！",p+Vector2(0,122),26,tone,6)
