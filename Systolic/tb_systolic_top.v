`timescale 1ns / 1ps

`include "systolic_top.v" 

module tb_systolic_top;

    // Inputs
    reg clk;
    reg rst;
    reg start;
    reg [35:0] input_x;
    reg [35:0] weight_w_col0;
    reg [35:0] weight_w_col1;
    reg [35:0] weight_w_col2;
    reg [35:0] bias_b;

    // Outputs
    wire [27:0] mac_out_col0;
    wire [27:0] mac_out_col1;
    wire [27:0] mac_out_col2;

    // Instantiate the Unit Under Test (UUT)
    systolic_top uut (
        .clk(clk), 
        .rst(rst), 
        .start(start), 
        .input_x(input_x), 
        .weight_w_col0(weight_w_col0), 
        .weight_w_col1(weight_w_col1), 
        .weight_w_col2(weight_w_col2), 
        .bias_b(bias_b), 
        .mac_out_col0(mac_out_col0), 
        .mac_out_col1(mac_out_col1), 
        .mac_out_col2(mac_out_col2)
    );

    // Clock generation (Period = 10ns)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Helper function to pack 3x 12-bit values into 36-bit
    function [35:0] pack_3x12;
        input [11:0] val0; // MSB (mem[0])
        input [11:0] val1;
        input [11:0] val2; // LSB (mem[2])
        begin
            pack_3x12 = {val0, val1, val2};
        end
    endfunction

    // Test Stimulus
    initial begin
        // 1. Inisialisasi & Reset
        $display("=== Mulai Simulasi Systolic Array ===");
        $dumpfile("systolic_wave.vcd"); // Untuk melihat waveform
        $dumpvars(0, tb_systolic_top);

        rst = 0;
        start = 0;
        input_x = 0;
        weight_w_col0 = 0;
        weight_w_col1 = 0;
        weight_w_col2 = 0;
        bias_b = 0;

        #20;
        rst = 1; // Release reset (Active Low based on DUT)
        #10;

        // 2. Setup Data (Terjadi saat State S1/S2 dimana En_write = 1 dan Load_bias = 1)
        // Kita akan menghitung: Y = X * W + B
        
        // Input Vector X = [1, 2, 3]
        // Note: Code input_mem menaruh MSB di mem[0].
        // input_x[35:24] = 1, input_x[23:12] = 2, input_x[11:0] = 3
        input_x = pack_3x12(12'd1, 12'd2, 12'd3);

        // Weights Column 0: [10, 10, 10]
        weight_w_col0 = pack_3x12(12'd10, 12'd10, 12'd10);
        
        // Weights Column 1: [2, 4, 6]
        weight_w_col1 = pack_3x12(12'd2, 12'd4, 12'd6);

        // Weights Column 2: [-1, -2, -5] (Menggunakan signed numbers)
        // -1 = 12'hFFF, -2 = 12'hFFE, -5 = 12'hFFB (dalam 2's complement 12-bit)
        weight_w_col2 = pack_3x12(-12'd1, -12'd2, -12'd5);

        // Bias [5, 10, 20]
        // Bias Col 0 (MSB) = 5
        // Bias Col 1 = 10
        // Bias Col 2 (LSB) = 20
        bias_b = pack_3x12(12'd5, 12'd10, 12'd20);

        $display("Data Loaded into Inputs...");
        #20; // Tunggu sebentar agar data stabil dan tertulis ke memori (karena En_write aktif di awal)

        // 3. Start Calculation
        $display("Starting Calculation...");
        start = 1;
        #10; // Pulse start
        start = 0;

        // 4. Tunggu hingga selesai
        // State machine berjalan dari S1 hingga S9. Butuh sekitar 10-15 clock.
        wait(uut.control_unit.state == 4'b1001); // Tunggu sampai State S9
        #20; // Tambahan delay untuk settling

        // 5. Cek Hasil dan Display
        $display("=== Hasil Perhitungan ===");
        
        // Expected Logic Calculation:
        // Col 0: (1*10) + (2*10) + (3*10) + Bias(5) = 10 + 20 + 30 + 5 = 65
        // Col 1: (1*2)  + (2*4)  + (3*6)  + Bias(10)= 2 + 8 + 18 + 10 = 38
        // Col 2: (1*-1) + (2*-2) + (3*-5) + Bias(20)= -1 - 4 - 15 + 20 = 0
        
        $display("Output Col 0 (Exp: 65) : %d", $signed(mac_out_col0));
        $display("Output Col 1 (Exp: 38) : %d", $signed(mac_out_col1));
        $display("Output Col 2 (Exp: 0)  : %d", $signed(mac_out_col2));

        if(mac_out_col0 == 65 && mac_out_col1 == 38 && mac_out_col2 == 0)
            $display("STATUS: PASS - Semua hasil sesuai.");
        else
            $display("STATUS: FAIL - Hasil tidak sesuai.");

        #20;
        $finish;
    end

endmodule