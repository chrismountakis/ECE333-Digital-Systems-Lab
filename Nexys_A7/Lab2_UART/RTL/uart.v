module uart(
  input reset, clk, 
  input [2:0] baud_select,
  input [7:0] Tx_DATA,
  input Tx_EN, Rx_EN, Tx_WR,
  output Tx_BUSY, Rx_FERROR, Rx_PERROR, Rx_VALID,
  output [7:0] Rx_DATA
);

	wire TxD;

	uart_transmitter uart_tx_inst(
		reset,
		clk,
		Tx_DATA,
		baud_select,
		Tx_EN,
		Tx_WR,
		TxD,
		Tx_BUSY
	);

	uart_receiver uart_rx_inst(
		reset,
		clk,
		baud_select,
		Rx_EN,
		TxD,
		Rx_DATA,
		Rx_FERROR,
		Rx_PERROR,
		Rx_VALID
  );
endmodule