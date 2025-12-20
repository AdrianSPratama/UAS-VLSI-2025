module mux_5to1(
    input  wire [2:0]  sel,
    input  wire [107:0] in0,
    input  wire [107:0] in1,
    input  wire [107:0] in2,
    input  wire [107:0] in3,
    input  wire [107:0] in4,
    output reg  [107:0] out
);
    always @(*) begin
        case (sel)
            3'd0: out = in0;
            3'd1: out = in1;
            3'd2: out = in2;
            3'd3: out = in3;
            3'd4: out = in4;
            default: out = 108'd0;
        endcase
    end

endmodule