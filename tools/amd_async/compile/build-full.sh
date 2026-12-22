#!/bin/bash
# Compila el motor (y los módulos que use). La salida va a logs/build-full.log
W=/root/work; export TRIAEVUM_LLVM_MINGW_ROOT=$W/llvm-mingw-20260519-ucrt-ubuntu-22.04-x86_64 TRIAEVUM_BUILD_ROOT=$W PATH=$W/venv/bin:$PATH
s=$(date +%s); ninja -C $W/build-full -j12 -k 20 "${@:-triaevum_public_runtime}" > $W/logs/build-full.log 2>&1; r=$?
echo "exit=$r $(( $(date +%s)-s ))s"; grep -E 'error:|FAILED:|ninja: (error|build stopped)' $W/logs/build-full.log | cut -c1-260 | sort | uniq -c | head -30; tail -1 $W/logs/build-full.log | cut -c1-200; exit $r
