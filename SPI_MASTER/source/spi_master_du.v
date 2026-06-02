`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: -
// Engineer: LOH JIEN SENG
// 
// Create Date: 05/31/2026 02:30:58 PM
// Design Name: SPI Master Datapath Unit
// Module Name: spi_master_du
// Project Name: SPI-Design-and-Verification
// Versions: 1.0
// Description: 
// - address & data shift registers
// - address & data bit count registers
// - sclk count register (to keep track with the SCLK for data alignment)
//
//////////////////////////////////////////////////////////////////////////////////


module spi_master_du #(
    parameter ADDR_WIDTH = 8,
    parameter DATA_WIDTH = 8,
    parameter CLK_DIV = 2
)(
    input clk, 
    input rst_n,
    input rw, // READ = 0, WRITE = 1
    input [DATA_WIDTH - 1:0] tx_data, rx_data,
    input [ADDR_WIDTH - 1:0] addr,
    input sclk_enable,
    
    // From Control Unit
    input rw_load_en,
    input addr_shift_en,
    input addr_load_en,
    input data_shift_en,
    input data_load_en,
      
    // To Control Unit
    output addr_MSBbit,
    output data_MSBbit,
    output align_done,
    output addr_done,
    output data_done,
    output rw_state
    );
    
    // Address Shift register
    reg [ADDR_WIDTH - 1:0] addr_reg;
    always@(posedge clk, negedge rst_n) begin
        if(!rst_n)
            addr_reg <= 0;
            
        else if(addr_load_en)
            addr_reg <= addr;
            
        else if(addr_shift_en && align_done)
            addr_reg <= {addr_reg[ADDR_WIDTH - 2:0], 1'b0};
            
        else
            addr_reg <= addr_reg;
    end
    assign addr_MSBbit = addr_reg[ADDR_WIDTH - 1];
    
    // Data Shift register
    reg [DATA_WIDTH - 1:0] data_reg;
    always@(posedge clk, negedge rst_n) begin
        if(!rst_n)
            data_reg <= 0;
            
        else if(data_load_en)
            data_reg <= tx_data;
        
        else if(data_shift_en && align_done)
            data_reg <= {data_reg[DATA_WIDTH - 2:0], 1'b0};
        
        else 
            data_reg <= data_reg;
    end
    assign data_MSBbit = data_reg[DATA_WIDTH - 1];
    
    // Address Bit Count
    reg [$clog2(ADDR_WIDTH) - 1:0] addr_bit_cnt_reg;
    always@(posedge clk, negedge rst_n) begin
        if(!rst_n)
            addr_bit_cnt_reg <= 0;
        
        else if(addr_bit_cnt_reg == (ADDR_WIDTH - 1) && align_done) 
            addr_bit_cnt_reg <= 0;
        
        else if(addr_shift_en == 1 && align_done) 
            addr_bit_cnt_reg <= addr_bit_cnt_reg + 1;
        
        else 
            addr_bit_cnt_reg <= addr_bit_cnt_reg;
    end
    assign addr_done = (addr_bit_cnt_reg == (ADDR_WIDTH - 1) && align_done);
    
    // Data Bit Count
    reg [$clog2(DATA_WIDTH) - 1:0] data_bit_cnt_reg;
    always@(posedge clk, negedge rst_n) begin
        if(!rst_n) 
            data_bit_cnt_reg <= 0;
        
        else if(data_bit_cnt_reg == (DATA_WIDTH - 1) && align_done) 
            data_bit_cnt_reg <= 0;
        
        else if(data_shift_en == 1 && align_done) 
            data_bit_cnt_reg <= data_bit_cnt_reg + 1;
        
        else 
            data_bit_cnt_reg <= data_bit_cnt_reg;
    end
    assign data_done = (data_bit_cnt_reg == (DATA_WIDTH - 1) && align_done);
    
    // Data Alignment Counter 
    reg [$clog2(CLK_DIV) - 1:0] clk_cnt_reg;
    always@(posedge clk, negedge rst_n) begin
        if(!rst_n) 
            clk_cnt_reg <= 0;
        
        else if(clk_cnt_reg == (CLK_DIV-1)) 
            clk_cnt_reg <= 0;
        
        else if(sclk_enable == 1) 
            clk_cnt_reg <= clk_cnt_reg + 1;
        
        else 
            clk_cnt_reg <= clk_cnt_reg;    
    end
    assign align_done = (clk_cnt_reg == (CLK_DIV-1));
    
    // RW Store Register
    reg rw_reg;
    always@(posedge clk, negedge rst_n) begin
        if(!rst_n)
            rw_reg <= 0;
        else if(rw_load_en)
            rw_reg <= rw;
        else
            rw_reg <= rw_reg;
    end
    assign rw_state = rw_reg;
    
endmodule
