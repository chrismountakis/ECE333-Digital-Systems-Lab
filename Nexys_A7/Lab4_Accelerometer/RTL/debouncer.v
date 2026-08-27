module debouncer #(
    parameter DEBOUNCE_COUNT = 15'd20000 // 4ms for SCLK
)(
    input clk,
    input btn_bnc,
    output reg btn_dbnc
);

    reg [14:0] counter = 15'b0;  
    reg last_btn; 

    // we need the signal to be stable for some ms
    // t_stable = n_cycles * clk_period = 400.000 * 10 * 10^-9 = 4ms

    // Debouncer 
    always @(posedge clk) begin
        if (btn_bnc != last_btn) // If the signal changed...
            counter <= 15'b0;       
        else if (counter < DEBOUNCE_COUNT) 
            counter <= counter + 1'b1;
        else if (counter == DEBOUNCE_COUNT) // If the signal is stable for DEBOUNCE_COUNT cycles...
            btn_dbnc <= btn_bnc;

        last_btn <= btn_bnc;
    end
endmodule