`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.11.2026 17:02:15
// Design Name: 
// Module Name: bufferBRAM_256_module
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


module bufferBRAM_256_module(
    input clk,
    input reset,
    input sample_valid,
    input [11:0] sample,
    output reg buffer_full,
    input read_en,
    input [7:0] read_addr,
    output reg [11:0] read_data
);
reg [11:0] mem_bram [0:255] ;
reg [7:0] write_addr;

// always @(posedge clk) begin
//     if(reset) begin
//        buffer_full <= 0;
//        write_addr <= 8'b00000000; 
//        read_data <= 8'b0;
//     end

//     else begin
//         if(read_en) begin
//             read_data <= mem_bram[read_addr];
//         end 
//         else if(!reset && sample_valid && write_addr == 255) begin
//             mem_bram[write_addr] <= sample;
//             buffer_full <= 1'b1;
//         end
//         else if(!reset && sample_valid && write_addr < 255 ) begin
//             mem_bram[write_addr] <= sample;
//             write_addr <= write_addr + 1'b1;
//         end
//     end
// end

//  FOR BRAM Inference .............. we write like this 

always @(posedge clk) begin
    if (reset) begin
        buffer_full <= 1'b0;
        write_addr  <= 8'd0;
    end
    else if (!buffer_full && sample_valid) begin
        if (write_addr == 8'd255)
            buffer_full <= 1'b1;
        else
            write_addr <= write_addr + 1'b1;
    end
end

always @(posedge clk) begin
    if (!reset && !buffer_full && sample_valid)
        mem_bram[write_addr] <= sample;
end

always @(posedge clk) begin
    if (read_en)
        read_data <= mem_bram[read_addr];
end

endmodule
