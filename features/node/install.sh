bash_add_config
[ -d ~/.nvm ] || git clone -q https://github.com/nvm-sh/nvm.git ~/.nvm

# Switch that copy to nvm's latest release, as nvm's own instructions do: the
# newest commit that has a tag, and that tag.
newest=$(git -C ~/.nvm rev-list --tags --max-count=1)
release=$(git -C ~/.nvm describe --abbrev=0 --tags --match 'v[0-9]*' "$newest")
git -C ~/.nvm checkout -q "$release"

# nvm is a shell function, not a program: it has to be loaded before use.
. ~/.nvm/nvm.sh
nvm install --lts
nvm alias default "lts/*"
