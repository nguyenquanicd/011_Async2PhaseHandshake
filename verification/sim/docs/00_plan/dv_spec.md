# Async 2-Phase Handshake Design Verification Specification

| Field | Value |
|---|---|
| Device under test | `m_vlsit_ahs2_top` |
| Version | 0.1 |
| Issue | Design, gate G1 |
| Date | 2026-12-18 |
| Status | Draft for engineering review. Sign-off is recorded separately. |
| Author | Codex, artificial intelligence (AI) assisted planning |
| Companion documents | [Verification plan](verification_plan.md), [approval record](signoff.md), [vplan](vplan.csv) |
| Diagram source | `environment.drawio`, `testbench_structure.drawio`, `formal_option.drawio`, `scoreboard.drawio` |

**How to read this document.** Paths in code and tables are relative to the intellectual property (IP) directory unless a section names `verification/sim/` as its root. Historical facts cite sources read on 2026-12-18. Component names, interfaces, commands and tests below are proposals for review. No hardware or test source was changed to produce this issue. Sections 1–3 give the contract and options, 4–8 specify the recommended design, and 9–14 record inventory, evidence status and approval.

## 1. Introduction

### 1.1 Purpose

Specify a reusable block environment for checking two-phase request and acknowledge transfers, and for measuring the 100% coverage targets in the approved plan.

### 1.2 Scope

- In scope are the user-facing handshake, optional return payload, paired reset and recovery, independent clocks, legal configuration matrix, and nominal and modeled synchronizer behavior. See `spec/VLSIT_ASYNC_2_PHASE_HANDSHAKE_HDS.md:572` and [signoff.md](signoff.md).
- Out of scope for the simulation verdict are analog metastability, physical sign-off and system reset-controller qualification. The specification assigns physical assumptions and timing constraints to implementation and the reset controller to integration. These requirements have separate review obligations in the vplan. See `spec/VLSIT_ASYNC_2_PHASE_HANDSHAKE_HDS.md:294`, `spec/VLSIT_ASYNC_2_PHASE_HANDSHAKE_HDS.md:650`, and `spec/VLSIT_ASYNC_2_PHASE_HANDSHAKE_HDS.md:759`.

### 1.3 References

| Key | Revision and use |
|---|---|
| HDS | [VLSIT-AHS2-SPEC v0.1](../../../../spec/VLSIT_ASYNC_2_PHASE_HANDSHAKE_HDS.md), Sections 3, 6–8, 10, 12–15 and 17 |
| G0 | [Nguyen Quan's baseline and interpretation decisions](signoff.md) |
| PLAN | [Approved verification plan and targets](verification_plan.md) |

### 1.4 Abbreviations

HDS means Hardware Design Specification. DUT means design under test. RTL means register-transfer level. BFM means Bus Functional Model. CDC means clock-domain crossing, RDC means reset-domain crossing, DFT means design for test, and STA means static timing analysis. REQ identifies a requirement, TEST a specification scenario, SVA a SystemVerilog Assertion and COV a functional coverage group.

### 1.5 DUT boundary

| Item | Value |
|---|---|
| Top and contents | `m_vlsit_ahs2_top` with source, destination and two synchronizer wrappers. HDS Section 14.2, `spec/VLSIT_ASYNC_2_PHASE_HANDSHAKE_HDS.md:545`. |
| Configuration | One elaborated instance per run. Use the six named HDS configurations, endpoint-width tests and the depth, ready mode and return mode combinations from PLAN. HDS `spec/VLSIT_ASYNC_2_PHASE_HANDSHAKE_HDS.md:350`. |
| Environment side | Source producer, destination consumer, clocks and paired-reset controller. No software interface. HDS `spec/VLSIT_ASYNC_2_PHASE_HANDSHAKE_HDS.md:229` and `spec/VLSIT_ASYNC_2_PHASE_HANDSHAKE_HDS.md:303`. |
| Reset | Assert both active-low inputs asynchronously. Hold for at least two cycles of each clock, then release each on its domain's clock. Run either release order. HDS `spec/VLSIT_ASYNC_2_PHASE_HANDSHAKE_HDS.md:303`. |

### 1.6 Superseded documents

| Earlier material | Current location |
|---|---|
| `verification/docs/legacy_planREADME.md` and `verification/docs/verificationREADME.md` | Scope and traceability in Sections 1–2, testcase inventory in Section 9 |
| `verification/docs/simREADME.md` and `verification/docs/testsREADME.md` | Build and test-writing design in Sections 4 and 7, evidence in Section 8 |
| `verification/docs/modelsREADME.md` | Oracle contract in Section 8 |

## 2. Verification strategy

### 2.1 Goals

1. Check each accepted word against an independent queue of input samples and account for every launch.
2. Check source and destination edge rules, return modes, reset semantics and streaming restart with active property counters.
3. Exercise each explicit configuration and functional bin in the approved plan and retain the tool's code coverage point data.
4. Use formal safety properties for ordering and single-outstanding control, with covers and explicit clock assumptions.

### 2.2 Levels

| Level | Scope | Location | Tool and oracle |
|---|---|---|---|
| Oracle qualification | Known input/response traces and injected mismatches | `tests/` | Verilator, expected vectors and checker-failure signatures |
| Block | RTL interfaces, payload ordering and control | `tb/`, `env/` | Verilator, expected-data queue and edge checker |
| Formal | Toggle ordering, stability and no overlapping launch | `env/formal/` | SymbiYosys, specification-derived properties and covers |

### 2.3 Principles

Model payload expectations from observed input data. Check event eligibility separately from event observation. Qualify both layers with failing cases before crediting their verdicts. Preserve tool output, exact inputs and replay commands as separate evidence from AI-generated summaries.

### 2.4 Method allocation

| Specification group | Method and oracle | Status |
|---|---|---|
| REQ-FUNC-001 to 007 and REQ-IF-002 | Formal safety, ordered data scoreboard and edge checks | Planned |
| REQ-FUNC-008 to 009, REQ-IF-003 and REQ-PARAM-004 to 005 | Ready timing and return-mode checks | Planned |
| REQ-RESET-001 to 003 | Reset-phase checks and queue epoch checks | Planned |
| REQ-CLK-001 to 003, REQ-PARAM-001 to 003 and REQ-VER-001 | Branch and configuration runs, crossing and elaboration review | Planned |
| REQ-PERF-001 to 002 | Edge counts and timestamp comparison | Planned |
| REQ-FUNC-010, REQ-IF-001 and 004, REQ-ERR-001, REQ-RTL-001, REQ-DFT-001 and REQ-PD-001 | Structure, lint, physical and interface review | Planned |

### 2.5 Goals that drive the environment

The interface is the custom toggle handshake in HDS Section 6.3. Keep the queue model independent of RTL and reusable across width configurations. Attach the passive checker without source edits so a system harness can instantiate it separately. The [matrix](functional_matrix.md) defines five planned test families. Verilator, its coverage reader and SymbiYosys passed version discovery. Exact build flags, compile support and budget are pilot items. Team experience, delivery schedule, commercial licenses and integration test infrastructure are unknown.

### 2.6 Traceability

The generated table below is a summary by test family. `vplan.csv` is the source of each requirement, check and bin. Result receipts will add measured outcomes. The depth-1 physical budget identified at G0 no longer blocks REQ-PD-001: under HDS DEC-013 (BUG-001) value 1 has 2 stages and the same EXC-002/004 budget as value 2.

```powershell
Import-Csv verification/sim/docs/00_plan/vplan.csv | ForEach-Object {
    '| {0} | {1} | {2} | {3} | {4} |' -f $_.req_id,$_.test,$_.checker,$_.coverage_bin,$_.status
}
```

| Requirement | Testcases | Checks | Bin | Status |
|---|---|---|---|---|
| REQ-FUNC-001 | t_ahs2_stream | chk_exactly_once | bin_both_phases | planned |
| REQ-FUNC-002 | t_ahs2_stream | chk_launch_gate | bin_launch_and_busy | planned |
| REQ-FUNC-003 | t_ahs2_stream | chk_launch_sample | bin_change_during_flight | planned |
| REQ-FUNC-004 | t_ahs2_stream | chk_accept_capture_hold | bin_capture_and_hold | planned |
| REQ-FUNC-005 | t_ahs2_stream | chk_accept_gate | bin_accept_and_idle_ready | planned |
| REQ-FUNC-006 | t_ahs2_stream | chk_same_edge_relaunch | bin_completion_and_relaunch | planned |
| REQ-FUNC-007 | t_ahs2_stream | chk_pending_hold | bin_cov003_wait_lengths | planned |
| REQ-FUNC-008 | t_ahs2_modes | chk_return_value_hold | bin_cov004_return_modes | planned |
| REQ-FUNC-009 | t_ahs2_modes | chk_ready_qualifier | bin_cov005_ready_modes | planned |
| REQ-FUNC-010 | t_ahs2_static | chk_single_toggle_state | bin_toggle_structure_checked | planned |
| REQ-IF-001 | t_ahs2_static | chk_interface_ownership | bin_interface_checked | planned |
| REQ-IF-002 | t_ahs2_stream | chk_level_handshake | bin_held_request_and_ready | planned |
| REQ-IF-003 | t_ahs2_modes | chk_return_input_stability | bin_return_data_window | planned |
| REQ-IF-004 | t_ahs2_static | chk_port_and_timing_contract | bin_no_status_port_contract | planned |
| REQ-CLK-001 | t_ahs2_matrix | chk_independent_clocks | bin_ratios_and_phases | planned |
| REQ-CLK-002 | t_ahs2_static | chk_cdc_structure | bin_both_crossings_checked | planned |
| REQ-CLK-003 | t_ahs2_matrix | chk_sync_mapping | bin_cov002_depths | planned |
| REQ-RESET-001 | t_ahs2_reset | chk_reset_edges | bin_reset_release_orders | planned |
| REQ-RESET-002 | t_ahs2_reset | chk_reset_flush | bin_reset_idle_and_pending | planned |
| REQ-RESET-003 | t_ahs2_reset | chk_reset_contract | bin_paired_and_unilateral_reset | planned |
| REQ-PARAM-001 | t_ahs2_matrix | chk_request_width | bin_request_width_limits | planned |
| REQ-PARAM-002 | t_ahs2_matrix | chk_return_width | bin_return_width_limits | planned |
| REQ-PARAM-003 | t_ahs2_matrix | chk_depth_domain | bin_depth_default_min_max | planned |
| REQ-PARAM-004 | t_ahs2_modes | chk_ready_modes | bin_ready_direct_and_registered | planned |
| REQ-PARAM-005 | t_ahs2_modes | chk_return_modes | bin_return_disabled_transparent_held | planned |
| REQ-ERR-001 | t_ahs2_static | chk_no_error_interface | bin_no_error_contract | planned |
| REQ-PERF-001 | t_ahs2_stream | chk_roundtrip_deadline | bin_nominal_latency_examples | planned |
| REQ-PERF-002 | t_ahs2_stream | chk_no_extra_gap | bin_continuous_roundtrips | planned |
| REQ-RTL-001 | t_ahs2_static | chk_rtl_profile | bin_rule_and_lint_profiles | planned |
| REQ-VER-001 | t_ahs2_matrix | chk_branch_seed_results | bin_plain_and_three_meta_seeds | planned |
| REQ-DFT-001 | t_ahs2_static | chk_dft_structure | bin_dft_reviewed | planned |
| REQ-PD-001 | t_ahs2_static | chk_timing_contract | bin_sta_constraints_reviewed | blocked |

## 3. Environment options and the user's choice

### 3.1 Option summaries

#### Option A: SystemVerilog simulation-led harness with focused formal checks

Use one reusable SystemVerilog environment with active source and destination BFMs, passive protocol checking, an independent queue scoreboard and coverage counters. Reuse lessons and scenarios from the legacy testbench (`verification/env/verificationtb_ahs2.sv:357`). Its aligned-clock predictor is insufficient as the independent oracle for the planned varied phase and delay matrix (`verification/env/verificationtb_ahs2.sv:64`). Add a test by choosing one parameter profile and composing named scenario calls. Run focused formal on control safety and unreachable candidates.

![Option A environment](environment.svg)

#### Option B: Formal-led harness with thin payload simulation

Use a formal harness with symbolic clocks and bounded fairness assumptions as the primary control oracle. Reuse the formal properties and the independent word queue in a smaller simulation harness for full-width vectors, delay modeling and code coverage. Add a control case by adding a cover goal and its scope. Add a simulation case by registering vectors and the configuration in the testlist.

![Option B formal-led environment](formal_option.svg)

### 3.2 Comparison

| Criterion | Option A | Option B |
|---|---|---|
| Main oracle | Ordered scoreboard with edge assertions | Formal proofs and covers, plus payload scoreboard |
| Clock independence | Multiple explicit ratios, phases and coincident edges | Symbolic schedules under reviewed assumptions |
| Reset and recovery | Directed windows and fault diagnostics | Reset assumptions, covers and safety invariants |
| Metastability model | Seeded library branch | Abstract bounded delay in formal, seeded library branch in simulation |
| Full-width payloads | Simulated at endpoint widths | Simulated at endpoint widths to limit proof size |
| Code coverage | Instrumented campaign | Instrumented supplemental simulation |
| Functional coverage | Checked event bins | Property covers plus simulation bins |
| New testcase | Compose scenarios and configure profile | Add a cover or register supplemental vectors |
| Reuse | BFM, passive checker and scoreboard | Property set, constraints and thin simulation driver |
| Tools and dependencies | Verilator, Python and focused SymbiYosys | SymbiYosys and solver for primary proofs, plus Verilator and Python |
| Debug evidence | Named assertion failures and priority waveforms | Counterexamples, witness traces and simulation waveforms |

### 3.3 Recommendation

Choose Option A. The deliverable depends on measured simulator coverage, and the same harness can cover all ready and return configurations, async clock relationships, reset diagnostics and the seeded delay branch. Keep the focused control proofs and use their covers for reachability analysis.

### 3.4 User's choice

| Field | Value |
|---|---|
| Chosen option | A. SystemVerilog simulation-led harness with focused formal checks |
| Date and person | 2026-12-18, Nguyen Quan |
| Reason, verbatim | Choose option A so Verilator can measure coverage across all configurations and metastability seeds. |

## 4. Environment architecture

### 4.1 Block diagrams

![Environment and verdict flow](environment.svg)

*Figure 1. Environment and verdict flow for recommended Option A. [Editable source](environment.drawio).*

![Testbench structure](testbench_structure.svg)

*Figure 2. Testbench structure for recommended Option A. [Editable source](testbench_structure.drawio).*

Legend: blue components drive stimulus or control execution. Green components observe or check. Gold marks the DUT boundary. Arrows carry the labeled signals, events or commands. The protocol checker reads internal toggle and synchronized flags through verification-only probes.

### 4.2 Layers

The runner selects a configuration and declared seed. Each test composes library scenarios. BFMs own signal timing. The checker observes protocol edges, and the scoreboard judges payloads. The collector records bins only from checked observations.

### 4.3 File map

| Planned relative file | Role |
|---|---|
| `tb/tb_ahs2_cov.sv` | Named top, port signals and explicit verification attachments |
| `env/ahs2_clock_reset.svh` | Clock generation, clock-stop control and reset tasks |
| `env/ahs2_scenarios.svh` | Source and destination BFMs and scenario tasks |
| `env/ahs2_protocol_checker.sv` | Timing and ordering assertions, activity counters and event observation |
| `env/ahs2_scoreboard.sv` | Independent ordered payload comparison with reset epoch |
| `env/ahs2_coverage.sv` | Checked functional and assertion activity counters |
| `env/rtl.f`, `env/tb.f` | Retained design and verification source lists |
| `env/formal/ahs2.sby`, `env/formal/ahs2_properties.sv` | Focused formal safety checks |
| `tests/testlist.yaml`, `tests/t_ahs2_*.svh` | Campaign scope and scenario composition |
| `scripts/run.py` | Build/run, watchdog, evidence and coverage merge orchestration |

### 4.4 Configuration

| Field | Range or source | Default or effect |
|---|---|---|
| `PARA_AHS2_DATA_W`, `PARA_AHS2_ACK_DATA_W` | 1–1024, HDS `spec/VLSIT_ASYNC_2_PHASE_HANDSHAKE_HDS.md:154` | 32, with return width inherited from request width |
| `PARA_AHS2_SYNC_TYPE` | 1–4, HDS Section 8 | 2 |
| `PARA_AHS2_DST_MODE` | 0 direct or 1 registered, G0 Q3 | 0 |
| `PARA_AHS2_ACK_DATA_MODE` | 0 disabled, 1 transparent or 2 registered, G0 Q2 | 0 |
| `VLSIT_SYNTHESIS` | Plain-model branch selected by runner, HDS Section 15 | Enabled for nominal run |
| `--seed` | HDS Section 15 seeds 1–3 minimum for delay model | 1 for directed smoke |
| Clocks | HDS Section 13 example, plus alternate ratios and phases | 10 ns source and 25 ns destination in campaign configuration. Aligned 10 ns clocks for WF-001. |

### 4.5 Directory layout

`verification/sim/` is the replay root. Keep planned and reviewed files under `docs/00_plan/`, the exact compiled baseline under `dut/`, execution records under `runs/`, merged outputs under `coverage/` and immutable inputs under `snapshots/`.

### 4.6 Interfaces and signals

HDS v0.1 is the protocol source through the DUT ports (`spec/VLSIT_ASYNC_2_PHASE_HANDSHAKE_HDS.md:237`). Internal observations are checker inputs only.

| Signals | Width | Direction | Clock | Reset | Source → consumer |
|---|---|---|---|---|---|
| `i_clk_src`, `i_rst_n_src` | 1 each | DUT inputs | Source | Active low | Clock/reset task → DUT and checker |
| `i_req`, `i_data` | 1, request width | DUT inputs | Source | Active low | Source BFM → DUT, checker and scoreboard |
| `o_ack_data` | Return width | DUT output | Source observes, destination capture or transparent path | Mode dependent, G0 Q2 | DUT → checker |
| `i_clk_dst`, `i_rst_n_dst` | 1 each | DUT inputs | Destination | Active low | Clock/reset task → DUT and checker |
| `i_ack`, `i_ack_data` | 1, return width | DUT inputs | Destination | Active low | Destination BFM → DUT and checker |
| `o_data` | Request width | DUT output | Destination | Active low | DUT → scoreboard |
| `reg_req`, `w_ack_s`, `w_req_s`, `reg_ack` | 1 each | Internal read-only probes | Owning domain | Active low | DUT → protocol checker |
| Launch, accept, complete, reset epoch, payload samples | Event and parameter-width fields | Environment observation | Corresponding domain edge | Paired reset starts a new epoch | Protocol monitor → scoreboard and coverage |

### 4.7 Build flow

These are proposed commands. The runner will resolve paths relative to `verification/sim/`, compile the preserved design and library sources from its own filelists and create a new run folder for each invocation.

| Configuration | Filelist | Command | Tool |
|---|---|---|---|
| Any approved nominal profile | `env/rtl.f`, `env/tb.f` | `python scripts/run.py --config CFG-BASE --test t_ahs2_stream --branch nominal --seed 1` with the requested profile name | Verilator |
| Metastability profile | `env/rtl.f`, `env/tb.f` | `python scripts/run.py --config CFG-BASE --test t_ahs2_matrix --branch meta --seed 3` | Verilator |

## 5. Component description

### 5.1 tb_ahs2_cov

**Purpose.** Instantiate a single parameterized DUT, clock and reset tasks, BFMs and explicit verification attachments with one elaboration profile.

**Limitations.** The test top supplies simulation clocks and abstract board behavior. It has no physical clock tree or analog timing model.

**Internal diagram.** See Figure 2 for port wiring, probe attachment and scenario selection.

### 5.2 ahs2_clock_reset.svh

**Purpose.** Provide source and destination clocks with configurable timing, controlled destination stop, legal paired reset and scoped unilateral reset diagnostics. Only the clock/reset tasks drive clock and reset pins.

**Limitations.** The tasks model reset sequencing and pulse duration. They cannot qualify a system reset synchronizer.

**Internal diagram.** Not needed. Figure 1 shows the single active timing block and signal ownership.

### 5.3 ahs2_scenarios.svh

**Purpose.** Drive data away from the sampling edge and compose directed traffic, backpressure, reset and seeded traffic. Feed request and return patterns independently of observed DUT data.

**Limitations.** The BFM does not model pad timing or protect the system from invalid external waveforms. Intentional deviations are scheduled explicitly.

**Internal diagram.** Not needed. Figure 2 shows its attachment to the top and testcase input.

### 5.4 ahs2_protocol_checker

**Purpose.** Compare eligibility with observed toggle changes. Capture pre-edge qualifiers and post-update state separately. Report assertion IDs, failures and independent hit counts.

**Limitations.** Its internal toggle probes depend on the declared verification observation points. A port-only checker cannot distinguish accepts of identical payloads on this interface. Status messages do not satisfy the pass rule.

**Internal diagram.** Figure 1 shows the read-only probes and sampled events sent to the scoreboard.

### 5.5 ahs2_scoreboard

**Purpose.** Queue the source payload sampled at a verified launch edge and compare the queue head with `o_data` after each observed accept update. Check optional return payload separately against the chosen mode. Flush interrupted words only at legal paired-reset epochs and check that the queue drains.

**Limitations.** The scoreboard depends on correct event qualification for repeated identical words. The protocol assertions independently check that qualification.

**Internal diagram.** The reset epoch clears interrupted expectations. An empty queue at accept records an unexpected transaction.

![Scoreboard event and queue flow](scoreboard.svg)

### 5.6 ahs2_coverage

**Purpose.** Count checked functional events and assertion activity, including toggle parity, stall duration, selected configuration, ready and return modes, and precedence at reset boundaries.

**Limitations.** Counts show exercised points. Fault-detection quality is evaluated with qualification evidence.

**Internal diagram.** Not needed. It consumes checked event records and publishes counters.

### 5.7 run.py

**Purpose.** Freeze commands and tool metadata, apply watchdog and resource limits, invoke builds and runs, verify counters and merge valid point data.

**Limitations.** A tool version probe establishes availability only. The runner interface and Verilator build are not implemented at this issue.

**Internal diagram.** Figure 1 shows the runner's inputs and verdict role.

## 6. Methodology and reuse design

### 6.1 Methodology

Qualify the checker and scoreboard before traffic regression, using known-good traces and early accept, payload corruption and dropped-word traces. Start with the formal control obligations. Run the widest combined streaming case first. Vary phases, payload widths and ready delays in the seeded matrix. Keep the monitor and scoreboard active through all legal transaction phases.

### 6.2 Reuse design

A testcase selects a profile and calls the shared scenario API. Maintain timing, checking and fault controls in the environment layer. No environment changes from testcase implementation are recorded in this design issue.

### 6.3 Coverage strategy

| Metric | Target | Measurement |
|---|---|---|
| Functional bins | 100% planned applicable bins | Checked event counters and exact bin IDs |
| Code line, branch, expression and toggle | 100% reachable points per supported metric | Verilator raw coverage, per instance and configuration, plus compatible merged points |
| Other simulator code metrics | 100% reachable where instrumented | Record unsupported or inapplicable metrics with tool evidence |
| Assertions | Every applicable property exercised or formally discharged | Antecedent counters, failures, proofs and formal covers |
| Requirements | 100% planned obligations with passing evidence | Source-bound receipts and vplan closure |

- Merge: preserve raw per-run data. Merge compatible Verilator inputs with `verilator_coverage --write coverage/merged.dat` and the accepted inputs. Union checked functional bin IDs across approved configurations and seeds. Keep configuration-specific denominators visible.
- Exclusions require verification lead approval and an exact point ID, scope, reason and proof or review evidence in `coverage/coverage_report.md`. Retain the raw denominator.
- Fast closure: rank by new checked bins and defect detection per runtime, add directed cases for reachable holes and use formal analysis before requesting exclusions.

### 6.4 Regression and branches

Proposed pilot budgets are screening limits, subject to resource review before execution. The coverage targets are independent of the pilot budgets. See the [resource proposal](pilot_budget.md).

| Tier | Content | Seeds | Budget |
|---|---|---|---|
| Smoke | Nominal streaming and reset, representative mode checks | 1 | 30 s per simulation process |
| Nightly | All families for applicable nominal profiles | 1 | 30 s per simulation, build budget set from pilot |
| Full | Named and boundary profiles, branch campaigns, reviewed proofs | 1, 2, 3 for metastability | One concurrent job, watchdog per process, full budget set from pilot |

| Branch | Applies | Command or dependency |
|---|---|---|
| RTL nominal | Yes | Runner with `--branch nominal`, plain library models |
| Metastability | Yes | Runner with `--branch meta`, seeds 1–3 and branch label |
| Netlist | Pending | Requires netlist, qualified cell models and constraint flow. Plain library simulation is a separate RTL branch. |
| X-propagation | Pending | Requires a qualified four-state flow. Use only as additional evidence when available. |

## 7. How to write a test

### 7.1 File template

This proposed include defines a testcase flow after the named environment tasks are available.

```systemverilog
// ID: t_ahs2_stream. Priority: high. Configuration: CFG-BASE.
// Purpose: Check order, hold and immediate relaunch under destination stalls.
// Requirements: REQ-FUNC-001 through REQ-FUNC-007, REQ-PERF-002.
// Software flow: N/A because the IP has no registers. Reset, stream, stall,
// release ready, then drain every expected transaction.
// Checks: chk_launch_gate and chk_accept_gate compare eligibility on each
// domain edge. chk_pending_hold checks every stall edge. chk_exactly_once
// checks each accept and drain. chk_same_edge_relaunch checks the completion
// edge when request is high. Any mismatch fails immediately and a watchdog
// fails if drain does not complete inside the per-case edge budget.
// Oracle: Passive protocol checker and independent ordered scoreboard.
// Defect: duplicate, lost or overwritten word, or late streaming restart.
// Replay: python scripts/run.py --config CFG-BASE --test t_ahs2_stream --branch nominal --seed 1
// Waveform: t_ahs2_stream, linked by the run manifest.
task automatic run_case();
  paired_reset();
  stream_with_backpressure(100);
  drain_and_check();
endtask
```

### 7.2 Build-time configuration

Select parameters and branches through the runner. The test body selects a scenario and may not override the synchronizer branch or the expected-value policy.

### 7.3 Environment API

| API | Action and deadline |
|---|---|
| `paired_reset()` | Assert both resets, wait the required cycles, release per domain and check reset state |
| `stream_with_backpressure(count)` | Produce the commanded words and vary ready in the approved legal range. Enforce a computed edge budget per transfer. |
| `drain_and_check()` | Wait within the remaining watchdog budget, then check every expected word and the active checkpoint ledger |

### 7.4 Rules for a test

1. Drive inputs away from sampled edges and tie expected behavior to a specification requirement or approved decision.
2. Declare any contract violation before execution and scope its window. Use no internal DUT writes for the planned interface scenarios.
3. Propagate every checker mismatch to the run verdict and register the testcase, waveform and timeout in the testlist.

### 7.5 Worked example

Run the streaming testcase with request held high, changing the next input after each observed and verified launch. Drive the Chapter 15.3 legal stall duration bins individually, release effective ready, check that the held word is accepted first, then check that all remaining words retire with no extra launch bubble.

### 7.6 Running a test

From the replay root after implementation:

```powershell
python scripts/run.py --config CFG-BASE --test t_ahs2_stream --branch nominal --seed 1
```

The run prints the configuration, `SEED=1`, run folder and verdict.

### 7.7 Review checklist

| # | Question |
|---|---|
| 1 | Does the header name the requirements, configuration and timing sequence? |
| 2 | Does it name at least five distinct executable checks with triggers and deadlines? |
| 3 | Are expected values independent of DUT output? |
| 4 | Is the fault window scoped and are other checks still active? |
| 5 | Can the command replay the seed and produce the named waveform? |
| 6 | Is drain and bounded completion explicit? |

### 7.8 Testcase structure, randomization and self-checking

Initialize, reset, compose scenarios, drain, then print the checker ledger and verdict. One explicit seed drives all randomized values and is recorded before execution. Replay the same `--seed` with the same configuration and branch. Self-check every expected value during simulation and persist the counters for closure.

## 8. How correctness is ensured

### 8.1 Oracles

| Oracle | Expected behavior source | Reads | Detects | What it cannot detect |
|---|---|---|---|---|
| Protocol checker | HDS Sections 6 and 10, G0 decisions | Edges, input levels, toggle observations and reset | Illegal accepts, overlapping launch and wrong ready or reset behavior | Analog timing and metastability reliability |
| Payload scoreboard | HDS REQ-FUNC-003, 004 and 008 | Input samples at verified events and accepted data | Lost, duplicated, corrupted and reordered words | Defects that occur beyond the simulated cases |
| Formal assertions | HDS Section 5.4 invariants | Bounded digital controls under explicit assumptions | Reachable safety counterexamples | Behavior outside the assumptions and physical timing |

### 8.2 Qualification of the oracles

| Oracle | Planned qualification | Status |
|---|---|---|
| Edge checker | Known-good sequence plus early accept, missing toggle and wrong ready sample | Not run |
| Scoreboard | Known ordered vectors plus corruption, extra accept and missing drain | Not run |
| Formal properties | Known reachable covers and one seeded control fault per property family | Not run |

### 8.3 Allowance rule

Each diagnostic names the violated integration precondition, disallowed behavior, affected property IDs and exact reset or recovery window. Keep unaffected checks enabled and count all suppressed observations. Resume all checks after paired-reset recovery.

### 8.4 Pass rule

The runner must require zero simulator and checker errors, every required test checkpoint reached, no unmatched expectations after drain, and the expected branch marker and seed. A missing verdict, result file or mandatory assertion activity is an incomplete result. The implementation line remains unknown in the design issue.

### 8.5 Evidence and reproducibility

Keep exact build inputs and hashes, command and environment, timestamps and measured resources, logs, checker receipts, raw branch coverage, and a separate bounded priority waveform. Replay the retained command in a fresh package and compare the relevant receipts before claiming reproducibility.

### 8.6 Fail-before / pass-after for bug fixes

Use the same approved testcase, configuration, clock schedule and seed before and after the fix. Preserve the first failing checkpoint and evidence of the repaired behavior. No fix or execution exists in this issue.

### 8.7 Residual risk

Digital traces cannot model real synchronizer resolution, cell delays or bundled-data setup and hold margins. Timing and CDC review are needed to qualify the target library. Value 1 of `PARA_AHS2_SYNC_TYPE` has 2 stages (HDS DEC-013), so no separate depth-1 physical bound is needed.

### 8.8 Assertions and checkers

| Checker | Bind target | Requirement | Reset and disable | Hit count |
|---|---|---|---|---|
| `ahs2_protocol_checker`, SVA-001 through SVA-007 mapped by feature | `tb_ahs2_cov.u_dut` by explicit verification-only probe attachment | REQ-FUNC-001, 002, 004–009, REQ-IF-003 and REQ-RESET-002 | Normal assertions are scoped to active reset epoch. Reset checks stay active during reset. Mode-specific checks require the matching profile. | Trigger count and separate violation count per property |

An unexercised applicable assertion is a recorded gap and blocks the relevant obligation.

### 8.9 Scoreboard and reference model

| Model | Expected side | Actual side | Matching | End-of-test |
|---|---|---|---|---|
| `ahs2_scoreboard` | Source payload from pre-edge sample at verified launch. Mode-2 return payload from pre-edge input at accept. | Destination output and mode-2 return sampled after accept updates | FIFO order within each reset epoch. Compare return word on its capture edge and hold windows. | Empty expectation queue, expected event counts reconciled and error counter zero |

## 9. Test inventory

| Test family | Primary checkpoint | Disturbance | Result |
|---|---|---|---|
| `t_ahs2_stream` | Exactly once, held payload and zero restart bubble | Ready stalls and live source changes | Not run |
| `t_ahs2_matrix` | Boundaries, branch labels and payload order | Ratio, phase, clock-stop and sync delay | Not run |
| `t_ahs2_modes` | Output rule for all modes and effective ready | Late and falling ready, transparent reset input | Not run |
| `t_ahs2_reset` | No stale completion and successful reissue | Paired and scoped unilateral reset | Not run |
| `t_ahs2_static` | Design topology, structure, rule and timing checks | Inspection and tool flow | Not run |

## 10. Results

Not run: design issue.

## 11. Coverage and assertion status

Not run: design issue. No code coverage database, checked functional bins or assertion activity receipt exists for this campaign.

## 12. Known gaps and inconsistencies

### 12.1 Inconsistencies between files

Not run: design issue. The approved interpretations of the baseline are recorded in [signoff.md](signoff.md).

### 12.2 Gaps of the method

Not run: design issue. As-built gaps will cite concrete run evidence.

## 13. Risks and open decisions

| Priority | Owner | Action |
|---:|---|---|
| 1 | Verification and design leads | Select the environment and record G1. Exercise a clean build and verify coverage data and oracle fault detection before accepting regression results. |
| 2 | Timing owner | Supply target library evidence and the EXC-002/004 constraints with N = 2 to 4 stages for the physical obligation. The depth-1 budget is closed by BUG-001 and HDS DEC-013. |
| 3 | Verification lead | Review the single-job pilot budget and waveform windows. Record the preferred schedule and required integration reuse in the architecture decision. |

## 14. Approval

| Issue | Version | Reviewer | Date | Disposition | Comments |
|---|---|---|---|---|---|
| Design | 0.1 | Nguyen Quan, G1 approver | 2026-12-18 | Approved | Option A. See the [approval record](signoff.md). |

## Appendix A - Reproduction

Run the plan validator and design issue checker from the IP root with the installed skill's script directory. These commands validate documents. The simulations in Section 4 remain proposed.

```powershell
python "$verificationSkill/scripts/vlsit_verify_plan.py" check verification/sim/docs/00_plan/vplan.csv --spec-index verification/sim/docs/00_plan/requirements.txt
```

```powershell
python "$verificationSkill/scripts/vlsit_dv_spec_check.py" verification/sim/docs/00_plan/dv_spec.md --issue design
```
