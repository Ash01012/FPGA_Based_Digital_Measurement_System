`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.11.2026 17:00:32
// Design Name: 
// Module Name: measurement_engine_top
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


module measurement_engine_top (
    input wire clk,
    input wire reset,

    // Basys 3 XADC analog input: VAUX6
    input wire vauxp6,
    input wire vauxn6,

    // First-pass measurement outputs
    output wire [11:0] V_max_code,
    output wire [11:0] V_min_code,
    output wire [11:0] V_pp_code,
    output wire [11:0] V_MEAN_code,

    // Second-pass measurement outputs
    output wire [31:0] Sum_SquareSamples,
    output wire [8:0] period_sample,

    // Status outputs
    output wire buffer_full,
    output wire done
);

    // --------------------------------------------------
    // 1. XADC controller signals
    // --------------------------------------------------
    wire [11:0] adc_sample;
    wire sample_valid;

    adc_controller u_adc_controller (
        .clk(clk),
        .reset(reset),
        .vauxp6(vauxp6),
        .vauxn6(vauxn6),
        .sample(adc_sample),
        .sample_valid(sample_valid)
    );

    // --------------------------------------------------
    // 2. Measurement engine
    // --------------------------------------------------
    wire process_sample;
    wire process_sample_1;
    wire count_en;
    wire counter_reset;
    wire read_en;
    wire sample_finish;

    wire [7:0] count;
    wire [7:0] read_addr;
    wire [11:0] read_data;

    assign read_addr = count;

    // --------------------------------------------------
    // 3. Sample buffer
    // --------------------------------------------------
    bufferBRAM_256_module u_buffer (
        .clk(clk),
        .reset(reset),
        .sample_valid(sample_valid),
        .sample(adc_sample),
        .buffer_full(buffer_full),
        .read_en(read_en),
        .read_addr(read_addr),
        .read_data(read_data)
    );

    // --------------------------------------------------
    // 4. Measurement-engine controller
    // --------------------------------------------------
    measurement_engine_Controller u_controller (
        .clk(clk),
        .reset(reset),
        .buffer_full(buffer_full),
        .sample_finish(sample_finish),
        .process_sample(process_sample),
        .process_sample_1(process_sample_1),
        .count_en(count_en),
        .counter_reset(counter_reset),
        .read_en(read_en),
        .done(done)
    );

    // --------------------------------------------------
    // 5. Sample counter
    // --------------------------------------------------
    Counter u_counter (
        .clk(clk),
        .reset(reset),
        .counter_reset(counter_reset),
        .count_en(count_en),
        .maximum_count(8'd255),
        .count(count),
        .sample_finish(sample_finish)
    );

    // --------------------------------------------------
    // 6. First-pass processor
    // --------------------------------------------------
    SAMPLE_PROCESSOR u_processor (
        .clk(clk),
        .reset(reset),
        .process_sample(process_sample),
        .read_data(read_data),
        .V_max_code(V_max_code),
        .V_min_code(V_min_code),
        .V_pp_code(V_pp_code),
        .V_MEAN_code(V_MEAN_code)
    );

    // --------------------------------------------------
    // 7. Second-pass processor
    // --------------------------------------------------
    SAMPLE_PROCESSOR_1 u_processor_1 (
        .clk(clk),
        .reset(reset),
        .process_sample_1(process_sample_1),
        .V_MEAN_code(V_MEAN_code),
        .count(count),
        .read_data(read_data),
        .Sum_SquareSamples(Sum_SquareSamples),
        .period_sample(period_sample)
    );

endmodule
