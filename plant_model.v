module plant_model(
    input  wire        sw,
    input  wire signed [31:0] Vin,
    input  wire signed [31:0] Vl_prev,
    input  wire signed [31:0] Il_prev,
    input  wire signed [31:0] Ic_prev,
    input  wire signed [31:0] Vc_prev,
    output wire signed [31:0] Il,
    output wire signed [31:0] Vc,
    output wire signed [31:0] Io,
    output wire signed [31:0] Vl,
    output wire signed [31:0] Ic
);
	localparam signed [31:0] inv_R = 32'sd91;
    wire signed [47:0] Io_product;
    assign Io_product = Vc_prev * inv_R;
    assign Io = Io_product[47:16];
    wire in_dcm;
    assign in_dcm = Il_prev[31] | (Il_prev == 32'sd0);
    // SW ON:       Vl = Vin,        Ic = -Io
    // SW OFF CCM:  Vl = Vin - Vc,   Ic = Il_prev - Io
    // SW OFF DCM:  Vl = 0,          Ic = -Io
    assign Vl = sw      ? Vin             :
                in_dcm  ? 32'sd0          :
                          (Vin - Vc_prev);
    assign Ic = sw      ? (-Io)           :
                in_dcm  ? (-Io)           :
                          (Il_prev - Io);
    wire signed [31:0] Il_raw;
    wire signed [31:0] Vc_raw;
	tustin_integrator #(.K(32'sd5)) IL_int (
		 .x_in   (Vl),
		 .x_prev (Vl_prev),
		 .y_prev (Il_prev),
		 .y_out  (Il_raw)
	);
	tustin_integrator #(.K(32'sd8)) VC_int (
		 .x_in   (Ic),
		 .x_prev (Ic_prev),
		 .y_prev (Vc_prev),
		 .y_out  (Vc_raw)
	);
    assign Il = Il_raw[31] ? 32'sd0 : Il_raw;
    assign Vc = Vc_raw[31] ? 32'sd0 : Vc_raw;
endmodule
