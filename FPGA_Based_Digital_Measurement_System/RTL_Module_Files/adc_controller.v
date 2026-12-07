`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.11.2026 14:42:45
// Design Name: 
// Module Name: adc_controller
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


module adc_controller(
    input wire clk,
    input wire reset,
    input wire vauxp6,
    input wire vauxn6,
    output reg [11:0] sample,
    output reg sample_valid
    );
// XADC DRP interface (Internal DRP signals that connect our controller to x_adc_wiz_2)
reg  [6:0]  daddr_in;
reg         den_in;
reg         dwe_in;
//reg  [15:0] di_in;
wire        drdy_out;
wire [15:0] do_out;
wire [4:0]  channel_out;
wire        eoc_out;
wire        eos_out;
wire        busy_out;
wire ot_out;
wire vccaux_alarm_out;
wire vccint_alarm_out;
wire user_temp_alarm_out;
wire alarm_out;


xadc_wiz_2 xadc_inst (
    .daddr_in(daddr_in),
    .dclk_in(clk),
    .den_in(den_in),
    .di_in(16'b0),
    .dwe_in(dwe_in),
    .reset_in(reset),
    .vauxp6(vauxp6),
    .vauxn6(vauxn6),

    .busy_out(busy_out),
    .channel_out(channel_out),
    .do_out(do_out),
    .drdy_out(drdy_out),
    .eoc_out(eoc_out),
    .eos_out(eos_out),

    .ot_out(ot_out),
    .vccaux_alarm_out(vccaux_alarm_out),
    .vccint_alarm_out(vccint_alarm_out),
    .user_temp_alarm_out(user_temp_alarm_out),
    .alarm_out(alarm_out),

    .vp_in(1'b0),
    .vn_in(1'b0)
);
reg [3:0] state;

// S0 ---- WAIT_EOC_LOW
// S1 ---- WAIT_EOC_HIGH
// S2 ---- START_DRP_READ
// S3 ---- WAIT FOR DRDY
// S4 ---- CAPTURE SAMPLE 

parameter S0 = 4'b0000, S1 = 4'b0001 ,S2 = 4'b0010 , S3 = 4'b0011 , S4 = 4'b0100 , S5 = 4'b0101;

always @(posedge clk) begin
  if(reset) begin
    state <= S0;
    sample <= 12'b0;
    //sample_valid <= 1'b0;
    daddr_in <= 7'h16;
    //den_in <= 1'b0;
    //dwe_in <= 1'b0;
  end

  else begin
    case(state) 
    S0 : if(!eoc_out) state <= S1;
    S1 : if(eoc_out) state <= S2;
    S2 : state <= S3 ;
    S3 : if(drdy_out) state <= S4;
    S4 : begin sample <= do_out[15:4];
               state <= S5;
    end 
    S5 : state <= S0;      
    default : state <= S0;
    endcase
  end
  
end

always @(*) begin
   dwe_in = 1'b0;
   den_in = 1'b0;
   sample_valid = 1'b0;
   case(state)
   S2 : begin den_in = 1'b1; end  
   S5 : begin sample_valid = 1'b1; end 
   endcase 
end 

endmodule 


