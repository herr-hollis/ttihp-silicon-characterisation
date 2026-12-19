<!---

This file is used to generate your project datasheet. Please fill in the information below and delete any unused
sections.

You can also include images in this folder and reference them in the markdown. Each image must be less than
512 kb in size, and the combined size of all images must be less than 1 MB.
-->

## How it works

This is a silicon characterisation chip for IHP's open SG13CMOS5L process. It measures gate delay, its temperature dependence and within-die variation directly on silicon. 

1. **Ring-oscillator bank.** Several ring oscillators with different stage counts, built from hand-instantiated inverters. One is selected at a time. An on-chip divider brings its frequency down to something the pins and the demo board can read.
2. **Shared counter.** Counts oscillator cycles over a gate window set by the chip clock. The result is shifted out on the output pins, so frequency = count / gate time.
3. **Mismatch array.** Several identical oscillators placed side by side. Differences in their frequencies show random variation across the die.
4. **Adder loops.** An 8-bit ripple-carry adder and an 8-bit carry-select adder, each wired into a self-oscillating loop. The loop frequency gives the adder's propagation delay. A short loop without an adder gives the baseline, so the loop overhead can be subtracted. Loops are used because the clock input is limited to 66.5 MHz.
5. **Jitter sampler.** One fast oscillator sampled by a slower clock, with the raw bits sent out for offline analysis. No security claims are made.
6. **Delay line.** A short delay line with capture flip-flops, to time edges with finer resolution than the counter. It is included only if area allows.

## How to test

1. Apply the clock and release reset (`rst_n` low, then high).
2. Choose a block and an oscillator with the input pins (pin map: TBD).
3. Start a gate window and wait for it to finish.
4. Read the counter value from the output pins, byte by byte (TBD).
5. Compute frequency = count / gate time, and delay from the stage count.
6. For temperature runs: put a reference thermometer on the package, warm the chip gently and repeat the measurement at each temperature.

The pin assignment and read-out protocol will be filled in when the design is frozen.

## External hardware

- Tiny Tapeout demo board with its RP2040, which runs the measurement script and logs the data.
- A reference thermometer or thermocouple on the package.
- For temperature sweeps: a gentle heat source, kept well below the package's temperature limit, and a sealed cold pack. Keep the cold pack in a bag to avoid condensation on the board.
