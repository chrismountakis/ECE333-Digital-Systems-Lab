module hdmi_controller (
	input clk,
	input rst,
	output [2:0] hdmi_tx_p,
	output [2:0] hdmi_tx_n,
	output hdmi_clk_p,
	output hdmi_clk_n
);

	wire rst_sync;

	// MMCM wires
  wire clk_fb, locked, clk_reset;
  wire clk_pixel;       // 25.175 MHz
  wire clk_5x;          // 125.875 MHz

	wire activedraw;
	wire hsync, vsync;

	// Color Data Wires
  wire [2:0] rgb_1bit;  // 1-bit output from driver
	wire [7:0] red, green, blue;

	// TMDS Wires
  wire [9:0] tmds_10b [2:0]; // [2]=Red, [1]=Green, [0]=Blue
	wire [2:0] tmds_signal;    // 1-bit serial streams

	assign red   = {8{rgb_1bit[2]}};
  assign green = {8{rgb_1bit[1]}};
  assign blue  = {8{rgb_1bit[0]}};

	// mmcm for producing 25.175 MHz pixel clock and 125.875 MHz clk for tmds encoding
	/*
	MMCME2_BASE #(
		.CLKFBOUT_MULT_F(10.075),     // 100 MHz * 10.075 = 1007.5 MHz VCO
		.DIVCLK_DIVIDE(1),            
		.CLKIN1_PERIOD(10.0),         // 100 MHz = 10ns period
		.CLKOUT1_DIVIDE(40),          // 1007.5 / 40 = 25.1875 MHz (pixel clock)
		.CLKOUT2_DIVIDE(8)            // 1007.5 / 8 = 125.9375 MHz (TMDS clock)
	)
	MMCME2_BASE_inst (
		.CLKIN1(clk),                 
		.CLKOUT1(clk_pixel),          // 25.1875 MHz
		.CLKOUT2(clk_5x),          		// 125.9375 MHz         
		.CLKFBIN(clk_fb),             
		.CLKFBOUT(clk_fb),            
		.RST(clk_reset),              
		.LOCKED(locked)               
	);
	*/
	MMCME2_BASE #(
		.CLKFBOUT_MULT_F(10),     		// 100 MHz * 10 = 1000 MHz VCO
		.DIVCLK_DIVIDE(1),            
		.CLKIN1_PERIOD(10.0),         // 100 MHz = 10ns period
		.CLKOUT1_DIVIDE(40),          // 1000 / 40 = 25 MHz (pixel clock)
		.CLKOUT2_DIVIDE(8)            // 1000 / 8 = 125 MHz (TMDS clock)
	)
	MMCME2_BASE_inst (
		.CLKIN1(clk),                 
		.CLKOUT1(clk_pixel),          // 25 MHz
		.CLKOUT2(clk_5x),          		// 125 MHz         
		.CLKFBIN(clk_fb),             
		.CLKFBOUT(clk_fb),            
		.RST(clk_reset),              
		.LOCKED(locked)               
	);

	// synchronizer (no dbnc for reset btn)
	synchronizer sync_inst (
		.clk(clk),
		.btn_async(rst),
		.btn_sync(rst_sync)
	);

	// timing and color driver
	timing_and_color_driver timing_and_color_driver_inst (
		.clk(clk_pixel),
		.rst(rst_sync),
		.activedraw(activedraw),
		.hsync(hsync),
		.vsync(vsync),
		.rgb(rgb_1bit)
	);

	// TMDS encoders

	// RED
	tmds_encoder tmds_red (
		.clk_in(clk_pixel), 
		.rst_in(rst_sync), 
		.data_in(red), 
		.control_in(2'b0),
		.ve_in(activedraw), 
		.tmds_out(tmds_10b[2])
	);

	// GREEN
	tmds_encoder tmds_green(
		.clk_in(clk_pixel), 
		.rst_in(rst_sync), 
		.data_in(green),
		.control_in(2'b0),
		.ve_in(activedraw), 
		.tmds_out(tmds_10b[1])
	);

	// BLUE 
	tmds_encoder tmds_blue(
		.clk_in(clk_pixel), 
		.rst_in(rst_sync), 
		.data_in(blue), 
		.control_in({vsync, hsync}), 
		.ve_in(activedraw), 
		.tmds_out(tmds_10b[0])
	);

	// TMDS Serializers

	// RED
	tmds_serializer red_ser(
		.clk_pixel_in(clk_pixel), 
		.clk_5x_in(clk_5x), 
		.rst_in(rst_sync), 
		.tmds_in(tmds_10b[2]),
		.tmds_out(tmds_signal[2])
	);

	tmds_serializer green_ser(
		.clk_pixel_in(clk_pixel), 
		.clk_5x_in(clk_5x), 
		.rst_in(rst_sync), 
		.tmds_in(tmds_10b[1]),
		.tmds_out(tmds_signal[1])
	);

	tmds_serializer blue_ser(
		.clk_pixel_in(clk_pixel),
		.clk_5x_in(clk_5x), 
		.rst_in(rst_sync), 
		.tmds_in(tmds_10b[0]),
		.tmds_out(tmds_signal[0])
	);

	OBUFDS OBUFDS_red  	(.I(tmds_signal[2]), .O(hdmi_tx_p[2]), .OB(hdmi_tx_n[2]));
	OBUFDS OBUFDS_green	(.I(tmds_signal[1]), .O(hdmi_tx_p[1]), .OB(hdmi_tx_n[1]));
	OBUFDS OBUFDS_blue 	(.I(tmds_signal[0]), .O(hdmi_tx_p[0]), .OB(hdmi_tx_n[0]));

	OBUFDS OBUFDS_clock	(.I(clk_pixel), .O(hdmi_clk_p), .OB(hdmi_clk_n));

endmodule