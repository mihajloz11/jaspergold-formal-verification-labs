module bb1_top;

  logic clk;
  logic rst;

  // DUT ima 1024 bit ulaz/izlaz
  logic [1023:0] x;
  wire  [1023:0] y;

  // DUT
  sv_model dut (
    .clk (clk),
    .rst (rst),
    .x   (x),
    .y   (y)
  );

endmodule

