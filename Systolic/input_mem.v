module input_mem (
    input wire clk,
    input wire En_write,
    input wire rst,
    input wire [1:0] Addr_in,
    input wire [35:0] data_in,
    output wire [11:0] data_out
);

reg [11:0] mem [0:2];

always @(posedge clk) begin
    if (!rst) begin
        mem[0] <= 12'b000000000000;
        mem[1] <= 12'b000000000000;
        mem[2] <= 12'b000000000000;
    end
    else begin
        if (En_write) begin
            mem[0] <= data_in[35:24]; // MSB jadi di addr 0
            mem[1] <= data_in[23:12];
            mem[2] <= data_in[11:0]; // LSB jadi di addr terbesar
        end 
        else begin
            mem[0] <= mem[0];
            mem[1] <= mem[1];
            mem[2] <= mem[2];
        end
    end
end

assign data_out = mem[Addr_in];

endmodule