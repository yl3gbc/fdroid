#!/bin/bash
# SatNOGS Android, stage 2b: Python 3.11 (as Debian 12 in yl3gbc/satnogs-client:addons)
# instead of the toolchain's Python 3.8, then GNU Radio rebuilt with Python 3.11 bindings.
# Android Python: Chaquopy target 3.11.17-0 (arm64-v8a) from Maven Central.
set -xe
# The toolchain image pins pip versions for its own Python 3.8 build, not for this one.
unset PIP_CONSTRAINT
PYV=3.11.17
TGT=3.11.17-0
W=/home/analog/src/py311
mkdir -p $W
cd $W
# 1. Android Python: headers and libpython3.11.so (downloaded first, so it fails fast).
wget -q https://repo1.maven.org/maven2/com/chaquo/python/target/$TGT/target-$TGT-arm64-v8a.zip
unzip -q -o target-$TGT-arm64-v8a.zip -d target
# 2. Build-machine Python 3.11 (same version) for CMake, pybind11 and the NumPy headers.
sudo apt-get update -q
sudo apt-get install -qy libffi-dev
wget -q https://www.python.org/ftp/python/$PYV/Python-$PYV.tgz
tar xzf Python-$PYV.tgz
cd Python-$PYV
./configure -q --prefix=$W/host
make -s -j$(nproc)
make -s install
cd $W
rm -rf Python-$PYV Python-$PYV.tgz
$W/host/bin/python3.11 -m venv $W/venv
$W/venv/bin/pip install -q numpy==1.26.4 mako packaging
# 3. Android toolchain environment (only now: it points CC and friends at the NDK).
cd /home/analog/src/gnuradio-android
source ./android_toolchain.sh
P=$DEV_PREFIX
rm -rf $P/include/python3.11
mv $W/target/include/python3.11 $P/include/python3.11
mv $W/target/jniLibs/arm64-v8a/libpython3.11.so $P/lib/libpython3.11.so
export PATH=$W/venv/bin:$PATH
# 4. GNU Radio with Python 3.11 bindings. gr-qtgui is off: it needs PyQt5 (built only for
# Python 3.8 here) and SatNOGS does not use it on a headless station.
export BUILDDIR=build_py311
cd gnuradio
rm -rf $BUILDDIR
$GR4A_SCRIPT_DIR/android_cmake.sh "-DCMAKE_FIND_ROOT_PATH=$QT_INSTALL_PREFIX;$P" \
	-DENABLE_INTERNAL_VOLK=OFF -DCMAKE_CROSSCOMPILING=ON -DBOOST_ROOT=$P \
	-DBoost_COMPILER=-clang -DBoost_USE_STATIC_LIBS=ON -DBoost_ARCHITECTURE=-a32 \
	-DPYTHON_EXECUTABLE=$W/venv/bin/python3 \
	-DPYTHON_INCLUDE_DIR=$P/include/python3.11 -DPYTHON_LIBRARY=$P/lib/libpython3.11.so \
	-DPYTHON_MODULE_EXTENSION=.so -DGR_PYTHON_DIR=lib/python3.11/site-packages \
	-DENABLE_DOXYGEN=OFF -DENABLE_TESTING=OFF -DENABLE_DEFAULT=ON -DENABLE_PYTHON=ON \
	-DENABLE_GR_QTGUI=OFF -DENABLE_GR_AUDIO=OFF -DENABLE_GR_DTV=OFF \
	-DENABLE_GR_DIGITAL=ON -DENABLE_GR_CHANNELS=ON -DENABLE_GR_FEC=ON \
	-DENABLE_GR_SOAPY=ON -DENABLE_GR_IIO=ON -Wno-dev .
make -C $BUILDDIR -j$JOBS install
