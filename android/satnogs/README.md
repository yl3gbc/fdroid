# SatNOGS Android: gr-satnogs and its libraries (stage 3b, in progress)

Status 2026-12-14: the libraries are built, gr-satnogs does not compile yet (see "Where to
start next time"). Image `satnogs-android-satnogs:local` (local only), log
`~/satnogs-android-build.log`.

Each component is its own Docker step (COPY + RUN), so after a failure the next build
continues from the failed step. `env.sh` holds the common environment.

| Component | Docker image | Android | Step |
|---|---|---|---|
| libogg | 1.3.5-3 | v1.3.5 | build_ogg_vorbis.sh |
| libvorbis | 1.3.7-1 | v1.3.7 | build_ogg_vorbis.sh |
| libpng | 1.6.39-2+deb12u6 | v1.6.39 (upstream) | build_png.sh |
| png++ (headers) | 0.2.10 | 0.2.10 | build_png.sh |
| nlohmann_json (headers) | 3.11.2 | v3.11.2 | build_json.sh |
| Hamlib + libhamlib++ | 4.5.4-1+b1 | 4.5.4 | build_hamlib.sh |
| IT++ | 4.3.1-10 | 4.3.1 | build_itpp.sh |
| gr-satnogs | 3.1.0.1-1 | v3.1.0.1 | build_gr_satnogs.sh |

## Android changes
- Hamlib: the ARS rotator's `pthread_cancel()` call is left out (parallel-port rotator;
  bionic has no pthread_cancel). The toolchain's CFLAGS/CPPFLAGS are unset for configure.
  `--with-cxx-binding` is given explicitly: configure looks for `$CXX` in PATH, and the
  toolchain's CXX is a full path.
- IT++: Release build (a Debug build is named itpp_debug, which gr-satnogs does not look
  for). BLAS, LAPACK, FFTW and OpenMP are left out: gr-satnogs uses IT++ binary vectors and
  coding classes only (convolutional, Reed-Solomon and Extended Golay codes).
- png++: the Debian orig tarball, the same file as upstream png++-0.2.10.tar.gz (SHA-256).
- gr-satnogs: the C++ unit test list (qa_crc, qa_egolay) is emptied. These tests always
  link Boost::unit_test_framework, and tests are not part of the Android build.

## Still different from Docker / open
- libpng without Debian's security patches; IT++ without BLAS/LAPACK/FFTW/OpenMP.
- Hamlib libraries have versioned sonames (libtool): to be handled for the APK.
- Debug build (as the toolchain) instead of Release, except IT++.

## Where to start next time
1. gr-satnogs does not compile: `include/gnuradio/satnogs/utils.h`, lines ~185-194,
   `(((in[i] >> 4) & 0x1) * 255) - 128` with `in[i]` an `itpp::bin`. clang stops with
   "use of overloaded operator '>>' is ambiguous (with operand types 'const itpp::bin' and
   'int')". itpp::bin converts to short, int, bool and double; GCC (Docker) picks int.
   Plan: an explicit int conversion on these lines, after checking every `in[i] >>` in
   utils.h.
2. Build again: gr-satnogs is the last step, the libraries come from the cache.
3. Then satnogs-flowgraphs 2.7, the readelf check, this README and a commit.

## Build
    cd android/satnogs
    sudo docker build -t satnogs-android-satnogs:local . 2>&1 | tee ~/satnogs-android-build.log
