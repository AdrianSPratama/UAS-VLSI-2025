module systolic_control (
    input wire clk,
    input wire rst,
    input wire start,
    input wire [3:0] count_0,
    output reg [9:0] control_signals
);

// Keterangan urutan sinyal kontrol pada array bit control_signals
// Paling atas berarti MSB, yaitu bit ke 9, paling bawah berarti LSB, yaitu bit ke 0
// Output                   Posisi bit
// En_write                 9
// Load_bias                8
// Res_reg_all              7
// En_mac00_reg             6
// En_mac01_reg             5
// En_mac02_reg             4
// En_counter_0             3
// En_counter_1             2
// En_counter_2             1
// Flag_done_col1           0

parameter state_size = 4;
parameter S1 = 4'b0001,
          S2 = 4'b0010,
          S3 = 4'b0011,
          S4 = 4'b0100,
          S5 = 4'b0101,
          S6 = 4'b0110,
          S7 = 4'b0111,
          S8 = 4'b1000,
          S9 = 4'b1001;
reg [state_size-1:0] state;

// State transition block
always @(posedge clk) begin
    if (!rst) begin
        state <= S1;
    end
    else begin
        case (state)
            S1: begin
                state <= S2;
            end
            S2: begin
                if (start) begin
                    state <= S3;
                end
                else begin
                    state <= S2;
                end
            end
            S3: begin
                state <= S4;
            end
            S4: begin
                state <= S5;
            end
            S5: begin
                if(count_0 == 4'd8) begin
                    state <= S6;
                end
                else begin
                    state <= S5;
                end
            end
            S6: begin
                state <= S7;
            end
            S7: begin
                state <= S8;
            end
            S8: begin
                state <= S9;
            end
            S9: begin
                state <= S9; // Stay in S9 until reset
            end
            default: state <= S1; // Default case
        endcase
    end
end

// Conditional state output block
always @(state) begin
    case (state)
        S1: control_signals <= 10'b1101110000; 
        S2: control_signals <= 10'b1111110000; 
        S3: control_signals <= 10'b0011001000; 
        S4: control_signals <= 10'b0011101100;
        S5: control_signals <= 10'b0011111110; 
        S6: control_signals <= 10'b0010111111;
        S7: control_signals <= 10'b0010011111; 
        S8: control_signals <= 10'b0010001111; 
        S9: control_signals <= 10'b0010000001; 
        default: control_signals <= 10'b0000000000; // Default case
    endcase
end

endmodule