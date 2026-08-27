module LEDdecoder (
  input [4:0] char,
  output reg CA, CB, CC, CD, CE, CF, CG, DP
);

  always @(char) begin
    DP = 1'b1;
    case (char)
      5'b00000: {CA, CB, CC, CD, CE, CF, CG} = 7'b0000001; //0 or D
      5'b00001: {CA, CB, CC, CD, CE, CF, CG} = 7'b1001111; //1
      5'b00010: {CA, CB, CC, CD, CE, CF, CG} = 7'b0010010; //2
      5'b00011: {CA, CB, CC, CD, CE, CF, CG} = 7'b0000110; //3
      5'b00100: {CA, CB, CC, CD, CE, CF, CG} = 7'b1001100; //4
      5'b00101: {CA, CB, CC, CD, CE, CF, CG} = 7'b0100100; //5 or S
      5'b00110: {CA, CB, CC, CD, CE, CF, CG} = 7'b0100000; //6
      5'b00111: {CA, CB, CC, CD, CE, CF, CG} = 7'b0001111; //7
      5'b01000: {CA, CB, CC, CD, CE, CF, CG} = 7'b0000000; //8 or B
      5'b01001: {CA, CB, CC, CD, CE, CF, CG} = 7'b0000100; //9
      5'b01010: {CA, CB, CC, CD, CE, CF, CG} = 7'b0001000; //A
      5'b01011: {CA, CB, CC, CD, CE, CF, CG} = 7'b1100000; //b
      5'b01100: {CA, CB, CC, CD, CE, CF, CG} = 7'b0110001; //C
      5'b01101: {CA, CB, CC, CD, CE, CF, CG} = 7'b1000010; //d
      5'b01110: {CA, CB, CC, CD, CE, CF, CG} = 7'b0110000; //E
      5'b01111: {CA, CB, CC, CD, CE, CF, CG} = 7'b0111000; //F

      ////////////////////////////////////////////////////
      //                MY ENCODINGS                    //
      ////////////////////////////////////////////////////

      5'b10000: {CA, CB, CC, CD, CE, CF, CG} = 7'b1101000; //h 
      5'b10001: {CA, CB, CC, CD, CE, CF, CG} = 7'b1111010; //r
      5'b10010: {CA, CB, CC, CD, CE, CF, CG} = 7'b1110000; //t
      5'b10011: {CA, CB, CC, CD, CE, CF, CG} = 7'b1100010; //o
      5'b10100: {CA, CB, CC, CD, CE, CF, CG} = 7'b1111110; //-
      5'b10101: {CA, CB, CC, CD, CE, CF, CG} = 7'b1010101; //(emoji)
      default:  {CA, CB, CC, CD, CE, CF, CG} = 7'b1111111; //space
    endcase   
  end
endmodule