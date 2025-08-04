module TB #(
    parameter integer DATAWIDTH = 16,
    parameter integer N_SIZE = 5
);
    logic clk, rst_n, valid_in;
    logic [N_SIZE*DATAWIDTH-1:0] matrix_a_in;
    logic [N_SIZE*DATAWIDTH-1:0] matrix_b_in;
    logic valid_out;
    logic [$clog2(Max_range_int) * N_SIZE-1:0] matrix_c_out;
    logic [5:0] debug_signal=0;
    systolic_array #(.DATAWIDTH(DATAWIDTH), .N_SIZE(N_SIZE)) s1(.*);
    localparam longint Max_range_int = N_SIZE * ((2**DATAWIDTH - 1) ** 2);
     int valued1=$clog2(Max_range_int);
    parameter CLOCK_PERIOD = 100;
    
    // Add log file handle
    integer log_file;
    
    initial begin
        clk = 0;
        forever #(CLOCK_PERIOD / 2) clk = ~clk;
    end
    
    initial begin
        // Open log file
        log_file = $fopen("file.log", "w");
        
        rst_n = 0;
        valid_in = 0;
        matrix_a_in = '0;
        matrix_b_in = '0;
        @(negedge clk);
        rst_n = 1;
        @(negedge clk);
        valid_in=1;
         matrix_a_in=12'hAC0;
         matrix_b_in=12'h970;
         @(negedge clk);
          matrix_a_in=12'hFA0;
         matrix_b_in=12'h820;
         @(negedge clk);
        matrix_a_in=0;
        matrix_b_in=0;

       
        @(negedge valid_out);
        $display("First case is done resetting ..");
        debug_signal++;
        rst_n = 0;
        valid_in = 0;
        matrix_a_in = '0;
        matrix_b_in = '0;
        @(negedge clk);
        rst_n = 1;
        @(negedge clk);
        rst_n = 0;
        valid_in = 0;
        matrix_a_in = '0;
        matrix_b_in = '0;
        @(negedge clk);
        rst_n = 1;
        @(negedge clk);
        valid_in=1;
         matrix_a_in=64'h000A000A000A000A;
         matrix_b_in=64'h000A000A000A000A;
         @(negedge clk);
          matrix_a_in=64'h000A000A000A000A;
         matrix_b_in=64'h000A000A000A000A;
         @(negedge clk);
         matrix_a_in=64'h000A000A000A000A;
         matrix_b_in=64'h000A000A000A000A;
              @(negedge clk);
           @(negedge valid_out);
        $display("sceond case is done resetting ..");
         debug_signal++;    
          rst_n = 0;
        valid_in = 0;
        matrix_a_in = '0;
        matrix_b_in = '0;
        @(negedge clk);
        rst_n = 1;
        @(negedge clk);
        valid_in=1;
         matrix_a_in=80'h000F000F000F000F000F;
         matrix_b_in=80'h000F000F000F000F000F;
         @(negedge clk);
         matrix_a_in=80'h000F000F000F000F000F;
         matrix_b_in=80'h000F000F000F000F000F;
         @(negedge clk);
         matrix_a_in=80'h000F000F000F000F000F;
         matrix_b_in=80'h000F000F000F000F000F;
              @(negedge clk);
           @(negedge valid_out);
        $display("third case is done resetting ..");
         debug_signal++;    
        
        rst_n = 0;
        valid_in = 0;
        matrix_a_in = '0;
        matrix_b_in = '0;
        @(negedge clk);
        rst_n = 1;
        @(negedge clk);
        valid_in=1;
         matrix_a_in=12'hCAD;
         matrix_b_in=12'h960;
         @(negedge clk);
          matrix_a_in=12'hFDC;
         matrix_b_in=12'h860;
         @(negedge clk);
         matrix_a_in=12'hABB;
         matrix_b_in=12'h751;
          @(negedge clk);
        
           @(negedge valid_out);
        $display("Fourth case is done resetting ..");
         debug_signal++;    
        rst_n = 0;
        valid_in = 0;
        matrix_a_in = '0;
        matrix_b_in = '0;
        @(negedge clk);
        rst_n = 1;
        @(negedge clk);
        valid_in=1;
        matrix_a_in = 80'h0001000200030004_0005;  // Row 1: [1, 2, 3, 4, 5]
        matrix_b_in = 80'h00010006000B0010_0015;  // Col 1: [1, 6, 11, 16, 21]
        @(negedge clk);
        matrix_a_in = 80'h0006000700080009_000A;  // Row 2: [6, 7, 8, 9, 10]
        matrix_b_in = 80'h00020007000C0011_0016;  // Col 2: [2, 7, 12, 17, 22]
        @(negedge clk);
        matrix_a_in = 80'h000B000C000D000E_000F;  // Row 3: [11, 12, 13, 14, 15]
        matrix_b_in = 80'h00030008000D0012_0017;  // Col 3: [3, 8, 13, 18, 23]
        @(negedge clk);
        matrix_a_in = 80'h0010001100120013_0014;  // Row 4: [16, 17, 18, 19, 20]
        matrix_b_in = 80'h00040009000E0013_0018;  // Col 4: [4, 9, 14, 19, 24]
        @(negedge clk);
        matrix_a_in = 80'h0015001600170018_0019;  // Row 5: [21, 22, 23, 24, 25]
        matrix_b_in = 80'h0005000A000F0014_0019;  // Col 5: [5, 10, 15, 20, 25]
        @(negedge clk);
                @(negedge valid_out);
        $display("Fifth case is done resetting ..");
         $stop;
         
        // Close log file
        $fclose(log_file);
    end
   
    // Monitor key signals - write to both console and log file
    initial begin
        forever begin
            @(posedge clk);
            $monitor("Time=%0t | rst_n=%b | valid_in=%b | A_in=0x%0h | B_in=0x%0h | valid_out=%b | C_out=%0h| Cycle_counts=%h",
                     $time, rst_n, valid_in, matrix_a_in, matrix_b_in, valid_out, matrix_c_out,s1.cycle_counter);
            $fwrite(log_file, "Time=%0t | rst_n=%b | valid_in=%b | A_in=0x%0h | B_in=0x%0h | valid_out=%b | C_out=%0h| Cycle_counts=%0h \n",
                     $time, rst_n, valid_in, matrix_a_in, matrix_b_in, valid_out, matrix_c_out,s1.cycle_counter);
        end
    end
endmodule