module switching_sm(
    input  wire [15:0] period,
    input  wire [15:0] on_count,
    input  wire        clk,
    input  wire        reset,
    output reg         sw,
    output reg         period_tick
);
    reg [15:0] count;
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            count       <= 16'd0;
            sw          <= 1'b0;
            period_tick <= 1'b0;
        end else begin
            if (count >= period - 1) begin
                count       <= 16'd0;
                period_tick <= 1'b1;
            end else begin
                count       <= count + 1;
                period_tick <= 1'b0;
            end
            sw <= (count < on_count) ? 1'b1 : 1'b0;
        end
    end
endmodule

