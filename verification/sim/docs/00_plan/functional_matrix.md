## Test to function matrix

Order: combined tests first, the test with the most functions first (R-246).

| Order | Test | Kind | Test type | Priority | Functions exercised | Count | Interaction checked | Requirements |
|---:|---|---|---|---|---|---:|---|---|
| 1 | t_ahs2_stream | combined | combined | high | Forward delivery; Source launch; Destination accept; Backpressure; Round-trip timing | 5 | Stalls retain the pending payload while streaming resumes at the previous word's completion edge | REQ-FUNC-001; REQ-FUNC-002; REQ-FUNC-003; REQ-FUNC-004; REQ-FUNC-005; REQ-FUNC-006; REQ-FUNC-007; REQ-IF-002; REQ-PERF-001; REQ-PERF-002 |
| 2 | t_ahs2_matrix | combined | combined | high | Clock independence; Synchronizer depth; Parameter boundaries | 3 | Independent clock phases and crossing delay vary while full-width words must remain ordered | REQ-CLK-001; REQ-CLK-003; REQ-PARAM-001; REQ-PARAM-002; REQ-PARAM-003; REQ-VER-001 |
| 3 | t_ahs2_modes | combined | combined | high | Return payload; Ready selection | 2 | Effective ready qualifies the exact edge used to choose the captured return word | REQ-FUNC-008; REQ-FUNC-009; REQ-IF-003; REQ-PARAM-004; REQ-PARAM-005 |
| 4 | t_ahs2_reset | single | fault_injection | high | Reset and recovery | 1 | - | REQ-RESET-001; REQ-RESET-002; REQ-RESET-003 |
| 5 | t_ahs2_static | single | regression | high | Structure | 1 | - | REQ-FUNC-010; REQ-IF-001; REQ-IF-004; REQ-CLK-002; REQ-ERR-001; REQ-RTL-001; REQ-DFT-001; REQ-PD-001 |

## Function to test matrix

| Function | Combined tests | Single-function tests | Status |
|---|---|---|---|
| Structure | - | t_ahs2_static | no combination: Static inspection or tool review |
| Reset and recovery | - | t_ahs2_reset | no combination: Isolated reset disturbance and recovery |
| Forward delivery | t_ahs2_stream | - | combined covered |
| Source launch | t_ahs2_stream | - | combined covered |
| Destination accept | t_ahs2_stream | - | combined covered |
| Backpressure | t_ahs2_stream | - | combined covered |
| Round-trip timing | t_ahs2_stream | - | combined covered |
| Return payload | t_ahs2_modes | - | combined covered |
| Ready selection | t_ahs2_modes | - | combined covered |
| Clock independence | t_ahs2_matrix | - | combined covered |
| Synchronizer depth | t_ahs2_matrix | - | combined covered |
| Parameter boundaries | t_ahs2_matrix | - | combined covered |
