module mcp4921_dac #(
    parameter CLK_DIV = 4
)(
    input  wire        clk,
    input  wire        rst,
    input  wire signed [31:0] Il,
    output reg         cs_n,
    output reg         sck,
    output reg         mosi,
    output reg         busy
);
localparam [3:0] CFG  = 4'b0011;
localparam IDLE  = 2'd0,
           LOAD  = 2'd1,
           SHIFT = 2'd2,
           DONE  = 2'd3;
reg [15:0] shift_reg;
reg [4:0]  bit_cnt;
reg [3:0]  div_cnt;
reg [1:0]  state;
wire [11:0] dac_code = (Il[31])           ? 12'd0    :
                       (Il > 32'sd655360) ? 12'd4095 :
                       Il[15:4];
always @(posedge clk) begin
    if (rst) begin
        state     <= IDLE;
        cs_n      <= 1'b1;
        sck       <= 1'b0;
        mosi      <= 1'b0;
        busy      <= 1'b0;
        bit_cnt   <= 5'd0;
        div_cnt   <= 4'd0;
    end else begin
        case (state)
            IDLE: begin
                cs_n    <= 1'b1;
                sck     <= 1'b0;
                busy    <= 1'b0;
                div_cnt <= 4'd0;
                bit_cnt <= 5'd15;
                state   <= LOAD;
            end
            LOAD: begin
                shift_reg <= {CFG, dac_code};
                cs_n      <= 1'b0;
                busy      <= 1'b1;
                div_cnt   <= 4'd0;
                state     <= SHIFT;
            end
            SHIFT: begin
                div_cnt <= div_cnt + 4'd1;
                if (div_cnt == CLK_DIV - 1) begin
                    sck  <= 1'b0;
                    mosi <= shift_reg[bit_cnt];
                end
                if (div_cnt == (2 * CLK_DIV) - 1) begin
                    sck     <= 1'b1;
                    div_cnt <= 4'd0;
                    if (bit_cnt == 5'd0)
                        state <= DONE;
                    else
                        bit_cnt <= bit_cnt - 5'd1;
                end
            end
            DONE: begin
                sck   <= 1'b0;
                cs_n  <= 1'b1;
                state <= IDLE;
            end
        endcase
    end
end
endmodule
