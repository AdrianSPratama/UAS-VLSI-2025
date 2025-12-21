module control_top (
    input wire clk,
    input wire Reset,
    input wire Start,
    input wire Flag_systolic_done,
    input wire [3:0] MUX_counter_out,
    input wire [3:0] Out_counter_out,
    output reg [18:0] control_signals   
);

// Keterangan urutan sinyal kontrol pada array bit control_signals
// Paling atas berarti MSB, yaitu bit ke 9, paling bawah berarti LSB, yaitu bit ke 0
// Output                   Posisi bit
// Res_noise_gen	            18
// Input_sel[2]			        17
// Input_sel[1]			        16
// Input_sel[0] 		        15
// Start systolic		        14
// Reset_systolic 	            13
// En_out_ counter	            12
// Res_out_counter	            11
// Act_mode		                10
// Wr_out_mem		            9
// Res_out_mem		            8
// Wr_image_mem	                7
// Res_image_mem	            6
// Wr_wb_mem		            5
// Res_wb_mem		            4
// En_MUX_counter	            3
// Res_MUX_counter	            2
// En_wb_count		            1
// Res_wb_count	                0

parameter state_size = 4;
parameter S1 = 4'b0001,
          S2 = 4'b0010,
          S3 = 4'b0011,
          S4 = 4'b0100,
          S5 = 4'b0101,
          S6 = 4'b0110,
          S7 = 4'b0111,
          S8 = 4'b1000,
          S9 = 4'b1001,
          S10 = 4'b1010,
          S11 = 4'b1011;
reg [state_size-1:0] state;

// State transition block
always @(posedge clk) begin
    if (!Reset) begin
        state <= S1;
    end
    else begin
        case (state)
            S1: begin
                state <= S2;
            end
            S2: begin
                if (Start) begin
                    state <= S3;
                end
                else begin
                    state <= S2;
                end
            end
            S3: begin
                if (Flag_systolic_done) begin
                    state <= S4;
                end
                else begin
                    state <= S3;
                end
            end
            S4: begin
                if (MUX_counter_out == 4'd5) begin
                    state <= S5;
                end
                else begin
                    state <= S4;
                end
            end
            S5: begin
                state <= S6;
            end
            S6: begin
                if (MUX_counter_out == 4'd2) begin
                    state <= S7;
                end
                else begin
                    state <= S6;
                end
            end
            S7: begin
                state <= S8;
            end
            S8: begin
                if (Flag_systolic_done) begin
                    state <= S9;
                end
                else begin
                    state <= S8;
                end
            end
            S9: begin
                if (MUX_counter_out == 4'd2) begin
                    state <= S10;
                end
                else begin
                    state <= S9;
                end
            end
            S10: begin
                if (Out_counter_out == 4'd15) begin
                    state <= S11;
                end
                else begin
                    state <= S8;
                end
            end
            S11: begin
                state <= S11; // Wait here until reset
            end
            default: state <= S1; // Default case
        endcase
    end
end

// Conditional state output block
always @(state) begin
    case (state)
        S1: control_signals <= 19'b0000000001010100000;
        S2: control_signals <= 19'b1000010101111110101; 
        S3: control_signals <= 19'b1000110101111010101; 
        S4: control_signals <= 19'b1000011101111011101;
        S5: control_signals <= 19'b1000010101111010001; 
        S6: control_signals <= 19'b1000011101111011101; 
        S7: control_signals <= 19'b1100000000111010011; 
        S8: control_signals <= 19'b1100110101111010101; 
        S9: control_signals <= 19'b1100011101111011101; 
        S10: control_signals <= 19'b1100000100111010011; 
        S11: control_signals <= 19'b1100000100111010001;
        default: control_signals <= 19'b0000000000000000000; // Default case
    endcase
end

endmodule

