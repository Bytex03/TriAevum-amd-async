# AMD async pipelines (unofficial fork)

Unofficial fork of [TriAevum](https://github.com/coccofresco/TriAevum) by coccofresco and its contributors, based on
tag `moonfall-curse-v0.5.0-alpha.1` (`e54358f4`) and modified on 2026-12-22. Not affiliated with or endorsed by the
original authors, Nintendo or Grezzo. Same licence as upstream (`LICENSE`, `LICENSE_SCOPE.md`,
`THIRD_PARTY_NOTICES.md` are unchanged and still apply). Written with the help of Claude Code.

**No ROM, game data, save, recording or executable is included.** The game executable embeds code generated from the
user's own copy of the game, so it is not published either.

## English

**Problem.** On AMD under Windows the engine builds monolithic Vulkan pipelines. The first time something is drawn the
game waits for the driver, with freezes of up to several seconds.

**Change.** On by default in this fork (`TRIAEVUM_DEFER_PENDING_DRAWS=0` restores waiting):

- A 3D scene draw of the top screen whose pipeline is not ready is left out of that frame and compiled in the
  background. Objects may appear slightly late, the first time only.
- Such a draw first tries the engine's always-available ("uber") program, so it is seen while its own pipeline
  compiles. Those pipelines take about 1.5 s each here: the game records the ones it uses
  (`always_available_*.bin`, next to the pipeline cache) and creates them in the background at startup, 1-2 minutes
  the first time and about 0.1 s later. `TRIAEVUM_MONOLITHIC_UBER=0` disables it; `=2` draws only with them.
- UI, offscreen targets and native-memory replays (read back by the game) still wait, but the pipelines of a
  native-memory sequence are now requested together before it runs.
- Up to 6 preparation threads instead of 3.

**Fixes.**

- `kPicaShaderInstrumentationFeatureBits` left out bits 18, 20 and 21, so valid pipeline recipes were rejected.
- `--pipeline-prepare` used the pack's vertex shader instead of the title's built-in one, and did not enable
  variable rate shading, so it prepared pipelines the game never used.
- `oot3d_native_pica_variant_inventory.cpp` did not compile on Windows.

**Diagnostics.** `TRIAEVUM_SLOW_STEP_MS=30` also prints `TRIAEVUM_SLOW_FRAME`; `TRIAEVUM_STDERR_BUFFERED=1` buffers
the log (unbuffered lines to a file cost about 13 ms each here and distort measurements).

**Results.** One PC only (RX 7800 XT, Ryzen 7 5800X, Windows 11, driver 26.12.1). Play sessions followed different
routes, so they are indicative, not a benchmark:

| Session | Hitches over 200 ms | Worst |
|---|---|---|
| Waiting (distorted by logging) | 36 | 4.0 s |
| Deferred draws, clean log | 8 | 1.2 s |
| Plus grouped requests, about 9 minutes | 7 | 0.56 s |

**Limits.** Experimental. The game closed at every dawn because textures with a clamp-to-border wrap mode were not implemented; they are now,
with the border colour rounded to transparent, black or white. A draw that cannot be bound is skipped and its reason logged
(`NRI PICA draw skipped`) instead of ending the game. A first load with nothing compiled still stops for about 15 s. Short hitches remain in new
areas. The DLSS module was not built. Only 12 test programs related to the changes were run; they pass. The first visit to an area may
still need an always-available pipeline not recorded yet: those objects appear late.

## Español

**Problema.** En AMD con Windows el motor crea pipelines monolíticas. La primera vez que se dibuja algo, el juego
espera al driver y se congela, a veces varios segundos.

**Cambio.** Activado de serie en este fork (`TRIAEVUM_DEFER_PENDING_DRAWS=0` lo apaga): si la pipeline de un dibujo de la escena 3D no
está lista, ese dibujo se omite en ese fotograma y se compila en segundo plano. Algún objeto puede aparecer un poco
tarde, solo la primera vez. Los menús y las imágenes que el juego vuelve a leer siguen esperando, pero sus pipelines
se encargan juntas. Se usan hasta 6 hilos en vez de 3.
Antes de omitirlo se intenta dibujar con el shader universal del motor. El juego apunta los que usa y los prepara al
arrancar (1-2 minutos la primera vez, en segundo plano). `TRIAEVUM_MONOLITHIC_UBER=0` lo apaga.

**Arreglos, resultados y límites:** los de la sección en inglés. Es experimental y está probado en un solo PC.

**Compilar y usar:** los scripts están en [`tools/amd_async`](../tools/amd_async/README.md). Hace falta tu propia
copia legal del juego.
