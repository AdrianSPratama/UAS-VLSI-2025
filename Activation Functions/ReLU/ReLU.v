module ReLU #(
    parameter WIDTH = 12
)(
    input   wire    signed  [WIDTH-1:0]     in,
    output  wire    signed  [WIDTH-1:0]     out
);
    assign out = (in[WIDTH-1]) ? {WIDTH{1'b0}} : in;
endmodule
