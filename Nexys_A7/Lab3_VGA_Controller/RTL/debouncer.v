module debouncer(
	input clk, btn_bnc,
	output reg btn_dbnc
);

	reg [18:0] counter = 19'b0;  
  reg last_btn;  

	// we need the signal to be stable for some ms
  // t_stable = n_cycles * clk_period = 400.000 * 10 * 10^-9 = 4ms
  parameter DEBOUNCE_COUNT = 19'd400000;  

	// debouncer
	always@(posedge clk) begin
    if (btn_bnc != last_btn) // if signal changed...
      counter <= 19'b0;       
    else if (counter < DEBOUNCE_COUNT) 
      counter <= counter + 1'b1;
    else if(counter == DEBOUNCE_COUNT) // if signal stable for DEBOUNCE_COUNT cycles... 
      btn_dbnc <= btn_bnc;

    last_btn <= btn_bnc;
	end
endmodule