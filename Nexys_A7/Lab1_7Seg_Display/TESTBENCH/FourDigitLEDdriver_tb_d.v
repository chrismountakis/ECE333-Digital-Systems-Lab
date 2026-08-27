`timescale 1ns / 1ps

module FourDigitLEDdriver_tb_d;

    parameter CLK_PERIOD = 10; 

    reg reset;                   
    reg clk;                    
    wire an7, an6, an5, an4, an3, an2, an1, an0; 
    wire a, b, c, d, e, f, g, dp;

    FourDigitLEDdriver_d uut (
        reset,
        clk,
        an7,
        an6,
        an5,
        an4,
        an3,
        an2,
        an1,
        an0,
        a,
        b,
        c,
        d,
        e,
        f,
        g,
        dp
    );

    initial begin
        clk = 0; 
        forever #(CLK_PERIOD / 2) clk = ~clk;
    end

    initial begin
        reset = 1'b0;
        #1000 reset = 1; 
        #2000 reset = 0; 
        #500 reset = 1;
        #11000 reset = 0;
    end

    initial begin
        #1000000; 
        $finish;
    end

endmodule