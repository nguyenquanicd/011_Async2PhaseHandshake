// AI-generated. HDS Section 15.3 COV-001 through COV-005.
`timescale 1ns/1ps

module ahs2_coverage #(
  parameter int SYNC_DEPTH = 2,
  parameter int READY_MODE = 0,
  parameter int RETURN_MODE = 0
) ();
  int src_parity[4];
  int dst_parity[4];
  int ready_low[4];
  int stall_cycles;
  int transfer_checks;

  task automatic observe_source(input bit request, sync_ack);
    src_parity[{request, sync_ack}]++;
  endtask

  task automatic observe_destination(input bit sync_req, ack, effective_ready, checked_accept);
    dst_parity[{sync_req, ack}]++;
    if (sync_req != ack && !effective_ready)
      stall_cycles++;
    if (checked_accept) begin
      transfer_checks++;
      if (stall_cycles == 1)
        ready_low[0]++;
      else if (stall_cycles >= 2 && stall_cycles <= 5)
        ready_low[1]++;
      else if (stall_cycles >= 6 && stall_cycles <= 20)
        ready_low[2]++;
      else if (stall_cycles > 20)
        ready_low[3]++;
      stall_cycles = 0;
    end
  endtask

  task automatic reset_epoch();
    stall_cycles = 0;
  endtask

  task automatic report_bins();
    foreach (src_parity[i])
      $display("BIN COV-001-SRC-%02b %0d", 2'(i), src_parity[i]);
    foreach (dst_parity[i])
      $display("BIN COV-001-DST-%02b %0d", 2'(i), dst_parity[i]);
    $display("BIN COV-002-DEPTH-%0d %0d", SYNC_DEPTH, transfer_checks);
    $display("BIN COV-003-STALL-1 %0d", ready_low[0]);
    $display("BIN COV-003-STALL-2-5 %0d", ready_low[1]);
    $display("BIN COV-003-STALL-6-20 %0d", ready_low[2]);
    $display("BIN COV-003-STALL-GT20 %0d", ready_low[3]);
    $display("BIN COV-004-RETURN-%0d %0d", RETURN_MODE, transfer_checks);
    $display("BIN COV-005-READY-%0d %0d", READY_MODE, transfer_checks);
    $display("BIN CFG-CROSS-%0d-%0d-%0d %0d", SYNC_DEPTH, READY_MODE, RETURN_MODE, transfer_checks);
  endtask
endmodule
