module top;

   bit clk;
   always #50 clk = ~clk;

   mem_if mem_bus(clk);
   my_mem dut(mem_bus.DUT);
   test t1(mem_bus);

   initial begin
      $dumpfile("wave.vcd");
      $dumpvars(0, top);
   end

endmodule
