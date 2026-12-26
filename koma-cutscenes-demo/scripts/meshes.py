#!/usr/bin/env python3
"""Puts the finished explosion meshes into a project, in your colours.

  python3 meshes.py --to PROJECT --main 5ac8ff --second ff7828     colours them, writes Cutscene/Meshes.rbxmx and the mesh files into Studio's content folder
  python3 meshes.py --glb OUT.glb --main 5ac8ff --second ff7828    one file for Studio's 3D importer, to upload them for a published game

main = blades, core, splinters and rings. second = the glowing cracks in the debris. Needs numpy."""
import argparse, colorsys, glob, json, os, re, shutil, struct, sys
from pathlib import Path
from xml.sax.saxutils import escape
import numpy as np
from check import content_folder

SET = Path(__file__).resolve().parent.parent / "assets/meshes"
# glowing meshes in Roblox do not show the colour they are given: 31 looks black, 128 nearly white. SEE = what you want to see, GIVE = what to write
SEE = [0, 3, 7, 14, 24, 40, 59, 82, 108, 134, 159, 181, 200, 215, 226, 235, 241, 247, 253, 255]
GIVE = [0, 32, 40, 48, 56, 64, 72, 80, 88, 96, 104, 112, 120, 128, 136, 144, 152, 160, 168, 255]


def to_hue(C, color):
    """turns every colour to the hue of "color". Black, white and brightness stay"""
    r, g, b = (int(color[i:i + 2], 16) / 255 for i in (0, 2, 4))
    hue, strong, _ = colorsys.rgb_to_hsv(r, g, b)
    pure = np.array(colorsys.hsv_to_rgb(hue, 1, 1))
    top, low = C.max(1), C.min(1)
    sat = np.where(top > 1e-6, 1 - low / np.maximum(top, 1e-6), 0) * min(1, strong * 1.25)
    return top[:, None] * (1 - sat[:, None] * (1 - pure))


def neon(C):
    return np.interp(np.clip(C, 0, 1) * 255, SEE, GIVE) / 255


def read(main, second):
    for name, m in json.loads((SET / "meta.json").read_text()).items():
        z = np.load(SET / f"{name}.npz")
        yield name, z["V"].astype(float), z["F"], to_hue(z["C"].astype(float), second if m["g"] == "debris" else main), m


def corners(V, F, C):
    """corners, normals, colours and triangles as Roblox gets them. Every face also gets a back: the DoubleSided switch makes parts drop out on some graphics chips"""
    T = V[F]; c = C[F].reshape(-1, 3)
    n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]); size = np.linalg.norm(n, axis=1); ok = size > 1e-9
    n = np.repeat(n[ok] / size[ok][:, None], 3, 0); v = T[ok].reshape(-1, 3); c = c.reshape(-1, 3, 3)[ok].reshape(-1, 3)
    f = np.arange(len(v)).reshape(-1, 3)
    return np.r_[v, v], np.r_[n, -n], neon(np.r_[c, c]), np.r_[f, f[:, ::-1] + len(v)]


def write_mesh(path, V, N, C, F):
    middle = (V.min(0) + V.max(0)) / 2
    X = np.zeros(len(V), np.dtype([("p", "<3f4"), ("n", "<3f4"), ("t", "<2f4"), ("g", "4i1"), ("c", "4u1")]))
    X["p"], X["n"], X["g"] = V - middle, N, (127, 0, 0, 127)
    X["c"] = np.c_[np.clip(C * 255 + .5, 0, 255), np.full(len(V), 255)].astype("u1")
    Path(path).write_bytes(b"version 2.00\n" + struct.pack("<HBBII", 12, 40, 12, len(X), len(F)) + X.tobytes() + F.astype("<u4").tobytes())
    return middle


def lua(v):
    if isinstance(v, bool): return str(v).lower()
    if isinstance(v, (int, float)): return f"{v:g}"
    if isinstance(v, str): return json.dumps(v)
    return "Vector3.new(%.5f, %.5f, %.5f)" % tuple(v)


def item(cls, name, props="", kids=""):
    return f'<Item class="{cls}"><Properties><string name="Name">{escape(name)}</string>{props}</Properties>{kids}</Item>'


def pack(project, main, second, content=None):
    content = content or content_folder()
    if not content:
        sys.exit("Studio's content folder was not found, give it with --content <.../content>")
    name = re.sub(r"[^a-z0-9]+", "_", Path(project).resolve().name.lower()).strip("_") or "demo"
    root = f"{content}/cutscene_{name}"
    old = sorted((int(m[1]), p) for p in glob.glob(root + "_*") if (m := re.search(r"_(\d+)$", p)) and os.path.exists(p + "/made_by_meshes_py.txt"))
    folder = f"{root}_{old[-1][0] + 1 if old else 1}"
    os.makedirs(folder); Path(folder, "made_by_meshes_py.txt").write_text("made by meshes.py, may be deleted\n")
    for _, p in old[:-1]:  # Studio remembers files by their path, so every run gets a new folder. The last one stays for places that are still open
        shutil.rmtree(p)
    vec = lambda n, v: f'<Vector3 name="{n}"><X>{v[0]:.5f}</X><Y>{v[1]:.5f}</Y><Z>{v[2]:.5f}</Z></Vector3>'
    off = "".join(f'<bool name="{k}">false</bool>' for k in ("CanCollide", "CanTouch", "CanQuery", "CastShadow"))
    parts, rows, tris = [], [], 0
    for n, V, F, C, m in read(main, second):
        v, nr, c, f = corners(V, F, C); middle = write_mesh(f"{folder}/{n}.mesh", v, nr, c, f); tris += len(f)
        size = np.maximum(np.ptp(v, axis=0), .05); w = C.sum(1) ** 2 + 1e-6; mean = (C * w[:, None]).sum(0) / w.sum()
        parts.append(item("MeshPart", n, f'<Content name="MeshId"><url>rbxasset://{os.path.basename(folder)}/{n}.mesh</url></Content>' + vec("size", size) + vec("InitialSize", size)
                          + '<token name="Material">288</token><Color3uint8 name="Color3uint8">4294967295</Color3uint8><token name="RenderFidelity">1</token><bool name="Anchored">true</bool>' + off))
        extra = "".join(f", {k} = {lua(x)}" for k, x in m.items() if k in ("len", "r"))
        rows.append(f"\t[{json.dumps(n)}] = {{ g = {json.dumps(m['g'])}, i = {m['i']}, c = {lua(middle)}, s = {lua(size)}, mean = Color3.new({mean[0]:.3f}, {mean[1]:.3f}, {mean[2]:.3f}), lit = false{extra} }},")
    source = "-- made by meshes.py: g = family, i = number in it, c = middle, s = size, mean = main colour\nreturn {\n" + "\n".join(rows) + "\n}\n"
    meta = item("ModuleScript", "Meta", f'<ProtectedString name="Source">{escape(source)}</ProtectedString>')
    to = Path(project) / "Cutscene"; to.mkdir(parents=True, exist_ok=True)
    (to / "Meshes.rbxmx").write_text('<roblox version="4">' + item("Folder", "Meshes", "", item("Folder", "Parts", "", "".join(parts)) + meta) + "</roblox>", encoding="utf-8")
    print(f"{len(parts)} meshes, {tris:,} triangles -> {to / 'Meshes.rbxmx'}\nThe mesh files are in {folder}. They exist only on this computer: a published game needs uploaded ones (--glb, see references/build.md)")


def glb(out, main, second):
    J = dict(asset=dict(version="2.0"), scene=0, scenes=[dict(nodes=[])], nodes=[], meshes=[], accessors=[], bufferViews=[], materials=[dict(name="vertex", doubleSided=True, pbrMetallicRoughness=dict(metallicFactor=0))]); B = bytearray()

    def acc(a, kind, target, ctype, **k):
        J["bufferViews"].append(dict(buffer=0, byteOffset=len(B), byteLength=a.nbytes, target=target)); B.extend(a.tobytes() + b"\0" * (-a.nbytes % 4))
        J["accessors"].append(dict(bufferView=len(J["bufferViews"]) - 1, componentType=ctype, count=a.size if kind == "SCALAR" else len(a), type=kind, **k)); return len(J["accessors"]) - 1

    for n, V, F, C, m in read(main, second):
        v, nr, c, f = corners(V, F, C); v = v.astype("<f4"); lin = np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)
        col = np.c_[np.clip(lin * 65535 + .5, 0, 65535), np.full(len(c), 65535)].astype("<u2")
        J["meshes"].append(dict(name=n, primitives=[dict(attributes=dict(POSITION=acc(v, "VEC3", 34962, 5126, min=v.min(0).tolist(), max=v.max(0).tolist()), NORMAL=acc(nr.astype("<f4"), "VEC3", 34962, 5126), COLOR_0=acc(col, "VEC4", 34962, 5123, normalized=True)),
                                                         indices=acc(f.astype("<u4").reshape(-1), "SCALAR", 34963, 5125), material=0)]))
        J["nodes"].append(dict(name=n, mesh=len(J["meshes"]) - 1)); J["scenes"][0]["nodes"].append(len(J["nodes"]) - 1)
    J["buffers"] = [dict(byteLength=len(B))]; t = json.dumps(J, separators=(",", ":")).encode(); t += b" " * (-len(t) % 4)
    Path(out).write_bytes(struct.pack("<4sII", b"glTF", 2, 28 + len(t) + len(B)) + struct.pack("<I4s", len(t), b"JSON") + t + struct.pack("<I4s", len(B), b"BIN\0") + bytes(B)); print(out, len(J["nodes"]), "meshes")


def hexcolor(s):
    s = s.lstrip("#").lower()
    if not re.fullmatch(r"[0-9a-f]{6}", s): raise argparse.ArgumentTypeError("colours are written like 5ac8ff")
    return s


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--to", metavar="PROJECT"); ap.add_argument("--glb", metavar="OUT"); ap.add_argument("--content", help="Studio's content folder, if it is not found")
    ap.add_argument("--main", type=hexcolor, default="5ac8ff"); ap.add_argument("--second", type=hexcolor, default="ff7828"); a = ap.parse_args()
    if not (a.to or a.glb): ap.error("give --to PROJECT or --glb OUT")
    if a.to: pack(a.to, a.main, a.second, a.content)
    if a.glb: glb(a.glb, a.main, a.second)
