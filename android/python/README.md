# SatNOGS Android: Python 3.11 (stage 2b)

Status: built 2026-12-14 on the main PC (amd64), image `satnogs-android-py311:local` (local only).

satnogs-client 2.2 needs Python 3.11 or newer; the toolchain has Python 3.8.
`build_python311.sh` runs on top of the SDR image (`android/sdr`). It adds Python 3.11
for Android and rebuilds GNU Radio with Python 3.11 bindings.

| Component | Docker image | Android |
|---|---|---|
| Python | 3.11 (Debian 12) | 3.11.17 (Chaquopy target 3.11.17-0, arm64-v8a) |
| numpy | 1.26.4 | 1.26.4 (build machine only, headers for GNU Radio) |
| GNU Radio | 3.10.5.1 | 3.10.3 (ADI Android fork) |

Android Python: Chaquopy (MIT) from Maven Central (com.chaquo.python:target). Its headers
and libpython3.11.so go into the toolchain prefix. The build machine gets the same Python
version (3.11.17, python.org source) for CMake, pybind11 and the numpy headers.

## Android changes made by build_python311.sh
- GNU Radio links libpython3.11.so directly; ADI's `-lpython3` (Python 3.8) is not used.
- Python modules use the plain `.so` extension and go to lib/python3.11/site-packages.
- gr-qtgui off: it needs PyQt5, built only for Python 3.8 here; a headless station does not use it.
- gr-audio and gr-dtv stay off, as in the toolchain build.
- GNU Radio libraries in the prefix are replaced by this build (stage 2 Python 3.8 modules unused).

## Still different from Docker / open
- gr-qtgui, gr-audio and gr-dtv are not built.
- numpy, h5py, matplotlib for the device: Android wheels still to build (stage 4).
- Not yet run on an Android device.

## Build
    cd android/python
    sudo docker build -t satnogs-android-py311:local .

## Check (lists linked libraries only)
    sudo docker run --rm -w /home/analog/src/gnuradio-android/build_aarch64-linux-android_api28_ndk23_Debug/out satnogs-android-py311:local readelf -d lib/libgnuradio-runtime.so lib/python3.11/site-packages/gnuradio/gr/gr_python.so | grep -E "File|python"

Expected: both files need only libpython3.11.so.
