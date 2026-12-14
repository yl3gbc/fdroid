#!/bin/bash
# libpng 1.6.39 (upstream release; the image has Debian's 1.6.39-2+deb12u6) and png++ 0.2.10
# headers (libpng++-dev 0.2.10-1 in Debian 12). zlib comes from the NDK.
source /home/analog/satnogs/env.sh
cd $S
git clone -b v1.6.39 --depth 1 https://github.com/pnggroup/libpng.git
cd libpng
$GR4A_SCRIPT_DIR/android_cmake.sh "$FIND" -DPNG_STATIC=OFF -DPNG_EXECUTABLES=OFF -DPNG_TESTS=OFF .
make -C $BUILDDIR -j$JOBS install
# The Debian orig tarball is the upstream png++-0.2.10.tar.gz (same SHA-256).
cd $S
wget -q https://deb.debian.org/debian/pool/main/p/png++/png++_0.2.10.orig.tar.gz
echo "998af216ab16ebb88543fbaa2dbb9175855e944775b66f2996fc945c8444eee1  png++_0.2.10.orig.tar.gz" | sha256sum -c
tar xzf png++_0.2.10.orig.tar.gz
install -d $P/include/png++
install -m 644 png++-0.2.10/*.hpp $P/include/png++
