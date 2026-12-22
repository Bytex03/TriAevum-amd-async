#!/bin/bash
# Copia a WSL los archivos cambiados del repo de Windows y compila motor + herramientas de recetas
R="/mnt/d/Port MM3d amd/TriAevum"; W=/root/work; cd "$R"
for f in $(git -c safe.directory='*' -c core.autocrlf=false -c core.fileMode=false diff --name-only | head -200); do echo "cambiado: $f"; tr -d '\r' < "$f" > /tmp/f; cmp -s /tmp/f $W/TriAevum/$f || cp /tmp/f $W/TriAevum/$f; done
cd $W/TriAevum && git -c safe.directory='*' status --short | head
bash "/mnt/d/Port MM3d amd/work/scripts/build-full.sh" triaevum_public_runtime
find $W/build-full -maxdepth 4 \( -name '*variant_inventory.exe' -o -name '*aot_compiler.exe' -o -name TriAevum.exe \) -exec ls -la {} +
