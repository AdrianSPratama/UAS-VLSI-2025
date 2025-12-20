module real_image_mem(
    output wire [107:0] data_out
);
    reg [11:0] real_image_reg [0:8];

    initial begin
        // Inisialisasi dengan data citra nyata (contoh data)
        real_image_reg [0] <=  12'b111100000000; // Pixel 1
        real_image_reg [1] <=  12'b000100000000; // Pixel 2
        real_image_reg [2] <=  12'b111100000000; // Pixel 3
        real_image_reg [3] <=  12'b000100000000; // Pixel
        real_image_reg [4] <=  12'b000100000000; // Pixel 5
        real_image_reg [5] <=  12'b000100000000; // Pixel 6
        real_image_reg [6] <=  12'b111100000000; // Pixel 7
        real_image_reg [7] <=  12'b000100000000; // Pixel 8
        real_image_reg [8] <=  12'b111100000000; // Pixel 9 

         

    end

    assign data_out = {real_image_reg[0], real_image_reg[1], real_image_reg[2],
                       real_image_reg[3], real_image_reg[4], real_image_reg[5],
                       real_image_reg[6], real_image_reg[7], real_image_reg[8]};   

endmodule