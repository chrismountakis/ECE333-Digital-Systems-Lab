module uart_transmitter(
  input reset, clk,
  input [7:0] Tx_DATA,
  input [2:0] baud_select,
  input Tx_EN, 
  input Tx_WR,
  output reg TxD, 
  output reg Tx_BUSY
);

  wire baud_enable;
  wire Tx_sample_ENABLE;
  reg transmission_enable, data_state, idle_state;
  reg [3:0] sample_counter;
  reg [2:0] bit_index;
  reg [2:0] FSM_state, nxtFSM_state;

  wire sample_enable;

  parameter [2:0] IDLE       = 3'b000,
                  START_BIT  = 3'b001,
                  DATA_BITS  = 3'b010,
                  PARITY_BIT = 3'b011,
                  STOP_BIT   = 3'b100;

  assign baud_enable = Tx_EN;

  baud_controller baud_controller_tx_inst(reset, clk, baud_enable, baud_select, sample_enable);

  always@(posedge clk or posedge reset) begin
    if(reset) begin
      sample_counter <= 4'b0000;
      bit_index <= 3'b000;
    end
    else if(!Tx_EN) begin
      sample_counter <= 4'b0000;
      bit_index <= 3'b000;
    end
    else if(sample_enable) begin
      sample_counter <= sample_counter + 1'b1;
      if(sample_counter == 4'b1111 && data_state)
        bit_index <= bit_index + 1'b1;
    end
  end

  assign Tx_sample_ENABLE = (sample_counter == 4'b1111) && (sample_enable);
  
  always@(posedge clk or posedge reset) begin
    if(reset)
      transmission_enable <= 1'b0;
    else if(idle_state) begin
      if(Tx_WR) 
        transmission_enable <= 1'b1;
    end
    else transmission_enable <= 1'b0;
  end
  
  always@(posedge clk or posedge reset) begin
    if(reset) FSM_state <= IDLE;
    else FSM_state <= nxtFSM_state;
  end

  always@(FSM_state or Tx_sample_ENABLE or transmission_enable or sample_counter or bit_index or Tx_DATA) begin
    case(FSM_state)
      IDLE: begin
        TxD = 1'b1;
        Tx_BUSY = 1'b0; 
        idle_state = 1'b1;   
        data_state = 1'b0;
        if(Tx_sample_ENABLE && transmission_enable) nxtFSM_state = START_BIT;
        else nxtFSM_state = IDLE;  
      end

      START_BIT: begin
        TxD = 1'b0;
        Tx_BUSY = 1'b1;
        idle_state = 1'b0;   
        data_state = 1'b0;
        if(Tx_sample_ENABLE) nxtFSM_state = DATA_BITS;
        else nxtFSM_state = START_BIT;
      end

      DATA_BITS: begin 
        TxD = Tx_DATA[bit_index];
        Tx_BUSY = 1'b1;
        idle_state = 1'b0;   
        data_state = 1'b1;
        if(Tx_sample_ENABLE) begin
          if(bit_index < 3'b111) nxtFSM_state = DATA_BITS;
          else nxtFSM_state = PARITY_BIT;      
        end
        else nxtFSM_state = DATA_BITS;     
      end

      PARITY_BIT: begin
        TxD = ^Tx_DATA;
        Tx_BUSY = 1'b1;
        idle_state = 1'b0;   
        data_state = 1'b0;
        if(Tx_sample_ENABLE) nxtFSM_state = STOP_BIT;
        else nxtFSM_state = PARITY_BIT;
      end

      STOP_BIT: begin
        TxD = 1'b1;
        Tx_BUSY = 1'b1;
        idle_state = 1'b0;   
        data_state = 1'b0;
        if(Tx_sample_ENABLE) nxtFSM_state = IDLE;
        else nxtFSM_state = STOP_BIT;
      end

      default: begin
        TxD = 1'b1;
        Tx_BUSY = 1'b0;
        idle_state = 1'b0;   
        data_state = 1'b0;
        nxtFSM_state = IDLE;
      end
    endcase
  end
endmodule
         