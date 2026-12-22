#!/bin/bash
S="/mnt/d/Port MM3d amd/work/scripts"; cd /root/work
echo "reloj: $(date -u +%FT%TZ)"
touch /tmp/ahora; echo "ficheros con fecha futura: $(find /root/work -newer /tmp/ahora | wc -l)"
find /root/work -newer /tmp/ahora -exec touch -h -r /tmp/ahora {} +
rm -rf vcpkg/buildtrees/libzip
bash "$S/vcpkg.sh"
if grep -qE '^error:|BUILD_FAILED' logs/vcpkg-install.log; then echo "LIBRERIAS: FALLO"; exit 1; fi
echo "LIBRERIAS: OK"; bash "$S/configure-min.sh"
