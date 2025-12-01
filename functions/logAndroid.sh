logAndroid(){
    adb logcat -c && adb logcat '*:S' ReactNative:V ReactNativeJS:V
}
