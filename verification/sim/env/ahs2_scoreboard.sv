// AI-generated verification component. Expected data comes from the launch-edge input sample.
`timescale 1ns/1ps

module ahs2_scoreboard #(parameter int DATA_W = 32) ();
  typedef logic [DATA_W-1:0] word_t;
  word_t expected[$];
  bit in_flight;
  bit accepted;
  int launched_count;
  int accepted_count;
  int completed_count;
  int discarded_count;
  int interrupted_completion_count;

  task automatic launch(input word_t launch_sample);
    if (in_flight)
      $fatal(1, "CHK_OVERLAPPING_LAUNCH another word is still outstanding");
    expected.push_back(launch_sample);
    in_flight = 1;
    accepted = 0;
    launched_count++;
  endtask

  task automatic accept(input word_t captured_word);
    word_t expected_word;
    if (!in_flight || accepted || expected.size() != 1)
      $fatal(1, "CHK_UNEXPECTED_ACCEPT no unmatched word");
    expected_word = expected.pop_front();
    if (captured_word !== expected_word)
      $fatal(1, "CHK_PAYLOAD_MISMATCH expected=%h actual=%h", expected_word, captured_word);
    accepted = 1;
    accepted_count++;
  endtask

  task automatic complete();
    if (!in_flight || !accepted)
      $fatal(1, "CHK_EARLY_COMPLETION word has not been accepted");
    in_flight = 0;
    accepted = 0;
    completed_count++;
  endtask

  task automatic reset_epoch();
    discarded_count += expected.size();
    if (in_flight && accepted)
      interrupted_completion_count++;
    expected.delete();
    in_flight = 0;
    accepted = 0;
  endtask

  task automatic assert_drained();
    if (in_flight || expected.size() != 0 ||
        launched_count != accepted_count + discarded_count ||
        accepted_count != completed_count + interrupted_completion_count)
      $fatal(1, "CHK_UNDRAINED launched=%0d accepted=%0d completed=%0d discarded=%0d interrupted=%0d",
             launched_count, accepted_count, completed_count, discarded_count, interrupted_completion_count);
  endtask
endmodule
