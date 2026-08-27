`timescale 1ns/1ns

module UART_topmodule_tb;
  reg reset, clk;
  reg [2:0] baud_select;
  wire an7, an6, an5, an4, an3, an2, an1, an0;
  wire a, b, c, d, e, f, g, dp;

  // Instantiate the UART transmitter
  UART_topmodule uut(
    reset, clk,
    baud_select,
    an7, an6, an5, an4, an3, an2, an1, an0,
	  a, b, c, d, e, f, g, dp
  );

  always #5 clk = ~clk;  

  initial begin
    // Initialize signals
    clk = 0;
    baud_select = 3'b111;
    reset = 0;
    #500
    reset = 1;
    #10000
    reset = 0;
    #1000000 $finish;
  end


endmodule