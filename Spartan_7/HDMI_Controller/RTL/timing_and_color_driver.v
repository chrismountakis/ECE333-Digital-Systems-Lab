module timing_and_color_driver (
	input clk,   				// 25.175 MHz Pixel Clock for VGA 640x480 @60Hz
	input rst,
	output activedraw,
	output hsync,
	output vsync,
	output [2:0] rgb     
);

	parameter FRAMES_PER_SWAP = 60;  // Swap frame every 60 frames (1 second @60Hz)

	wire activedraw_h, activedraw_v;
	wire [13:0] address; 

	reg [6:0] hcount; 			// VRAM LSB'S (0-127)
	reg [6:0] vcount; 			// VRAM MSB'S (0-95)
	
	reg frame;              // frame selector (0 or 1) 
	reg [5:0] frame_cnt;    // Frame counter (0-59) (1s between swaps)

	reg [2:0] scale_x;  
  reg [2:0] scale_y;   
  reg prev_activedraw_h; 	// Edge Detector for line  end
	reg prev_activedraw_v;  // Edge detector for frame end
	
	assign activedraw = activedraw_h & activedraw_v;
	assign address = {vcount, hcount};

	hsync hsync_inst (
		.clk(clk),
		.rst(rst),
		.hsync(hsync),
		.activedraw_h(activedraw_h)
	);

	vsync vsync_inst (
		.clk(clk),
		.rst(rst),
		.vsync(vsync),
		.activedraw_v(activedraw_v)
	);

	vram vram_inst (
		.clk(clk),
		.rst(rst),
		.addr(address),
		.frame(frame),
		.color(rgb)
	);

  // Scaling Logic
	always @(posedge clk) begin
    if (rst) begin
			hcount <= 0;
			vcount <= 0;
			scale_x <= 0;
			scale_y <= 0;
			prev_activedraw_h <= 0;

			// frame change signals
			prev_activedraw_v <= 0;  
			frame <= 0;            
			frame_cnt <= 0;          
    end 
		else begin
			prev_activedraw_h <= activedraw_h;
			prev_activedraw_v <= activedraw_v;
			
			// horizontal upscale logic
			if (activedraw_h) begin
				if (scale_x == 4) begin
					scale_x <= 0;  
					hcount <= hcount + 1;
				end 
				else begin
					scale_x <= scale_x + 1;
				end
			end 
			else begin
				scale_x <= 0;
				hcount <= 0;
			end

			// Vertical scaling logic
			if (activedraw_v) begin
				if (prev_activedraw_h && !activedraw_h) begin	// end of line detected
					if (scale_y == 4) begin
						scale_y <= 0;
						if (vcount < 95) vcount <= vcount + 1;
					end 
					else begin
						scale_y <= scale_y + 1;
					end		
				end
			end 
			else begin 
				// end of frame detected
				if (prev_activedraw_v && !activedraw_v) begin // end of frame detected
					if (frame_cnt == FRAMES_PER_SWAP - 1) begin
						frame_cnt <= 0;
						frame <= ~frame;  // Change image
					end
					else begin
						frame_cnt <= frame_cnt + 1;
					end
				end

				scale_y <= 0;
				vcount <= 0;
			end
    end
  end
endmodule
