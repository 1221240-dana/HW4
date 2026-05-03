interface mem_if(input bit clk);
   logic        write;
   logic        read;
   logic [7:0]  data_in;
   logic [15:0] address;
   logic [8:0]  data_out;
 
   // Clocking block - posedge clk because DUT flip-flops are positive edge triggered
   // Testbench drives/observes ONLY through this clocking block
   clocking cb @(posedge clk);
      output write;
      output read;
      output data_in;
      output address;
      input  data_out;
   endclocking
 
   // Modport for DUT - does NOT include the clocking block
   modport DUT (
      input  clk,
      input  write,
      input  read,
      input  data_in,
      input  address,
      output data_out
   );
 
   // Checker: prevent read and write asserted at the same time
   always @(posedge clk) begin
      if (read && write)
         $display("@%0t: ERROR - read and write asserted at the same time!", $time);
   end
 
endinterface
