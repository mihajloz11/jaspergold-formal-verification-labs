module top(
  input  logic       clk,
  input  logic       rst,
  input  logic       stall,
  input  logic       req,
  input  logic       opch,

  output logic [3:0] OPS,
  output logic       TEST,
  output logic       AB,
  output logic       BC,
  output logic       CD,
  output logic       ERR,
  output logic       ACK,
  output logic       BUSY,
  output logic       DONE,
  output logic [2:0] DATA
);

  v_bb_model dut (
    .CLK   (clk),
    .RST   (rst),
    .STALL (stall),
    .REQ   (req),
    .OPCH  (opch),

    .OPS   (OPS),
    .TEST  (TEST),
    .AB    (AB),
    .BC    (BC),
    .CD    (CD),
    .ERR   (ERR),
    .ACK   (ACK),
    .BUSY  (BUSY),
    .DONE  (DONE),
    .DATA  (DATA)
  );

  default clocking @(posedge clk); endclocking
  default disable iff (rst);

  // Scoreboard: broj REQ-va koji čekaju ACK
  logic [3:0] pending;
  logic [3:0] pending_n;

  always_ff @(posedge clk or posedge rst) begin
    if (rst) pending <= 4'd0;
    else     pending <= pending_n;
  end

  always_comb begin
    pending_n = pending;

    if (req)
      pending_n = pending_n + 4'd1;

    // zaštita od underflowa 
    if (ACK && (pending_n != 4'd0))
      pending_n = pending_n - 4'd1;
  end

  // Last ACK koji zatvara zadnji pending
  logic last_ack_complete;
  always_comb begin
    last_ack_complete = (ACK && (pending == 4'd1) && !req);
  end

  // 1.1 Assert: Every REQ should have a corresponding ACK, where ACK can occur at any time, and a new REQ can occur in the meantime.
  P1_1_p_req_eventually_ack: assert property (req |-> ##[1:16] ACK);

  // 1.2 Assert: ACK cannot occur without a corresponding REQ.
  P1_2_p_ack_has_req: assert property (ACK |-> (pending > 4'd0));

  // 1.3 Assert: There can be up to 5 pending REQs (REQs that have not yet received ACKs).
  P1_3_p_pending_le_5:  assert property (pending   <= 4'd5);
  P1_3_p_pendingn_le_5: assert property (pending_n <= 4'd5);

  // 1.4 Assert: When a REQ occurs, its corresponding ACK cannot occur in the same cycle.
  P1_4_p_no_samecycle_ack_for_first_req:
    assert property ((req && (pending == 4'd0)) |-> !ACK);

  // 1.5 Cover: When a REQ occurs, ACK of a previous REQ can occur in the same cycle.
  P1_5_c_req_and_ack_samecycle:
    cover property ((pending > 4'd0) && req && ACK);

  // 2) Assert: While there are any pending REQs (REQs that have not yet received ACKs), BUSY is active.
  P2_p_busy_when_pending: assert property ((pending > 4'd0) |-> BUSY);
  P2_p_pending_when_busy: assert property (BUSY |-> (pending > 4'd0));

  // 3) Assert: On the cycle following the last ACK, if there is no new REQ, DONE is asserted for exactly one cycle.
  P3_p_done_after_last_ack: assert property (
    last_ack_complete |=> ( (!req) |-> (DONE ##1 !DONE) )
  );

  P3_p_done_only_from_rule: assert property (
    DONE |-> ($past(last_ack_complete) && !req)
  );

  // 4) Assert: When DONE is asserted, DATA is stable.
  P4_p_data_stable_on_done: assert property (DONE |-> $stable(DATA));

  // 5) Assert: When TEST is asserted, AB is repeated consecutively 3 times, then after 3 to 4 cycles BC is repeated non-consecutively 3 to 4 times,
  //            and after this, an arbitrary number of cycles may occur before CD rises.
  P5_p_test_sequence: assert property (
    TEST |-> ##1 AB[*3] ##[1:3] BC[=3:4] ##[0:32] CD
  );

  P5_c_test_sequence:
    cover property (TEST ##1 AB[*3] ##[1:3] BC[=3:4] ##[0:32] CD);

  // 6) Assert: ERR is never active.
  P6_p_err_never: assert property (!ERR);

  // 7) Assert: OPS always has either no bits or only one bit set to 1.
  P7_p_ops_onehot0: assert property ($onehot0(OPS));

  // 8) Assert: OPS changes according to the associated FSM.
  P8_p_ops_0000_to_0001:         assert property ((!stall && OPS == 4'b0000) |=> (OPS == 4'b0001));
  P8_p_ops_0001_to_0010_if_opch: assert property ((!stall && OPS == 4'b0001 &&  opch) |=> (OPS == 4'b0010));
  P8_p_ops_0001_to_0100_if_not:  assert property ((!stall && OPS == 4'b0001 && !opch) |=> (OPS == 4'b0100));
  P8_p_ops_0010_to_1000:         assert property ((!stall && OPS == 4'b0010) |=> (OPS == 4'b1000));
  P8_p_ops_0100_to_1000:         assert property ((!stall && OPS == 4'b0100) |=> (OPS == 4'b1000));
  P8_p_ops_1000_to_0000:         assert property ((!stall && OPS == 4'b1000) |=> (OPS == 4'b0000));

  // 9) Assert: If STALL is active, OPS does not change.
  P9_p_ops_hold_on_stall: assert property (stall |=> (OPS == $past(OPS)));

  // 10) Cover: 4 cycles after OPS is 0100, OPS is 0100 again.
  P10_c_ops_0100_again_after_4: cover property (OPS == 4'b0100 ##4 OPS == 4'b0100);

endmodule

