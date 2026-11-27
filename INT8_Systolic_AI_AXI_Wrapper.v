module INT8_Systolic_AI_AXI_Wrapper (
    input wire S_AXI_ACLK,
    input wire S_AXI_ARESETN,
    
    // AXI4-Lite Write Address Channel
    input wire [31:0] S_AXI_AWADDR,
    input wire S_AXI_AWVALID,
    output reg S_AXI_AWREADY,
    
    // AXI4-Lite Write Data Channel
    input wire [31:0] S_AXI_WDATA,
    input wire [3:0] S_AXI_WSTRB,
    input wire S_AXI_WVALID,
    output reg S_AXI_WREADY,
    
    // AXI4-Lite Write Response Channel
    output reg [1:0] S_AXI_BRESP,
    output reg S_AXI_BVALID,
    input wire S_AXI_BREADY,
    
    // AXI4-Lite Read Address Channel
    input wire [31:0] S_AXI_ARADDR,
    input wire S_AXI_ARVALID,
    output reg S_AXI_ARREADY,
    
    // AXI4-Lite Read Data Channel
    output reg [31:0] S_AXI_RDATA,
    output reg [1:0] S_AXI_RRESP,
    output reg S_AXI_RVALID,
    input wire S_AXI_RREADY
);

    // Internal Registers for Control, Weights, and Activations
    reg [31:0] control_reg;
    reg [31:0] wgt_reg_0, wgt_reg_1, wgt_reg_2;
    reg [31:0] act_reg;
    
    // Wires for the 3x3 Systolic Array Output Grid
    wire signed [31:0] array_out_00, array_out_01, array_out_02;
    wire signed [31:0] array_out_10, array_out_11, array_out_12;
    wire signed [31:0] array_out_20, array_out_21, array_out_22;

    // Instantiate 3x3 Systolic Array Core with 9 Direct Coordinate Mappings
    systolic_array_3x3 u_systolic_array (
        .clk(S_AXI_ACLK),
        .rst_n(S_AXI_ARESETN),
        .start(control_reg[0]),
        
        // Weight row inputs
        .w00(wgt_reg_0[7:0]),   .w01(wgt_reg_0[15:8]),  .w02(wgt_reg_0[23:16]),
        .w10(wgt_reg_1[7:0]),   .w11(wgt_reg_1[15:8]),  .w12(wgt_reg_1[23:16]),
        .w20(wgt_reg_2[7:0]),   .w21(wgt_reg_2[15:8]),  .w22(wgt_reg_2[23:16]),
        
        // Activation inputs
        .a0(act_reg[7:0]),
        .a1(act_reg[15:8]),
        .a2(act_reg[23:16]),
        
        // Discrete 9-coordinate outputs
        .out00(array_out_00), .out01(array_out_01), .out02(array_out_02),
        .out10(array_out_10), .out11(array_out_11), .out12(array_out_12),
        .out20(array_out_20), .out21(array_out_21), .out22(array_out_22)
    );
	// VCD Waveform Generation Block for Simulation and Report Screenshots
    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, INT8_Systolic_AI_AXI_Wrapper);
    end

    // AXI4-Lite Write State Machine & Register Decoding
    always @(posedge S_AXI_ACLK or negedge S_AXI_ARESETN) begin
        if (!S_AXI_ARESETN) begin
            S_AXI_AWREADY <= 0;
            S_AXI_WREADY  <= 0;
            S_AXI_BVALID  <= 0;
            S_AXI_BRESP   <= 2'b00;
            control_reg   <= 32'h0;
            wgt_reg_0     <= 32'h0;
            wgt_reg_1     <= 32'h0;
            wgt_reg_2     <= 32'h0;
            act_reg       <= 32'h0;
        end else begin
            S_AXI_AWREADY <= 1;
            S_AXI_WREADY  <= 1;
            if (S_AXI_AWVALID && S_AXI_WVALID && S_AXI_WREADY && S_AXI_AWREADY) begin
                S_AXI_BVALID <= 1;
                case (S_AXI_AWADDR[5:0])
                    6'h00: control_reg <= S_AXI_WDATA;
                    6'h04: wgt_reg_0   <= S_AXI_WDATA;
                    6'h08: wgt_reg_1   <= S_AXI_WDATA;
                    6'h0C: wgt_reg_2   <= S_AXI_WDATA;
                    6'h10: act_reg     <= S_AXI_WDATA;
                    default: ;
                endcase
            end else if (S_AXI_BREADY && S_AXI_BVALID) begin
                S_AXI_BVALID <= 0;
            end
        end
    end

    // AXI4-Lite Read Address & Data Channel Decoder (Maps 0x14 through 0x34 to 9 coordinates)
    always @(posedge S_AXI_ACLK or negedge S_AXI_ARESETN) begin
        if (!S_AXI_ARESETN) begin
            S_AXI_ARREADY <= 0;
            S_AXI_RVALID  <= 0;
            S_AXI_RRESP   <= 2'b00;
            S_AXI_RDATA   <= 32'h0;
        end else begin
            S_AXI_ARREADY <= 1;
            if (S_AXI_ARVALID && S_AXI_ARREADY) begin
                S_AXI_RVALID <= 1;
                case (S_AXI_ARADDR[5:0])
                    6'h00: S_AXI_RDATA <= control_reg;
                    6'h04: S_AXI_RDATA <= wgt_reg_0;
                    6'h08: S_AXI_RDATA <= wgt_reg_1;
                    6'h0C: S_AXI_RDATA <= wgt_reg_2;
                    6'h10: S_AXI_RDATA <= act_reg;
                    6'h14: S_AXI_RDATA <= array_out_00;
                    6'h18: S_AXI_RDATA <= array_out_01;
                    6'h1C: S_AXI_RDATA <= array_out_02;
                    6'h20: S_AXI_RDATA <= array_out_10;
                    6'h24: S_AXI_RDATA <= array_out_11;
                    6'h28: S_AXI_RDATA <= array_out_12;
                    6'h2C: S_AXI_RDATA <= array_out_20;
                    6'h30: S_AXI_RDATA <= array_out_21;
                    6'h34: S_AXI_RDATA <= array_out_22;
                    default: S_AXI_RDATA <= 32'h00000000;
                endcase
            end else if (S_AXI_RREADY && S_AXI_RVALID) begin
                S_AXI_RVALID <= 0;
            end
        end
    end

endmodule
