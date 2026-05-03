package mem_pkg;
 
   class Transaction;
 
      // Class variables
      logic [15:0] address;
      logic [7:0]  data_in;
      logic [8:0]  data_out;
      logic [8:0]  expected_data;
 
      // Static class variable - shared across all Transaction objects
      static int error = 0;
 
      // Custom constructor: assigns random values to address and data_in
      function new();
         address = $random;
         data_in = $random;
      endfunction
 
      // Function to print data_out with time
      function void print_data_out();
         $display("@%0t: data_out = %0h", $time, data_out);
      endfunction
 
      // Static function to print time and static error variable
      static function void print_error();
         $display("@%0t: Total errors = %0d", $time, error);
      endfunction
 
      // Function to check expected_data against data_out
      // Increments static error if they don't match
      function void check_data();
         if (data_out !== expected_data) begin
            $display("@%0t: ERROR - expected %0h, got %0h", $time, expected_data, data_out);
            error++;
         end
      endfunction
 
      // Deep copy function
      function Transaction copy();
         Transaction t;
         t = new();
         t.address       = this.address;
         t.data_in       = this.data_in;
         t.data_out      = this.data_out;
         t.expected_data = this.expected_data;
         return t;
      endfunction
 
   endclass
 
endpackage
 
