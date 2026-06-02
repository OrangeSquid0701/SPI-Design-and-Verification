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
    output reg ready,
   
    // From Datapath
    input rw_state,
    input addr_MSBbit,
    input data_MSBbit,
    input align_done,
    input addr_done,
    input data_done,
    
    // To Datapath Unit
    output reg rw_load_en,
    output reg addr_load_en,
    output reg addr_shift_en,
    output reg data_load_en,
    output reg data_shift_en,
    
    // SPI Interface
    output reg sclk_enable,
    output reg CSB,
    output reg MOSI,
    input MISO
    );
    
    parameter IDLE = 3'b000, START = 3'b001, RW = 3'b010, ADDR = 3'b011, DATA = 3'b100;
    reg [2:0] PS, NS;
    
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
                    NS = START;
                else
                    NS = IDLE;
                    
            START:
                NS = RW;
            
            RW:
                if(align_done)
                    NS = ADDR;
                else
                    NS = RW;
        
            ADDR: 
                if(addr_done) begin
                    if(rw_state)
                        NS = DATA;
                    else
                        NS = IDLE;
                end
                else
                    NS = ADDR;
            
            DATA:
                if(data_done)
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
                rw_load_en = 0;
                data_load_en = 0;
                addr_load_en = 0;
                data_shift_en = 0;
                addr_shift_en = 0;
            end
            
            START: begin
                sclk_enable = 0;
                CSB = 1;
                MOSI = 0;
                    
                ready = 1;
                rw_load_en = 1;
                data_load_en = 1;
                addr_load_en = 1;
                data_shift_en = 0;
                addr_shift_en = 0;
            end
            
            RW: begin
                sclk_enable = 1;
                CSB = 0;
                if(rw_state)
                    MOSI = 1;
                else
                    MOSI = 0;
                    
                ready = 0;
                rw_load_en = 0;
                data_load_en = 0;
                addr_load_en = 0;
                data_shift_en = 0;
                addr_shift_en = 0;
            end
            
            ADDR: begin
                sclk_enable = 1;
                CSB = 0;
                MOSI = addr_MSBbit; // push MSB first
                
                ready = 0;
                rw_load_en = 0;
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
                rw_load_en = 0;
                data_load_en = 0;
                addr_load_en = 0;
                data_shift_en = 1;
                addr_shift_en = 0;
            end
       endcase
   end
   
endmodule
