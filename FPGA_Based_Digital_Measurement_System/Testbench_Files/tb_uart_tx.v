`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.11.2026 18:47:05
// Design Name: 
// Module Name: tb_uart_tx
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

module tb_uart_tx;

    reg clk;
    reg reset;
    reg tx_start;
    reg [7:0] tx_data;

    wire tx;
    wire tx_busy;

    uart_tx uut (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy)
    );

    // 100 MHz clock
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;
        tx_start = 0;
        tx_data = 0;

        #100;
        reset = 0;

        // Transmit character A (ASCII 0x41)
        #20;
        tx_data = 8'h41;
        tx_start = 1;

        #10;
        tx_start = 0;

        // Wait until transmission completes
        wait(tx_busy == 1);
        wait(tx_busy == 0);

        #100;

        $display("UART TRANSMISSION COMPLETED");
        $finish;
    end

endmodule

