// test.sv
// Program block: provides stimulus and checks results
// Uses tasks and queues to separate driving and monitoring

program automatic test(mem_if mem_bus);

   import mem_pkg::*;

   // Queue for write transactions (drive queue)
   Transaction write_q[$];

   // Queue for read transactions (checker queue)
   Transaction read_q[$];

   // -------------------------------------------------------
   // Task: generate write transactions and push into write_q
   // -------------------------------------------------------
   task generate_transactions(int num_trans);
      Transaction t;
      repeat (num_trans) begin
         t = new();
         write_q.push_back(t.copy());
         $display("@%0t: Generated transaction - addr=%0h  data_in=%0h",
                  $time, t.address, t.data_in);
      end
   endtask

   // -------------------------------------------------------
   // Task: get transactions from write_q and drive writes to DUT
   // -------------------------------------------------------
   task drive_write();
      Transaction t;
      while (write_q.size() > 0) begin
         t = write_q.pop_front();

         @mem_bus.cb;  // wait for clock edge first
         mem_bus.cb.write   <= 1;
         mem_bus.cb.read    <= 0;
         mem_bus.cb.address <= t.address;
         mem_bus.cb.data_in <= t.data_in;

         // Expected: even parity bit concatenated with data_in
         t.expected_data = {^t.data_in, t.data_in};

         @mem_bus.cb;  // clock edge - DUT latches the write
         mem_bus.cb.write <= 0;

         // Push to read queue for readback
         read_q.push_back(t.copy());
      end
      @mem_bus.cb;  // one idle cycle after last write
   endtask

   // -------------------------------------------------------
   // Task: drive reads and collect output into read_q
   // -------------------------------------------------------
   task collect_output();
      Transaction t;
      Transaction temp_q[$];

      // Move all from read_q to temp_q
      while (read_q.size() > 0)
         temp_q.push_back(read_q.pop_front());

      while (temp_q.size() > 0) begin
         t = temp_q.pop_front();

         // Assert read - set up signals before clock edge
         @mem_bus.cb;
         mem_bus.cb.read    <= 1;
         mem_bus.cb.write   <= 0;
         mem_bus.cb.address <= t.address;

         // Clock edge: DUT latches read=1 and address, starts outputting
         @mem_bus.cb;
         mem_bus.cb.read <= 0;

         // Wait one more clock - DUT data_out is now stable (registered output)
         @mem_bus.cb;

         // Now sample data_out
         t.data_out = mem_bus.cb.data_out;

         t.print_data_out();

         // Push into read_q for checker
         read_q.push_back(t.copy());
      end
   endtask

   // -------------------------------------------------------
   // Task: checker - compare expected vs actual
   // -------------------------------------------------------
   task checker_task();
      Transaction t;
      while (read_q.size() > 0) begin
         t = read_q.pop_front();
         t.check_data();
      end
   endtask

   // -------------------------------------------------------
   // Main initial block
   // -------------------------------------------------------
   initial begin
      // Initialize all signals
      mem_bus.cb.write   <= 0;
      mem_bus.cb.read    <= 0;
      mem_bus.cb.address <= 0;
      mem_bus.cb.data_in <= 0;

      // Wait a few clocks to settle
      repeat (3) @mem_bus.cb;

      // Step 1: Generate 10 random transactions
      generate_transactions(10);

      // Step 2: Drive all writes
      drive_write();

      // Step 3: Read back and collect output
      collect_output();

      // Step 4: Check results
      checker_task();
   end

   // Final block - print error summary
   final begin
      Transaction::print_error();
   end

endprogram
