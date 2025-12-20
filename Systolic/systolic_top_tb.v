`timescale 1ns / 1ps

module systolic_top_tb;

    // ==========================================
    // 1. Signal Declarations
    // ==========================================
    reg clk;
    reg rst;
    reg start;
    
    // Inputs are packed 36-bit values (3 x 12-bit)
    reg [35:0] input_x;
    reg [35:0] weight_w_col0;
    reg [35:0] weight_w_col1;
    reg [35:0] weight_w_col2;
    reg [35:0] bias_b;

    // Outputs
    wire signed [27:0] mac_out_col0;
    wire signed [27:0] mac_out_col1;
    wire signed [27:0] mac_out_col2;
    wire done;

    // ==========================================
    // 2. Instantiate the Top Module
    // ==========================================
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
        .mac_out_col2(mac_out_col2),
        .done(done)
    );

    // ==========================================
    // 3. Clock Generation (10ns period)
    // ==========================================
    always #5 clk = ~clk;

    // ==========================================
    // 4. Test Vectors and Logic
    // ==========================================
    initial begin
        // Initialize Inputs
        clk = 0;
        rst = 0; // Active low reset based on your code (if !rst)
        start = 0;
        input_x = 0;
        weight_w_col0 = 0;
        weight_w_col1 = 0;
        weight_w_col2 = 0;
        bias_b = 0;

        // --- RESET SEQUENCE ---
        $display("Applying Reset...");
        #10 rst = 0; 
        #10 rst = 1; // Release reset (System goes to S1 then S2)
        #10;

        // --- LOAD DATA ---
        // Your design loads data into memory when En_write is high (State S2).
        // S2 is the default wait state after reset, so we can apply inputs now.
        
        $display("Loading Data...");

        // Input Vector X = [2, 3, -4]
        // Packed as: {Element 0 (MSB), Element 1, Element 2 (LSB)} to match counter 0->1->2
        // 2  = 002 (hex)
        // 3  = 003 (hex)
        // -4 = FFC (hex) -> 12-bit 2's complement
        input_x = {12'h002, 12'h003, 12'hFFC}; 

        // Weight Column 0 = [10, 5, 2]
        weight_w_col0 = {12'h00A, 12'h005, 12'h002};

        // Weight Column 1 = [-2, -3, 5] (Mixed signs)
        // -2 = FFE, -3 = FFD, 5 = 005
        weight_w_col1 = {12'hFFE, 12'hFFD, 12'h005};

        // Weight Column 2 = [1, 1, 1] (Simple unity)
        weight_w_col2 = {12'h001, 12'h001, 12'h001};

        // Biases = [1, -5, 100]
        // Bias Col 0 = 1 (001)
        // Bias Col 1 = -5 (FFB)
        // Bias Col 2 = 100 (064)
        bias_b = {12'h001, 12'hFFB, 12'h064};

        #20; 

        // --- START COMPUTATION ---
        $display("Starting Computation...");
        start = 1; // Trigger state machine to go S2 -> S3
        #10;
        start = 0;

        // --- WAIT FOR RESULTS ---
        // The process takes several cycles (states S3 to S9)
        wait (uut.control_unit.state == 4'b1001); // Wait for S9 (Done state)
        #20;

        // --- DISPLAY RESULTS ---
        $display("--------------------------------------------------");
        $display("COMPUTATION FINISHED");
        $display("--------------------------------------------------");
        $display("Column 0 Output (Expected: 28): %d", mac_out_col0);
        $display("Column 1 Output (Expected: -38): %d", mac_out_col1);
        $display("Column 2 Output (Expected: 101): %d", mac_out_col2);
        $display("--------------------------------------------------");

        if (mac_out_col0 == 28 && mac_out_col1 == -38 && mac_out_col2 == 101)
            $display(">> TEST PASSED <<");
        else
            $display(">> TEST FAILED <<");

        $stop;
    end

endmodule