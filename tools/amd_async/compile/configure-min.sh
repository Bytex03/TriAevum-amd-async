#!/bin/bash
# Configuración de prueba (fase 1): sin FidelityFX/DXC/DLSS.
W=/root/work; export TRIAEVUM_LLVM_MINGW_ROOT=$W/llvm-mingw-20260519-ucrt-ubuntu-22.04-x86_64 TRIAEVUM_BUILD_ROOT=$W
cd $W; s=$SECONDS
$W/vcpkg/downloads/tools/cmake-4.5.1-linux/cmake-4.5.1-linux-x86_64/bin/cmake -DCMAKE_POLICY_VERSION_MINIMUM=3.5 -S TriAevum -B build-min -G Ninja -DCMAKE_BUILD_TYPE=Release \
 -DCMAKE_TOOLCHAIN_FILE=$W/vcpkg/scripts/buildsystems/vcpkg.cmake -DVCPKG_CHAINLOAD_TOOLCHAIN_FILE=$W/TriAevum/CMake/TriAevumLlvmMingwToolchain.cmake \
 -DVCPKG_OVERLAY_TRIPLETS=$W/TriAevum/CMake/vcpkg-triplets -DVCPKG_TARGET_TRIPLET=x64-mingw-llvm -DVCPKG_HOST_TRIPLET=x64-linux \
 -DPython3_EXECUTABLE=$W/venv/bin/python -DCMAKE_CXX_SCAN_FOR_MODULES=OFF \
 -DOOT3D_WHOLE_AOT_PRODUCT_MODE=ON -DOOT3D_DIRECT_AOT_PLUGIN=ON -DOOT3D_ENABLE_VULKAN_RENDERER=ON \
 -DTRIAEVUM_PRODUCT_TITLE=mm3d "-DTRIAEVUM_TITLES=oot3d;mm3d" -DTRIAEVUM_DEVELOPER_TOOLS=OFF -DOOT3D_A32_AOT_GENERATED_DIR=$W/a32 \
 -DVulkan_LIBRARY=/root/work/vulkan/libvulkan-1.a -DTHREE_DS_RECOMP_ENABLE_NRI_UPSCALER_SDKS=OFF -DTHREE_DS_RECOMP_ENABLE_NRI_NIS=OFF -DTHREE_DS_RECOMP_ENABLE_SSSR=OFF -DTHREE_DS_RECOMP_ENABLE_CACAO=OFF \
 > $W/logs/configure-min.log 2>&1
echo "exit=$? $((SECONDS-s))s"; grep -A12 'CMake Error' $W/logs/configure-min.log | head -40; grep -iE 'registry|product title|Generating done|Build files' $W/logs/configure-min.log
