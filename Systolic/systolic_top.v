`include "systolic_control.v"
`include "input_mem.v"
`include "counter_4b.v"
`include "mac.v"


module systolic_top (
    input wire clk,
    input wire rst,
    input wire start,
    input wire [107:0] input_x,
    input wire [107:0] weight_w_col0,
    input wire [107:0] weight_w_col1,
    input wire [107:0] weight_w_col2,
    input wire [35:0] bias_b,
    output wire [27:0] mac_out_col0,
    output wire [27:0] mac_out_col1,
    output wire [27:0] mac_out_col2,
    output wire done
);

// Bagian control unit
wire [9:0] control_signals;
systolic_control control_unit (
    .clk(clk),
    .rst(rst),
    .start(start),
    .control_signals(control_signals),
    .count_0(count_0)
);

// Memecah sinyal kontrol
wire En_write = control_signals[9];
wire Load_bias = control_signals[8];
wire Res_reg_all = control_signals[7];
wire En_mac00_reg = control_signals[6];
wire En_mac01_reg = control_signals[5];
wire En_mac02_reg = control_signals[4];
wire En_counter_0 = control_signals[3];
wire En_counter_1 = control_signals[2];
wire En_counter_2 = control_signals[1];
wire Flag_done = control_signals[0];

// Assign done signal
assign done = Flag_done;

// Bagian counter
wire [3:0] count_0;
counter_4b counter_0 (
    .clk(clk),
    .rst(Res_reg_all),
    .En_count(En_counter_0),
    .count(count_0)
);

wire [3:0] count_1;
counter_4b counter_1 (
    .clk(clk),
    .rst(Res_reg_all),
    .En_count(En_counter_1),
    .count(count_1)
);

wire [3:0] count_2;
counter_4b counter_2 (
    .clk(clk),
    .rst(Res_reg_all),
    .En_count(En_counter_2),
    .count(count_2)
);

// Bagian input memory x
wire signed [11:0] x0;
input_mem input_memory_x (
    .clk(clk),
    .En_write(En_write),
    .rst(Res_reg_all),
    .Addr_in(count_0[3:0]),
    .data_in(input_x),
    .data_out(x0)
);

// Bagian weight memory w untuk kolom 0
wire signed [11:0] w0, w1, w2;
input_mem weight_memory_w_col0 (
    .clk(clk),
    .En_write(En_write),
    .rst(Res_reg_all),
    .Addr_in(count_0[3:0]),
    .data_in(weight_w_col0),
    .data_out(w0)
);

// Bagian weight memory w untuk kolom 1
input_mem weight_memory_w_col1 (
    .clk(clk),
    .En_write(En_write),
    .rst(Res_reg_all),
    .Addr_in(count_1[3:0]),
    .data_in(weight_w_col1),
    .data_out(w1)
);

// Bagian weight memory w untuk kolom 2
input_mem weight_memory_w_col2 (
    .clk(clk),
    .En_write(En_write),
    .rst(Res_reg_all),
    .Addr_in(count_2[3:0]),
    .data_in(weight_w_col2),
    .data_out(w2)
);

// Bagian mac untuk kolom 0
mac mac_col0 (
    .clk(clk),
    .rst(Res_reg_all),
    .En_mac_reg(En_mac00_reg),
    .Load_bias(Load_bias),
    .x(x0),
    .w(w0),
    .b(bias_b[35:24]), // Bias kolom 0 adalah MSB
    .x_out(), // Tidak digunakan
    .mac_out(mac_out_col0)
);

// Register penyambung output mac kolom 0 ke input x kolom 1
reg signed [11:0] x1;
always @(posedge clk) begin
    if (!Res_reg_all) begin
        x1 <= 12'd0;
    end
    else begin
        x1 <= x0;
    end
end

// Bagian mac untuk kolom 1
mac mac_col1 (
    .clk(clk),
    .rst(Res_reg_all),
    .En_mac_reg(En_mac01_reg),
    .Load_bias(Load_bias),
    .x(x1),
    .w(w1),
    .b(bias_b[23:12]), // Bias kolom 1 adalah tengah
    .x_out(), // Tidak digunakan
    .mac_out(mac_out_col1)
);

// Register penyambung output mac kolom 1 ke input x kolom 2
reg signed [11:0] x2;
always @(posedge clk) begin
    if (!Res_reg_all) begin
        x2 <= 12'd0;
    end
    else begin
        x2 <= x1;
    end
end

// Bagian mac untuk kolom 2
mac mac_col2 (
    .clk(clk),
    .rst(Res_reg_all),
    .En_mac_reg(En_mac02_reg),
    .Load_bias(Load_bias),
    .x(x2),
    .w(w2),
    .b(bias_b[11:0]), // Bias kolom 2 adalah LSB
    .x_out(), // Tidak digunakan
    .mac_out(mac_out_col2)
);

endmodule