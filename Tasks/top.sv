module top(
  input  logic clk,
  input  logic rst
);

  // Z1
  logic RT_p1, RDY_p1, START_p1, ENDD_p1;

  // Z2
  logic ER_p2;

  // Z3
  logic ER_p3, RDY_p3;

  // Z4
  logic RDY_p4, START_p4;

  // Z5
  logic ENDD_p5, STOP_p5, ER_p5, RDY_p5, START_p5;

  // Z6
  logic ENDD_p6, STOP_p6, ER_p6, RDY_p6;

  // Z7
  logic ENDD_p7, START_p7, STATUS_VALID_p7, INSTARTSV_p7;

  // Z8
  logic RT_p8, ENABLE_p8;

  // Z9
  logic RDY_p9, START_p9, INTERRUPT_p9;

  // Z10
  logic ACK_p10, REQ_p10;

  ifv10 dut (
    .clk(clk), .rst(rst),

    .RT_p1(RT_p1), .RDY_p1(RDY_p1), .START_p1(START_p1), .ENDD_p1(ENDD_p1),

    .ER_p2(ER_p2),

    .ER_p3(ER_p3), .RDY_p3(RDY_p3),

    .RDY_p4(RDY_p4), .START_p4(START_p4),

    .ENDD_p5(ENDD_p5), .STOP_p5(STOP_p5), .ER_p5(ER_p5), .RDY_p5(RDY_p5), .START_p5(START_p5),

    .ENDD_p6(ENDD_p6), .STOP_p6(STOP_p6), .ER_p6(ER_p6), .RDY_p6(RDY_p6),

    .ENDD_p7(ENDD_p7), .START_p7(START_p7), .STATUS_VALID_p7(STATUS_VALID_p7), .INSTARTSV_p7(INSTARTSV_p7),

    .RT_p8(RT_p8), .ENABLE_p8(ENABLE_p8),

    .RDY_p9(RDY_p9), .START_p9(START_p9), .INTERRUPT_p9(INTERRUPT_p9),

    .ACK_p10(ACK_p10), .REQ_p10(REQ_p10)
  );

  default clocking @(posedge clk); endclocking
  default disable iff (rst);

  // RT je inicijalno aktivan i dok god ne postane prvi put neaktivan
  // START/ENDD/RDY ne smiju biti 1
  logic rt1_seen_low;
  always_ff @(posedge clk) begin
    if (rst) rt1_seen_low <= 1'b0;
    else if (!RT_p1) rt1_seen_low <= 1'b1;
  end

  z1: assert property ( (!rt1_seen_low && RT_p1) |-> !(START_p1 || ENDD_p1 || RDY_p1) );

  // ER ne smije biti aktivan više od 3 ciklusa uzastopno
  z2: assert property (
        ER_p2 |-> !($past(ER_p2,1) && $past(ER_p2,2) && $past(ER_p2,3))
      );

  // ER i RDY mogu biti aktivni istovremeno samo 1 ciklus
  // U sljedećem ciklusu bar jedan mora biti 0
  z3: assert property ( (ER_p3 && RDY_p3) |=> (!ER_p3 || !RDY_p3) );

  // RDY se ne smije aktivirati prije nego što se START aktivira
  logic start4_seen;
  always_ff @(posedge clk) begin
    if (rst) start4_seen <= 1'b0;
    else if (START_p4) start4_seen <= 1'b1;
  end

  z4: assert property ( RDY_p4 |-> start4_seen );

  // Nakon što ENDD ili STOP ili ER postane 1, RDY mora biti 0 sljedeći ciklus
  z5: assert property ( (ENDD_p5 || STOP_p5 || ER_p5) |=> !RDY_p5 );

  // ENDD/STOP/ER smiju biti 1 samo ako je RDY aktivan 
  z6: assert property ( (ENDD_p6 || STOP_p6 || ER_p6) |-> RDY_p6 );

  // ENDD može biti aktiviran samo ako su START i STATUS_VALID neaktivni.
  z7: assert property ( ENDD_p7 |-> (!START_p7 && !STATUS_VALID_p7) );

  // ako ENABLE=1 sada, onda RT mora biti 0 sada i mora biti 0 u prethodna 2 ciklusa 
  z8_1: assert property ( RT_p8 |-> !ENABLE_p8 );
  z8_2: assert property (
          ENABLE_p8 |-> (!RT_p8 && !$past(RT_p8,1) && !$past(RT_p8,2))
        );

  // RDY i START mogu postati neaktivni samo ako je INTERRUPT aktivan
  z9_1: assert property ( ($past(RDY_p9)   && !RDY_p9)   |-> INTERRUPT_p9 );
  z9_2: assert property ( ($past(START_p9) && !START_p9) |-> INTERRUPT_p9 );

  // ACK sada - REQ je bio 1 prije 5 ciklusa
  z10: assert property ( ACK_p10 |-> $past(REQ_p10,5) );

endmodule

