# SatNOGS Android, stage 3b: common environment, sourced by each build_*.sh.
set -xe
W=/home/analog/src/py311
S=/home/analog/src/satnogs
mkdir -p $S
cd /home/analog/src/gnuradio-android
source ./android_toolchain.sh
P=$DEV_PREFIX
export PATH=$W/venv/bin:$PATH
export BUILDDIR=build
FIND="-DCMAKE_FIND_ROOT_PATH=$QT_INSTALL_PREFIX;$P"
