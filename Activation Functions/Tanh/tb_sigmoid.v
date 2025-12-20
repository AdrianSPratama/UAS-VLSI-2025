`timescale 1ns / 1ps

module tb_sigmoid;

    // ==========================================
    // 1. Parameter Configuration
    // ==========================================
    // Silakan ubah ini sesuai kebutuhan (misal 12/8 atau 28/16)
    parameter WIDTH_IN      = 28; 
    parameter FRAC_BITS_IN  = 16; 
    
    // Output Sigmoid fix di 12-bit (Q4.8) sesuai modul sigmoid_ex
    parameter WIDTH_OUT     = 12; 

    // ==========================================
    // 2. Signal Declaration
    // ==========================================
    reg signed [WIDTH_IN-1:0] in;
    wire signed [WIDTH_OUT-1:0] out;

    integer f;
    
    // Iterator loop: HARUS 1 bit lebih lebar dari WIDTH_IN
    reg signed [WIDTH_IN:0] i; 

    // ==========================================
    // 3. Batas Loop (-8.0 s.d +8.0)
    // ==========================================
    // Sigmoid saturasi lebih lambat dari Tanh (karena input dibagi 2).
    // Range -8 s.d 8 sudah cukup untuk melihat transisi dari 0 ke 1.
    // 8.0 = (8 << FRAC_BITS_IN)
    
    localparam signed [WIDTH_IN:0] RANGE_LIMIT = (8 <<< FRAC_BITS_IN);
    
    localparam signed [WIDTH_IN:0] MIN_VAL = -RANGE_LIMIT;
    localparam signed [WIDTH_IN:0] MAX_VAL =  RANGE_LIMIT;

    // Step scan 1 (High Precision)
    localparam signed [WIDTH_IN:0] LOOP_STEP = 1;

    // ==========================================
    // 4. Instantiate UUT
    // ==========================================
    sigmoid_ex #(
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
        f = $fopen("sigmoid_output.csv", "w");
        
        if (f == 0) begin
            $display("Error: Gagal membuat file csv.");
            $finish;
        end

        // Header CSV
        $fwrite(f, "input_hex,output_hex\n");

        $display("------------------------------------------------");
        $display("Mulai simulasi Sigmoid Parameter:");
        $display("  Width In  = %0d", WIDTH_IN);
        $display("  Frac In   = %0d", FRAC_BITS_IN);
        $display("  Range     = -8.0 s.d +8.0 (Raw: %0d s.d %0d)", MIN_VAL, MAX_VAL);
        $display("------------------------------------------------");

        // Loop Scan Input
        for (i = MIN_VAL; i <= MAX_VAL; i = i + LOOP_STEP) begin
            
            in = i[WIDTH_IN-1:0]; // Cast iterator ke input width
            #10;                  // Tunggu propagasi
            
            // Tulis Hex
            $fwrite(f, "%h,%h\n", in, out);
        end

        $fclose(f);
        $display("Simulasi selesai. Data hex tersimpan di sigmoid_output.csv");
        $finish;
    end

endmodule