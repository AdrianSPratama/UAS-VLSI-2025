`timescale 1ns / 1ps

module tb_tanh;

    // ==========================================
    // 1. Parameter Configuration
    // ==========================================
    // Contoh: 28-bit Total, 16-bit Fractional (Q12.16)
    parameter WIDTH_IN      = 28; 
    parameter FRAC_BITS_IN  = 16; 
    
    parameter WIDTH_OUT     = 12; // Fixed Output Width (Q4.8)

    // ==========================================
    // 2. Signal Declaration
    // ==========================================
    reg signed [WIDTH_IN-1:0] in;
    wire signed [WIDTH_OUT-1:0] out;

    integer f;
    
    // Iterator loop: 1 bit lebih lebar dari WIDTH_IN untuk safety
    reg signed [WIDTH_IN:0] i; 

    // ==========================================
    // 3. Batas Loop (-8.0 s.d +8.0)
    // ==========================================
    // Angka 8.0 dalam fixed point adalah (8 << FRAC_BITS_IN)
    // Kita gunakan rentang ini agar simulasi fokus pada area aktif Tanh
    
    localparam signed [WIDTH_IN:0] RANGE_LIMIT = (8 <<< FRAC_BITS_IN);
    
    localparam signed [WIDTH_IN:0] MIN_VAL = -RANGE_LIMIT;
    localparam signed [WIDTH_IN:0] MAX_VAL =  RANGE_LIMIT;

    // Step kita set ke 1 agar resolusi maksimal (exhaustive di range -8..8)
    localparam signed [WIDTH_IN:0] LOOP_STEP = 1;

    // ==========================================
    // 4. Instantiate UUT
    // ==========================================
    tanh #(
        .WIDTH_IN(WIDTH_IN),
        .FRAC_BITS_IN(FRAC_BITS_IN)
    ) uut (
        .in(in), 
        .out(out)
    );

    // ==========================================
    // 5. Stimulus & Hex CSV Writing
    // ==========================================
    initial begin
        f = $fopen("tanh_output.csv", "w");
        
        if (f == 0) begin
            $display("Error: Gagal membuat file csv.");
            $finish;
        end

        // Header
        $fwrite(f, "input_hex,output_hex\n");

        $display("------------------------------------------------");
        $display("Mulai simulasi parameter:");
        $display("  Width In  = %0d", WIDTH_IN);
        $display("  Frac In   = %0d", FRAC_BITS_IN);
        $display("  Range     = -8.0 s.d +8.0 (Raw: %0d s.d %0d)", MIN_VAL, MAX_VAL);
        $display("  Step      = 1 (High Precision)");
        $display("------------------------------------------------");

        // Loop Scan Input (-8.0 to 8.0)
        for (i = MIN_VAL; i <= MAX_VAL; i = i + LOOP_STEP) begin
            
            in = i[WIDTH_IN-1:0]; // Cast iterator
            #10;                  // Tunggu propagasi
            
            // Tulis Hex
            $fwrite(f, "%h,%h\n", in, out);
        end

        $fclose(f);
        $display("Simulasi selesai. Data hex tersimpan di tanh_output.csv");
        $finish;
    end

endmodule