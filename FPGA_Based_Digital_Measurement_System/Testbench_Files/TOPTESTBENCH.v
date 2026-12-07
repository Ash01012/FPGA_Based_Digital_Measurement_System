`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.11.2026 17:21:52
// Design Name: 
// Module Name: TOPTESTBENCH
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
/////////////////////////////////////////////////////////////////////////////////

//module TOPTESTBENCH;

//    reg clk;
//    reg reset;
//    reg vauxp6;
//    reg vauxn6;

//    wire [11:0] V_max_code;
//    wire [11:0] V_min_code;
//    wire [11:0] V_pp_code;
//    wire [11:0] V_MEAN_code;

//    wire [31:0] Sum_SquareSamples;
//    wire [8:0] period_sample;

//    wire buffer_full;
//    wire done;
//    wire uart_tx;
//    integer timeout_count;

//    // Device under test
////    measurement_engine_top dut (
////        .clk(clk),
////        .reset(reset),
////        .vauxp6(vauxp6),
////        .vauxn6(vauxn6),
////        .V_max_code(V_max_code),
////        .V_min_code(V_min_code),
////        .V_pp_code(V_pp_code),
////        .V_MEAN_code(V_MEAN_code),
////        .Sum_SquareSamples(Sum_SquareSamples),
////        .period_sample(period_sample),
////        .buffer_full(buffer_full),
////        .done(done)
////    );
//measurement_system_board_top dut (
//    .clk(clk),
//    .reset(reset),
//    .vauxp6(vauxp6),
//    .vauxn6(vauxn6),
//    .uart_tx(uart_tx)
//);
//    // 100 MHz clock
//    initial clk = 1'b0;
//    always #5 clk = ~clk;
     
//    always @(posedge clk) begin
//    if (dut.u_adc_controller.sample_valid) begin
//        $display("Time=%0t Sample=%0d (0x%03h)",
//                 $time,
//                 dut.u_adc_controller.sample,
//                 dut.u_adc_controller.sample);
//      end
//    end 
     
//    initial begin
//        $dumpfile("measurement_system.vcd");
//        $dumpvars(0, TOPTESTBENCH);

//        reset = 1'b1;
//        vauxp6 = 1'b0;
//        vauxn6 = 1'b0;
//        timeout_count = 0;

//        $display("------------------------------------");
//        $display("Measurement system test started");
//        $display("------------------------------------");

//        // Apply reset
//        repeat (5) @(posedge clk);
//        @(negedge clk);
//        reset = 1'b0;

//        $display("Reset released at %0t", $time);
        
////        always @(posedge clk) begin
////           if (dut.u_adc_controller.sample_valid)
////        $display("Time=%0t Sample=%0d (0x%03h)",
////                 $time,
////                 dut.u_adc_controller.sample);
      
////        end
        
//        // Wait for buffer fill, with timeout
//        while (buffer_full !== 1'b1 &&
//               timeout_count < 200000) begin
//            @(posedge clk);
//            timeout_count = timeout_count + 1;
//        end

//        if (buffer_full !== 1'b1) begin
//            $display("FAIL: Buffer did not fill");
//            $finish;
//        end
        

//        $display("PASS: Buffer filled at %0t", $time);

//        // Wait for measurement completion
//        timeout_count = 0;

//        while (done !== 1'b1 &&
//               timeout_count < 200000) begin
//            @(posedge clk);
//            timeout_count = timeout_count + 1;
//        end

//        if (done === 1'b1) begin
//            $display("PASS: done asserted");
//            $display("------------------------------------");
//            $display("V_max_code        = %0d", V_max_code);
//            $display("V_min_code        = %0d", V_min_code);
//            $display("V_pp_code         = %0d", V_pp_code);
//            $display("V_MEAN_code       = %0d", V_MEAN_code);
//            $display("Sum_SquareSamples = %0d",
//                     Sum_SquareSamples);
//            $display("period_sample     = %0d", period_sample);
//            $display("------------------------------------");
//            $display("TEST COMPLETED");
//        end
//        else begin
//            $display("FAIL: Measurement engine timed out");
//            $display("buffer_full  = %b", buffer_full);
//            $display("done         = %b", done);
//            $display("count        = %d", dut.count);
//            $display("read_en      = %b", dut.read_en);
//            $display("sample_finish= %b", dut.sample_finish);
//        end

//        repeat (5) @(posedge clk);
//        $finish;
//    end

//endmodule


module TOPTESTBENCH;

    reg clk;
    reg reset;
    reg vauxp6;
    reg vauxn6;

    wire uart_tx;

    integer i;
    integer timeout_count;
    reg [7:0] rx_byte;

    // 9600 baud at 100 MHz
    parameter BIT_TIME = 104170;

    // Board-level DUT
    measurement_system_board_top dut (
        .clk(clk),
        .reset(reset),
        .vauxp6(vauxp6),
        .vauxn6(vauxn6),
        .uart_tx(uart_tx)
    );

    // 100 MHz clock
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // Monitor ADC samples
//    always @(posedge clk) begin
//        if (dut.u_measurement_engine_top.u_adc_controller.sample_valid) begin
//            $display("Time=%0t Sample=%0d (0x%03h)",
//                $time,
//                dut.u_measurement_engine_top.u_adc_controller.sample,
//                dut.u_measurement_engine_top.u_adc_controller.sample);
//        end
//    end

    // UART receiver: receives one 8-bit byte
    // UART receiver: receives one 8-bit byte
task receive_uart_byte;
    integer bit_index;
    begin
       // $display("RECEIVER TASK STARTED at %0t", $time);

        @(negedge uart_tx);

       // $display("UART START BIT DETECTED at %0t", $time);

        #(BIT_TIME + BIT_TIME/2);

        for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
            rx_byte[bit_index] = uart_tx;
            #(BIT_TIME);
        end

        $display("RX BYTE = 0x%02h", rx_byte);

        if (uart_tx !== 1'b1)
            $display("UART FRAMING ERROR!");

        #(BIT_TIME/2);
    end
endtask
    // Main test
    initial begin
      $display("========== NEW TESTBENCH VERSION RUNNING ==========");
        reset = 1'b1;
        vauxp6 = 1'b0;
        vauxn6 = 1'b0;

        $display("------------------------------------");
        $display("FULL MEASUREMENT SYSTEM TEST");
        $display("------------------------------------");

        // Reset
        repeat (5) @(posedge clk);
        @(negedge clk);
        reset = 1'b0;

        $display("Reset released at %0t", $time);

        $display("\nWaiting for UART measurement report...\n");

        // Reporter sends 6 fields x 25 characters = 150 bytes
        for (i = 0; i < 150; i = i + 1)
            receive_uart_byte();

        $display("\n\n------------------------------------");
        $display("FULL SYSTEM UART TEST COMPLETED");
        $display("------------------------------------");

        $finish;
    end

    // Simulation watchdog
    initial begin
        #200000000;
        $display("\nFAIL: Simulation timeout - UART report incomplete");
        $finish;
    end

endmodule

