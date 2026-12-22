# Desglose de los fotogramas de mas de 150 ms y de los pasos graficos lentos (>=60 ms) de una grabacion
for z in "$@"; do f=grabaciones/$z/traza.txt; echo "=== $z"
awk '/SLOW_STEP/{match($0,/ms=[0-9.]+/);v=substr($0,RSTART+3,RLENGTH-3)+0;if(v>=60){sub("scope=","",$2);sub("step=","",$3);st=st" "$2"/"$3"="v}} /SLOW_FRAME/{split($2,m,"=");if(m[2]>150){sub("TRIAEVUM_SLOW_FRAME ","");print; if(st!="")print "      pasos:"st} st=""}' $f | cut -c1-420; done
