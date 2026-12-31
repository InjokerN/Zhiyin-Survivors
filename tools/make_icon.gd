extends SceneTree

const Art = preload("res://scripts/chick_art.gd")

func _star(cx: float, cy: float, r: float, fill: String) -> String:
	var ri := r * 0.34
	return '<path d="M%.1f %.1f L%.1f %.1f L%.1f %.1f L%.1f %.1f L%.1f %.1f L%.1f %.1f L%.1f %.1f L%.1f %.1f Z" fill="%s" stroke="#341b24" stroke-width="4" stroke-linejoin="round"/>' % [
		cx, cy - r, cx + ri, cy - ri, cx + r, cy, cx + ri, cy + ri,
		cx, cy + r, cx - ri, cy + ri, cx - r, cy, cx - ri, cy - ri, fill
	]

func _init() -> void:
	var art := Art.new()
	art.hero_id = 0
	art.necklace = true

	var hero_body := art.hero("menu", 0.04)
	var bball := art.ball()

	var svg := """<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512" stroke-linejoin="round" stroke-linecap="round">
<defs>
<radialGradient id="stageBg" cx="50%" cy="38%" r="66%">
  <stop offset="0%" stop-color="#5a2346"/>
  <stop offset="56%" stop-color="#2b1224"/>
  <stop offset="100%" stop-color="#140811"/>
</radialGradient>
<linearGradient id="rimGold" x1="0%" y1="0%" x2="100%" y2="100%">
  <stop offset="0%" stop-color="#fff6a8"/>
  <stop offset="45%" stop-color="#ffd84d"/>
  <stop offset="100%" stop-color="#e88a14"/>
</linearGradient>
<linearGradient id="beamL" x1="0%" y1="0%" x2="100%" y2="100%">
  <stop offset="0%" stop-color="#ffd84d" stop-opacity="0.46"/>
  <stop offset="100%" stop-color="#ffd84d" stop-opacity="0.0"/>
</linearGradient>
<linearGradient id="beamR" x1="100%" y1="0%" x2="0%" y2="100%">
  <stop offset="0%" stop-color="#60faff" stop-opacity="0.34"/>
  <stop offset="100%" stop-color="#ff5ca8" stop-opacity="0.0"/>
</linearGradient>
<radialGradient id="spotFloor" cx="50%" cy="50%" r="50%">
  <stop offset="0%" stop-color="#ffe878" stop-opacity="0.58"/>
  <stop offset="70%" stop-color="#ffd84d" stop-opacity="0.16"/>
  <stop offset="100%" stop-color="#ffd84d" stop-opacity="0"/>
</radialGradient>
<clipPath id="badgeClip">
  <rect x="24" y="24" width="464" height="464" rx="108" ry="108"/>
</clipPath>
</defs>
""" + Art.DEFS + """
<!-- Outer ink silhouette -->
<rect x="14" y="14" width="484" height="484" rx="116" ry="116" fill="#341b24"/>
<!-- Golden badge frame -->
<rect x="22" y="22" width="468" height="468" rx="108" ry="108" fill="url(#rimGold)"/>

<!-- Clipped stage interior -->
<g clip-path="url(#badgeClip)">
  <rect x="34" y="34" width="444" height="444" rx="98" ry="98" fill="url(#stageBg)"/>
  <!-- Stage spotlight cones -->
  <polygon points="88,18 228,18 424,492 226,492" fill="url(#beamL)"/>
  <polygon points="424,18 286,18 110,492 290,492" fill="url(#beamR)"/>
  <!-- Subtle halftone stage rings -->
  <circle cx="256" cy="240" r="176" fill="none" stroke="#ffd84d" stroke-opacity="0.14" stroke-width="6" stroke-dasharray="18 14"/>
  <circle cx="256" cy="240" r="138" fill="none" stroke="#60faff" stroke-opacity="0.12" stroke-width="4"/>
  <!-- Spotlight floor glow -->
  <ellipse cx="242" cy="422" rx="196" ry="52" fill="url(#spotFloor)"/>
  <ellipse cx="212" cy="426" rx="112" ry="22" fill="#12060f" fill-opacity="0.52"/>
  <ellipse cx="372" cy="412" rx="64" ry="16" fill="#12060f" fill-opacity="0.52"/>

  <!-- Speed streaks behind hero -->
  <path d="M52 214 L126 196 M42 262 L112 246 M58 310 L122 296" stroke="#fff7d2" stroke-opacity="0.55" stroke-width="10"/>

  <!-- Protagonist chick (scaled large for iconic silhouette) -->
  <g transform="translate(8, 36) scale(1.76)">
    """ + hero_body + """
  </g>

  <!-- Dynamic spin arcs around basketball -->
  <path d="M296 294 A96 96 0 0 1 446 298" fill="none" stroke="#ffd84d" stroke-width="9" stroke-opacity="0.88"/>
  <path d="M448 418 A96 96 0 0 1 304 434" fill="none" stroke="#60faff" stroke-width="7" stroke-opacity="0.78"/>

  <!-- Foreground iconic basketball -->
  <g transform="translate(278, 268) rotate(-14 96 96) scale(0.75)">
    """ + bball + """
  </g>

  <!-- Sparkle stars -->
  """ + _star(94, 108, 22, "#fff871") + _star(414, 106, 26, "#ffd84d") + _star(428, 166, 14, "#60faff") + _star(86, 376, 15, "#ff78b8") + """
</g>

<!-- Crisp inner ink & highlight rim -->
<rect x="34" y="34" width="444" height="444" rx="98" ry="98" fill="none" stroke="#341b24" stroke-width="10"/>
<path d="M126 30 H386" stroke="#fffbe0" stroke-width="5" stroke-opacity="0.8"/>
</svg>
"""

	var sf := FileAccess.open("res://assets/icon.svg", FileAccess.WRITE)
	if sf == null:
		push_error("Cannot write assets/icon.svg")
		quit(1)
		return
	sf.store_string(svg)
	sf.close()

	var img := Image.new()
	var err := img.load_svg_from_string(svg, 1.0)
	if err != OK:
		push_error("SVG rasterization failed: %d" % err)
		quit(1)
		return
	err = img.save_png("res://assets/icon.png")
	if err != OK:
		push_error("PNG save failed: %d" % err)
		quit(1)
		return

	# Pack 6 crisp vector-rendered sizes (256, 128, 64, 48, 32, 16) into assets/icon.ico
	var sizes := [256, 128, 64, 48, 32, 16]
	var frames: Array[PackedByteArray] = []
	for sz in sizes:
		var im := Image.new()
		var scale := float(sz) / 512.0
		if im.load_svg_from_string(svg, scale) != OK:
			push_error("SVG rasterization failed for %d" % sz)
			quit(1)
			return
		frames.append(im.save_png_to_buffer())
	var ico := PackedByteArray()
	ico.resize(6 + 16 * sizes.size())
	ico.encode_u16(0, 0)
	ico.encode_u16(2, 1)
	ico.encode_u16(4, sizes.size())
	var offset := 6 + 16 * sizes.size()
	for i in sizes.size():
		var sz: int = sizes[i]
		var buf: PackedByteArray = frames[i]
		var base := 6 + i * 16
		ico[base + 0] = 0 if sz >= 256 else sz
		ico[base + 1] = 0 if sz >= 256 else sz
		ico[base + 2] = 0
		ico[base + 3] = 0
		ico.encode_u16(base + 4, 1)
		ico.encode_u16(base + 6, 32)
		ico.encode_u32(base + 8, buf.size())
		ico.encode_u32(base + 12, offset)
		offset += buf.size()
	for buf in frames:
		ico.append_array(buf)
	var icof := FileAccess.open("res://assets/icon.ico", FileAccess.WRITE)
	if icof == null:
		push_error("Cannot write assets/icon.ico")
		quit(1)
		return
	icof.store_buffer(ico)
	icof.close()
	print("Generated assets/icon.svg, assets/icon.png (%dx%d), and 6-size assets/icon.ico (%d bytes)" % [img.get_width(), img.get_height(), ico.size()])
	quit(0)
