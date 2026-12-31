extends RefCounted

# The set is rasterized once. All furniture uses the same 900 × 720 floor
# coordinates as the actors, so shadows, mirror and seats stay registered.
const DEFS := """<svg xmlns="http://www.w3.org/2000/svg" width="900" height="720" viewBox="0 0 900 720">
<defs>
<linearGradient id="floor" x2="0" y2="1"><stop stop-color="#89505c"/><stop offset=".54" stop-color="#cb8067"/><stop offset="1" stop-color="#955769"/></linearGradient>
<linearGradient id="silk"><stop stop-color="#7b2448"/><stop offset=".43" stop-color="#e54660"/><stop offset=".7" stop-color="#b12c51"/><stop offset="1" stop-color="#721f43"/></linearGradient>
<linearGradient id="glass" x2=".45" y2="1"><stop stop-color="#5f67ac"/><stop offset="1" stop-color="#aceff3"/></linearGradient>
<radialGradient id="light"><stop stop-color="#fff6a5" stop-opacity=".76"/><stop offset="1" stop-color="#ffb663" stop-opacity="0"/></radialGradient>
<radialGradient id="shade"><stop offset=".58" stop-color="#211530" stop-opacity="0"/><stop offset="1" stop-color="#211530" stop-opacity=".46"/></radialGradient>
</defs><g stroke="#382038" stroke-width="4" stroke-linejoin="round" stroke-linecap="round">"""

static func _bulb(x: int, y: int) -> String:
	return '<g transform="translate(%d %d)"><circle r="20" fill="url(#light)" stroke="none"/><circle r="5" fill="#fffcd4" stroke="#ffbf67" stroke-width="1.6"/></g>'%[x,y]

static func _floor() -> String:
	var s := """<path fill="url(#floor)" d="M0 0H900V720H0Z"/>
	<path fill="#553452" d="M0 0H900V168H0Z"/>"""
	for x in range(0,900,44):
		s += '<path d="M%d 0v148" stroke="#694261" stroke-width="21"/>'%x
	s += '<path fill="#93475a" d="M0 138H900V166H0Z"/><path stroke="#ef986e" d="M0 142H900"/>'
	for row in 13:
		var y := 169+row*44
		s += '<g transform="translate(0 %d)" stroke-width="2"><path d="M0 0H900" stroke="#663345" opacity=".6"/><path d="M0 3H900" stroke="#ffa476" opacity=".45"/>'%y
		for j in 6:
			var x := j*187-((row*79)%187)
			s += '<g transform="translate(%d 0)"><path d="M0 0v44M6 7v1m0 28v1" stroke="#74374c" opacity=".6"/><path d="M18 12h39m5 0h7m31 16h59" stroke="#ffbd81" opacity=".22"/></g>'%x
		s += "</g>"
	# Tapered side walls and a dark baseboard frame the exposed floor.
	for side in [-1,1]:
		s += '<g transform="translate(450 0) scale(%d 1)">'%side
		s += """<path d="M-404 0L-493 720H-520V0Z" fill="#854159"/>
		<path d="M-404 0V163L-483 746" stroke="#3a223a" stroke-width="12" fill="none"/>
		<path d="M-413 0L-507 720" stroke="#f5896f" stroke-width="7"/>
		<path d="M-404 164H-311L-458 716H-480Z" stroke="none" fill="#43203e" opacity=".24"/></g>"""
	s += """<path fill="#902956" d="M344 139H552L601 390H285Z"/>
	<path stroke="#f6ad68" fill="#cf3e5c" d="M357 139H539L580 390H306Z"/>
	<ellipse cx="418" cy="411" rx="198" ry="128" fill="#522341" opacity=".5" stroke="none"/>
	<ellipse cx="418" cy="403" rx="195" ry="127" fill="#973154"/>
	<ellipse cx="418" cy="401" rx="185" ry="117" fill="#c64b5b" stroke="#ffc37b" stroke-width="6"/>
	<ellipse cx="418" cy="401" rx="173" ry="107" fill="#ad3656" stroke="#ed825e" stroke-width="2"/>
	<path fill="#e77a58" stroke="#ffba6e" d="M418 308L453 372 565 375 477 417 508 482 418 443 328 482 359 417 271 375 383 372Z"/>
	<ellipse cx="429" cy="331" rx="332" ry="314" fill="url(#light)" opacity=".54" stroke="none"/>"""
	return s

static func _stage() -> String:
	var s := """<path fill="#352044" d="M299 0H598V166H299Z"/>
	<path d="M311 0H586L516 168H390Z" fill="#ae74be" stroke="none"/>
	<path d="M410 0L544 168H368L481 0Z" fill="#fff0be" opacity=".55" stroke="none"/>
	<ellipse cx="447" cy="157" rx="125" ry="92" fill="url(#light)" stroke="none"/>"""
	for side in [1,-1]:
		s += '<g transform="translate(448 0) scale(%d 1)">'%side
		s += """<path fill="url(#silk)" d="M-148 -8H-29Q-37 53 -110 112L-76 185Q-105 174 -122 193L-157 186Z"/>
		<path stroke="#7f2047" fill="none" stroke-width="8" d="M-116 106Q-85 54 -81 16M-130 107Q-120 55 -123 17M-129 119L-138 180M-117 122L-106 171"/>
		<path fill="#ffbe59" d="M-151 104L-106 110 -108 123 -155 117Z"/>
		<path d="M-107 117Q-92 120 -91 139" stroke="#ffc366" fill="none"/>
		<path fill="#ffd573" d="M-91 129l-6 17 17 -3Z"/></g>"""
	s += """<rect x="315" y="9" width="266" height="66" rx="29" fill="#361e38" stroke="#feab50" stroke-width="5"/>
	<rect x="323" y="17" width="250" height="50" rx="22" fill="#662646" stroke="#a14a4b" stroke-width="2"/>"""
	for x in [337,559]:
		for y in [32,52]: s += _bulb(x,y)
	return s

static func _vanity() -> String:
	var s := """<ellipse cx="184" cy="203" rx="148" ry="37" fill="#382038" opacity=".38" stroke="none"/>
	<rect x="99" y="18" width="194" height="127" rx="32" fill="#9b4551"/>
	<rect x="117" y="34" width="158" height="101" rx="19" fill="url(#glass)"/>
	<path fill="#fff" opacity=".34" stroke="none" d="M128 84L176 36H195L121 110V94Z M217 131L273 73V90L232 131Z"/>
	<rect x="48" y="147" width="253" height="62" rx="9" fill="#9d4755"/>
	<rect x="55" y="163" width="238" height="34" rx="6" fill="#ef8c69"/>
	<path d="M77 178h16M258 178h16" stroke="#ffdb8d" stroke-width="7"/>
	<path d="M63 128H288L310 151V161H39V151Z" fill="#e07a61"/>
	<path d="M63 123H288L310 150H39Z" fill="#ffd3a3"/>
	<g stroke-width="3"><path d="M76 133L66 97M83 133L89 102M79 133L78 95"/>
	<ellipse cx="65" cy="95" rx="6" ry="10" fill="#ec7798"/><ellipse cx="88" cy="98" rx="5" ry="8" fill="#d5748b"/>
	<path d="M64 115H94L90 140H68Z" fill="#a35c84"/>
	<rect x="108" y="116" width="13" height="24" rx="2" fill="#ee596f"/>
	<path d="M112 115v-10l6 -3v13" fill="#ff3963"/>
	<rect x="246" y="114" width="23" height="24" rx="6" fill="#f27a9c"/>
	<path d="M252 115v-9h12v9Z" fill="#ffcd65"/>
	<ellipse fill="#ae5471" cx="223" cy="136" rx="14" ry="7"/>
	<ellipse fill="#ffbbb9" cx="223" cy="133" rx="13" ry="6"/></g>
	<ellipse cx="173" cy="111" rx="208" ry="167" fill="url(#light)" stroke="none" opacity=".52"/>
	<g transform="translate(34 0)"><path d="M151 208V245" stroke-width="18"/><ellipse cx="151" cy="246" rx="34" ry="10" fill="#654865"/>
	<ellipse cx="151" cy="223" rx="55" ry="17" fill="#9b395a"/><ellipse cx="151" cy="216" rx="55" ry="17" fill="#ef7c82"/></g>"""
	for x in range(136,270,24): s += _bulb(x,26)
	for x in [108,284]:
		for y in range(49,120,23): s += _bulb(x,y)
	return s

static func _wardrobe() -> String:
	var s := """<ellipse cx="117" cy="433" rx="137" ry="28" fill="#4b2339" opacity=".46" stroke="none"/>
	<path stroke-width="10" d="M19 428V268H221V425" fill="none"/>
	<path stroke="#d19886" stroke-width="4" d="M19 425V268H221V425" fill="none"/>"""
	for i in 5:
		s += '<g transform="translate(%d %d)">'%[49+i*34,268+3*(i%2)]
		s += """<path d="M-6 4a7 7 0 1 1 8 6L0 17 -32 33H32L0 17" fill="none" stroke="#fdd695" stroke-width="3"/>
		<path d="M-13 23L-35 32 -43 65 -25 71 -21 60 -22 124Q-5 130 23 124L20 54 27 72 42 65 33 33 12 22Q-1 43 -13 23Z" fill="#%s"/>
		<path d="M-11 27L-5 51 -18 41M-22 109H21" fill="none" stroke="#ffe4ae" opacity=".7"/></g>"""%["6b6ab3","c94460","f89e3c","438fad","d05794"][i]
	return s

static func _case_at(x: int, y: int) -> String:
	return '<g transform="translate(%d %d)">'%[x,y]+"""
	<ellipse cy="61" rx="107" ry="16" fill="#47253e" stroke="none" opacity=".5"/>
	<rect x="-87" y="-4" width="174" height="64" rx="6" fill="#443951"/>
	<path d="M-87 0L-73 -33H72L87 0Z" fill="#726183"/>
	<path d="M-83 15H83M-66 2V56M65 2V56" stroke="#bca6ad" stroke-width="6"/>
	<path d="M-76 -29H74M-84 0H85M-83 55H82" stroke="#e2c1ae"/>
	<rect x="-18" y="24" width="36" height="13" rx="4" fill="#21193b"/>
	<path d="M-81 9H-69V22H-81ZM69 9H81V22H69Z" fill="#ffc568" stroke-width="2"/></g>"""

static func _equipment() -> String:
	var s := """<path d="M602 0H900V171H602Z" fill="#4e3459"/>
	<path d="M609 6H900M609 145H900" stroke="#9b5971" stroke-width="7"/>
	<g transform="translate(653 69) rotate(-9)">
	<rect x="-40" y="-50" width="81" height="99" rx="4" fill="#faba76"/>
	<rect x="-33" y="-43" width="67" height="73" fill="#722d66" stroke="none"/>
	<path d="M7 -36L-22 -3H-5L-13 23 24 -13H6Z" fill="#ffce47" stroke="#ed5470"/>
	<path d="M-23 39h29m8 0h7M-11 -48H10" stroke="#c05865" stroke-width="6"/></g>
	<path d="M741 114V29L860 15V87" fill="none" stroke="#ff986e" stroke-width="6"/>
	<path d="M741 46L860 32" stroke="#ff986e" stroke-width="6"/>
	<g fill="#fa8c72" stroke="none"><ellipse cx="731" cy="117" rx="13" ry="10"/><ellipse cx="850" cy="90" rx="13" ry="10"/></g>
	<path d="M846 200C968 298 596 231 648 347S861 410 855 495 590 540 621 621 675 714 565 732" fill="none" stroke-width="6"/>
	<path fill="#62506e" d="M760 80L781 57H876L890 80V228H760Z"/>
	<rect x="760" y="80" width="130" height="153" rx="7" fill="#332843"/>
	<circle cx="825" cy="166" r="50" fill="#615072" stroke="#201832" stroke-width="9"/>
	<circle cx="825" cy="166" r="35" fill="#443855" stroke="#86738f"/>
	<circle cx="825" cy="166" r="18" fill="#2e2243"/>
	<path d="M775 94H822" stroke="#ffad45" stroke-width="7"/>
	<circle cx="871" cy="94" r="5" fill="#8cfac1"/>
	<g transform="translate(-19 20) rotate(-9 176 555)">
	<path fill="#492640" opacity=".5" stroke="none" d="M0 576Q174 509 352 581L373 665Q213 716 0 679Z"/>
	<rect x="4" y="490" width="344" height="159" rx="52" fill="#872950"/>
	<rect x="15" y="481" width="322" height="117" rx="39" fill="#c44161"/>
	<path d="M36 537H314M106 490V564M210 487V568" stroke="#922b56" fill="none"/>
	<rect x="26" y="553" width="302" height="66" rx="23" fill="#f17c77"/>
	<path d="M122 560V611M217 560V611" stroke="#aa365e"/>
	<rect x="1" y="541" width="52" height="100" rx="21" fill="#d24b68"/>
	<rect x="300" y="541" width="52" height="100" rx="21" fill="#d24b68"/>
	<path d="M53 511Q90 523 122 501L138 567Q96 566 66 582Z" fill="#ffbc59"/>
	<path d="M71 535L97 553 114 524" stroke="#fff3b2" fill="none" stroke-width="7"/></g>"""
	s += '<g transform="rotate(9 805 355)">'+_case_at(800,370)+_case_at(812,303)+'</g>'
	s += '<g transform="rotate(-11 772 613)">'+_case_at(773,619)+'</g>'
	# Floor marks and tape around the camera station.
	s += """<path d="M407 621V649H438M554 649H583V621M407 560V532H438M554 532H583V560" stroke="#ffc986" fill="none" stroke-width="7"/>
	<path d="M319 235l-21 16m1 -19 18 22M599 468l21 13m-4 -16 -14 20" stroke="#ffe2a1" stroke-width="5"/>
	<path d="M595 570L571 631M595 570L620 631M595 570V609" stroke-width="7"/>
	<rect x="570" y="545" width="49" height="35" rx="7" fill="#5e5475"/>
	<circle cx="590" cy="563" r="14" fill="#313253"/><circle cx="586" cy="559" r="5" fill="#75e9fd" stroke="none"/>
	<rect x="598" y="538" width="19" height="11" rx="2" fill="#ffe7a8"/>"""
	return s

static func texture() -> Texture2D:
	var svg := DEFS+_floor()+_stage()+_vanity()
	svg += '<g transform="translate(9 11) rotate(11 108 357)">'+_wardrobe()+'</g>'+_equipment()
	svg += """<g stroke="none"><ellipse fill="url(#light)" cx="447" cy="170" rx="152" ry="225" opacity=".35"/>
	<ellipse fill="url(#light)" cx="207" cy="143" rx="203" ry="212" opacity=".32"/>
	<path d="M400 76L193 588H625L482 76Z" fill="#ffe2a4" opacity=".085"/>
	<path d="M492 76L554 466 678 487Z" fill="#ffe2a4" opacity=".09"/></g>"""
	svg += '<ellipse cx="450" cy="360" rx="620" ry="499" stroke="none" fill="url(#shade)"/></g></svg>'
	var image := Image.new()
	if image.load_svg_from_string(svg,1.5)!=OK:
		push_error("Backstage SVG rasterization failed")
		return null
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)
