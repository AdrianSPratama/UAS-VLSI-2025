`timescale 1ns / 1ps

module systolic_top_tb;

    // ==========================================
    // 1. Configuration & Constants
    // ==========================================
    // 12-bit Signed Constants
    localparam signed [11:0] MAX_POS = 12'h7FF; // +2047
    localparam signed [11:0] MAX_NEG = 12'h800; // -2048
    localparam signed [11:0] ZERO    = 12'h000;
    localparam signed [11:0] ONE     = 12'h001;
    localparam signed [11:0] NEG_ONE = 12'hFFF; // -1

    // ==========================================
    // 2. Signals
    // ==========================================
    reg clk;
    reg rst;
    reg start;

    // Packed inputs (9 elements * 12 bits = 108 bits)
    reg [107:0] input_x;
    reg [107:0] weight_w_col0;
    reg [107:0] weight_w_col1;
    reg [107:0] weight_w_col2;
    reg [35:0]  bias_b;

    // Outputs
    wire signed [27:0] mac_out_col0;
    wire signed [27:0] mac_out_col1;
    wire signed [27:0] mac_out_col2;
    wire done;

    // Arrays to help us pack data easily in the testbench
    reg signed [11:0] x_arr [0:8];
    reg signed [11:0] w0_arr [0:8];
    reg signed [11:0] w1_arr [0:8];
    reg signed [11:0] w2_arr [0:8];
    reg signed [11:0] b_arr [0:2];

    integer i;

    // ==========================================
    // 3. DUT Instantiation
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
    // 4. Clock Generation
    // ==========================================
    always #5 clk = ~clk; // 10ns period

    // ==========================================
    // 5. Helper Tasks
    // ==========================================
    
    // Task to pack arrays into the long input wires
    task pack_inputs;
        integer j;
        begin
            for (j = 0; j < 9; j = j + 1) begin
                // Pack MSB (index 0) to LSB (index 8)
                input_x[ (107 - j*12) -: 12 ]       = x_arr[j];
                weight_w_col0[ (107 - j*12) -: 12 ] = w0_arr[j];
                weight_w_col1[ (107 - j*12) -: 12 ] = w1_arr[j];
                weight_w_col2[ (107 - j*12) -: 12 ] = w2_arr[j];
            end
            // Pack Biases
            bias_b[35:24] = b_arr[0];
            bias_b[23:12] = b_arr[1];
            bias_b[11:0]  = b_arr[2];
        end
    endtask

    // Task to verify results
    task check_results;
        input [50*8:0] test_name; // String for display
        input signed [27:0] exp0;
        input signed [27:0] exp1;
        input signed [27:0] exp2;
        begin
            $display("Test Case: %0s", test_name);
            if (mac_out_col0 !== exp0) $display("  [FAIL] Col0: Expected %d, Got %d", exp0, mac_out_col0);
            else                       $display("  [PASS] Col0: %d", mac_out_col0);

            if (mac_out_col1 !== exp1) $display("  [FAIL] Col1: Expected %d, Got %d", exp1, mac_out_col1);
            else                       $display("  [PASS] Col1: %d", mac_out_col1);

            if (mac_out_col2 !== exp2) $display("  [FAIL] Col2: Expected %d, Got %d", exp2, mac_out_col2);
            else                       $display("  [PASS] Col2: %d", mac_out_col2);
            
            $display("--------------------------------------------------");
        end
    endtask

    // ==========================================
    // 6. Main Test Procedure
    // ==========================================
    initial begin
        // Init
        clk = 0; rst = 0; start = 0;
        
        // --- CASE 1: Max Positive Stress Test ---
        // X = +2047, W = +2047. Result should be huge positive number.
        // Calculation: 9 * (2047 * 2047) + 2047
        // 2047^2 = 4,190,209. * 9 = 37,711,881. + 2047 = 37,713,928.
        $display("\n=== STARTING EDGE CASE TESTS ===\n");
        
        // Reset
        rst = 0; #10 rst = 1; #10;

        // Setup Data
        for(i=0; i<9; i=i+1) begin
            x_arr[i] = MAX_POS;
            w0_arr[i] = MAX_POS;  // All Max
            w1_arr[i] = ONE;      // Simple Sum: 9 * 2047 = 18423
            w2_arr[i] = ZERO;     // Zero Check
        end
        b_arr[0] = MAX_POS;
        b_arr[1] = 0;
        b_arr[2] = -100;

        pack_inputs();
        #10 start = 1; #10 start = 0;
        wait(done); #20;
        
        check_results("MAX POSITIVE", 37713928, 18423, -100);

        // --- CASE 2: Max Negative Stress Test ---
        // X = -2048, W = -2048. Result should be huge POSITIVE number (neg * neg).
        // Calculation: 9 * (-2048 * -2048) + (-2048)
        // 2048^2 = 4,194,304. * 9 = 37,748,736. - 2048 = 37,746,688.
        
        rst = 0; #10 rst = 1; #10; // Reset system

        for(i=0; i<9; i=i+1) begin
            x_arr[i] = MAX_NEG;
            w0_arr[i] = MAX_NEG;
            w1_arr[i] = ONE;   // 9 * (-2048) * 1 = -18432
            w2_arr[i] = MAX_POS; // -2048 * 2047 * 9 = -37,730,112
        end
        b_arr[0] = MAX_NEG;
        b_arr[1] = 0;
        b_arr[2] = 0;

        pack_inputs();
        #10 start = 1; #10 start = 0;
        wait(done); #20;

        // Corrected the expected value for Col2
check_results("MAX NEGATIVE", 37746688, -18432, -37730304);

        // --- CASE 3: Cancellation (Checkerboard) ---
        // X = [10, 10, ...], W = [1, -1, 1, -1 ...]
        // Sum should cancel out partially.
        // Terms: 10 + (-10) + 10 + (-10) + 10 + (-10) + 10 + (-10) + 10 = 10.
        
        rst = 0; #10 rst = 1; #10;

        for(i=0; i<9; i=i+1) begin
            x_arr[i] = 12'd10;
            // Alternating signs
            if (i % 2 == 0) w0_arr[i] = 12'd1;  // Positive indices 0,2,4,6,8 (5 terms)
            else            w0_arr[i] = -12'd1; // Negative indices 1,3,5,7 (4 terms)
            
            w1_arr[i] = 0;
            w2_arr[i] = 0;
        end
        b_arr[0] = 0;
        b_arr[1] = 0;
        b_arr[2] = 0;

        pack_inputs();
        #10 start = 1; #10 start = 0;
        wait(done); #20;

        check_results("CANCELLATION", 10, 0, 0);

        $display("=== ALL TESTS COMPLETE ===");
        $stop;
    end

endmodule