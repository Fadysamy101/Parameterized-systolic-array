

module systolic_array #(
    parameter integer DATAWIDTH = 16,
    parameter integer N_SIZE = 5
)(
    input  logic                              clk,
    input  logic                              rst_n,
    input  logic                              valid_in,
    input  logic [N_SIZE*DATAWIDTH-1:0]      matrix_a_in,    // One column of A
    input  logic [N_SIZE*DATAWIDTH-1:0]      matrix_b_in,    // One row of B
    output logic                              valid_out,
    output logic [$clog2(Max_range_int) * N_SIZE-1:0]  matrix_c_out    // One row of C
);

    localparam longint Max_range_int = N_SIZE * ((2**DATAWIDTH - 1) ** 2);
 
    logic [DATAWIDTH-1:0] a_elements[N_SIZE] [N_SIZE]; 
    logic [DATAWIDTH-1:0] b_elements [N_SIZE] [N_SIZE];
    logic [DATAWIDTH-1:0] a_out[N_SIZE] [N_SIZE]; 
    logic [DATAWIDTH-1:0] b_out[N_SIZE] [N_SIZE];
    logic [$clog2(Max_range_int):0] pe_result[N_SIZE] [N_SIZE];
   

    logic [$clog2(3*N_SIZE+2):0] cycle_counter=0;
     logic [$clog2(N_SIZE):0] load_counter=0;
     logic [$clog2(N_SIZE):0] valid_counter=0;
     logic start=0;
   

    
   
 
always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
       
        for (int i = 0; i < N_SIZE; i++) begin
            for (int j = 0; j < N_SIZE; j++) begin
                a_elements[i][j] <= '0;
                b_elements[i][j] <= '0;
            end
        end
        load_counter <= '0;
        cycle_counter <= '0;
        start <= 0;

    end else begin
        if (valid_in && load_counter < N_SIZE) begin
            for (int i = 0; i < N_SIZE; i++) begin
                a_elements[load_counter][i] <= matrix_a_in[i*DATAWIDTH +: DATAWIDTH];
                b_elements[load_counter][i] <= matrix_b_in[i*DATAWIDTH +: DATAWIDTH];
            end
            load_counter <= load_counter + 1;
            start <= 1;
        end


        if (valid_in && start == 1) begin
            cycle_counter <= cycle_counter + 1;

            for (int i = 0; i < load_counter; i++) begin
                for (int j = 0; j < N_SIZE - 1; j++) begin
                    a_elements[i][j] <= a_elements[i][j + 1];
                    b_elements[i][j] <= b_elements[i][j + 1];
                end
                a_elements[i][N_SIZE - 1] <= '0;
                b_elements[i][N_SIZE - 1] <= '0;
            end
        end
    end
end

   a2 //pe00
   
    generate
        genvar i, j;
        for (i = 0; i < N_SIZE; i++) begin : gen_pe_rows
            for (j = 0; j < N_SIZE; j++) begin : gen_pe_cols
                
                processing_element #(
                    .DATAWIDTH(DATAWIDTH),
                    .N_SIZE(N_SIZE)
                ) pe_inst (
                    .clk(clk),
                    .rst_n(rst_n),
                    
                    // A input: from boundary or left neighbor
                    .a_in((j == 0) ?a_elements[i][0]: a_out[i][j-1]),
                    // B input: from boundary or top neighbor  
                    .b_in((i == 0) ? b_elements[j][0] :b_out[i-1][j]),
              
                    .a_out(a_out[i][j]),
                    .b_out(b_out[i][j]),
                    
      
                  .result(pe_result[i][j])
                );
            end
        end
    endgenerate

always_ff @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    matrix_c_out <= '0;
    valid_counter <= 0;
    //   valid_out <=0;
  end else if (cycle_counter >= 2*N_SIZE - 1 && cycle_counter <= 3*N_SIZE - 1) begin
    matrix_c_out <= '0;  


   for (int j = N_SIZE-1; j >= 0; j--) begin
    $display("pe_result=%h",pe_result[valid_counter][j]);
    matrix_c_out[(N_SIZE-1-j)*($clog2(Max_range_int)+1)+: $clog2(Max_range_int)+1] <= pe_result[valid_counter][j];
    $display("atrix_c_out[(N_SIZE-1-j)*$clog2(Max_range_int)+: $clog2(Max_range_int)]=%h", matrix_c_out[(N_SIZE-1-j)*$clog2(Max_range_int)+: $clog2(Max_range_int)]);
    //   valid_out <=1;
end

    if (valid_counter < N_SIZE - 1)
      valid_counter <= valid_counter + 1;
  end else begin
     //  valid_out <=0;
  end
end

always_comb begin 
if (cycle_counter >= 2*N_SIZE - 1 && cycle_counter <3*N_SIZE )
valid_out=1;
else
valid_out=0;
    
end
endmodule
/*
================================================================================
                      PROCESSING ELEMENT MODULE
================================================================================
*/

module processing_element #(
    parameter integer DATAWIDTH = 16,
    parameter N_SIZE=4 
)(
    input  logic                        clk,
    input  logic                        rst_n,

    

    input  logic [DATAWIDTH-1:0]       a_in,     
    input  logic [DATAWIDTH-1:0]       b_in,      
    
   
    output logic [DATAWIDTH-1:0]       a_out,      
    output logic [DATAWIDTH-1:0]       b_out,      
    
   
    output logic [$clog2(Max_range_int):0]     result    
);
    

    logic [$clog2(Max_range_int):0] accumulator;
    localparam longint Max_range_int = N_SIZE * ((2**DATAWIDTH - 1) ** 2);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            accumulator <= '0;
            a_out <= '0;
            b_out <= '0;
        end else begin
           
            accumulator <= accumulator + (a_in * b_in);
            
            
            a_out <= a_in;  
            b_out <= b_in;  
        end 
    end
    

    assign result = accumulator;
    
endmodule

