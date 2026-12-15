"""Jasper check of fht with select sets tied to constants, against the original, through papercuts'
own JasperBackend (clock clk, reset !reset as in the dataset run) from reset and from power-up."""
import asyncio, os, re, sys, json
from papercuts.backends.jasper import JasperBackend
from papercuts.utils import Design, Run

SRC = os.path.abspath("../_src/designs/opencores__fht/attempt5/outputs")
SETS = {"agent_1_6_7_9": {1, 6, 7, 9}, "only_9": {9}, "cegis_1_6_7": {1, 6, 7}}
here = os.path.abspath(".")
os.makedirs("lib", exist_ok=True)
golden = open(f"{SRC}/concrete_sources/fht.sv").read()
open("lib/fht.sv", "w").write(golden)
muxed = open(f"{SRC}/muxed_sources/fht_muxed.sv").read()

def candidate(on):
    # drop the select ports, declare them as constants, rename the module to the golden name
    m = re.sub(r",\s*input logic pc_sel0[^)]*\)", ")", muxed, count=1)
    m = m.replace("module fht_muxed", "module fht", 1)
    consts = "".join(f"    wire pc_sel{k} = 1'b{1 if k in on else 0};\n" for k in range(17))
    m = m.replace(");", ");\n" + consts, 1)
    return m

async def main():
    be = JasperBackend(clock=["clk"], reset="!reset", engines=8)
    be.prepare()
    out = {}
    for i, (name, on) in enumerate(SETS.items()):
        path = os.path.join(here, f"cand_{name}.sv")
        open(path, "w").write(candidate(on))
        g = Design("fht", os.path.join(here, "lib"))
        for mode in ("reset", "power_up"):
            run = Run(golden=g, candidate=g.override("fht", path), work_dir=os.path.join(here, f"w_{name}_{mode}"),
                      index=i, time_limit_s=1800)
            os.makedirs(run.work_dir, exist_ok=True)
            v = await (be._check(run) if mode == "reset" else be._check_from_power_up(run))
            open(os.path.join(run.work_dir, "jasper.out"), "w").write(run.output)
            out[f"{name}/{mode}"] = v
            print(name, mode, v, flush=True)
    json.dump(out, open("verdicts.json", "w"), indent=1)

asyncio.run(main())
