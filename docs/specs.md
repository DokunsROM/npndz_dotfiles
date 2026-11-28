# npndz_dotfiles: specs

The working document for planning this project's architecture. Nothing is built until the part it belongs to is settled here.

How to read it: **Decided** holds what has been agreed, with the date. **Open** holds the questions still to settle, taken one at a time. A question moves to Decided once it is answered; it is not answered by being written down.

## Status (updated 2026-11-28, after the first build)

**The design was greenlit by the author on 2026-11-28,** and the same day the five verifications were run, the installer was built, and everything that needs neither sudo nor a clean machine was tested. The full account, with every decision made on the author's behalf, is in `docs/report_2026-11-28.md`.

Where things stand:

- **Verified:** the five checks listed at the greenlight. Three passed as designed (qt6ct, `display_watch`, the LazyVim layout apart from one line). Two showed that something as drawn could not work, and each was changed in the way closest to the design: the first-login script (Noctalia is not ready when its `started` hook fires) and lazygit (it will not start if the user's config file is missing). **Both changes, and the smaller ones found while building, wait for the author's review;** they are listed in the report.
- **Built:** `install.sh`, `manifest.sh`, the helpers in `utils/`, and all 30 feature folders. The feature scripts and files were generated from the map's own data, so they are what was reviewed, apart from the changed lines.
- **Tested:** the helpers against the rules in this document, the whole installer as a dry run in a throwaway home (no extras, all extras, and a second run over an existing install), its output against the map's Storyboard file by file, and a real first login in a nested session. See `tests/`.
- **Not tested, because it needs sudo or a clean machine:** installing packages, the login screen, system policy files in place, and a first login after a real reboot. This is the clean VM run.
- Open questions 1, 2, 4, 5 and 6 are closed. Question 9 is answered by the build. Questions 3, 7 and 8 remain.

What comes next: the author's review of the changes in the report, then a clean VM run.

## What this is

A one-command setup that takes a stock Fedora Workstation to a finished niri + Noctalia desktop, with a checklist of optional extras. It is for the author's own machines first ("with a Fedora installer drive and an internet connection, one command brings back the preferred setup") and is public, so it has to work for other people too.

## Decided

### Name and location (2026-11-27)

- The project is `npndz_dotfiles`.
- An installed copy lives in `~/.local/share/npndz_dotfiles`, not in the home folder.
- This folder, `~/Projects/npndz_dotfiles`, is the author's working copy.

### Terms for config (2026-11-27)

Four words, used with these meanings everywhere in this project:

| Term | What it is | Whose |
| --- | --- | --- |
| **Default** | The config a program has out of the box, when it first starts | The program's authors |
| **Minimal** | The least a program needs in order to run. For some it is one file (niri can run from `/etc/niri/config.kdl` alone); for many it is nothing | The program's authors |
| **NPNDZ** | This project's opinionated config, on top of the program's own: a preset to start from | Us |
| **User** | What the person using the machine changes, by editing a file or through a program's settings UI | The user |

Default and Minimal describe the program by itself. NPNDZ and User are the two layers on top of it, and the higher one wins: Default, then NPNDZ, then User.

- **NPNDZ is a preset.** Most of these programs look poor when first installed. NPNDZ is there so the user starts with something already usable; it is not there to lock anything down.
- **NPNDZ is visible, and not for editing.** Its content lives in the installed copy, which is a git repository, and the user is advised not to change it there, so they cannot break the setup. But how it is wired in is in plain sight: the include and import lines that load it sit where the user can read them. Nothing works by a mechanism the user cannot find.
- **User is one layer, not two.** A change made in a file and a change made in a settings UI are the same thing, and each should show in the other: editing the file changes what the UI shows.
- A layer only states what it changes about the one below.

### How NPNDZ reaches a program (2026-11-27)

Three places, each with one owner:

| Alias | Place | Owner | Holds |
| --- | --- | --- | --- |
| `@share` | `~/.local/share/npndz_dotfiles/` | The repo | The installer, the helpers and the feature folders. An install never writes into it. |
| `@state` | `~/.local/state/npndz_dotfiles/` | The installer and our scripts | A folder per program, holding the `config` file the installer writes for it and the files written while the desktop runs, such as the saved display settings; and the installer's own records. |
| | `~/.config/<program>/` | The user | Their own config, with one import of the preset. |

`@share` and `@state` are shorthand for the two long paths, used in the map and in discussion; they are not real paths. The map colours every path by its place. The split follows what comparable projects do (Omarchy, Noctalia, chezmoi, HyDE): `~/.config` for what the user writes, `~/.local/share` for a project's own installed files, `~/.local/state` for what its tooling writes on the machine. Omarchy is the closest precedent: the user's `kitty.conf` includes a generated file under `~/.local/state/omarchy/`, and its saved monitor settings live there too.

- **Nothing is copied.** A program reads a feature's config file straight from the repo.
- **Each program has a folder in `~/.local/state/npndz_dotfiles/`,** and in it one `config` file that the installer writes: `niri/config.kdl`, `noctalia/config.toml`, `kitty/config.conf`, `bash/config.sh`, `nvim/config.lua`. It brings in the config files of the features installed on this machine. For niri and kitty that is only include lines. Noctalia's also holds the plugin and template lists, and Neovim's is the code that starts its plugin manager. The installer writes it, because which features are installed differs per machine and the repo is not to be written to.
- **The user's own config imports that one file.** The import line sits in the user's file, where they can see it, with their own lines below it. Removing the line opts that program out of NPNDZ.
- **The feature that installs a program adds that import** (2026-11-28), with a helper such as `niri_add_import` in its own script. There is no separate step that connects every program. The import line is all that is written into the user's file: no comments.
- **These files are not in `~/.config`** because that is where people go to change things, and these are not for editing. They are not in a program's own folder under `~/.config` either: niri's folder there is the user's, not ours.
- **Files written while the desktop runs sit under the program that reads them,** in the same folder as its `config` file and not at the top: `~/.local/state/npndz_dotfiles/niri/displays.kdl` for the display settings our script saves, `niri/background.kdl`, `nvim/palette.lua` and `lazygit/delta_colors.gitconfig` for the colour files Noctalia writes from our templates. They are kept across installs.
- **The feature that owns such a file puts it in place at install** (2026-11-28), so it is always there and nothing has to load it as optional. All four start empty: our display script fills in the display settings file, and Noctalia fills in the three colour files at first login. None is overwritten once it exists. An empty file is enough: niri accepts an empty include and reloads by itself when the file changes (tested 2026-11-28), delta falls back to its own colours while its file is empty (tested 2026-11-28), and our Neovim colour scheme skips its recolouring while the palette is empty (written and tested 2026-11-28). Rendering the templates at install was considered and dropped as unnecessary.
- **An install rewrites each `config` file in full.** That is how a removed feature disappears. The other files in a program's folder are left alone, and so are the installer's own records, `extras` and `record`.
- **Each `config` file is built beside the one in use and swapped in at the end** (code review, 2026-11-28). The installer may be run again from inside the desktop, where niri and Noctalia watch their file and reload on every change. So the features write to `config.new.kdl` and the like, and when the last feature has run each new file takes the place of the old one. The desktop sees one change, from a whole config to a whole config, and an install that is interrupted leaves the old one in place. Tested by watching the live files during a second install.
- **One command does everything.** The single install command fetches the repo, installs, and writes each program's `config` file. Running it again updates.

Checked on 2026-11-27: niri, Noctalia, kitty, git and Neovim's plugin loader can each import a file from another folder, with the user's lines still winning. niri accepts full paths, `~/` paths and nested includes.

### The repo's layout (2026-11-27)

```
~/.local/share/npndz_dotfiles/
  install.sh          the one command: fetches the repo, then runs the features
  manifest.sh         two lists: the base features, and the extras
  paths.sh            where things live: every path the installer and helpers use, named once
  features/           one folder per feature
  utils/              the shared helpers the feature scripts call, one file per program
  tests/              checks that run on a working machine without sudo (added at the build; see Open, 8)
  docs/
```

- **`manifest.sh` holds two lists.** `BASE` names the features every machine gets, in the order they run. `EXTRAS` names the optional ones, each with the label and one-line description the checklist shows.
- **`paths.sh` says where things live** (code review, 2026-11-28). It is the one place to look up or change a path: the repo and state folders (`REPO`, `STATE`), the installer's own files (`RECORD`, `EXTRAS_PICKED`, `FIRST_LOGIN`, `NEXT_STEPS`), and for each program a pair: `NIRI_CONFIG`, the file we write, and `NIRI_USER`, the user's file that imports it. A value earns its place there if it might one day change, or if it helps to see it there instead of digging through code. How each program writes its import line is not there; that differs per program and stays in its helper. Feature scripts write `"$STATE/…"` and `"$REPO/…"` for the two folders. Config files (`.kdl`, `.toml`, `.lua`) cannot read it and spell the folders out; a test says so if the two ever disagree. The repo's address and `REPO` are also at the top of `install.sh`, which needs them before there is a repo to read `paths.sh` from.
- **The base runs in the order written,** so the order is a visible choice in one place. A feature does not have to say what must run before it.
- **Adding a feature is two steps:** add its folder, and add its name to a list in the manifest.
- **Names use underscores,** as the project's own name does: `screen_recorder/`, `screenshot_window`, `Ayu_Mirage.json`. No hyphens and no spaces in the names of folders and files that are ours.
- **`utils/`, not `lib/`.** They are small shell functions such as `niri_add_config`, nothing more.
- **A helper has to earn its place** (2026-11-28). It is shared by several features, or it knows a program's file format and where our file for it lives. A plain command is written as itself, not behind a name, and logic that only one feature needs lives in that feature's script or in a file in its folder. 18 helpers remain after 19 were removed on this rule, among them `install_packages` (it was `sudo dnf install -y`) and `state_file` (it was `touch`).

### A feature is a folder (2026-11-27)

Everything the setup installs is a feature, and every feature is built the same way, whether it is in the base or is an extra.

- **A feature is one folder in the repo.** It holds a script, the feature's config files, and whatever else it needs. A feature that touches several programs keeps its part for each of them in its own folder: the screen recorder's folder has its Noctalia settings and its niri keybind.
- **A script runs from its own folder,** so it names its own files plainly: `niri.kdl`, `./sync_palette`. Where a full path is needed, as for the target of a link, it is written with `$REPO` or `$STATE` from `paths.sh`.
- **The script installs and registers.** It installs the packages the feature needs, and registers each config file with the program it belongs to.
- **Every script follows one sequence** (2026-11-28), so any of them can be read the same way. A script skips the parts it has no use for.
  1. Put in place any file under `~/.local/state/npndz_dotfiles/` that something will load: created empty.
  2. If the feature installs a program: register that program's own config files and, straight after, add the program's import to the user's config. Nothing goes between them.
  3. Register the feature's files for other programs. A Noctalia plugin's settings come before the line that enables the plugin, for the same reason config comes before packages: the settings are in place when the plugin arrives. The niri file whose keys open the plugin comes after both.
  4. Register what keeps things updated from then on: Noctalia's templates, built-in, community or ours.
  5. Install packages. Installing a package does not touch `~/.config`, so the config is already in place when the program arrives.
  6. Run whatever else is needed, and set values in programs that cannot import.
  7. Queue what has to wait for first login, and note what is left for the user.
- **The idea behind the order:** a file is in place before anything is told to load it, and what keeps a file updated is registered after the file exists and is loaded. For a template: create the empty file it writes to, add the include that loads that file, then declare the template to Noctalia.
- **A program's own feature holds everything that sets that program up** (2026-11-28), including the template that colours it. niri's background template is in the niri feature, as kitty's template line is in kitty's; the theme feature holds only the palette.
- **Every `_add_config` helper takes one of the feature's files** (2026-11-28), and by default the one named after its program: `niri.kdl`, `noctalia.toml`, `kitty.conf`, `bash.sh`, `nvim.lua`, `lazygit.yml`. So a script writes `niri_add_config` and the helper finds `niri.kdl` in that feature's folder; a feature with a second file for the same program names it, as the niri feature does with `niri_add_config niri_background.kdl` (changed in code review, 2026-11-28). Neovim's is no exception: its feature has an `nvim.lua` that returns plugin specs, and that file points at the feature's `lua/` folder.
- **Registering goes through shared helpers,** such as `niri_add_config`, `noctalia_add_config` and `noctalia_add_plugin`. A helper adds the feature's file to that program's `config` file. For example, `niri_add_config` in the screen recorder's script adds `include "~/.local/share/npndz_dotfiles/features/screen_recorder/niri.kdl"` to `~/.local/state/npndz_dotfiles/niri/config.kdl`.
- **That file is mostly imports,** so the whole preset for a program can be read from one place. For Noctalia it also holds the lists of enabled plugins and theme templates, because Noctalia replaces a list instead of adding to it; the helpers hide that.
- **The installer runs the script of every base feature and of every extra the user picked.** Adding a feature means adding a folder that follows this pattern.

### Programs that cannot import (2026-11-27)

Some programs have one config file and no way to load a second: qt6ct and Claude Code. For these the installer writes the few settings NPNDZ needs straight into the program's own file, and replaces only those settings.

- **It keeps a record of what it set.** On a later install: if the value is still what we set, it may be updated; if it is different, the user changed it and it is left alone. If there is no record, we have never set it, so we set it and note the value that was there.
- **It never tries to recognise a program's default values.** The only question asked is "did we set this before?", answered from our own record.
- These changes are small and not invasive: they only point a program at the colours Noctalia generates.

Two files have to sit at a fixed path and are written whole: Noctalia's palette, which Noctalia only looks for in `~/.config/noctalia/palettes/`, and the login screen's settings under `/var/lib/noctalia-greeter/`, read by a system user that cannot see the home folder. The login screen's look is part of the opinionated preset.

### The installer's records, and the user's existing config (2026-11-28)

The installer keeps two plain text files in `~/.local/state/npndz_dotfiles/`, and neither is rewritten by an install:

- **`extras`:** the extras that were ticked, one name per line, so a later run starts with the same ones ticked.
- **`record`:** one line for each thing the installer has done to a file it does not own. The only question it is ever asked is "did we do this before?". It is not a log: deleting it changes what the next install does.

```
import  niri      ~/.config/niri/config.kdl
value   qt6ct     Appearance/custom_palette  true
once    chromium  default_browser
```

- **`import`:** we added the import to that file. **`value`:** we set that value in a program that cannot import. **`once`:** we did that one-time thing.
- Only four small helpers in `utils/record.sh` know this layout (`recorded`, `record_add`, `record_value`, `record_forget`); everything else asks them (code review, 2026-11-28).

When a feature adds its program's import to the user's own config:

- **The file is not there:** it is created with the one import line.
- **The file is there with the import:** nothing changes.
- **The file is there without the import, and the record has no line for it:** the user had a config of their own. The import is added and nothing else in the file is touched. It goes first in niri's and kitty's file, so the user's lines below still win; into the `[include]` list in Noctalia's; and at the end of `~/.bashrc`.
- **The file is there without the import, and the record says we added it:** the user removed it to opt out. It stays out.
- **Neovim is the exception to the third case.** If the user already has their own `init.lua`, it is left alone and the import is not added: two plugin-manager setups in one config conflict. The install says so in the list of steps shown at the end. An `init.vim` counts as their own config too, and when theirs is left alone the install does not fetch plugins into it (code review, 2026-11-28).
- **Noctalia's includes written on one line** (`include = { files = [...] }` or `include.files = [...]`) are a second exception: such a file is left alone and the install says so (code review, 2026-11-28).
- **The record is written after the change, not before** (code review, 2026-11-28). An import or a value is noted only once it has really been written, so a write that failed is tried again at the next install and is not mistaken for the user's own choice.

### What waits for the desktop (2026-11-28)

A few commands have to be sent to a running Noctalia, and Noctalia is not running during the install. They are the last part of the install, held back until the first login.

- **A feature queues such a command with `at_first_login`.** It is added to the list in `~/.local/state/npndz_dotfiles/first_login`. The first command queued also adds one entry to Noctalia's `config` file, under `[hooks]`, telling Noctalia to run the list when it starts.
- **At the first login, Noctalia runs the list,** through a script in the Noctalia feature's folder.
- **The script then removes the list and its own entry,** so nothing runs at later logins. This is the state folder being updated to match the machine: nothing is waiting any more. The next install puts both back if a feature has something to run.
- **Nothing is written into niri's `config` file for this.** That file holds only include lines.
- Cleaning up at shutdown, or keeping the list in a temporary folder, were considered: the first needs an entry for each way a session can end and is skipped by a crash; the second does not survive the reboot between the install and the first login.
- **The hook fires too early for the commands, so the script waits** (tested 2026-11-28; this change needs the author's review). Noctalia runs the hook a fraction of a second after it starts. On a new machine it then needs about 20 seconds to fetch its plugins and community templates, and a command sent to it in that time can hold it up long enough for the template download to fail. So the script hands over to a copy of itself, returns at once, and the copy watches Noctalia's folders until the plugins and templates are there (two minutes at most) before it runs the list.

### Principles (2026-11-27)

- **Configure, do not patch.** We link and import; we do not take over a program's config. Our part is something a program loads, the way niri loads the colour file Noctalia generates.
- **Small scripts with clear seams.** The installer is many single-job scripts, in the manner of Omarchy, not one long one. An optional extra is self-contained.
- **Design before code.** A problem is solved by finding where it belongs in the design, not by adding a line where it showed up.

## Open

Each of these needs an answer before the part it covers is built. Several of the original fourteen were settled on 2026-11-27 and are now under Decided: the repo's layout, how a program loads NPNDZ, where files written by programs go, programs that cannot import, and what an extra is.

1. **The user's own config file.** Settled 2026-11-28; see "The installer's records, and the user's existing config" under Decided.
2. **What needs a running desktop.** Settled 2026-11-28; see "What waits for the desktop" under Decided.
3. **Updating an installed machine** when an update needs more than rewritten config files, such as a package to add or remove.
4. **The installer's own records.** Settled 2026-11-28; see the same section.
5. **Scope of the base and the list of extras.** Trimmed on 2026-11-27, and again on 2026-11-28 when Teams, Joplin and the GitHub CLI left the extras (25 base features and 5 extras remain). Closed 2026-11-28: every feature was marked locked at the greenlight.
6. **Loading not yet proven.** Closed 2026-11-28: lazygit reads two files, ours first, provided the user's file exists, so the lazygit feature creates it empty; the full LazyVim set starts from our file, with the user's own `lua/plugins` loaded only when that folder exists.
7. **A file in the repo changed by hand:** what the installer does when it finds one.
8. **Testing:** what is checked before something counts as done, and where (VM, spare PC, laptop). A start was made on 2026-11-28: `tests/` holds what can be checked on a working machine without sudo. Whether that folder belongs in the repo is the author's call.
9. **How the first build is used:** what is carried over as knowledge, and what is rewritten. Answered by the build of 2026-11-28: carried over unchanged are the config contents, the palette, the Neovim colour mapping, `display_watch` and the working commands; the installer, the helpers and the layout are new.

## Reference

- **The architecture map:** `docs/map.html`, opened in a browser. Three views. Storyboard: a simulated install, step by step, showing what each line of each feature script changes. Program facts: what each program does with nothing of ours involved (where it looks for config, what a fresh install gives, the least it needs to run, how its files combine). Features: what the setup installs, each feature's folder and script, and what depends on what.
- **Working on the map.** It is one self-contained page whose views are computed from its data: `F` (the features and what they need), `FOLDER` (per feature: its folder name, its script as `[command, what it does]` pairs, and its files), and each file's content in a `<script type="text/plain" id="ff-…">` block. The Storyboard is worked out from those by `simulate()`, so a change to a script shows up there by itself. After any edit, load the page in a headless browser and check for script errors before calling it done.
- **The first build:** `~/dotfiles` on the author's laptop. It works end to end (two clean VM runs on 2026-11-27) but grew without a design. It is the source of what is known to work and of every pitfall found, not a base to copy from. Its own `docs/ARCHITECTURE.md` is an earlier proposal that this document replaces.
- **The private handoff repo** (`DokunsROM/fedora-handoff`): the log of decisions, test results (`test-checklist.md`) and findings from the first build.
- **Omarchy** (`basecamp/omarchy`), read on 2026-11-27 as the reference for structure: `default/` read in place and never copied; `config/` with thin user files that load the defaults; `install/` as many small scripts listed in `all.sh` files; optional installs as their own commands; `migrations/` for moving existing installs forward.
