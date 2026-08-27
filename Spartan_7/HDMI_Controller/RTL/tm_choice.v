module tm_choice (
	input [7:0] data_in,
	output reg [8:0] q_m
);

	wire [3:0] ones_data_in;
	integer i; 
	
	assign ones_data_in = data_in[0] + data_in[1] + data_in[2] + data_in[3] +
												data_in[4] + data_in[5] + data_in[6] + data_in[7];

	always @(data_in or ones_data_in) begin
		q_m[0] = data_in[0];   

		if ((ones_data_in > 4) || ((ones_data_in == 4) && (data_in[0] == 0))) begin   
			for (i = 1; i < 8; i = i + 1) begin
					q_m[i] = q_m[i-1] ~^ data_in[i]; // XNOR
			end

			q_m[8] = 1'b0; // XNOR flag
		end else begin      
			for (i = 1; i < 8; i = i + 1) begin
					q_m[i] = q_m[i-1] ^ data_in[i];  // XOR
			end
			
			q_m[8] = 1'b1; // XOR flag
		end
	end
endmodule