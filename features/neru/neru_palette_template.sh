# Neru's colors, from the active Noctalia palette. Noctalia renders this
# template to ~/.local/state/npndz_dotfiles/neru/palette.sh on every palette
# change and then runs the result. Edit the template, not the generated file.
#
# Neru reads no color file of ours, so the colors are handed to it with
# "neru config set". Neru keeps them in ~/.config/neru/config.override.toml,
# beside any other setting made that way, and leaves config.toml alone.
neru=~/.local/bin/neru

# Neru takes a setting only while it runs. At login Noctalia may get here
# before Neru has started, so wait for it, and give up after half a minute.
seconds_waited=0
until "$neru" status >/dev/null 2>&1; do
    [ "$seconds_waited" -ge 30 ] && exit 0
    sleep 1
    seconds_waited=$((seconds_waited + 1))
done

# Neru has a dark and a light set and picks one by itself. Both get the
# active palette, so its pick does not matter: Noctalia runs this again when
# it switches between dark and light.
#
# This is the one place where a palette color is given to Neru. On the left
# is Neru's name for a color. Every color it draws is worked out from these
# five.
for variant in dark light; do
    # The fill behind a label.
    "$neru" config set --no-reload "theme.$variant.surface"       '{{colors.surface.default.hex}}'
    # A label's letters.
    "$neru" config set --no-reload "theme.$variant.text"          '{{colors.on_surface.default.hex}}'
    # Borders, and the lines and letters of the quarters.
    "$neru" config set --no-reload "theme.$variant.accent"        '{{colors.primary.default.hex}}'
    # The letters of a label typed so far, and the tint over the quarters.
    "$neru" config set --no-reload "theme.$variant.accent_alt"    '{{colors.secondary.default.hex}}'
    # Text drawn on that second accent.
    "$neru" config set --no-reload "theme.$variant.on_accent_alt" '{{colors.on_secondary.default.hex}}'
done >/dev/null

"$neru" config reload >/dev/null
