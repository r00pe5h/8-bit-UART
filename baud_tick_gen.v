module baud_tick_gen #(parameter integer CLK_HZ=100000000, BAUD=115200, OVERSAMPLE=16)
 (input clk, input reset, output reg tick);
 localparam integer RATE=BAUD*OVERSAMPLE;
 reg [63:0] phase;
 always @(posedge clk) begin
  if(reset) begin phase<=0; tick<=0; end
  else if(phase + RATE >= CLK_HZ) begin phase<=phase + RATE - CLK_HZ; tick<=1; end
  else begin phase<=phase + RATE; tick<=0; end
 end
endmodule
