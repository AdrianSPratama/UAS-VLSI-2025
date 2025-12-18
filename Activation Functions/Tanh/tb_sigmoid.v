`timescale 1ns / 1ps

module tb_sigmoid;

    // ==========================================
    // 1. Signal Declaration
    // ==========================================
    reg signed [11:0] in;
    wire signed [11:0] out;

    integer f;
    integer i;

    // ==========================================
    // 2. Instantiate UUT (Sigmoid Wrapper)
    // ==========================================
    sigmoid_ex uut (
        .in(in), 
        .out(out)
    );

    // ==========================================
    // 3. Test Stimulus & Hex CSV Writing
    // ==========================================
    initial begin
        // Buka file CSV
        f = $fopen("sigmoid_output.csv", "w");
        
        if (f == 0) begin
            $display("Error: Gagal membuat file csv.");
            $finish;
        end

        // Header CSV
        $fwrite(f, "input_hex,output_hex\n");

        $display("Mulai simulasi exhaustive scan Sigmoid (Hex Mode)...");

        // Loop range -2048 s.d 2047
        for (i = -2048; i <= 2047; i = i + 1) begin
            
            in = i; // Input 12-bit
            #10;    // Tunggu propagasi
            
            // Tulis dalam format Hexadecimal (%h)
            // Ini akan mencetak nilai 12-bit raw (termasuk two's complement)
            $fwrite(f, "%h,%h\n", in, out);
        end

        $fclose(f);
        $display("Simulasi selesai. Data hex tersimpan di sigmoid_output.csv");
        $finish;
    end

endmodule