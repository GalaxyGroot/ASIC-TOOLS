// Writes a short trace, to check that Verilator can write FST files.
module trace_test;
  reg clk = 0;
  always #5 clk = !clk;
  initial begin
    $dumpfile("trace.fst");
    $dumpvars;
    #100 $finish;
  end
endmodule
