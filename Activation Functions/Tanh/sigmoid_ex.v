module sigmoid_ex #(
    parameter WIDTH_IN      = 12, // Input Q4.8
    parameter FRAC_BITS_IN  = 8
    // Output fixed at Q4.8
)(
    input   wire    signed  [WIDTH_IN-1:0]    in,
    output  wire    signed  [11:0]          out
);
    // Input stage
    wire signed [WIDTH_IN-1:0] tanh_in;
    assign tanh_in = {in[WIDTH_IN-1], in[WIDTH_IN-1:1]};

    // Tanh stage
    wire signed [11:0] tanh_out;
    
    tanh #(
        .WIDTH_IN(WIDTH_IN),
        .FRAC_BITS_IN(FRAC_BITS_IN)
    ) tanh_inst (
        .in(tanh_in), 
        .out(tanh_out)
    );

    // Output stage
    assign out = 12'd128 + {tanh_out[11], tanh_out[11:1]};
endmodule