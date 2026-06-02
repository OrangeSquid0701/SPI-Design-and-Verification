`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: -
// Engineer: LOH JIEN SENG
// 
// Create Date: 05/31/2026 02:30:58 PM
// Design Name: SPI Master Top Module
// Module Name: spi_master_top
// Project Name: SPI-Design-and-Verification
// Versions: 1.0
// Description: 
// - Instantiated 3 submodule
//   - spi_master_cu
//   - spi_master_du
//   - spi_clk_generator
// 
//////////////////////////////////////////////////////////////////////////////////


module spi_master_top #(
    // must be power of 2
    parameter ADDR_WIDTH = 8,
    parameter DATA_WIDTH = 8,
    parameter CLK_DIV = 2
) (
    input clk, rst_n,
    input start,
    input rw, // READ = 0, WRITE = 1
    input [DATA_WIDTH - 1:0] tx_data, 
    input [DATA_WIDTH - 1:0] rx_data,
    input [ADDR_WIDTH - 1:0] addr,
    output ready,
    
    // SPI Interface
    input MISO,
    output SCLK,
    output CSB,
    output MOSI
    );
    
    wire sclk_enable;
    
    wire addr_load_en, addr_shift_en;
    wire data_load_en, data_shift_en;
    wire rw_load_en;
    wire addr_MSBbit, data_MSBbit;
    wire addr_done, data_done;
    wire align_done;
    wire rw_state;
    
    
    spi_clk_generator #(
        .CLK_DIV(CLK_DIV)
    ) sclk (
        .clk(clk),
        .rst_n(rst_n),
        .sclk_enable(sclk_enable),
        .SCLK(SCLK)
    );
    
    spi_master_cu cu (
        .clk(clk),
        .rst_n(rst_n),
        .start(start),
        .ready(ready),
        
        // From Datapath Unit
        .addr_MSBbit(addr_MSBbit),
        .data_MSBbit(data_MSBbit),
        .align_done(align_done),
        .addr_done(addr_done),
        .data_done(data_done),
        .rw_state(rw_state),
        
        // To Datapath Unit
        .addr_shift_en(addr_shift_en),
        .addr_load_en(addr_load_en),
        .data_load_en(data_load_en),
        .data_shift_en(data_shift_en),
        .rw_load_en(rw_load_en),
        
        // SPI Interface
        .sclk_enable(sclk_enable),
        .CSB(CSB),
        .MOSI(MOSI),
        .MISO(MISO)
    );
    
    spi_master_du #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH),
        .CLK_DIV(CLK_DIV)
    ) du (
        .clk(clk),
        .rst_n(rst_n),
        .rw(rw),
        .tx_data(tx_data),
        .rx_data(rx_data),
        .addr(addr),
        
        .sclk_enable(sclk_enable),
        
        // From Control Unit
        .addr_shift_en(addr_shift_en),
        .addr_load_en(addr_load_en),
        .data_load_en(data_load_en),
        .data_shift_en(data_shift_en),
        .rw_load_en(rw_load_en),
        
        // To Control Unit
        .addr_MSBbit(addr_MSBbit),
        .data_MSBbit(data_MSBbit),
        .align_done(align_done),
        .addr_done(addr_done),
        .data_done(data_done),
        .rw_state(rw_state)
    );
    
endmodule
