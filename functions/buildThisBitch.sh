buildThisBitch() {
    if [ -z "$1" ]; then
        echo "No profile given. Example: buildThisBitch development"
        return 1
    else
        echo "Using profile: $1"
    fi
    rm -rf ~/eas_tmp ~/eas_work ~/eas_cache
    mkdir -p ~/eas_tmp ~/eas_work ~/eas_cache

    TMPDIR=~/eas_tmp \
    TMP=~/eas_tmp \
    TEMP=~/eas_tmp \
    EAS_LOCAL_BUILD_WORKING_DIR=~/eas_work \
    EAS_LOCAL_BUILD_CACHE_DIR=~/eas_cache \
    eas build --platform android --profile "$1" --local
}
