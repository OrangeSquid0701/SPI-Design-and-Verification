# SPI Protocol Overview
- Version 1.0 has the following features:
  - Each packet can be consist of ReadWrite, Address, Data
  - Configurable Address and Data Width
  - Generated SCLK with configurable clock divider

## Block Diagram
<div align="center">
<img width="339" height="149" alt="image" src="https://github.com/user-attachments/assets/350b954b-fd8f-4f61-aa71-3c6a1bf035a0" />
  <p><i>Figure 1: SPI Serial Transmission Timing Diagram</i></p>
</div>

<div align="center">
  <img width="1598" height="318" alt="Screenshot 2026-06-02 150209" src="https://github.com/user-attachments/assets/a42e69f8-87ac-46b0-97e1-b54e49e0fb86" />
  <p><i>Figure 2: SPI Master Transmission with Address and Data</i></p>
</div>

## File Directories
SPI Master
   - source
        - spi_master_top.v (CUDU connection)
        - spi_master_cu.v (FSM)
        - spi_master_du.v (Shift registers, Counters)
        - spi_clk_generator.v (Clock Divider)
   - simulation
        - spi_master_tb.v (Verilog testbench)

## Signal Description
1. spi_master_top.v [parameter ADDR_WIDTH, DATA_WIDTH, CLK_DIV]

| Signal Name | Direction | Width | Description |
| :--- | :---: | :---: | :--- |
| `clk` | Input | 1 | System Clock |
| `rst_n` | Input | 1 | Asynchronous Active Low Reset |
| `start` | Input | 1 | Enable SPI Protocol |
| `rw` | Input | 1 | Read = 0, Write = 1 |
| `tx_data` | Input | DATA_WIDTH | Parallel Data for transmitting to Slave |
| `rx_data` | Input | DATA_WIDTH | Parallel Data for receiving from Slave |
| `addr` | Input | ADDR_WIDTH | Address |
| `ready` | Output | 1 | System in IDLE state when HIGH and ready for operation|
| `MISO` | Input | 1 | Master In Slave Out |
| `SCLK` | Output | 1 | SPI Clock |
| `CSB` | Output | 1 | Active Low Chip Select |
| `MOSI` | Output | 1 | Master Out Slave In |

2. spi_clk_generator.v [parameter CLK_DIV]

| Signal Name | Direction | Width | Description |
| :--- | :---: | :---: | :--- |
| `clk` | Input | 1 | System Clock |
| `rst_n` | Input | 1 | Asynchronous Active Low Reset |
| `sclk_enable` | Input | 1 | Start to transmit SCLK signal |
| `SCLK` | Output | 1 | SCLK Signal |

3. spi_master_cu.v

| Signal Name | Direction | Width | Description |
| :--- | :---: | :---: | :--- |
| `clk` | Input | 1 | System Clock |
| `rst_n` | Input | 1 | Asynchronous Active Low Reset |
| `start` | Input | 1 | Enable SPI Protocol |
| `ready` | Output | 1 | System in IDLE state when HIGH and ready for operation|
| `rw_state` | Input | 1 | Stored state for rw |
| `addr_MSBbit` | Input | 1 | MSB address bit that will be sent through MOSI port |
| `data_MSBbit` | Input | 1 |  MSB data bit that will be sent through MOSI port |
| `align_done` | Input | 1 | Data Alignment with SCLK |
| `addr_done` | Input | 1 | Keep track of number of address bits sent out |
| `data_done` | Input | 1 | Keep track of number of data bits sent out |
| `rw_load_en` | Output | 1 | RW Load Enable |
| `addr_shift_en` | Output | 1 | Address Bit Shifting |
| `data_shift_en` | Output | 1 | Data Bit Shifting |
| `addr_load_en` | Output | 1 | Address Load Enable |
| `data_load_en` | Output | 1 | Data Load Enable |
| `sclk_enable` | Output | 1 | Start to transmit SCLK signal |
| `CSB` | Output | 1 | Active Low Chip Select |
| `MOSI` | Output | 1 | Master Out Slave In |
| `MISO` | Input | 1 | Master In Slave Out |

4. spi_master_du.v [parameter ADDR_WIDTH, DATA_WIDTH, CLK_DIV]

| Signal Name | Direction | Width | Description |
| :--- | :---: | :---: | :--- |
| `clk` | Input | 1 | System Clock |
| `rst_n` | Input | 1 | Asynchronous Active Low Reset |
| `rw` | Input | 1 | Read = 0, Write = 1 |
| `tx_data` | Input | DATA_WIDTH | Parallel Data for transmitting to Slave |
| `rx_data` | Input | DATA_WIDTH | Parallel Data for receiving from Slave |
| `addr` | Input | ADDR_WIDTH | Address |
| `sclk_enable` | Output | 1 | Start to transmit SCLK signal |
| `rw_load_en` | Input | 1 | RW Load Enable |
| `addr_shift_en` | Input | 1 | Address Bit Shifting |
| `data_shift_en` | Input | 1 | Data Bit Shifting |
| `addr_load_en` | Input | 1 | Address Load Enable |
| `data_load_en` | Input | 1 | Data Load Enable |
| `rw_state` | Output | 1 | Stored state for rw |
| `addr_MSBbit` | Output | 1 | MSB address bit that will be sent through MOSI port |
| `data_MSBbit` | Output | 1 |  MSB data bit that will be sent through MOSI port |
| `align_done` | Output | 1 | Data Alignment with SCLK |
| `addr_done` | Output | 1 | Keep track of number of address bits sent out |
| `data_done` | Output | 1 | Keep track of number of data bits sent out |

## Control Unit Description
<div align="center">
  <img width="797" height="549" alt="image" src="https://github.com/user-attachments/assets/74b6a638-0c33-4309-b54f-acd22edb5a36" />
  <p><i>Figure 3: State Diagram</i></p>
</div>

<div align="center">
  <p><b><i>Output from each state can be checked from "spi_master_cu.v" module</i></b></p>
</div>




