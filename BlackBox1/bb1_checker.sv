module bb1_checker (
  input logic         clk,
  input logic         rst,
  input logic [1023:0] x,
  input logic [1023:0] y
);

`ifdef ASSUME_X_EXCL
  a_x_excl: assume property (@(posedge clk) disable iff (rst) !(x[1] && x[0]));
`endif

  // 1) y0=1 -> sljedeći ciklus y0=0
  p1_y0_pulse: assert property (@(posedge clk) disable iff (rst)
    y[0] |=> !y[0]
  );

  // 2) y2 postaje 1 opet i opet
  p2_y2_again_again: assert property (@(posedge clk) disable iff (rst)
    1'b1 |-> ##[0:$] y[2]
  );

  // 3) kad je y1=1, od sljedećeg ciklusa y3=1 dok se ne desi y4=1
  p3_y1_y3_until_y4: assert property (@(posedge clk) disable iff (rst)
    y[1] |=> ( y[3][*1:$] ##0 y[4] )
  );

  // 4) y2 pa y5 - sljedeći ciklus y6
  p4_y2_y5_then_y6: assert property (@(posedge clk) disable iff (rst)
    (y[2] ##1 y[5]) |=> y[6]
  );

  // 5) y2 deassert 3 ciklusa - u tom 3. ciklusu y7 mora biti 1
  p5_y2_low3_implies_y7: assert property (@(posedge clk) disable iff (rst)
    (!y[2])[*3] |-> y[7]
  );

  // 6) poslije 2 ili 3 ponavljanja y8 - sljedeći ciklus y9=0, pa nakon toga y10=1
  p6_y8_2or3_then_y9y10: assert property (@(posedge clk) disable iff (rst)
    y[8][*2:3] |=> (!y[9] ##1 y[10])
  );

  // 7) ako y0=1 - sljedeći ciklus y1=1, inače y11 mora biti 1 (isti ciklus)
  p7_if_else: assert property (@(posedge clk) disable iff (rst)
    (y[0] |=> y[1]) and ((!y[0]) |-> y[11])
  );

  // 8) odmah poslije 2 neuzastopnog pojavljivanja y2 - sljedeći ciklus y16=1
  sequence y2_2nd_nonconsec;
    y[2] ##1 (!y[2])[*1:$] ##1 y[2];
  endsequence

  p8_y2_2nd_nc_then_y16: assert property (@(posedge clk) disable iff (rst)
    y2_2nd_nonconsec |=> y[16]
  ); 

  // 9) poslije 3. neuzastopnog pojavljivanja all ones na y28..y17 - sljedeći ciklus y15=1
  wire all1_28_17 = &y[28:17];

  sequence all1_3rd_nonconsec;
    all1_28_17 ##1 (!all1_28_17)[*1:$] ##1 all1_28_17
               ##1 (!all1_28_17)[*1:$] ##1 all1_28_17;
  endsequence

  p9_all1_3rd_nc_then_y15: assert property (@(posedge clk) disable iff (rst)
    all1_3rd_nonconsec |=> y[15]
  );

  // 10) COVER: y29 asserted 10 uzastopnih ciklusa
  c10_y29_10_consecutive: cover property (@(posedge clk) disable iff (rst)
    y[29][*10]
  );

  // 11) y31-y30 nikad 11
  p11_never_11: assert property (@(posedge clk) disable iff (rst)
    !(y[31] && y[30])
  );

endmodule

