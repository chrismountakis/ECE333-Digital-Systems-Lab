module bin2ascii_T (
  input [18:0] bin,   
	output reg [7:0] ascii1, ascii2, ascii3, ascii4, ascii5, ascii6 
);
 
	reg [23:0] bcd;
	reg [4:0] i;              

	always @(bin) begin
		bcd = 24'b0;                 
		for (i = 0; i < 19; i = i + 1'b1) begin
			bcd = {bcd[22:0], bin[18-i]};
			if (i < 18 && bcd[3:0] > 4)   
				bcd[3:0] = bcd[3:0] + 3;
			if (i < 18 && bcd[7:4] > 4)   
				bcd[7:4] = bcd[7:4] + 3;
			if (i < 18 && bcd[11:8] > 4)  
				bcd[11:8] = bcd[11:8] + 3;
			if (i < 18 && bcd[15:12] > 4)  
				bcd[15:12] = bcd[15:12] + 3;
			if (i < 18 && bcd[19:16] > 4)  
				bcd[19:16] = bcd[19:16] + 3;
			if (i < 18 && bcd[23:20] > 4)  
				bcd[23:20] = bcd[23:20] + 3;
		end

		ascii1 = bcd[23:20] + 6'h30;
		ascii2 = bcd[19:16] + 6'h30;
		ascii3 = bcd[15:12] + 6'h30;
		ascii4 = bcd[11:8]  + 6'h30;
		ascii5 = bcd[7:4]   + 6'h30;
		ascii6 = bcd[3:0]   + 6'h30;
	end
endmodule