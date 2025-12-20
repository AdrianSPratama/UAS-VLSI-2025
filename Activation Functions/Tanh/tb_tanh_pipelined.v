`timescale 1ns / 1ps

module tb_tanh_pipelined;

    // ==========================================
    // 1. Parameter Configuration
    // ==========================================
    parameter WIDTH_IN      = 28; 
    parameter FRAC_BITS_IN  = 16; 
    parameter WIDTH_OUT     = 12; // Fixed Output Width (Q4.8)

    // Latency Modul Tanh (Fully Registered = 4 Cycle)
    // Stage 0 (In) -> Stage 1 (LUT) -> Stage 2 (Mult) -> Stage 3 (Out)
    localparam LATENCY      = 4; 

    // ==========================================
    // 2. Signal Declaration
    // ==========================================
    reg clk;
    reg rst_n; // Active Low Reset
    reg signed [WIDTH_IN-1:0] in;
    wire signed [WIDTH_OUT-1:0] out;

    integer f;
    
    // Iterator loop (+1 bit width safety)
    reg signed [WIDTH_IN:0] i; 

    // Shift Register untuk menunda Input di Testbench agar sinkron dengan Output DUT
    // Array ini menyimpan history input selama 4 cycle ke belakang
    reg signed [WIDTH_IN-1:0] input_history [0:LATENCY-1];
    
    integer k; // Loop variable internal

    // ==========================================
    // 3. Batas Loop (-8.0 s.d +8.0)
    // ==========================================
    localparam signed [WIDTH_IN:0] RANGE_LIMIT = (8 <<< FRAC_BITS_IN);
    localparam signed [WIDTH_IN:0] MIN_VAL = -RANGE_LIMIT;
    localparam signed [WIDTH_IN:0] MAX_VAL =  RANGE_LIMIT;

    // Step 1 untuk resolusi maksimal (Scan semua kemungkinan)
    localparam signed [WIDTH_IN:0] LOOP_STEP = 1;

    // ==========================================
    // 4. Clock Generation
    // ==========================================
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 100 MHz
    end

    // ==========================================
    // 5. Instantiate UUT
    // ==========================================
    tanh_pipelined #(
        .WIDTH_IN(WIDTH_IN),
        .FRAC_BITS_IN(FRAC_BITS_IN)
    ) uut (
        .clk(clk),
        .rst(rst_n), // Mapping rst_n TB ke port rst Module
        .in(in), 
        .out(out)
    );

    // ==========================================
    // 6. Stimulus & Hex CSV Writing
    // ==========================================
    initial begin
        f = $fopen("tanh_output.csv", "w");
        if (f == 0) begin
            $display("Error: Gagal membuat file csv.");
            $finish;
        end

        $fwrite(f, "input_hex,output_hex\n");

        $display("------------------------------------------------");
        $display("Mulai simulasi FULL THROUGHPUT (1 input/cycle)");
        $display("Latency Module = %0d Cycles", LATENCY);
        $display("------------------------------------------------");

        // --- Inisialisasi ---
        rst_n = 0;
        in = 0;
        // Bersihkan shift register history
        for (k=0; k<LATENCY; k=k+1) input_history[k] = 0;
        
        repeat(5) @(posedge clk);
        rst_n = 1; 
        repeat(2) @(posedge clk);

        // --- Fase 1: Driving Input Loop ---
        for (i = MIN_VAL; i <= MAX_VAL; i = i + LOOP_STEP) begin
            
            @(posedge clk); // Sinkron dengan rising edge
            
            // 1. Geser History Input (Shift Register)
            // Data paling lama (index LATENCY-1) adalah pasangan 'out' saat ini
            // jika pipeline sudah penuh.
            
            // 2. Tulis ke CSV (HANYA jika pipeline sudah terisi valid data)
            // Logikanya: Kita mulai menulis saat input history index terakhir
            // sudah mencapai latency waktu. 
            // Namun cara termudahnya: Kita tulis input yang SAMA persis
            // dengan yang sedang keluar dari DUT.
            // Input yang dimasukkan 4 cycle lalu ada di input_history[LATENCY-1].
            
            // Karena pada awal loop pipeline masih 'warming up', kita akan handle
            // penulisan CSV di blok terpisah (Flush) atau pakai counter.
            // Tapi cara paling robust: Tulis input_history[LATENCY-1] dan out.
            // (Awal-awal akan nulis sampah/0, bisa difilter nanti atau pakai flag).
            
            // Disini saya pakai cara "Warmup Counter" sederhana:
            // Kita belum menulis output sampai 4 cycle pertama lewat.
            
            if (i > MIN_VAL + (LATENCY-1)*LOOP_STEP) begin
                $fwrite(f, "%h,%h\n", input_history[LATENCY-1], out);
            end

            // 3. Update Shift Register
            for (k=LATENCY-1; k>0; k=k-1) begin
                input_history[k] = input_history[k-1];
            end
            input_history[0] = in; // Simpan input saat ini (yang akan didrive)

            // 4. Drive Input Baru ke DUT
            in = i[WIDTH_IN-1:0]; 
            
            // Note: Tidak ada 'repeat' disini! Langsung lanjut ke i berikutnya di cycle depan.
        end

        // --- Fase 2: Flushing Pipeline (Sisa Data) ---
        // Saat loop i selesai, masih ada 4 data 'in' yang sedang diproses di dalam pipeline DUT.
        // Kita harus tetap clocking agar mereka keluar.
        
        $display("Input Loop selesai. Flushing sisa %0d data di pipeline...", LATENCY);

        repeat(LATENCY) begin
            @(posedge clk);
            
            // Tulis data valid terakhir yang keluar
            $fwrite(f, "%h,%h\n", input_history[LATENCY-1], out);

            // Geser history (walaupun tidak ada input baru yang valid)
            for (k=LATENCY-1; k>0; k=k-1) begin
                input_history[k] = input_history[k-1];
            end
            // Input baru nol (dummy)
            input_history[0] = 0; 
            in = 0;
        end

        $fclose(f);
        $display("Simulasi selesai. Semua data tersimpan.");
        $finish;
    end

endmodule