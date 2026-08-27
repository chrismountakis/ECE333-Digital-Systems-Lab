module vsync(
	input reset, clk,
	output reg VGA_VSYNC, RGB
);

	reg [20:0] counter;  //2,097,152 values
	reg [1:0] FSMstate, nxt_FSMstate;
	reg counter_reset; 

	parameter [1:0] PULSE_WIDTH = 2'b00,
									BACK_PORCH  = 2'b01,
									DISPLAY     = 2'b10,
									FRONT_PORCH = 2'b11;

	// FOR 60Hz and 600x480 resolution:
	//PULSE_WIDTH: 10ns * cycles = 64μs => cycles = 64 * 10^(-6) * 10^8 = 6400
	//BACK_PORCH: 10ns * cycles = 928μs => cycles = 928 * 10^(-6) * 10^8 = 92800
	//DISPLAY: 10ns * cycles = 15.36ms => cycles = 15.36 * 10^(-3) * 10^8 = 1536000
	//FRONT_PORCH: 10ns * cycles = 320μs => cycles = 320 * 10^(-6) * 10^8 = 32000
	parameter [12:0] PULSE_WIDTH_CYCLES = 13'd6400;
	parameter [16:0] BACK_PORCH_CYCLES = 17'd92800;
	parameter [20:0] DISPLAY_CYCLES = 21'd1536000; 
	parameter [14:0] FRONT_PORCH_CYCLES = 15'd32000;

	always@(posedge clk or posedge reset) begin
		if(reset) 
			counter <= 21'b0;
		else if(counter_reset)
			counter <= 21'b1;
		else 
			counter <= counter + 1'b1;
	end

	always@(posedge clk or posedge reset) begin
		if(reset) 
		  FSMstate <= PULSE_WIDTH;
		else 
		  FSMstate <= nxt_FSMstate;
	end

	always@(FSMstate or counter or reset) begin
		case(FSMstate) 
			PULSE_WIDTH: begin
				if(counter == PULSE_WIDTH_CYCLES) begin //6400
					VGA_VSYNC = 1'b1;
					RGB = 1'b0;
					counter_reset = 1'b1;
					nxt_FSMstate = BACK_PORCH;
				end
				else if(reset) begin
					VGA_VSYNC = 1'b0;
					RGB = 1'b0;
					counter_reset = 1'b1;
					nxt_FSMstate = PULSE_WIDTH;
				end
				else begin
					VGA_VSYNC = 1'b0;
					RGB = 1'b0;
					counter_reset = 1'b0;
					nxt_FSMstate = PULSE_WIDTH;
				end
			end

			BACK_PORCH: begin
				if(counter == BACK_PORCH_CYCLES) begin //92800
					VGA_VSYNC = 1'b1; 
					RGB = 1'b1;
					counter_reset = 1'b1;
					nxt_FSMstate = DISPLAY;
				end
				else if(reset) begin
					VGA_VSYNC = 1'b0;
					RGB = 1'b0;
					counter_reset = 1'b1;
					nxt_FSMstate = PULSE_WIDTH;
				end
				else begin
					VGA_VSYNC = 1'b1;
					RGB = 1'b0;
					counter_reset = 1'b0;
					nxt_FSMstate = BACK_PORCH;
				end
			end

			DISPLAY: begin
				if(counter == DISPLAY_CYCLES) begin
					VGA_VSYNC = 1'b1; 
					RGB = 1'b0;
					counter_reset = 1'b1;
					nxt_FSMstate = FRONT_PORCH;
				end
				else if(reset) begin
					VGA_VSYNC = 1'b0;
					RGB = 1'b0;
					counter_reset = 1'b1;
					nxt_FSMstate = PULSE_WIDTH;
				end
				else begin
					VGA_VSYNC = 1'b1;
					RGB = 1'b1;
					counter_reset = 1'b0;
					nxt_FSMstate = DISPLAY;
				end			
			end

			FRONT_PORCH: begin
				if(counter == FRONT_PORCH_CYCLES || reset) begin
					VGA_VSYNC = 1'b0; 
					RGB = 1'b0;
					counter_reset = 1'b1;
					nxt_FSMstate = PULSE_WIDTH;
				end
				else begin
					VGA_VSYNC = 1'b1;
					RGB = 1'b0;
					counter_reset = 1'b0;
					nxt_FSMstate = FRONT_PORCH;
				end
			end
		endcase
	end
endmodule