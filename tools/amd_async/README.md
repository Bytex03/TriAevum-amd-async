# Scripts del fork / Fork scripts

Scripts usados para compilar, medir y preparar este fork. **Las rutas son las del PC donde se hicieron**
(`D:\Port MM3d amd\...` en Windows, `/root/work` en WSL): hay que cambiarlas antes de usarlos.
No incluyen ni descargan la ROM ni datos del juego.

*Scripts used to build, measure and prepare this fork. Paths are hard-coded to the machine they were written on;
edit them first. They contain no ROM or game data and do not download any.*

| Carpeta / Folder | Qué hace / What it does |
|---|---|
| `compile/` | Compilación cruzada desde WSL Ubuntu 24.04. Orden: `setup.sh`, `descargas2.sh`, `ffx-prueba.sh`, `vcpkg.sh`, `vulkan-lib.sh`, `configure-full.sh`, `build-full.sh`. `setup.sh` necesita `MOONFALL_SOURCES` (tu `code.bin` y `exheader.bin`). `ffx-puente.sh` ejecuta el compilador de shaders de FidelityFX (.exe) desde WSL. |
| `measure/` | Pruebas con una partida guardada y resúmenes de la traza. |
| `recipes/` | Reconstrucción de recetas de pipelines. Referencia: depende de grabaciones locales que no se publican. |
| `jugar.vbs` | Abre el juego con el modo sin esperas activado. |
