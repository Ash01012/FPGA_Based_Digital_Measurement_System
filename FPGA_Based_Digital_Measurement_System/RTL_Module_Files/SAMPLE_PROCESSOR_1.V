`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.11.2026 16:56:55
// Design Name: 
// Module Name: SAMPLE_PROCESSOR_1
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


module SAMPLE_PROCESSOR_1 (
    input clk,
    input reset,
    input process_sample_1,
    input [11:0] V_MEAN_code,
    input [7:0] count,
    input [11:0] read_data,
    output reg [31:0] Sum_SquareSamples,
    output reg [8:0] period_sample
);

reg [31:0] sum;       // 24 bits were too small for sum of 256 squared differences 
reg [11:0] prev_sample;
reg [11:0] current_sample;
reg [3:0] C;
reg [7:0] index1;
reg [7:0] index2;
reg signed [23:0] diff;
reg signed [25:0] diff_square;
reg prev_valid;
reg period_valid;
always @(posedge clk) begin
    if(reset) begin
        //Sum_SquareSamples <= 24'b0;        // CAN'T DECLARE INSIDE 2 ALways blocks 
        //period_sample <= 9'b0;             // CAN'T DECLARE INSIDE 2 ALways blocks
        sum <= 24'b0;
        C <= 4'b0;
        index1 <= 8'b0;
        index2 <= 8'b0;
        //current_sample <= 12'b0;
        prev_sample <= 12'b0;
        prev_valid <= 1'b0;
        period_valid <= 1'b0;
    end
    else if(process_sample_1) begin
        sum <= sum + diff_square;
        if(prev_sample < V_MEAN_code && read_data >= V_MEAN_code && C == 0 && prev_valid == 1'b1) begin
               index1 <= count ;
               C <= C + 1'b1;
        end
        if(prev_sample < V_MEAN_code && read_data >= V_MEAN_code && C == 1 && prev_valid == 1'b1) begin
               index2 <= count ;
               C <= 4'b1111 ;               // so that it does not keep overwriting    
               period_valid <= 1'b1;
        end
        prev_sample <= read_data;
        prev_valid <= 1'b1;
    end
end

always @(*) begin
   Sum_SquareSamples = sum;
   if(period_valid) begin 
    period_sample = index2 - index1;
     end 
   if(!period_valid) begin
    period_sample = 9'd0;
   end
   diff = $signed({1'b0, read_data}) - $signed({1'b0, V_MEAN_code});
   diff_square = diff * diff;
end

endmodule 
