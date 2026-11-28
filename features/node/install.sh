# Node through nvm. Run by install.sh, from this folder.
bash_add_config bash.sh
[ -d ~/.nvm ] || git clone -q https://github.com/nvm-sh/nvm.git ~/.nvm
git -C ~/.nvm checkout -q "$(git -C ~/.nvm describe --abbrev=0 --tags --match 'v[0-9]*' "$(git -C ~/.nvm rev-list --tags --max-count=1)")"
. ~/.nvm/nvm.sh
nvm install --lts
nvm alias default "lts/*"
