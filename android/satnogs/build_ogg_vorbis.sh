#!/bin/bash
# libogg 1.3.5 and libvorbis 1.3.7 (vorbis, vorbisenc, vorbisfile), as libogg0 1.3.5-3 and
# libvorbis 1.3.7-1 in yl3gbc/satnogs-client:addons.
source /home/analog/satnogs/env.sh
cd $S
git clone -b v1.3.5 --depth 1 https://github.com/xiph/ogg.git
cd ogg
$GR4A_SCRIPT_DIR/android_cmake.sh "$FIND" -DBUILD_SHARED_LIBS=ON -DBUILD_TESTING=OFF -DINSTALL_DOCS=OFF .
make -C $BUILDDIR -j$JOBS install
cd $S
git clone -b v1.3.7 --depth 1 https://github.com/xiph/vorbis.git
cd vorbis
$GR4A_SCRIPT_DIR/android_cmake.sh "$FIND" -DBUILD_SHARED_LIBS=ON .
make -C $BUILDDIR -j$JOBS install
