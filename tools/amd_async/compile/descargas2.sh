#!/bin/bash
W=/root/work; mkdir -p $W/dl $W/dxc; cd $W/dl
dxc() { curl -fsSL -o dxc.tgz https://github.com/microsoft/DirectXShaderCompiler/releases/download/v1.10.2611/linux_dxc_2026_11_25.x86_x64.tar.gz && echo "71ee050836a94a9086dd8dfae37c7aa82e7bec55743f4601c3c38d6fb648f005  dxc.tgz" | sha256sum -c && tar xf dxc.tgz -C $W/dxc && find $W/dxc -name dxc -type f; D=$(find $W/dxc -name dxc -type f | head -1); chmod +x $D; $D --version; }
ffx() { curl -fsSL -o ffx.zip https://github.com/GPUOpen-LibrariesAndSDKs/FidelityFX-SDK/releases/download/v1.1.4/FidelityFX-SDK-v1.1.4.zip && ls -l ffx.zip && sha256sum ffx.zip && mkdir -p $W/ffx && unzip -q -o ffx.zip -d $W/ffx && ls $W/ffx && ls -la $W/ffx/sdk/tools/binary_store | head -20; }
dxc & ffx & wait
cat /proc/sys/fs/binfmt_misc/WSLInterop* 2>/dev/null | head -4
cd $W/TriAevum; grep -rnE 'ffx_sc|FidelityFX_SC|\.exe' runtime/three_ds_recomp/cmake CMake/oot3d runtime/three_ds_recomp/src/CMakeLists.txt | cut -c1-200 | head -30
