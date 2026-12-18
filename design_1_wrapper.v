
`timescale 1 ps / 1 ps

module design_1_wrapper
   (UART_RXD_0,
    UART_TXD_0,
    clk_in1_0,
    reset_0);
  input UART_RXD_0;
  output UART_TXD_0;
  input clk_in1_0;
  input reset_0;

  wire UART_RXD_0;
  wire UART_TXD_0;
  wire clk_in1_0;
  wire reset_0;

  design_1 design_1_i
       (.UART_RXD_0(UART_RXD_0),
        .UART_TXD_0(UART_TXD_0),
        .clk_in1_0(clk_in1_0),
        .reset_0(reset_0));
endmodule
