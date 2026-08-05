# run() {
#   local package_manager="bun"
#   local file_arg="$1"
#   local choice=""

#   # Handle direct file execution if a file argument is provided
#   if [ -n "$file_arg" ] && [ -f "$file_arg" ]; then
#     local file_ext="${file_arg##*.}"

#     # Run based on file extension
#     case "$file_ext" in
#       ts)
#         eval "ts-node $file_arg"
#         return 0
#         ;;
#       php)
#         eval "php -S localhost:9999 $file_arg"
#         return 0
#         ;;
#       go)
#         eval "go ./cmd/main.go $file_arg"
#         return 0
#         ;;
#       json)
#         # Set appropriate choice based on json file type
#         if [[ "$file_arg" == *"package.json" ]]; then
#           choice="p"
#         elif [[ "$file_arg" == *"composer.json" ]]; then
#           choice="c"
#         else
#           echo "Unsupported JSON file: $file_arg"
#           return 1
#         fi
#         ;;
#       js|cjs|mjs)
#         # Check for ecosystem config file
#         if [[ "$file_arg" == *"ecosystem.config."* ]]; then
#           choice="e"
#         else
#           # Handle as a regular JavaScript file
#           eval "node $file_arg"
#           return 0
#         fi
#         ;;
#       *)
#         echo "Unsupported file type: $file_ext"
#         return 1
#         ;;
#     esac
#   fi

#   # Determine which configuration to use if not already set
#   if [ -z "$choice" ]; then
#     # Check for ecosystem config files
#     local ecosystem_file=""
#     [ -f "ecosystem.config.js" ] && ecosystem_file="ecosystem.config.js"
#     [ -f "ecosystem.config.cjs" ] && ecosystem_file="ecosystem.config.cjs"
#     [ -f "ecosystem.config.mjs" ] && ecosystem_file="ecosystem.config.mjs"

#     if [ -n "$ecosystem_file" ]; then
#       if [ -f "package.json" ] || [ -f "composer.json" ] || [ -f ".turbo" ] || [ -f "turbo.json" ]; then
#         # Build options list for user selection
#   local -a menu_options
#   menu_options=()
#         [ -f "package.json" ] && menu_options+=("package.json (p)")
#         [ -f "composer.json" ] && menu_options+=("composer.json (c)")
#         ([ -f ".turbo" ] || [ -f "turbo.json" ]) && menu_options+=(".turbo/turbo.json (t)")
#         menu_options+=("$ecosystem_file (e)")

#         if command -v gum &>/dev/null; then
#           choice=$(gum choose "${menu_options[@]}")
#         else
#           echo "gum not installed; defaulting to ${menu_options[1]}"
#           choice="${menu_options[1]}"
#         fi
#     # Extract the letter inside parentheses, e.g. "package.json (p)" -> "p"
#     local _letter="${choice##*\(}"
#     _letter="${_letter%\)}"
#         if [ -n "$_letter" ] && [ "$_letter" != "$choice" ]; then
#           choice="$_letter"
#         else
#           choice=${choice:0:1}
#         fi
#       else
#         echo "$ecosystem_file is present. Do you want to run it? (y/n, default: y): "
#         if command -v gum &>/dev/null; then
#           choice=$(gum confirm && echo "e" || echo "n")
#         else
#           printf "[Y/n] "
#           local ans
#           read -r ans
#           if [ -z "$ans" ] || [[ "$ans" =~ ^[Yy]$ ]]; then
#             choice="e"
#           else
#             choice="n"
#           fi
#         fi
#       fi
#     elif [ -f "composer.json" ]; then
#       choice="c"
#     elif [ -f "package.json" ]; then
#       if [ -f ".turbo" ] || [ -f "turbo.json" ]; then
#         choice="t"
#       else
#         choice="p"
#       fi
#     elif [ -f ".turbo" ] || [ -f "turbo.json" ]; then
#       choice="t"
#     elif [ -f "Cargo.toml" ]; then
#       choice="r"
#     elif [ -f "go"]; then
#       choise="g"
#     else
#       echo "No supported configuration files found in the current directory."
#       return 1
#     fi
#   fi

#   # Execute based on the determined choice
#   case "$choice" in
#     p)
#       # Run package.json scripts
#       if [ -f "package.json" ]; then
#         for script in "dev" "start"; do
#           if [ "$(jq -r ".scripts.$script != null" package.json)" = "true" ]; then
#             eval "$package_manager $script"
#             return 0
#           fi
#         done
#       fi
#       return 1
#       ;;
#     e)
#       # Run ecosystem config
#       local ecosystem_file=""
#       [ -f "ecosystem.config.js" ] && ecosystem_file="ecosystem.config.js"
#       [ -f "ecosystem.config.cjs" ] && ecosystem_file="ecosystem.config.cjs"
#       [ -f "ecosystem.config.mjs" ] && ecosystem_file="ecosystem.config.mjs"
#       [ -n "$file_arg" ] && ecosystem_file="$file_arg"
#       eval "pm2 start $ecosystem_file"
#       ;;
#     t)
#       # Run turbo build
#       if [ -f ".turbo" ] || [ -f "turbo.json" ]; then
#         eval "turbo run build"
#         return 0
#       fi
#       return 1
#       ;;
#     c)
#       # Run PHP Composer projects
#       if [ -f "composer.json" ]; then
#         # Try scripts in priority order
#         for script in "serve" "start" "dev"; do
#           if [ "$(jq -r ".scripts.$script != null" composer.json)" = "true" ]; then
#             eval "composer $script"
#             return 0
#           fi
#         done

#         # Fallbacks if no scripts found
#         if [ -f "artisan" ]; then
#           eval "php artisan serve"
#         else
#           eval "php -S localhost:9999"
#         fi
#         return 0
#       fi
#       return 1
#       ;;
#     n)
#       echo "Skipping running ecosystem.config.js"
#       ;;
#     r)
#       eval "cargo run"
#       return 0
#       ;;
#     *)
#       echo "Invalid choice. Please select a valid option."
#       return 1
#       ;;
#   esac
# }

run() {
  local package_manager="bun"
  local file_arg="$1"
  local choice=""

  # Direct file execution
  if [ -n "$file_arg" ] && [ -f "$file_arg" ]; then
    local file_ext="${file_arg##*.}"

    case "$file_ext" in
      ts)
        eval "ts-node $file_arg"
        return 0
        ;;
      php)
        eval "php -S localhost:9999 $file_arg"
        return 0
        ;;
      go)
        eval "go run $file_arg"
        return 0
        ;;
      json)
        if [[ "$file_arg" == *"package.json" ]]; then
          choice="p"
        elif [[ "$file_arg" == *"composer.json" ]]; then
          choice="c"
        else
          echo "Unsupported JSON file: $file_arg"
          return 1
        fi
        ;;
      js|cjs|mjs)
        if [[ "$file_arg" == *"ecosystem.config."* ]]; then
          choice="e"
        else
          eval "node $file_arg"
          return 0
        fi
        ;;
      *)
        echo "Unsupported file type: $file_ext"
        return 1
        ;;
    esac
  fi

  # Auto-detect project type
  if [ -z "$choice" ]; then
    local ecosystem_file=""
    [ -f "ecosystem.config.js" ] && ecosystem_file="ecosystem.config.js"
    [ -f "ecosystem.config.cjs" ] && ecosystem_file="ecosystem.config.cjs"
    [ -f "ecosystem.config.mjs" ] && ecosystem_file="ecosystem.config.mjs"

    if [ -n "$ecosystem_file" ]; then
      if [ -f "package.json" ] || [ -f "composer.json" ] || [ -f ".turbo" ] || [ -f "turbo.json" ]; then
        local -a menu_options=()
        [ -f "package.json" ] && menu_options+=("package.json (p)")
        [ -f "composer.json" ] && menu_options+=("composer.json (c)")
        ([ -f ".turbo" ] || [ -f "turbo.json" ]) && menu_options+=(".turbo/turbo.json (t)")
        menu_options+=("$ecosystem_file (e)")

        if command -v gum &>/dev/null; then
          choice=$(gum choose "${menu_options[@]}")
        else
          choice="${menu_options[0]}"
        fi

        local _letter="${choice##*\(}"
        _letter="${_letter%\)}"
        [ -n "$_letter" ] && choice="$_letter" || choice="${choice:0:1}"
      else
        if command -v gum &>/dev/null; then
          gum confirm && choice="e" || choice="n"
        else
          choice="e"
        fi
      fi

    elif [ -f "composer.json" ]; then
      choice="c"

    elif [ -f "package.json" ]; then
      if [ -f ".turbo" ] || [ -f "turbo.json" ]; then
        choice="t"
      else
        choice="p"
      fi

    elif [ -f ".turbo" ] || [ -f "turbo.json" ]; then
      choice="t"

    elif [ -f "go.mod" ]; then
      if [ -f "main.go" ]; then
        choice="g_root"
      elif [ -d "cmd" ]; then
        choice="g_cmd_auto"
      else
        echo "Go module found but no entry point"
        return 1
      fi

    elif [ -f "Cargo.toml" ]; then
      choice="r"

    else
      echo "No supported configuration files found."
      return 1
    fi
  fi

  # Execute
  case "$choice" in
    p)
      for script in dev start; do
        if [ "$(jq -r ".scripts.$script != null" package.json)" = "true" ]; then
          eval "$package_manager $script"
          return 0
        fi
      done
      return 1
      ;;

    e)
      local ecosystem_file=""
      [ -f "ecosystem.config.js" ] && ecosystem_file="ecosystem.config.js"
      [ -f "ecosystem.config.cjs" ] && ecosystem_file="ecosystem.config.cjs"
      [ -f "ecosystem.config.mjs" ] && ecosystem_file="ecosystem.config.mjs"
      [ -n "$file_arg" ] && ecosystem_file="$file_arg"
      eval "pm2 start $ecosystem_file"
      return 0
      ;;

    t)
      eval "turbo run build"
      return 0
      ;;

    c)
      for script in serve start dev; do
        if [ "$(jq -r ".scripts.$script != null" composer.json)" = "true" ]; then
          eval "composer $script"
          return 0
        fi
      done

      if [ -f "artisan" ]; then
        eval "php artisan serve"
      else
        eval "php -S localhost:9999"
      fi
      return 0
      ;;

    g_root)
      eval "go run ./main.go"
      return 0
      ;;

    g_cmd_auto)
      local entry
      entry=$(find ./cmd -name main.go | head -n 1)
      if [ -n "$entry" ]; then
        eval "go run $entry"
        return 0
      else
        echo "No main.go found inside cmd/"
        return 1
      fi
      ;;

    r)
      eval "cargo run"
      return 0
      ;;

    n)
      echo "Skipping ecosystem"
      return 0
      ;;

    *)
      echo "Invalid choice"
      return 1
      ;;
  esac
}
