# Node through nvm. Run by install.sh, from this folder.
bash_add_config

# Fetch nvm, unless it is there already. (-d: the folder exists.)
[ -d ~/.nvm ] || git clone -q https://github.com/nvm-sh/nvm.git ~/.nvm

# Switch that copy to nvm's latest release, as nvm's own instructions do.
# Read from the inside out: rev-list finds the newest tagged commit, describe
# gives that commit's tag (a version such as v0.41.0), and checkout switches to it.
git -C ~/.nvm checkout -q "$(git -C ~/.nvm describe --abbrev=0 --tags --match 'v[0-9]*' "$(git -C ~/.nvm rev-list --tags --max-count=1)")"

# Load nvm into this script, so the next two lines can use it.
. ~/.nvm/nvm.sh
nvm install --lts
nvm alias default "lts/*"
