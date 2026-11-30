module timer
    #(parameter BITS = 8, parameter [7:0] d_in = 8'd4)
(
    input  wire clk,
    input  wire reset,
    input  wire en,
    output wire tick
);
    reg  [BITS-1:0] rCounter;
    wire [BITS-1:0] rNext;
    always @(posedge clk or posedge reset)
    begin
        if (reset)
            rCounter <= d_in;
        else
            if (en)
                rCounter <= rNext;
    end
    assign rNext = (rCounter == 0) ? d_in : rCounter - 1;
    assign tick  = (rCounter == 0) ? 1'b1 : 1'b0;
endmodule
