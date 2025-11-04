# Ensure any alias named "pins" doesn't interfere with the function definition
unalias pins 2>/dev/null || true

pins(){
    uv pip install $1
    uv pip list --no-preview --format freeze > requirements.txt
}
