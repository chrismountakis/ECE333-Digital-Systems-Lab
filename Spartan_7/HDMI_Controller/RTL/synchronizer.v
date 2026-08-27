module synchronizer (
  input clk, btn_async,                    
  output reg btn_sync   
);
     
  reg btnprime; 

  // 2 Flip-Flop synchronizer
  always@(posedge clk) begin
    btnprime <= btn_async;
    btn_sync <= btnprime;
  end
endmodule