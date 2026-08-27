module accelerometer_controller (
	input clk, reset, busy,  //master clk
	output reg start, sample,
	output reg [7:0] instr, addr, write_data
);
	// 100,000 cycles of 50ns
	// 10,000  cycles of 50ns

	parameter [3:0] RST_SU        = 4'b0000,
                  RST           = 4'b0001,
									WAIT          = 4'b0010,
									PWR_CNTRL_SU  = 4'b0011,
									PWR_CNTRL     = 4'b0100,
									FLTR_CNTRL_SU = 4'b0101,
									FLTR_CNTRL    = 4'b0110,
									SAMPLE_SU     = 4'b0111,
									SAMPLE        = 4'b1000,
									GET_VALS      = 4'b1001,
									WAIT2         = 4'b1010;

	parameter [16:0]  DATA_OUT_DELAY = 17'd100000;
	parameter [13:0]  SOFT_RST_DELAY = 14'd10000;

	reg [3:0] FSM_state, nxtFSM_state;
	reg [1:0] clk_counter;
	reg [17:0] counter;
	reg counter_reset;

  always @(posedge clk or posedge reset) begin
    if(reset)
      counter <= 0;
    else begin
      if(counter_reset)
        counter <= 0; 
      else
        counter <= counter + 1'b1;
		end
  end

	//fsm current state 
  always@(posedge clk or posedge reset) begin
		if(reset) 
			FSM_state <= RST_SU;
		else
			FSM_state <= nxtFSM_state;
	end

	always@(FSM_state or busy or counter) begin
		case(FSM_state)
			RST_SU: begin	
				start = 1'b1;
				sample = 1'b0;
				instr = 8'h0A;
				addr = 8'h1F;
				write_data = 8'h52;
				counter_reset = 1'b1;
				if(busy)  
					nxtFSM_state = RST;
				else 
					nxtFSM_state = RST_SU;
			end

			RST: begin
				start = 1'b0;
				sample = 1'b0;
				instr = 8'h0A;
				addr = 8'h1F;
				write_data = 8'h52;
				counter_reset = 1'b1;
				if(~busy) 
					nxtFSM_state = WAIT;
				else 
					nxtFSM_state = RST;
			end

			WAIT: begin
				start = 1'b0;   
				sample = 1'b0; 
				instr = 8'h0A;        //dc
				addr = 8'h1F;         //dc
				write_data = 8'h52;   //dc
				counter_reset = 1'b0;
				if(counter == SOFT_RST_DELAY)
					nxtFSM_state = PWR_CNTRL_SU;
				else
					nxtFSM_state = WAIT;
			end

			PWR_CNTRL_SU: begin
				start = 1'b1;
				sample = 1'b0;
				instr = 8'h0A;
				addr = 8'h2D;
				write_data = 8'h02;       // 7: reserved | 6: 0 (ext_clk) | [5:4]: 00 low_noise: normal | 3: 0 wakeup | 2: 0 autosleep | [1:0]: 10 Measurement mode
				counter_reset = 1'b1;
				if(busy)  
					nxtFSM_state = PWR_CNTRL;
				else 
					nxtFSM_state = PWR_CNTRL_SU;
			end

			PWR_CNTRL: begin
				start = 1'b0;
				sample = 1'b0;
				instr = 8'h0A;
				addr = 8'h2D;
				write_data = 8'h02;       // 7: reserved | 6: 0 (ext_clk) | [5:4]: 00 low_noise: normal | 3: 0 wakeup | 2: 0 autosleep | [1:0]: 10 Measurement mode
				counter_reset = 1'b1;
				if(~busy)  
					nxtFSM_state = FLTR_CNTRL_SU;
				else 
					nxtFSM_state = PWR_CNTRL;
			end

			FLTR_CNTRL_SU: begin
				start = 1'b1;
				sample = 1'b0;
				instr = 8'h0A;
				addr = 8'h2C;
				write_data = 8'h94;    // [7:6]: 10 (RANGE +-8g) | 5: 0 RESERVED | 4: 1 (HALF_BW: 1/4) | 3: 0 (EXT_SAMPLE) | [2:0]: 100 (ODR 200Hz)
				counter_reset = 1'b1;
				if(busy)  
					nxtFSM_state = FLTR_CNTRL;
				else 
					nxtFSM_state = FLTR_CNTRL_SU;
			end

			FLTR_CNTRL: begin
				start = 1'b0;
				sample = 1'b0;
				instr = 8'h0A;
				addr = 8'h2C;
				write_data = 8'h94;    // [7:6]: 00 (RANGE +-8g) | 5: 0 RESERVED | 4: 1 (HALF_BW: 1/4) | 3: 0 (EXT_SAMPLE) | [2:0]: 100 (ODR 200Hz)
				counter_reset = 1'b1;
				if(~busy)  
					nxtFSM_state = SAMPLE_SU;
				else 
					nxtFSM_state = FLTR_CNTRL;
			end

			SAMPLE_SU: begin
				start = 1'b1;
				sample = 1'b0;
				instr = 8'h0B;
				addr = 8'h0E;
				write_data = 8'h00; //dc    
				counter_reset = 1'b1;
				if(busy)  
					nxtFSM_state = SAMPLE;
				else 
					nxtFSM_state = SAMPLE_SU;
			end

			SAMPLE: begin
				start = 1'b0;
				sample = 1'b0;
				instr = 8'h0B;
				addr = 8'h0E;
				write_data = 8'h00; //dc    
				counter_reset = 1'b1;
				if(~busy)  
					nxtFSM_state = GET_VALS;
				else 
					nxtFSM_state = SAMPLE;
			end

			GET_VALS: begin
				start = 1'b0;  
				sample = 1'b1;
				instr = 8'h00;        //dc
				addr = 8'h00;         //dc
				write_data = 8'h00;   //dc
				counter_reset = 1'b1;
				nxtFSM_state = WAIT2;
			end

			WAIT2: begin
				start = 1'b0;  
				sample = 1'b0;
				instr = 8'h0B;        //dc
				addr = 8'h0E;         //dc
				write_data = 8'h00;   //dc
				counter_reset = 1'b0;
				if(counter == DATA_OUT_DELAY)
					nxtFSM_state = SAMPLE_SU;
				else
					nxtFSM_state = WAIT2;
			end

			default: begin
				start = 1'b0;
				sample = 1'b0;
				instr = 8'h0A;
				addr = 8'h1F;
				write_data = 8'h52;
				counter_reset = 1'b1;
				nxtFSM_state = RST_SU;
			end
		endcase	
	end
endmodule