# Precompila las recetas reconstruidas en la caché indicada (4 hilos, prioridad baja). No abre el juego.
param([string]$Cache='D:\Port MM3d amd\work\gen\final\cache',[string]$Recetas='D:\Port MM3d amd\work\gen\final\r-1.json')
$t='D:\Port MM3d amd\prueba'; $r="$Cache\informe.json"; New-Item -ItemType Directory -Force $Cache | Out-Null
$a="--pipeline-prepare --manifest `"$Recetas`" --pack `"$t\forge\shader-corpus\portable.o3ps`" --cache-dir `"$Cache`" --report `"$r`" --pipeline-cache-namespace mm3d"
$p=Start-Process "$t\Moonfall_fase3.exe" -ArgumentList $a -WorkingDirectory $t -RedirectStandardOutput "$Cache\progreso.txt" -RedirectStandardError "$Cache\errores.txt" -PassThru -WindowStyle Hidden; $null=$p.Handle; $p.WaitForExit()
"salida=$($p.ExitCode)"; $j=Get-Content $r -Raw | ConvertFrom-Json; $j | select device_pipeline_prewarm,prepared,failed,error,recipe_seconds,cache_bytes | Format-List
