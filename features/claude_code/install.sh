# Claude Code. Run by install.sh, from this folder.
nvim_add_config nvim.lua
noctalia_add_template community claude-code
command -v claude >/dev/null || curl -fsSL https://claude.ai/install.sh | bash
set_value claude theme "custom:noctalia"
tell_user "Claude Code: run claude and sign in."
