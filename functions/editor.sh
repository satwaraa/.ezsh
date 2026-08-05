c(){
    z "$@" && code .
}

ce() {
    output=$(z "$@" 2>&1)
    rw_status=$?

    if (( rw_status == 0 )); then
       z "$@" &&  code . && exit
    elif [[ "$output" == *"already in the only match"* ]]; then
        code . && exit
    else
        echo "No Matching directory found"
    fi
}


nv(){
    output=$(z "$@" 2>&1)
    rw_status=$?

    if (( rw_status == 0 )); then
        z "$@" && nvim .
    elif [[ "$output" == *"already in the only match"* ]]; then
        nvim .
    else
        echo "No Matching directory found"
    fi
}
