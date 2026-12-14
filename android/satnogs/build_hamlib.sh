#!/bin/bash
# Hamlib 4.5.4 with its C++ library (libhamlib++, linked by gr-satnogs), as libhamlib4 and
# libhamlib++4 4.5.4 in yl3gbc/satnogs-client:addons. USB backends use libusb from stage 2.
source /home/analog/satnogs/env.sh
cd $S
wget -q https://github.com/Hamlib/Hamlib/releases/download/4.5.4/hamlib-4.5.4.tar.gz
tar xzf hamlib-4.5.4.tar.gz
cd hamlib-4.5.4
# ARS is a parallel-port rotator. Android has no parallel port, so rot_open() fails before the
# ARS thread is started; bionic has no pthread_cancel(), so that call is left out.
sed -i 's/pthread_cancel(priv->thread);/(void)priv;/' rotators/ars/ars.c
# configure takes CFLAGS/CPPFLAGS from the environment; the toolchain's -I sysroot paths would
# come before the libc++ headers in C++ files, so the compiler defaults are used instead.
unset CFLAGS CPPFLAGS LDFLAGS
./configure --host=aarch64-linux-android --prefix=$P --disable-static --with-cxx-binding
make -j$JOBS
make install
