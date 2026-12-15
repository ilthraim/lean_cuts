#!/bin/sh
# Regenerate every problem from problems/<Name>/ with the current emitter and difftest it against
# btorsim, the reference BTOR2 simulator (difftest.py writes PapercutsLean/Gen/<Name>.lean as it goes).
#   PAPERCUTS_WORKSPACE=... sh build/regen_all.sh [traces] [cycles]
set -e
cd "$(dirname "$0")/.."
PY="$PAPERCUTS_WORKSPACE/smt_ec/.venv/bin/python"
for n in $(python3 -c "import json; print(' '.join(json.load(open('problems/index.json'))))"); do
  d=problems/$n
  set -- "$d/miter.btor" "$d/miter.info" "$n" --traces "${TRACES:-10}" --cycles "${CYCLES:-12}"
  [ -f "$d/meta.json" ] && set -- "$@" --meta "$d/meta.json"
  python3 -c "import json,sys; sys.exit(json.load(open('problems/index.json'))['$n'].get('build') != 'rebuild_max')" \
    && set -- "$@" --amount-fields
  "$PY" build/difftest.py "$@" 2>&1 | tail -1
done
