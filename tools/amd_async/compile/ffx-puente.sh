#!/bin/bash
# Sustituye FidelityFX_SC.exe: convierte rutas y ejecuta el original en Windows.
REAL="/mnt/d/Port MM3d amd/work/ffx-sc/FidelityFX_SC.exe"; R='\\wsl.localhost\Ubuntu-24.04'
w() { printf '%s%s' "$R" "${1//\//\\}"; }
a=(); out=; name=
for x in "$@"; do case "$x" in
 -I/*) a+=("-I$(w "${x#-I}")");; -output=/*) out=${x#-output=}; a+=("-output=$(w "$out")");;
 -name=*) name=${x#-name=}; a+=("$x");; /*) a+=("$(w "$x")");; *) a+=("$x");; esac; done
cd "$(dirname "$REAL")" || exit 1
"$REAL" "${a[@]}" </dev/null; r=$?
d="$out/${name}_permutations.h.d"
[ -f "$d" ] && sed -i -E 's#\\\\+(wsl\.localhost|wsl\$)\\+Ubuntu-24\.04##Ig; s#//wsl\.localhost/Ubuntu-24\.04##Ig; s#\\([^[:space:]])#/\1#g' "$d"
exit $r
