' Abre Moonfall Curse (copia) con el arreglo de los tirones y sin grabar nada.
' No cambiar el nombre ni la carpeta de frio_g.exe: el driver de AMD perderia lo ya compilado.
Set sh = CreateObject("WScript.Shell")
carpeta = CreateObject("Scripting.FileSystemObject").GetParentFolderName(WScript.ScriptFullName)
sh.CurrentDirectory = carpeta
Set entorno = sh.Environment("PROCESS")
entorno("TRIAEVUM_DEFER_PENDING_DRAWS") = "1"
entorno("TRIAEVUM_STDERR_BUFFERED") = "1"
sh.Run """" & carpeta & "\frio_g.exe"" --launch-profile """ & carpeta & "\data\Moonfall_Curse.launch.json""", 1, False
