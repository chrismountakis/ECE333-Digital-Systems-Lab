module hsync (
	input clk, 	// clock: 25.175 MHz Pixel Clock for VGA 640x480 @60Hz
	input rst,
	output reg hsync,
	output reg activedraw_h
);

	reg [9:0] counter, max_count;  	//1024 values (max 640)
	reg [1:0] FSMstate, nxt_FSMstate; 

	parameter [1:0] PULSE_WIDTH = 2'b00,
									BACK_PORCH  = 2'b01,
									DISPLAY     = 2'b10,
									FRONT_PORCH = 2'b11;

	parameter [9:0]	PULSE_WIDTH_CYCLES 	= 10'd96;
	parameter [9:0]	BACK_PORCH_CYCLES 	= 10'd48;
	parameter [9:0]	DISPLAY_CYCLES 			= 10'd640; 
	parameter [9:0]	FRONT_PORCH_CYCLES 	= 10'd16;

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
				hsync   			= 1'b0; 		
				activedraw_h	= 1'b0;
				max_count   	= PULSE_WIDTH_CYCLES;
				if(counter == max_count - 1'b1) 
					nxt_FSMstate = BACK_PORCH;
				else
					nxt_FSMstate = PULSE_WIDTH;
			end

			BACK_PORCH: begin
				hsync   			= 1'b1;
				activedraw_h	= 1'b0;
				max_count   	= BACK_PORCH_CYCLES;
				if(counter == max_count - 1)  
					nxt_FSMstate = DISPLAY;
				else
					nxt_FSMstate = BACK_PORCH;
			end

			DISPLAY: begin
				hsync   			= 1'b1;
				activedraw_h 	= 1'b1; 
				max_count   	= DISPLAY_CYCLES;
				if(counter == max_count - 1)  
					nxt_FSMstate = FRONT_PORCH;
				else
					nxt_FSMstate = DISPLAY;
			end

			FRONT_PORCH: begin
				hsync   			= 1'b1;
				activedraw_h	= 1'b0;
				max_count   	= FRONT_PORCH_CYCLES;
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