// The sky: a blue gradient with horizon haze, a glow around the sun, the sun's disk and a layer of
// clouds lit from the sun's side (with silver linings). Cheap enough for the radiance map.
// The sun comes from the scene's DirectionalLight3D (LIGHT0).
shader_type sky;
render_mode use_half_res_pass;          // (the clouds with a body, puffs: drawn at half the size, nobody sees it in a cloud)

uniform vec3 zenith_color : source_color = vec3(0.24, 0.43, 0.78);
uniform vec3 horizon_color : source_color = vec3(0.70, 0.80, 0.90);
uniform vec3 haze_color : source_color = vec3(0.78, 0.82, 0.86);
uniform vec3 ground_color : source_color = vec3(0.32, 0.33, 0.30);
uniform float sky_energy = 1.0;
uniform float horizon_falloff = 4.0;
uniform float haze = 0.4;
uniform float mie = 0.5;
uniform float mie_g = 0.8;
uniform float sun_disk_scale = 1.0;
uniform float sun_disk_energy = 40.0;

uniform sampler2D cloud_tex : filter_linear_mipmap, repeat_enable;
uniform float cloud_coverage = 0.4;
uniform float cloud_softness = 0.22;
uniform float cloud_opacity = 0.95;
uniform float cloud_scale = 1.0;
uniform float cloud_height = 1600.0;
uniform vec3 cloud_lit : source_color = vec3(1.0, 0.98, 0.95);
uniform vec3 cloud_dark : source_color = vec3(0.52, 0.57, 0.66);
uniform float cloud_brightness = 1.6;
uniform vec2 cloud_offset = vec2(0.0);
uniform int puffs = 9;                    // so many steps through a cloud; 0: flat ones (town.gd _tune)
uniform float overcast = 0.0;
uniform vec3 overcast_color : source_color = vec3(0.78, 0.80, 0.83);

float hg(float c, float g) {
	float g2 = g * g;
	return (1.0 - g2) / (12.566 * pow(max(1.0 + g2 - 2.0 * g * c, 1e-4), 1.5));
}

float cloud_field(vec2 p) {
	vec4 a = texture(cloud_tex, p);
	vec4 b = texture(cloud_tex, p * 3.3 + vec2(0.37, 0.11));
	vec4 c = texture(cloud_tex, p * 9.1 + vec2(0.71, 0.53));
	return (a.r * 0.5 + a.b * 0.5) * 0.8 + b.g * 0.14 + c.g * 0.06;
}

// Clouds with a body (28 December 2026): flat underneath, heaped up on top, lit from the sun's side; a walk through a layer 1300 to 2300 m up
const float LOW = 1300.0;
const float TALL = 1000.0;
float heap(vec3 q, float thr, bool fine, float blur) {          // blur: how far apart the steps are (m): what's smaller than that is left out
	float h = clamp((q.y - LOW) / TALL, 0.0, 1.0);
	vec2 p = (q.xz + vec2(420.0, 260.0) * h) / 15000.0 / cloud_scale + cloud_offset;
	float px = blur / 15000.0 / cloud_scale * float(textureSize(cloud_tex, 0).x);
	vec4 a = textureLod(cloud_tex, p, max(0.0, log2(px)));
	vec4 b = textureLod(cloud_tex, p * 3.3 + vec2(0.37, 0.11) + h * vec2(0.05, -0.03), max(0.0, log2(px * 3.3)));
	float n = a.r * 0.50 + a.b * 0.30 + b.b * 0.20;
	if (fine) {
		vec4 c = textureLod(cloud_tex, p * 11.0 + vec2(0.71, 0.53) + h * vec2(0.24, 0.17), max(0.0, log2(px * 11.0)));
		n += (c.b - 0.62) * 0.13 * (0.4 + h) + (c.g - 0.5) * 0.05;
	}
	return smoothstep(0.0, 0.11, n - thr + 0.015 - h * (0.16 + 0.20 * h)) * smoothstep(0.0, 0.06, h);          // (rounder the higher it gets: no walls)
}

vec4 heaps(vec3 d, vec3 sun, vec3 sun_col, vec3 behind, vec2 at) {
	float cs = dot(d, sun);
	float t0 = LOW / d.y;
	float len = min(TALL / d.y, 5200.0);
	float st = len / float(puffs);
	float thr = 0.755 - cloud_coverage * 0.42;
	vec3 lit = cloud_lit * sun_col * cloud_brightness * (0.52 + 0.9 * hg(cs, 0.55));
	vec3 low_c = cloud_dark * (zenith_color * 0.55 + horizon_color * 0.65) * 0.95;
	vec3 high_c = mix(horizon_color, vec3(1.0), 0.35) * 0.80;
	vec3 sum = vec3(0.0);
	float through = 1.0;
	float was = 0.0;                                        // (each step is as thick as the mean of its two ends, and begins a little earlier or later from one point to the next: else a cloud looks combed)
	vec3 was_c = vec3(0.0);
	float blur = max(st * length(d.xz) * 0.42, 190.0);
	float early = (fract(52.9829189 * fract(dot(at.xy, vec2(0.06711056, 0.00583715)))) - 0.5) * 0.22;
	for (int i = 0; i <= puffs; i++) {
		vec3 q = d * (t0 + st * clamp(float(i) + early, 0.0, float(puffs)));
		float de = heap(q, thr, true, blur);
		vec3 c = was_c;
		if (de > 0.004) {
			float h = clamp((q.y - LOW) / TALL, 0.0, 1.0);
			float s1 = heap(q + sun * 170.0, thr, false, blur), s2 = heap(q + sun * 430.0, thr, false, blur);
			float shine = exp(-(s1 * 1.1 + s2 * 1.3)) * (1.0 - 0.45 * exp(-de * 3.0));
			c = mix(low_c, high_c, h * 0.8 + 0.1) * 0.75 + lit * shine;
		}
		float both = was + de;
		if (both > 0.008) {
			float a = 1.0 - exp(-both * 0.5 * st * 0.0052);
			sum += through * a * (was_c * was + c * de) / both;
			through *= 1.0 - a;
			if (through < 0.03) { break; }
		}
		was = de;
		was_c = c;
	}
	float cover = 1.0 - through;
	vec3 c = cover > 0.001 ? sum / cover : vec3(0.0);
	float far = smoothstep(0.03, 0.22, d.y);
	return vec4(mix(behind, c, 0.25 + 0.75 * far), cover * cloud_opacity * smoothstep(0.02, 0.10, d.y));
}

void sky() {
	vec3 d = normalize(EYEDIR);
	vec3 sun = LIGHT0_ENABLED ? normalize(LIGHT0_DIRECTION) : normalize(vec3(0.4, 0.6, 0.3));
	vec3 sun_col = LIGHT0_ENABLED ? LIGHT0_COLOR * LIGHT0_ENERGY : vec3(1.0);
	float cs = dot(d, sun);
	float up = max(d.y, 0.0);

	// ------------------------------------------------ clear sky: gradient, sun-side glow, haze
	float hor = pow(1.0 - up, horizon_falloff);
	vec3 col = mix(zenith_color, horizon_color, hor);
	col *= 0.86 + 0.28 * (cs * 0.5 + 0.5);
	col *= 0.92 + 0.08 * (1.0 + cs * cs);
	col += sun_col * (hg(cs, mie_g) * 0.18 + hg(cs, 0.35) * 0.35) * mie * (0.35 + 0.65 * hor);
	col = mix(col, haze_color * (0.92 + 0.2 * max(cs, 0.0)), clamp(haze * exp(-up * 10.0), 0.0, 1.0));

	if (AT_HALF_RES_PASS) {
		vec4 c = puffs > 0 && cloud_coverage > 0.001 && d.y > 0.02 ? heaps(d, sun, sun_col, col, FRAGCOORD.xy) : vec4(0.0);
		COLOR = c.rgb * c.a;
		ALPHA = c.a;
	} else {
	// ------------------------------------------------ below the horizon (only seen past the map's edge)
	if (d.y < 0.0) {
		float below = smoothstep(0.0, -0.15, d.y);
		// past the map's edge: distant hazy land, close to the horizon's colour
		vec3 hz = mix(horizon_color, haze_color, clamp(haze, 0.0, 1.0));
		col = mix(hz, mix(hz * 0.8, ground_color, 0.5), below);
	}

	// ------------------------------------------------ clouds
	float cover = 0.0;
	if (puffs > 0 && !AT_CUBEMAP_PASS) {
		vec4 c = HALF_RES_COLOR;
		cover = c.a;
		col = col * (1.0 - c.a) + c.rgb;
	} else if (cloud_coverage > 0.001 && d.y > 0.0) {
		float tt = cloud_height / max(d.y, 0.05);
		vec2 p = d.xz * tt / 16000.0 / cloud_scale + cloud_offset;
		float n = cloud_field(p);
		float thr = 1.0 - cloud_coverage;
		float dens = smoothstep(thr - cloud_softness * 0.35, thr + cloud_softness, n);
		// how much cloud lies toward the sun: thinner that way = lit
		vec2 sdir = normalize(sun.xz + vec2(1e-4));
		float n2 = cloud_field(p + sdir * 0.006);
		float n3 = cloud_field(p + sdir * 0.016);
		float shade = clamp(0.62 + (n - n2) * 5.0 + (n - n3) * 2.0 - dens * 0.25, 0.0, 1.0);
		vec3 lit = cloud_lit * sun_col * cloud_brightness;
		vec3 amb = cloud_dark * (zenith_color * 0.6 + horizon_color * 0.6) * 1.2;
		vec3 ccol = mix(amb, lit * 0.85 + amb * 0.3, shade);
		// silver lining: thin edges glow near the sun
		ccol += sun_col * hg(cs, 0.72) * (1.0 - dens) * 1.2;
		// far clouds fade into the haze
		float fade = smoothstep(0.0, 0.16, d.y);
		ccol = mix(col, ccol, 0.35 + 0.65 * fade);
		cover = dens * cloud_opacity * smoothstep(0.03, 0.14, d.y);
		col = mix(col, ccol, cover);
	}
	if (overcast > 0.0) {
		vec2 p = d.xz * (900.0 / max(d.y, 0.05)) / 9000.0 + cloud_offset * 0.5;
		float o = texture(cloud_tex, p).r * 0.6 + texture(cloud_tex, p * 2.7).g * 0.4;
		vec3 oc = overcast_color * (0.82 + 0.3 * o) * (0.85 + 0.25 * up);
		oc += sun_col * hg(cs, 0.6) * 0.12;
		float ow = overcast * smoothstep(-0.02, 0.12, d.y);
		col = mix(col, oc, ow);
		cover = max(cover, ow * 0.9);
	}

	// ------------------------------------------------ the sun's disk (not in reflections: the light does that)
	if (!AT_CUBEMAP_PASS) {
		float r = 0.0085 * sun_disk_scale;
		float ang = acos(clamp(cs, -1.0, 1.0));
		float disk = 1.0 - smoothstep(r * 0.85, r, ang);
		float limb = 0.75 + 0.25 * sqrt(max(1.0 - (ang / r) * (ang / r), 0.0));
		col += sun_col * sun_disk_energy * disk * limb * (1.0 - cover);
	}

	COLOR = col * sky_energy;
	}
}
