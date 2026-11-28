#!/usr/bin/env python3
"""Compares what the installer really wrote with what the map says it writes.

    tests/compare_with_map.py <home from a dry run with no extras> <home from one with every extra>

The two homes come from tests/dry_run.sh, run once with nothing ticked and
once with "a" (all). The map (docs/map.html) works its Storyboard out with a
function called simulate(); this loads the map in a headless Chromium, asks
simulate() for the files it ends up with, and compares each with the real one.

Some differences are expected, because the Storyboard goes on to the first
login and the dry run stops before it: Noctalia's own includes in the user's
niri and kitty config, and the [hooks] table, which first login removes. A
real value such as the user's name also stands where the map shows $USER.

It also checks that every feature script holds the same lines as the map's
copy of it.
"""
import difflib, html, json, os, re, subprocess, sys, tempfile

REPO = os.path.dirname(os.path.dirname(os.path.realpath(__file__)))

# Added to a copy of the map: runs simulate() and leaves the result on the page.
PROBE = """
<script>
const out = {};
for (const [name, picked] of [["none", []], ["all", EXTRAS.map(e => e[0])]]) {
  const steps = simulate(picked, true), o = out[name] = { files: {}, other: {} };
  // the last step holds each program's finished config file
  steps[steps.length - 1].rows.forEach(r => { o.files[r.cmd] = r.diffs[0].after; });
  // every other file the walk-through changed: keep its last state
  steps.forEach(st => st.rows.forEach(r => [].concat(r.diffs || [], ...(r.parts || []).map(p => p.diffs || []))
    .forEach(d => { if (d.after !== undefined && !d.whole) o.other[d.path] = d.after; })));
  // the lines each feature's script runs
  o.cmds = steps.filter(st => st.feature).map(st => [FOLDER[st.feature.id].dir, st.rows.filter(r => !r.skipped).map(r => r.cmd)]);
}
document.body.setAttribute("data-sim", JSON.stringify(out));
</script>
</body>"""

# Files the Storyboard changes outside the five config files, worth comparing.
OTHER_FILES = [
    "~/.config/niri/config.kdl", "~/.config/noctalia/config.toml", "~/.config/kitty/kitty.conf",
    "~/.config/nvim/init.lua", "~/.config/qt6ct/qt6ct.conf", "~/.claude/settings.json",
    "~/.local/state/npndz_dotfiles/record", "~/.local/state/npndz_dotfiles/first_login",
    "~/.local/state/npndz_dotfiles/next_steps", "~/.local/state/npndz_dotfiles/extras",
]


def simulated():
    """What the map's simulate() ends up with, for no extras and for all."""
    page = open(REPO + "/docs/map.html").read().replace("</body>", PROBE)
    with tempfile.TemporaryDirectory() as tmp:
        open(tmp + "/map.html", "w").write(page)
        dom = subprocess.run(
            ["chromium-browser", "--headless", "--disable-gpu", "--user-data-dir=" + tmp + "/profile",
             "--virtual-time-budget=3000", "--dump-dom", "file://" + tmp + "/map.html"],
            capture_output=True, text=True, timeout=120).stdout
    found = re.search(r'data-sim="([^"]*)"', dom)
    if not found:
        sys.exit("The map did not load: open docs/map.html in a browser and look for script errors.")
    return json.loads(html.unescape(found.group(1)))


def same_shape(text, path, home):
    """A file's text with what differs from machine to machine evened out."""
    text = text.replace(home, "/home/<you>")
    if path.endswith("/record"):
        # the map shows these two values in quotes, and the record pads its columns
        text = text.replace('"/home/<you>', "/home/<you>").replace('noctalia.conf"', "noctalia.conf")
        text = "\n".join(" ".join(line.split()) for line in text.split("\n"))
    return text


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    sim = simulated()
    different = 0

    for name, home in (("none", sys.argv[1]), ("all", sys.argv[2])):
        home = os.path.realpath(home)
        wanted = dict(sim[name]["files"])
        for path in OTHER_FILES:
            if path in sim[name]["other"]:
                wanted[path] = sim[name]["other"][path]

        for path, want in sorted(wanted.items()):
            real = path.replace("~", home, 1)
            if not os.path.exists(real):
                print(f"[{name}] MISSING   {path}")
                different += 1
                continue
            got = same_shape(open(real).read().rstrip("\n"), path, home)
            want = same_shape(want, path, home)
            if got == want:
                print(f"[{name}] same      {path}")
                continue
            different += 1
            print(f"[{name}] DIFFERENT {path}")
            for line in difflib.unified_diff(want.split("\n"), got.split("\n"), "map", "installer", lineterm="", n=0):
                print("      " + line)

        # Each feature script against the map's copy. Bitwarden is left out:
        # the map shows only the branch that runs, the script has both.
        for folder, map_lines in sim[name]["cmds"]:
            script = open(f"{REPO}/features/{folder}/install.sh").read().split("\n")
            script = [line for line in script if line.strip() and not line.lstrip().startswith("#")]
            if script != map_lines and folder != "bitwarden":
                print(f"[{name}] the script differs from the map's copy: {folder}")
                different += 1

    print("differences:", different)


main()
