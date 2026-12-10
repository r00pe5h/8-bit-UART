module uart_tx #(parameter integer OVERSAMPLE=16)
 (input clk,input reset,input tick,input start,input [7:0] data_in,output reg tx,output reg busy,output reg done);
 localparam IDLE=0, START=1, DATA=2, STOP=3;
 reg [1:0] state; reg [3:0] sub_count; reg [2:0] bit_index; reg [7:0] shift;
 always @(posedge clk) begin
  if(reset) begin state<=IDLE; tx<=1; busy<=0; done<=0; sub_count<=0; bit_index<=0; shift<=0; end
  else begin
   done<=0;
   if(state==IDLE) begin tx<=1; busy<=0; sub_count<=0; if(start) begin shift<=data_in; state<=START; busy<=1; tx<=0; end end
   else if(tick) begin
    if(sub_count==OVERSAMPLE-1) begin
     sub_count<=0;
     case(state)
      START: begin state<=DATA; bit_index<=0; tx<=shift[0]; end
      DATA: if(bit_index==7) begin state<=STOP; tx<=1; end else begin bit_index<=bit_index+1'b1; shift<=shift>>1; tx<=shift[1]; end
      STOP: begin state<=IDLE; tx<=1; busy<=0; done<=1; end
      default: begin state<=IDLE; tx<=1; busy<=0; end
     endcase
    end else sub_count<=sub_count+1'b1;
   end
  end
 end
endmodule
