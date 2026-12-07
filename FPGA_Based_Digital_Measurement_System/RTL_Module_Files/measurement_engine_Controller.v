`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.11.2026 16:57:33
// Design Name: 
// Module Name: measurement_engine_Controller
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module measurement_engine_Controller (
   input clk,
   input reset,
   input buffer_full,
   input sample_finish,
   output reg process_sample,
   output reg process_sample_1,
   output reg count_en,
   output reg counter_reset,
   output reg read_en,
   output reg done
);
reg [3:0] state;
parameter S0 = 4'b0000, S1 = 4'b0001, S2 = 4'b0010, S3 = 4'b0011, S4 = 4'b0100, S5 = 4'b0101, S6 = 4'b0110, S7 = 4'b0111, S8 = 4'b1000, S9 = 4'b1001, S10 = 4'b1010, S11 = 4'b1011;
always @(posedge clk or posedge reset) begin
    if(reset) state <= S0;
    else begin
    case(state)
    S0 : if(buffer_full) state <= S1; // S1 is bram loading state....
    S1 : state <= S2;                 // S2 is where u load the value...
    S2 : state <= S3;
    S3 : state <= S4;
    S4 : if(sample_finish != 1'b1) begin 
         state <= S1; end 
         else state <= S5;
    S5 : state <= S6;
    S6 : state <= S7;
    S7 : state <= S8;
    S8 : state <= S9;
    S9 : state <= S10;
    S10 : begin if(sample_finish != 1'b1) begin
          state <= S7; end 
          else state <= S11;
          end 
    S11 : state <= S11;
    default : state <= S0;
    endcase
    end 
end

always @(*) begin
  read_en = 1'b0;
  done = 1'b0;
  process_sample = 1'b0;
  process_sample_1 = 1'b0;
  count_en = 1'b0;
  counter_reset = 1'b0;
    case(state) 
    S0 : done = 1'b0;
    S2 : read_en = 1'b1;
    S3 : process_sample = 1'b1;
    S4 : count_en = 1'b1;
    S5 : counter_reset = 1'b1;
    S8 : read_en = 1'b1;
    S9 : process_sample_1 = 1'b1;
    S10 : count_en = 1'b1;
    S11 : done = 1'b1;
    default : begin done=1'b0; end 
    endcase 
end

endmodule

