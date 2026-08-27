module state_machine(
  input reset, clk, 
  input [31:0] message,
  output reg [3:0] char,
  output reg [7:0] anodes
);

  reg [4:0] state;  

  always@(posedge clk or posedge reset) begin
    if (reset) 
      state <= 3'b000;                    
    else 
      state <= state - 3'b001;
  end 

  always@(state) begin
    case (state)
      5'b11110: begin
        char = message[31:28];
        anodes = 8'b01111111;
      end
      5'b11101: begin
        char = message[31:28];
        anodes = 8'b11111111;
      end
      5'b11100, 5'b11011: begin
        char = message[27:24];
        anodes = 8'b11111111;
      end
      5'b11010: begin
        char = message[27:24];
        anodes = 8'b10111111;
      end
      5'b11001: begin
        char = message[27:24];
        anodes = 8'b11111111;
      end
      5'b11000, 5'b10111: begin
        char = message[23:20];
        anodes = 8'b11111111;
      end
      5'b10110: begin
        char = message[23:20];
        anodes = 8'b11011111;
      end
      5'b10101: begin
        char = message[23:20];
        anodes = 8'b11111111;
      end
      5'b10100, 5'b10011: begin
        char = message[19:16];
        anodes = 8'b11111111;
      end
      5'b10010: begin
        char = message[19:16];
        anodes = 8'b11101111;
      end
      5'b10001: begin
        char = message[19:16];
        anodes = 8'b11111111;
      end
      5'b10000, 5'b01111: begin
        char = message[15:12];
        anodes = 8'b11111111;
      end
      5'b01110: begin
        char = message[15:12];
        anodes = 8'b11110111;
      end
      5'b01101: begin
        char = message[15:12];
        anodes = 8'b11111111;
      end
      5'b01100, 5'b01011: begin
        char = message[11:8];
        anodes = 8'b11111111;
      end
      5'b01010: begin
        char = message[11:8];
        anodes = 8'b11111011;
      end
      5'b01001: begin
        char = message[11:8];
        anodes = 8'b11111111;
      end
      5'b01000, 5'b00111: begin
        char = message[7:4];
        anodes = 8'b11111111;
      end
      5'b00110: begin
        char = message[7:4];
        anodes = 8'b11111101;
      end
      5'b00101: begin
        char = message[7:4];
        anodes = 8'b11111111;
      end
      5'b00100, 5'b00011: begin
        char = message[3:0];
        anodes = 8'b11111111;
      end
      5'b00010: begin
        char = message[3:0];
        anodes = 8'b11111110;
      end
      5'b00001: begin
        char = message[3:0];
        anodes = 8'b11111111;
      end
      5'b00000, 5'b11111: begin
        char = message[31:28];
        anodes = 8'b11111111; 
      end
    endcase
  end 
endmodule



