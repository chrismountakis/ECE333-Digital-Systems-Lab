// It changes the data to be sent to the interface every 1 second.                   //
module demo(clk, reset, data_ready_for_printing);
  
input clk;
input reset;

output reg data_ready_for_printing;

reg [7:0] data_to_send;
reg change;

reg [31:0] counter;

// change every 1 second the data to be sent to the interface //
always @ (posedge clk or posedge reset)
begin
    if (reset == 1'b1) begin
        counter <= 32'd0;
        data_ready_for_printing <= 1'd0;
    end
    else begin
        if (counter == 32'd20000000) // 50*10^-9 * 20,000,000 = 1s
        begin
            data_ready_for_printing <= 1'd1;
            counter <= 32'd0;
        end
        else
        begin
            counter <= counter + 32'd1;
            data_ready_for_printing <= 1'd0;
        end
    end
end

endmodule