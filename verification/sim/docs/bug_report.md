# AHS2 bug report

| Item | Value |
|---|---|
| Document | `verification/sim/docs/bug_report.md` |
| IP | Async 2-Phase Handshake, `m_vlsit_ahs2_top`, VLSIT-AHS2-SPEC v0.1 and G0 decisions |
| Version | 0.3 |
| Date | 2026-12-18 |
| Status | All bugs closed |
| Author | Codex (GPT-6), AI-assisted |
| Companion documents | [G3 review](00_plan/g3_review.md), [depth diagnostic](../runs/depth1_probe_20261218T130508_761728Z/diagnostic.json) |

**How to read this report.** The recorded result is a focused test of the shared synchronizer primitive. The design owner decides the resolution. Original sources, logs and waveforms are retained with the run.

## 1. Index

| Bug ID | Title | Severity | Classification | Proposed action | Engineer Confirmation | Status |
|---|---|---|---|---|---|---|
| BUG-001 | Option 1 uses two sampling stages | High | Specification defect | Update document | Update document | Closed |

## 2. Summary

| Item | Count |
|---|---:|
| Bugs | 1 |
| Critical | 0 |
| High | 1 |
| Medium | 0 |
| Low | 0 |
| Pending confirmation | 0 |
| Engineer confirmed | 1 |
| Closed | 1 |

## 3. Bugs

### BUG-001 Option 1 uses two sampling stages

| Field | Value |
|---|---|
| ID | BUG-001 |
| Title | Option 1 uses two sampling stages |
| Level | Block dependency |
| Found by | CHK_DEPTH_1 stage-count probe |
| Testcase | `probe_ahs2_depth1`, `PARA_AFIFO_CELL_TYPE=1`, plain library cells and behavioral model with aperture delays disabled |
| Seed | 1 with synchronizer delay disabled |
| Log | `verification/sim/runs/depth1_probe_20261218T130508_761728Z/nominal/run.log:2` and `verification/sim/runs/depth1_probe_20261218T130508_761728Z/meta_no_delay/run.log:3` |
| Reproduction | From `verification/sim/`, run `python scripts/probe_depth.py --verilator C:/Tools/oss-cad-suite/bin/verilator_bin.exe --cxx C:/Users/PC/Tools/msys64/ucrt64/bin/g++.exe`. The run receipt retains exact generation, compile and execute arguments. |
| Symptom | Input was high before the 15 ns sample. Output was still zero after that edge and became one after the 25 ns edge. |
| Expected | REQ-CLK-003 and the CDC-001/002 descriptions specify one stage when depth is 1. G0 Q5 retains depth 1 in the digital campaign. |
| Root-cause analysis | The source and destination pass the AHS2 setting through unchanged at `rtl/m_vlsit_ahs2_src.sv:90` and `rtl/m_vlsit_ahs2_dst.sv:147`. Library option 1 selects two cascaded flip-flops at `000_Common/rtl_lib/m_vlsit_afifo_cell_sync.sv:57`. The behavioral branch also sets `SIM_STAGE` to 2 for that option at `000_Common/rtl_lib/m_vlsit_afifo_cell_sync.sv:107`. |
| Evidence | [Nominal waveform](../runs/depth1_probe_20261218T130508_761728Z/nominal/depth1.vcd) and [behavioral waveform](../runs/depth1_probe_20261218T130508_761728Z/meta_no_delay/depth1.vcd), signals `clk`, `rst_n`, `data` and `synced`, 10–26 ns. Both runs record `DEPTH1_SAMPLE first_edge=0 second_edge=1`. After the contract update the probe expects 2 stages; re-run `runs/depth1_probe_20261218T131838_812894Z` on the unchanged RTL passes both branches (`nominal` and `meta_no_delay`: `first_edge=0 second_edge=1 expected_first=0 expected_second=1`, `DEPTH1_PASS`). |
| Classification | Specification defect (reclassified from RTL defect by the engineer on 2026-12-18) |
| Confidence | FACT, observed at the primitive and traced through the block's parameter wiring |
| Severity | High, the configured depth changes the specified nominal latency in both transfer directions |
| Proposed action | Update document. Engineer decision 2026-12-18: keep the RTL and the shared wrapper, and correct the specification so that option 1 is two flip-flop stages. Original proposal: Fix RTL. Review an AHS2-specific single-stage mapping or an explicitly supported library option that preserves the shared wrapper's existing consumers. Re-run the retained probe with a first-edge capture, then verify both directions in the block campaign. |
| Conclusion | The delivered dependency adds one nominal receiving edge at depth 1. Coverage closure must keep the associated requirement open unless the implementation or the approved contract changes. |
| Engineer Confirmation | Update document |
| Engineer | Nguyen Quan |
| Date | 2026-12-18 |
| Resolution | Reclassified as a specification defect. The RTL is correct: library option 1 of `m_vlsit_afifo_cell_sync` is two D flip-flop cells in series (2 stages), and `m_vlsit_ahs2_src.sv:90` and `m_vlsit_ahs2_dst.sv:147` map `PARA_AHS2_SYNC_TYPE` to it as REQ-CLK-003 requires. A single-stage option would give no metastability margin and would change a wrapper that other IPs share. Revised `spec/VLSIT_ASYNC_2_PHASE_HANDSHAKE_HDS.md` (not yet committed): FEAT-006, scope 1.2, protocol table, REQ-CLK-003, hierarchy table, CDC-001, CDC-002, `PARA_AHS2_SYNC_TYPE` row, EXC-002, EXC-004 and DEC-007 now give N = 2, 2, 3, 4 stages for values 1 to 4, and new DEC-013 records the decision. No RTL change. Traceability plan revised: G0 Q5 marked superseded in `00_plan/verification_plan.md` and `00_plan/signoff.md`; `00_plan/dv_spec.md` risk 2 and limits; `00_plan/vplan.csv` REQ-CLK-003 stimulus and REQ-PD-001 (blocked to planned); `00_plan/g3_review.md`; `verification/sim/README.md`. `tests/probe_ahs2_depth1.sv` now expects 2 stages and passes in run `depth1_probe_20261218T131838_812894Z`. Files not yet committed. |
| Status | Closed |

## 4. Closing rules

Record the approved implementation revision and fail-before and pass-after run IDs for an RTL fix. Record the revised specification and traceability plan for a contract update. A waiver needs its own approval and expiry. An unresolved decision stays open.
