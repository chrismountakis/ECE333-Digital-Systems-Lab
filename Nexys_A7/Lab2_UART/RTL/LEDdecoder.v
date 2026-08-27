module LEDdecoder (
  input [3:0] char,
  output reg CA, CB, CC, CD, CE, CF, CG, DP
);

  always @(char) begin
    DP = 1'b1;
    case (char)
      4'b0000: {CA, CB, CC, CD, CE, CF, CG} = 7'b0000001; //0 or D
      4'b0001: {CA, CB, CC, CD, CE, CF, CG} = 7'b1001111; //1
      4'b0010: {CA, CB, CC, CD, CE, CF, CG} = 7'b0010010; //2
      4'b0011: {CA, CB, CC, CD, CE, CF, CG} = 7'b0000110; //3
      4'b0100: {CA, CB, CC, CD, CE, CF, CG} = 7'b1001100; //4
      4'b0101: {CA, CB, CC, CD, CE, CF, CG} = 7'b0100100; //5 or S
      4'b0110: {CA, CB, CC, CD, CE, CF, CG} = 7'b0100000; //6
      4'b0111: {CA, CB, CC, CD, CE, CF, CG} = 7'b0001111; //7
      4'b1000: {CA, CB, CC, CD, CE, CF, CG} = 7'b0000000; //8 or B
      4'b1001: {CA, CB, CC, CD, CE, CF, CG} = 7'b0000100; //9
      4'b1010: {CA, CB, CC, CD, CE, CF, CG} = 7'b0001000; //A
      4'b1011: {CA, CB, CC, CD, CE, CF, CG} = 7'b1100000; //b
      4'b1100: {CA, CB, CC, CD, CE, CF, CG} = 7'b0110001; //C
      4'b1101: {CA, CB, CC, CD, CE, CF, CG} = 7'b1000010; //d
      4'b1110: {CA, CB, CC, CD, CE, CF, CG} = 7'b0110000; //E
      4'b1111: {CA, CB, CC, CD, CE, CF, CG} = 7'b0111000; //F
    endcase   
  end
endmodule