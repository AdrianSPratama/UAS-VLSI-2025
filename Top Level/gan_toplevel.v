// `include "systolic_top.v"
// `include "control_top.v"
// `include "weight_mem.v"
// `include "bias_mem.v"
// `include "out_buffer_mem.v"
// `include "fake_image_mem.v"
// `include "real_image_mem.v"
// `include "mux_5to1.v"
// `include "noise_gen.v"
// `include "mux_3to1.v"
// `include "activation.v"
// `include "tanh.v"

module gan_toplevel (
    input wire clk,
    input wire rst,
    input wire start,

    input wire [323:0] weight0,
    input wire [323:0] weight1,
    input wire [323:0] weight2,
    input wire [323:0] weight3,
    input wire [323:0] weight4,
    input wire [323:0] weight5,

    input wire [35:0] bias0,
    input wire [35:0] bias1,
    input wire [35:0] bias2,
    input wire [35:0] bias3,
    input wire [35:0] bias4,
    input wire [35:0] bias5,

    output wire [11:0] pixel_out0,
    output wire [11:0] pixel_out1,
    output wire [11:0] pixel_out2,
    output wire [11:0] pixel_out3,
    output wire [11:0] pixel_out4,
    output wire [11:0] pixel_out5,
    output wire [11:0] pixel_out6,
    output wire [11:0] pixel_out7,
    output wire [11:0] pixel_out8
    
);

    wire [18:0] control_signals;

    wire [323:0] weight_out;

    wire [35:0] bias_out;

    wire [107:0] data_out_buffer;
    wire Wr_out_mem;
    wire Res_out_mem;
    wire [3:0] Out_counter_out;

    wire [107:0] data_out_fake_image;

    wire Wr_image_mem;
    wire Res_image_mem;

    wire [107:0] data_out_real_image;

    wire [107:0] noise_gen_out;
    wire[23:0] noise_out;

    assign noise_gen_out[83:0] = 84'b0;

    wire [2:0] input_sel;
    wire [107:0] input_to_systolic;

    wire [27:0] mac_out_col0;
    wire [27:0] mac_out_col1;
    wire [27:0] mac_out_col2;
    
    wire Act_mode;

    wire [27:0] activation_in;
    wire [11:0] activation_out;

    wire En_MUX_counter;
    wire Res_MUX_counter;
    wire [3:0] Mux_counter_out;

    wire En_out_counter;
    wire Res_out_counter;

    wire Res_noise_gen;
    wire Start_systolic;
    wire Reset_systolic;

    wire wr_wb_mem;
    wire res_wb_mem;

    wire Flag_systolic_done;

    wire En_wb_counter;
    wire Res_wb_counter;
    wire [3:0] wb_counter_out;

    reg [107:0] reg_input_systolic;

    control_top control_unit (
        .clk(clk),
        .Reset(rst),
        .Start(start),
        .Flag_systolic_done(Flag_systolic_done),
        .control_signals(control_signals),
        .MUX_counter_out(Mux_counter_out),
        .Out_counter_out(Out_counter_out)
    );

    // assign control signals
    assign Res_noise_gen = control_signals[18];
    assign input_sel = control_signals[17:15];
    assign Start_systolic = control_signals[14];
    assign Reset_systolic = control_signals[13];
    assign En_out_counter = control_signals[12];
    assign Res_out_counter = control_signals[11];
    assign Act_mode = control_signals[10];
    assign Wr_out_mem = control_signals[9];
    assign Res_out_mem = control_signals[8];
    assign Wr_image_mem = control_signals[7];
    assign Res_image_mem = control_signals[6];
    assign wr_wb_mem = control_signals[5];
    assign res_wb_mem = control_signals[4];
    assign En_MUX_counter = control_signals[3];
    assign Res_MUX_counter = control_signals[2];
    assign En_wb_counter = control_signals[1];
    assign Res_wb_counter = control_signals[0];
    
    // memori weight
    weight_mem weight_memory (
        .clk(clk),
        .Wr_wb_mem(wr_wb_mem),
        .Res_wb_mem(res_wb_mem),
        .Addr_out(wb_counter_out),
        .data_in0(weight0),
        .data_in1(weight1),
        .data_in2(weight2),
        .data_in3(weight3),
        .data_in4(weight4),
        .data_in5(weight5),
        .data_out(weight_out)
    );

    // memori 
    bias_mem bias_memory (
        .clk(clk),
        .Wr_wb_mem(wr_wb_mem),
        .Res_wb_mem(res_wb_mem),
        .Addr_out(wb_counter_out),
        .data_in0(bias0),
        .data_in1(bias1),
        .data_in2(bias2),
        .data_in3(bias3),
        .data_in4(bias4),
        .data_in5(bias5),
        .data_out(bias_out)
    );

    // memori output buffer
    out_buffer_mem out_buffer (
    .clk(clk),
    .Wr_out_mem(Wr_out_mem),
    .Res_out_mem(Res_out_mem),
    .Out_addr(Out_counter_out),
    .data_in(activation_out), // 12 bit
    .data_out(data_out_buffer) // 108 bit
    );

    // reg fake image 
    

    fake_image_mem fake_image (
            .clk(clk),
            .Wr_image_mem(Wr_image_mem),
            .Res_image_mem(Res_image_mem),
            .data_out(data_out_fake_image),
            .data_in(data_out_buffer)
            );

    // memomri real image
    
    real_image_mem real_image (
        .data_out(data_out_real_image)
    );

    // mux 5-to-1

    
    noise_gen noise_generator (
        .clk(clk),
        .rst(Res_noise_gen),
        .out(noise_out) // 24 bit
    );

    wire [107:0] input_ke_4_systolic;
    assign input_ke_4_systolic = {data_out_buffer[35:0], 72'd0}; // output buffer (tiga dari belakang) with zero padding
    mux_5to1 selector_input_systolic (
        .sel(input_sel),
        .in0(noise_gen_out), // dari noise gen
        .in1(data_out_buffer), // dari output buffer
        .in2(data_out_fake_image), // dari memori fake image
        .in3(data_out_real_image), // dari memori real image
        .in4(input_ke_4_systolic), // output buffer (tiga dari belakang) with zero padding 
        .out(input_to_systolic)
    );

    // systollic array

    

    systolic_top systolic_uut (
    .clk(clk),
    .rst(Reset_systolic),
    .start(Start_systolic),
    .input_x(reg_input_systolic),
    .weight_w_col0(weight_out[323:216]),
    .weight_w_col1(weight_out[215:108]),
    .weight_w_col2(weight_out[107:0]),
    .bias_b(bias_out),

    .mac_out_col0(mac_out_col0),
    .mac_out_col1(mac_out_col1),
    .mac_out_col2(mac_out_col2),
    .done(Flag_systolic_done)
);

    // mux 3-to-1
    

    mux3_3to1 activation_mux (
        .sel(Mux_counter_out[1:0]),
        .in0(mac_out_col0),
        .in1(mac_out_col1),
        .in2(mac_out_col2),
        .out(activation_in)
    );

    // activation function
    

    activation function_inst (
        .in(activation_in),
        .funct_sel(Act_mode),
        .out(activation_out)
    );

    // mux counter
    

    counter_4b counter_mux_inst (
        .clk(clk),
        .rst(Res_MUX_counter),
        .En_count(En_MUX_counter),
        .count(Mux_counter_out)
    );


    // output counter

    counter_4b counter_out_inst (
        .clk(clk),
        .rst(Res_out_counter),
        .En_count(En_out_counter),
        .count(Out_counter_out)
        );

    // counter addr weight

    counter_4b counter_weight_inst (
        .clk(clk),
        .rst(Res_wb_counter),
        .En_count(En_wb_counter),
        .count(wb_counter_out)  
        );

assign pixel_out0 = data_out_buffer[107:96];
assign pixel_out1 = data_out_buffer[95:84];
assign pixel_out2 = data_out_buffer[83:72];
assign pixel_out3 = data_out_buffer[71:60];
assign pixel_out4 = data_out_buffer[59:48];
assign pixel_out5 = data_out_buffer[47:36];
assign pixel_out6 = data_out_buffer[35:24];
assign pixel_out7 = data_out_buffer[23:12];
assign pixel_out8 = data_out_buffer[11:0];


always @(posedge input_sel or posedge Start_systolic) begin
    reg_input_systolic <= input_to_systolic;
end

assign noise_gen_out[107:84] = noise_out;

endmodule