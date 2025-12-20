module out_buffer_mem (
    input wire clk,
    input wire Res_out_mem,
    input wire Wr_out_mem,
    input wire [3:0] Out_addr,
    input wire [11:0] data_in,
    output wire [107:0] data_out
);

// Memory array: 9 locations, each 12 bits wide
reg [11:0] mem_array [0:8];

// Write operation
always @(posedge clk) begin
    if (!Res_out_mem) begin
        // Reset memory to zero
        mem_array[0] <= 12'b0;
        mem_array[1] <= 12'b0;
        mem_array[2] <= 12'b0;
        mem_array[3] <= 12'b0;
        mem_array[4] <= 12'b0;
        mem_array[5] <= 12'b0;
        mem_array[6] <= 12'b0;
        mem_array[7] <= 12'b0;
        mem_array[8] <= 12'b0;
    end
    else begin
        if (Wr_out_mem) begin
            mem_array[Out_addr] <= data_in;
        end
        else begin
            // No write operation
            mem_array[0] <= mem_array[0];
            mem_array[1] <= mem_array[1];
            mem_array[2] <= mem_array[2];
            mem_array[3] <= mem_array[3];
            mem_array[4] <= mem_array[4];
            mem_array[5] <= mem_array[5];
            mem_array[6] <= mem_array[6];
            mem_array[7] <= mem_array[7];
            mem_array[8] <= mem_array[8];
        end
    end
end

// Read operation
assign data_out = {mem_array[0], mem_array[1], mem_array[2], mem_array[3],
                   mem_array[4], mem_array[5], mem_array[6],
                   mem_array[7], mem_array[8]};

endmodule