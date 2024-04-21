#-----------------------------------------------------------------------------
# Expansion Subsystem cocoTB script
# A joint work commissioned on behalf of SoC Labs, under Arm Academic Access license.
#
# Contributors
#
# Daniel Newbrook (d.newbrook@soton.ac.uk)
# 
# Copyright � 2021-4, SoC Labs (www.soclabs.org)
#-----------------------------------------------------------------------------
# CocoTB Testcases:
#   SRAM_0_test_write
#   SRAM_0_test_write_words
#   SRAM_1_test_write
#   SRAM_1_test_write_words
#   DMA350_detect
#   DMA350_basic_transfer

import itertools
import logging
import os
from numpy import random
import numpy as np

import cocotb
import dma350
import dma350_regtype
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer, ClockCycles
from cocotb.regression import TestFactory

from cocotbext.axi import AxiBus, AxiMaster, AxiRam, AxiBurstType, AxiSlave


SRAM_0_BASE_ADDR = 0x60000000
SRAM_1_BASE_ADDR = 0x60040000
SRAM_0_BASE_ADDR_HI = 0x68000000
SRAM_1_BASE_ADDR_HI = 0x68040000
EXT_SRAM_BASE_ADDR = 0x00000000

class TB:
    def __init__(self,dut):
        self.dut = dut

        self.log = logging.getLogger("cocotb.tb")
        self.log.setLevel(logging.DEBUG)

        cocotb.start_soon(Clock(dut.sys_clk, 1.25, units="ns").start())
        cocotb.start_soon(Clock(dut.exp_clk, 1, units="ns").start())
        self.axi_master = AxiMaster(AxiBus.from_prefix(dut,"AXI_EXP_SS"), dut.sys_clk, dut.resetn, reset_active_level=False)
        self.axi_ram= AxiRam(AxiBus.from_prefix(dut,"AXI_SYS"), dut.sys_clk, dut.expresetn, reset_active_level=False, size=2**32)
        self.axi_ram.write_if.log.setLevel(logging.DEBUG)
        self.axi_ram.read_if.log.setLevel(logging.DEBUG)
    def set_idle_generator(self, generator=None):
        if generator:
            self.axi_master.write_if.aw_channel.set_pause_generator(generator())
            self.axi_master.write_if.w_channel.set_pause_generator(generator())
            self.axi_master.read_if.ar_channel.set_pause_generator(generator())
            self.axi_ram.write_if.b_channel.set_pause_generator(generator())
            self.axi_ram.read_if.r_channel.set_pause_generator(generator())

    def set_backpressure_generator(self, generator=None):
        if generator:
            self.axi_master.write_if.b_channel.set_pause_generator(generator())
            self.axi_master.read_if.r_channel.set_pause_generator(generator())
            self.axi_ram.write_if.aw_channel.set_pause_generator(generator())
            self.axi_ram.write_if.w_channel.set_pause_generator(generator())
            self.axi_ram.read_if.ar_channel.set_pause_generator(generator())

    async def cycle_reset(self):
        self.dut.resetn.setimmediatevalue(1)
        self.dut.expresetn.setimmediatevalue(1)
        await RisingEdge(self.dut.exp_clk)
        self.dut.expresetn.setimmediatevalue(0)
        await RisingEdge(self.dut.sys_clk)
        self.dut.resetn.value = 0
        await RisingEdge(self.dut.sys_clk)
        await RisingEdge(self.dut.sys_clk)
        self.dut.resetn.value = 1
        await RisingEdge(self.dut.exp_clk)
        self.dut.expresetn.setimmediatevalue(1)
        await RisingEdge(self.dut.sys_clk)
        await self.set_power_on()

    async def set_power_on(self):
        self.dut.exp_clken.setimmediatevalue(1)
        self.dut.CSYSREQ_CD_sys.setimmediatevalue(1)
        self.dut.CSYSREQ_CD_exp.setimmediatevalue(1)
        await RisingEdge(self.dut.sys_clk)

    async def delay(self, cycle):
        for i in range(cycle):
            await RisingEdge(self.dut.sys_clk)


async def init_sram(dut, tb, base_addr):
    data = bytearray([0]*2048)
    await tb.axi_master.write(base_addr, data)
    await tb.axi_master.write(base_addr+2048, data)
    await tb.axi_master.write(base_addr+4096, data)
    await tb.axi_master.write(base_addr+6144, data)
    await tb.axi_master.write(base_addr+8192, data)
    await tb.axi_master.write(base_addr+10240, data)
    await tb.axi_master.write(base_addr+12288, data)
    await tb.axi_master.write(base_addr+14336, data)

    await RisingEdge(dut.sys_clk)

async def init_sram_random(dut, tb, base_addr):
    data = random.bytes(2048)
    await tb.axi_master.write(base_addr, data)
    await tb.axi_master.write(base_addr+2048, data)
    await tb.axi_master.write(base_addr+4096, data)
    await tb.axi_master.write(base_addr+6144, data)
    await tb.axi_master.write(base_addr+8192, data)
    await tb.axi_master.write(base_addr+10240, data)
    await tb.axi_master.write(base_addr+12288, data)
    await tb.axi_master.write(base_addr+14336, data)

    await RisingEdge(dut.sys_clk)

async def init_ext_sram_random(dut, tb, base_addr):
    data = random.bytes(2048)
    tb.axi_ram.write(base_addr, data)
    tb.axi_ram.write(base_addr+2048, data)
    tb.axi_ram.write(base_addr+4096, data)
    tb.axi_ram.write(base_addr+6144, data)
    tb.axi_ram.write(base_addr+8192, data)
    tb.axi_ram.write(base_addr+10240, data)
    tb.axi_ram.write(base_addr+12288, data)
    tb.axi_ram.write(base_addr+14336, data)

    await RisingEdge(dut.sys_clk)


async def init_sram_incr(dut, tb, base_addr):
    data = bytearray(range(256))
    for i in range(64):
        await tb.axi_master.write(base_addr+i*256, data)

    await RisingEdge(dut.sys_clk)

async def SRAM_test_write(dut, tb, base_addr, byte_lanes, size):
    for length in list(range(1, byte_lanes*2))+[8192]:
        for offset in list(range(byte_lanes))+list(range(8192-byte_lanes, 8192)):
            tb.log.info("length %d, offset %d", length, offset)
            addr = offset + base_addr
            test_data = bytearray([x % 256 for x in range(length)])

            await tb.axi_master.write(addr, test_data, size=size)
            data = await tb.axi_master.read(addr, length)
            assert data.data == test_data

    await RisingEdge(dut.sys_clk)
    await RisingEdge(dut.sys_clk)

async def SRAM_test_write_words(dut, tb, base_addr, byte_lanes, size):
    for length in list(range(1, 4)):
        for offset in list(range(byte_lanes)):
            tb.log.info("length %d, offset %d", length, offset)
            addr = offset + base_addr

            test_data = bytearray([x % 256 for x in range(length)])
            event = tb.axi_master.init_write(addr, test_data)
            await event.wait()
            data = await tb.axi_master.read(addr, length)
            assert  data.data == test_data

            test_data = bytearray([x % 256 for x in range(length)])
            await tb.axi_master.write(addr, test_data)
            data = await tb.axi_master.read(addr, length)
            assert data.data == test_data

            test_data = [x * 0x1001 for x in range(length)]
            await tb.axi_master.write_words(addr, test_data)
            data = await tb.axi_master.read_words(addr, length)
            assert data == test_data

            test_data = [x * 0x10200201 for x in range(length)]
            await tb.axi_master.write_dwords(addr, test_data)
            data = await tb.axi_master.read_dwords(addr, length)
            assert data == test_data

            test_data = [x * 0x1020304004030201 for x in range(length)]
            await tb.axi_master.write_qwords(addr, test_data)
            data = await tb.axi_master.read_qwords(addr, length)
            assert data == test_data

            test_data = 0x01*length
            await tb.axi_master.write_byte(addr, test_data)
            data = await tb.axi_master.read_byte(addr)
            assert  data == test_data

            test_data = 0x1001*length
            await tb.axi_master.write_word(addr, test_data)
            data = await tb.axi_master.read_word(addr)
            assert data == test_data

            test_data = 0x10200201*length
            await tb.axi_master.write_dword(addr, test_data)
            data = await tb.axi_master.read_dword(addr)
            assert data == test_data

            test_data = 0x1020304004030201*length
            await tb.axi_master.write_qword(addr, test_data)
            data = await tb.axi_master.read_qword(addr)
            assert data == test_data

    await RisingEdge(dut.sys_clk)
    await RisingEdge(dut.sys_clk)


@cocotb.test()
async def SRAM_0_test_write(dut, idle_inserter=None, backpressure_inserter=None, size=None):
    tb = TB(dut)
    byte_lanes = tb.axi_master.write_if.byte_lanes
    max_burst_size = tb.axi_master.write_if.max_burst_size

    if size is None:
        size = max_burst_size

    await tb.cycle_reset()
    tb.set_idle_generator(idle_inserter)
    tb.set_backpressure_generator(backpressure_inserter)
    await init_sram(dut, tb, SRAM_0_BASE_ADDR)
    await SRAM_test_write(dut,tb, SRAM_0_BASE_ADDR, byte_lanes, size)

@cocotb.test()
async def SRAM_0_test_write_words(dut, idle_inserter=None, backpressure_inserter=None, size=None):
    tb = TB(dut)
    byte_lanes = tb.axi_master.write_if.byte_lanes
    max_burst_size = tb.axi_master.write_if.max_burst_size

    if size is None:
        size = max_burst_size

    await tb.cycle_reset()
    tb.set_idle_generator(idle_inserter)
    tb.set_backpressure_generator(backpressure_inserter)
    await init_sram(dut, tb, SRAM_0_BASE_ADDR)
    await SRAM_test_write_words(dut,tb, SRAM_0_BASE_ADDR, byte_lanes, size)

@cocotb.test()
async def SRAM_1_test_write(dut, idle_inserter=None, backpressure_inserter=None, size=None):
    tb = TB(dut)
    byte_lanes = tb.axi_master.write_if.byte_lanes
    max_burst_size = tb.axi_master.write_if.max_burst_size

    if size is None:
        size = max_burst_size

    await tb.cycle_reset()
    tb.set_idle_generator(idle_inserter)
    tb.set_backpressure_generator(backpressure_inserter)
    await init_sram(dut, tb, SRAM_1_BASE_ADDR)
    await SRAM_test_write(dut,tb, SRAM_1_BASE_ADDR, byte_lanes, size)

@cocotb.test()
async def SRAM_1_test_write_words(dut, idle_inserter=None, backpressure_inserter=None, size=None):
    tb = TB(dut)
    byte_lanes = tb.axi_master.write_if.byte_lanes
    max_burst_size = tb.axi_master.write_if.max_burst_size

    if size is None:
        size = max_burst_size

    await tb.cycle_reset()
    tb.set_idle_generator(idle_inserter)
    tb.set_backpressure_generator(backpressure_inserter)
    await init_sram(dut, tb, SRAM_1_BASE_ADDR)
    await SRAM_test_write_words(dut,tb, SRAM_1_BASE_ADDR, byte_lanes, size)

@cocotb.test()
async def DMA350_detect(dut, idle_inserter=None, backpressure_inserter=None, size=None):
    tb = TB(dut)
    await tb.cycle_reset()
    await RisingEdge(dut.sys_clk)
    await RisingEdge(dut.sys_clk)
    IIDR = await  dma350.AdaGetIIDR(dut,tb)
    assert IIDR == 0x3A00043b
    num_ch = await dma350.AdaGetChNum(dut,tb)
    tb.log.info("Number of DMA channels: %d",num_ch)

@cocotb.test()
async def DMA350_basic_transfer(dut, idle_inserter=None, backpressure_inserter=None, size=None):
    transactions = 0x1FF
    tb = TB(dut)
    await tb.cycle_reset()
    await RisingEdge(dut.sys_clk)
    await RisingEdge(dut.sys_clk)
    await init_sram_random(dut, tb, SRAM_0_BASE_ADDR)
    await init_sram(dut, tb, SRAM_1_BASE_ADDR)
    await dma350.AdaSetSourceAddress(dut, tb, 0, SRAM_0_BASE_ADDR)
    await dma350.AdaSetDestAddress(dut, tb, 0, SRAM_1_BASE_ADDR)
    await dma350.AdaSetTranSize(dut, tb, 0, transactions, transactions)
    await dma350.AdaSetChControl(dut, tb, 0, dma350_regtype.TRANSIZE_type.bits128, 15, dma350_regtype.XYTYPE_type.cont, dma350_regtype.XYTYPE_type.dis, 0, 0, 0, 0, 0, 0, 0, 0)
    await dma350.AdaSetIntrEn(dut, tb, 0, 0x1, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0)
    await dma350.AdaSetChDESTRANSCFG(dut, tb, 0, 0x4, 0x4, 0x0, 0x1, 0x0, 0xF)
    await dma350.AdaSetChSRCTRANSCFG(dut, tb, 0, 0x4, 0x4, 0x0, 0x1, 0x0, 0xF)
    await dma350.AdaSetChXADDRINC(dut, tb, 0, 0x1, 0x1)
    await dma350.AdaGetIntrEn(dut, tb, 0)
    tstart=cocotb.utils.get_sim_time('ns')
    await dma350.AdaEnable(dut, tb, 0)
    ch_enabled = 1
    while ch_enabled == 1:
        ch_enabled = dut.u_DMA350.ch_enabled.value
        await ClockCycles(dut.sys_clk, 1)
    tend = cocotb.utils.get_sim_time('ns')
    ch_stat = await dma350.AdaGetStatus(dut, tb, 0)
    n_cycles = (tend-tstart)/(transactions)
    tb.log.info("Tstart: " + str(tstart) + " Tend: " + str(tend))
    tb.log.info("Average no of clocks per transaction = " + str(n_cycles))
    bandwidth = 128*transactions/(tend-tstart)
    tb.log.info("Bandwidth of DMA transfer = " + str(bandwidth) + " Gbps")


@cocotb.test()
async def DMA350_to_external_SRAM(dut, idle_inserter=None, backpressure_inserter=None, size=None):
    transactions = 0x1FF
    tb = TB(dut)
    await tb.cycle_reset()
    await RisingEdge(dut.sys_clk)
    await RisingEdge(dut.sys_clk)
    await init_sram_random(dut, tb, SRAM_0_BASE_ADDR)
    await dma350.AdaSetSourceAddress(dut, tb, 0, SRAM_0_BASE_ADDR)
    await dma350.AdaSetDestAddress(dut, tb, 0, EXT_SRAM_BASE_ADDR)
    await dma350.AdaSetTranSize(dut, tb, 0, transactions, transactions)
    await dma350.AdaSetChControl(dut, tb, 0, dma350_regtype.TRANSIZE_type.bits128, 15, dma350_regtype.XYTYPE_type.cont, dma350_regtype.XYTYPE_type.dis, 0, 0, 0, 0, 0, 0, 0, 0)
    await dma350.AdaSetIntrEn(dut, tb, 0, 0x1, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0)
    await dma350.AdaSetChDESTRANSCFG(dut, tb, 0, 0x4, 0x4, 0x0, 0x1, 0x0, 0xF)
    await dma350.AdaSetChSRCTRANSCFG(dut, tb, 0, 0x4, 0x4, 0x0, 0x1, 0x0, 0xF)
    await dma350.AdaSetChXADDRINC(dut, tb, 0, 0x1, 0x1)
    await dma350.AdaGetIntrEn(dut, tb, 0)
    tstart=cocotb.utils.get_sim_time('ns')
    await dma350.AdaEnable(dut, tb, 0)
    tb.log.info("DMA Transfer started")
    ch_enabled = 1
    while ch_enabled == 1:
        ch_enabled = dut.u_DMA350.ch_enabled.value
        await ClockCycles(dut.sys_clk, 1)
    tb.log.info("DMA Transfer finished")
    tend = cocotb.utils.get_sim_time('ns')
    ch_stat = await dma350.AdaGetStatus(dut, tb, 0)
    n_cycles = (tend-tstart)/(transactions)
    tb.log.info("Tstart: " + str(tstart) + " Tend: " + str(tend))
    tb.log.info("Average no of clocks per transaction = " + str(n_cycles))
    bandwidth = 128*transactions/(tend-tstart)
    tb.log.info("Bandwidth of DMA transfer = " + str(bandwidth) + " Gbps")

@cocotb.test()
async def DMA350_from_external_SRAM(dut, idle_inserter=None, backpressure_inserter=None, size=None):
    transactions = 0x1FF
    tb = TB(dut)
    await tb.cycle_reset()
    await RisingEdge(dut.sys_clk)
    await RisingEdge(dut.sys_clk)
    await init_ext_sram_random(dut, tb, EXT_SRAM_BASE_ADDR)
    await dma350.AdaSetSourceAddress(dut, tb, 0, EXT_SRAM_BASE_ADDR)
    await dma350.AdaSetDestAddress(dut, tb, 0, SRAM_0_BASE_ADDR)
    await dma350.AdaSetTranSize(dut, tb, 0, transactions, transactions)
    await dma350.AdaSetChControl(dut, tb, 0, dma350_regtype.TRANSIZE_type.bits128, 15, dma350_regtype.XYTYPE_type.cont, dma350_regtype.XYTYPE_type.dis, 0, 0, 0, 0, 0, 0, 0, 0)
    await dma350.AdaSetIntrEn(dut, tb, 0, 0x1, 0x1, 0x0, 0x0, 0x0, 0x0, 0x0)
    await dma350.AdaSetChDESTRANSCFG(dut, tb, 0, 0x4, 0x4, 0x0, 0x1, 0x0, 0xF)
    await dma350.AdaSetChSRCTRANSCFG(dut, tb, 0, 0x4, 0x4, 0x0, 0x1, 0x0, 0xF)
    await dma350.AdaSetChXADDRINC(dut, tb, 0, 0x1, 0x1)
    await dma350.AdaGetIntrEn(dut, tb, 0)
    tstart=cocotb.utils.get_sim_time('ns')
    await dma350.AdaEnable(dut, tb, 0)
    tb.log.info("DMA Transfer started")
    ch_enabled = 1
    while ch_enabled == 1:
        ch_enabled = dut.u_DMA350.ch_enabled.value
        await ClockCycles(dut.sys_clk, 1)
    tb.log.info("DMA Transfer finished")
    tend = cocotb.utils.get_sim_time('ns')
    ch_stat = await dma350.AdaGetStatus(dut, tb, 0)
    n_cycles = (tend-tstart)/(transactions)
    tb.log.info("Tstart: " + str(tstart) + " Tend: " + str(tend))
    tb.log.info("Average no of clocks per transaction = " + str(n_cycles))
    bandwidth = 128*transactions/(tend-tstart)
    tb.log.info("Bandwidth of DMA transfer = " + str(bandwidth) + " Gbps")


