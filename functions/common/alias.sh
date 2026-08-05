# navigation
alias ..="cd .."
alias ...="cd ../.."
alias ....="cd ../../.."
alias h="history"
alias j="jobs -l"
alias reload="source ~/.zshrc"

# listing
alias l="exa --icons"
alias la="exa -la --icons"
alias ll="exa -lh --icons --git"
alias ls="exa --group-directories-first --icons"

# python
alias python="python3"
alias pyvenv="uv venv && source .venv/bin/activate"
alias activate="source .venv/bin/activate"
alias pyreq="uv pip install -r requirements.txt"
alias upyreq="uv pip list --no-preview --format freeze > requirements.txt"
alias p="pyvenv && pyreq && python"

# javascript / tooling
alias prisma="bunx prisma"
alias prismaup="bunx prisma generate && bunx prisma db push --accept-data-loss"
alias expo="bunx expo"
# alias pkill="pm2 kill"
alias t="bunx ts-node"
alias ts="bunx tsx"
alias tree="tree --gitignore"
alias nx="pnpm nx"
alias coder="code-remote"
alias ws="cd ~/Workspace"
alias rcp="rsync -avhztP"
alias balatro="~/Library/Application\ Support/Steam/steamapps/common/balatro/run_lovely.sh"
alias icode="code-insiders"

# git - daily usage
alias g="git"
alias ga="git add"
alias gaa="git add --all"
alias gap="git add --patch"
alias gb="git branch"
alias gba="git branch -a"
alias gbd="git branch -d"
alias gc="git commit"
alias gca="git commit --amend"
alias gcan="git commit --amend --no-edit"
alias gcmmsg="git commit -m"
alias gcl="git clone"
alias gco="git checkout"
alias gcb="git checkout -b"
alias gd="git diff"
alias gds="git diff --staged"
alias gf="git fetch"
alias gfa="git fetch --all --prune"
alias gl="git pull"
alias glog="git log --oneline --decorate --graph"
alias glola="git log --graph --pretty=format:'%C(yellow)%h%Creset %C(cyan)%ad%Creset %C(auto)%d%Creset %s %C(green)(%an)%Creset' --date=short --all"
alias gp="git push"
alias gpf="git push --force-with-lease"
alias gpl="git pull --rebase"
alias grv="git remote -v"
alias grs="git restore"
alias grss="git restore --staged"
alias gs="git status --short --branch"
alias gsh="git show --stat"
alias gst="git stash"
alias gstp="git stash pop"
alias gstl="git stash list"
alias gsw="git switch"
alias gswc="git switch -c"
alias gtags="git tag --sort=-version:refname"

# git - advanced but safe
alias gunstage="git restore --staged"
alias gignored="git ls-files -ci --exclude-standard"
alias guntracked="git ls-files --others --exclude-standard"
alias gwip="git add --all && git commit -m 'wip'"
alias gunwip="git log -1 --format=%s | grep -qx 'wip' && git reset --soft HEAD~1"

# docker
alias dps="docker ps"
alias dpa="docker ps -a"
alias dcd="docker compose down"
alias dcud="docker compose up -d"
alias dcubd="docker compose up --build -d"
alias dimgs="docker images"
alias dsts="docker stats"



#storage sense
alias storageSense="sudo du -xh --max-depth=2 . | sort -hr | head -n 10"


#navigations.

alias .2="../../"
alias .3="../../../"
alias .4="../../../../"
alias .5="../../../../../"
