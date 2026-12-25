# Folds in cloth, from Blender's cloth simulation (Blender 5): a sleeve pushed up an arm, and a coat's body that sags a little. What comes out is how high the cloth stands off, round (u) and up (v), as slopes for the
# shader (folk.gdshader): art/folds_sleeve.png, art/folds_body.png: R slope round, G slope up, B height. They repeat in both directions.
#   /Applications/Blender.app/Contents/MacOS/Blender -b -P tools/folds.py
import bpy, bmesh, math, os, numpy as np
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

def clear():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def tube(name, r, length, nu, nv, wob=0.0, seed=1):
    rng = np.random.default_rng(seed)
    bm = bmesh.new()
    rows = []
    for j in range(nv + 1):
        row = []
        for i in range(nu):
            a = 2 * math.pi * i / nu
            rr = r * (1 + wob * (math.sin(3 * a + 5 * j / nv) * 0.5 + rng.normal() * 0.25))
            row.append(bm.verts.new((rr * math.cos(a), rr * math.sin(a), length * j / nv)))
        rows.append(row)
    for j in range(nv):
        for i in range(nu):
            bm.faces.new((rows[j][i], rows[j][(i + 1) % nu], rows[j + 1][(i + 1) % nu], rows[j + 1][i]))
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    return ob

def simulate(out, r, inner, length, squeeze, twist, nu, nv, stiff, frames, seed):
    clear()
    sc = bpy.context.scene
    sc.frame_start, sc.frame_end = 1, frames
    body = tube("inner", inner, length * 1.4, 48, 8)
    body.location.z = -length * 0.2
    body.modifiers.new("c", "COLLISION")
    body.collision.thickness_outer = 0.002
    ob = tube("cloth", r, length, nu, nv, 0.012, seed)
    pin = ob.vertex_groups.new(name="pin")
    top = [v.index for v in ob.data.vertices if v.index >= nu * nv]
    bot = list(range(nu))
    pin.add(top + bot, 1.0, "REPLACE")
    ob.shape_key_add(name="Basis")
    k = ob.shape_key_add(name="push")
    for i in bot:                                       # the lower edge goes up the arm, and round a little
        c = ob.data.vertices[i].co
        a = twist
        k.data[i].co = (c.x * math.cos(a) - c.y * math.sin(a), c.x * math.sin(a) + c.y * math.cos(a), c.z + length * squeeze)
    k.value = 0.0
    k.keyframe_insert("value", frame=1)
    k.value = 1.0
    k.keyframe_insert("value", frame=int(frames * 0.7))
    m = ob.modifiers.new("cloth", "CLOTH")
    s = m.settings
    s.vertex_group_mass = "pin"
    s.quality = 8
    s.mass = 0.3
    s.tension_stiffness = s.compression_stiffness = s.shear_stiffness = stiff
    s.bending_stiffness = 0.35 if r > 0.1 else 0.06
    s.air_damping = 3.0
    m.collision_settings.use_self_collision = False
    m.collision_settings.distance_min = 0.003
    m.point_cache.frame_end = frames
    for f in range(1, frames + 1):
        sc.frame_set(f)
    ev = ob.evaluated_get(bpy.context.evaluated_depsgraph_get())
    co = np.array([v.co[:] for v in ev.to_mesh().vertices]).reshape(nv + 1, nu, 3)
    h = np.hypot(co[:, :, 0], co[:, :, 1])
    print(out, "from", h.min(), "to", h.max())
    h = h[int(nv * 0.08):int(nv * 0.92)]                   # not the edges
    h = h - h.mean(axis=1, keepdims=True) * 0.6 - h.mean() * 0.4
    # bigger, and so that it repeats up and down: the last quarter melts into the first
    W, H = 512, 512
    yy = np.linspace(0, h.shape[0] - 1, H + H // 4)
    xx = np.linspace(0, nu, W, endpoint=False)
    h2 = np.concatenate([h, h[:, :2]], axis=1)
    y0 = np.floor(yy).astype(int).clip(0, h.shape[0] - 2); ty = (yy - y0)[:, None]
    x0 = np.floor(xx).astype(int); tx = (xx - x0)[None, :]
    ty = ty * ty * (3 - 2 * ty); tx = tx * tx * (3 - 2 * tx)
    g = (h2[y0][:, x0] * (1 - tx) + h2[y0][:, x0 + 1] * tx) * (1 - ty) + (h2[y0 + 1][:, x0] * (1 - tx) + h2[y0 + 1][:, x0 + 1] * tx) * ty
    q = H // 4
    t = np.linspace(0, 1, q)[:, None]
    t = t * t * (3 - 2 * t)
    g[:q] = g[H:H + q] * (1 - t) + g[:q] * t
    g = g[:H]
    for _ in range(34):                                   # the simulation's squares melted away
        g = (g + np.roll(g, 1, 0) + np.roll(g, -1, 0) + np.roll(g, 1, 1) + np.roll(g, -1, 1)) / 5
    real_u = 2 * math.pi * r / W
    real_v = length * (1 - squeeze) * 0.84 * 0.8 / H
    du = (np.roll(g, -1, 1) - np.roll(g, 1, 1)) / (2 * real_u)
    dv = (np.roll(g, -1, 0) - np.roll(g, 1, 0)) / (2 * real_v)
    print("slopes", np.abs(du).mean(), np.abs(dv).mean(), "tile up", real_v * H)
    n = (g - g.min()) / max(1e-9, g.max() - g.min())
    px = np.ones((H, W, 4), dtype=np.float32)
    px[:, :, 0] = np.clip(0.5 + du * 0.5, 0, 1)
    px[:, :, 1] = np.clip(0.5 + dv * 0.5, 0, 1)
    px[:, :, 2] = n
    im = bpy.data.images.new("f", W, H, alpha=False)
    im.colorspace_settings.name = "Non-Color"
    im.pixels.foreach_set(px.ravel())
    im.filepath_raw = os.path.join(HERE, "art", out)
    im.file_format = "PNG"
    im.save()

simulate("folds_sleeve.png", 0.066, 0.054, 0.70, 0.17, 0.5, 72, 150, 12.0, 60, 3)
simulate("folds_body.png", 0.175, 0.158, 0.95, 0.07, 0.22, 110, 110, 10.0, 60, 5)
