#!/bin/bash
# SatNOGS Android, stage 3a: gr-satellites main ce0571b (the gr-satellites add-on of
# yl3gbc/satnogs-client:addons builds main), with Python 3.11 bindings as GNU Radio.
set -xe
W=/home/analog/src/py311
S=/home/analog/src/satellites
mkdir -p $S
cd $S
git clone https://github.com/daniestevez/gr-satellites.git
cd gr-satellites
git checkout ce0571b
# Android toolchain environment and the build-machine Python 3.11 from stage 2b.
cd /home/analog/src/gnuradio-android
source ./android_toolchain.sh
P=$DEV_PREFIX
export PATH=$W/venv/bin:$PATH
export BUILDDIR=build
cd $S/gr-satellites
$GR4A_SCRIPT_DIR/android_cmake.sh "-DCMAKE_FIND_ROOT_PATH=$QT_INSTALL_PREFIX;$P" \
    -DCMAKE_CROSSCOMPILING=ON -DBOOST_ROOT=$P \
    -DBoost_COMPILER=-clang -DBoost_USE_STATIC_LIBS=ON -DBoost_ARCHITECTURE=-a32 \
    -DGnuradio_DIR=$P/lib/cmake/gnuradio \
    -DPYTHON_EXECUTABLE=$W/venv/bin/python3 \
    -DPYTHON_INCLUDE_DIR=$P/include/python3.11 -DPYTHON_LIBRARY=$P/lib/libpython3.11.so \
    -DPYTHON_MODULE_EXTENSION=.so -DGR_PYTHON_DIR=lib/python3.11/site-packages \
    -DENABLE_DOXYGEN=OFF -DENABLE_TESTING=OFF -Wno-dev .
make -C $BUILDDIR -j$JOBS install
