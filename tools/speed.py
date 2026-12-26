#!/usr/bin/env python3
"""Compares builds of the `blu` command on the scripts in `tools/speed`.

    tools/speed.py OLD NEW...

On macOS it counts instructions and processor cycles, which hold steady on a busy computer, and elsewhere
processor time. It takes the best of several rounds, in which the builds take turns. The scripts must print the same with each build.
"""

from pathlib import Path
import math
import re
import resource
import subprocess
import sys

SCRIPTS = sorted((Path(__file__).parent / "speed").glob("*.luau"))
ROUNDS = 7
MAC = sys.platform == "darwin"


def run(build: str, script: Path) -> tuple[str, dict[str, float]]:
    command = [build, "run", "--steps", "100000000000", "--memory", "2G", str(script)]
    before = resource.getrusage(resource.RUSAGE_CHILDREN)
    done = subprocess.run((["/usr/bin/time", "-l"] if MAC else []) + command, capture_output=True, text=True)
    after = resource.getrusage(resource.RUSAGE_CHILDREN)
    if done.returncode != 0:
        sys.exit(f"{build} failed on {script.name}: {done.stderr}")
    if not MAC:
        return done.stdout, {"ms": 1000 * (after.ru_utime + after.ru_stime - before.ru_utime - before.ru_stime)}
    count = lambda name: int(re.search(rf"(\d+)\s+{name}", done.stderr)[1]) / 1e6
    return done.stdout, {"M instructions": count("instructions retired"), "M cycles": count("cycles elapsed")}


def main() -> None:
    builds = sys.argv[1:]
    if not builds:
        sys.exit(__doc__)
    best: dict[tuple[str, str, str], float] = {}
    for script in SCRIPTS:
        printed = set()
        for _ in range(ROUNDS):
            for build in builds:
                text, counts = run(build, script)
                printed.add(text)
                for unit, n in counts.items():
                    key = (unit, script.stem, build)
                    best[key] = min(best.get(key, math.inf), n)
        if len(printed) != 1:
            sys.exit(f"the builds disagree on {script.name}")
    for unit in dict.fromkeys(key[0] for key in best):
        print(f"\n{unit:16}" + "".join(f"{Path(b).name:>18}" for b in builds))
        for script in SCRIPTS:
            row = [best[unit, script.stem, b] for b in builds]
            print(f"{script.stem:16}" + "".join(f"{n:11.0f} {n / row[0]:5.2f}x" for n in row))
        means = [math.prod(best[unit, s.stem, b] / best[unit, s.stem, builds[0]] for s in SCRIPTS) ** (1 / len(SCRIPTS)) for b in builds]
        print(f"{'mean':16}" + "".join(f"{m:17.2f}x" for m in means))


main()
