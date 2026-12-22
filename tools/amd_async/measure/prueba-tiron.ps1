# Arranca la copia de pruebas con una partida guardada, la cierra sola y resume la traza.
# -Frio vacia la cache de pipelines DE LA COPIA (la guarda al lado). No toca la de AMD ni el juego instalado.
param([string]$Exe='Moonfall_Curse.exe',[string]$Estado='state-2026-12-22_04-14-03.oot3dsav',[int]$Segundos=40,[switch]$Frio,[string]$Nombre='prueba')
$t='D:\Port MM3d amd\prueba'; $o="D:\Port MM3d amd\work\resultados"; New-Item -ItemType Directory -Force $o | Out-Null
if($Frio){ Get-ChildItem "$t\data\cache\renderer\*.bin" -ErrorAction SilentlyContinue | %{ Move-Item $_.FullName "$o\$Nombre-$($_.Name)" -Force } }
$env:TRIAEVUM_STDERR_BUFFERED='1'; $env:TRIAEVUM_NRI_PIPELINE_TRACE='1'
$a="--launch-profile `"$t\data\Moonfall_Curse.launch.json`" --load-state `"$t\data\savestates\$Estado`" --max-seconds $Segundos --screenshot `"$o\$Nombre.bmp`""
$p=Start-Process "$t\$Exe" -ArgumentList $a -WorkingDirectory $t -RedirectStandardError "$o\$Nombre.txt" -RedirectStandardOutput "$o\$Nombre.out" -PassThru
$null=$p.Handle
if(-not $p.WaitForExit(($Segundos+90)*1000)){ "NO SE CERRO: detengo mi proceso $($p.Id)"; Stop-Process -Id $p.Id -Force }
"exe=$Exe salida=$($p.ExitCode)"
$l=Get-Content "$o\$Nombre.txt"
$c=$l | Select-String 'TRIAEVUM_NRI_PIPELINE_CREATE' | %{ [pscustomobject]@{vs=[regex]::Match($_,'vs=(\w+)').Groups[1].Value.Substring(0,6); ms=[double]::Parse([regex]::Match($_,' ms=([\d.]+)').Groups[1].Value,[cultureinfo]::InvariantCulture)} }
$c | group vs | %{ "{0}: n={1} total={2:n0} ms max={3:n0} >100ms={4}" -f $_.Name,$_.Count,($_.Group|measure ms -Sum).Sum,($_.Group|measure ms -Max).Maximum,@($_.Group|?{$_.ms -gt 100}).Count }
$h=$l | Select-String 'PRESENTATION_HITCH interval_ms=([\d.]+)' | %{ [double]::Parse($_.Matches[0].Groups[1].Value,[cultureinfo]::InvariantCulture) }
"parones >200 ms: $(@($h|?{$_ -gt 200}).Count)  peor: $(($h|measure -Max).Maximum) ms"
$l | Select-String 'FATAL|error|DEVICE_FAULT' | select -First 5
