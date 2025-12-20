module weight_mem (
    input wire clk,
    input wire Res_wb_mem,
    input wire Wr_wb_mem,
    input wire [2:0] Addr_out,
    input wire [323:0] data_in0,
    input wire [323:0] data_in1,
    input wire [323:0] data_in2,
    input wire [323:0] data_in3,
    input wire [323:0] data_in4,
    input wire [323:0] data_in5,
    output wire [323:0] data_out
);

// Memory array: 6 locations, each 324 bits wide
reg [323:0] mem_array [0:5];

// Write operation
always @(posedge clk) begin
    if (!Res_wb_mem) begin
        // Reset memory to zero
        mem_array[0] <= 324'b0;
        mem_array[1] <= 324'b0;
        mem_array[2] <= 324'b0;
        mem_array[3] <= 324'b0;
        mem_array[4] <= 324'b0;
        mem_array[5] <= 324'b0;
    end
    else begin
        if (Wr_wb_mem) begin
            mem_array[0] <= data_in0;
            mem_array[1] <= data_in1;
            mem_array[2] <= data_in2;
            mem_array[3] <= data_in3;
            mem_array[4] <= data_in4;
            mem_array[5] <= data_in5;
        end
        else begin
            // No write operation
            mem_array[0] <= mem_array[0];
            mem_array[1] <= mem_array[1];
            mem_array[2] <= mem_array[2];
            mem_array[3] <= mem_array[3];
            mem_array[4] <= mem_array[4];
            mem_array[5] <= mem_array[5];
        end
    end
end

// Read operation
assign data_out = mem_array[Addr_out];

endmodule