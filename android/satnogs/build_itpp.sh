#!/bin/bash
# IT++ 4.3.1 (SourceForge release), as libitpp8v5 4.3.1-10 in yl3gbc/satnogs-client:addons.
# gr-satnogs uses IT++ binary vectors and coding classes only, so BLAS, LAPACK, FFTW and
# OpenMP are left out. Release build as in Debian: a Debug build is named itpp_debug, which
# gr-satnogs does not look for.
source /home/analog/satnogs/env.sh
cd $S
wget -q -O itpp-4.3.1.tar.bz2 https://downloads.sourceforge.net/project/itpp/itpp/4.3.1/itpp-4.3.1.tar.bz2
echo "94f3dac6df2bb829819d0aa99b501933  itpp-4.3.1.tar.bz2" | md5sum -c
tar xjf itpp-4.3.1.tar.bz2
cd itpp-4.3.1
$GR4A_SCRIPT_DIR/android_cmake.sh "$FIND" -DCMAKE_BUILD_TYPE=Release -DHTML_DOCS=OFF \
    -DCMAKE_DISABLE_FIND_PACKAGE_BLAS=TRUE -DCMAKE_DISABLE_FIND_PACKAGE_LAPACK=TRUE \
    -DCMAKE_DISABLE_FIND_PACKAGE_FFT=TRUE -DCMAKE_DISABLE_FIND_PACKAGE_OpenMP=TRUE .
make -C $BUILDDIR -j$JOBS install
