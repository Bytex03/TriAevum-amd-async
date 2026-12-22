#!/bin/bash
W=/root/work; M=$W/llvm-mingw-20260519-ucrt-ubuntu-22.04-x86_64; sed -n 14,32p $W/TriAevum/runtime/three_ds_recomp/cmake/dependencies/android-vulkan.cmake
find $M -iname '*vulkan*' | head
mkdir -p $W/vulkan; cd $W/vulkan
{ echo 'LIBRARY vulkan-1.dll'; echo EXPORTS; $M/bin/llvm-readobj --coff-exports /mnt/c/Windows/System32/vulkan-1.dll | sed -n 's/^ *Name: \(vk[A-Za-z0-9]*\)$/\1/p'; } > vulkan-1.def
wc -l < vulkan-1.def; $M/bin/llvm-dlltool -m i386:x86-64 -d vulkan-1.def -l libvulkan-1.a && ls -la
