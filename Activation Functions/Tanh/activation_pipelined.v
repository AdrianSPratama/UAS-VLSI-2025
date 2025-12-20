module activation_pipelined #(
    parameter WIDTH_IN      = 28, // Input Q4.8
    parameter FRAC_BITS_IN  = 16
    // Output fixed at Q4.8
)(
    input  wire                         clk, 
    input  wire                         rst,
    input  wire signed [WIDTH_IN-1:0]   in,
    input  wire                         funct_sel, // 0: Tanh, 1: Sigmoid
    output wire signed [11:0]           out   
);
    // Input stage
    wire signed [WIDTH_IN-1:0] tanh_in;
    assign tanh_in = (funct_sel) ? {in[WIDTH_IN-1], in[WIDTH_IN-1:1]} : in;

    // Tanh stage
    wire signed [11:0] tanh_out;
    tanh_pipelined #(
        .WIDTH_IN(WIDTH_IN),
        .FRAC_BITS_IN(FRAC_BITS_IN)
    ) tanh_inst (
        .clk(clk),
        .rst(rst),
        .in(tanh_in), 
        .out(tanh_out)
    );

    // Output stage
    assign out = (funct_sel) ? 12'd128 + {tanh_out[11], tanh_out[11:1]} : tanh_out;
endmodule