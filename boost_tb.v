`timescale 1ns/1ps

module boost_tb;
    reg         clk;
    reg         reset;
    reg  signed [31:0] Vin;
    reg  signed [31:0] duty;
    reg         drive_en;
    wire signed [31:0] Il;
    wire signed [31:0] Vc;
    wire signed [31:0] Io;

    // Direct, local mapping from the DUT instance ports
    wire tick = DUT.tick;

    // Instantiate 'boost' directly as the DUT wrapper 
    // This perfectly routes signals to ModelSim's execution loop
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

    // Clock Generator: 50 MHz Master Clock -> 20ns period (10ns half-period)
    initial clk = 1'b0;
    always #10 clk = ~clk;  

    // ── Simulation Parameters ─────────────────────────────
    // tick = 10 MHz -> 100ns period 
    // 10_000_000 ticks = Exactly 1 second of real-time circuit operation
    localparam integer SIM_TICKS_1 = 7_000_000; 
	 localparam integer SIM_TICKS_2 = 4_000_000; 
    localparam integer LOG_EVERY = 5;

    integer file;
    integer tick_count;

    initial begin
        // Open/Create output data log sheet
        file       = $fopen("boost_data.csv", "w");
        tick_count = 0;
        $fdisplay(file, "time_us,Il_real,Vc_real,Io_real");

        // 1. System Reset Phase
        reset    = 1'b1;
        drive_en = 1'b0;
        Vin      = 32'sd0;
        duty     = 32'sd0;
        repeat(10) @(posedge clk); // Allow simulator delta cycles to stabilize

        // 2. Clear Reset & Apply Input Parameters
        @(posedge clk);
        reset    = 1'b0;
        Vin      = 32'sd26214400;  // Q16 fixed-point for 400.0 V (400 * 65536)
        duty     = 32'sd21886;     // Q16 fixed-point for ~0.334 duty cycle (0.334 * 65536)
        drive_en = 1'b1;

        $display("[TB INFO] Reset released. Simulating power stage loop...");

        // 3. Execution & CSV Logging Loop
        repeat(SIM_TICKS_1) begin
            @(posedge tick);
            tick_count = tick_count + 1;
            
            if (tick_count % LOG_EVERY == 0) begin
                $fdisplay(file, "%0d,%f,%f,%f",
                    $time / 1000,                  // Convert ns to us
                    $itor(Il) / 65536.0,          // Convert signed Q16 to real float
                    $itor(Vc) / 65536.0,          // Convert signed Q16 to real float
                    $itor(Io) / 65536.0           // Convert signed Q16 to real float
                );
            end
        end
		  duty = 32'sd39321;
		  repeat(SIM_TICKS_2) begin
				@(posedge tick);
				tick_count = tick_count + 1;
				
				if (tick_count % LOG_EVERY == 0) begin
					 $fdisplay(file, "%0d,%f,%f,%f",
						  $time / 1000,                  // Convert ns to us
						  $itor(Il) / 65536.0,          // Convert signed Q16 to real float
						  $itor(Vc) / 65536.0,          // Convert signed Q16 to real float
						  $itor(Io) / 65536.0           // Convert signed Q16 to real float
					 );
				end
			end

        // 4. Wrap up and close down
        $fclose(file);
        $stop;
    end

endmodule