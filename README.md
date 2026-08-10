# FIFO Functional Verification

A self-checking Verilog testbench verifying the functional correctness of a synchronous FIFO design, simulated with Icarus Verilog and inspected with GTKWave.

## Overview

This project verifies a parameterized FIFO (`DATA_WIDTH=8`, `DEPTH=8`) previously implemented and physically signed off in a separate RTL-to-GDSII project ([fifo-pd](https://github.com/Krishikoradia)). Rather than relying on visual waveform inspection alone, the testbench programmatically checks expected vs. actual behavior and reports a pass/fail result for each test.

## What's Verified

| Test | Description | Result |
|---|---|---|
| 1 | FIFO reports `empty` immediately after reset | PASS |
| 2 | A written byte (`0xA5`) is correctly read back | PASS |
| 3 | FIFO correctly reports `full` after 8 writes (its full depth) | PASS |
| 4 | A write attempted while `full` is safely ignored (no data corruption) | PASS |
| 5 | All 8 entries are read back in the exact order they were written (true FIFO ordering) | PASS |
| 6 | FIFO correctly reports `empty` again after a full drain | PASS |

**All 6 tests pass**, including the deliberate overflow-write attempt (Test 4) — confirmed by the fact that the invalid `0xFF` value written while full never appears anywhere in the read-back sequence.

## Waveform

![FIFO waveform showing write, overflow attempt, and drain sequence](docs/fifo_waveform.png)

The trace shows, left to right: an initial single write/read of `0xA5`, then the FIFO being filled with `0x00`–`0x07` followed immediately by the rejected `0xFF` overflow write, and finally the complete drain reading back `0x00`–`0x07` in order — with `0xFF` never appearing, confirming the overflow protection works correctly.

## Running It Yourself

Requires [Icarus Verilog](http://iverilog.icarus.com/) and [GTKWave](http://gtkwave.sourceforge.net/):

```bash
iverilog -o sim/fifo_sim src/fifo.v sim/fifo_tb.v
vvp sim/fifo_sim
gtkwave sim/fifo_wave.vcd
```

## Files

```
.
├── src/
│   └── fifo.v          # Design under test (DUT)
├── sim/
│   └── fifo_tb.v        # Self-checking testbench
├── docs/
│   └── fifo_waveform.png
└── README.md
```
