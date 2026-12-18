# G3 review for Async 2-Phase Handshake

| Item | Status |
|---|---|
| Architecture | Option A approved by Nguyen Quan at G1 |
| Specification | VLSIT-AHS2-SPEC v0.1 with the four [G0 decisions](signoff.md) |
| Plan validation | 32 rows, zero errors and zero findings |
| Checker and scoreboard | Known-good vectors passed and 9 of 9 known-bad vectors failed with their expected checker signatures |
| Coverage collector | All four COV-003 ready-low duration classes checked. A stall interrupted by reset does not contribute a hit. |
| RTL integration diagnostic | [BUG-001](../bug_report.md) recorded the option-1 stage-count mismatch; it was resolved as a specification defect (HDS DEC-013, option 1 = 2 stages). No production RTL was modified. |
| Code and block functional coverage | Not measured. Self-test counters belong to oracle qualification. |
| G3 decision | Pending verification lead review |

## Independent expected behavior

The protocol checker derives source eligibility from sampled request, synchronized acknowledge and pre-edge request state. The destination checker uses raw ready for mode 0 and its own previous ready sample for mode 1. Capture and hold checks distinguish the three return modes and honor the transparent reset rule.

The scoreboard gets the expected word from the source stimulus sample on a verified launch. It requires an accept before completion and an empty expected queue at drain. On legal paired reset it records the number of discarded items and accounts for a word accepted before reset whose source-side completion was interrupted.

## Qualification evidence

[Qualification receipt](../runs/qualification_20261218T130611_875054Z/qualification.json) records the native build and vector executions from frozen inputs. A [previous successful run](../runs/qualification_20261218T130317_284609Z/qualification.json) produced identical checker verdicts for the same SystemVerilog inputs. The initial native C++ link failed because the compile was missing Verilator's time-context define. Both successful native builds include that define.

| Vector | Expected check or outcome |
|---|---|
| Known-good transfer, return modes, reset and reissue | QUALIFICATION_PASS |
| Nonzero reset state | CHK_RESET_CLEAR |
| Idle acknowledge toggle | CHK_ACCEPT_GATE |
| Launch while previous transfer is busy | CHK_LAUNCH_GATE |
| Completion before acceptance | CHK_EARLY_COMPLETION |
| Corrupted payload | CHK_PAYLOAD_MISMATCH |
| Duplicate accept | CHK_UNEXPECTED_ACCEPT |
| Transparent input changes before completion | CHK_RETURN_STABILITY |
| Captured return follows new input | CHK_RETURN_VALUE |
| Missing accept at end of test | CHK_UNDRAINED |

## Review scope

Approve the block model and the bin sampling conditions before using them in the DUT campaign. The approved plan still requires formal safety checks, the nominal and three-seed metastability matrix, priority waveforms, per-configuration and merged metrics, testcase defect-detection review and cold replay. The depth-1 requirement was resolved by [BUG-001](../bug_report.md): value 1 has 2 stages.
