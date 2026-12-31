extends RefCounted

# Hand-drawn costume pieces in the same 256-unit coordinates as chick_art.
enum Hero { TRAINEE, FIGHTER, ROCKER, LEADER, GRINDER, FAN, PHOTOGRAPHER, STAGEHAND, PILOT, ROSE, ALCHEMIST, DJ, MARSHAL }
enum Look { NEAT, RUFFLED, CRITICAL, POLISHED }
const NAMES := ["中分练习生","铁山功夫坤","鬼畜摇滚坤","大粉团长鸡","打榜肝帝鸡","真爱铁粉鸡","追光摄影鸡","铁盾场务鸡","纸翼导航鸡","蔷薇女仆","火锅整活鸡","电音搓碟鸡","金牌巡场鸡"]
const COLORS := ["#ebe5f8","#52506b","#ef4f93","#42d7b2","#5576ad","#ffb8b5","#18c6ca","#ff9029","#79cfff","#fa709e","#ff6b3d","#b565ff","#4cc9f0"]

static func condition(hp: int, maximum: int, grooming: bool) -> int:
	if grooming and hp > 0: return Look.POLISHED
	if hp >= maximum: return Look.NEAT
	return Look.CRITICAL if hp * 100 <= maxi(1, maximum) * 35 else Look.RUFFLED

static func _ink(s: String) -> String:
	return '<g stroke="#341b24" stroke-width="5">'+s+'</g>'

static func _heart(x: float,y: float,size: float,color: String) -> String:
	return '<g transform="translate(%s %s) scale(%s)"><path d="M0 19 C-44 -4 -13 -30 0 -13 C15 -31 42 -4 0 19Z" fill="%s" stroke="#341b24" stroke-width="4"/><path d="M-15 -6 Q-13 -12 -8 -10" fill="none" stroke="#fff7d2" stroke-width="4"/></g>'%[x,y,size,color]

static func _star(x: float,y: float,r: float,fill: String) -> String:
	return '<g transform="translate(%s %s) scale(%s)"><path d="M0 -19 L5 -5 18 0 5 5 0 19 -5 5 -18 0 -5 -5Z" fill="%s" stroke="#341b24" stroke-width="2.5"/></g>'%[x,y,r,fill]

# Hat emblems remain visible above the critical-health spikes.
static func _crew_mark(id: int) -> String:
	match id:
		Hero.PHOTOGRAPHER:
			return _ink("""
			<g transform="rotate(-9 87 55)">
			<rect x="65" y="40" width="44" height="29" rx="5" fill="#fff4b8" stroke-width="4"/>
			<path d="M72 49H80L77 55H82L74 63 76 57H71Z" fill="#ed604a" stroke="none"/>
			<path d="M89 49H102 M88 57H98" stroke-width="4"/>
			</g>""")
		Hero.STAGEHAND:
			return _ink("""
			<path d="M131 37L151 31 170 37 168 53Q166 64 151 70Q135 65 133 53Z" fill="#344353" stroke-width="4"/>
			<path d="M139 51L142 41 151 48 160 41 163 51 151 61Z" fill="#ffe653" stroke="none"/>
			""")
		Hero.PILOT:
			var goggles := _ink('<path d="M53 73Q130 39 207 59" stroke-width="16" fill="none"/>')
			for x in [108,178]:
				goggles += _ink("""<g transform="translate(%d 55) rotate(-8)">
				<rect x="-31" y="-22" width="62" height="45" rx="18" fill="#fff1bd"/>
				<rect x="-24" y="-15" width="48" height="31" rx="12" fill="#2973ad" stroke-width="3"/>
				<path d="M-21 3Q-23 -11 -14 -12H0L-16 8Z M-8 12L9 -12H16L0 13Z" stroke="none" fill="#92f5ff"/>
				</g>""" % x)
			return goggles
		Hero.ALCHEMIST:
			return _ink('<path d="M118 42Q128 28 138 42L128 56Z" fill="#ff5436" stroke-width="3"/>')
		Hero.DJ:
			return _ink('<rect x="108" y="34" width="40" height="16" rx="8" fill="#60f9f1" stroke-width="3"/>')
		Hero.MARSHAL:
			return _ink('<path d="M114 38L128 30 142 38 139 54Q128 60 117 54Z" fill="#ffda49" stroke-width="3"/>')
	return ""

static func hair(id: int) -> String:
	match id:
		Hero.FIGHTER:
			return _ink("""
			<path fill="#473754" d="M54 99Q30 69 67 44L52 38Q78 26 101 33L93 20 132 32Q169 15 195 44L191 32Q215 47 205 83L178 66 159 77 140 61 92 82 90 112 73 95 63 116Z"/>
			<path fill="#837794" stroke="none" d="M69 55L109 40 94 53 149 36 123 55 171 43 159 58 81 74Z"/>
			<path fill="#e83837" d="M56 70Q121 49 201 59L207 80Q133 72 60 96Z"/>
			<path fill="none" stroke="#ff9554" stroke-width="4" d="M69 75Q147 55 196 64"/>
			<path fill="#bd222e" d="M59 80Q31 88 26 56L45 63 33 46Q52 51 67 78 M58 84Q46 112 26 114L36 101 23 98Q38 74 58 84Z"/>
			<circle cx="60" cy="83" r="14" fill="#ff4a37"/>
			<circle cx="148" cy="67" r="15" fill="#ffcb52"/>
			<path fill="#a33124" stroke="none" d="M149 56L139 69H147L144 78 158 64H150Z"/>
			""")
		Hero.ROCKER:
			return _ink("""
			<path fill="#512567" d="M62 105L22 94 44 79 24 54 66 56 53 24 105 42 124 16 146 38 182 28 179 44 217 41 204 70 223 87 182 77 161 61 129 88 136 65 93 94 101 70Z"/>
			<path fill="#fd499f" d="M49 73L85 60 77 37 121 55 125 36 153 52 191 39 185 54 205 53 183 69 158 56 108 77 115 63 65 88Z" stroke-width="3"/>
			<path d="M54 84L78 69 68 67 97 59 M151 50L169 43" fill="none" stroke="#ffcbe7" stroke-width="5"/>
			<path d="M61 98L85 83 73 103 85 105 62 128 68 109 55 112Z" fill="#ffe34d" stroke-width="3"/>
			""")
		Hero.LEADER:
			return _ink("""
			<circle cx="64" cy="60" r="32" fill="#188f86"/><circle cx="185" cy="54" r="28" fill="#188f86"/>
			<path fill="#43d8ab" d="M54 104Q30 60 84 47L162 42Q202 45 211 80L181 75 176 62Q150 81 105 84L114 68Q91 95 54 104Z"/>
			<path d="M47 54Q53 40 68 40 M183 37Q195 36 200 47 M60 81L86 65" fill="none" stroke="#9bffcd"/>
			<path d="M46 96Q100 13 210 73" fill="none" stroke-width="15"/><path d="M46 96Q100 13 210 73" stroke="#ffc638" fill="none" stroke-width="7"/>
			<g transform="rotate(-6 131 46)"><rect x="86" y="23" width="90" height="41" rx="10" fill="#193446"/>
			<rect x="92" y="29" width="78" height="29" rx="6" fill="none" stroke="#75ffcf" stroke-width="3"/>
			<path d="M106 36H121 M113 36V51 M106 51H121" stroke="#fff7a0" fill="none"/>
			<path d="M143 54C110 36 136 27 143 38 151 26 173 39 143 54Z" fill="#ff7691" stroke="none"/></g>
			<path d="M51 78L57 90 71 91 60 101 63 114 51 107 39 114 42 100 32 91 46 89Z" fill="#fff388" stroke-width="4"/>
			""")
		Hero.GRINDER:
			return _ink("""
			<path d="M55 104L41 81 55 77 38 62 69 58Q106 20 132 41Q129 21 103 23Q127 11 148 37L173 23 166 40Q203 44 207 78L188 67 181 79 159 68 136 81 139 66 91 90 99 72 78 104Z" fill="#294060"/>
			<path fill="#567cb0" stroke="none" d="M60 68L105 46 95 56 159 45 141 54 179 52 126 68 132 55 84 74Z"/>
			<path d="M55 90Q52 26 137 36" fill="none" stroke-width="15"/><path d="M55 90Q52 26 137 36" fill="none" stroke="#b8f243" stroke-width="6"/>
			<rect x="37" y="78" width="36" height="49" rx="15" fill="#1a2f43"/>
			<path fill="#befd50" stroke="none" d="M57 83L43 108 54 106 51 120 68 96 57 99Z"/>
			""")
		Hero.FAN:
			return _ink("""
			<path fill="#ffb0ab" d="M55 109Q18 96 47 74Q30 46 72 47Q79 24 112 35Q131 17 155 37Q202 27 204 61Q225 79 197 85Q169 86 163 59Q150 91 119 74Q107 100 81 89Q75 111 55 109Z"/>
			<path fill="#ffdcbe" stroke="none" d="M48 71Q44 51 79 55Q78 35 114 43Q136 28 163 46Q185 35 197 59Q169 45 155 52Q129 42 115 59Q92 52 79 69Z"/>
			<path fill="#ee486b" d="M70 62Q20 75 34 39Q40 23 72 48Q96 10 107 38Q115 67 70 62Z"/>
			<path d="M49 44L62 54 48 54 M91 39L80 52 96 48" stroke="#ffadb3" fill="none" stroke-width="4"/>
			""")+_heart(71,56,0.68,"#fff0a7")
		Hero.PHOTOGRAPHER:
			return _ink("""
			<path d="M55 70Q20 82 47 108L46 124 68 111 79 118 92 77 113 84 146 62 162 76 188 62 205 83 207 51Z" fill="#203953"/>
			<path d="M43 89Q14 77 41 54Q60 32 107 27L101 18 123 15 130 26Q191 22 203 51L190 65Q107 57 52 99Z" fill="#0ea0ae"/>
			<path d="M40 67Q70 25 155 33L108 44Q66 51 40 67Z" fill="#66fff1" stroke="none"/>
			<path d="M103 67Q177 39 222 60L203 76Q168 63 103 77Z" fill="#224258"/>
			<path d="M127 66Q170 54 211 63" fill="none" stroke="#60e0db" stroke-width="4"/>
			""")+_crew_mark(id)
		Hero.STAGEHAND:
			return _ink("""
			<path d="M46 75Q51 21 118 26Q188 15 204 64L206 78 56 95Z" fill="#ff9122"/>
			<path d="M69 64Q76 34 115 32L105 50Z M117 56Q121 30 139 27L145 60Z" fill="#ffcf46" stroke="none"/>
			<path d="M80 63Q84 42 98 38" fill="none" stroke="#fff7bc" stroke-width="7"/>
			<path d="M107 61L114 27Q119 18 137 23L135 55" fill="#ffb932" stroke-width="4"/>
			<path d="M43 76Q105 52 215 62L227 77Q141 68 49 96Q35 89 43 76Z" fill="#ffb82d"/>
			<path d="M54 82L102 70 M187 68L214 70" fill="none" stroke="#fff391" stroke-width="5"/>
			<rect x="46" y="88" width="29" height="34" rx="10" fill="#40445a"/>
			<path d="M56 97V111" stroke="#ffae30" stroke-width="6"/>
			""")+_crew_mark(id)
		Hero.PILOT:
			return _ink("""
			<path d="M48 109C28 69 58 19 124 22Q184 15 202 66L169 70 128 59 82 80 79 118Q74 145 48 129Z" fill="#4aa1ed"/>
			<path d="M57 86Q53 32 119 28L100 41 83 75Z M119 28Q158 20 179 44L147 41Z" fill="#9af2ff" stroke="none"/>
			<path d="M81 86L42 70 29 73Q33 85 49 89L35 90Q42 105 76 101Z" fill="#fff5ce" stroke-width="4"/>
			<circle cx="64" cy="112" r="14" fill="#ffe059" stroke-width="4"/>
			<circle cx="64" cy="112" r="6" fill="#bc593e" stroke="none"/>
			""")+_crew_mark(id)
		Hero.ALCHEMIST:
			return _ink("""
			<path d="M68 74Q56 44 88 38Q100 24 128 28Q156 24 168 38Q200 44 188 74Z" fill="#fff7e6"/>
			<rect x="72" y="66" width="112" height="16" rx="6" fill="#ff6b3d"/>
			<path d="M90 66V78 M128 66V78 M166 66V78" stroke="#ffd86e" stroke-width="4"/>
			""")+_crew_mark(id)
		Hero.DJ:
			return _ink("""
			<path d="M54 90Q64 28 128 30Q192 28 202 90" fill="none" stroke-width="12"/>
			<path d="M54 90Q64 28 128 30Q192 28 202 90" fill="none" stroke="#b565ff" stroke-width="5"/>
			<rect x="44" y="76" width="28" height="44" rx="11" fill="#2b1e48"/>
			<rect x="184" y="76" width="28" height="44" rx="11" fill="#2b1e48"/>
			<circle cx="58" cy="98" r="7" fill="#60f9f1" stroke="none"/>
			<circle cx="198" cy="98" r="7" fill="#60f9f1" stroke="none"/>
			""")+_crew_mark(id)
		Hero.MARSHAL:
			return _ink("""
			<path d="M56 76Q64 34 128 32Q192 34 200 76Z" fill="#1e3a5f"/>
			<path d="M48 76Q128 62 208 76L200 88Q128 76 56 88Z" fill="#0f233d"/>
			<path d="M62 71Q128 60 194 71" fill="none" stroke="#ffda49" stroke-width="5"/>
			""")+_crew_mark(id)
	return ""

static func face(id: int, glasses: bool, shut: float) -> String:
	if id==Hero.ROCKER and not glasses:
		return _ink("""
		<path d="M73 91L146 96 158 94 212 86 203 116 179 120 153 102 132 122 102 122Z" fill="#301c47"/>
		<path d="M92 98L116 101 104 115Z M162 99L185 96 176 110Z" fill="#60f9f1" stroke="none"/>
		<path d="M120 101L132 101 119 115 111 115Z M191 95L201 94 190 109 182 110Z" stroke="none" fill="#ff6bc2"/>
		""")
	if id==Hero.GRINDER:
		var s := _ink("""<path d="M102 116Q113 132 133 119 M169 116Q182 129 192 115" fill="none" stroke="#834161" stroke-width="7"/>""")
		if shut<0.8 and not glasses:
			s += _ink("""<path fill="#ffc12e" d="M102 102Q105 78 132 94L135 104Z M168 101Q185 80 194 100Z" stroke-width="3"/>""")
		return s
	if id==Hero.FAN:
		return _heart(87,124,0.43,"#f55970")
	if id==Hero.PHOTOGRAPHER and not glasses:
		return _ink("""
		<path d="M87 100L96 101 M96 94V113Q96 123 106 123H132Q142 123 142 113V93Q142 82 132 82H106Q96 82 96 94Z" fill="none" stroke-width="4"/>
		<path d="M101 96V89H109 M129 117H136V111" fill="none" stroke="#12bab9" stroke-width="4"/>
		""")
	if id==Hero.STAGEHAND:
		return _ink('<path d="M61 106Q63 138 104 135" fill="none"/><rect x="97" y="129" width="22" height="12" rx="6" fill="#435561" stroke-width="3"/>')
	if id==Hero.PILOT:
		return _ink('<path d="M84 122L105 118 95 127 82 129Z" fill="#ed4756" stroke-width="2"/>')
	if id==Hero.ALCHEMIST:
		return _ink('<path d="M80 124Q92 116 100 124" fill="none" stroke="#ff6b3d" stroke-width="4"/>')
	if id==Hero.DJ and not glasses:
		return _ink('<rect x="86" y="96" width="84" height="18" rx="7" fill="#1e1538"/><path d="M94 105H122 M134 105H162" stroke="#60f9f1" stroke-width="4"/>')
	if id==Hero.MARSHAL and not glasses:
		return _ink('<path d="M86 98H124 M134 98H172" stroke="#4cc9f0" stroke-width="4"/>')
	return ""

static func jersey(id: int) -> String:
	match id:
		Hero.FIGHTER:
			return _ink("""
			<path fill="#232a41" d="M69 147L93 126 170 132 194 151 182 171 182 200 149 212 128 204 90 213 72 204Z"/>
			<path d="M90 138L147 181 172 143 M169 143L106 194" stroke="#ffd57c" stroke-width="9" fill="none"/>
			<path fill="#e73a37" d="M72 176L181 184 180 198 73 192Z M109 185L81 214 110 209 119 189 138 206 139 187Z"/>
			""")
		Hero.ROCKER:
			return _ink("""
			<path fill="#502760" d="M48 142L90 127 167 131 210 131 188 166 187 203 143 211 126 201 77 210 68 177Z"/>
			<path fill="#f54b97" d="M65 152L106 138 142 198 168 141 198 139 161 193 130 203Z" stroke-width="3"/>
			<path fill="#55f2ee" d="M164 157L136 185 150 185 144 204 174 173 160 175Z" stroke-width="3"/>
			""")+_star(91,173,0.7,"#ffe665")+_star(175,194,0.45,"#faf3ff")
		Hero.LEADER:
			return _ink("""
			<path fill="#188f89" d="M70 141L126 123 190 142 183 175 200 203Q131 218 63 201L79 174Z"/>
			<path d="M70 195Q123 210 193 196 M86 172Q140 191 178 171" fill="none" stroke="#7cffce" stroke-width="7"/>
			<path d="M101 144L134 183 171 145" fill="#fffed4" stroke-width="4"/>
			""")+_star(141,168,0.8,"#ffd137")
		Hero.GRINDER:
			return _ink("""
			<path d="M67 131Q35 142 70 177L73 200Q122 221 188 198L186 147Z" fill="#5172d5"/>
			<path d="M77 150L98 175 139 197 175 149 M80 199H179" stroke="#baf14c" fill="none" stroke-width="8"/>
			""")
		Hero.FAN:
			return _ink("""
			<path fill="#ffeed4" d="M50 149Q111 103 185 142L201 171 169 202 88 201Z"/>
			<path fill="#ee6484" d="M86 138L103 131 121 165 160 161 168 136 184 140 184 198Q150 216 126 204Q101 218 73 198L74 165 96 166Z"/>
			<path d="M84 193Q112 210 126 197Q150 210 178 194" fill="none" stroke="#fff1b0" stroke-width="3" stroke-dasharray="6 5"/>
			""")+_heart(144,180,1.18,"#fff099")
		Hero.PHOTOGRAPHER:
			return _ink("""
			<path d="M55 143L94 123 178 135 202 158 183 172 183 200 132 211 78 200Z" fill="#21445d"/>
			<path d="M71 142L103 141 126 207 73 199Z M159 144L189 148 186 198 143 208Z" fill="#10bcba" stroke-width="4"/>
			<path d="M86 163H104 M160 165H179" stroke="#b7ffff" stroke-width="5"/>
			<g transform="rotate(8 140 184)"><rect x="122" y="171" width="36" height="28" rx="4" fill="#fff2bf" stroke-width="4"/>
			<path d="M128 181H151M128 189H139" stroke-width="4"/></g>
			""")
		Hero.STAGEHAND:
			return _ink("""
			<path d="M62 144L100 127 174 135 199 157 185 173 186 205 139 211 119 201 72 206Z" fill="#374356"/>
			<path d="M65 138L103 134 121 177V209L66 201Z M166 135L192 139V198L146 208V172Z" fill="#ff7a26"/>
			<path d="M82 155L93 187 M177 150L167 188 M72 181L115 188 M152 187L187 180" stroke="#fff172" stroke-width="9" fill="none"/>
			<path d="M68 197L115 204 M154 201L190 194" stroke-width="8" fill="none"/>
			""")
		Hero.PILOT:
			return _ink("""
			<path d="M56 144L113 127 173 135 204 155 184 169Q200 213 143 210L118 205 76 206Z" fill="url(#pants)"/>
			<path d="M88 166L118 194 M176 162L151 193" stroke="#fff9d4" stroke-width="8" fill="none"/>
			<path d="M78 137Q49 134 20 109L35 137 21 141Q57 163 92 154L117 182Q163 169 188 144L164 132Z" fill="#e83949"/>
			<path d="M33 126L66 143 M101 156L122 170 160 154" stroke="#ff9272" stroke-width="5" fill="none"/>
			""")+_star(137,190,0.68,"#ffe957")
		Hero.ALCHEMIST:
			return _ink("""
			<path d="M70 138L128 128 186 138 184 206H72Z" fill="#fff3e0"/>
			<path d="M82 146H174V206H82Z" fill="#d9482b"/>
			<path d="M100 184Q128 158 156 184Q128 204 100 184Z" fill="#ffcf46" stroke-width="3"/>
			""")
		Hero.DJ:
			return _ink("""
			<path d="M64 140L128 128 192 140 188 206H68Z" fill="#2b1e48"/>
			<path d="M80 176L98 158 114 186 134 152 152 184 172 162" fill="none" stroke="#60f9f1" stroke-width="6"/>
			<path d="M84 196H172" stroke="#b565ff" stroke-width="5"/>
			""")
		Hero.MARSHAL:
			return _ink("""
			<path d="M66 138L128 128 190 138 186 206H70Z" fill="#1e3a5f"/>
			<path d="M110 142L128 164 146 142" fill="#4cc9f0" stroke-width="3"/>
			<path d="M84 192H172" stroke="#ffda49" stroke-width="6"/>
			""")
	return ""

static func badge(id: int, worn_chain: bool) -> String:
	match id:
		Hero.FIGHTER:
			return _ink("""<path d="M84 166L111 167 96 179 114 186 88 199 110 201" stroke="#fff3c8" fill="none" stroke-width="6"/>""")
		Hero.ROCKER: return _star(175,184,0.7,"#ff68b1")
		Hero.LEADER: return _star(104,183,0.6,"#fff28a")
		Hero.GRINDER: return phones(worn_chain)
		Hero.FAN: return _heart(110 if worn_chain else 145,183,0.75,"#f55182")
		Hero.PHOTOGRAPHER: return _ink('<circle cx="106" cy="182" r="14" fill="#11c9d3" stroke-width="3"/><circle cx="106" cy="182" r="7" fill="#143557" stroke-width="2"/>')
		Hero.STAGEHAND: return _ink('<path d="M81 175L103 184 118 174 M154 175L166 182 180 172" fill="none" stroke="#ffe455" stroke-width="8"/>')
		Hero.PILOT: return _ink('<path d="M97 154Q52 162 20 126L39 131 35 116 108 143Z" fill="#ef4348"/>')
		Hero.ALCHEMIST: return _ink('<circle cx="128" cy="182" r="10" fill="#ff5436" stroke-width="3"/>')
		Hero.DJ: return _star(128,180,0.65,"#60f9f1")
		Hero.MARSHAL: return _ink('<path d="M114 170L128 162 142 170 139 188Q128 195 117 188Z" fill="#ffda49" stroke-width="3"/>')
	return ""

static func phones(worn_chain: bool) -> String:
	var s := '<g transform="translate(129 %d)">'%(193 if worn_chain else 184)
	for i in 5:
		var shift := i-2
		s += '<g transform="translate(%d %d) rotate(%d)">'%[shift*23,-abs(shift)*4,shift*9]
		s += '<rect x="-12" y="-20" width="24" height="42" rx="5" fill="#141d38" stroke="#341b24" stroke-width="3"/>'
		s += '<rect x="-8" y="-14" width="16" height="26" rx="2" fill="%s"/>'%["#5bfdc7","#ff7499","#fff028","#8ceaff","#9aff55"][i]
		s += '<path d="M-5 4V-1H-1V-6H3V-10L8 -4V6Z" fill="#ffffff"/><circle cx="0" cy="17" r="2" fill="white"/></g>'
	return s+"</g>"

static func prop(id: int, phase: float) -> String:
	match id:
		Hero.PHOTOGRAPHER:
			return '<g transform="rotate(%.1f 58 168)">'%(sin(phase)*5)+_ink("""
			<rect x="26" y="132" width="25" height="17" rx="4" fill="#fff5a8" stroke-width="4"/>
			<path d="M20 150H43L51 139H73L80 150H94V193Q59 202 20 192Z" fill="#233e56"/>
			<path d="M24 156H92" stroke="#49e4d3" stroke-width="6"/>
			<circle cx="64" cy="173" r="25" fill="#8bf4ea"/>
			<circle cx="64" cy="173" r="16" fill="#30419a" stroke-width="4"/>
			<circle cx="59" cy="167" r="6" fill="#ffffff" stroke="none"/>
			<circle cx="71" cy="179" r="4" fill="#67edff" stroke="none"/>
			<circle cx="31" cy="166" r="5" fill="#ff766f" stroke="none"/>
			""")+"</g>"
		Hero.STAGEHAND:
			return '<g transform="rotate(%.1f 56 165)">'%(-6+sin(phase)*4)+_ink("""
			<path d="M23 138L54 126 92 138 88 178Q81 201 54 213Q23 196 22 172Z" fill="#708297"/>
			<path d="M31 144L55 136 83 144 79 176Q74 193 54 202Q32 186 31 172Z" fill="#323650" stroke-width="3"/>
			<path d="M36 155L55 145 77 155V165L55 155 36 165Z M36 172L55 162 76 172 72 182 55 172 40 182Z" fill="#ffc828" stroke="none"/>
			<path d="M28 144L53 134" stroke="#edfcff" stroke-width="4"/>
			""")+"</g>"
		Hero.PILOT:
			return '<g transform="rotate(%.1f 61 164)">'%(sin(phase)*10)+_ink("""
			<path d="M18 148L111 140 48 199 45 173Z" fill="#fffbee"/>
			<path d="M45 173L111 140 62 175 48 199Z" fill="#82c7f2" stroke-width="4"/>
			<path d="M62 175L111 140 80 191Z" fill="#fffbee" stroke-width="4"/>
			<path d="M37 153L48 152 56 160 48 164Z" fill="#ef4147" stroke="none"/>
			""")+"</g>"
		Hero.LEADER:
			return '<g transform="rotate(%.1f 58 164)">'%(sin(phase)*7)+_ink("""
			<path d="M47 164L61 191 73 184 65 161" fill="#f45f71"/>
			<path d="M28 128L70 156Q91 159 79 174L23 181Z" fill="#fffbd7"/>
			<path d="M54 147L67 152 64 176 51 177Z" fill="#1db59f" stroke-width="3"/>
			<ellipse cx="26" cy="154" rx="14" ry="28" fill="#ffb34c"/><ellipse cx="24" cy="154" rx="7" ry="16" fill="#82395b" stroke="none"/>
			""")+"</g>"
		Hero.GRINDER:
			return _ink("""
			<path d="M53 117Q22 148 41 175Q52 212 88 188" fill="none" stroke-width="5"/>
			<rect x="25" y="133" width="36" height="55" rx="8" fill="#173551"/>
			<path d="M46 138L30 164 42 162 40 181 56 154 45 156Z" fill="#d6ff42" stroke="none"/>
			""")
		Hero.FAN:
			return _heart(48,162+sin(phase)*5,1.53,"#ff557a")+_heart(48,162+sin(phase)*5,0.72,"#ffedd4")
		Hero.FIGHTER:
			return _ink("""<path d="M65 143L57 179M76 147L69 180" stroke="#fffae5" stroke-width="6" fill="none"/>""")
		Hero.ALCHEMIST:
			return '<g transform="rotate(%.1f 58 166)">'%(sin(phase)*5)+_ink("""
			<path d="M40 142L70 184" stroke="#b96d3c" stroke-width="8"/>
			<ellipse cx="44" cy="148" rx="16" ry="12" fill="#ff5436"/>
			""")+"</g>"
		Hero.DJ:
			return _ink("""
			<circle cx="56" cy="168" r="24" fill="#181228"/>
			<circle cx="56" cy="168" r="15" fill="none" stroke="#b565ff" stroke-width="3"/>
			<circle cx="56" cy="168" r="7" fill="#60f9f1" stroke="none"/>
			""")
		Hero.MARSHAL:
			return _ink("""
			<rect x="36" y="144" width="40" height="30" rx="6" fill="#4cc9f0"/>
			<path d="M44 159H68" stroke="#1e3a5f" stroke-width="5"/>
			<path d="M56 174V194" stroke="#ffda49" stroke-width="6"/>
			""")
	return ""

# Transparent, head-local accents. The clean silhouette underneath remains animated.
static func accent(id: int, state: int) -> String:
	if id==Hero.ROSE:
		match state:
			Look.RUFFLED: return _ink('<path d="M55 86Q28 58 42 48L57 64 53 43 79 58Z" fill="#6acbff"/><path d="M203 82Q221 105 206 106Q191 108 203 82Z" fill="#a9eeff"/>')
			Look.CRITICAL: return _ink('<path d="M52 72L32 42 57 50 58 23 82 55ZM191 64L203 35 214 50 234 42 215 78Z" fill="#ff4777"/><path d="M85 109Q69 135 87 134Q102 133 85 109Z" fill="#6acbff"/>')
			Look.POLISHED: return _star(51,37,0.78,"#ffdb61")+_star(211,51,0.92,"#fff3a6")
		return ""
	var tone: String = COLORS[id]
	if state==Look.RUFFLED:
		var loose := _ink("""
		<path d="M66 71Q38 60 28 30L65 45 54 23Q99 28 114 47L90 49 107 57Z" fill="%s"/>
		<path d="M44 45L70 55 63 38 89 47" stroke="#fff7dc" stroke-width="4" fill="none"/>
		<path d="M210 87Q238 113 218 117Q198 115 210 87Z" fill="#7ee7ff" stroke-width="4"/>
		"""%tone)
		if id==Hero.FIGHTER: loose += _ink('<path d="M61 83Q35 95 18 77L32 91 14 100Q38 120 61 83" fill="#fe3f39"/>')
		if id==Hero.LEADER: loose += _star(180,35,1.05,"#ffe351")
		if id==Hero.FAN: loose += _heart(48,48,0.9,"#ff7494")
		if id==Hero.GRINDER: loose += _ink('<path d="M50 85L24 93 40 99 23 107" stroke="#cfff70" fill="none"/>')
		return loose
	if state==Look.CRITICAL:
		var wild := _ink("""
		<path d="M57 107L9 83 40 74 16 33 67 49 60 12 102 38 132 7 148 42 202 13 191 49 243 35 219 72 243 92 207 87 183 61 164 70 139 52 118 76 99 63 62 94 71 75Z" fill="%s"/>
		<path d="M35 55L82 71 74 35 106 53 128 28 124 51 100 46 86 52 97 74 62 67Z M152 52L185 32 177 57 211 51 185 65Z" stroke="none" fill="#fff8bd"/>
		<path d="M27 102L11 121 25 118 19 135 42 110 28 112Z M217 106L240 121 228 123 241 139 212 122 223 120Z" fill="#ffe345" stroke-width="3"/>
		<path d="M82 105Q104 128 83 136Q65 132 82 105Z" fill="#59dbfe" stroke-width="3"/>
		"""%tone)
		# Keep the headband and the team sign legible through the spikes.
		if id==Hero.LEADER:
			wild += _ink("""<g transform="rotate(-7 132 43)">
			<rect x="84" y="24" width="95" height="39" rx="10" fill="#172b4b"/>
			<rect x="90" y="30" width="83" height="27" rx="5" stroke="#54efc5" stroke-width="3" fill="none"/>
			<path d="M103 37H119M111 37V50M103 50H119" stroke="#fff49d" fill="none"/></g>""")+_heart(147,41,0.57,"#ff7993")
		if id==Hero.FIGHTER:
			wild += _ink("""<path d="M69 67Q128 38 192 50L191 70Q124 58 71 86Z" fill="#ef332c"/>
			<circle cx="139" cy="60" r="15" fill="#ffdc54"/>
			<path d="M142 47L130 62H139L136 73 149 57H141Z" fill="#7c3240" stroke="none"/>""")
		if id==Hero.FAN: wild += _heart(86,51,0.94,"#fa4a77")
		wild += _crew_mark(id)
		return wild
	if state==Look.POLISHED:
		return _ink("""
		<path d="M37 75Q70 18 140 33 M158 32Q196 19 217 55" fill="none" stroke="#fffed6" stroke-width="7"/>
		<path d="M28 58Q58 18 88 16 M189 17L217 30" fill="none" stroke="#ffdb49" stroke-width="5"/>
		""")+_star(63,50,1.34,"#fff645")+_star(209,52,0.95,"#ffffed")+_star(170,23,0.64,"#ffeb59")
	return ""
