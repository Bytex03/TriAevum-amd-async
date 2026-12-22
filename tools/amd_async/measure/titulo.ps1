# Abre el juego sin partida (pantalla de titulo) unos segundos y lo cierra solo
param([string]$Exe,[string]$Nombre,[int]$Segundos=60)
$t='D:\Port MM3d amd\prueba'; $o='D:\Port MM3d amd\work\resultados'; $env:TRIAEVUM_STDERR_BUFFERED='1'; $env:TRIAEVUM_NRI_PIPELINE_TRACE='1'
$p=Start-Process "$t\$Exe" -ArgumentList "--launch-profile `"$t\data\Moonfall_Curse.launch.json`" --max-seconds $Segundos" -WorkingDirectory $t -RedirectStandardError "$o\$Nombre.txt" -RedirectStandardOutput "$o\$Nombre.out" -PassThru
$null=$p.Handle; if(-not $p.WaitForExit(($Segundos+60)*1000)){ 'NO SE CERRO'; Stop-Process -Id $p.Id -Force }; "titulo salida=$($p.ExitCode)"
