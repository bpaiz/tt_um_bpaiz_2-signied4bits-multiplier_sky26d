# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles


@cocotb.test()
async def test_project(dut):

    dut._log.info("Start")

    # Clock de 100 kHz
    clock = Clock(dut.clk, 10, unit="us")
    cocotb.start_soon(clock.start())

    # Reset
    dut._log.info("Reset")
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0

    await ClockCycles(dut.clk, 10)

    dut.rst_n.value = 1

    dut._log.info("Testing all signed combinations")

    for a in range(-8, 8):
        for b in range(-8, 8):

            # Convertir a complemento a dos de 4 bits
            a4 = a & 0xF
            b4 = b & 0xF

            dut.ui_in.value = (b4 << 4) | a4

            await ClockCycles(dut.clk, 1)

            expected = a * b

            # Interpretar salida como signed de 8 bits
            result = dut.uo_out.value.integer

            if result >= 128:
                result -= 256

            dut._log.info(
                f"A={a:2d} B={b:2d} Expected={expected:3d} Got={result:3d}"
            )

            assert result == expected, (
                f"FAIL: A={a}, B={b}, "
                f"Expected={expected}, Got={result}"
            )

    dut._log.info("PASS: All 256 combinations verified")
