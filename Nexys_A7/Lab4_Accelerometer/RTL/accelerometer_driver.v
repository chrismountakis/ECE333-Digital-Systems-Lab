module accelerometer_driver (clk, reset, miso, TxD, mosi, cs, SCLK);

	input clk, reset, miso;
	output TxD, mosi, cs, SCLK;

	wire data_ready;
	wire master_clk, clk_fb, locked;

	wire [11:0] data_x, data_y, data_z, data_t;
	wire [12:0] bin_x, bin_y, bin_z;
	wire [18:0] bin_t;
	wire [7:0] instr, addr, write_data;
	wire [7:0] ascii_X1, ascii_X2, ascii_X3, ascii_X4;
	wire [7:0] ascii_Y1, ascii_Y2, ascii_Y3, ascii_Y4;
	wire [7:0] ascii_Z1, ascii_Z2, ascii_Z3, ascii_Z4;
	wire [7:0] ascii_T1, ascii_T2, ascii_T3, ascii_T4, ascii_T5, ascii_T6;
	wire is_negative_X, is_negative_Y, is_negative_Z, is_negative_T;
	wire start, busy;

	wire data_ready_for_printing;

	wire reset_sync, reset_dbnc_tmp, reset_dbnc;

	synchronizer sync(
		.clk(SCLK), 
		.btn_async(reset),
		.btn_sync(reset_sync)
	);

	debouncer  #(
	.DEBOUNCE_COUNT(15'd20000)  
	) deb1(
		.clk(SCLK),
		.btn_bnc(reset_sync),
		.btn_dbnc(reset_dbnc_tmp)
	);

	debouncer #(
    .DEBOUNCE_COUNT(15'd1)
	) deb2(
		.clk(master_clk),
		.btn_bnc(reset_dbnc_tmp),
		.btn_dbnc(reset_dbnc)
	);

	MMCME2_BASE #(
		.CLKFBOUT_MULT_F(6.0),    
		.CLKIN1_PERIOD(10.0),       
		.CLKOUT1_DIVIDE(30),
		.CLKOUT2_DIVIDE(120),
		.DIVCLK_DIVIDE(1)       
	)
	MMCME2_BASE_inst (
		.CLKOUT1(master_clk),   // 1-bit output: CLKOUT1
		.CLKOUT2(SCLK),         // 1-bit output: CLKOUT2
		.CLKFBOUT(clk_fb),     // 1-bit output: Feedback clock
		.CLKIN1(clk),          // 1-bit input: Clock
		.CLKFBIN(clk_fb),      // 1-bit input: Feedback clock
		.LOCKED(locked)
	);

	spi_master master(
		.clk(master_clk), .reset(reset_dbnc),
		.instr(instr), .addr(addr), .write_data(write_data),
		.start(start), .miso(miso),
		.mosi(mosi), .cs(cs), .busy(busy),
		.data_x(data_x), .data_y(data_y), .data_z(data_z), .data_t(data_t)
	);

	accelerometer_controller accelerometer_controller_inst(
		.clk(master_clk), .reset(reset_dbnc), .busy(busy),
		.start(start), .sample(sample),
		.instr(instr), .addr(addr), .write_data(write_data)
	);

	mean_values mean_values_inst(
		.clk(master_clk), .reset(reset_dbnc), .sample(sample),
		.data_x(data_x), .data_y(data_y), .data_z(data_z), .data_t(data_t),
		.is_negative_X(is_negative_X), .is_negative_Y(is_negative_Y), .is_negative_Z(is_negative_Z), .is_negative_T(is_negative_T),
		.mean_data_x(bin_x), .mean_data_y(bin_y), .mean_data_z(bin_z),
		.mean_data_t(bin_t)
	);

	bin2ascii_XYZ X(
		.bin(bin_x),
		.ascii1(ascii_X1), .ascii2(ascii_X2), .ascii3(ascii_X3), .ascii4(ascii_X4)
	);

	bin2ascii_XYZ Y(
		.bin(bin_y),
		.ascii1(ascii_Y1), .ascii2(ascii_Y2), .ascii3(ascii_Y3), .ascii4(ascii_Y4)
	);

	bin2ascii_XYZ Z(
		.bin(bin_z),
		.ascii1(ascii_Z1), .ascii2(ascii_Z2), .ascii3(ascii_Z3), .ascii4(ascii_Z4)
	);

	bin2ascii_T T(
		.bin(bin_t),
		.ascii1(ascii_T1), .ascii2(ascii_T2), .ascii3(ascii_T3), .ascii4(ascii_T4), .ascii5(ascii_T5), .ascii6(ascii_T6)
	);

	uart_transmitter_data_control uart_transmitter_data_control_inst(.clk(master_clk), .reset(reset_dbnc), .TxD(TxD), .start_transmission(1'b1), .data_ready_for_printing(data_ready_for_printing),
		.ascii_X1(ascii_X1), .ascii_X2(ascii_X2), .ascii_X3(ascii_X3), .ascii_X4(ascii_X4),
		.ascii_Y1(ascii_Y1), .ascii_Y2(ascii_Y2), .ascii_Y3(ascii_Y3), .ascii_Y4(ascii_Y4),
		.ascii_Z1(ascii_Z1), .ascii_Z2(ascii_Z2), .ascii_Z3(ascii_Z3), .ascii_Z4(ascii_Z4),
		.ascii_T1(ascii_T1), .ascii_T2(ascii_T2), .ascii_T3(ascii_T3), .ascii_T4(ascii_T4), .ascii_T5(ascii_T5), .ascii_T6(ascii_T6),
		.is_negative_X(is_negative_X), .is_negative_Y(is_negative_Y), .is_negative_Z(is_negative_Z), .is_negative_T(is_negative_T)
	);

	demo demo_inst(.clk(master_clk), .reset(reset_dbnc), .data_ready_for_printing(data_ready_for_printing));
endmodule
