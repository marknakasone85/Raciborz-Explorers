// Things in the flat and food from very near. The colour is the vertex colour (ordinary sRGB); its alpha says what it's made of (kit.gd): 1 plaster and paint, 0.9 wood, 0.8 cloth, 0.7 metal,
// 0.6 glazed (plates, jars, enamel), 0.5 baked and rough (bread, cake), 0.4 soft and moist (cheese, meat, fruit), 0.3 shines by itself. UV in metres, the grain along UV.y.
shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float ghost = 0.0;
void fragment() {
	vec3 c = pow(COLOR.rgb, vec3(2.2));
	float k = COLOR.a;
	vec2 uv = UV;
	float px = max(fwidth(uv.x), fwidth(uv.y));
	float near = clamp(1.0 - px * 160.0, 0.0, 1.0);
	vec4 big = texture(noise_tex, uv * 0.9 + 0.13);
	float r = 0.8, metal = 0.0, spec = 0.5, bump = 0.0;
	if (k > 0.95) {
		vec4 f = texture(noise_tex, uv * 7.0);
		c *= 0.94 + 0.09 * big.g + 0.05 * (f.g - 0.5) * near;
		r = 0.90; bump = (f.g - 0.5) * 0.10 * near;
	} else if (k > 0.85) {
		float wave = texture(noise_tex, vec2(uv.x * 1.6, uv.y * 0.35)).r;
		float grain = texture(noise_tex, vec2(uv.x * 9.0 + wave * 1.6, uv.y * 0.55)).g;
		float pore = texture(noise_tex, vec2(uv.x * 46.0, uv.y * 2.2)).g;
		c *= mix(0.96, 0.58 + 0.76 * grain, 0.40 + 0.45 * near) * (0.90 + 0.20 * big.r);
		c *= 1.0 - 0.22 * near * smoothstep(0.62, 0.80, pore);
		r = 0.46 + 0.22 * grain; bump = (grain - 0.5) * 0.20 * near;
	} else if (k > 0.75) {
		float w = sin(uv.x * 1500.0) * sin(uv.y * 1500.0);
		c *= 0.93 + 0.14 * big.g + 0.10 * w * clamp(1.0 - px * 1100.0, 0.0, 1.0);
		r = 0.96; spec = 0.2; bump = (texture(noise_tex, uv * 5.0).g - 0.5) * 0.22 * near;
	} else if (k > 0.65) {
		float s = texture(noise_tex, vec2(uv.x * 30.0, uv.y * 1.4)).g;
		c *= 0.90 + 0.18 * s; r = 0.26 + 0.16 * s; metal = 0.85;
	} else if (k > 0.55) {
		c *= 0.97 + 0.05 * big.g; r = 0.16;
	} else if (k > 0.45) {
		vec4 f = texture(noise_tex, uv * 9.0), g = texture(noise_tex, uv * 24.0);
		c *= 0.74 + 0.34 * f.g + 0.24 * (g.g - 0.5) * near + 0.14 * big.r;
		r = 0.86; bump = (f.g - 0.5) * 0.55 * near + (g.g - 0.5) * 0.3 * near;
	} else if (k > 0.35) {
		vec4 f = texture(noise_tex, uv * 6.0);
		c *= 0.88 + 0.22 * f.g; r = 0.42; bump = (f.g - 0.5) * 0.18 * near;
		BACKLIGHT = c * 0.25;
	} else {
		EMISSION = c * 2.6;
	}
	if (abs(bump) > 0.0) {
		vec3 t = normalize(dFdx(VERTEX));
		NORMAL = normalize(NORMAL - (t - NORMAL * dot(t, NORMAL)) * bump);
	}
	ALBEDO = c; ROUGHNESS = r; METALLIC = metal; SPECULAR = spec;
}
