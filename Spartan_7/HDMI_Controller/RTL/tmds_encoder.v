module tmds_encoder(
    input clk_in,
    input rst_in,
    input [7:0] data_in,
    input [1:0] control_in,
    input ve_in, // video data enable
    output reg [9:0] tmds_out
);

	// Range: -16 to +15 (Satisfies the -10 to +10 requirement)
	// MSB is the Sign Bit
	reg signed [4:0] tally;

  wire [8:0] q_m;
	wire [3:0] ones_q_m, zeros_q_m;

	wire signed [4:0] balance_zeros_minus_ones;
  wire signed [4:0] balance_ones_minus_zeros;

	
	assign ones_q_m =	q_m[0] + q_m[1] + q_m[2] + q_m[3] +
                		q_m[4] + q_m[5] + q_m[6] + q_m[7];
  
  assign zeros_q_m = 8 - ones_q_m;

	assign balance_zeros_minus_ones = zeros_q_m - ones_q_m;
  assign balance_ones_minus_zeros = ones_q_m - zeros_q_m;
	
	tm_choice tm_choice_inst (
		.data_in(data_in),
		.q_m(q_m)
	);

	always @(posedge clk_in) begin
		if (rst_in) begin
				tally       <= 5'd0;
				tmds_out    <= 10'd0;
		end 
		else begin		
			// --- BLANKING INTERVAL ---
			if (ve_in == 1'b0) begin
					tally <= 5'd0; 
					case (control_in) 
							2'b00: tmds_out <= 10'b1101010100;
							2'b01: tmds_out <= 10'b0010101011;
							2'b10: tmds_out <= 10'b0101010100;
							2'b11: tmds_out <= 10'b1010101011;
					endcase
			end 
			
			// --- ACTIVE VIDEO DATA ---
			else begin
				if (tally == 0 || ones_q_m == zeros_q_m) begin
						tmds_out[9]   <= ~q_m[8];
						tmds_out[8]   <= q_m[8];
						tmds_out[7:0] <= (q_m[8]) ? q_m[7:0] : ~q_m[7:0];

						if (q_m[8] == 0)
							tally <= tally + balance_zeros_minus_ones;
						else
							tally <= tally + balance_ones_minus_zeros;
				end 
					
				else begin
					// correction case (Invert to correct)
					if ((tally > 0 && ones_q_m > zeros_q_m) || (tally < 0 && zeros_q_m > ones_q_m)) begin
							tmds_out[9]   <= 1'b1;
							tmds_out[8]   <= q_m[8];
							tmds_out[7:0] <= ~q_m[7:0];
							
							// 2*q_m[8] + (zeros_q_m - ones_q_m)
							tally <= tally + (q_m[8] << 1) + balance_zeros_minus_ones;
					end 
					// auto correction case (Keep as is)
					else begin
							tmds_out[9]   <= 1'b0;
							tmds_out[8]   <= q_m[8];
							tmds_out[7:0] <= q_m[7:0];
							
							// -2*(!q_m[8]) + (ones_q_m - zeros_q_m)

							if (q_m[8] == 0) 
                  tally <= tally - 2 + balance_ones_minus_zeros;
              else
                  tally <= tally + balance_ones_minus_zeros;

							// causes negation problems when tally is signed
							//tally <= tally - ((~q_m[8]) << 1) + balance_ones_minus_zeros; 
					end
				end
			end
		end
  end
endmodule