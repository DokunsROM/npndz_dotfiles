# npndz_dotfiles: specs

The working document for planning this project's architecture. Nothing is built until the part it belongs to is settled here.

How to read it: **Decided** holds what has been agreed, with the date. **Open** holds the questions still to settle, taken one at a time. A question moves to Decided once it is answered; it is not answered by being written down.

## What this is

A one-command setup that takes a stock Fedora Workstation to a finished niri + Noctalia desktop, with a checklist of optional extras. It is for the author's own machines first ("with a Fedora installer drive and an internet connection, one command brings back the preferred setup") and is public, so it has to work for other people too.

## Decided

### Name and location (2026-11-27)

- The project is `npndz_dotfiles`.
- An installed copy lives in `~/.local/share/npndz_dotfiles`, not in the home folder.
- This folder, `~/Projects/npndz_dotfiles`, is the author's working copy.

### Three layers (2026-11-27)

Every setting on a machine comes from one of three places:

| Layer | Whose | Changed by |
| --- | --- | --- |
| 1. Package | The program's authors: what it does out of the box | Package updates |
| 2. Ours | This project | Us |
| 3. The user's | Whoever uses the machine | The user by hand, or a program's settings UI |

A higher layer only states what it changes about the one below, and the higher layer wins.

### Principles (2026-11-27)

- **Configure, do not patch.** We link and import; we do not take over a program's config. Our part is something a program loads, the way niri loads the colour file Noctalia generates.
- **Small scripts with clear seams.** The installer is many single-job scripts, in the manner of Omarchy, not one long one. An optional extra is self-contained.
- **Design before code.** A problem is solved by finding where it belongs in the design, not by adding a line where it showed up.

## Open

Each of these needs an answer before the part it covers is built.

1. **Where does layer 2 live inside the installed copy, and how is it laid out?** (A `default/<program>/` folder per program was proposed.)
2. **How does each program load layer 2?** Per program: niri, Noctalia, kitty, Neovim, bash, lazygit, Joplin. What is proven and what is not.
3. **What does the user's own config file look like for each program,** and who creates it, when?
4. **Files that programs write themselves** (Noctalia's saved settings, display settings, generated colours, LazyVim's state): where they live and who owns them.
5. **Programs that cannot load a second file** (fastfetch, btop): what we do for them.
6. **Per-machine choices** (which plugins the ticked extras need, hardware differences): where they are recorded.
7. **The installer's structure:** folders, how steps are ordered, what a step may assume, shared helpers.
8. **What an extra is made of,** and how the checklist finds extras.
9. **What needs a running desktop,** and how it runs at first login.
10. **Updating an installed machine:** how changes arrive, and what happens when an update needs more than new files.
11. **What the installer records about a machine,** and where.
12. **Scope of the base and the list of extras:** carried over from the first build, or revisited?
13. **Testing:** what is checked before something counts as done, and where (VM, spare PC, laptop).
14. **How the first build is used:** what is carried over as knowledge, and what is rewritten.

## Reference

- **The first build:** `~/dotfiles` on the author's laptop. It works end to end (two clean VM runs on 2026-11-27) but grew without a design. It is the source of what is known to work and of every pitfall found, not a base to copy from. Its own `docs/ARCHITECTURE.md` is an earlier proposal that this document replaces.
- **The private handoff repo** (`DokunsROM/fedora-handoff`): the log of decisions, test results (`test-checklist.md`) and findings from the first build.
- **Omarchy** (`basecamp/omarchy`), read on 2026-11-27 as the reference for structure: `default/` read in place and never copied; `config/` with thin user files that load the defaults; `install/` as many small scripts listed in `all.sh` files; optional installs as their own commands; `migrations/` for moving existing installs forward.
