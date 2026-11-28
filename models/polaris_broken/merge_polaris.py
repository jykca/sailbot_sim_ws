#!/usr/bin/env python3
"""
Merge the SolidWorks exporter's converted SDF with the plugin blocks from the
OLD model_sdf.in, producing a new model_sdf.in.

Usage:
    python3 merge_polaris.py converted.sdf old_model_sdf.in new_model_sdf.in

What it does:
  1. Keeps links, joints, inertias and meshes from converted.sdf.
  2. Renames the model back to 'polarisURDF' (the old name) so nothing that
     refers to the model by name breaks.
  3. Rewrites mesh URIs to the same pattern the old template used
     (file://@REPO@/models/polaris/meshes/...). @REPO@ is filled by your build.
  4. Copies the two plugin blocks (Surface, Hydrodynamics) from the old
     template, pointing them at the new root link 'Hull'.
  5. Moves the buoyancy points from the OLD base_link frame to the NEW Hull
     frame (see the constants below).
"""
import re
import sys

# --- settings you may need to edit -----------------------------------------
OLD_MODEL_NAME = "polarisURDF"
NEW_ROOT_LINK = "Hull"
OLD_ROOT_LINK = "base_link"
MESH_URI_PREFIX = "file://@REPO@/models/polaris/meshes/"

# Old frame -> new Hull frame.  new = (-x + A, -y + B, z + C)
# i.e. a 180 degree turn about the vertical axis plus a shift.
#   A: old hull xmax (1.2813) - the new origin is at the stern end of the hull
#   B: puts the old hull centerline (y = -0.33) at y = 0
#   C: matches the whole-boat centre of mass in the old SDF and the new links
A, B, C = 1.2806, -0.33, -0.4747
# ----------------------------------------------------------------------------


def convert_point(x, y, z):
    return (-x + A, -y + B, z + C)


def rewrite_points(plugin_text):
    def repl(m):
        vals = [float(v) for v in m.group(1).split()]
        nx, ny, nz = convert_point(*vals)
        return "<point>%.3f %.3f %.3f</point>" % (nx, ny, nz)
    return re.sub(r"<point>\s*([-\d.eE+ ]+?)\s*</point>", repl, plugin_text)


def main(converted_path, old_template_path, out_path):
    conv = open(converted_path, encoding="utf-8").read()
    old = open(old_template_path, encoding="utf-8").read()

    # 1. model name
    conv, n = re.subn(r"<model name='[^']*'>", "<model name='%s'>" % OLD_MODEL_NAME, conv, count=1)
    assert n == 1, "could not find <model name=...> in converted SDF"

    # 2. mesh URIs
    conv, n = re.subn(r"<uri>model://[^/]+/meshes/", "<uri>" + MESH_URI_PREFIX, conv)
    print("mesh URIs rewritten:", n)
    assert n > 0, "no model:// mesh URIs found"

    # 3. plugin blocks from the old template
    plugins = re.findall(r"<plugin\b.*?</plugin>", old, flags=re.S)
    assert len(plugins) == 2, "expected 2 plugin blocks in old template, found %d" % len(plugins)

    out_plugins = []
    for p in plugins:
        p = p.replace("<link_name>%s</link_name>" % OLD_ROOT_LINK,
                      "<link_name>%s</link_name>" % NEW_ROOT_LINK)
        if "Surface" in p:
            p = rewrite_points(p)
        # re-indent the body neatly
        lines = [l.strip() for l in p.splitlines() if l.strip()]
        body = []
        depth = 0
        for l in lines:
            if l.startswith("</"):
                depth -= 1
            body.append("    " * (1 + depth) + l if depth >= 0 else l)
            opens = len(re.findall(r"<[^/!?][^>]*[^/]>", l))
            closes = len(re.findall(r"</", l))
            if not l.startswith("</") and opens > closes:
                depth += 1
        out_plugins.append("\n".join(body))
    plugin_text = "\n\n".join(out_plugins)

    # 4. insert before </model>
    idx = conv.rindex("</model>")
    conv = conv[:idx].rstrip("\n") + "\n\n" + plugin_text + "\n  " + conv[idx:]

    open(out_path, "w", encoding="utf-8").write(conv)
    print("wrote", out_path)


if __name__ == "__main__":
    if len(sys.argv) != 4:
        print(__doc__)
        sys.exit(1)
    main(*sys.argv[1:])
