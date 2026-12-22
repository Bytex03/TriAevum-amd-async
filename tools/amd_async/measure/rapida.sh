# Prueba de 15 s sin grabar. Uso: rapida.sh NOMBRE [umbral ms]
TRIAEVUM_SLOW_STEP_MS=${2:-30} TRIAEVUM_DEFER_PENDING_DRAWS=1 powershell -NoProfile -ExecutionPolicy Bypass -File scripts/prueba-tiron.ps1 -Exe frio_g.exe -Nombre $1 -Segundos 15 | head -1; f=resultados/$1.txt
awk '/SLOW_STEP/{match($0,/ms=[0-9.]+/);v=substr($0,RSTART+3,RLENGTH-3)+0;k=$2" "$3;c[k]++;s[k]+=v;if(v>m[k])m[k]=v} END{for(k in c)printf "%6.0f ms n=%d max=%.0f %s\n",s[k],c[k],m[k],k}' $f | sort -rn | head -${3:-22}
grep -oE 'HITCH interval_ms=[0-9.]+ presentation=[0-9]+' $f | awk -F'[= ]' '$3>60{printf "%s #%s; ",$3,$5}'; echo
