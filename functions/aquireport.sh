aquireport() {
  if [ -z "$1" ]; then
    echo "port missing"
    return 1
  fi
  kill -9 $(lsof -t -i:"$1") 2>/dev/null
}
