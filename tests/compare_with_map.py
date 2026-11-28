import json, sys, os, difflib
S = sys.argv[1]
sim = json.load(open(S + "/sim.json"))
bad = 0
for name, home in (("none", S + "/d1"), ("all", S + "/d2")):
    files = dict(sim[name]["files"]); other = sim[name]["other"]
    for p in ("~/.config/niri/config.kdl", "~/.config/noctalia/config.toml", "~/.config/kitty/kitty.conf", "~/.config/nvim/init.lua",
              "~/.local/state/npndz_dotfiles/record", "~/.local/state/npndz_dotfiles/first_login", "~/.local/state/npndz_dotfiles/next_steps",
              "~/.local/state/npndz_dotfiles/extras", "~/.config/qt6ct/qt6ct.conf", "~/.claude/settings.json"):
        if p in other: files[p] = other[p]
    for path, want in sorted(files.items()):
        real = path.replace("~", home, 1)
        got = open(real).read().rstrip("\n") if os.path.exists(real) else None
        # the walk-through writes the home folder as /home/<you>; the record pads its columns
        norm = lambda t: "\n".join(" ".join(l.split()) if "record" in path else l for l in t.replace(home, "/home/<you>").split("\n"))
        want_n = norm(want.replace('"/home/<you>', '/home/<you>').replace('noctalia.conf"', 'noctalia.conf')) if "record" in path else want
        if got is None: print(f"[{name}] MISSING {path}"); bad += 1; continue
        if norm(got) == norm(want_n): print(f"[{name}] same      {path}")
        else:
            bad += 1; print(f"[{name}] DIFFERENT {path}")
            for l in difflib.unified_diff(norm(want_n).split("\n"), norm(got).split("\n"), "storyboard", "installer", lineterm="", n=0): print("      " + l)
    # the commands each feature ran, against the scripts in the repo
    for d, cmds in sim[name]["cmds"]:
        script = [l for l in open(f"features/{d}/install.sh").read().split("\n") if l.strip() and not l.lstrip().startswith("#")]
        if script != cmds and not (d == "bitwarden"): print(f"[{name}] script differs from the map: {d}"); bad += 1
print("differences:", bad)
