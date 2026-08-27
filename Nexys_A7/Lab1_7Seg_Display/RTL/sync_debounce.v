module sync_debounce(
  input clk, btn_async,                    
  output reg reset    
);

  reg [14:0] counter = 15'b0;  
  reg last_btn;       
  reg btnprime, btn_sync; 
  // we need the signal to be stable for some ms
  //t_stable = n_cycles * clk_period = 20.000 * 200 * 10^-9 = 4ms
  parameter DEBOUNCE_COUNT = 15'd20000;  

  always@(posedge clk) begin
    // 2 Flip-Flop synchronizer
    btnprime <= btn_async;
    btn_sync <= btnprime;

    // debouncer
    if (btn_sync != last_btn) // if signal changed...
      counter <= 15'b0;       
    else if (counter < DEBOUNCE_COUNT) 
      counter <= counter + 1'b1;
    else if(counter == DEBOUNCE_COUNT) // if signal stable for DEBOUNCE_COUNT cycles... 
      reset <= btn_sync;

    last_btn <= btn_sync;
  end
endmodule