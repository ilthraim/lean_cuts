#!/bin/sh
# Differential test of every problem against btorsim (build/difftest.py), and of every amount
# problem against builds of the same design muxed with random amounts (seeds 1 and 2), as
# build/amount_problems.py does when it creates them. Prints one line per check; the last run's
# output is kept in results/difftest.txt.
#   PAPERCUTS_WORKSPACE=... sh build/difftest_all.sh > results/difftest.txt
cd "$(dirname "$0")/.."
PC_PY="$PAPERCUTS_WORKSPACE/papercuts/.venv/bin/python"
fail=0
for n in $(python3 -c "import json; print(' '.join(json.load(open('problems/index.json'))))"); do
  d=problems/$n
  set -- "$d/miter.btor" "$d/miter.info" "$n" --traces "${TRACES:-10}" --cycles "${CYCLES:-12}"
  [ -f "$d/meta.json" ] && set -- "$@" --meta "$d/meta.json"
  amt=$(python3 -c "import json; print(int(json.load(open('problems/index.json'))['$n'].get('build') == 'rebuild_max'))")
  [ "$amt" = 1 ] && set -- "$@" --amount-fields
  out=$(python3 build/difftest.py "$@" 2>&1) || { fail=1; echo "$out" | tail -8; }
  echo "$out" | tail -1
  if [ "$amt" = 1 ] && [ -n "$(python3 -c "import json; i=json.load(open('problems/index.json'))['$n']; print(i.get('kind') == 'dataset' and 'Amt' in '$n' and 'Qnr' not in '$n' or '')")" ]; then
    design=$(python3 -c "import json; print(json.load(open('problems/index.json'))['$n']['design'])")
    for seed in 1 2; do
      "$PC_PY" build/amount_build.py "$design" --mode rand --seed "$seed" > /dev/null 2>&1 \
        && "$PC_PY" build/real_miter.py "$design" --rebuilt work/rebuild_rand > /dev/null 2>&1 \
        || { fail=1; echo "$n: rand seed $seed: rebuild failed"; continue; }
      rd="work/$design@rebuild_rand"
      rb=$(python3 -c "import json; print(json.load(open('$rd/meta.json'))['btor'])")
      ri=$(python3 -c "import json; print(json.load(open('$rd/meta.json'))['info'])")
      out=$(python3 build/difftest.py "$@" --seed "$seed" --ref-btor "$rb" --ref-info "$ri" --ref-meta "$rd/meta.json" 2>&1) \
        || { fail=1; echo "$out" | tail -8; }
      echo "$n (rand seed $seed): $(echo "$out" | tail -1 | cut -d' ' -f2-)"
    done
  fi
done
exit $fail
