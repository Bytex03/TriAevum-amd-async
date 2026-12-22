#!/bin/bash
W=/root/work; cd $W/vcpkg
export TRIAEVUM_LLVM_MINGW_ROOT=$W/llvm-mingw-20260519-ucrt-ubuntu-22.04-x86_64 TRIAEVUM_BUILD_ROOT=$W VCPKG_DISABLE_METRICS=1
s=$SECONDS
{ [ -x vcpkg ] || ./bootstrap-vcpkg.sh -disableMetrics; ./vcpkg install --keep-going --overlay-triplets=$W/TriAevum/CMake/vcpkg-triplets --triplet x64-mingw-llvm --host-triplet x64-linux zlib bzip2 libzip libpng sdl2 glew glfw3 nlohmann-json tinyxml2 spdlog libogg libvorbis opus opusfile; } > $W/logs/vcpkg-install.log 2>&1
echo "exit=$? $((SECONDS-s))s"; grep -iE 'error|failed' $W/logs/vcpkg-install.log | head; tail -4 $W/logs/vcpkg-install.log
