`timescale 1ns / 1ps

`include "gan_toplevel.v"

module tb_gan_toplevel;

    // Inputs
    reg clk;
    reg rst;
    reg start;

    reg [323:0] weight0;
    reg [323:0] weight1;
    reg [323:0] weight2;
    reg [323:0] weight3;
    reg [323:0] weight4;
    reg [323:0] weight5;

    reg [35:0] bias0;
    reg [35:0] bias1;
    reg [35:0] bias2;
    reg [35:0] bias3;
    reg [35:0] bias4;
    reg [35:0] bias5;

    // Outputs
    wire [11:0] pixel_out0;
    wire [11:0] pixel_out1;
    wire [11:0] pixel_out2;
    wire [11:0] pixel_out3;
    wire [11:0] pixel_out4;
    wire [11:0] pixel_out5;
    wire [11:0] pixel_out6;
    wire [11:0] pixel_out7;
    wire [11:0] pixel_out8;

    // Instantiate the Unit Under Test (UUT)
    gan_toplevel uut (
        .clk(clk), 
        .rst(rst), 
        .start(start), 
        .weight0(weight0), 
        .weight1(weight1), 
        .weight2(weight2), 
        .weight3(weight3), 
        .weight4(weight4), 
        .weight5(weight5), 
        .bias0(bias0), 
        .bias1(bias1), 
        .bias2(bias2), 
        .bias3(bias3), 
        .bias4(bias4), 
        .bias5(bias5), 
        .pixel_out0(pixel_out0), 
        .pixel_out1(pixel_out1), 
        .pixel_out2(pixel_out2), 
        .pixel_out3(pixel_out3), 
        .pixel_out4(pixel_out4), 
        .pixel_out5(pixel_out5), 
        .pixel_out6(pixel_out6), 
        .pixel_out7(pixel_out7), 
        .pixel_out8(pixel_out8)
    );

    // Clock generation (100MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk; 
    end

    // Helper functions for packing weights (Q4.8 Fixed Point)
    function [107:0] pack_col_2; 
        input [11:0] v0, v1;
        begin
            pack_col_2 = {v0, v1, 84'd0};
        end
    endfunction

    function [107:0] pack_col_3; 
        input [11:0] v0, v1, v2;
        begin
            pack_col_3 = {v0, v1, v2, 72'd0};
        end
    endfunction

    function [107:0] pack_col_9; 
        input [11:0] v0, v1, v2, v3, v4, v5, v6, v7, v8;
        begin
            pack_col_9 = {v0, v1, v2, v3, v4, v5, v6, v7, v8};
        end
    endfunction

    // -------------------------------------------------------------------------
    // MONITORING BLOCK
    // Menampilkan output MAC setiap kali proses Systolic Array selesai (Done High)
    // Menggunakan hierarchical referencing (uut.signal_name) untuk mengakses sinyal internal
    // -------------------------------------------------------------------------
    always @(posedge clk) begin
        if (uut.Flag_systolic_done) begin
            $display("[Time %0t] Systolic Process Finished!", $time);
            $display("    MAC Col 0 (Q12.16): %d (Hex: %h)", $signed(uut.mac_out_col0), uut.mac_out_col0);
            $display("    MAC Col 1 (Q12.16): %d (Hex: %h)", $signed(uut.mac_out_col1), uut.mac_out_col1);
            $display("    MAC Col 2 (Q12.16): %d (Hex: %h)", $signed(uut.mac_out_col2), uut.mac_out_col2);
            $display("---------------------------------------------------------------");
        end
    end

    initial begin
        // vcd
        $display("=== Mulai Simulasi GAN Top Level ===");
        $dumpfile("gan_toplevel_wave.vcd"); // Untuk melihat waveform
        $dumpvars(0, tb_gan_toplevel);
        
        // Initialize Inputs
        rst = 0; // RESET ACTIVE (Active Low)
        start = 0;
        
        // =========================================================================
        // WEIGHT & BIAS CONFIGURATION (Q4.8 Fixed Point)
        // =========================================================================

        // Slot 0: Generator Layer 2
        weight0 = { 
            pack_col_2(12'd7, 12'd17),    // Col 0
            pack_col_2(12'd43, 12'd7),    // Col 1
            pack_col_2(12'hFC8, 12'hFDF)  // Col 2
        };
        bias0 = {12'd113, 12'd51, 12'hFE4};

        // Slot 1: Generator Layer 3 (Batch 1: Neurons 0-2)
        weight1 = {
            pack_col_3(12'hFF4, 12'hFFA, 12'd13),  
            pack_col_3(12'd44, 12'd12, 12'd18),   
            pack_col_3(12'd89, 12'd37, 12'd19)    
        };
        bias1 = {12'hFE2, 12'd146, 12'd5};

        // Slot 2: Generator Layer 3 (Batch 2: Neurons 3-5)
        weight2 = {
            pack_col_3(12'd101, 12'd49, 12'hFF2),  
            pack_col_3(12'hFDC, 12'd35, 12'd8),    
            pack_col_3(12'd108, 12'd30, 12'hFE6)   
        };
        bias2 = {12'd143, 12'hFF0, 12'd150};

        // Slot 3: Generator Layer 3 (Batch 3: Neurons 6-8)
        weight3 = {
            pack_col_3(12'd20, 12'hFE2, 12'd23),  
            pack_col_3(12'd34, 12'd33, 12'hFDB),  
            pack_col_3(12'd17, 12'd41, 12'hFE5)   
        };
        bias3 = {12'hFFA, 12'd178, 12'hFFF};

        // Slot 4: Discriminator Layer 2
        weight4 = {
            pack_col_9(12'hFDB, 12'hFB4, 12'hFF4, 12'hFC5, 12'hFEC, 12'hFDD, 12'd3, 12'hFC1, 12'd25),
            pack_col_9(12'd18, 12'd118, 12'hFD8, 12'd100, 12'hFFE, 12'd109, 12'd16, 12'd118, 12'hFFF),
            pack_col_9(12'd37, 12'd40, 12'hFFA, 12'hFEE, 12'd16, 12'hFEF, 12'hFE4, 12'hFF1, 12'd29)
        };
        bias4 = {12'd82, 12'hECE, 12'd0};

        // Slot 5: Discriminator Layer 3
        weight5 = {
            pack_col_3(12'hF57, 12'd436, 12'd4), 
            108'd0, 
            108'd0  
        };
        bias5 = {12'hF88, 12'd0, 12'd0};

        // ---------------------------------------------------------------------
        // RESET SEQUENCE (Active Low)
        // ---------------------------------------------------------------------
        // Hold Reset Low (Active)
        #100;
        
        // Release Reset (High)
        rst = 1;
        $display("[Time %0t] Reset Released (Active Low Logic)", $time);
        
        // Wait a bit before Start
        #20;

        // Pulse Start
        start = 1;
        #10; // 1 clock cycle pulse (at 100MHz, period 10ns)
        start = 0;
        $display("[Time %0t] Start Pulse Triggered", $time);

        // Wait for simulation to finish
        // Durasi diperpanjang untuk memastikan semua tahapan (Gen L2 -> Gen L3 -> Discrim) selesai
        #5000;
        
        $display("\n=== Final Simulation Results ===");
        $display("Generated Pixels (Format Q4.8 - Divide by 256 for Float):");
        $display("P0: %d, P1: %d, P2: %d", $signed(pixel_out0), $signed(pixel_out1), $signed(pixel_out2));
        $display("P3: %d, P4: %d, P5: %d", $signed(pixel_out3), $signed(pixel_out4), $signed(pixel_out5));
        $display("P6: %d, P7: %d, P8: %d", $signed(pixel_out6), $signed(pixel_out7), $signed(pixel_out8));
        
        $finish;
    end
      
endmodule