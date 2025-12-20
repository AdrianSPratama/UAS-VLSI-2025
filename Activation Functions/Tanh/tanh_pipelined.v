module tanh_pipelined #(
    parameter WIDTH_IN      = 12, // Input Q4.8
    parameter FRAC_BITS_IN  = 8
    // Output fixed at Q4.8
)(
    input  wire                         clk, 
    input  wire                         rst, // Active Low (!rst)
    input  wire signed [WIDTH_IN-1:0]   in,   
    output reg  signed [11:0]           out  // Output Registered
);

    // ==========================================
    // STAGE 0: INPUT REGISTER
    // ==========================================
    reg signed [WIDTH_IN-1:0] in_0;

    always @(posedge clk or negedge rst) begin
        if (!rst) 
            in_0 <= 0;
        else      
            in_0 <= in;
    end

    // ==========================================
    // LOGIC STAGE 0: Pre-calculation & LUT
    // ==========================================
    wire sign_0;
    assign sign_0 = in_0[WIDTH_IN-1];

    wire [WIDTH_IN-1:0] x_abs;
    assign x_abs = sign_0 ? -in_0 : in_0;
    
    wire sat_0;
    assign sat_0 = |x_abs[WIDTH_IN-1:FRAC_BITS_IN+2];

    wire [5:0] addr;
    assign addr = x_abs[FRAC_BITS_IN+1:FRAC_BITS_IN-4]; 

    wire [3:0] dx_0;
    assign dx_0 = x_abs[FRAC_BITS_IN-5:FRAC_BITS_IN-8];

    reg [8:0] offset_0;
    reg [6:0] slope_0; 

    always @(*) begin
        case (addr)
            // Group 0-7
            6'd0    : begin offset_0 = 9'd0;   slope_0 = 7'd64; end
            6'd1    : begin offset_0 = 9'd16;  slope_0 = 7'd64; end
            6'd2    : begin offset_0 = 9'd32;  slope_0 = 7'd64; end
            6'd3    : begin offset_0 = 9'd47;  slope_0 = 7'd64; end
            6'd4    : begin offset_0 = 9'd63;  slope_0 = 7'd60; end
            6'd5    : begin offset_0 = 9'd78;  slope_0 = 7'd57; end
            6'd6    : begin offset_0 = 9'd92;  slope_0 = 7'd56; end
            6'd7    : begin offset_0 = 9'd106; slope_0 = 7'd52; end

            // Group 8-15
            6'd8    : begin offset_0 = 9'd119; slope_0 = 7'd47; end
            6'd9    : begin offset_0 = 9'd131; slope_0 = 7'd46; end
            6'd10   : begin offset_0 = 9'd142; slope_0 = 7'd46; end
            6'd11   : begin offset_0 = 9'd153; slope_0 = 7'd41; end
            6'd12   : begin offset_0 = 9'd163; slope_0 = 7'd38; end
            6'd13   : begin offset_0 = 9'd172; slope_0 = 7'd36; end
            6'd14   : begin offset_0 = 9'd181; slope_0 = 7'd30; end
            6'd15   : begin offset_0 = 9'd188; slope_0 = 7'd32; end

            // Group 16-23
            6'd16   : begin offset_0 = 9'd195; slope_0 = 7'd29; end
            6'd17   : begin offset_0 = 9'd202; slope_0 = 7'd22; end
            6'd18   : begin offset_0 = 9'd208; slope_0 = 7'd20; end
            6'd19   : begin offset_0 = 9'd213; slope_0 = 7'd19; end
            6'd20   : begin offset_0 = 9'd218; slope_0 = 7'd15; end
            6'd21   : begin offset_0 = 9'd222; slope_0 = 7'd15; end
            6'd22   : begin offset_0 = 9'd226; slope_0 = 7'd12; end
            6'd23   : begin offset_0 = 9'd229; slope_0 = 7'd13; end

            // Group 24-31
            6'd24   : begin offset_0 = 9'd232; slope_0 = 7'd12; end
            6'd25   : begin offset_0 = 9'd235; slope_0 = 7'd10; end
            6'd26   : begin offset_0 = 9'd237; slope_0 = 7'd11; end
            6'd27   : begin offset_0 = 9'd239; slope_0 = 7'd11; end
            6'd28   : begin offset_0 = 9'd241; slope_0 = 7'd10; end
            6'd29   : begin offset_0 = 9'd243; slope_0 = 7'd8;  end
            6'd30   : begin offset_0 = 9'd245; slope_0 = 7'd0;  end
            6'd31   : begin offset_0 = 9'd246; slope_0 = 7'd5;  end

            // Group 32-39
            6'd32   : begin offset_0 = 9'd247; slope_0 = 7'd6;  end
            6'd33   : begin offset_0 = 9'd248; slope_0 = 7'd6;  end
            6'd34   : begin offset_0 = 9'd249; slope_0 = 7'd5;  end
            6'd35   : begin offset_0 = 9'd250; slope_0 = 7'd0;  end
            6'd36   : begin offset_0 = 9'd251; slope_0 = 7'd0;  end
            6'd37   : begin offset_0 = 9'd251; slope_0 = 7'd5;  end
            6'd38   : begin offset_0 = 9'd252; slope_0 = 7'd0;  end
            6'd39   : begin offset_0 = 9'd252; slope_0 = 7'd5;  end

            // Group 40-47
            6'd40   : begin offset_0 = 9'd253; slope_0 = 7'd0;  end
            6'd41   : begin offset_0 = 9'd253; slope_0 = 7'd0;  end
            6'd42   : begin offset_0 = 9'd253; slope_0 = 7'd7;  end
            6'd43   : begin offset_0 = 9'd254; slope_0 = 7'd0;  end
            6'd44   : begin offset_0 = 9'd254; slope_0 = 7'd0;  end
            6'd45   : begin offset_0 = 9'd254; slope_0 = 7'd0;  end
            6'd46   : begin offset_0 = 9'd254; slope_0 = 7'd6;  end
            6'd47   : begin offset_0 = 9'd255; slope_0 = 7'd0;  end

            // Group 48-55
            6'd48   : begin offset_0 = 9'd255; slope_0 = 7'd0;  end
            6'd49   : begin offset_0 = 9'd255; slope_0 = 7'd0;  end
            6'd50   : begin offset_0 = 9'd255; slope_0 = 7'd0;  end
            6'd51   : begin offset_0 = 9'd255; slope_0 = 7'd0;  end
            6'd52   : begin offset_0 = 9'd255; slope_0 = 7'd0;  end
            6'd53   : begin offset_0 = 9'd255; slope_0 = 7'd0;  end
            6'd54   : begin offset_0 = 9'd255; slope_0 = 7'd0;  end
            6'd55   : begin offset_0 = 9'd255; slope_0 = 7'd8;  end

            default : begin offset_0 = 9'd256; slope_0 = 7'd0; end
        endcase
    end

    // ==========================================
    // STAGE 1: REGISTER (Store LUT Result)
    // ==========================================
    reg [8:0] offset_1;
    reg [6:0] slope_1;
    reg [3:0] dx_1;
    reg       sat_1;
    reg       sign_1;

    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            offset_1 <= 0; 
            slope_1  <= 0; 
            dx_1     <= 0; 
            sat_1    <= 0; 
            sign_1   <= 0;
        end else begin
            offset_1 <= offset_0;
            slope_1  <= slope_0;
            dx_1     <= dx_0;
            sat_1    <= sat_0;
            sign_1   <= sign_0;
        end
    end

    // ==========================================
    // LOGIC STAGE 1: Multiplication
    // ==========================================
    wire [10:0] product_1;
    assign product_1 = slope_1 * dx_1;

    // ==========================================
    // STAGE 2: REGISTER (Store Product)
    // ==========================================
    reg [10:0] product_2;
    reg [8:0]  offset_2;
    reg        sat_2;
    reg        sign_2;

    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            product_2 <= 0; 
            offset_2  <= 0; 
            sat_2     <= 0; 
            sign_2    <= 0;
        end else begin
            product_2 <= product_1;
            offset_2  <= offset_1;
            sat_2     <= sat_1;
            sign_2    <= sign_1;
        end
    end

    // ==========================================
    // LOGIC STAGE 2: Addition & Logic
    // ==========================================
    wire [8:0] out_raw;
    assign out_raw = {1'b0, offset_2} + {4'b0, product_2[10:6]};

    wire [11:0] out_abs;
    assign out_abs = (sat_2) ? 12'd256 : {3'b0, out_raw};

    // ==========================================
    // STAGE 3: OUTPUT REGISTER (Final Register)
    // ==========================================
    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            out <= 0;
        end else begin
            out <= (sign_2) ? -out_abs : out_abs;
        end
    end
endmodule