# Basys-3 8-bit UART

A compact Verilog UART example for the Digilent Basys-3 board (100 MHz board clock). It sends an 8-bit byte when the debounced center button is pressed and displays the most recently received byte on the LEDs. TX and RX are wired together internally for a local loopback demonstration; connect a UART adapter and adjust the top-level wiring for external serial communication.

## Toolchain note

Basys-3 uses a Xilinx Artix-7 FPGA. Use **Xilinx Vivado** to synthesize and program this board. Intel Quartus Prime is for Intel FPGA devices and does not target Basys-3.

## Files

- `uart_top.v` — board-level demonstration top
- `uart_tx.v` — 8-N-1 UART transmitter
- `uart_rx.v` — 8-N-1 UART receiver with 16× oversampling
- `baud_tick_gen.v` — fractional accumulator generating a 16× baud enable
- `debouncer.v` — synchronized, debounced push-button input
- `tb_uart_loopback.v` — simulation example
- `basys3_uart.xdc` — basic Basys-3 clock, button, LED, and UART pin constraints

## Serial format

115200 baud, 8 data bits, no parity, 1 stop bit (8-N-1). The baud tick generator uses a fractional accumulator to keep the average tick rate close to 16 × 115200 Hz from the 100 MHz board clock.

## Build

Create a Vivado RTL project for the Basys-3, add the Verilog files and `basys3_uart.xdc`, select `uart_top` as the top module, then synthesize, implement, and program the board. Confirm that the XDC matches your board revision and intended UART connection before programming. For external serial communication, connect the board's USB-UART interface to the top-level `uart_tx_pin` and `uart_rx_pin` ports; the included top ties TX to RX internally as a loopback demo.

Run the simulation with Icarus Verilog:

```sh
iverilog -g2012 -o sim baud_tick_gen.v uart_tx.v uart_rx.v debouncer.v uart_top.v tb_uart_loopback.v
vvp sim
```

The testbench overrides the clock/baud parameters for a short simulation and checks the transmitter/receiver loopback. This is an educational starter example; confirm pin assignments, clock constraints, and board-specific UART routing in Vivado before use.
