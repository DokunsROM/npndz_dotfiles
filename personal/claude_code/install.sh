nvim_add_config
noctalia_add_theme_template community claude-code

# Unless Claude Code is already installed, download Anthropic's install script
# and run it. Two steps, not "curl | bash": a download that fails is then
# reported, and a script cut short is never run.
if ! command -v claude >/dev/null; then
    curl -fsSL -o /tmp/claude_install.sh https://claude.ai/install.sh
    bash /tmp/claude_install.sh
fi

# The theme is not set here: Claude Code asks for it at its first start, and
# Noctalia's is in that list.
tell_user "Claude Code: run claude, choose the Noctalia theme, and sign in."
