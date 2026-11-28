# npndz_dotfiles

One command that takes a stock Fedora Workstation to a finished
[niri](https://github.com/niri-wm/niri) + [Noctalia](https://github.com/noctalia-dev/noctalia)
desktop.

## Install

On a fresh Fedora Workstation 45 (the version it is tested on), as your normal user:

```sh
curl -fsSL https://raw.githubusercontent.com/DokunsROM/npndz_dotfiles/main/install.sh | bash
```

It fetches this repo into `~/.local/share/npndz_dotfiles`, shows what it is
about to do, and waits for a yes. When it ends it lists the few steps left for
you. Reboot, and log in to the new desktop.

Running the command again updates.

## Where things go

| Place | Whose | What it holds |
| --- | --- | --- |
| `~/.local/share/npndz_dotfiles/` | the repo | The installer and every feature's files. Programs read them from here; nothing is copied. |
| `~/.local/state/npndz_dotfiles/` | the installer | One config file per program, which brings in the features' files. |
| `~/.config/<program>/` | you | Your own config. It gets one import line; your lines below it win. |

## Choosing what gets installed

`manifest` lists what is installed, one folder per line. Everything in
`features/` is the desktop itself. The lines under `personal/` are the author's
own additions (Chromium, Bitwarden, Proton VPN, Tailscale and so on); take out
the ones you do not want.

To leave something out, fetch the repo first, edit the manifest, then install:

```sh
git clone https://github.com/DokunsROM/npndz_dotfiles.git ~/.local/share/npndz_dotfiles
cd ~/.local/share/npndz_dotfiles
$EDITOR manifest        # delete a line, or put # in front of it
bash install.sh
```

The repo has to be in that folder: an `install.sh` run from anywhere else
fetches a fresh copy there and uses that copy's manifest.

To update later, run `git pull` in that folder and `bash install.sh` again. If
the pull stops because a newer version also changed the manifest, set your
changes aside and bring them back:

```sh
git stash && git pull && git stash pop
```

Then check that the manifest still lists what you want.

A line taken out after it was installed is no longer loaded, but its packages
and system settings are not removed.

## More

- `docs/specs.md`: how the setup is designed, and why.
- `docs/map.html`: open in a browser for a step-by-step view of what each
  feature's script changes.
- `tests/`: checks that run without sudo.
