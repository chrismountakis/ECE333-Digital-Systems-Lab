module address_driver (
	input reset, clk,
	input hsync, vsync,
	input [2:0] color,
	input [1:0] RGB,
	output reg VGA_RED, VGA_GREEN, VGA_BLUE,
	output reg VGA_HSYNC, VGA_VSYNC,
	output reg frame,
	output reg [6:0] HPIXEL, VPIXEL
);

	reg [5:0] frame_counter;
	reg [4:0] addr_count_h;
	reg [2:0] addr_count_v;
                  
	always@(posedge clk) begin
		if(reset) begin
			HPIXEL <= 7'b0;
			VPIXEL <= 7'b0;
			addr_count_h <= 5'b0;
			addr_count_v <= 3'b0;
			frame_counter <= 6'b0;
		end
		else begin
			if(RGB == 2'b11) begin
				addr_count_h <= addr_count_h + 1'b1;
				if(addr_count_h == 5'd19) begin //20 - 1 
					HPIXEL <= HPIXEL + 1'b1;
					addr_count_h <= 5'b0;
					if(HPIXEL == 7'b1111111) 
						addr_count_v <= addr_count_v + 1'b1;
				end
			end
			else if(addr_count_v == 3'd5) begin 
				addr_count_v <= 3'b0;
				if(VPIXEL == 7'd95) begin
					VPIXEL <= 7'b0;
					frame_counter <= frame_counter + 1'b1;
					if(frame_counter == 6'd60) begin
						frame_counter <= 6'b0;
						if(frame)
							frame <= 1'b0;
						else 
							frame <= 1'b1;

					end
				end
				else
					VPIXEL <= VPIXEL + 1'b1;
			end
		end
	end

	always@(posedge clk or posedge reset) begin
		if(reset) begin
		  {VGA_RED, VGA_GREEN, VGA_BLUE} <= 3'b0;
			VGA_VSYNC <= 1'b1;
			VGA_HSYNC <= 1'b1;
		end
		else begin
			VGA_VSYNC <= vsync;
			VGA_HSYNC <= hsync;
			if(RGB == 2'b11)
				{VGA_RED, VGA_GREEN, VGA_BLUE} <= color;
			else
				{VGA_RED, VGA_GREEN, VGA_BLUE} <= 3'b0;
		end
	end
endmodule