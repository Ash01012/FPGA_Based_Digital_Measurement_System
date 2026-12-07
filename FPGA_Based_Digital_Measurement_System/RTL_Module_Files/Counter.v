`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.11.2026 17:01:12
// Design Name: 
// Module Name: Counter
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

module Counter(
    input clk,
    input reset,
    input counter_reset,
    input count_en,
    input [7:0] maximum_count,
    output reg [7:0] count,
    output reg sample_finish
);
always @(posedge clk or posedge reset) begin
    if(reset) begin 
    count <= 0;
    sample_finish <= 0;
    end

    else if(counter_reset == 1) begin  
         sample_finish <= 0;
         count <= 0;
    end   

    else if(count_en) begin 
         if(count == maximum_count - 1) begin
                count <= count +1'b1 ;
                 sample_finish <= 1;
         end 
         else if (count < maximum_count)  begin
                count <= count +1'b1 ;
                sample_finish <= 0;
         end      
    end 
    
end 
endmodule
