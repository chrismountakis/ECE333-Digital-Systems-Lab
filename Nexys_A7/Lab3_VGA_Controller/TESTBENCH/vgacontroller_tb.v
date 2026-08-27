`timescale 1ns/1ps

module vgacontroller_tb;

	parameter CLK_PERIOD = 10;  // 100 MHz clock period

	reg clk, reset;
  wire VGA_RED, VGA_GREEN, VGA_BLUE, VGA_HSYNC, VGA_VSYNC;

	vgacontroller uut(reset, clk, VGA_RED, VGA_GREEN, VGA_BLUE, VGA_HSYNC, VGA_VSYNC);

  initial begin
    clk = 0; // Start with clk low
    forever #(CLK_PERIOD / 2) clk = ~clk; // Toggle clk every half period
  end

	initial begin
		reset = 1'b0;
		#1000
		reset = 1'b1;
		#4995
		reset = 1'b0;
	end
endmodule