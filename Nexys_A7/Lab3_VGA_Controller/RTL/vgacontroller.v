module vgacontroller (
	input wire reset,
	input wire clk,
	output wire VGA_RED,
	output wire VGA_GREEN,
	output wire VGA_BLUE,
	output wire VGA_HSYNC,
	output wire VGA_VSYNC
);

	wire [13:0] address;
	wire [6:0] HPIXEL, VPIXEL;
	wire [1:0] RGB;
	wire [2:0] color;
	wire hsync, vsync;
	wire frame;
	wire reset_bnc, reset_sync;

	assign address = {VPIXEL, HPIXEL};

	synchronizer sync (
		.clk(clk),
		.btn_async(reset),
		.btn_sync(reset_bnc)
	);

	debouncer dbnc (
		.clk(clk),
		.btn_bnc(reset_bnc),
		.btn_dbnc(reset_sync)
	);

	// vram
	vram vram_inst (
		.reset(reset_sync),
		.clk(clk),
		.addr(address),
		.frame(frame),
		.color(color)
	);

	// hsync FSM
	hsync hsync_FSM (
		.reset(reset_sync),
		.clk(clk),
		.VGA_HSYNC(hsync),
		.RGB(RGB[0])
	);

	// vsync FSM
	vsync vsync_FSM (
		.reset(reset_sync),
		.clk(clk),
		.VGA_VSYNC(vsync),
		.RGB(RGB[1])
	);

	// address driver
	address_driver addr_driver (
		.reset(reset_sync),
		.clk(clk),
		.hsync(hsync),
		.vsync(vsync),
		.color(color),
		.RGB(RGB),
		.VGA_RED(VGA_RED),
		.VGA_GREEN(VGA_GREEN),
		.VGA_BLUE(VGA_BLUE),
		.VGA_HSYNC(VGA_HSYNC),
		.VGA_VSYNC(VGA_VSYNC),
		.frame(frame),
		.HPIXEL(HPIXEL),
		.VPIXEL(VPIXEL)
	);
endmodule