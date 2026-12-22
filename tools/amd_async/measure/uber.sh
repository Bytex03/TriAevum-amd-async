# uber.sh ARCHIVO...: coste de las pipelines universales y objetos omitidos
for f in "$@"; do echo "== $f"; grep -oE 'SHADER_PREPARATION mode.*|DEFERRED_DRAWS draws=[0-9]+ frames=[0-9]+|uber_draws=[0-9]+|completed_draws=[0-9]+ complete_ms=[0-9.]+|uber_programs=[0-9]+ uber_unavailable=[0-9/]+' $f
awk 'function v(k,  a){match($0,k"=[0-9a-f.]+");return substr($0,RSTART+length(k)+1,RLENGTH-length(k)-1)}
/PICA_PIPELINE_REQUEST/{if(v("acquisition")==3)U[v("vs") v("fs")]=1; q[v("acquisition")]++}
/NRI_PIPELINE_CREATE/{m=v(" ms")+0;k=((v("vs") v("fs")) in U)?"universal":"especifica";n[k]++;s[k]+=m;if(m>x[k])x[k]=m;if(k=="universal")F[v("vs") v("fs")]++}
END{for(k in n)printf "%s: %d pipelines, media %.0f ms, max %.0f, total %.1f s\n",k,n[k],s[k]/n[k],x[k],s[k]/1000; c=0;for(i in F)c++; print "programas universales distintos:",c}' $f
grep -oE 'HITCH interval_ms=[0-9.]+ presentation=[0-9]+' $f | awk -F'[= ]' '$3>100{printf "%.0f #%s; ",$3,$5} END{print ""}'; done
