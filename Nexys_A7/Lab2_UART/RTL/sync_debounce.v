module sync_debounce(
    input clk, btn_async,                    
    output reg reset    
);

    reg [14:0] counter = 15'b0;  
    reg last_btn;       
    reg btnprime, btn_sync; 

    parameter DEBOUNCE_COUNT = 15'd20000;  

    always@(posedge clk) begin
      btnprime <= btn_async;
      btn_sync <= btnprime;

      if (btn_sync != last_btn) 
        counter <= 15'b0;          
      else if (counter < DEBOUNCE_COUNT) 
        counter <= counter + 1'b1;
      else if(counter == DEBOUNCE_COUNT) 
        reset <= btn_sync;

      last_btn <= btn_sync;
    end
endmodule