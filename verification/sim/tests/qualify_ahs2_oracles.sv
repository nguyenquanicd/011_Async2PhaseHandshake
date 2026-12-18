// AI-generated. Test ID: qualify_ahs2_oracles. Priority: high. No DUT.
// Purpose: show specification-derived checkers accept known-good events and reject known-bad events.
// Requirements: REQ-FUNC-001 through 009, REQ-IF-003, REQ-RESET-002.
// Flow: reset model, launch known payload, hold while pending, accept, complete, drain.
// Checks: reset zero, launch qualification and data, pending hold, accept qualification,
// return mode and hold, ordered payload, completion-after-accept and empty queue.
// Each check runs synchronously in the supplied event sequence and fails on its first mismatch.
// Oracle: known-answer vectors. Defect: specified by +FAULT. Seed: fixed 1.
// Replay: python scripts/qualify.py
// Waveform: N/A, timed DUT signals are absent. Retain event and fault verdict logs.
`timescale 1ns/1ps

module qualify_ahs2_oracles;
  ahs2_protocol_checker #(.DATA_W(8), .ACK_W(4)) direct ();
  ahs2_protocol_checker #(.DATA_W(8), .ACK_W(4), .READY_MODE(1), .RETURN_MODE(1)) transparent ();
  ahs2_protocol_checker #(.DATA_W(8), .ACK_W(4), .RETURN_MODE(2)) held ();
  ahs2_scoreboard #(.DATA_W(8)) queue_model ();
  ahs2_coverage coverage_model ();
  string fault;

  initial begin
    if (!$value$plusargs("FAULT=%s", fault))
      fault = "none";
    $display("SEED=1 FAULT=%s", fault);
    direct.reset_epoch();
    transparent.reset_epoch();
    held.reset_epoch();
    queue_model.reset_epoch();

    direct.reset_observe(fault == "reset", 0, '0, '0);
    direct.return_observe(4'hf, '0);
    transparent.return_observe(4'h9, 4'h9);
    held.return_observe(4'h9, '0);
    direct.destination_edge(1, 0, 0, fault == "idle_accept", '0, '0);

    direct.source_edge(1, 0, 0, 1, 8'h53, '0, 8'h53);
    queue_model.launch(8'h53);
    direct.source_edge(1, 1, 0, fault != "launch_while_busy", 8'hca, 8'h53, 8'h53);
    direct.destination_edge(0, 1, 0, 0, '0, '0);
    transparent.destination_edge(1, 1, 0, 0, '0, '0);
    transparent.destination_edge(0, 1, 0, 1, '0, 8'h53);
    if (fault == "early_complete")
      queue_model.complete();

    direct.destination_edge(1, 1, 0, 1, '0, 8'h53);
    if (fault != "missing_accept")
      queue_model.accept(fault == "corrupt_payload" ? 8'h52 : 8'h53);
    if (fault == "duplicate_accept")
      queue_model.accept(8'h53);
    transparent.return_accept(4'h9);
    transparent.return_observe(fault == "return_changes" ? 4'h8 : 4'h9,
                               fault == "return_changes" ? 4'h8 : 4'h9);
    held.return_accept(4'h9);
    held.return_observe(4'h6, fault == "bad_held_return" ? 4'h6 : 4'h9);
    if (fault != "missing_accept")
      queue_model.complete();
    transparent.return_complete(4'h9);
    transparent.return_observe(4'h6, 4'h6);
    queue_model.assert_drained();

    // Legal paired reset cancels a pending word, followed by a clean reissue.
    queue_model.launch(8'hca);
    queue_model.reset_epoch();
    queue_model.launch(8'hca);
    queue_model.accept(8'hca);
    queue_model.complete();
    queue_model.assert_drained();
    if (queue_model.launched_count != 3 || queue_model.completed_count != 2 ||
        queue_model.discarded_count != 1 || transparent.registered_handoff_checks != 1 ||
        direct.stall_checks != 1 || direct.forward_hold_checks != 1)
      $fatal(1, "CHK_QUALIFICATION_ACTIVITY incorrect counter values");

    // Drive each boundary in COV-003. An aborted stall must not contribute a hit.
    coverage_model.observe_destination(1, 0, 0, 0);
    coverage_model.reset_epoch();
    coverage_model.observe_destination(1, 0, 1, 1);
    for (int i = 0; i < 4; i++) begin
      for (int cycle = 0; cycle < (i == 0 ? 1 : i == 1 ? 5 : i == 2 ? 20 : 21); cycle++)
        coverage_model.observe_destination(1, 0, 0, 0);
      coverage_model.observe_destination(1, 0, 1, 1);
      if (coverage_model.ready_low[i] != 1)
        $fatal(1, "CHK_STALL_BIN bin=%0d actual=%0d", i, coverage_model.ready_low[i]);
    end
    $display("QUALIFICATION_PASS");
    $finish;
  end
endmodule
