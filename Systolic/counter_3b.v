module counter_3b (
    input wire clk,
    input wire rst,
    input wire En_count,
    output reg [2:0] count
);

always @(posedge clk) begin
    if (!rst) begin
        count <= 3'b000;
    end
    else begin
        if (En_count) begin
            count <= count + 3'b001;
        end
        else begin
            count <= count;
        end
    end
end

endmodule