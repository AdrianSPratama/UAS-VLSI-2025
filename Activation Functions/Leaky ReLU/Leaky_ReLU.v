module Leaky_ReLU #(
    parameter WIDTH = 12
)(
    input   wire    signed  [WIDTH-1:0]     in,
    output  wire    signed  [WIDTH-1:0]     out
);
    // leaky factor 0.015625 = 1/64 -> in >>> 6
    assign out = (in[WIDTH-1]) ? {{6{in[WIDTH-1]}}, in[WIDTH-1:6]} : in;  
endmodule
