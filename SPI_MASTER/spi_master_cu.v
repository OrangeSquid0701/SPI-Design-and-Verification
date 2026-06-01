`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: -
// Engineer: LOH JIEN SENG
// 
// Create Date: 05/31/2026 02:30:58 PM
// Design Name: SPI Master Control Unit
// Module Name: spi_master_cu
// Project Name: SPI-Design-and-Verification
// Versions: 1.0
// Description: 
// - Divided into 3 segments of FSM coding
//   - state registers (IDLE, RW, ADDR, DATA)
//   - next state transition logic 
//   - output logic
// 
//////////////////////////////////////////////////////////////////////////////////


module spi_master_cu (
    input clk,
    input rst_n,
    input start,
    input rw, // READ = 0, WRITE = 1
    output reg ready,
   
    // From Datapath
    input addr_MSBbit,
    input data_MSBbit,
    input sclk_cnt_done,
    input addr_bit_cnt_done,
    input data_bit_cnt_done,
    
    // To Datapath Unit
    output reg addr_load_en,
    output reg addr_shift_en,
    output reg data_load_en,
    output reg data_shift_en,
    
    // SPI Interface
    output reg sclk_enable,
    output reg CSB,
    output reg MOSI
    );
    
    parameter IDLE = 2'b00, RW = 2'b01, ADDR = 2'b10, DATA = 2'b11;
    reg [1:0] PS, NS;
    
    // state registers
    always@(posedge clk, negedge rst_n)
        if(!rst_n)
            PS <= IDLE;
        else
            PS <= NS;
            
    // next state logic
    always@(*) begin        
        case(PS)
            IDLE:
                if(start)
                    NS = RW;
                else
                    NS = IDLE;
            
            RW:
                if(sclk_cnt_done)
                    NS = ADDR;
                else
                    NS = RW;
        
            ADDR: 
                if(addr_bit_cnt_done) begin
                    if(rw)
                        NS = DATA;
                    else
                        NS = IDLE;
                end
                else
                    NS = ADDR;
            
            DATA:
                if(data_bit_cnt_done)
                    NS = IDLE;
                else
                    NS = DATA;
        endcase
    end
    
    // output logic
    always@(*) begin
        case(PS)
            IDLE: begin
                sclk_enable = 0;
                CSB = 1;
                MOSI = 0;
                
                ready = 1;
                data_load_en = 0;
                addr_load_en = 0;
                data_shift_en = 0;
                addr_shift_en = 0;
            end
            
            RW: begin
                sclk_enable = 1;
                CSB = 0;
                if(rw)
                    MOSI = 1;
                else
                    MOSI = 0;
                    
                ready = 0;
                data_load_en = 1;
                addr_load_en = 1;
                data_shift_en = 0;
                addr_shift_en = 0;
            end
            
            ADDR: begin
                sclk_enable = 1;
                CSB = 0;
                MOSI = addr_MSBbit; // push MSB first
                
                ready = 0;
                data_load_en = 0;
                addr_load_en = 0;
                data_shift_en = 0;
                addr_shift_en = 1;
            end
            
            DATA: begin
                sclk_enable = 1;
                CSB = 0;
                MOSI = data_MSBbit; // push MSB first
                    
                ready = 0;
                data_load_en = 0;
                addr_load_en = 0;
                data_shift_en = 1;
                addr_shift_en = 0;
            end
       endcase
   end
   
endmodule
