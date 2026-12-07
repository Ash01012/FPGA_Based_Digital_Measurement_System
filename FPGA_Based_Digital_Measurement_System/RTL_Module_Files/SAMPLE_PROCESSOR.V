`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.11.2026 16:56:19
// Design Name: 
// Module Name: SAMPLE_PROCESSOR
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


module SAMPLE_PROCESSOR (
    input clk,
    input reset,
    input process_sample,
    input [11:0] read_data,
    output reg [11:0] V_max_code,
    output reg [11:0] V_min_code,
    output reg [11:0] V_pp_code,
    output reg [11:0] V_MEAN_code
    // output [11:0] V_rms_code
    
);
reg [11:0] MAX_Register = 12'b0;
reg [11:0] MIN_Register = 12'hFFF;
//reg [23:0] Sum_SampleSquare;
reg [23:0] Sum_Sample;
always @(posedge clk) begin
    if(reset) begin
        //Sum_SampleSquare <= 24'b0;
        Sum_Sample <= 24'b0;
        MAX_Register <= 12'b0;
        MIN_Register <= 12'hFFF;
    end
    else if(process_sample) begin
        Sum_Sample <= Sum_Sample + read_data;
        if(MAX_Register <= read_data) begin
            MAX_Register <= read_data;
        end
        if(MIN_Register > read_data) begin
            MIN_Register <= read_data;
        end
    end
end

always @(*) begin 
V_max_code = MAX_Register;
V_min_code = MIN_Register;
V_pp_code = MAX_Register - MIN_Register;
V_MEAN_code = Sum_Sample >> 8;
end 

endmodule 
