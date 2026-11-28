#!/bin/bash
# Checks the shared helpers against the rules in docs/specs.md, in a throwaway
# home folder. Nothing outside that folder is touched and nothing needs sudo.
#
#   tests/helpers.sh
here=$(dirname "$(dirname "$(readlink -f "$0")")")
export HOME=$(mktemp -d)
trap 'rm -rf "$HOME"' EXIT
unset XDG_CONFIG_HOME XDG_STATE_HOME
state=~/.local/state/npndz_dotfiles
mkdir -p ~/.local/share "$state"/{niri,noctalia,kitty,bash,nvim}
ln -s "$here" ~/.local/share/npndz_dotfiles
for helpers in "$here"/utils/*.sh; do source "$helpers"; done
touch "$RECORD" "$NOCTALIA_CONFIG"
cd "$here/features/niri"

passed=0 failed=0
check() {    # check <what> <command>...: the command has to succeed
    local what=$1; shift
    if "$@" >/dev/null 2>&1; then passed=$((passed + 1)); else failed=$((failed + 1)); echo "FAILED: $what"; fi
}
is() { [ "$1" = "$2" ]; }    # two texts are the same
recorded() { grep -c "^import  *$1 " "$RECORD"; }

echo "The user's config and the one import (specs: The installer's records, and the user's existing config)"
import='include "~/.local/state/npndz_dotfiles/niri/config.kdl"'
niri_add_import
check "no file: created with the one import line"            is "$(cat ~/.config/niri/config.kdl)" "$import"
check "no file: noted in the record"                         is "$(recorded niri)" 1
niri_add_import
check "file with the import: nothing changes"                is "$(cat ~/.config/niri/config.kdl)" "$import"
check "file with the import: not noted twice"                is "$(recorded niri)" 1
echo 'binds { }' > ~/.config/niri/config.kdl
niri_add_import
check "import removed, record says we added it: stays out"   is "$(cat ~/.config/niri/config.kdl)" 'binds { }'
: > "$RECORD"
niri_add_import
check "own config, no record: import goes first"             is "$(cat ~/.config/niri/config.kdl)" "$import"$'\n''binds { }'
check "own config, no record: noted"                         is "$(recorded niri)" 1
rm ~/.config/niri/config.kdl
niri_add_import
check "file deleted, record says we added it: created again" is "$(cat ~/.config/niri/config.kdl)" "$import"

mkdir -p ~/.config/kitty; echo 'font_size 12' > ~/.config/kitty/kitty.conf
kitty_add_import
check "kitty: import goes first, the user's line stays"      is "$(cat ~/.config/kitty/kitty.conf)" 'include ${HOME}/.local/state/npndz_dotfiles/kitty/config.conf'$'\n''font_size 12'

printf 'alias x=y\n' > ~/.bashrc
bash_add_import
check "bash: import goes at the end"                         is "$(tail -1 ~/.bashrc)" '. "$HOME/.local/state/npndz_dotfiles/bash/config.sh"'
check "bash: the user's line stays"                          is "$(head -1 ~/.bashrc)" 'alias x=y'

ours='"~/.local/state/npndz_dotfiles/noctalia/config.toml"'
noctalia_add_import
check "noctalia, no file: created with the include"          is "$(cat ~/.config/noctalia/config.toml)" '[include]'$'\n'"files = [ $ours ]"
check "noctalia: Noctalia accepts the file"                  noctalia config validate ~/.config/noctalia/config.toml
: > "$RECORD"; printf '[bar]\norder = [ "default" ]\n' > ~/.config/noctalia/config.toml
noctalia_add_import
check "noctalia, own config without includes: added as a new table" is "$(cat ~/.config/noctalia/config.toml)" '[bar]'$'\n''order = [ "default" ]'$'\n\n''[include]'$'\n'"files = [ $ours ]"
: > "$RECORD"; printf '[include]\nfiles = [ "mine.toml" ]\n\n[bar]\norder = [ "default" ]\n' > ~/.config/noctalia/config.toml
noctalia_add_import
check "noctalia, own include list: ours joins it"            is "$(sed -n 2p ~/.config/noctalia/config.toml)" "files = [ $ours, \"mine.toml\" ]"
check "noctalia, own include list: the rest is untouched"    is "$(tail -2 ~/.config/noctalia/config.toml)" '[bar]'$'\n''order = [ "default" ]'
noctalia_add_import
check "noctalia: not added twice"                            is "$(grep -c npndz ~/.config/noctalia/config.toml)" 1

: > "$RECORD"; mkdir -p ~/.config/nvim; echo '-- mine' > ~/.config/nvim/init.lua
nvim_add_import
check "nvim, the user's own init.lua: left alone"            is "$(cat ~/.config/nvim/init.lua)" '-- mine'
check "nvim, the user's own init.lua: not noted"             is "$(recorded nvim)" 0
check "nvim, the user's own init.lua: they are told"         grep -q 'Neovim: you already have your own' "$state/next_steps"
rm ~/.config/nvim/init.lua
nvim_add_import
check "nvim, no file: created with the import"               is "$(cat ~/.config/nvim/init.lua)" 'dofile(vim.fn.expand("~/.local/state/npndz_dotfiles/nvim/config.lua"))'

echo "Programs that cannot import (specs: Programs that cannot import)"
: > "$RECORD"
conf=~/.config/qt6ct/qt6ct.conf
set_value qt6ct Appearance/custom_palette true
check "qt6ct, no file: created with the value"               is "$(cat $conf)" '[Appearance]'$'\n''custom_palette=true'
check "qt6ct: noted in the record"                           grep -qx 'value   qt6ct     Appearance/custom_palette  true' "$RECORD"
set_value qt6ct Appearance/color_scheme_path /a/b.conf
check "qt6ct: a second value joins the same section"         is "$(cat $conf)" '[Appearance]'$'\n''custom_palette=true'$'\n''color_scheme_path=/a/b.conf'
set_value qt6ct Appearance/color_scheme_path /c/d.conf
check "still what we set: it is updated"                     is "$(value_get_qt6ct Appearance/color_scheme_path)" /c/d.conf
check "updated: the record follows"                          is "$(grep -c color_scheme_path "$RECORD")" 1
sed -i 's|^custom_palette=true|custom_palette=false|' $conf
set_value qt6ct Appearance/custom_palette true
check "the user changed it: left alone"                      is "$(value_get_qt6ct Appearance/custom_palette)" false
: > "$RECORD"; printf '[Fonts]\nfixed="Sans,9"\n\n[Appearance]\nstyle=Fusion\ncustom_palette=false\n\n[Interface]\nx=1\n' > $conf
set_value qt6ct Appearance/custom_palette true
set_value qt6ct Appearance/color_scheme_path /a/b.conf
check "qt6ct, the user's own file: only our two values change" is "$(cat $conf)" '[Fonts]'$'\n''fixed="Sans,9"'$'\n\n''[Appearance]'$'\n''style=Fusion'$'\n''custom_palette=true'$'\n''color_scheme_path=/a/b.conf'$'\n\n''[Interface]'$'\n''x=1'

mkdir -p ~/.claude; echo '{"model": "x"}' > ~/.claude/settings.json
set_value claude theme custom:noctalia
check "claude: our value is added"                           is "$(value_get_claude theme)" custom:noctalia
check "claude: the user's other settings stay"               is "$(value_get_claude model)" x

echo "Noctalia's config file (specs: A feature is a folder)"
: > "$NOCTALIA_CONFIG"
at_first_login "noctalia msg templates-apply"
noctalia_add_custom_theme_template niri_background_template.kdl ~/.local/state/npndz_dotfiles/niri/background.kdl
noctalia_add_theme_template community fzf
noctalia_add_plugin kenn/keybind-cheatsheet
noctalia_add_theme_template builtin niri
noctalia_add_config niri.kdl
noctalia_add_plugin oldirtty/color_picker
at_first_login "noctalia msg greeter-sync"
check "tables are kept in one order whatever order they arrive in" is "$(grep '^\[' "$NOCTALIA_CONFIG" | tr '\n' ' ')" '[include] [plugins] [theme.templates] [theme.templates.user.niri_background] [hooks] '
check "a list keeps the order its values were added in"      is "$(grep -A3 '^enabled' "$NOCTALIA_CONFIG" | tr -d ' \n')" 'enabled=["kenn/keybind-cheatsheet","oldirtty/color_picker",]'
check "the hook entry is added once"                         is "$(grep -c first_login "$NOCTALIA_CONFIG")" 1
check "both commands are queued"                             is "$(wc -l < "$state/first_login")" 2
check "our template's result path is written with ~"         grep -qx 'output_path = "~/.local/state/npndz_dotfiles/niri/background.kdl"' "$NOCTALIA_CONFIG"
check "Noctalia accepts the file"                            noctalia config validate "$NOCTALIA_CONFIG"

echo
echo "$passed passed, $failed failed"
[ "$failed" -eq 0 ]
