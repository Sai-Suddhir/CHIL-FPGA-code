module tustin_integrator #(
    parameter signed [31:0] K = 32'sd1
)(
    input  wire signed [31:0] x_in,
    input  wire signed [31:0] x_prev,
    input  wire signed [31:0] y_prev,
    output wire signed [31:0] y_out
);
    wire signed [31:0] sum_x;
    wire signed [47:0] product;
    assign sum_x   = x_in + x_prev;
    assign product = K * sum_x;
    assign y_out   = y_prev + product[47:16];
endmodule
