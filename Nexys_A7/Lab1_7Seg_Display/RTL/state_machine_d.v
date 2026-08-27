module state_machine_d(
  input reset_sync, clk, 
  output reg [4:0] char,
  output reg [7:0] anodes
);

  reg [3:0] index;
  reg [4:0] state;  
  reg [4:0] message [0:15];
  reg [22:0] shift_counter; 

  always@(posedge clk or posedge reset_sync) begin
    if (reset_sync) begin
      state <= 5'b00000;     
      index <= 4'b0000;             
      message[0]  <= 5'b01100; // C
      message[1]  <= 5'b10000; // h
      message[2]  <= 5'b10001; // r
      message[3]  <= 5'b00001; // I
      message[4]  <= 5'b00101; // S
      message[5]  <= 5'b10010; // t
      message[6]  <= 5'b10011; // o
      message[7]  <= 5'b00101; // S
      message[8]  <= 5'b10100; // -
      message[9]  <= 5'b00000; // 0
      message[10] <= 5'b00011; // 3
      message[11] <= 5'b01000; // 8
      message[12] <= 5'b00000; // 0
      message[13] <= 5'b00001; // 1
      message[14] <= 5'b11111; // space (default case)
      message[15] <= 5'b10101; // (emoji)

      shift_counter <= 23'b11111111111111111111111; 
    end
    else begin
      // > 1 since we need to count (2^23 - 1) cycles before resetting it.
      // time before incrementing index is (2^23 - 1) * 200 * 10^-9 = 1.6777214s  
      if (shift_counter > 1) 
        shift_counter <= shift_counter - 1'b1;
      else begin
        index <= index + 4'b0001;
        shift_counter <= 23'b11111111111111111111111; 
      end
      
      state <= state - 5'b00001;
    end
  end

  // 32 states, assign char and anodes 
  // every time to avoid latches 
  // (access with index to make the message spin) 
  always@(state) begin
    case (state)
      5'b11111: begin
        char = message[index];
        anodes = 8'b11111111;
      end
      5'b11110: begin
        char = message[index];
        anodes = 8'b01111111;
      end
      5'b11101: begin
        char = message[index];
        anodes = 8'b11111111;
      end
      5'b11100: begin
        char = message[index + 1];
        anodes = 8'b11111111;
      end
      5'b11011: begin
        char = message[index + 1];
        anodes = 8'b11111111;
      end
      5'b11010: begin
        char = message[index + 1];
        anodes = 8'b10111111;
      end
      5'b11001: begin
        char = message[index + 1];
        anodes = 8'b11111111;
      end
      5'b11000: begin
        char = message[index + 2];
        anodes = 8'b11111111;
      end
      5'b10111: begin
        char = message[index + 2];;
        anodes = 8'b11111111;
      end
      5'b10110: begin
        char = message[index + 2];
        anodes = 8'b11011111;
      end
      5'b10101: begin
        char = message[index + 2];
        anodes = 8'b11111111;
      end
      5'b10100: begin
        char = message[index + 3];
        anodes = 8'b11111111;
      end
      5'b10011: begin
        char = message[index + 3];
        anodes = 8'b11111111;
      end
      5'b10010: begin
        char = message[index + 3];
        anodes = 8'b11101111;
      end
      5'b10001: begin
        char = message[index + 3];
        anodes = 8'b11111111;
      end
      5'b10000: begin
        char = message[index + 4];
        anodes = 8'b11111111;
      end
      5'b01111: begin
        char = message[index + 4];
        anodes = 8'b11111111;
      end
      5'b01110: begin
        char = message[index + 4];
        anodes = 8'b11110111;
      end
      5'b01101: begin
        char = message[index + 4];
        anodes = 8'b11111111;
      end
      5'b01100: begin
        char = message[index + 5];
        anodes = 8'b11111111;
      end
      5'b01011: begin
        char = message[index + 5];
        anodes = 8'b11111111;
      end
      5'b01010: begin
        char = message[index + 5];
        anodes = 8'b11111011;
      end
      5'b01001: begin
        char = message[index + 5];
        anodes = 8'b11111111;
      end
      5'b01000: begin
        char = message[index + 6];
        anodes = 8'b11111111;
      end
      5'b00111: begin
        char = message[index + 6];
        anodes = 8'b11111111;
      end
      5'b00110: begin
        char = message[index + 6];
        anodes = 8'b11111101;
      end
      5'b00101: begin
        char = message[index + 6];
        anodes = 8'b11111111;
      end
      5'b00100: begin
        char = message[index + 7];
        anodes = 8'b11111111;
      end
      5'b00011: begin
        char = message[index + 7];
        anodes = 8'b11111111;
      end
      5'b00010: begin
        char = message[index + 7];
        anodes = 8'b11111110;
      end
      5'b00001: begin
        char = message[index + 7];
        anodes = 8'b11111111;
      end
      5'b00000: begin
        char = message[index];
        anodes = 8'b11111111; 
      end
    endcase
  end 
endmodule