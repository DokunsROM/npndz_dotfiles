# The script that hands Neru its colors. Created empty if it is not there;
# Noctalia fills it in at first login, from the template declared below.
mkdir -p "$STATE/neru"
touch "$STATE/neru/palette.sh"

# Neru reads one config file and cannot import a second, so ours is copied
# in only where there is none yet. With no file at all, Neru shows a notice
# about it every time it starts.
mkdir -p ~/.config/neru
[ -e ~/.config/neru/config.toml ] || cp neru.toml ~/.config/neru/config.toml
niri_add_config

# Noctalia runs the script it has just written, in the background: the script
# waits for Neru, and Noctalia is not to wait with it.
noctalia_add_custom_theme_template neru_palette_template.sh "$STATE/neru/palette.sh" "sh $(home_as '~' "$STATE/neru/palette.sh") >/dev/null 2>&1 &"

# The libraries and fonts Neru's own guide lists for Fedora.
sudo dnf install -y tesseract-libs tesseract-langpack-eng libei pipewire-libs cairo libxkbcommon libX11 libXtst libXrandr libXrender libXext libXfixes dejavu-sans-fonts dejavu-serif-fonts dejavu-sans-mono-fonts

# Neru's build looks for the text-reading library under the name Ubuntu gives
# it. Fedora 45 names it libtesseract.so.5.5, so the first name is made a link
# to the second: the fix Neru's guide gives.
sudo ln -sf libtesseract.so.5.5 /usr/lib64/libtesseract.so.5

# Fedora has no package for Neru, so the project's own build goes into
# ~/.local/bin. This is the build for Intel and AMD processors.
mkdir -p ~/.local/bin
curl -fsSL -o /tmp/neru.zip https://github.com/y3owk1n/neru/releases/latest/download/neru-linux-amd64.zip
unzip -q -o -j /tmp/neru.zip bin/neru -d ~/.local/bin
chmod +x ~/.local/bin/neru

# Left out on purpose: Neru's guide also has the user join the "input" group
# and opens /dev/uinput to it, so that Neru can bind keys by itself. That group
# lets every program the user runs read every key typed. The keys are niri
# binds instead, which need neither.
