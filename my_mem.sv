// my_mem.sv
// Synchronous 8-bit x 64K (512kBit) RAM with even parity
// Uses interface for I/O

module my_mem(mem_if.DUT mem_bus);

   // 9-bit associative array using logic data type
   logic [8:0] mem_array[int];

   always @(posedge mem_bus.clk) begin
      if (mem_bus.write)
         mem_array[mem_bus.address] <= {^mem_bus.data_in, mem_bus.data_in};
      else if (mem_bus.read)
         mem_bus.data_out <= mem_array[mem_bus.address];
   end

endmodule
