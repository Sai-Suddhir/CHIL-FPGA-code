module main (
    input  wire        clk,
    output wire        dac_cs_n,
    output wire        dac_sck,
    output wire        dac_mosi
);
localparam signed [31:0] Vin      = 32'sd26214400;
localparam signed [31:0] duty     = 32'sd21886;
localparam               reset    = 1'b0;
localparam               drive_en = 1'b1;
wire signed [31:0] Il;
wire signed [31:0] Vc;
wire signed [31:0] Io;
boost DUT (
    .clk      (clk),
    .reset    (reset),
    .Vin      (Vin),
    .duty     (duty),
    .drive_en (drive_en),
    .Il       (Il),
    .Vc       (Vc),
    .Io       (Io)
);
mcp4921_dac #(.CLK_DIV(4)) DAC (
    .clk  (clk),
    .rst  (1'b0),
    .Il   (Il),
    .cs_n (dac_cs_n),
    .sck  (dac_sck),
    .mosi (dac_mosi),
	 .busy  ()
);
endmodule
