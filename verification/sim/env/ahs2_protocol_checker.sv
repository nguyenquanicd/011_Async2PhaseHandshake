// AI-generated verification component. Contract: HDS v0.1 Sections 3, 6, 7, 10 and G0 Q2/Q3.
`timescale 1ns/1ps

module ahs2_protocol_checker #(
  parameter int DATA_W = 32,
  parameter int ACK_W = DATA_W,
  parameter int READY_MODE = 0,
  parameter int RETURN_MODE = 0
) ();
  int launch_checks;
  int accept_checks;
  int forward_hold_checks;
  int return_checks;
  int reset_checks;
  int stall_checks;
  int registered_handoff_checks;
  logic sampled_ready;
  logic [ACK_W-1:0] captured_return;
  logic completion_hold;
  logic [ACK_W-1:0] transparent_return;

  task automatic source_edge(
    input logic request, before_toggle, synced_ack, after_toggle,
    input logic [DATA_W-1:0] input_data, before_data, after_data
  );
    logic legal_launch;
    legal_launch = request && (before_toggle == synced_ack);
    launch_checks++;
    if ((after_toggle ^ before_toggle) !== legal_launch)
      $fatal(1, "CHK_LAUNCH_GATE req=%b before=%b ack=%b after=%b",
             request, before_toggle, synced_ack, after_toggle);
    if (legal_launch) begin
      if (after_data !== input_data)
        $fatal(1, "CHK_LAUNCH_SAMPLE expected=%h actual=%h", input_data, after_data);
    end else begin
      forward_hold_checks++;
      if (after_data !== before_data)
        $fatal(1, "CHK_FORWARD_HOLD expected=%h actual=%h", before_data, after_data);
    end
  endtask

  task automatic destination_edge(
    input logic ready, synced_request, before_toggle, after_toggle,
    input logic [DATA_W-1:0] before_data, after_data
  );
    logic effective_ready;
    logic pending_word;
    logic legal_accept;
    effective_ready = READY_MODE == 0 ? ready : sampled_ready;
    sampled_ready = ready;
    pending_word = synced_request != before_toggle;
    legal_accept = effective_ready && pending_word;
    accept_checks++;
    if ((after_toggle ^ before_toggle) !== legal_accept)
      $fatal(1, "CHK_ACCEPT_GATE ready=%b pending=%b before=%b after=%b",
             effective_ready, pending_word, before_toggle, after_toggle);
    if (pending_word && !effective_ready)
      stall_checks++;
    if (legal_accept && effective_ready != ready)
      registered_handoff_checks++;
    if (!legal_accept && after_data !== before_data)
      $fatal(1, "CHK_DEST_HOLD expected=%h actual=%h", before_data, after_data);
  endtask

  task automatic return_accept(input logic [ACK_W-1:0] input_data);
    if (RETURN_MODE == 2)
      captured_return = input_data;
    if (RETURN_MODE == 1) begin
      transparent_return = input_data;
      completion_hold = 1;
    end
  endtask

  task automatic return_complete(input logic [ACK_W-1:0] input_data);
    if (RETURN_MODE == 1 && completion_hold && input_data !== transparent_return)
      $fatal(1, "CHK_RETURN_STABILITY changed before completion");
    completion_hold = 0;
  endtask

  task automatic return_observe(input logic [ACK_W-1:0] input_data, output_data);
    logic [ACK_W-1:0] expected;
    case (RETURN_MODE)
      0: expected = '0;
      1: expected = input_data;
      2: expected = captured_return;
      default: $fatal(1, "CHK_RETURN_CONFIGURATION illegal return mode");
    endcase
    return_checks++;
    if (output_data !== expected)
      $fatal(1, "CHK_RETURN_VALUE expected=%h actual=%h", expected, output_data);
    if (RETURN_MODE == 1 && completion_hold && input_data !== transparent_return)
      $fatal(1, "CHK_RETURN_STABILITY changed before completion");
  endtask

  task automatic reset_epoch();
    sampled_ready = 0;
    captured_return = '0;
    completion_hold = 0;
    transparent_return = '0;
  endtask

  task automatic reset_observe(
    input logic request_toggle, ack_toggle,
    input logic [DATA_W-1:0] source_data, destination_data
  );
    reset_checks++;
    if ({request_toggle, ack_toggle, source_data, destination_data} !== '0)
      $fatal(1, "CHK_RESET_CLEAR nonzero toggle or payload");
  endtask
endmodule
