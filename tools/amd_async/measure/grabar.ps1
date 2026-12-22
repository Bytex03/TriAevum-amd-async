# Graba una sesion (recetas y shaders usados) con la COPIA de pruebas. Sale de la ROM: no subir a git.
# -Segundos 0 = hasta que se cierre el juego (para jugar a mano).
param([string]$Exe='Moonfall_propio.exe',[string]$Estado='state-2026-12-22_04-14-03.oot3dsav',[int]$Segundos=30,[string]$Nombre='s1',[switch]$Esperar,[switch]$Perfil)
$t='D:\Port MM3d amd\prueba'; $o="D:\Port MM3d amd\work\grabaciones\$Nombre"
if(Test-Path $o){ "ya existe $o; usa otro nombre"; exit 1 }
New-Item -ItemType Directory -Force $o | Out-Null
# Sin -Esperar, el juego no se para por una pipeline que falte: ese objeto aparece un poco tarde.
$env:TRIAEVUM_DEFER_PENDING_DRAWS=$(if($Esperar){'0'}else{'1'})
$env:TRIAEVUM_STDERR_BUFFERED='1'; $env:TRIAEVUM_NRI_PIPELINE_TRACE='1'; $env:TRIAEVUM_SLOW_STEP_MS='30'
$env:OOT3D_PICA_RAW_DRAWS="$o\raw-draws.jsonl"; $env:OOT3D_PICA_VARIANT_REQUESTS="$o\variant-requests.jsonl"; $env:OOT3D_PICA_PIPELINE_INVENTORY="$o\session-pipelines.json"
$a="--launch-profile `"$t\data\Moonfall_Curse.launch.json`""
if($Estado){ $a+=" --load-state `"$t\data\savestates\$Estado`"" }
if($Perfil){ $a+=" --profile-a32-runtime" }
if($Segundos -gt 0){ $a+=" --max-seconds $Segundos" }
$p=Start-Process "$t\$Exe" -ArgumentList $a -WorkingDirectory $t -RedirectStandardError "$o\traza.txt" -RedirectStandardOutput "$o\salida.txt" -PassThru
$null=$p.Handle
if($Segundos -gt 0){ if(-not $p.WaitForExit(($Segundos+120)*1000)){ "NO SE CERRO: detengo mi proceso $($p.Id)"; Stop-Process -Id $p.Id -Force } } else { $p.WaitForExit() }
"$Nombre salida=$($p.ExitCode)"
Get-ChildItem $o | %{ "{0} {1:n0}" -f $_.Name,$_.Length }
Select-String -Path "$o\traza.txt" -Pattern 'INVENTORY pipelines|FATAL|DEVICE_FAULT|terminate' | select -First 5 | %{ $_.Line.Substring(0,[Math]::Min(200,$_.Line.Length)) }
