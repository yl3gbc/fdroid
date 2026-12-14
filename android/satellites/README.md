# SatNOGS Android: gr-satellites (stage 3a)

Status: built 2026-12-14 on the main PC (amd64), image `satnogs-android-satellites:local` (local only).

`build_satellites.sh` runs on top of the Python 3.11 image (`android/python`). It builds
gr-satellites main at ce0571b (2026-11-28) with Python 3.11 bindings. The gr-satellites
add-on of `yl3gbc/satnogs-client:addons` builds main too, over Debian's 5.9.0.

| Component | Docker image | Android |
|---|---|---|
| gr-satellites | main (add-on, `/usr/local`) | main ce0571b |
| Build type | Release | Debug (as the toolchain) |

## Android build
- Default CMake options as in the add-on, plus the toolchain, Boost and Python 3.11 settings of 2b.
- ENABLE_DOXYGEN and ENABLE_TESTING off (documentation and tests only).
- The 34 pybind11 binding files match their headers: no binding regeneration needed.

## Still different from Docker / open
- Debug build instead of Release.
- `import satellites` needs construct, requests, websocket-client, PyYAML, pyzmq and numpy:
  Android wheels still to build (stage 4).
- Not yet run on an Android device.

## Build
    cd android/satellites
    sudo docker build -t satnogs-android-satellites:local .

## Check (lists linked libraries only)
    sudo docker run --rm -w /home/analog/src/gnuradio-android/build_aarch64-linux-android_api28_ndk23_Debug/out satnogs-android-satellites:local readelf -d lib/libgnuradio-satellites.so lib/python3.11/site-packages/satellites/satellites_python.so | grep -E "File|python"

Expected: both files need only libpython3.11.so.
