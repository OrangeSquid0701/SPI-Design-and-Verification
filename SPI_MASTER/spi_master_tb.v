`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/31/2026 03:38:58 PM
// Design Name: 
// Module Name: spi_master_tb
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


module spi_master_tb();

    parameter ADDR_WIDTH = 8;
    parameter DATA_WIDTH = 16;
    parameter CLK_DIV = 4;

    reg clk;
    reg rst_n;
    reg start;
    reg rw;
    reg [DATA_WIDTH - 1:0] tx_data, rx_data;
    reg [ADDR_WIDTH - 1:0] addr;
    wire ready;
    
    reg MISO;
    wire SCLK;
    wire CSB;
    wire MOSI;
    
    spi_master_top #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .CLK_DIV(CLK_DIV)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .rw(rw),
        .tx_data(tx_data),
        .rx_data(rx_data),
        .addr(addr),
        .ready(ready),
        
        .MISO(MISO),
        .SCLK(SCLK),
        .CSB(CSB),
        .MOSI(MOSI)
    );
    
    // clock initialization
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    // input signal initialization
    initial begin
        start = 0;
        rw = 0;
        tx_data = 0;
        rx_data = 0;
        addr = 0;
        
        MISO = 0;
    end

    // test case
    initial begin
        rst_n = 0;
        @(negedge clk); 
        rst_n = 1;
        @(negedge clk);
        
        addr_data_tx(16'h8CAB, 16'h8A55);
        
        #100 $finish;
    end
    
    
    
    task addr_data_tx(input [ADDR_WIDTH - 1:0] address, input [DATA_WIDTH - 1:0] data); begin
        tx_data = data;
        addr = address;
        
        repeat(5) @(negedge clk);
        start = 1;
        
        repeat(15) @(negedge clk);
        start = 0;
        
        @(posedge ready);
    end
    endtask
    
endmodule

    
    // test cases
    /*
    initial begin
        rst_n = 0;
        @(negedge clk) rst_n = 1;
        
        repeat(3) @(negedge clk);
        start = 1;
        
        repeat(2) @(negedge clk);
        clk_bit = 1;
        
        @(negedge SCLK);
        addr_bit = ~addr_bit;
        @(negedge SCLK);
        addr_bit = ~addr_bit;
        @(negedge SCLK);
        addr_bit = ~addr_bit;
        @(negedge SCLK);
        addr_bit = ~addr_bit;
        @(negedge SCLK);
        addr_bit = ~addr_bit;
        @(negedge SCLK);
        addr_bit = ~addr_bit;
        @(negedge SCLK);
        addr_bit = ~addr_bit;
        @(negedge SCLK);
        addr_bit = ~addr_bit;
        repeat(2)@(negedge clk);
        bit_cnt = 1;

        @(negedge clk);
        bit_cnt = 0;
        data_bit = ~data_bit;
        @(negedge SCLK);
        data_bit = ~data_bit;
        @(negedge SCLK);
        data_bit = ~data_bit;
        @(negedge SCLK);
        data_bit = ~data_bit;
        @(negedge SCLK);
        data_bit = ~data_bit;
        @(negedge SCLK);
        data_bit = ~data_bit;
        @(negedge SCLK);
        data_bit = ~data_bit;
        @(negedge SCLK);
        data_bit = ~data_bit;
        repeat(2)@(negedge clk);
        bit_cnt = 1;
        @(negedge clk);
        bit_cnt = 0;
        start = 0;
        
        #50 $finish;
        
    end 
    
    */
