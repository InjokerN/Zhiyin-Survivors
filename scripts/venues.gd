extends RefCounted

# Indexed by HeroStyle.Hero. Four opening landmarks are reflected and jittered
# per wave. Subsequent landmarks follow the venue's outer lanes.
const Hero = preload("res://scripts/hero_style.gd").Hero
const NAMES := ["落日篮场","青竹武馆","霓虹音浪","星光巡游","午夜机房","花信邮局","银盐片场","货运后台","云端跑道","蔷薇茶庭","沸腾夜市","电音天台","全息法务厅"]
const ANCHOR := [&"scoreboard",&"dummy",&"amp",&"lightboard",&"server",&"mailbox",&"camera",&"gantry",&"beacon",&"trellis",&"hotpot_stove",&"synth_tower",&"holo_pillar"]
const CACHE := [&"ball_bin",&"tile",&"vinyl",&"fanlight",&"battery",&"parcel",&"flashbulb",&"shield_box",&"windbag",&"teacup",&"chili_jar",&"neon_tube",&"seal_box"]
const HARD := ["计分牌","木人桩","吉他音箱","应援灯墙","服务器","邮筒","摄影机","吊架","信标塔","花架","老灶台","混音灯塔","证据立柱"]
const SOFT := ["装球筐","瓦片堆","黑胶唱片","荧光棒","充电池","爱心包裹","闪光灯","盾牌箱","风袋","红茶杯","辣酱坛","霓虹灯管","封条箱"]
const MOVERS := ["运球车","石狮座","巡演鼓台","花车","巡检机器人","邮车","轨道摄影车","叉车","滑行飞机","点心车","串串推车","滑轨激光架","卷宗巡逻车"]
const BONUS := ["散落 4 粒玉米","震晕附近敌人","减速附近敌人","热度 +6","武器冷却缩短","生命 +6","冻结附近敌人","补充 1 层护盾","冲刺立即就绪","无敌 1.5 秒","点燃附近敌人","感电并热度 +5","使附近敌人易伤"]
const COLORS := ["ffac54","b5ee7d","f488ea","79ffdf","78ddff","ff9aaa","fff0af","ffbf56","abfaff","ff9cbe","ff7849","c77dff","60d8ff"]
const MARKS := [
	[Vector2(-355,-165), Vector2(360,165), Vector2(365,-165), Vector2(-360,165)],
	[Vector2(-273,-158), Vector2(480,-64), Vector2(272,158), Vector2(-474,76)],
	[Vector2(-422,12), Vector2(85,-225), Vector2(419,-13), Vector2(-84,225)],
	[Vector2(-434,-146), Vector2(255,-143), Vector2(437,138), Vector2(-258,140)],
	[Vector2(-328,-190), Vector2(329,-190), Vector2(-328,75), Vector2(329,75)],
	[Vector2(-470,85), Vector2(233,179), Vector2(470,85), Vector2(-233,179)],
	[Vector2(-404,172), Vector2(405,-174), Vector2(-242,-128), Vector2(240,128)],
	[Vector2(-291,40), Vector2(476,199), Vector2(291,40), Vector2(-476,199)],
	[Vector2(-448,-192), Vector2(225,-163), Vector2(-225,163), Vector2(448,192)],
	[Vector2(-348,-112), Vector2(-134,222), Vector2(348,112), Vector2(134,-222)],
	[Vector2(-380,-140), Vector2(380,-140), Vector2(-380,140), Vector2(380,140)],
	[Vector2(-420,-150), Vector2(420,150), Vector2(420,-150), Vector2(-420,150)],
	[Vector2(-340,-170), Vector2(340,170), Vector2(-340,170), Vector2(340,-170)],
]

static func placement(id:int, i:int, rng:RandomNumberGenerator, flip:Vector2) -> Vector2:
	if i < 4:
		return (MARKS[id][i] + Vector2(rng.randf_range(-32,32),rng.randf_range(-26,26))) * flip
	var side := 1 if i%2 else -1
	var u := rng.randf_range(-1,1)
	var v := rng.randf_range(-1,1)
	match id:
		Hero.TRAINEE: return Vector2(side*(785+165*v),u*540)
		Hero.FIGHTER: return Vector2(u*1130,side*(456+84*v))
		Hero.ROCKER: return Vector2.from_angle(u*PI)*Vector2(990+v*143,516+v*86)
		Hero.LEADER: return Vector2(1070*u,side*381+123*sin(5*u)+v*54)
		Hero.GRINDER: return Vector2(side*(608+322*rng.randi_range(0,1))+v*38,u*580)
		Hero.FAN: return Vector2(1000*u,side*(530-absf(u)*200)+v*68)
		Hero.PHOTOGRAPHER: return Vector2(1150*u,side*(300+248*absf(u))+v*54)
		Hero.STAGEHAND: return Vector2(side*(698+365*rng.randi_range(0,1)),v*575).snapped(Vector2(44,78))
		Hero.ROSE: return Vector2(1110*u,side*(470-160*cos(u*TAU))+v*42)
		_: return Vector2(1150*u,side*410+105*u+v*36)

static func reward(g, id:int, p:Vector2) -> void:
	var radius := 235 if id == Hero.ROCKER else 192
	g._fx("ring",p,p,radius if id in [Hero.ROCKER,Hero.FIGHTER,Hero.PHOTOGRAPHER] else 82,COLORS[id],0.36)
	var note: String = BONUS[id]
	match id:
		Hero.TRAINEE: g.props._scatter(g,p,4,1)
		Hero.FIGHTER, Hero.ROCKER, Hero.PHOTOGRAPHER:
			for enemy in g.enemies:
				if enemy == g.boss or enemy.undercover or enemy.pos.distance_to(p)>radius: continue
				if id==Hero.FIGHTER: enemy.stun = maxf(enemy.stun,0.9)
				elif id==Hero.ROCKER: enemy.slow = maxf(enemy.slow,2.5)
				else: enemy.frozen = maxf(enemy.frozen,1.15)
		Hero.LEADER:
			var previous := roundi(g.hype.heat)
			g.hype.add_heat(6,g)
			note = "热度 +%d" % (roundi(g.hype.heat)-previous)
		Hero.GRINDER:
			for k in g.cds.size(): g.cds[k] = maxf(0.0,g.cds[k]-0.65)
		Hero.FAN:
			var previous: int = g.hp
			g.hp = mini(g.max_hp(),g.hp+6)
			note = "生命 +%d"%(g.hp-previous) if g.hp>previous else "生命已满"
		Hero.STAGEHAND:
			if g.shield_charges >= g.max_shield_charges(): note = "护盾已满"
			else: g.shield_charges += 1
		Hero.PILOT: g.dash_cd = 0.0
		Hero.ROSE: g.invincible = maxf(g.invincible,1.5)
		Hero.ALCHEMIST:
			for enemy in g.enemies:
				if enemy == g.boss or enemy.undercover or enemy.pos.distance_to(p) > 195.0: continue
				enemy.burn = maxf(enemy.burn, 3.0)
				enemy.burn_source = -1
		Hero.DJ:
			for enemy in g.enemies:
				if enemy == g.boss or enemy.undercover or enemy.pos.distance_to(p) > 195.0: continue
				g._apply_damage(enemy, -1, roundi(18.0 * g.power()), false, 0.0, false)
			g.hype.add_heat(5, g)
		Hero.MARSHAL:
			for enemy in g.enemies:
				if enemy.undercover or enemy.pos.distance_to(p) > 205.0: continue
				enemy.fragile = maxf(enemy.fragile, 3.0)
	if g.special.message_left<=0:
		g.special.message = SOFT[id]+"   "+note
		g.special.message_left = 1.25
	if g.graphics: g.bonus_taken.emit()
