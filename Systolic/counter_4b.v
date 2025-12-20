module counter_4b (
    input wire clk,
    input wire rst,
    input wire En_count,
    output reg [3:0] count
);

always @(posedge clk) begin
    if (!rst) begin
        count <= 4'b0000;
    end
    else begin
        if (En_count) begin
            count <= count + 4'b0001;
        end
        else begin
            count <= count;
        end
    end
end

endmodule