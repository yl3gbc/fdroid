# SatNOGS Android: SDR layer (stage 2)

Status: built 2026-12-14 on the main PC (amd64), image `satnogs-android-sdr:local` (local only).

`build_sdr.sh` runs on top of the toolchain image (`android/toolchain`). It builds the SDR
libraries and SoapySDR modules with the same versions as `yl3gbc/satnogs-client:addons`,
then rebuilds GNU Radio with gr-soapy, gr-digital, gr-fec and gr-channels.

| Component | Docker image | Android |
|---|---|---|
| SoapySDR | 0.8.1 | 0.8.1 |
| librtlsdr | 2.0.2 (SatNOGS package) | osmocom v2.0.2 |
| SoapyRTLSDR | 0.3.3 | 0.3.3 |
| libairspy | 1.0.10 | v1.0.10 |
| SoapyAirspy | Soniks fork 925a29a | Soniks fork 925a29a |
| libhackrf | 2022.09.1 | v2022.09.1 |
| SoapyHackRF | 0.3.3 | 0.3.3 |
| fmt | 9.1.0 | 9.1.0 |
| GNU Radio | 3.10.5.1 | 3.10.3 (ADI Android fork) |

USB: the toolchain libusb (xloem fork, Android JNI support) finds devices through Android's
UsbManager and asks the user for permission; the app passes the Java VM to libusb once.
The SDR libraries are used unchanged. libairspy stays at v1.0.10: newer master has its own
Android code that turns this device discovery off.

## Android changes made by build_sdr.sh
- rtl-sdr: rtl_test without librt, rtl_adsb without pthread_cancel (command-line tools only).
- libairspy, libhackrf: `-DTHREADS_PTHREAD_ARG=2` (old FindThreads.cmake runs a test program).
- Soniks SoapyAirspy: `__off_t` -> `off_t`, memfd_create through syscall (no wrapper in API 28).
- GNU Radio: smart_holder off in GrPybind.cmake, as in upstream GNU Radio (the ADI fork turns
  it on, which breaks gr-digital), plus one ADI typo fixed in vector_source_python.cc.
- Side effect: ADI's gr-m2k and gr-grand Python modules no longer import (not used here).

## Still different from Docker / open
- GNU Radio 3.10.3 instead of 3.10.5.1.
- librtlsdr: upstream osmocom instead of the SatNOGS package build.
- No SoapySDR Python bindings yet. RSP1A (SDRplay) not yet.
- Not yet run on an Android device.

## Build
    cd android/sdr
    sudo docker build -t satnogs-android-sdr:local .

## Check (lists files only)
    sudo docker run --rm satnogs-android-sdr:local find /home/analog/src/gnuradio-android/build_aarch64-linux-android_api28_ndk23_Debug/out -name "*Support.so" -o -name "libgnuradio-soapy.so" -o -name "soapy_python*.so" -o -name "digital_python*.so"

Expected: librtlsdrSupport.so, libairspySupport.so, libHackRFSupport.so, libgnuradio-soapy.so,
soapy_python and digital_python.
