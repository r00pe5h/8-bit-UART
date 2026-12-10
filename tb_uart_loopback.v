`timescale 1ns/1ps
module tb_uart_loopback;
 reg clk=0,reset=1,btn=0; wire tx; wire [7:0] led;
 always #5 clk=~clk;
 uart_top #(.CLK_HZ(1000000),.BAUD(10000),.DEBOUNCE_COUNT(3)) dut(.clk(clk),.reset(reset),.btnC(btn),.uart_rx_pin(tx),.uart_tx_pin(tx),.led(led));
 initial begin
  repeat(4) @(posedge clk); #1 reset=0;
  repeat(8) @(posedge clk); #1 btn=1;
  repeat(10) @(posedge clk); #1 btn=0;
  repeat(3000) @(posedge clk); #1;
  if(led!==8'h42) $display("Check expected loopback 0x42; received 0x%02x",led);
  else $display("PASS: received 0x%02x",led);
  $finish;
 end
endmodule
