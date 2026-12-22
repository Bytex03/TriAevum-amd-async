# Compila y copia a Windows los tests relacionados con los cambios
W=/root/work; CM=$W/vcpkg/downloads/tools/cmake-4.5.1-linux/cmake-4.5.1-linux-x86_64/bin/cmake; cd $W/build-full
N=$(grep -oP 'CMAKE_MAKE_PROGRAM:[A-Z]*=\K.*' CMakeCache.txt); export PATH=$(dirname $(ls -d $W/llvm-mingw*/bin/clang | head -1)):$PATH
$CM -DTHREE_DS_RECOMP_BUILD_TESTS=ON . > /tmp/conf.log 2>&1 || { tail -5 /tmp/conf.log; }
$N -t targets all | grep -oE '^[A-Za-z0-9_]*tests: phony' | cut -d: -f1 | sort -u > /tmp/t.txt; echo "tests: $(wc -l < /tmp/t.txt)"
T=$(grep -iE 'preparation|scheduler|pica_vulkan_bridge|manifest|instrumentation|nri_pica_pipeline|variant_inv|pacer|pipeline_(state|identity)|shader_pipeline|shader_preparation|composition_schedule' /tmp/t.txt | grep -v cmake_object); echo $T
$N -k 0 $T > /tmp/tb.log 2>&1; echo "build=$?"; grep -E 'error:|FAILED' /tmp/tb.log | head -5
D="/mnt/d/Port MM3d amd/work/tests"; mkdir -p "$D"; for t in $T; do f=$(find . -name $t.exe | head -1); [ -n "$f" ] && cp "$f" "$D/"; done; ls "$D" | wc -l
