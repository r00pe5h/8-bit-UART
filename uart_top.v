module uart_top #(parameter integer CLK_HZ=100000000, BAUD=115200, DEBOUNCE_COUNT=1000000)
 (input clk,input reset,input btnC,input uart_rx_pin,output uart_tx_pin,output reg [7:0] led);
 wire tick,button; wire [7:0] received; wire rx_valid,framing_error; wire tx_busy,tx_done;
 reg start_tx; reg [7:0] tx_data;
 baud_tick_gen #(.CLK_HZ(CLK_HZ),.BAUD(BAUD),.OVERSAMPLE(16)) baud(.clk(clk),.reset(reset),.tick(tick));
 debouncer #(.COUNT_MAX(DEBOUNCE_COUNT)) db(.clk(clk),.reset(reset),.noisy(btnC),.clean(button));
 uart_tx #(.OVERSAMPLE(16)) tx(.clk(clk),.reset(reset),.tick(tick),.start(start_tx),.data_in(tx_data),.tx(uart_tx_pin),.busy(tx_busy),.done(tx_done));
 uart_rx #(.OVERSAMPLE(16)) rx(.clk(clk),.reset(reset),.tick(tick),.rx(uart_rx_pin),.data_out(received),.valid(rx_valid),.framing_error(framing_error));
 reg button_d;
 always @(posedge clk) begin
  if(reset) begin button_d<=0; start_tx<=0; tx_data<=8'h41; led<=0; end
  else begin
   button_d<=button; start_tx<=0;
   if(button && !button_d && !tx_busy) begin start_tx<=1; tx_data<=tx_data+1'b1; end
   if(rx_valid) led<=received;
  end
 end
endmodule
