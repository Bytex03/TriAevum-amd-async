# Carga una partida, captura SOLO la ventana del juego en los segundos dados y cierra sola
param([string]$Exe,[string]$Estado,[string]$Nombre,[int]$Segundos=22,[string]$En='5,6,8,18')
Add-Type -ReferencedAssemblies System.Drawing @'
using System;using System.Drawing;using System.Runtime.InteropServices;
public static class V{[StructLayout(LayoutKind.Sequential)]public struct R{public int L,T,Ri,B;}
[DllImport("user32.dll")]static extern bool GetClientRect(IntPtr h,out R r);[DllImport("user32.dll")]static extern bool PrintWindow(IntPtr h,IntPtr d,uint f);
public static string C(IntPtr h,string p){R r;GetClientRect(h,out r);if(r.Ri<10)return "sin ventana";using(var b=new Bitmap(r.Ri,r.B)){using(var g=Graphics.FromImage(b)){var d=g.GetHdc();PrintWindow(h,d,3);g.ReleaseHdc(d);}b.Save(p);return r.Ri+"x"+r.B;}}}
'@
$t='D:\Port MM3d amd\prueba'; $o='D:\Port MM3d amd\work\resultados'; $env:TRIAEVUM_STDERR_BUFFERED='1'; $env:TRIAEVUM_NRI_PIPELINE_TRACE='1'; $env:TRIAEVUM_SLOW_STEP_MS='30'
$p=Start-Process "$t\$Exe" -ArgumentList "--launch-profile `"$t\data\Moonfall_Curse.launch.json`" --load-state `"$t\data\savestates\$Estado`" --max-seconds $Segundos" -WorkingDirectory $t -RedirectStandardError "$o\$Nombre.txt" -RedirectStandardOutput "$o\$Nombre.out" -PassThru
$null=$p.Handle; $s=Get-Date
foreach($e in $En.Split(',')){ $d=[double]$e-((Get-Date)-$s).TotalSeconds; if($d -gt 0){Start-Sleep -Milliseconds ([int]($d*1000))}; $p.Refresh(); if(-not $p.HasExited){ "$e s: "+[V]::C($p.MainWindowHandle,"$o\$Nombre-$e.png") } }
if(-not $p.WaitForExit(($Segundos+60)*1000)){ 'NO SE CERRO'; Stop-Process -Id $p.Id -Force }; "$Nombre salida=$($p.ExitCode)"
