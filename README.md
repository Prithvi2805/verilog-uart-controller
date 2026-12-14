# Parameterized UART Controller (TX & RX) in Verilog

A synchronous Verilog HDL implementation and self-checking loopback verification of a **Universal Asynchronous Receiver-Transmitter (UART)** communication block (`UART_TX` and `UART_RX`).

## 🚀 Architecture & Design Highlights
* **Configurable Baud Rate (`clks_per_bit`):** Parameterized clock-divider counter (`clk_count`) allows flexible baud rate scaling across different system clock frequencies.
* **Single-Block Registered FSM:** Both `UART_TX` and `UART_RX` use a 5-state synchronous Finite State Machine (`idle`, `start_bit`, `data_bit`, `stop_bit`, `cleanup`) with non-blocking (`<=`) assignments to prevent combinational latches and ensure glitch-free serial outputs.
* **Serial Frame Format:** Supports standard **8N1** framing—1 Start Bit (`0`), 8 Data Bits transmitted LSB-first (`bit_index` `0` to `7`), and 1 Stop Bit (`1`).
* **Clean Handshake Pulses:** Dedicated `cleanup` states generate single-clock-cycle `tx_done` and `rx_done` completion flags.

## 📊 Verification & Loopback Testbench
Verified via a **UART Loopback Testbench (`tb_uart.v`)** wiring `UART_TX.tx` directly to `UART_RX.rx` via `tx_line`. The testbench uses clock-synchronized stimulus (`@(posedge clk)`), automatic event waiting (`wait(rx_done)`), and a self-checking scoreboard comparing transmitted vs. received bytes (`8'h29`), along with VCD waveform dumping (`uart.vcd`).

### Simulation Output:
```text
TEST PASSED: TX = 29, RX = 29
```
