#!/bin/bash
W=/root/work; B=$W/ffx/sdk/tools/binary_store; X="/mnt/d/Port MM3d amd/work/ffx-sc"; mkdir -p "$X"
head -c2 $B/FidelityFX_SC.exe | grep -q MZ && { cp $B/* "$X/"; cp "/mnt/d/Port MM3d amd/work/scripts/ffx-puente.sh" $B/FidelityFX_SC.exe; chmod +x $B/FidelityFX_SC.exe; }
G=$W/ffx/sdk/include/FidelityFX/gpu; sh=$(ls $W/ffx/sdk/src/backends/vk/shaders/sssr/*.glsl | head -1); o=$W/ffx-test; mkdir -p $o; n=$(basename $sh .glsl); s=$(date +%s)
$B/FidelityFX_SC.exe -reflection -deps=gcc -DFFX_GPU=1 -compiler=glslang -e CS --target-env vulkan1.2 -S comp -Os -DFFX_GLSL=1 '-DFFX_SSSR_OPTION_INVERTED_DEPTH={0,1}' -name=$n -DFFX_HALF=0 -I$G -I$G/sssr -I$G/denoiser -output=$o $sh 2>&1 | tail -8; echo "sc exit=${PIPESTATUS[0]} $(($(date +%s)-s))s"; ls $o | head; head -c 500 $o/*.d
