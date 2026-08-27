module vsync (
	input clk, 	// clock: 25.175 MHz Pixel Clock for VGA 640x480 @60Hz
	input rst,
	output reg vsync,
	output reg activedraw_v
);

	reg [18:0] counter, max_count; 	//524288 values (max 384000)
	reg [1:0] FSMstate, nxt_FSMstate; 

	parameter [1:0] PULSE_WIDTH = 2'b00,
									BACK_PORCH  = 2'b01,
									DISPLAY     = 2'b10,
									FRONT_PORCH = 2'b11;

	parameter [18:0] PULSE_WIDTH_CYCLES 	= 19'd1600;				//  2  * 800 = 1600
	parameter [18:0] BACK_PORCH_CYCLES 		= 19'd26400;    	// 33  * 800 = 26400
	parameter [18:0] DISPLAY_CYCLES 			= 19'd384000; 		// 480 * 800 = 384000
	parameter [18:0] FRONT_PORCH_CYCLES 	= 19'd8000;				// 10  * 800 = 8000 

	// state transition
	always@(posedge clk or posedge rst) begin
		if(rst) 
		  FSMstate <= PULSE_WIDTH;
		else 
		  FSMstate <= nxt_FSMstate;
	end

	// combinational logic (next state and output logic)
	always@(FSMstate or counter) begin
		case(FSMstate) 
			PULSE_WIDTH: begin
				vsync   			= 1'b0; 		
				activedraw_v 	= 1'b0;
				max_count   	= PULSE_WIDTH_CYCLES;
				if(counter == max_count - 1'b1) 
					nxt_FSMstate = BACK_PORCH;
				else
					nxt_FSMstate = PULSE_WIDTH;
			end

			BACK_PORCH: begin
				vsync  				= 1'b1;
				activedraw_v	= 1'b0;
				max_count   	= BACK_PORCH_CYCLES;
				if(counter == max_count - 1)  
					nxt_FSMstate = DISPLAY;
				else
					nxt_FSMstate = BACK_PORCH;
			end

			DISPLAY: begin
				vsync   = 1'b1;
				activedraw_v 				= 1'b1; 
				max_count   = DISPLAY_CYCLES;
				if(counter == max_count - 1)  
					nxt_FSMstate = FRONT_PORCH;
				else
					nxt_FSMstate = DISPLAY;
			end

			FRONT_PORCH: begin
				vsync   = 1'b1;
				activedraw_v					= 1'b0;
				max_count   = FRONT_PORCH_CYCLES;
				if(counter == max_count - 1)  
					nxt_FSMstate = PULSE_WIDTH;
				else
					nxt_FSMstate = FRONT_PORCH;
			end
		endcase
	end

	// counter logic
	always @(posedge clk or posedge rst) begin
		if (rst) 
			counter <= 0;
		else begin
			if (counter == max_count - 1'b1)
					counter <= 0;
			else
					counter <= counter + 1'b1;
		end
	end
endmodule