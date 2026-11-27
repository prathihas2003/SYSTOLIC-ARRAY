module systolic_array_3x3 (
    input wire clk,
    input wire rst_n,
    input wire start,
    
    // Individual Weight Inputs
    input wire signed [7:0] w00, w01, w02,
    input wire signed [7:0] w10, w11, w12,
    input wire signed [7:0] w20, w21, w22,
    
    // Individual Activation Inputs
    input wire signed [7:0] a0,
    input wire signed [7:0] a1,
    input wire signed [7:0] a2,
    
    // Individual Output Matrix Coordinates (9 Independent 32-bit Registers)
    output wire signed [31:0] out00, out01, out02,
    output wire signed [31:0] out10, out11, out12,
    output wire signed [31:0] out20, out21, out22
);

    // Internal Activation Wires (Horizontal)
    wire signed [7:0] act_w [0:2][0:3];
    // Internal Partial Sum Wires (Vertical Grid)
    wire signed [31:0] psum_w [0:3][0:3];
    
    // Input Assignments (Skewed row activations)
    assign act_w[0][0] = a0;
    assign act_w[1][0] = a1;
    assign act_w[2][0] = a2;
    
    // Top boundary partial sums tied to 0
    assign psum_w[0][0] = 32'sd0;
    assign psum_w[0][1] = 32'sd0;
    assign psum_w[0][2] = 32'sd0;

    // Generate 3x3 Grid of PEs
    genvar row, col;
    generate
        for (row = 0; row < 3; row = row + 1) begin : R
            for (col = 0; col < 3; col = col + 1) begin : C
                wire signed [7:0] current_wgt;
                assign current_wgt = (row == 0 && col == 0) ? w00 :
                                     (row == 0 && col == 1) ? w01 :
                                     (row == 0 && col == 2) ? w02 :
                                     (row == 1 && col == 0) ? w10 :
                                     (row == 1 && col == 1) ? w11 :
                                     (row == 1 && col == 2) ? w12 :
                                     (row == 2 && col == 0) ? w20 :
                                     (row == 2 && col == 1) ? w21 : w22;

                processing_element PE (
                    .clk(clk),
                    .rst_n(rst_n),
                    .act_in(act_w[row][col]),
                    .wgt_in(current_wgt),
                    .wgt_en(start),
                    .psum_in(psum_w[row][col]),
                    .act_out(act_w[row][col+1]),
                    .psum_out(psum_w[row+1][col])
                );
            end
        end
    endgenerate

    // True Discrete Output Grid Mapping from Array Accumulators
    assign out00 = psum_w[1][0];
    assign out01 = psum_w[1][1];
    assign out02 = psum_w[1][2];
    
    assign out10 = psum_w[2][0];
    assign out11 = psum_w[2][1];
    assign out12 = psum_w[2][2];
    
    assign out20 = psum_w[3][0];
    assign out21 = psum_w[3][1];
    assign out22 = psum_w[3][2];

endmodule