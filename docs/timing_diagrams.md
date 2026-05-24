# SPI Timing Diagrams

## Mode 0 (CPOL=0, CPHA=0) — 8-bit transfer

```
CS_N  ‾‾‾‾‾|_________________________________|‾‾‾‾‾
SCLK  _____|‾‾‾|___|‾‾‾|___|‾‾‾|___|‾‾‾|___|_____
MOSI  -----< B7 >< B6 >< B5 >< B4 >< B3 >...-----
MISO  -----< B7 >< B6 >< B5 >< B4 >< B3 >...-----
            ^   ^   ^   ^   ^   ^   ^   ^
            |   |   |   |   |   |   |   |
          setup samp  shift samp ...
```

- MOSI driven on falling edge (or before first rising edge)
- MISO sampled on rising edge

## Mode 1 (CPOL=0, CPHA=1)

```
CS_N  ‾‾‾‾‾|_________________________________|‾‾‾‾‾
SCLK  _____|‾‾‾|___|‾‾‾|___|‾‾‾|___|‾‾‾|___|_____
MOSI  ----------< B7 >< B6 >< B5 >...
MISO  ----------< B7 >< B6 >< B5 >...
                  ^       ^       ^
                  |       |       |
                samp    samp    samp
```

- MOSI driven on rising edge
- MISO sampled on falling edge

## Timing Parameters

| Parameter       | Symbol | Min  | Typical | Unit |
|----------------|--------|------|---------|------|
| CS setup time   | tCSS   | 1    | 2       | SCLK |
| CS hold time    | tCSH   | 1    | 1       | SCLK |
| MOSI setup      | tDS    | 5    | —       | ns   |
| MISO hold       | tDH    | 0    | —       | ns   |

## Clock Frequency

With `G_CLK_DIV = N` and a 100 MHz system clock:

```
f_SCLK = f_sys / (2 × N)
```

| G_CLK_DIV | f_SCLK   |
|-----------|----------|
| 5         | 10 MHz   |
| 10        | 5 MHz    |
| 25        | 2 MHz    |
| 50        | 1 MHz    |
| 100       | 500 kHz  |
