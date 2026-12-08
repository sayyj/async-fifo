# Asynchronous FIFO

An asynchronous FIFO with separate read and write clocks, designed in Verilog and verified with testbenches.

## Files
- `async_fifo.v`: top-level FIFO
- `fifo_mem.v`: memory
- `wptr_full.v`: write pointer and full flag
- `rptr_empty.v`: read pointer and empty flag
- `sync_2ff.v`: two-flop synchronizer for crossing clock domains
- `async_fifo_tb.v`: testbench
- `async_fifo_demo_tb.v`: demo testbench that generates the waveform
- `fifo_demo.vcd`: simulation waveform (open in GTKWave)

## How to run

    iverilog -o fifo_sim async_fifo.v fifo_mem.v wptr_full.v rptr_empty.v sync_2ff.v async_fifo_tb.v
    vvp fifo_sim

## Simulation waveform

![FIFO waveform](images/fifo_waveform.png)

## Layout

![FIFO layout](images/fifo_layout.png)
