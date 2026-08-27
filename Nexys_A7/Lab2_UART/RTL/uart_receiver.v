module uart_receiver(
  input reset, clk,
  input [2:0] baud_select,
  input Rx_EN,
  input RxD,
  output reg [7:0] Rx_DATA,
  output reg Rx_FERROR, // Framing Error //
  output reg Rx_PERROR, // Parity Error //
  output reg Rx_VALID   // Rx_DATA is Valid //
);

  wire baud_enable;
  wire Rx_sample_ENABLE;
  reg RxD_tmp, data_state, flag, valid, framing_error, parity_error;
  reg [7:0] data_buffer;        
  reg [2:0] bit_index;        
  reg [3:0] sample_counter;     
  reg [2:0] FSM_state, nxtFSM_state;               

  parameter [2:0] IDLE       = 3'b000,
                  START_BIT  = 3'b001,
                  DATA_BITS  = 3'b010,
                  PARITY_BIT = 3'b011,
                  STOP_BIT   = 3'b100;
  
  assign baud_enable = Rx_EN;

  baud_controller baud_controller_rx_inst(reset, clk, baud_enable, baud_select, Rx_sample_ENABLE);

  always@(posedge clk or posedge reset) begin
    if(reset) begin
      sample_counter <= 4'b0000;
      bit_index <= 3'b000;
    end
    else if(!Rx_EN) begin
      sample_counter <= 4'b0000;
      bit_index <= 3'b000;
    end
    else if(Rx_sample_ENABLE) begin
      sample_counter <= sample_counter + 1'b1;
      if(sample_counter == 4'b1111 && data_state)
        bit_index <= bit_index + 1'b1;
    end
  end

  //tmp register to keep rxd value for 1/baud_rate
  always@(posedge clk or posedge reset) begin
    if(reset) begin
      RxD_tmp <= 1'b1; //idle         
      flag <= 1'b1;
    end 
    else begin 
      if (sample_counter == 4'b0011 && flag) begin  //RxD_tmp updates at sample_counter == 4'b0011 to account for delays in RxD
        RxD_tmp <= RxD;
        flag <= 1'b0;
      end
      else if (sample_counter != 4'b0011)
        flag <= 1'b1;
    end
  end

  always@(posedge clk or posedge reset) begin
    if(reset) begin
      data_buffer <= 8'b0;
      valid <= 1'b0;
      framing_error <= 1'b0;
      parity_error <= 1'b0;
    end
    else begin
      valid <= Rx_VALID;
      framing_error <= Rx_FERROR;
      parity_error <= Rx_PERROR;
      if(Rx_FERROR || Rx_PERROR)
        data_buffer <= 8'b0;
      if(sample_counter == 4'b0111 && data_state) 
        data_buffer[bit_index] <= RxD;
    end
  end
  
  always@(posedge clk or posedge reset) begin
    if(reset) FSM_state <= IDLE;
    else FSM_state <= nxtFSM_state;
  end

  always @(FSM_state or Rx_sample_ENABLE or sample_counter or bit_index or RxD or data_buffer or valid or framing_error or parity_error) begin
    case(FSM_state)
      IDLE: begin
        Rx_DATA = data_buffer;
        Rx_VALID = valid;
        Rx_FERROR = framing_error;
        Rx_PERROR = parity_error;
        data_state = 1'b0;

        if(!RxD) nxtFSM_state = START_BIT;
        else nxtFSM_state = IDLE;      
      end

      START_BIT: begin    
        Rx_DATA = 8'b0;
        Rx_VALID = 1'b0;
        Rx_PERROR = 1'b0; 
        data_state = 1'b0;

        if((sample_counter == 4'b0100 || sample_counter == 4'b0101 || 
        sample_counter == 4'b0111 || sample_counter == 4'b1000 || 
        sample_counter == 4'b1010 || sample_counter == 4'b1011 || 
        sample_counter == 4'b1101 || sample_counter == 4'b1110) && Rx_sample_ENABLE && RxD != RxD_tmp) 
          Rx_FERROR = 1'b1;
        else        
          Rx_FERROR = 1'b0;

        if(Rx_FERROR) nxtFSM_state = IDLE;
        else if(sample_counter == 4'b1111 && Rx_sample_ENABLE) nxtFSM_state = DATA_BITS;
        else nxtFSM_state = START_BIT;
      end

      DATA_BITS: begin
        Rx_DATA = 8'b0;
        Rx_VALID = 1'b0;
        Rx_PERROR = 1'b0; 
        data_state = 1'b1;

        if((sample_counter == 4'b0100 || sample_counter == 4'b0101 || 
        sample_counter == 4'b0111 || sample_counter == 4'b1000 || 
        sample_counter == 4'b1010 || sample_counter == 4'b1011 || 
        sample_counter == 4'b1101 || sample_counter == 4'b1110) && Rx_sample_ENABLE && RxD != RxD_tmp)
          Rx_FERROR = 1'b1;
        else        
          Rx_FERROR = 1'b0;

        if(Rx_FERROR) nxtFSM_state = IDLE;
        else if(Rx_sample_ENABLE && sample_counter == 4'b1111) begin  
          if(bit_index < 3'b111) nxtFSM_state = DATA_BITS;
          else nxtFSM_state = PARITY_BIT;
        end
        else nxtFSM_state = DATA_BITS;
      end

      PARITY_BIT: begin
        Rx_DATA = 8'b0;
        Rx_VALID = 1'b0;
        data_state = 1'b0;

        if((sample_counter == 4'b0100 || sample_counter == 4'b0101 || 
        sample_counter == 4'b0111 || sample_counter == 4'b1000 || 
        sample_counter == 4'b1010 || sample_counter == 4'b1011 || 
        sample_counter == 4'b1101 || sample_counter == 4'b1110) && Rx_sample_ENABLE && RxD != RxD_tmp)
          Rx_FERROR = 1'b1;
        else        
          Rx_FERROR = 1'b0;
        
        if(Rx_sample_ENABLE && sample_counter == 4'b0111 && RxD != ^data_buffer) Rx_PERROR = 1'b1;
        else Rx_PERROR = 1'b0;

        if(Rx_FERROR || Rx_PERROR) nxtFSM_state = IDLE;
        else begin 
          if(Rx_sample_ENABLE && sample_counter == 4'b1111) nxtFSM_state = STOP_BIT;
          else nxtFSM_state = PARITY_BIT;
        end
      end

      STOP_BIT: begin
        Rx_PERROR = 1'b0;
        data_state = 1'b0;
    
        if((sample_counter == 4'b0100 || sample_counter == 4'b0101 || 
        sample_counter == 4'b0111 || sample_counter == 4'b1000 || 
        sample_counter == 4'b1010 || sample_counter == 4'b1011 || 
        sample_counter == 4'b1101 || sample_counter == 4'b1110) && Rx_sample_ENABLE && RxD != RxD_tmp) 
          Rx_FERROR = 1'b1;
        else        
          Rx_FERROR = 1'b0;

        if(Rx_FERROR) begin
          Rx_VALID = 1'b0;
          Rx_DATA = 8'b0;
          nxtFSM_state = IDLE;
        end
        else begin
          if(Rx_sample_ENABLE && sample_counter == 4'b1111) begin
            Rx_VALID = 1'b1;
            Rx_DATA = data_buffer;
            nxtFSM_state = IDLE;
          end
          else begin
            Rx_VALID = 1'b0;
            Rx_DATA = 8'b0;
            nxtFSM_state = STOP_BIT;
          end
        end
      end
      
      default: begin
        Rx_DATA = 8'b0;
        Rx_VALID = 1'b0;
        Rx_FERROR = 1'b0;
        Rx_PERROR = 1'b0; 
        data_state = 1'b0;
        nxtFSM_state = IDLE;
      end
    endcase   
  end
endmodule