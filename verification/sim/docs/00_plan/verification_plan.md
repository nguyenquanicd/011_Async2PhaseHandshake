# Async 2-Phase Handshake verification plan

| Field | Value |
|---|---|
| Scope | Block verification of `m_vlsit_ahs2_top` |
| Source | [VLSIT-AHS2-SPEC v0.1](../../../../spec/VLSIT_ASYNC_2_PHASE_HANDSHAKE_HDS.md), approved as the working verification baseline with the decisions recorded in [signoff.md](signoff.md) |
| Source SHA-256 | `deaf49f10bc66289ca2877a625c85853e66f35768f8f27d9843a74ac79f29054` |
| Protocol | Project-specific toggle handshake, Sections 2.2 and 6.3 |
| Draft artifacts | [Requirements](requirements.txt), [vplan](vplan.csv), [functional matrix](functional_matrix.md), [rule slice](block_rule_slice.txt) |
| Gate G0 | Approved by Nguyen Quan on 2026-12-18. See [signoff.md](signoff.md). |
| Gate G1 | Option A approved by Nguyen Quan on 2026-12-18 |
| Gate G3 | Pending block model review |
| Gates G5 and G6 | Pending measured coverage and final engineer review |

The plan proposes 100% functional bin coverage, 100% planned requirement obligations with checked evidence, and 100% of reachable code points in each supported metric. Report raw counts alongside counts after engineer-approved exclusions, by metric and instance as well as merged by compatible configuration. There are no exclusions or waivers in this draft. Count an assertion as exercised only when the antecedent has activity, or record a reviewed formal result for the property. Track mutation kills and escapes separately.

## Scope and configurations

Start with the six configurations in Section 8.3. Add legal 1-bit and 1024-bit payload tests, `PARA_AHS2_SYNC_TYPE` 1 and 4 tests (2 and 4 stages, REQ-CLK-003), transparent return mode, and the ready mode × return mode × depth cross. Send patterns that exercise all bits in the representative widths. The specification defines invalid parameter values as a prohibited integration input, so check rejection at the campaign configuration boundary. Exercise nominal and metastability simulation branches, including seeds 1, 2 and 3 from Section 15.2. Vary relative phase and exercise both directions of clock speed mismatch.

Simulation evidence and clock-domain crossing (CDC), reset-domain crossing (RDC), design-for-test (DFT) and static timing analysis (STA) evidence have separate criteria. The specification makes analog timing and cell preservation dependent on the target library and integration constraints. Keep these obligations visible while their dependencies are pending.

## Failure modes and method

| ID | Requirement group | Failure modes | Planned detection |
|---|---|---|---|
| FM-STREAM | Forward transfer, launch, accept, stalls and performance | Lost, duplicate or reordered word, overlapping launch, idle accept, overwrite during stall, extra idle cycle | Specification-derived ordered transaction scoreboard, edge assertions and control proofs |
| FM-MODES | Effective ready and return payload | Wrong accept cycle, incorrect capture edge, wrong return mode or unstable held payload | Compare direct and registered ready and check all three return contracts |
| FM-MATRIX | Independent clocks, synchronizer depth and width | Wrong delay mapping, silent width truncation, loss at different clock ratios | Configuration and branch checks, ordered comparison of full-width data, elaboration inspection |
| FM-RESET | Paired reset and unilateral-reset diagnostics | Stale accept across reset, invalid state after release, duplicate or spurious accept after unsupported reset | Reset-state assertions, pending-word cancellation and recovery checks |
| FM-STATIC | Structure, rules, CDC, DFT and timing | Wrong ports, unintended state or crossing path, unconstrained data, synchronizer optimization | Elaborated structure, lint, crossing, timing and implementation review |

## Scenarios and planned checkpoints

Run `t_ahs2_stream` first. It combines five functions in the [functional matrix](functional_matrix.md). For the directed baseline, use the Section 10.3 edge convention. Sample the input and qualifiers before the edge, and compare the registered observations after updates settle. The scoreboard tracks the expected payload at launch, matches it at acceptance in order and checks for an empty queue after drain. Keep protocol assertions active across scenarios, with reset and any deliberate contract violation scoped explicitly.

| Priority waveform order | Test | Planned checkpoints |
|---:|---|---|
| 1 | `t_ahs2_stream` | `chk_launch_gate` checks launch qualification, `chk_launch_sample` checks input data capture, `chk_accept_gate` checks no idle accept, `chk_accept_capture_hold` checks accepted data and output stability, `chk_pending_hold` checks retention during a stall, `chk_exactly_once` checks transfer count and order, and `chk_same_edge_relaunch` checks immediate streaming restart. |
| 2 | `t_ahs2_reset` | RST-01 toggles clear, RST-02 payload registers clear, RST-03 destination output clears, RST-04 an interrupted word cannot complete after paired reset, RST-05 reissue is delivered once. Run the unilateral-reset diagnostic separately from these legal-traffic checks. |
| 3 | `t_ahs2_modes` | MODE-01 checks zero disabled return, MODE-02 checks transparent tracking, MODE-03 checks capture on accept, MODE-04 checks hold between accepts, and MODE-05 checks that registered ready uses the previous sample. The reset behavior of the transparent mode is pending. |
| 4 | `t_ahs2_matrix` | MAT-01 and MAT-02 check intact words at the minimum and maximum widths. MAT-03 checks return width inheritance, MAT-04 checks nominal crossing depth, and MAT-05 checks ordering and liveness under legal delay and ready constraints. |

`t_ahs2_static` is a set of inspections and tool checks. The waveform list covers the four simulated test families in this draft. Bind each actual priority waveform to configuration, seed and build hashes when freezing the campaign. Keep finite per-case timeouts, and measure a bounded pilot before fixing regression budgets. Drive the four COV-003 wait-duration bins explicitly and observe both toggle parities, including the pending and backpressured combinations in COV-001.

## Proposed environment

The recommended option is to extend the existing SystemVerilog testbench approach with a reusable scenario layer, passive monitor and independent ordered scoreboard. Keep formal checks for exactly-once delivery, ordering and payload hold, with explicit reset, clock progress and ready assumptions for liveness. An alternative is a formal-led flow for handshake control plus thin simulation for payload widths, delay model and measured code coverage. The owner may select another architecture. No option is approved at G1.

No qualified protocol Verification Intellectual Property (VIP) appears in the project's verification directory. The local testbench is `verification/env/verificationtb_ahs2.sv`. The [design verification specification](dv_spec.md) proposes the replay package, reusable components and tool flow. Tool version probes found Icarus Verilog 14.0 (development), Verilator and its coverage reader 5.053 (development), and SymbiYosys 0.69. Coverage instrumentation, compilation and proof execution remain unverified.

## Specification decisions approved at G0

| Decision | Source | Approved behavior |
|---|---|---|
| Q1. Verification baseline | HDS header and Section 2.2 | Use v0.1 at the hash above with these engineering decisions. |
| Q2. Transparent return during reset | REQ-FUNC-008, REQ-RESET-002, Section 7.3 and ERR-003 | Return data remains transparent during reset. The integrator drives zero for a legal reset. Check propagation of deliberately nonzero input in a separate diagnostic window. |
| Q3. Effective ready when the raw input falls | REQ-FUNC-005, REQ-FUNC-007 and REQ-FUNC-009 | Use effective ready for accept and backpressure. In registered mode a pending word can be accepted with raw ready low and the stored sample high. |
| Q4. Clock stop at completion | Section 7.3 and REQ-FUNC-006 | If the destination clock stops after producing the acknowledge, the source can complete before the paired reset. Exercise this boundary explicitly. |
| Q5. Depth-1 timing budget | REQ-PARAM-003 and EXC-002/004 | Keep depth 1 in digital simulation. Physical qualification waits for separate feasible bundled-data limits. Superseded 2026-12-18 by BUG-001 and HDS DEC-013: `PARA_AHS2_SYNC_TYPE` = 1 is library option 1 with 2 stages, so N = 2 and EXC-002/004 give one period, the same budget as value 2. No single-stage case exists. |

For TEST-007, the documented duplicate requires the source toggle to differ from the destination's reset value. Plan separate diagnostic windows for a delivered word in the odd phase and for the even phase. For nominal performance, the aligned 6-cycle case and 105 ns bound are distinct planned observations. Physical qualification needs the actual implementation constraints.

## Draft validation

The skill's `vlsit_verify_plan.py check` returned `ROWS: 32, ERRORS: 0, FINDINGS: 0` for the plan and its requirement index. Simulation, functional and code coverage, assertion activity, mutation, formal proofs, waveforms, static analysis and cold replay have no run evidence. The physical timing obligation remains blocked on implementation constraints.
