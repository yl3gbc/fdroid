#!/bin/bash
# SatNOGS Android, stage 2: SDR libraries and SoapySDR modules with the same
# versions as yl3gbc/satnogs-client:addons, then GNU Radio rebuilt with
# gr-soapy, gr-digital, gr-fec and gr-channels. Runs inside the toolchain image.
set -xe
cd /home/analog/src/gnuradio-android
source ./android_toolchain.sh
P=$DEV_PREFIX
SRC=/home/analog/src/sdr
FIND="-DCMAKE_FIND_ROOT_PATH=$QT_INSTALL_PREFIX;$P"
mkdir -p $SRC $P/lib/pkgconfig
# libusb (xloem, Android JNI support) is already built by the toolchain,
# but without a pkg-config file. rtl-sdr needs one.
cat > $P/lib/pkgconfig/libusb-1.0.pc <<EOF
prefix=$P
libdir=\${prefix}/lib
includedir=\${prefix}/include
Name: libusb-1.0
Description: libusb (Android)
Version: 1.0.25
Libs: -L\${libdir} -lusb-1.0
Cflags: -I\${includedir}
EOF
fetch() {
	rm -rf $SRC/$1
	git clone -q $2 $SRC/$1
	git -C $SRC/$1 checkout -q $3
}
build() {
	local d=$SRC/$1
	shift
	pushd $d
	rm -rf $BUILDDIR
	$GR4A_SCRIPT_DIR/android_cmake.sh "$FIND" "$@" .
	make -C $BUILDDIR -j$JOBS install
	popd
}
fetch fmt https://github.com/fmtlib/fmt.git 9.1.0
build fmt -DFMT_TEST=OFF -DFMT_DOC=OFF -DBUILD_SHARED_LIBS=ON
fetch SoapySDR https://github.com/pothosware/SoapySDR.git soapy-sdr-0.8.1
build SoapySDR -DENABLE_PYTHON=OFF -DENABLE_PYTHON3=OFF -DENABLE_TESTS=OFF -DENABLE_DOCS=OFF
fetch rtl-sdr https://github.com/osmocom/rtl-sdr.git v2.0.2
# Android: no librt and no pthread_cancel in bionic (command-line tools only).
sed -i 's/target_link_libraries(rtl_test m rt)/target_link_libraries(rtl_test m)/' $SRC/rtl-sdr/src/CMakeLists.txt
sed -i 's/pthread_cancel(demod_thread);/do_exit = 1; safe_cond_signal(\&ready, \&ready_m);/' $SRC/rtl-sdr/src/rtl_adsb.c
build rtl-sdr -DDETACH_KERNEL_DRIVER=ON -DINSTALL_UDEV_RULES=OFF
fetch SoapyRTLSDR https://github.com/pothosware/SoapyRTLSDR.git soapy-rtl-sdr-0.3.3
build SoapyRTLSDR
fetch airspyone_host https://github.com/airspy/airspyone_host.git v1.0.10
build airspyone_host -DINSTALL_UDEV_RULES=OFF -DTHREADS_PTHREAD_ARG=2
fetch SoapyAirspy https://gitlab.com/space-education-development/soniks/client/SoapyAirspy.git 925a29a1f3757d9b292f842b537b3c59ff6e3f95
# Android API 28: no __off_t (glibc) and no memfd_create wrapper in bionic; call the kernel directly.
sed -i -e 's/__off_t/off_t/g' -e 's/memfd_create(/(int)syscall(__NR_memfd_create, /' $SRC/SoapyAirspy/src/RingBuffer.hpp
sed -i '0,/^#include/s//#include <sys\/syscall.h>\n#include <unistd.h>\n#include/' $SRC/SoapyAirspy/src/RingBuffer.hpp
build SoapyAirspy
fetch hackrf https://github.com/greatscottgadgets/hackrf.git v2022.09.1
build hackrf/host/libhackrf -DINSTALL_UDEV_RULES=OFF -DTHREADS_PTHREAD_ARG=2
fetch SoapyHackRF https://github.com/pothosware/SoapyHackRF.git soapy-hackrf-0.3.3
build SoapyHackRF
# GNU Radio again, now with the modules SatNOGS needs.
sed -i \
	-e 's/-DENABLE_GR_DIGITAL=OFF/-DENABLE_GR_DIGITAL=ON/' \
	-e 's/-DENABLE_GR_CHANNELS=OFF/-DENABLE_GR_CHANNELS=ON/' \
	-e 's/-DENABLE_GR_FEC=OFF/-DENABLE_GR_FEC=ON/' \
	-e 's/-DENABLE_GR_IIO=ON \\/-DENABLE_GR_IIO=ON -DENABLE_GR_SOAPY=ON \\/' \
	build_dependencies.sh
# Upstream GNU Radio uses classic pybind11 holders; the ADI fork switched to smart_holder, which breaks gr-digital.
sed -i "s/ -DPYBIND11_USE_SMART_HOLDER_AS_DEFAULT//" gnuradio/cmake/Modules/GrPybind.cmake
# ADI typo in vector_source_python.cc (a lost ">"), hidden while smart_holder was on.
sed -i "s/PYBIND11_SH_DEF(gr::blocks::vector_source<T)>/PYBIND11_SH_DEF(gr::blocks::vector_source<T>)>/" gnuradio/gr-blocks/python/blocks/bindings/vector_source_python.cc
./build_dependencies.sh build_gnuradio3.10
