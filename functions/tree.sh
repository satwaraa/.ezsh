lt() {
  local nofiles=false
  local ignores=('node_modules' '.git' 'dist' 'build' '__pycache__' '.venv')
  local collecting_ignores=false

  for arg in "$@"; do
    if $collecting_ignores; then
      if [[ "$arg" == \{* ]]; then
        local cleaned="${arg#\{}"
        cleaned="${cleaned%\}}"
        IFS=',' read -rA arr <<< "$cleaned"
        ignores+=("${arr[@]}")
      else
        ignores+=("$arg")
      fi
      continue
    fi

    case "$arg" in
      nofiles|--nofiles)
        nofiles=true
        ;;
      --ignore)
        collecting_ignores=true
        ;;
    esac
  done

  local ignore_pattern
  ignore_pattern=$(printf "%s|" "${ignores[@]}")
  ignore_pattern="${ignore_pattern%|}"

  if $nofiles; then
    exa -T -D -I "$ignore_pattern"
  else
    exa -T -I "$ignore_pattern"
  fi
}
