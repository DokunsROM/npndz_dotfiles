# Node through nvm. Run by install.sh, from this folder.
bash_add_config

# Fetch nvm, unless it is there already. (-d: the folder exists.)
[ -d ~/.nvm ] || git clone -q https://github.com/nvm-sh/nvm.git ~/.nvm

# Switch that copy to nvm's latest release, as nvm's own instructions do:
# find the newest commit that has a tag, get its tag (a version such as
# v0.41.0), and switch to it. (git -C ~/.nvm runs git in that folder.)
newest=$(git -C ~/.nvm rev-list --tags --max-count=1)
release=$(git -C ~/.nvm describe --abbrev=0 --tags --match 'v[0-9]*' "$newest")
git -C ~/.nvm checkout -q "$release"

# Load nvm into this script, so the next two lines can use it.
. ~/.nvm/nvm.sh
nvm install --lts
nvm alias default "lts/*"
