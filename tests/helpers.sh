#!/bin/bash
# Checks the shared helpers against the rules in docs/specs.md, in a throwaway
# home folder. Nothing outside that folder is touched and nothing needs sudo.
#
#   tests/helpers.sh
here=$(dirname "$(dirname "$(readlink -f "$0")")")
export HOME=$(mktemp -d)
trap 'rm -rf "$HOME"' EXIT
unset XDG_CONFIG_HOME XDG_STATE_HOME
source "$here/paths.sh"
state=$STATE
mkdir -p ~/.local/share
ln -s "$here" "$REPO"
for helper_file in "$here"/utils/*.sh; do source "$helper_file"; done
start_configs
touch "$RECORD"
cd "$here/features/niri"

source "$here/tests/check.sh"
imports_noted() { grep -c "^import  *$1 " "$RECORD"; }

echo "The user's config and the one import (specs: The installer's records, and the user's existing config)"
import='include "~/.local/state/npndz_dotfiles/niri/config.kdl"'
niri_add_import
check "no file: created with the one import line"            is "$(cat ~/.config/niri/config.kdl)" "$import"
check "no file: noted in the record"                         is "$(imports_noted niri)" 1
niri_add_import
check "file with the import: nothing changes"                is "$(cat ~/.config/niri/config.kdl)" "$import"
check "file with the import: not noted twice"                is "$(imports_noted niri)" 1
echo 'binds { }' > ~/.config/niri/config.kdl
niri_add_import
check "import removed, record says we added it: stays out"   is "$(cat ~/.config/niri/config.kdl)" 'binds { }'
: > "$RECORD"
niri_add_import
check "own config, no record: import goes first"             is "$(cat ~/.config/niri/config.kdl)" "$import"$'\n''binds { }'
check "own config, no record: noted"                         is "$(imports_noted niri)" 1
rm ~/.config/niri/config.kdl
niri_add_import
check "file deleted, record says we added it: created again" is "$(cat ~/.config/niri/config.kdl)" "$import"

# a write that fails is not noted, so it is tried again and not taken for an opt-out
: > "$RECORD"; rm ~/.config/niri/config.kdl; mkdir ~/.config/niri/config.kdl
niri_add_import 2>/dev/null
check "the write failed: nothing is noted"                   is "$(imports_noted niri)" 0
rmdir ~/.config/niri/config.kdl
niri_add_import
check "the next install adds it"                             is "$(cat ~/.config/niri/config.kdl)" "$import"
check "and notes it"                                         is "$(imports_noted niri)" 1

mkdir -p ~/.config/kitty; echo 'font_size 12' > ~/.config/kitty/kitty.conf
kitty_add_import
check "kitty: import goes first, the user's line stays"      is "$(cat ~/.config/kitty/kitty.conf)" 'include ${HOME}/.local/state/npndz_dotfiles/kitty/config.conf'$'\n''font_size 12'

printf 'alias x=y\n' > ~/.bashrc
bash_add_import
check "bash: import goes at the end"                         is "$(tail -1 ~/.bashrc)" '. "$HOME/.local/state/npndz_dotfiles/bash/config.sh"'
check "bash: the user's line stays"                          is "$(head -1 ~/.bashrc)" 'alias x=y'
# No newline at the end of the file
: > "$RECORD"; printf 'alias x=y' > ~/.bashrc
bash_add_import
check "bash, no final newline: the user's last line is intact" is "$(head -1 ~/.bashrc)" 'alias x=y'
check "bash, no final newline: ours is a line of its own"    is "$(sed -n 2p ~/.bashrc)" '. "$HOME/.local/state/npndz_dotfiles/bash/config.sh"'
: > "$RECORD"; : > ~/.bashrc
bash_add_import
check "bash, empty file: ours is the first line"             is "$(cat ~/.bashrc)" '. "$HOME/.local/state/npndz_dotfiles/bash/config.sh"'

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
toml_ok() { python3 -c 'import tomllib, sys; tomllib.load(open(sys.argv[1], "rb"))' "$1"; }
includes() { python3 -c 'import tomllib, sys; print(" ".join(tomllib.load(open(sys.argv[1], "rb"))["include"]["files"]))' "$1"; }
mine=~/.config/noctalia/config.toml

# The key is indented
: > "$RECORD"; printf '[include]\n  files = [ "mine.toml" ]\n' > $mine
noctalia_add_import
check "noctalia, indented list: still valid TOML"            toml_ok $mine
check "noctalia, indented list: ours joins it"               is "$(includes $mine)" "~/.local/state/npndz_dotfiles/noctalia/config.toml mine.toml"

# Another table has a files key
: > "$RECORD"; printf '[other]\nfiles = [ "x" ]\n\n[include]\nfiles = [ "mine.toml" ]\n' > $mine
noctalia_add_import
check "noctalia, a files key in another table: that one is untouched" is "$(sed -n 2p $mine)" 'files = [ "x" ]'
check "noctalia, a files key in another table: ours is in [include]" is "$(includes $mine)" "~/.local/state/npndz_dotfiles/noctalia/config.toml mine.toml"

# A list over several lines
: > "$RECORD"; printf '[include]\nfiles = [\n    "mine.toml",\n]\n' > $mine
noctalia_add_import
check "noctalia, a list over several lines: ours joins it"   is "$(includes $mine)" "~/.local/state/npndz_dotfiles/noctalia/config.toml mine.toml"

for form in 'include = { files = [ "mine.toml" ] }' 'include.files = [ "mine.toml" ]'; do
    : > "$RECORD"; rm -f "$state/next_steps"; echo "$form" > $mine
    noctalia_add_import
    check "noctalia, includes on one line: left alone"       is "$(cat $mine)" "$form"
    check "noctalia, includes on one line: not noted"        is "$(imports_noted noctalia)" 0
    check "noctalia, includes on one line: they are told"    grep -q 'Noctalia: your' "$state/next_steps"
done

# Their file is a link
: > "$RECORD"; printf '[include]\nfiles = [ "mine.toml" ]\n' > ~/real_noctalia.toml; ln -sf ~/real_noctalia.toml $mine
noctalia_add_import
check "noctalia, the config is a link: it is still a link"   test -L $mine
check "noctalia, the config is a link: the real file got it" is "$(includes ~/real_noctalia.toml)" "~/.local/state/npndz_dotfiles/noctalia/config.toml mine.toml"
rm $mine ~/real_noctalia.toml

: > "$RECORD"; mkdir -p ~/.config/nvim; echo '-- mine' > ~/.config/nvim/init.lua
nvim_add_import
check "nvim, the user's own init.lua: left alone"            is "$(cat ~/.config/nvim/init.lua)" '-- mine'
check "nvim, the user's own init.lua: not noted"             is "$(imports_noted nvim)" 0
check "nvim, the user's own init.lua: they are told"         grep -q 'Neovim: you already have your own' "$state/next_steps"
rm ~/.config/nvim/init.lua; rm -f "$state/next_steps"; echo '" mine' > ~/.config/nvim/init.vim
nvim_add_import
check "nvim, the user's own init.vim: no init.lua is made"   test ! -e ~/.config/nvim/init.lua
check "nvim, the user's own init.vim: they are told"         grep -q 'init.vim' "$state/next_steps"
rm ~/.config/nvim/init.vim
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

# a write that fails is not noted
# A made-up program whose file can never be written.
value_get_stuck() { :; }
value_set_stuck() { return 1; }
: > "$RECORD"
set_value stuck colour red 2>/dev/null
check "a write that fails: nothing is noted"                 is "$(grep -c stuck "$RECORD")" 0

echo "The record's own helpers"
: > "$RECORD"
record_add import niri '~/.config/niri/config.kdl'
record_add value qt6ct 'Appearance/color_scheme_path  /a path/with spaces.conf'
record_add value qt6ct 'Appearance/custom_palette  true'
record_add once chromium default_browser
check "the lines are written in the layout the specs show"   is "$(cat "$RECORD")" 'import  niri      ~/.config/niri/config.kdl
value   qt6ct     Appearance/color_scheme_path  /a path/with spaces.conf
value   qt6ct     Appearance/custom_palette  true
once    chromium  default_browser'
check "recorded: a line that is there"                       recorded once chromium default_browser
check "recorded: by kind and program alone"                  recorded import niri
check "recorded: not a program whose name only starts the same" fails recorded import nir
check "recorded: not a setting whose name only starts the same" fails recorded value qt6ct Appearance/custom
check "record_value: the value, spaces and all"              is "$(record_value qt6ct Appearance/color_scheme_path)" '/a path/with spaces.conf'
record_forget value qt6ct Appearance/custom_palette
check "record_forget: that line is gone"                     fails recorded value qt6ct Appearance/custom_palette
check "record_forget: the others stay"                       is "$(wc -l < "$RECORD")" 3

echo "Where things live (paths.sh)"
check "install.sh and paths.sh name the same repo folder"    is "$(grep -m1 '^REPO=' "$here/install.sh")" "$(grep -m1 -o '^REPO=[^ ]*' "$here/paths.sh")"
# Config files cannot read paths.sh, so they spell the two folders out. If
# either is ever changed in paths.sh, this says so, and these are the files to change:
#   grep -rl 'npndz_dotfiles' features docs/specs.md
check "the paths spelled out in config files still match"    is "$REPO $STATE" "$HOME/.local/share/npndz_dotfiles $HOME/.local/state/npndz_dotfiles"

echo "The config files during an install (utils/configs.sh)"
echo 'include "old"' > "$NIRI_CONFIG"
start_configs
niri_add_config
check "the one in use is untouched while the new one is built" is "$(cat "$NIRI_CONFIG")" 'include "old"'
check "the helper wrote to the new one"                      grep -q 'features/niri/niri.kdl' "$(new_config "$NIRI_CONFIG")"
finish_configs
check "at the end the new one is in place"                   grep -q 'features/niri/niri.kdl' "$NIRI_CONFIG"
check "and nothing of the old one is left"                   fails grep -q old "$NIRI_CONFIG"
check "no .new file is left behind"                          is "$(ls "$STATE"/*/*.new.* 2>/dev/null)" ""

rm -f "$BASH_CONFIG"
before=$(cat "$NIRI_CONFIG")
start_configs
check "a first install: a config that does not exist yet is put in place" test -e "$BASH_CONFIG"
check "and it is empty"                                      is "$(cat "$BASH_CONFIG")" ""
check "one that is in use is left as it was"                 is "$(cat "$NIRI_CONFIG")" "$before"
check "the import in the user's file then has a file to read" bash -c ". \"$BASH_CONFIG\""

echo "A helper called wrongly says so, and changes nothing"
: > "$(new_config "$NOCTALIA_CONFIG")"; rm -f "$FIRST_LOGIN" "$NEXT_STEPS"; : > "$RECORD"
check "a misspelt kind of template is refused"               fails noctalia_add_theme_template buildin qt
check "a template with no name is refused"                   fails noctalia_add_theme_template builtin
check "a plugin with no name is refused"                     fails noctalia_add_plugin
check "our template without a file to write is refused"      fails noctalia_add_custom_theme_template niri_background_template.kdl
check "an empty first-login command is refused"              fails at_first_login
check "an empty step for the user is refused"                fails tell_user
check "a value for a program we do not know is refused"      fails set_value kitty font_size 12
check "a config file the feature does not have is refused"   fails niri_add_config no_such_file.kdl
check "nothing was written by any of them"                   is "$(cat "$(new_config "$NOCTALIA_CONFIG")" "$RECORD" "$FIRST_LOGIN" "$NEXT_STEPS" 2>/dev/null)" ""

echo "Noctalia's config file (specs: A feature is a folder)"
: > "$(new_config "$NOCTALIA_CONFIG")"
at_first_login "noctalia msg templates-apply"
noctalia_add_custom_theme_template niri_background_template.kdl ~/.local/state/npndz_dotfiles/niri/background.kdl
noctalia_add_theme_template community fzf
noctalia_add_plugin kenn/keybind-cheatsheet
noctalia_add_theme_template builtin niri
noctalia_add_config niri.kdl
noctalia_add_plugin oldirtty/color_picker
at_first_login "noctalia msg greeter-sync"
check "tables are kept in one order whatever order they arrive in" is "$(grep '^\[' "$(new_config "$NOCTALIA_CONFIG")" | tr '\n' ' ')" '[include] [plugins] [theme.templates] [theme.templates.user.niri_background] [hooks] '
check "a list keeps the order its values were added in"      is "$(grep -A3 '^enabled' "$(new_config "$NOCTALIA_CONFIG")" | tr -d ' \n')" 'enabled=["kenn/keybind-cheatsheet","oldirtty/color_picker",]'
check "the hook entry is added once"                         is "$(grep -c first_login "$(new_config "$NOCTALIA_CONFIG")")" 1
check "both commands are queued"                             is "$(wc -l < "$state/first_login")" 2
check "our template's result path is written with ~"         grep -qx 'output_path = "~/.local/state/npndz_dotfiles/niri/background.kdl"' "$(new_config "$NOCTALIA_CONFIG")"
check "Noctalia accepts the file"                            noctalia config validate "$(new_config "$NOCTALIA_CONFIG")"

echo "A feature's files are found from the folder its script runs in (specs: A feature is a folder)"
start_configs
cd "$here/features/niri"
check "a file in a features/ folder gets that folder's path" is "$(feature_file niri.kdl)" '~/.local/share/npndz_dotfiles/features/niri/niri.kdl'
cd "$here/personal/chromium"
check "so does a file in a folder anywhere else in the repo" is "$(feature_file niri.kdl)" '~/.local/share/npndz_dotfiles/personal/chromium/niri.kdl'
niri_add_config
check "and that is the path a helper writes into the config" is "$(cat "$(new_config "$NIRI_CONFIG")")" 'include "~/.local/share/npndz_dotfiles/personal/chromium/niri.kdl"'
cd "$REPO/personal/chromium"
check "run from the installed copy, the answer is the same"  is "$(feature_file niri.kdl)" '~/.local/share/npndz_dotfiles/personal/chromium/niri.kdl'

start_configs
cd "$here/features/screenshots"
niri_add_config niri.kdl niri.kdl
check "a helper given several files adds each of them"       is "$(grep -c 'features/screenshots/niri.kdl' "$(new_config "$NIRI_CONFIG")")" 2
start_configs
check "and stops at one the feature does not have"           fails niri_add_config niri.kdl no_such_file.kdl
noctalia_add_config noctalia.toml noctalia.toml
check "Noctalia's import list takes several too"             is "$(grep -c 'features/screenshots/noctalia.toml' "$(new_config "$NOCTALIA_CONFIG")")" 2

echo "The manifest"
missing=$(grep -v -E '^[[:space:]]*(#|$)' "$here/manifest" | while read -r folder; do [ -f "$here/$folder/install.sh" ] || echo "$folder"; done)
check "every line names a folder with an install.sh"          is "$missing" ""
unlisted=$(cd "$here" && ls -d features/*/ personal/*/ | sed 's|/$||' | grep -v -x -F -f <(grep -v -E '^[[:space:]]*(#|$)' manifest))
check "every folder with a script is in it, or commented out"  is "$unlisted" ""

summary
