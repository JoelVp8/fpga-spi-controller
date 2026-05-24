# FPGA VHDL SPI Master Controller

A configurable SPI master controller implemented in VHDL, supporting all four SPI modes (CPOL/CPHA). Designed for Xilinx FPGAs and verified with a GHDL testbench.

## Features

- All 4 SPI modes via `G_CPOL` / `G_CPHA` generics
- Configurable data width (default 8-bit)
- Configurable clock divider (`G_CLK_DIV`)
- Single-cycle `done` pulse and `busy` status
- Active-low chip select with automatic assertion
- Clean FSM: IDLE → TRANSFER → DONE

## SPI Modes

| Mode | CPOL | CPHA | SCLK Idle | Sample Edge |
|------|------|------|-----------|-------------|
| 0    | 0    | 0    | Low       | Rising      |
| 1    | 0    | 1    | Low       | Falling     |
| 2    | 1    | 0    | High      | Falling     |
| 3    | 1    | 1    | High      | Rising      |

## Directory Structure

```
fpga-vhdl-spi-controller/
├── src/
│   └── spi_master.vhd        # RTL implementation
├── tb/
│   └── spi_master_tb.vhd     # Self-checking testbench
├── constraints/
│   └── nexys4_ddr.xdc        # Xilinx pin constraints
└── docs/
    └── timing_diagrams.md    # Timing reference
```

## Generics

| Generic    | Type     | Default | Description                          |
|------------|----------|---------|--------------------------------------|
| G_CLK_DIV  | positive | 50      | sys_clk cycles per SCLK half-period  |
| G_BITS     | positive | 8       | Bits per SPI transaction             |
| G_CPOL     | std_logic| '0'     | Clock polarity                       |
| G_CPHA     | std_logic| '0'     | Clock phase                          |

## Port Description

| Port      | Dir | Width  | Description                    |
|-----------|-----|--------|--------------------------------|
| clk       | in  | 1      | System clock                   |
| rst_n     | in  | 1      | Async reset, active low        |
| start     | in  | 1      | Pulse high to begin transfer   |
| tx_data   | in  | G_BITS | Data to transmit (MSB first)   |
| rx_data   | out | G_BITS | Data received (valid on done)  |
| busy      | out | 1      | High during transfer           |
| done      | out | 1      | Single-cycle pulse when done   |
| o_sclk    | out | 1      | SPI clock                      |
| o_mosi    | out | 1      | Master Out Slave In            |
| i_miso    | in  | 1      | Master In Slave Out            |
| o_cs_n    | out | 1      | Chip select, active low        |

## Usage Example

```vhdl
spi_inst : entity work.spi_master
    generic map (
        G_CLK_DIV => 50,   -- 100 MHz / (2*50) = 1 MHz SPI clock
        G_BITS    => 8,
        G_CPOL    => '0',
        G_CPHA    => '0'
    )
    port map (
        clk     => sys_clk,
        rst_n   => rst_n,
        start   => spi_start,
        tx_data => spi_tx,
        rx_data => spi_rx,
        busy    => spi_busy,
        done    => spi_done,
        o_sclk  => SPI_CLK,
        o_mosi  => SPI_MOSI,
        i_miso  => SPI_MISO,
        o_cs_n  => SPI_CS_N
    );
```

## Simulation

```bash
ghdl -a src/spi_master.vhd
ghdl -a tb/spi_master_tb.vhd
ghdl -e spi_master_tb
ghdl -r spi_master_tb --vcd=wave.vcd
gtkwave wave.vcd
```

## Synthesis

Open Vivado, create a project targeting your FPGA, add `src/spi_master.vhd` as a design source and `constraints/nexys4_ddr.xdc` as a constraint file.

## Resource Utilization (Artix-7, post-synthesis)

| Resource | Used |
|----------|------|
| LUTs     | 42   |
| FFs      | 35   |
| IOBs     | 6    |

## License

MIT
