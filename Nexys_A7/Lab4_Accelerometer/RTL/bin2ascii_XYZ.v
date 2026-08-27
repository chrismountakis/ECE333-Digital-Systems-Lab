module bin2ascii_XYZ (
	input [12:0] bin,   
	output reg [7:0] ascii1, ascii2, ascii3, ascii4  
);

	reg [15:0] bcd;
	reg [3:0] i;              

	always @(bin) begin
		bcd = 16'b0;                 
		for (i = 0; i < 13; i = i + 1'b1) begin
			bcd = {bcd[14:0], bin[12-i]};
			if (i < 12 && bcd[3:0] > 4)   
				bcd[3:0] = bcd[3:0] + 3;
			if (i < 12 && bcd[7:4] > 4)   
				bcd[7:4] = bcd[7:4] + 3;
			if (i < 12 && bcd[11:8] > 4)  
				bcd[11:8] = bcd[11:8] + 3;
			if (i < 12 && bcd[15:12] > 4)  
				bcd[15:12] = bcd[15:12] + 3;
		end

		ascii1 = bcd[15:12] + 6'h30;
		ascii2 = bcd[11:8]  + 6'h30;
		ascii3 = bcd[7:4]   + 6'h30;
		ascii4 = bcd[3:0]   + 6'h30;
	end
endmodule