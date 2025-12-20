// Generator 2 angka random 12-bit menggunakan LFSR 26-bit

module noise_gen (

    input  wire        clk,
    input  wire        rst,
    output wire [11:0]  out1,
    output wire [11:0]  out2
);

    reg [25:0] lfsr;
    wire feedback;

    assign feedback = lfsr[25] ^ lfsr[5] ^ lfsr[1] ^ lfsr[0];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            lfsr      <=26'habcde; // SEED
        end else begin
            lfsr      <= {lfsr[24:0], feedback}; 

        end
    end

    // assign out1 =  $signed(lfsr[11:0]) >>> 2; jika ingin output -1 < x < 1
    assign out1 =  lfsr[11:0];
    assign out2 =  lfsr[23:12];

endmodule