`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.11.2026 18:39:36
// Design Name: 
// Module Name: measurement_system_board_top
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


module measurement_system_board_top (
    input wire clk,
    input wire reset,

    // XADC analog input
    input wire vauxp6,
    input wire vauxn6,

    // UART output to laptop
    output wire uart_tx
);
// Internal measurement signals
wire [11:0] V_max_code;
wire [11:0] V_min_code;
wire [11:0] V_pp_code;
wire [11:0] V_MEAN_code;

wire [31:0] Sum_SquareSamples;
wire [8:0] period_sample;

wire buffer_full;
wire done;


// Measurement engine instance
measurement_engine_top u_measurement_engine_top (
    .clk(clk),
    .reset(reset),

    .vauxp6(vauxp6),
    .vauxn6(vauxn6),

    .V_max_code(V_max_code),
    .V_min_code(V_min_code),
    .V_pp_code(V_pp_code),
    .V_MEAN_code(V_MEAN_code),

    .Sum_SquareSamples(Sum_SquareSamples),
    .period_sample(period_sample),

    .buffer_full(buffer_full),
    .done(done)
);

measurement_uart_reporter u_reporter (
    .clk(clk),
    .reset(reset),

    .V_max_code(V_max_code),
    .V_min_code(V_min_code),
    .V_pp_code(V_pp_code),
    .V_MEAN_code(V_MEAN_code),

    .Sum_SquareSamples(Sum_SquareSamples),
    .period_sample(period_sample),
    .done(done),

    .uart_tx_out(uart_tx),
    .report_complete()
);

endmodule
