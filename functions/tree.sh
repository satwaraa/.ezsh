lt() {
  local nofiles=false
  local dotfiles=false
  local ignores=('node_modules' '.git' 'dist' 'build' '__pycache__' '.venv', 'vendor')
  local collecting_ignores=false
  local help_msg="Usage: lt [options]

Show the current directory as a tree using exa.

Options:
  nofiles, --nofiles          Show directories only
  all, --all                  Include hidden files and directories
  dotfiles, --dotfiles        Include hidden files and directories
  --ignore <name ...>         Add ignore patterns
  --ignore {a,b,c}            Add multiple ignore patterns at once
  -h, --help                  Show this help message

Examples:
  lt
  lt --nofiles
  lt --all --ignore coverage
  lt --ignore {coverage,tmp,cache}

Default ignores:
  node_modules .git dist build __pycache__ .venv vendor"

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
      -h|--help)
        echo "$help_msg"
        return 0
        ;;
      nofiles|--nofiles)
        nofiles=true
        ;;
      all|--all|dotfiles|--dotfiles)
        dotfiles=true
        ;;
      --ignore)
        collecting_ignores=true
        ;;
    esac
  done

  local ignore_pattern
  ignore_pattern=$(printf "%s|" "${ignores[@]}")
  ignore_pattern="${ignore_pattern%|}"

  local exa_args=(-T -I "$ignore_pattern")
  if $nofiles; then
    exa_args+=(-D)
  fi
  if $dotfiles; then
    exa_args+=(-a)
  fi

  exa "${exa_args[@]}"
}
