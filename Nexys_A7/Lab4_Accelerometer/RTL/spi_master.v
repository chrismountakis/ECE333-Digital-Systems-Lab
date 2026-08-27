module spi_master(
  input clk, reset,
  input [7:0] instr, addr, write_data, 
  input start, miso,
  output reg mosi, cs, busy,
  output reg [11:0] data_x, data_y, data_z, data_t
);

	parameter [1:0] IDLE = 2'b00,
                  INSTR = 2'b01,
									ADDR = 2'b10,
									RW = 2'b11;

  reg [7:0] shift_reg;
	reg [1:0] clk_counter;
  reg [2:0] bit_cnt, bytes_read;
  reg [1:0] FSM_state, nxtFSM_state;
  reg read_en, rd_ready;
	reg flag;
	reg load_instr, load_addr, load_wr;

	//clk_counter and bit_cnt controller
	always@(posedge clk or posedge reset) begin 
		if(reset) begin
			clk_counter <= 2'b00;   
			bit_cnt <= 3'b0;
		end
		else begin
			clk_counter <= clk_counter + 1'b1;
			if(busy) begin
				if(clk_counter == 2'b10)
					bit_cnt <= bit_cnt - 1'b1;
			end
			else 
				bit_cnt <= 3'b0;
		end
	end

	always@(posedge clk or posedge reset) begin 
		if(reset) 
			shift_reg <= 8'b0;
		else begin
			if(load_instr)     
				shift_reg <= instr;		         
			else if(load_addr)
				shift_reg <= addr;
			else if(~read_en && load_wr)
				shift_reg <= write_data;
			else if(clk_counter == 2'b10 && busy)                   //clk negedge          
				shift_reg <= {shift_reg[6:0], 1'b0}; 
			else if(clk_counter == 2'b00 && busy && read_en) begin  //clk posedge
				shift_reg <= {shift_reg[7:1], miso};
			end
		end
  end

	//stored values controller
	always@(posedge clk or posedge reset) begin 
		if(reset) begin
			bytes_read <= 3'b0;
			rd_ready <= 1'b0;
			flag <= 1'b0;
			data_x <= 12'b0;
			data_y <= 12'b0;
			data_z <= 12'b0;
			data_t <= 12'b0;
		end
		else begin
			if(rd_ready)
				rd_ready <= 1'b0;
			else if(clk_counter == 2'b10 && bit_cnt == 3'b0 && read_en) begin  // clk posedge   
				if(!flag)
					flag <= 1'b1;
				else begin
					bytes_read <= bytes_read + 1'b1;
					case(bytes_read)
						3'b000: data_x[7:0] <= shift_reg;
						3'b001: data_x[11:8] <= shift_reg[3:0];
						3'b010: data_y[7:0] <= shift_reg;
						3'b011: data_y[11:8] <= shift_reg[3:0];
						3'b100: data_z[7:0] <= shift_reg;
						3'b101: data_z[11:8] <= shift_reg[3:0];
						3'b110: data_t[7:0] <= shift_reg;
						3'b111: begin data_t[11:8] <= shift_reg[3:0]; rd_ready <= 1'b1; flag <= 1'b0; end		
					endcase		
				end
			end
		end
	end

	//fsm current state 
  always@(posedge clk or posedge reset) begin
		if(reset) 
			FSM_state <= IDLE;
		else
			FSM_state <= nxtFSM_state;
	end

	//fsm output controller
	always@(FSM_state or start or bit_cnt or clk_counter or shift_reg) begin
    case(FSM_state) 
      IDLE: begin
        if(start && clk_counter == 2'b10) begin  //on next clk -> clk negedge
					cs = 1'b1; 
					mosi = 1'b0;
					busy = 1'b1;  
					load_instr = 1'b1;
					load_addr = 1'b0;
					load_wr = 1'b0;
					read_en = 1'b0; 
          nxtFSM_state = INSTR;
				end
        else begin
					cs = 1'b1; 
					mosi = 1'b0;
					busy = 1'b0;   
					load_instr = 1'b0;
					load_addr = 1'b0;
					load_wr = 1'b0;
					read_en = 1'b0; 
          nxtFSM_state = IDLE;
				end
      end

      INSTR: begin
        if(bit_cnt == 3'b0 && clk_counter == 2'b10) begin
					cs = 1'b0;
					mosi = shift_reg[7]; 
					busy = 1'b1;
					load_instr = 1'b0;
					load_addr = 1'b1;
					load_wr = 1'b0;
					read_en = 1'b0;
          nxtFSM_state = ADDR;
				end
        else begin
					cs = 1'b0;
					mosi = shift_reg[7]; 
					busy = 1'b1;
					load_instr = 1'b0;
					load_addr = 1'b0;
					load_wr = 1'b0;
					read_en = 1'b0;
          nxtFSM_state = INSTR;
				end
      end

			ADDR: begin
        if(bit_cnt == 3'b0 && clk_counter == 2'b10) begin  
					cs = 1'b0;
					mosi = shift_reg[7]; 
					busy = 1'b1;
					load_instr = 1'b0;
					load_addr = 1'b0;
					load_wr = 1'b1;
					read_en = instr[0];
          nxtFSM_state = RW;
				end
        else begin
					cs = 1'b0;
					mosi = shift_reg[7]; 
					busy = 1'b1;
					load_instr = 1'b0;
					load_addr = 1'b0;
					load_wr = 1'b0;
					read_en = 1'b0;
          nxtFSM_state = ADDR;
				end
			end

			RW: begin
        if((bit_cnt == 3'b0 && ~read_en && clk_counter == 2'b10) || (rd_ready)) begin    
					cs = 1'b0;
					mosi = shift_reg[7]; 
					busy = 1'b1;
					load_instr = 1'b0;
					load_addr = 1'b0;
					load_wr = 1'b0;
					read_en = instr[0];    // read: 1, write: 0
          nxtFSM_state = IDLE;
				end
        else begin
					cs = 1'b0;
					mosi = shift_reg[7]; //msb
					busy = 1'b1;
					load_instr = 1'b0;
					load_addr = 1'b0;
					load_wr = 1'b0;
					read_en = instr[0];    // read: 1, write: 0
          nxtFSM_state = RW;
				end
			end
		endcase
	end
endmodule