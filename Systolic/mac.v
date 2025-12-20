module mac (
    input wire clk,
    input wire rst,
    input wire En_mac_reg,
    input wire Load_bias,
    input wire signed [11:0] x, w, b,
    output wire signed [11:0] x_out,
    output wire signed [27:0] mac_out
);

assign x_out = x; // pass-through x

// Bagian multiplier
wire signed [27:0] mult_out;
assign mult_out = x * w; // Langsung jadiin 28 bit untuk nanti akumulasi

// Bagian adder
reg signed [27:0] out_reg;
wire signed [27:0] adder_out;
assign adder_out = mult_out + out_reg;

// Bagian multiplexer untuk load bias
reg signed [27:0] mux_out;
always @(*) begin
    if (Load_bias) begin
        mux_out = {{16{b[11]}}, b}; // sign-extend b ke 28 bit
    end
    else begin
        mux_out = adder_out;
    end
end

// Bagian register output mac
always @(posedge clk) begin
    if (!rst) begin
        out_reg <= 28'd0;
    end
    else begin
        if (En_mac_reg) begin
            out_reg <= mux_out;
        end
        else begin
            out_reg <= out_reg;
        end
    end
end

// Assign wire output
assign mac_out = out_reg;

endmodule