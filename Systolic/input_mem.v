module input_mem (
    input wire clk,
    input wire En_write,
    input wire rst,
    input wire [3:0] Addr_in,
    input wire [107:0] data_in,
    output wire [11:0] data_out
);

reg [11:0] mem [0:8];

always @(posedge clk) begin
    if (!rst) begin
        mem[0] <= 12'b000000000000;
        mem[1] <= 12'b000000000000;
        mem[2] <= 12'b000000000000;
        mem[3] <= 12'b000000000000;
        mem[4] <= 12'b000000000000;
        mem[5] <= 12'b000000000000;
        mem[6] <= 12'b000000000000;
        mem[7] <= 12'b000000000000;
        mem[8] <= 12'b000000000000;
    end
    else begin
        if (En_write) begin
            mem[0] <= data_in[107:96]; // MSB jadi di addr 0
            mem[1] <= data_in[95:84];
            mem[2] <= data_in[83:72];
            mem[3] <= data_in[71:60];
            mem[4] <= data_in[59:48];
            mem[5] <= data_in[47:36];
            mem[6] <= data_in[35:24]; // MSB jadi di addr 0
            mem[7] <= data_in[23:12];
            mem[8] <= data_in[11:0]; // LSB jadi di addr terbesar
        end 
        else begin
            mem[0] <= mem[0];
            mem[1] <= mem[1];
            mem[2] <= mem[2];
            mem[3] <= mem[3];
            mem[4] <= mem[4];
            mem[5] <= mem[5];
            mem[6] <= mem[6];
            mem[7] <= mem[7];
            mem[8] <= mem[8];
        end
    end
end

assign data_out = mem[Addr_in];

endmodule