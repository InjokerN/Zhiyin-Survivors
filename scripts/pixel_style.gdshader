shader_type canvas_item;
render_mode unshaded;

uniform float block = 3.0;
uniform bool retro = true;
uniform vec2 origin = vec2(0.0);

float luminance(vec3 rgb) {
	return dot(rgb, vec3(0.299, 0.587, 0.114));
}

void fragment() {
	// Snap to world coordinates, so the floor doesn't shimmer when the camera moves.
	vec2 cell = floor((UV / TEXTURE_PIXEL_SIZE + origin) / block);
	vec2 uv = ((cell + 0.5) * block - origin) * TEXTURE_PIXEL_SIZE;
	vec2 r = TEXTURE_PIXEL_SIZE * (block * 0.20);
	vec3 a = texture(TEXTURE, uv - r).rgb;
	vec3 b = texture(TEXTURE, uv + r).rgb;
	vec3 c = texture(TEXTURE, uv + vec2(r.x,-r.y)).rgb;
	vec3 d = texture(TEXTURE, uv + vec2(-r.x,r.y)).rgb;
	vec3 core = texture(TEXTURE, uv).rgb;
	vec3 rgb = mix((a+b+c+d)*0.25,core,0.72);
	// Keep thin dark linework on bright floors without outlining the whole grid.
	float dark = min(min(luminance(a),luminance(b)),min(luminance(c),luminance(d)));
	float edge = smoothstep(0.14,0.48,luminance(rgb)-dark);
	rgb *= 1.0 - 0.36*edge;
	// Preserve crisp highlights on eyes, crowns, and weapons after pixelization.
	float core_y = luminance(core);
	if (core_y > 0.82) {
		rgb = mix(rgb, core, smoothstep(0.82, 0.96, core_y) * 0.45);
	}
	if (retro) {
		float y = luminance(rgb);
		rgb = mix(vec3(y),rgb,1.16);
		rgb = (rgb - 0.5) * 1.10 + 0.5;
		rgb += mix(vec3(0.050,0.028,0.095),vec3(0.018,0.008,-0.034),y);
		// A restrained ordered dither keeps the stage lighting from banding.
		vec2 tile = mod(cell,2.0);
		float noise = mix(mix(-0.375,0.125,tile.x),mix(0.375,-0.125,tile.x),tile.y);
		rgb = floor(rgb*17.0+0.5+0.21*noise)/17.0;
	}
	COLOR = vec4(clamp(rgb,0.0,1.0),1.0);
}

