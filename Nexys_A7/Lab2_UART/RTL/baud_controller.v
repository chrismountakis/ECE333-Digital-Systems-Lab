module baud_controller(
  input reset, clk,
  input enable,
  input [2:0] baud_select,
  output reg sample_ENABLE
);

  reg [14:0] counter;
  reg [14:0] max_count;
  // BAUD_RATE_0 = 300;    // clk_cycles = 20833.3333333 -> 20833  baud_rate' = 300.004800077  baud_rate_rel_error = 0.00001600025
  // BAUD_RATE_1 = 1200;   // clk_cycles = 5208.33333333 -> 5208   baud_rate' = 1200.07680492  baud_rate_rel_error = 0.00006400409
  // BAUD_RATE_2 = 4800;   // clk_cycles = 1302.08333333 -> 1302   baud_rate' = 4800.30721966  baud_rate_rel_error = 0.00006400409
  // BAUD_RATE_3 = 9600;   // clk_cycles = 651.041666667 -> 651    baud_rate' = 9600.61443932  baud_rate_rel_error = 0.00003134894
  // BAUD_RATE_4 = 19200;  // clk_cycles = 325.520833333 -> 326    baud_rate' = 19171.7791411  baud_rate_rel_error = 0.0014698364
  // BAUD_RATE_5 = 38400;  // clk_cycles = 162.760416667 -> 163    baud_rate' = 38343.5582822  baud_rate_rel_error = 0.0014698364
  // BAUD_RATE_6 = 57600;  // clk_cycles = 108.506944444 -> 109    baud_rate' = 57339.4495413  baud_rate_rel_error = 0.00452344546
  // BAUD_RATE_7 = 115200; // clk_cycles = 54.2534722222 -> 54     baud_rate' = 115740.740741  baud_rate_rel_error = 0.00469393004


  // Tclk * max_count = Tsample => max_count = Tsample * Fclk => max_count = 10^8 / (16*baud_rate)
  // baud_rate' = Fclk / (16 * max_count') 
  always @(posedge clk) begin
      case (baud_select)
        3'b000: max_count = 15'd20833; 
        3'b001: max_count = 15'd05208;
        3'b010: max_count = 15'd01302; 
        3'b011: max_count = 15'd00651;  
        3'b100: max_count = 15'd00326; 
        3'b101: max_count = 15'd00163; 
        3'b110: max_count = 15'd00109; 
        3'b111: max_count = 15'd00054; 
      endcase
  end

  always@(posedge clk or posedge reset) begin
    if(reset) begin
      counter <= 15'b0;
      sample_ENABLE <= 1'b0;
    end 
    else if(enable) begin
      if(counter == max_count - 1'b1) begin
        counter <= 15'b0;          // Reset the counter to 0
        sample_ENABLE <= 1'b1;     // Enable the sample signal
      end 
      else begin
        counter <= counter + 1'b1; // Increment the counter
        sample_ENABLE <= 1'b0;     // sample_ENABLE is low when not at max_count
      end        
    end
    else begin
      counter <= 15'b0;
      sample_ENABLE <= 1'b0;
    end
  end
endmodule