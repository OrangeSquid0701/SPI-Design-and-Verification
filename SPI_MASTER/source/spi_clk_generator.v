`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: LOH JIEN SENG
// 
// Create Date: 05/31/2026 04:18:22 PM
// Design Name: SCLK Generator
// Module Name: spi_clk_generator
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


module spi_clk_generator #(
    parameter CLK_DIV = 2
)(
    input clk, rst_n,
    input sclk_enable,
    output reg SCLK
    );
    
    reg [$clog2(CLK_DIV) - 1:0] clk_cnt;
    always@(posedge clk, negedge rst_n) begin
        if(!rst_n || !sclk_enable) begin
            SCLK <= 0;
            clk_cnt <= 0;
        end
        else if(clk_cnt == ($clog2(CLK_DIV) - 1)) begin
            SCLK <= ~SCLK;
            clk_cnt <= 0;
        end
        else begin
            SCLK <= SCLK;
            clk_cnt <= clk_cnt + 1;
        end
    end
    
endmodule
