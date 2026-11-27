module processing_element (
    input wire clk,
    input wire rst_n,
    input wire signed [7:0] act_in,   // 8-bit Input Activation
    input wire signed [7:0] wgt_in,   // 8-bit Stationary Weight
    input wire wgt_en,               // Enable signal to load weight
    input wire signed [31:0] psum_in,   // 32-bit Partial Sum from Top PE
    
    output reg signed [7:0] act_out,   // Passed Activation to Right PE
    output reg signed [31:0] psum_out  // Accumulated Partial Sum to Bottom PE
);

    reg signed [7:0] weight_reg;

    // Weight-Stationary Register Loading
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            weight_reg <= 8'sd0;
        end else if (wgt_en) begin
            weight_reg <= wgt_in;
        end
    end

    // MAC Operation with Dynamic Zero-Gating
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            act_out <= 8'sd0;
            psum_out <= 32'sd0;
        end else begin
            // Pass activation horizontally
            act_out <= act_in;
            
            // Dynamic Zero-Gating: Suppress MAC if activation is zero to save power
            if (act_in == 8'sd0) begin
                psum_out <= psum_in; // Bypass multiplier, preventing logic switching
            end else begin
                // Execute standard INT8 multiply and 32-bit accumulate
                psum_out <= psum_in + (act_in * weight_reg);
            end
        end
    end
endmodule