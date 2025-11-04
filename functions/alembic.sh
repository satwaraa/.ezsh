revision(){
    local message="$1"
    alembic revision --autogenerate -m "$message" && alembic upgrade head

}
upgrade_head(){
    alembic upgrade head
}
