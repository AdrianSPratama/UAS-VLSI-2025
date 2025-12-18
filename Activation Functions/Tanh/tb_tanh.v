`timescale 1ns / 1ps

module tb_tanh;

    // ==========================================
    // 1. Signal Declaration
    // ==========================================
    reg signed [11:0] in;
    wire signed [11:0] out;

    integer f;
    integer i;

    // ==========================================
    // 2. Instantiate UUT
    // ==========================================
    tanh uut (
        .in(in), 
        .out(out)
    );

    // ==========================================
    // 3. Stimulus & Hex CSV Writing
    // ==========================================
    initial begin
        f = $fopen("tanh_output.csv", "w");
        
        if (f == 0) begin
            $display("Error: Gagal membuat file csv.");
            $finish;
        end

        // Header
        $fwrite(f, "input_hex,output_hex\n");

        $display("Mulai simulasi exhaustive scan (Hex Mode)...");

        // Loop range -2048 s.d 2047
        for (i = -2048; i <= 2047; i = i + 1) begin
            
            in = i; // Input 12-bit
            #10;    // Tunggu hasil
            
            // Tulis dalam format Hexadecimal (%h)
            // Mengambil 3 digit hex (karena 12-bit)
            // 'in' dan 'out' otomatis diprint sebagai bit pattern (misal: fff untuk -1)
            $fwrite(f, "%h,%h\n", in, out);
        end

        $fclose(f);
        $display("Simulasi selesai. Data hex tersimpan di tanh_output.csv");
        $finish;
    end

endmodule