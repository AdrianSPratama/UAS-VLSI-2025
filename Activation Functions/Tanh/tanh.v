module tanh #(
    parameter WIDTH_IN      = 12, // Input Q4.8
    parameter FRAC_BITS_IN  = 8
    // Output fixed at Q4.8
)(
    input  wire signed [WIDTH_IN-1:0] in,   
    output wire signed [11:0] out   
);
    // Input stage
    wire sign;
    wire [WIDTH_IN-1:0] x_abs;
    
    assign sign = in[WIDTH_IN-1];
    assign x_abs = sign ? -in : in;

    // LUT stage
    wire [5:0] addr;
    wire [3:0] dx;
    wire is_saturated;

    assign is_saturated = |x_abs[WIDTH_IN-1:FRAC_BITS_IN+2];
    assign addr = x_abs[FRAC_BITS_IN+1:FRAC_BITS_IN-4]; 
    assign dx   = x_abs[FRAC_BITS_IN-5:FRAC_BITS_IN-8];

    reg [8:0] offset;
    reg [7:0] slope;
    always @(*) begin
        case (addr)
            6'd0    : begin offset = 9'd0;   slope = 7'd64; end
            6'd1    : begin offset = 9'd16;  slope = 7'd64; end
            6'd2    : begin offset = 9'd32;  slope = 7'd64; end
            6'd3    : begin offset = 9'd47;  slope = 7'd64; end
            6'd4    : begin offset = 9'd63;  slope = 7'd60; end
            6'd5    : begin offset = 9'd78;  slope = 7'd57; end
            6'd6    : begin offset = 9'd92;  slope = 7'd56; end
            6'd7    : begin offset = 9'd106; slope = 7'd52; end

            6'd8    : begin offset = 9'd119; slope = 7'd47; end
            6'd9    : begin offset = 9'd131; slope = 7'd46; end
            6'd10   : begin offset = 9'd142; slope = 7'd46; end
            6'd11   : begin offset = 9'd153; slope = 7'd41; end
            6'd12   : begin offset = 9'd163; slope = 7'd38; end
            6'd13   : begin offset = 9'd172; slope = 7'd36; end
            6'd14   : begin offset = 9'd181; slope = 7'd30; end
            6'd15   : begin offset = 9'd188; slope = 7'd32; end
 
            6'd16   : begin offset = 9'd195; slope = 7'd29; end
            6'd17   : begin offset = 9'd202; slope = 7'd22; end
            6'd18   : begin offset = 9'd208; slope = 7'd20; end
            6'd19   : begin offset = 9'd213; slope = 7'd19; end
            6'd20   : begin offset = 9'd218; slope = 7'd15; end
            6'd21   : begin offset = 9'd222; slope = 7'd15; end
            6'd22   : begin offset = 9'd226; slope = 7'd12; end
            6'd23   : begin offset = 9'd229; slope = 7'd13; end

            6'd24   : begin offset = 9'd232; slope = 7'd12; end
            6'd25   : begin offset = 9'd235; slope = 7'd10; end
            6'd26   : begin offset = 9'd237; slope = 7'd11; end
            6'd27   : begin offset = 9'd239; slope = 7'd11; end
            6'd28   : begin offset = 9'd241; slope = 7'd10; end
            6'd29   : begin offset = 9'd243; slope = 7'd8;  end
            6'd30   : begin offset = 9'd245; slope = 7'd0;  end
            6'd31   : begin offset = 9'd246; slope = 7'd5;  end

            6'd32   : begin offset = 9'd247; slope = 7'd6;  end
            6'd33   : begin offset = 9'd248; slope = 7'd6;  end
            6'd34   : begin offset = 9'd249; slope = 7'd5;  end
            6'd35   : begin offset = 9'd250; slope = 7'd0;  end
            6'd36   : begin offset = 9'd251; slope = 7'd0;  end
            6'd37   : begin offset = 9'd251; slope = 7'd5;  end
            6'd38   : begin offset = 9'd252; slope = 7'd0;  end
            6'd39   : begin offset = 9'd252; slope = 7'd5;  end

            6'd40   : begin offset = 9'd253; slope = 7'd0;  end
            6'd41   : begin offset = 9'd253; slope = 7'd0;  end
            6'd42   : begin offset = 9'd253; slope = 7'd7;  end
            6'd43   : begin offset = 9'd254; slope = 7'd0;  end
            6'd44   : begin offset = 9'd254; slope = 7'd0;  end
            6'd45   : begin offset = 9'd254; slope = 7'd0;  end
            6'd46   : begin offset = 9'd254; slope = 7'd6;  end
            6'd47   : begin offset = 9'd255; slope = 7'd0;  end

            6'd48   : begin offset = 9'd255; slope = 7'd0;  end
            6'd49   : begin offset = 9'd255; slope = 7'd0;  end
            6'd50   : begin offset = 9'd255; slope = 7'd0;  end
            6'd51   : begin offset = 9'd255; slope = 7'd0;  end
            6'd52   : begin offset = 9'd255; slope = 7'd0;  end
            6'd53   : begin offset = 9'd255; slope = 7'd0;  end
            6'd54   : begin offset = 9'd255; slope = 7'd0;  end
            6'd55   : begin offset = 9'd255; slope = 7'd8;  end

            default : begin offset = 9'd256; slope = 7'd0; end
        endcase
    end

    // MAC stage
    wire [10:0] product;
    assign product = slope * dx;

    wire [7:0] increment;
    assign increment = {3'b0, product[10:6]}; 

    wire [8:0] out_raw; 
    assign out_raw = {1'b0, offset} + {1'b0, increment};

    // Output stage
    reg [11:0] out_abs;
    
    always @(*) begin
        out_abs = (is_saturated) ? 12'd256 : {3'b0, out_raw};
    end    
        
    assign out = (sign) ? -out_abs : out_abs;
endmodule