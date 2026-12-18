// AI-generated integration diagnostic. Test ID: probe_ahs2_depth1. Priority: high.
// Purpose: check the dependency implementing CDC-001 and CDC-002 at the depth-1 boundary.
// Requirements: REQ-CLK-003, REQ-PARAM-003, HDS 7.2 and G0 Q5.
// Software flow: N/A. Assert reset, release before a clean sampling edge,
// drive a rising transition, then compare the output after each edge.
// Checks: asynchronous reset, input setup, two-stage capture, stable held
// output, asynchronous clearing after transfer. Finish within 40 ns.
// Oracle: option 1 = two receiving-clock stages (HDS REQ-CLK-003, DEC-013, BUG-001).
// Defect: a missing or an extra synchronizer stage.
// Seed 1, aperture disabled so the metastability model cannot add latency.
// Replay: python scripts/probe_depth.py
// Waveform: depth1.vcd in each diagnostic branch folder.
`timescale 1ns/1ps

module probe_ahs2_depth1;
  bit clk = 0;
  bit rst_n = 1;
  bit data = 0;
  wire synced;
  logic after_first_edge;
  logic after_second_edge;

  always #5ns clk = ~clk;

  m_vlsit_afifo_cell_sync #(.PARA_AFIFO_CELL_TYPE(1)) dut (
    .i_clk_dst(clk), .i_rst_n_dst(rst_n), .i_d(data), .o_q(synced)
  );

  initial begin
    $dumpfile("depth1.vcd");
    $dumpvars(0, clk, rst_n, data, synced);
    #1ns rst_n = 0;
    #1ns if (synced !== 0) $fatal(1, "CHK_DEPTH_RESET expected zero in reset");
    #4ns rst_n = 1;
    #4ns data = 1;
    @(posedge clk);
    if (!data) $fatal(1, "CHK_DEPTH_SETUP input was not established before sampling");
    #1ps after_first_edge = synced;
    @(posedge clk);
    #1ps after_second_edge = synced;
    $display("DEPTH1_SAMPLE first_edge=%0b second_edge=%0b expected_first=0 expected_second=1",
             after_first_edge, after_second_edge);
    if (after_second_edge !== 1) $fatal(1, "CHK_DEPTH_HOLD expected one by the second edge");
    #1ns rst_n = 0;
    #1ps if (synced !== 0) $fatal(1, "CHK_DEPTH_RESET expected asynchronous clearing");
    if (after_first_edge !== 0) $fatal(1, "CHK_DEPTH_1 expected zero after the first sampling edge (two stages)");
    $display("DEPTH1_PASS");
    $finish;
  end

  initial #40ns $fatal(1, "CHK_DEPTH_WATCHDOG");
endmodule
