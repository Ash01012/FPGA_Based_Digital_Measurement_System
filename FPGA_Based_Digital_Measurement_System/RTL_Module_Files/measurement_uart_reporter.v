`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.11.2026 19:24:51
// Design Name: 
// Module Name: measurement_uart_reporter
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


module measurement_uart_reporter (
    input wire clk,
    input wire reset,

    // Measurement engine outputs
    input wire [11:0] V_max_code,
    input wire [11:0] V_min_code,
    input wire [11:0] V_pp_code,
    input wire [11:0] V_MEAN_code,
    input wire [31:0] Sum_SquareSamples,
    input wire [8:0] period_sample,
    input wire done,

    output wire uart_tx_out,
    output reg report_complete
);

    // ---------------------------------
    // UART interface
    // ---------------------------------

    reg tx_start;
    reg [7:0] tx_data;
    wire tx_busy;
    wire tx_serial;

    assign uart_tx_out = tx_serial;

    uart_tx uart_instance (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx_serial),
        .tx_busy(tx_busy)
    );

    // ---------------------------------
    // Integer square root
    // ---------------------------------


function [15:0] isqrt32;
    input [31:0] number;

    reg [31:0] remainder;
    reg [31:0] root;
    reg [31:0] bit_value;
    integer i;

    begin
        remainder = number;
        root = 0;
        bit_value = 32'h40000000;

        // First stage: Find the highest suitable power of 4
        for (i = 0; i < 16; i = i + 1) begin
            if (bit_value > remainder)
                bit_value = bit_value >> 2;
        end

        // Second stage: Calculate integer square root
        for (i = 0; i < 16; i = i + 1) begin
            if (bit_value != 0) begin
                if (remainder >= root + bit_value) begin
                    remainder = remainder - root - bit_value;
                    root = (root >> 1) + bit_value;
                end
                else begin
                    root = root >> 1;
                end

                bit_value = bit_value >> 2;
            end
        end

        isqrt32 = root[15:0];
    end
endfunction

    // ---------------------------------
    // Measurement conversion
    // ---------------------------------

    reg [15:0] vmax_mv;
    reg [15:0] vmin_mv;
    reg [15:0] vpp_mv;
    reg [15:0] mean_mv;
    reg [15:0] rms_mv;
    reg [15:0] period_value;

    // Convert ADC code to millivolts
    function [15:0] code_to_mv;
        input [11:0] code;
        reg [31:0] product;
        begin
            product = code * 32'd1000;
            code_to_mv = product / 32'd4095;
        end
    endfunction

    // ---------------------------------
    // Character generation
    // ---------------------------------

    reg [2:0] field_index;
    reg [4:0] char_index;

    function [7:0] digit_ascii;
        input [15:0] value;
        input [1:0] digit_position;

        reg [15:0] digit;

        begin
            case (digit_position)
                0: digit = value / 1000;
                1: digit = (value / 100) % 10;
                2: digit = (value / 10) % 10;
                3: digit = value % 10;
            endcase

            digit_ascii = 8'h30 + digit[3:0];
        end
    endfunction

    function [7:0] report_char;
        input [2:0] field;
        input [4:0] position;

        reg [15:0] current_value;

        begin

            case (field)
                0: current_value = vmax_mv;
                1: current_value = vmin_mv;
                2: current_value = vpp_mv;
                3: current_value = mean_mv;
                4: current_value = rms_mv;
                5: current_value = period_value;
                default: current_value = 0;
            endcase

            case (position)

                // Measurement labels
                0: begin
                    case (field)
                        0: report_char = "V";
                        1: report_char = "V";
                        2: report_char = "V";
                        3: report_char = "M";
                        4: report_char = "A";
                        5: report_char = "P";
                        default: report_char = " ";
                    endcase
                end

                1: begin
                    case (field)
                        0: report_char = "_";
                        1: report_char = "_";
                        2: report_char = "_";
                        3: report_char = "E";
                        4: report_char = "C";
                        5: report_char = "E";
                    endcase
                end

                2: begin
                    case (field)
                        0: report_char = "M";
                        1: report_char = "M";
                        2: report_char = "P";
                        3: report_char = "A";
                        4: report_char = "_";
                        5: report_char = "R";
                        default: report_char = " ";
                    endcase
                end

                3: begin
                    case (field)
                        0: report_char = "A";
                        1: report_char = "I";
                        2: report_char = "P";
                        3: report_char = "N";
                        4: report_char = "R";
                        5: report_char = "I";
                        default: report_char = " ";
                    endcase
                end

                4: begin
                    case (field)
                        0: report_char = "X";
                        1: report_char = "N";
                        2: report_char = " ";
                        3: report_char = " ";
                        4: report_char = "M";
                        5: report_char = "O";
                        default: report_char = " ";
                    endcase
                end

                5: begin
                    case (field)
                        4: report_char = "S";
                        5: report_char = "D";
                        default: report_char = " ";
                    endcase
                end

                6,7: report_char = " ";

                8: report_char = " ";
                9: report_char = "=";
                10: report_char = " ";

                // Four decimal digits
                11: report_char = digit_ascii(current_value, 0);
                12: report_char = digit_ascii(current_value, 1);
                13: report_char = digit_ascii(current_value, 2);
                14: report_char = digit_ascii(current_value, 3);

                15: report_char = " ";

                // Units
                16: begin
                    if (field == 5)
                        report_char = "s";
                    else
                        report_char = "m";
                end

                17: begin
                    if (field == 5)
                        report_char = "a";
                    else
                        report_char = "V";
                end

                18: begin
                    if (field == 5)
                        report_char = "m";
                    else
                        report_char = " ";
                end

                19: begin
                    if (field == 5)
                        report_char = "p";
                    else
                        report_char = " ";
                end

                20: begin
                    if (field == 5)
                        report_char = "l";
                    else
                        report_char = " ";
                end

                21: begin
                    if (field == 5)
                        report_char = "e";
                    else
                        report_char = " ";
                end

                22: begin
                    if (field == 5)
                        report_char = "s";
                    else
                        report_char = " ";
                end

                23: report_char = 8'h0D;
                24: report_char = 8'h0A;

                default: report_char = " ";

            endcase
        end
    endfunction

    // ---------------------------------
    // Report FSM
    // ---------------------------------

    localparam IDLE       = 3'd0;
    localparam SEND_CHAR  = 3'd1;
    localparam WAIT_HIGH  = 3'd2;
    localparam WAIT_LOW   = 3'd3;
    localparam NEXT_CHAR  = 3'd4;
    localparam FINISHED   = 3'd5;

    reg [2:0] state;
    reg report_sent;

    always @(posedge clk) begin

        if (reset) begin

            state <= IDLE;

            tx_start <= 0;
            tx_data <= 0;

            field_index <= 0;
            char_index <= 0;

            vmax_mv <= 0;
            vmin_mv <= 0;
            vpp_mv <= 0;
            mean_mv <= 0;
            rms_mv <= 0;
            period_value <= 0;

            report_sent <= 0;
            report_complete <= 0;

        end

        else begin

            tx_start <= 0;

            if (!done)
                report_sent <= 0;

            case (state)

                IDLE: begin

                    report_complete <= 0;

                    if (done && !report_sent) begin

                        vmax_mv <= code_to_mv(V_max_code);
                        vmin_mv <= code_to_mv(V_min_code);
                        vpp_mv <= code_to_mv(V_pp_code);
                        mean_mv <= code_to_mv(V_MEAN_code);

                        rms_mv <=
                            (isqrt32(Sum_SquareSamples >> 8)
                            * 32'd1000) / 32'd4095;

                        period_value <= period_sample;

                        field_index <= 0;
                        char_index <= 0;

                        report_sent <= 1;
                        state <= SEND_CHAR;

                    end
                end

                SEND_CHAR: begin

                    tx_data <= report_char(
                        field_index,
                        char_index
                    );

                    tx_start <= 1;
                    state <= WAIT_HIGH;

                end

                WAIT_HIGH: begin

                    if (tx_busy)
                        state <= WAIT_LOW;

                end

                WAIT_LOW: begin

                    if (!tx_busy)
                        state <= NEXT_CHAR;

                end

                NEXT_CHAR: begin

                    if (char_index == 24) begin

                        char_index <= 0;

                        if (field_index == 5)
                            state <= FINISHED;
                        else begin
                            field_index <= field_index + 1;
                            state <= SEND_CHAR;
                        end

                    end

                    else begin
                        char_index <= char_index + 1;
                        state <= SEND_CHAR;
                    end

                end

                FINISHED: begin

                    report_complete <= 1;
                    state <= IDLE;

                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule

