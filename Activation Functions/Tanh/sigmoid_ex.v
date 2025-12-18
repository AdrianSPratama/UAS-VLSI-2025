module sigmoid_ex (
    input   wire    signed  [11:0]  in,
    output  wire    signed  [11:0]  out
);
    // Input stage
    wire signed [11:0] tanh_in;
    assign tanh_in = {in[11], in[11:1]};

    // Tanh stage
    wire signed [11:0] tanh_out;
    
    tanh tanh_inst (
        .in(tanh_in), 
        .out(tanh_out)
    );

    // Output stage
    assign out = 12'd128 + {tanh_out[11], tanh_out[11:1]};
endmodule