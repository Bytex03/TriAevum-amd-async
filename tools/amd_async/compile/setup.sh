#!/bin/bash
# Prepara el entorno en WSL. Trabajos independientes en paralelo.
W=/root/work; L=$W/logs; mkdir -p $L; cd $W
SRC="/mnt/d/Port MM3d amd/TriAevum"
apt_() { set -e; export DEBIAN_FRONTEND=noninteractive
  apt-get update -q; apt-get install -y -q --no-install-recommends cmake ninja-build git python3 python3-venv python3-pip curl zip unzip tar xz-utils pkg-config build-essential nasm autoconf automake libtool ca-certificates; }
repo() { set -e; git config --global --add safe.directory "$SRC"; git config --global --add safe.directory "$SRC/.git"
  [ -d TriAevum ] || git clone -q "file://$SRC" TriAevum 
  cd TriAevum; git rev-parse HEAD; git status --short | head; }
mingw() { set -e; N=llvm-mingw-20260519-ucrt-ubuntu-22.04-x86_64; H=a48f8c2801508272ccde64d87a26747ecc5306623d9a080a42ed80dc61f79fa2
  [ -f $N.tar.xz ] || curl -fsSL -o $N.tar.xz https://github.com/mstorsjo/llvm-mingw/releases/download/20260519/$N.tar.xz
  echo "$H  $N.tar.xz" | sha256sum -c
  [ -d $N ] || tar xf $N.tar.xz; echo $H > $N/TRIAEVUM_LLVM_MINGW_SHA256
  $N/bin/x86_64-w64-mingw32-clang --version | head -1; }
vcpkg_() { set -e; [ -d vcpkg ] || git clone -q --filter=blob:none https://github.com/microsoft/vcpkg.git vcpkg; git -C vcpkg log -1 --format='%H %cs'; }
reg() { set -e; python3 -m venv venv; venv/bin/pip -q install capstone; venv/bin/pip list 2>/dev/null | grep -i capstone
  cd TriAevum; export PYTHONDONTWRITEBYTECODE=1; A=titles/mm3d/a32
  S=${MOONFALL_SOURCES:?carpeta con code.bin y exheader.bin de tu propia copia}
  ../venv/bin/python tools/oot3d/native_a32_runtime/generate_aot.py --code $S/code.bin --exheader $S/exheader.bin --inventory $A/whole_aot_inventory.csv --boundary-audit $A/callable_boundary_audit.csv --supplemental-entries $A/guest_patch_supplemental.csv --true-aot-blocks $A/true_aot_blocks.json --output $W/a32
  echo VALIDACION; ../venv/bin/python $A/check_registry_boundaries.py --sites titles/mm3d/dekui/core_test_sites.h --registry $W/a32/registry.cpp --lighting-sites titles/mm3d/adapter/mm3d_lighting_hook_sites.h
  ls $W/a32 | wc -l; du -sh $W/a32; }
run() { local s=$SECONDS; ( "$1" ) >$L/$1.log 2>&1; local r=$?; echo "[$1] exit=$r $((SECONDS-s))s"; tail -5 $L/$1.log | cut -c1-400; return $r; }
run mingw & run vcpkg_ &
run repo & R=$!
run apt_ && wait $R && run reg
wait
command -v cmake >/dev/null && cmake --version | head -1; ninja --version; df -h / | tail -1
