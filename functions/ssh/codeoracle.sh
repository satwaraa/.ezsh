# alias oraclecode="code --folder-uri 'vscode-remote://ssh-remote+neo@oracle/home/neo/docker'"
codeoracle() {
    base_dir="/home/codex/mount"
    if [ -n "$1" ]; then
        base_dir="$1"
    fi
    code --folder-uri "vscode-remote://ssh-remote+codex@satwaraa${base_dir}"
}
