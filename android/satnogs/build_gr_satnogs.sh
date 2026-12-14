#!/bin/bash
# gr-satnogs v3.1.0.1 (with its CRCpp submodule), as gr-satnogs 3.1.0.1-1 in
# yl3gbc/satnogs-client:addons, with Python 3.11 bindings as GNU Radio.
source /home/analog/satnogs/env.sh
cd $S
git clone https://gitlab.com/librespacefoundation/satnogs/gr-satnogs.git
cd gr-satnogs
git checkout v3.1.0.1
git submodule update --init
# gr-satnogs always builds its Boost.Test C++ unit tests (qa_crc, qa_egolay). Tests are not
# part of the Android build: the list is emptied, so the module skips them by itself.
sed -i 's/qa_crc.cc qa_egolay.cc)/)/' lib/CMakeLists.txt
$GR4A_SCRIPT_DIR/android_cmake.sh "$FIND" \
    -DCMAKE_CROSSCOMPILING=ON -DBOOST_ROOT=$P \
    -DBoost_COMPILER=-clang -DBoost_USE_STATIC_LIBS=ON -DBoost_ARCHITECTURE=-a32 \
    -DGnuradio_DIR=$P/lib/cmake/gnuradio -Dnlohmann_json_DIR=$P/share/cmake/nlohmann_json \
    -DPYTHON_EXECUTABLE=$W/venv/bin/python3 \
    -DPYTHON_INCLUDE_DIR=$P/include/python3.11 -DPYTHON_LIBRARY=$P/lib/libpython3.11.so \
    -DPYTHON_MODULE_EXTENSION=.so -DGR_PYTHON_DIR=lib/python3.11/site-packages \
    -DENABLE_DOXYGEN=OFF -DENABLE_TESTING=OFF -Wno-dev .
make -C $BUILDDIR -j$JOBS install
