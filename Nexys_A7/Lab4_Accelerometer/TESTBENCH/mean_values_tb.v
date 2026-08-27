`timescale 1ns/1ns

module mean_values_tb;

  parameter CLK_PERIOD = 10;
  reg clk, reset, sample;
  reg signed [11:0] data_x, data_y, data_z, data_t;
  wire is_negative_X, is_negative_Y, is_negative_Z, is_negative_T;
  wire [12:0] mean_data_x, mean_data_y, mean_data_z;
  wire [18:0] mean_data_t;

  mean_values uut(clk, reset, sample, 
    data_x, data_y, data_z, data_t,
    is_negative_X, is_negative_Y, is_negative_Z, is_negative_T,
    mean_data_x, mean_data_y, mean_data_z,
    mean_data_t
  );

  initial begin
    clk=0;
    forever #(CLK_PERIOD / 2) clk = ~clk;
  end

  initial begin
    reset = 1'b0;
    sample = 1'b1;
    #1000
    reset = 1'b1;
    data_x = 12'b000001100100; //+100 raw val    +402  
    data_y = 12'b111110011100; //-100 raw val    -398
    data_z = 12'b010010110000; //1200 raw val    +4802
    data_t = 12'b001001011000; //+600 raw val    +039.000 C 
    #4995
    reset = 1'b0;

    #1270 
    #10
    data_x = 12'b111110000000; //-128 raw val    -510
    data_y = 12'b011111010000; //+2000 raw val   +8002
    data_z = 12'b001011111101; //+765 raw val    +3062
    data_t = 12'b000011001000; //+200 raw val    +013.000 C 

    #100000000;
  end

  

endmodule