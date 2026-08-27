module mean_values(
  input clk, reset, sample,
  input signed [11:0] data_x, data_y, data_z, data_t,
  output reg is_negative_X, is_negative_Y, is_negative_Z, is_negative_T,
  output reg [12:0] mean_data_x, mean_data_y, mean_data_z,
  output reg [18:0] mean_data_t 
);
// 18 bits since max pos number is 
//2^11*65 = 133120 < 2^18 = 262144 so num[18] = sign 

	reg signed [18:0] sum_data_x, sum_data_y, sum_data_z, sum_data_t;
	reg signed [11:0] mean_data_temp_x, mean_data_temp_y, mean_data_temp_z, mean_data_temp_t;
	reg [6:0] sample_counter;
	reg data_ready;

	always@(posedge clk or posedge reset) begin
		if(reset) begin
			sum_data_x <= 19'b0;
			sum_data_y <= 19'b0;
			sum_data_z <= 19'b0;
			sum_data_t <= 19'b0;
			mean_data_temp_x <= 12'b0;		
			mean_data_temp_y <= 12'b0;
			mean_data_temp_z <= 12'b0;
			mean_data_temp_t <= 12'b0;
			mean_data_x <= 13'b0;		
			mean_data_y <= 13'b0;
			mean_data_z <= 13'b0;
			mean_data_t <= 19'b0;
			is_negative_X <= 1'b0;
			is_negative_Y <= 1'b0;
			is_negative_Z <= 1'b0;
			is_negative_T <= 1'b0;
			sample_counter <= 7'b0;
			data_ready <= 1'b0;
		end
		else begin
			if(sample) begin	
				sample_counter <= sample_counter + 1'b1;	

				if(data_ready) begin
					data_ready <= 1'b0;

					if(mean_data_temp_x[11] == 1'b1) begin     //negative num 
						mean_data_x <= ( ~( (mean_data_temp_x << 2) + 2) + 1 );
						is_negative_X <= 1'b1;
					end
					else begin
						mean_data_x <= ( mean_data_temp_x << 2 ) + 2;
						is_negative_X <= 1'b0;
					end	

					if(mean_data_temp_y[11] == 1'b1) begin    //negative num 
						mean_data_y <= ( ~( (mean_data_temp_y << 2) + 2) + 1);
						is_negative_Y <= 1'b1;
					end
					else begin
						mean_data_y <= ( mean_data_temp_y << 2 ) + 2;
						is_negative_Y <= 1'b0;
					end

					if(mean_data_temp_z[11] == 1'b1) begin    //negative num 
						mean_data_z <= ( ~( (mean_data_temp_z << 2) + 2) + 1);
						is_negative_Z <= 1'b1;
					end
					else begin
						mean_data_z <= ( mean_data_temp_z << 2 ) + 2;
						is_negative_Z <= 1'b0;
					end

					if(mean_data_temp_t[11] == 1'b1) begin     //negative num 
						mean_data_t <=  ~( mean_data_temp_t * 65 ) + 1;
						is_negative_T <= 1'b1;
					end
					else begin
						mean_data_t <= mean_data_temp_t * 65; // >> 6 + eauto tou 
						is_negative_T <= 1'b0;
					end
				end	

				if(sample_counter == 7'b1111111) begin
					data_ready <= 1'b1;

					mean_data_temp_x <= (sum_data_x + data_x) >>> 7;
					mean_data_temp_y <= (sum_data_y + data_y) >>> 7;
					mean_data_temp_z <= (sum_data_z + data_z) >>> 7;
					mean_data_temp_t <= (sum_data_t + data_t) >>> 7;
		
					sum_data_x <= 19'b0;
					sum_data_y <= 19'b0;
					sum_data_z <= 19'b0;
					sum_data_t <= 19'b0;
				end
				else begin
					sum_data_x <= sum_data_x + data_x;
					sum_data_y <= sum_data_y + data_y;
					sum_data_z <= sum_data_z + data_z;
					sum_data_t <= sum_data_t + data_t;
				end
			end	
		end
	end
endmodule