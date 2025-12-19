// Generator 9 angka random 12-bit menggunakan LFSR 108-bit

module noise_gen (

    input  wire        clk,
    input  wire        rst,
    output wire [11:0]  out1,
    output wire [11:0]  out2,
    output wire [11:0]  out3, 
    output wire [11:0]  out4, 
    output wire [11:0]  out5, 
    output wire [11:0]  out6, 
    output wire [11:0]  out7, 
    output wire [11:0]  out8, 
    output wire [11:0]  out9
);

    reg [107:0] lfsr;
    wire feedback;

    assign feedback = lfsr[107] ^ lfsr[106] ^ lfsr[104] ^ lfsr[102];

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            lfsr      <=108'h2342375AB9456CDE3243A97; // SEED
        end else begin
            lfsr      <= {lfsr[106:0], feedback}; 

        end
    end

    // assign out1 =  $signed(lfsr[11:0]) >>> 2; jika ingin output -1 < x < 1
    assign out1 =  lfsr[11:0];
    assign out2 =  lfsr[23:12];
    assign out3 =  lfsr[35:24];
    assign out4 =  lfsr[47:36];
    assign out5 =  lfsr[59:48];
    assign out6 =  lfsr[71:60];
    assign out7 =  lfsr[83:72];
    assign out8 =  lfsr[95:84];
    assign out9 =  lfsr[107:96];

endmodule