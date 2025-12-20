module fake_image_mem (
    input wire clk,
    input wire Wr_image_mem,
    input wire Res_image_mem,
    input wire [107:0] data_in,
    output wire [107:0] data_out
);

reg [107:0] fake_image_reg;

always @(posedge clk) begin
    if (!Res_image_mem) begin
        fake_image_reg <= 108'b0;
    end 
    else begin
        if (Wr_image_mem) begin
        // Contoh data palsu, bisa diganti sesuai kebutuhan
            fake_image_reg <= data_in;
        end
        else begin
            fake_image_reg <= fake_image_reg;
        end
    end
end

assign data_out = fake_image_reg;

endmodule