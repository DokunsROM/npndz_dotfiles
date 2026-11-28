# Claude Code. Run by install.sh, from this folder.
nvim_add_config
noctalia_add_theme_template community claude-code

# Unless Claude Code is already installed, download Anthropic's install script and run it.
command -v claude >/dev/null || curl -fsSL https://claude.ai/install.sh | bash
set_value claude theme "custom:noctalia"
tell_user "Claude Code: run claude and sign in."
