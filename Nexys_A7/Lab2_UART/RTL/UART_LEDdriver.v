module UART_LEDdriver(
  input reset, clk,
  input [31:0] message,
  output an7, an6, an5, an4, an3, an2, an1, an0,
  output a, b, c, d, e, f, g, dp
);

	wire [3:0] char;
	wire [7:0] anodes;

	wire clk_mmcm;      // Wire for 5 MHz clock 
	wire clk_fb;
	wire locked;
	wire clk_reset;

	// MMCME2_BASE: Base Mixed Mode Clock Manager
	//              Artix-7
	// Xilinx HDL Language Template, version 2018.3

	// MMCM instantiation
	MMCME2_BASE #(
		.CLKFBOUT_MULT_F(6.0),     
		.DIVCLK_DIVIDE(1),         
		.CLKIN1_PERIOD(10.0),
		.CLKOUT1_DIVIDE(120)            
	)
	MMCME2_BASE_inst (
		.CLKIN1(clk),              
		.CLKOUT1(clk_mmcm),                 
		.CLKFBIN(clk_fb),           
		.CLKFBOUT(clk_fb),          
		.RST(clk_reset),                
		.LOCKED(locked)            
	);

	//LED state machine 
	state_machine cnt(
		reset, clk_mmcm,	
		message,
		char,
		anodes
	);

	//Decoder
	LEDdecoder dec(
		char,
		a, b, c, d, e, f, g, dp
	);

	assign {an7, an6, an5, an4, an3, an2, an1, an0} = anodes;

endmodule