# Verification approvals

| Gate | Date | Approver | Decision | Evidence | Condition |
|---|---|---|---|---|---|
| G0 | 2026-12-18 | Nguyen Quan | Approved | [Verification plan](verification_plan.md), [vplan](vplan.csv), [requirements](requirements.txt) | VLSIT-AHS2-SPEC v0.1 with the four decisions below |
| G1 | 2026-12-18 | Nguyen Quan | Approved | [Design verification specification](dv_spec.md) | Option A |
| G3 | Pending | Pending | Pending | [G3 review packet](g3_review.md) | Review qualified oracles and coverage model before campaign |
| G5 | Pending | Pending | Pending | No coverage evidence | Review results and any requested exclusions |
| G6 | Pending | Pending | Pending | No campaign evidence | Project review |

## G0 decision record

> Use v0.1 as the baseline. A for all four decisions. I approve G0 as Nguyen Quan. Continue to 100% coverage.

1. Mode-1 return data is transparent during reset. The integrator supplies zero during a legal reset.
2. Effective ready controls acceptance and backpressure. Registered mode uses the stored sample, including when raw ready falls.
3. The source may complete an already acknowledged transaction after the destination clock stops. The paired reset remains part of the restart contract.
4. Depth 1 remains in digital simulation. Its feasible physical timing limits are a separate qualification input.

Note 2026-12-18: decision 4 is superseded by BUG-001 and HDS DEC-013 (approved by Nguyen Quan). `PARA_AHS2_SYNC_TYPE` = 1 selects library option 1, two flip-flop stages, so there is no single-stage configuration and no separate depth-1 timing budget.

## G1 decision record

> Choose option A so Verilator can measure coverage across all configurations and metastability seeds. I approve G1 as Nguyen Quan. Continue to 100% coverage.
