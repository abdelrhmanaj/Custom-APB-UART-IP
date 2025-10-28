# APB UART IP Core - Course Project

## Project Overview
This project implements a custom **Universal Asynchronous Receiver Transmitter (UART) peripheral** wrapped with an **AMBA APB interface** for System-on-Chip (SoC) integration. The design provides register-based access for control, status, data transmission/reception, and baud rate configuration.

## Learning Objectives
- Design memory-mapped peripherals using AMBA APB protocol
- Implement register mapping for UART hardware control
- Handle write/read operations, status updates, and synchronization
- Integrate and test UART communication through bus interface

## Module Description

### 1. UART Receiver
- Detects start bit via falling edge detection
- Samples data bits using baud rate timing
- Implements Serial-In-Parallel-Out (SIPO) shift register
- Finite State Machine (FSM) for reception control
- Status signals: `rx_busy`, `rx_done`, `rx_error`

### 2. UART Transmitter
- Transmits data with start/stop bits
- Baud rate controlled transmission timing
- Bit selection logic for serial output
- Status signals: `tx_busy`, `tx_done`

### 3. APB UART Wrapper
- AMBA APB slave interface compliant
- Register file implementation
- Protocol handling for read/write operations
- Signal synchronization

## Register Map
All registers are 32-bit width:

| Address | Name       | Description                              |
|---------|------------|------------------------------------------|
| 0x0000  | CTRL_REG   | Control register (tx_en, rx_en, reset)  |
| 0x0001  | STATS_REG  | Status register (busy, done, error)     |
| 0x0002  | TX_DATA    | Transmit data register                  |
| 0x0003  | RX_DATA    | Receive data register                   |
| 0x0004  | BAUDIV     | Baud rate divisor [Bonus]               |

## APB Interface Signals
- `PCLK` - APB clock
- `PRESETn` - Active-low reset
- `PADDR[31:0]` - Address bus
- `PSEL` - Peripheral select
- `PENABLE` - Enable signal
- `PWRITE` - Write/read indicator
- `PWDATA[31:0]` - Write data bus
- `PRDATA[31:0]` - Read data bus
- `PREADY` - Transfer complete

## Operation Flow

### Transmission:
1. Assert `tx_rst` in CTRL_REG
2. Write data to TX_DATA register
3. Set `tx_en` bit in CTRL_REG
4. Monitor `tx_busy` and `tx_done` in STATS_REG

### Reception:
1. Assert `rx_rst` in CTRL_REG
2. Set `rx_en` bit in CTRL_REG
3. Monitor `rx_busy`, `rx_done`, and `rx_error` in STATS_REG
4. Read received data from RX_DATA register

## UART Frame Format
- **8-N-1 configuration**: 8 data bits, no parity, 1 stop bit
- **LSB first** transmission
- **Start bit**: logic 0
- **Stop bit**: logic 1
- **Idle state**: logic 1

## Deliverables

### 1. Documentation (PDF Report)
- Title Page & Introduction
- Design Analysis & State Diagrams
- Design Decisions & Verification Strategy
- Simulation Results & Conclusion

### 2. RTL Designs (Verilog)
- UART Transmitter
- UART Receiver  
- APB UART Wrapper

### 3. Testbenches (Verilog)
- Self-checking testbenches for all modules
- UART TX/RX testbenches
- APB UART wrapper testbench

## Simulation & Verification
- Testbenches include edge cases and error conditions
- Protocol compliance verification
- Timing analysis for baud rate accuracy
- Register access validation

## FPGA Implementation
- Synthesis and implementation scripts
- Timing constraints
- Resource utilization reports


