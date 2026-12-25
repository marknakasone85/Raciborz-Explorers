// A food that isn't on your shelf yet: its shape in pale light, so you know what to look for.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_always, shadows_disabled;
void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6);
	ALBEDO = vec3(0.62, 0.74, 0.86);
	ALPHA = 0.10 + 0.42 * rim;
}
