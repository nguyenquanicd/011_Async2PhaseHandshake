"""Build and qualify the AHS2 verification oracles with specification-derived traces."""

import argparse
import hashlib
import json
import os
import platform
import shutil
import subprocess
import time
from datetime import datetime, timezone
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
INPUTS = (
    "env/ahs2_protocol_checker.sv",
    "env/ahs2_scoreboard.sv",
    "env/ahs2_coverage.sv",
    "tests/qualify_ahs2_oracles.sv",
)
TOP = "qualify_ahs2_oracles"
FAULTS = {
    "reset": "CHK_RESET_CLEAR",
    "idle_accept": "CHK_ACCEPT_GATE",
    "launch_while_busy": "CHK_LAUNCH_GATE",
    "early_complete": "CHK_EARLY_COMPLETION",
    "corrupt_payload": "CHK_PAYLOAD_MISMATCH",
    "duplicate_accept": "CHK_UNEXPECTED_ACCEPT",
    "return_changes": "CHK_RETURN_STABILITY",
    "bad_held_return": "CHK_RETURN_VALUE",
    "missing_accept": "CHK_UNDRAINED",
}
GIB = 1024**3
CAP = 512 * 1024**2


def sha256(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def require_executable(value):
    resolved = shutil.which(value)
    if not resolved:
        raise SystemExit(f"Executable not found: {value}")
    return Path(resolved).resolve()


def verilator_build_commands(verilator, cxx, include, run, top, sources, defines=(), trace=False):
    generator = [verilator, "--cc", "--main", "--timing", "--assert",
                 "--top-module", top, "--Mdir", "obj_dir", *defines, *sources]
    runtimes = ["verilated.cpp", "verilated_threads.cpp", "verilated_timing.cpp"]
    compiler = [cxx, "-std=c++20", "-O0", "-pthread", "-DVL_TIME_CONTEXT",
                "-I", include, "-I", include / "vltstd", "-I", "obj_dir"]
    if trace:
        generator.append("--trace-vcd")
        compiler.extend(("-DVM_TRACE=1", "-DVM_TRACE_VCD=1"))
        runtimes.append("verilated_vcd_c.cpp")
    binary = run / ("simulate.exe" if os.name == "nt" else "simulate")

    def compile_generated():
        generated = sorted((run / "obj_dir").glob(f"V{top}*.cpp"))
        if not generated:
            raise RuntimeError("Verilator produced no C++ sources")
        return [*compiler, *generated, *[include / source for source in runtimes], "-o", binary]

    return generator, compile_generated, binary


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--verilator", default="verilator_bin" if os.name == "nt" else "verilator")
    parser.add_argument("--cxx", default="g++")
    parser.add_argument("--verilator-root", type=Path)
    args = parser.parse_args()
    verilator = require_executable(args.verilator)
    cxx = require_executable(args.cxx)
    verilator_root = (args.verilator_root or verilator.parent.parent / "share" / "verilator").resolve()
    include = verilator_root / "include"
    if not (include / "verilated.cpp").is_file():
        raise SystemExit(f"Verilator headers and runtime not found in {include}")

    initial_disk = shutil.disk_usage(ROOT).free
    if initial_disk < 2 * GIB + CAP:
        raise SystemExit("Qualification exceeds available disk budget")
    run_id = datetime.now(timezone.utc).strftime("qualification_%Y%m%dT%H%M%S_%fZ")
    run = ROOT / "runs" / run_id
    run.mkdir(parents=True)
    sources = run / "sources"
    sources.mkdir()
    shutil.copy2(__file__, sources / "qualify.py")
    for relative in INPUTS:
        dst = sources / relative
        dst.parent.mkdir(exist_ok=True)
        shutil.copy2(ROOT / relative, dst)
    env = os.environ.copy()
    env["VERILATOR_ROOT"] = str(verilator_root)
    env["PATH"] = os.pathsep.join((str(cxx.parent), str(verilator.parent), env["PATH"]))
    records = []
    verdicts = {}
    started = time.monotonic()
    failure = None

    def run_command(name, command, timeout, check=True):
        output = run / f"{name}.log"
        record = {"command": [str(item) for item in command], "cwd": str(run),
                  "timeout_s": timeout, "log": output.name}
        records.append(record)
        before = time.monotonic()
        with output.open("wb") as stream:
            result = subprocess.run(record["command"], cwd=run, env=env, timeout=timeout,
                                    stdout=stream, stderr=subprocess.STDOUT, check=False)
        record.update(returncode=result.returncode, elapsed_s=round(time.monotonic() - before, 3))
        if check and result.returncode != 0:
            raise RuntimeError(f"{name} failed, see {output}")
        return result.returncode, output.read_text(encoding="utf-8", errors="replace")

    try:
        run_command("verilator_version", [verilator, "--version"], 10)
        run_command("compiler_version", [cxx, "--version"], 10)
        generate, compile_generated, executable = verilator_build_commands(
            verilator, cxx, include, run, TOP, [Path("sources") / relative for relative in INPUTS])
        run_command("generate", generate, 60)
        run_command("compile", compile_generated(), 120)
        exit_code, output = run_command("known_good", [executable, "+verilator+seed+1"], 10)
        verdicts["known_good"] = exit_code == 0 and "QUALIFICATION_PASS" in output
        for fault, signature in FAULTS.items():
            code, output = run_command(fault, [executable, f"+FAULT={fault}", "+verilator+seed+1"],
                                       10, check=False)
            verdicts[fault] = code != 0 and signature in output and "QUALIFICATION_PASS" not in output
        if not all(verdicts.values()):
            raise RuntimeError(f"Incorrect qualification verdicts: {verdicts}")
    except (OSError, RuntimeError, subprocess.TimeoutExpired) as exc:
        failure = str(exc)
    finally:
        usage = {
            "wall_s": round(time.monotonic() - started, 3),
            "cpu_and_ram": {"status": "not_measured", "reason": "Process tree counters unavailable in this runner"},
            "free_disk_before": initial_disk, "free_disk_after": shutil.disk_usage(ROOT).free,
            "proposed_output_cap_bytes": CAP,
            "output_bytes_before_metadata": sum(p.stat().st_size for p in run.rglob("*") if p.is_file()),
            "waveform": {"status": "not_captured", "reason": "Untimed checker-vector self-test without a DUT"},
        }
        (run / "resource_usage.json").write_text(json.dumps(usage, indent=2) + "\n", encoding="utf-8")
        artifact_hashes = {str(path.relative_to(run)): sha256(path)
                           for path in sorted(run.rglob("*")) if path.is_file()}
        receipt = {
            "run_id": run_id, "seed": 1, "os": platform.platform(), "commands": records,
            "replay_args": {"verilator": str(verilator), "verilator_root": str(verilator_root), "cxx": str(cxx)},
            "verdicts": verdicts, "failure": failure, "sha256": artifact_hashes,
            "artifacts_authored_with_ai": ["sources/qualify.py", *[f"sources/{p}" for p in INPUTS]],
        }
        (run / "qualification.json").write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
    print(f"{'PASS' if not failure else 'FAIL'} {run}")
    if failure:
        print(failure)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
