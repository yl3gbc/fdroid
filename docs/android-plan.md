# SatNOGS Android

SatNOGS station as an Android APK with the same add-ons as the Docker image
`yl3gbc/satnogs-client:addons`. Nothing differs from the Docker variant.

Sources: yl3gbc/satnogs-yl3gbc-mod (add-ons) and the official SatNOGS GitLab.

## Releases (GitHub Releases in this repo)
- Without monitor: tag `SATNOGS-ANDROID-V00.1B`, file `SATNOGS-ANDROIDS-00.1B.apk`
- With monitor: tag `SATNOGS-ANDROID-MONITOR-V00.1B` (when the monitor is ready)
- Soniks with monitor: tag `SONIKS-ANDROID-MONITOR-V00.1B`, file `SONIKS-ANDROIDS-MONITOR-00.1B.apk`

## Findings
- bastibl/gnuradio-android builds GNU Radio 3.8 only: not usable (client 2.2 needs 3.10).
- Analog Devices Scopy runs GNU Radio 3.10 on Android (aarch64): toolchain candidate.
- USB SDR without root: libusb (xloem, Android JNI) finds devices via UsbManager (see android/sdr).
  RTL: rtl_tcp_andro. Airspy: Debian patch 0009-Added-android-support.patch.
  HackRF: hackrf_open_by_fd.
- RSP1A: SDRplay had an Android API (2.x); API 3.x on Android still to check.
- satnogs-client 2.2 needs Python 3.11 or newer; the toolchain has 3.8. Android Python 3.11: Chaquopy (MIT), target 3.11.17-0 from Maven Central.

## Stages
1. [x] GNU Radio 3.10 toolchain for arm64 (android/toolchain)
2. [x] SoapySDR + RTL/Airspy/HackRF, GNU Radio with gr-soapy/gr-digital/gr-fec (android/sdr); RSP1A still open
   - [x] 2b: Python 3.11 (Chaquopy 3.11.17) instead of 3.8, GNU Radio with Python 3.11 bindings (android/python)
3. [ ] gr-satellites, gr-satnogs, satnogs-flowgraphs (GitLab) + Soniks chains - next
   - [x] 3a: gr-satellites main ce0571b with Python 3.11 bindings (android/satellites)
   - [ ] 3b: libraries built, gr-satnogs does not compile yet (android/satnogs/README.md)
4. [ ] satnogs-client (Python) embedded in the APK; station.env settings
5. [ ] Add-ons (antenna-guard etc.): install.sh/start.sh logic in APK start-up
6. [ ] APK -> GitHub release in this repo
