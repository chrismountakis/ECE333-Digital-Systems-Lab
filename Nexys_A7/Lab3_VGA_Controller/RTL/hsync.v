module hsync(
	input reset, clk,
	output reg VGA_HSYNC, RGB
);

	reg [11:0] counter;  //4096 values
	reg [1:0] FSMstate, nxt_FSMstate; 
	reg counter_reset;

	parameter [1:0] PULSE_WIDTH = 2'b00,
									BACK_PORCH  = 2'b01,
									DISPLAY     = 2'b10,
									FRONT_PORCH = 2'b11;

	// FOR 60Hz and 600x480 resolution:
	//PULSE_WIDTH: 10ns * cycles = 3.84μs => cycles = 3.84 * 10^(-6) * 10^8 = 384
	//BACK_PORCH: 10ns * cycles = 1.92μs => cycles = 1.92 * 10^(-6) * 10^8 = 192
	//DISPLAY: 10ns * cycles = 25.6μs => cycles = 25.6 * 10^(-6) * 10^8 = 2560
	//FRONT_PORCH: 10ns * cycles = 0.64μs => cycles = 0.64 * 10^(-6) * 10^8 = 64
	parameter [8:0]  PULSE_WIDTH_CYCLES = 9'd384;
	parameter [7:0]  BACK_PORCH_CYCLES = 8'd192;
	parameter [11:0] DISPLAY_CYCLES = 12'd2560; 
	parameter [6:0]  FRONT_PORCH_CYCLES = 7'd64;

	always@(posedge clk or posedge reset) begin
		if(reset) 
			counter <= 12'b0;
		else if(counter_reset)
			counter <= 12'b1;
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
				if(counter == PULSE_WIDTH_CYCLES) begin  //384 
					VGA_HSYNC = 1'b1;
					RGB = 1'b0;
					counter_reset = 1'b1;
					nxt_FSMstate = BACK_PORCH;
				end
				else if(reset) begin
					VGA_HSYNC = 1'b0;
					RGB = 1'b0;
					counter_reset = 1'b1;
					nxt_FSMstate = PULSE_WIDTH;
				end
				else begin
					VGA_HSYNC = 1'b0;
					RGB = 1'b0;
					counter_reset = 1'b0;
					nxt_FSMstate = PULSE_WIDTH;
				end
			end

			BACK_PORCH: begin
				if(counter == BACK_PORCH_CYCLES) begin //192
					VGA_HSYNC = 1'b1; 
					RGB = 1'b1;
					counter_reset = 1'b1;
					nxt_FSMstate = DISPLAY;
				end
				else if(reset) begin
					VGA_HSYNC = 1'b0;
					RGB = 1'b0;
					counter_reset = 1'b1;
					nxt_FSMstate = PULSE_WIDTH;
				end
				else begin
					VGA_HSYNC = 1'b1;
					RGB = 1'b0;
					counter_reset = 1'b0;
					nxt_FSMstate = BACK_PORCH;
				end
			end

			DISPLAY: begin
				if(counter == DISPLAY_CYCLES) begin //2560
					VGA_HSYNC = 1'b1; 
					RGB = 1'b0;
					counter_reset = 1'b1;
					nxt_FSMstate = FRONT_PORCH;
				end
				else if(reset) begin
					VGA_HSYNC = 1'b0;
					RGB = 1'b0;
					counter_reset = 1'b1;
					nxt_FSMstate = PULSE_WIDTH;
				end
				else begin
					VGA_HSYNC = 1'b1;
					RGB = 1'b1;
					counter_reset = 1'b0;
					nxt_FSMstate = DISPLAY;
				end			
			end

			FRONT_PORCH: begin
				if(counter == FRONT_PORCH_CYCLES || reset) begin //64
					VGA_HSYNC = 1'b0; 
					RGB = 1'b0;
					counter_reset = 1'b1;
					nxt_FSMstate = PULSE_WIDTH;
				end
				else begin
					VGA_HSYNC = 1'b1;
					RGB = 1'b0;
					counter_reset = 1'b0;
					nxt_FSMstate = FRONT_PORCH;
				end
			end
		endcase
	end
endmodule