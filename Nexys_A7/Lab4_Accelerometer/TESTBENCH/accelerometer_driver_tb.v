`timescale 1ns/1ns

module accelerometer_driver_tb;

  parameter CLK_PERIOD = 10;
  reg clk, reset, miso;
  wire TxD, mosi, cs, SCLK;

  accelerometer_driver uut(clk, reset, miso, TxD, mosi, cs, SCLK);

  initial begin
    clk=0;
    forever #(CLK_PERIOD / 2) clk = ~clk;
  end

  initial begin
    reset = 1'b0;
    #1000
    reset = 1'b1;
    #4995
    reset = 1'b0;

    #100000000;
  end
endmodule