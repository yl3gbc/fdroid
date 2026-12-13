# SatNOGS Android

SatNOGS station as an Android APK with the same add-ons as the Docker image
`yl3gbc/satnogs-client:addons`. Nothing differs from the Docker variant.

Sources: yl3gbc/satnogs-yl3gbc-mod (add-ons) and the official SatNOGS GitLab.

## Releases (GitHub Releases in this repo)
- Without monitor: tag `SATNOGS-ANDROID-V00.1B`, file `SATNOGS-ANDROIDS-00.1B.apk`
- With monitor: tag `SATNOGS-ANDROID-MONITOR-V00.1B` (when the monitor is ready)

## Findings
- bastibl/gnuradio-android builds GNU Radio 3.8 only: not usable (client 2.2 needs 3.10).
- Analog Devices Scopy runs GNU Radio 3.10 on Android (aarch64): toolchain candidate.
- USB SDR without root: Android gives a file descriptor, libusb opens it.
  RTL: rtl_tcp_andro. Airspy: Debian patch 0009-Added-android-support.patch.
  HackRF: hackrf_open_by_fd.
- RSP1A: SDRplay had an Android API (2.x); API 3.x on Android still to check.

## Stages
1. [ ] GNU Radio 3.10 toolchain for arm64 (from the Scopy Android build) - next
2. [ ] SoapySDR + RTL/Airspy/HackRF via file descriptor; RSP1A path
3. [ ] gr-satellites, satnogs-flowgraphs (GitLab) + Soniks chains
4. [ ] satnogs-client (Python) embedded in the APK; station.env settings
5. [ ] Add-ons (antenna-guard etc.): install.sh/start.sh logic in APK start-up
6. [ ] APK -> GitHub release in this repo
