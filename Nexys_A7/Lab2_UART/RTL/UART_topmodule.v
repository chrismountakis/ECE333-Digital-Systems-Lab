module UART_topmodule(
	input reset, clk,
	input [2:0] baud_select,
	output an7, an6, an5, an4, an3, an2, an1, an0,
	output a, b, c, d, e, f, g, dp
);

	reg Tx_EN, Rx_EN, Tx_WR;
	reg [7:0] DATA [0:3];
	reg [31:0] LEDdriverDATA; 
	reg [1:0] index;

	wire Tx_BUSY, Rx_FERROR, Rx_PERROR, Rx_VALID;

	reg [1:0] FSM_state, nxtFSM_state;
	reg [7:0] Tx_DATA;
	reg enable;

	wire reset_sync;
	wire [7:0] Rx_DATA;

	parameter [1:0] READY        = 2'b00,
									WAITING      = 2'b01,
			      			TRANSMITTING = 2'b10;

	//reset synchronizer & debouncer
	sync_debounce reset_deb(
		clk, reset,
		reset_sync
	);

	uart UART(
		reset_sync, clk, 
		baud_select,
		Tx_DATA,
		Tx_EN, Rx_EN, Tx_WR,
		Tx_BUSY, Rx_FERROR, Rx_PERROR, Rx_VALID,
		Rx_DATA
	);

	UART_LEDdriver LEDdriver(
		reset_sync, clk,
	  LEDdriverDATA,
    an7, an6, an5, an4, an3, an2, an1, an0,
    a, b, c, d, e, f, g, dp
	);

	always@(posedge clk or posedge reset_sync) begin
		if(reset_sync) FSM_state <= READY;
		else FSM_state <= nxtFSM_state;	
	end

	always@(FSM_state or Tx_BUSY or Rx_VALID or index) begin
		case(FSM_state) 
			READY: begin 
				Tx_DATA = DATA[index];
				if(!Tx_BUSY) begin
					Tx_WR = 1'b1;
					enable = 1'b1;
					nxtFSM_state = WAITING;
				end
				else begin
					Tx_WR = 1'b0;
					enable = 1'b0;
					nxtFSM_state = READY;
				end
			end

			WAITING: begin
				Tx_DATA = DATA[index];
				Tx_WR = 1'b0;
				enable = 1'b0;
				if(!Tx_BUSY) nxtFSM_state = WAITING;
				else nxtFSM_state = TRANSMITTING;
			end

			TRANSMITTING: begin
				enable = 1'b0;
				Tx_DATA = DATA[index];
				Tx_WR = 1'b0;

				if(Rx_VALID || Rx_FERROR || Rx_PERROR) 
					nxtFSM_state = READY;
				else 
					nxtFSM_state = TRANSMITTING;
			end

			default: begin
				Tx_DATA = 1'b0;
				Tx_WR = 1'b0;
				enable = 1'b0;
				nxtFSM_state = READY;
			end
		endcase
	end

	always@(posedge clk or posedge reset_sync) begin
		if(reset_sync) begin
			Tx_EN <= 1'b1;
			Rx_EN <= 1'b1;
			DATA[0] <= 8'b10101010;
			DATA[1] <= 8'b01010101;
			DATA[2] <= 8'b11001100;
			DATA[3] <= 8'b10001001;
			LEDdriverDATA <= 32'b0;
			index <= 2'b11; 
		end
		else if(enable) begin
			index <= index + 1'b1;
			case(index)
				2'b00: LEDdriverDATA[31:24] = Rx_DATA;
				2'b01: LEDdriverDATA[23:16] = Rx_DATA;
				2'b10: LEDdriverDATA[15:8]  = Rx_DATA;
				2'b11: LEDdriverDATA[7:0]   = Rx_DATA;
			endcase
		end
	end
endmodule