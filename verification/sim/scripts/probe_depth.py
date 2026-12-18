"""Check the nominal option-1 stage count (2 stages, HDS DEC-013) against both library branches."""

import argparse
import json
import os
import shutil
import subprocess
import time
from datetime import datetime, timezone
from pathlib import Path

from qualify import CAP, GIB, ROOT, require_executable, sha256, verilator_build_commands


LIBRARY_FILES = (
    "rtl_lib/m_vlsit_afifo_cell_sync.sv",
    "rtl_cells/VLSIT_CELL_SYNC_DFF_RN.sv",
)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--verilator", default="verilator_bin" if os.name == "nt" else "verilator")
    parser.add_argument("--cxx", default="g++")
    parser.add_argument("--verilator-root", type=Path)
    parser.add_argument("--common", type=Path, default=ROOT.parents[2] / "000_Common")
    args = parser.parse_args()
    verilator = require_executable(args.verilator)
    cxx = require_executable(args.cxx)
    tool_root = (args.verilator_root or verilator.parent.parent / "share" / "verilator").resolve()
    include = tool_root / "include"
    if not (include / "verilated.cpp").is_file():
        raise SystemExit(f"Verilator runtime not found in {include}")
    before = shutil.disk_usage(ROOT).free
    if before < 2 * GIB + CAP:
        raise SystemExit("Diagnostic exceeds available disk budget")
    test = ROOT / "tests/probe_ahs2_depth1.sv"
    inputs = [test, *[args.common.resolve() / name for name in LIBRARY_FILES]]
    run = ROOT / "runs" / datetime.now(timezone.utc).strftime("depth1_probe_%Y%m%dT%H%M%S_%fZ")
    (run / "sources").mkdir(parents=True)
    for source in inputs:
        shutil.copy2(source, run / "sources" / source.name)
    shutil.copy2(__file__, run / "sources/probe_depth.py")
    shutil.copy2(ROOT / "scripts/qualify.py", run / "sources/qualify.py")
    env = os.environ.copy()
    env["VERILATOR_ROOT"] = str(tool_root)
    env["PATH"] = os.pathsep.join((str(cxx.parent), str(verilator.parent), env["PATH"]))
    records = {}
    start = time.monotonic()
    for branch, defines in (("nominal", ["-DVLSIT_SYNTHESIS"]), ("meta_no_delay", [])):
        case = run / branch
        case.mkdir()
        generate, compile_generated, binary = verilator_build_commands(
            verilator, cxx, include, case, "probe_ahs2_depth1",
            [f"../sources/{path.name}" for path in inputs], defines, trace=True)
        execute = [binary, "+AFIFO_MSYNC_SEED=1", "+AFIFO_MSYNC_EN=0", "+verilator+seed+1"]
        result = {"cwd": str(case), "commands": [], "verdict": "compile_failed"}

        def invoke(name, command, timeout):
            with (case / f"{name}.log").open("wb") as stream:
                record = {"name": name, "command": [str(arg) for arg in command], "timeout_s": timeout}
                result["commands"].append(record)
                try:
                    process = subprocess.run(record["command"], cwd=case, env=env, timeout=timeout,
                                             stdout=stream, stderr=subprocess.STDOUT)
                    record["exit_code"] = process.returncode
                except subprocess.TimeoutExpired:
                    record["exit_code"] = None
                    record["timeout"] = True
            return record["exit_code"]

        gen_code = invoke("generate", generate, 60)
        compile_code = invoke("compile", compile_generated(), 120) if gen_code == 0 else gen_code
        if compile_code == 0:
            run_code = invoke("run", execute, 15)
            output = (case / "run.log").read_text(encoding="utf-8", errors="replace")
            if run_code == 0 and "DEPTH1_PASS" in output:
                verdict = "passed"
            elif run_code != 0 and "CHK_DEPTH_1 " in output:
                verdict = "stage_count_mismatch"
            else:
                verdict = "unexpected_failure"
            result["verdict"] = verdict
        records[branch] = result
        print(f"{branch}: {result['verdict']}")
    usage = {
        "elapsed_s": round(time.monotonic() - start, 3), "free_disk_before": before,
        "free_disk_after": shutil.disk_usage(ROOT).free,
        "output_bytes_before_metadata": sum(path.stat().st_size for path in run.rglob("*") if path.is_file()),
        "process_cpu_and_ram": "not_measured",
        "waveform": {"files": [str(path.relative_to(run)) for path in run.rglob("*.vcd")],
                     "scope": ["clk", "rst_n", "data", "synced"], "time_limit_ns": 40},
    }
    (run / "resource_usage.json").write_text(json.dumps(usage, indent=2) + "\n", encoding="utf-8")
    hashes = {str(path.relative_to(run)): sha256(path) for path in run.rglob("*") if path.is_file()}
    (run / "diagnostic.json").write_text(json.dumps({"seed": 1, "results": records, "sha256": hashes},
                                                   indent=2) + "\n", encoding="utf-8")
    print(run)
    return 0 if all(record["verdict"] == "passed" for record in records.values()) else 1


if __name__ == "__main__":
    raise SystemExit(main())
