module debouncer #(parameter integer COUNT_MAX=1000000)
 (input clk, input reset, input noisy, output reg clean);
 localparam integer CW=(COUNT_MAX<2)?1:$clog2(COUNT_MAX+1);
 reg sync1,sync2; reg [CW-1:0] count;
 always @(posedge clk) begin
  if(reset) begin sync1<=0; sync2<=0; clean<=0; count<=0; end
  else begin
   sync1<=noisy; sync2<=sync1;
   if(sync2==clean) count<=0;
   else if(count==COUNT_MAX-1) begin clean<=sync2; count<=0; end
   else count<=count+1'b1;
  end
 end
endmodule
