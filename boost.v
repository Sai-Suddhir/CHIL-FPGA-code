module boost(
    input  wire        clk,
    input  wire        reset,
    input  wire signed [31:0] Vin,
    input  wire signed [31:0] duty,
    input  wire               drive_en,
    output wire signed [31:0] Il,
    output wire signed [31:0] Vc,
    output wire signed [31:0] Io
);
    // L=600e-6, C=400e-6, R=720, Ts=1e-5, Fclk=10MHz 
	 
    localparam [15:0] pd = 100;
    wire signed [31:0] D_eff;
    assign D_eff = drive_en ? duty : 32'sd0;
    wire signed [47:0] on_count_full;
    wire        [15:0] on_count;
    assign on_count_full = D_eff * pd;
    assign on_count      = on_count_full[31:16];
    wire sw;
	 wire tick;
	 wire period_tick; 
	 wire en = 1'b1;
	 
	 
	 timer TK(
		  .clk      (clk),
		  .reset    (reset),
		  .en       (en),
		  .tick     (tick)
	 );
	 
	 
    switching_sm SM (
        .clk         (tick),
        .reset       (reset),
        .period      (pd),
        .on_count    (on_count),
        .sw          (sw),
        .period_tick (period_tick)
    );
    reg signed [31:0] Vl_prev;
    reg signed [31:0] Il_prev;
    reg signed [31:0] Ic_prev;
    reg signed [31:0] Vc_prev;
    wire signed [31:0] Vl;
    wire signed [31:0] Ic;
    plant_model PM (
        .sw      (sw),
        .Vin     (Vin),
        .Vl_prev (Vl_prev),
        .Il_prev (Il_prev),
        .Ic_prev (Ic_prev),
        .Vc_prev (Vc_prev),
        .Il      (Il),
        .Vc      (Vc),
        .Io      (Io),
        .Vl      (Vl),
        .Ic      (Ic)
    );
    always @(posedge tick or posedge reset) begin
        if (reset) begin
            Vl_prev <= 32'sd0;
            Il_prev <= 32'sd0;
            Ic_prev <= 32'sd0;
            Vc_prev <= 32'sd0;
        end else begin
            Vl_prev <= Vl;
            Il_prev <= Il;
            Ic_prev <= Ic;
            Vc_prev <= Vc[31] ? 32'sd0 : Vc;
        end
    end
endmodule
