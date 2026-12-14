# SatNOGS Android: GNU Radio 3.10 toolchain

Status: built 2026-12-14 on the main PC (amd64).

Base: https://github.com/analogdevicesinc/gnuradio-android,
branch `gnuradio-3.10-android-dockerfile` (commit 2d4651a).

Contents: GNU Radio 3.10, Python 3.8.10 (crossenv, numpy 1.17.6, PyQt5 5.15.7),
gr-flowgraph-runner, rtl-sdr, hackrf, libusb, gr-osmosdr, volk, Boost 1.76, libiio.
Ubuntu 20.04, NDK 23.1.7779620, API 28, arm64-v8a, Qt 5.15.2.

The project dates from 2022. Three changes were needed (`dockerfile.patch`):
1. openssl submodule: git.openssl.org no longer serves git, redirected to
   github.com/openssl/openssl.
2. pip constraints for build_venv: `cython<3`, `setuptools<=65.3.0`, `sip<6.7`,
   `pyqt-builder<1.14`.
3. Boost download: boostorg.jfrog.io is closed, replaced with archives.boost.io.

## Build
    git clone -b gnuradio-3.10-android-dockerfile https://github.com/analogdevicesinc/gnuradio-android.git gnuradio-android-3.10
    cd gnuradio-android-3.10
    git apply ~/fdroid/android/toolchain/dockerfile.patch
    cd docker
    sudo docker build -t analogdevices/gnuradio-android-3.10 .

The image stays local (not pushed to Docker Hub).
`Problems running latex/dvips` in the log is harmless (documentation only).
