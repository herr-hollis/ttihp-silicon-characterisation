# SPDX-FileCopyrightText: © 2026 Hollis Francis
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Timer, RisingEdge


async def reset(dut):
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 5)


@cocotb.test()
async def test_ring_toggles(dut):
    """With the ring enabled, the divided output (/64) must toggle many times."""
    cocotb.start_soon(Clock(dut.clk, 20, "ns").start())
    await reset(dut)
    dut.ui_in.value = 0b0010  # ring_en=1, div_sel=0 (/64)
    await Timer(200, "ns")  # let the ring start up
    toggles = 0
    last = int(dut.uio_out.value) >> 1 & 1
    for _ in range(2000):  # 2 us of simulated time, sampled every 1 ns
        await Timer(1, "ns")
        cur = int(dut.uio_out.value) >> 1 & 1
        if cur != last:
            toggles += 1
            last = cur
    dut._log.info(f"div_out toggles in 2 us: {toggles}")
    # The /64 tap of a roughly 1.7 GHz ring toggles about 2*27 MHz*2 us = 107 times
    assert 60 < toggles < 160, f"unexpected toggle count {toggles}"


@cocotb.test()
async def test_gate_count_zero_when_ring_off(dut):
    """Ring off: a full measurement runs, gate_done goes high and the count is 0."""
    cocotb.start_soon(Clock(dut.clk, 20, "ns").start())
    await reset(dut)
    dut.ui_in.value = 0b0000  # ring off
    assert int(dut.uio_out.value) & 1 == 0, "gate_done should be low before a measurement"
    dut.ui_in.value = 0b0001  # gate_start rising edge
    await ClockCycles(dut.clk, 3)
    dut.ui_in.value = 0b0000
    await ClockCycles(dut.clk, 65536 + 1024 + 40)
    assert int(dut.uio_out.value) & 1 == 1, "gate_done never went high"
    dut.ui_in.value = 0b00000
    await Timer(1, "ns")
    low = int(dut.uo_out.value)
    dut.ui_in.value = 0b10000  # byte_sel=1
    await Timer(1, "ns")
    high = int(dut.uo_out.value)
    assert (high << 8 | low) == 0, f"count should be 0, got {high << 8 | low}"
