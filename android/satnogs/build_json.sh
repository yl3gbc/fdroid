#!/bin/bash
# nlohmann_json 3.11.2 (headers and CMake package), as nlohmann-json3-dev 3.11.2 in Debian 12.
source /home/analog/satnogs/env.sh
cd $S
git clone -b v3.11.2 --depth 1 https://github.com/nlohmann/json.git
cd json
$GR4A_SCRIPT_DIR/android_cmake.sh "$FIND" -DJSON_BuildTests=OFF .
make -C $BUILDDIR -j$JOBS install
