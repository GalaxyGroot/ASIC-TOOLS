// A 4-bit counter that checks itself.
module counter_test;
  reg clk = 0, rst = 1;
  reg [3:0] q;
  always #5 clk = !clk;
  always @(posedge clk) if (rst) q <= 0; else q <= q + 1;
  initial begin
    #12 rst = 0;
    #100 if (q === 4'd10) $display("COUNTER OK"); else $display("COUNTER WRONG %d", q);
    $finish;
  end
endmodule
