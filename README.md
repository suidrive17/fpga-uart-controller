# FPGA UART Controller

A parameterized UART communication controller implemented in SystemVerilog.

## Project Features

- [x] Configurable baud rate
- [x] UART transmitter (TX)
- [x] 8N1 transmission frame format
- [x] UART TX self-checking testbench
- [x] UART TX synthesis and timing analysis
- [ ] UART receiver (RX)
- [ ] TX/RX loopback verification
- [ ] FIFO buffering
- [ ] Physical FPGA verification

## Development Environment

- SystemVerilog
- AMD Vivado 2026.2
- Artix-7 (xc7a35tcpg236-1)
- Clock frequency: 100 MHz
- Baud rate: 9600

## UART TX Verification

All 9 directed test scenarios passed:

- Reset
- ASCII character transmission
- All-zero data
- All-one data
- Alternating bit patterns
- Data stability
- Transmission request while busy
- Reset during transmission and recovery
- Exact frame timing

### Simulation Waveforms

#### Complete testbench simulation

![Full simulation](docs/waveforms/uart_tx_full_simulation.png)

#### Transmission of ASCII 'H'

![Single UART frame](docs/waveforms/uart_tx_single_frame.png)

## Resource Utilization

| Resource | Post-synthesis | Post-implementation |
|---|---:|---:|
| LUTs | 26 | 25 |
| Registers | 30 | 30 |
| Slices | — | 12 |
| IOBs | 14 | 14 |
| Clock buffers | 1 | 1 |

## Timing Analysis

| Metric | Post-synthesis | Post-route |
|---|---:|---:|
| WNS | +5.953 ns | +5.955 ns |
| WHS | +0.156 ns | +0.267 ns |
| WPWS | +4.500 ns | +4.500 ns |

All reported internal timing checks passed with zero failing endpoints.

## Power Estimation

| Metric | Estimated value |
|---|---:|
| Total on-chip power | 71 mW |
| Static power | 70 mW |
| Dynamic power | 1 mW |

Power estimation confidence is low. Physical measurements have not been performed.

## Implementation Reports

- [Resource utilization](docs/reports/uart_tx_utilization.rpt)
- [Timing summary](docs/reports/uart_tx_timing.rpt)
- [Power analysis](docs/reports/uart_tx_power.rpt)
- [Design rule check](docs/reports/uart_tx_drc.rpt)

## Project Status

UART transmitter implemented and verified through behavioral simulation, synthesis and implementation.

Board-specific constraints and physical hardware verification are pending.

Next development stage: UART receiver.