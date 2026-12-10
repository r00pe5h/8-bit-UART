module uart_rx #(parameter integer OVERSAMPLE=16)
 (input clk,input reset,input tick,input rx,output reg [7:0] data_out,output reg valid,output reg framing_error);
 localparam IDLE=0, START=1, DATA=2, STOP=3;
 reg sync1,sync2; reg [1:0] state; reg [3:0] sub_count; reg [2:0] bit_index; reg [7:0] data;
 always @(posedge clk) begin
  if(reset) begin sync1<=1; sync2<=1; state<=IDLE; sub_count<=0; bit_index<=0; data<=0; data_out<=0; valid<=0; framing_error<=0; end
  else begin
   sync1<=rx; sync2<=sync1; valid<=0; framing_error<=0;
   if(tick) case(state)
    IDLE: if(!sync2) begin state<=START; sub_count<=0; end
    START: if(sub_count==(OVERSAMPLE/2-1)) begin
      sub_count<=0; if(!sync2) begin state<=DATA; bit_index<=0; end else state<=IDLE;
     end else sub_count<=sub_count+1'b1;
    DATA: if(sub_count==OVERSAMPLE-1) begin
      sub_count<=0; data[bit_index]<=sync2;
      if(bit_index==7) state<=STOP; else bit_index<=bit_index+1'b1;
     end else sub_count<=sub_count+1'b1;
    STOP: if(sub_count==OVERSAMPLE-1) begin
      sub_count<=0; state<=IDLE;
      if(sync2) begin data_out<=data; valid<=1; end else framing_error<=1;
     end else sub_count<=sub_count+1'b1;
    default: state<=IDLE;
   endcase
  end
 end
endmodule
