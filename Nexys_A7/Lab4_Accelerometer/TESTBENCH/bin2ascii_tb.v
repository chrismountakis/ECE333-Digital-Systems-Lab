`timescale 1ns/1ns

module bin2ascii_tb;
  
  reg  [13:0] bin_xyz;
  reg  [18:0] bin_t;
	wire [3:0] ascii_XYZ1, ascii_XYZ2, ascii_XYZ3, ascii_XYZ4;
	wire [3:0] ascii_T1, ascii_T2, ascii_T3, ascii_T4, ascii_T5, ascii_T6;

	bin2ascii_XYZ XYZ(bin_xyz, ascii_XYZ1, ascii_XYZ2, ascii_XYZ3, ascii_XYZ4);
	bin2ascii_T     T(bin_t, ascii_T1, ascii_T2, ascii_T3, ascii_T4, ascii_T5, ascii_T6);

  

  initial begin
    bin_xyz = 13'd1234;
    bin_t = 19'd123456;

		#1000
	
		bin_xyz = 13'd7676;
    bin_t = 19'd312312;

		#1000000;
  end
endmodule