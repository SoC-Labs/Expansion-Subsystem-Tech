#-----------------------------------------------------------------------------
# DMA350 CocoTB library 
# A joint work commissioned on behalf of SoC Labs, under Arm Academic Access license.
#
# Contributors
#
# Daniel Newbrook (d.newbrook@soton.ac.uk)
# 
# Copyright � 2021-4, SoC Labs (www.soclabs.org)
#-----------------------------------------------------------------------------
# Available functions
#   AdaGetChNum
#   AdaGetIIDR
#   AdaSetSourceAddress
#   AdaSetDestAddress
#   AdaSetTranSize
#   AdaSetChControl
#   AdaSetChDESTRANSCFG
#   AdaSetChSRCTRANSCFG
#   AdaSetChXADDRINC
#   AdaEnable
#   AdaGetEnable
#   AdaGetStatus
#   AdaSetIntrEn
#   AdaGetIntrEn

import itertools
import logging
import os
from numpy import random
import numpy as np

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
from cocotb.regression import TestFactory

from cocotbext.axi import AxiBus, AxiMaster, AxiBurstType

DMA350_BASE = 0x600C0000

DMASECCFG_S_BASE    =   DMA350_BASE + 0x0000
DMASECCTRL_S_BASE   =   DMA350_BASE + 0x0100
DMANSECCTRL_S_BASE  =   DMA350_BASE + 0x0200
DMAINFO_S_BASE      =   DMA350_BASE + 0x0F00
DMACH0_S_BASE       =   DMA350_BASE + 0x1000
DMACH1_S_BASE       =   DMA350_BASE + 0x1100



async def AdaGetChNum(dut, tb):
    DMA_BUILDCFG0 = await tb.axi_master.read_dword(DMAINFO_S_BASE+0xB0)
    await RisingEdge(dut.sys_clk)
    await RisingEdge(dut.sys_clk)
    num_ch = DMA_BUILDCFG0 & 0x1F8
    num_ch = num_ch >> 4
    return num_ch + 1
async def AdaGetIIDR(dut,tb):
    IIDR = await tb.axi_master.read_dword(DMAINFO_S_BASE+0xC8)
    await RisingEdge(dut.sys_clk)
    await RisingEdge(dut.sys_clk)
    return IIDR
async def AdaSetSourceAddress(dut, tb, ch, src_address):
    await tb.axi_master.write_dword(DMACH0_S_BASE+0x010+(ch<<8), src_address, byteorder='little')
async def AdaSetDestAddress(dut, tb, ch, dst_address):
    await tb.axi_master.write_dword(DMACH0_S_BASE+0x018+(ch<<8), dst_address, byteorder='little')
async def AdaSetTranSize(dut, tb, ch, SrcSize, DstSize):
    await tb.axi_master.write_dword(DMACH0_S_BASE+0x020+(ch<<8), ((DstSize<<16)+SrcSize), byteorder='little')
async def AdaSetChControl(dut, tb, ch, TRANSIZE, CHPRIO, XTYPE, YTYPE, REGRELOADTYPE, DONETYPE, DONEPAUSEEN, USESRCTRIGIN, USEDESTRIGIN, USETRIGOUT, USEGPO, USESTREAM):
    data = TRANSIZE.value
    data += (CHPRIO & 0xF) << 4
    data += (XTYPE.value & 0x7) << 9
    data += (YTYPE.value & 0x7) << 12
    data += (REGRELOADTYPE & 0x7) << 18
    data += (DONETYPE & 0x7) << 21
    data += (DONEPAUSEEN & 0x1) << 24
    data += (USESRCTRIGIN & 0x1) << 25
    data += (USEDESTRIGIN & 0x1) << 26
    data += (USETRIGOUT & 0x1) << 27 
    data += (USEGPO & 0x1) << 28
    data += (USESTREAM & 0x1) << 29
    await tb.axi_master.write_dword(DMACH0_S_BASE+0x00C + (ch<<8), data, byteorder='little')
async def AdaSetChDESTRANSCFG(dut, tb, ch, DESMEMATTRLO, DESMEMATTRHI, DESSHAREATTR, DESNONSECATTR, DESPRIVATTR, DESMAXBURSTLEN):
    data = DESMEMATTRLO & 0x7
    data += (DESMEMATTRHI & 0x7) << 4
    data += (DESSHAREATTR & 0x3) << 8
    data += (DESNONSECATTR & 0x1) << 10
    data += (DESPRIVATTR & 0x1) << 11
    data += (DESMAXBURSTLEN & 0xF) << 16
    await tb.axi_master.write_dword(DMACH0_S_BASE+0x02C + (ch<<8), data, byteorder='little')
async def AdaSetChSRCTRANSCFG(dut, tb, ch, SRCMEMATTRLO, SRCMEMATTRHI, SRCSHAREATTR, SRCNONSECATTR, SRCPRIVATTR, SRCMAXBURSTLEN):
    data = SRCMEMATTRLO & 0x7
    data += (SRCMEMATTRHI & 0x7) << 4
    data += (SRCSHAREATTR & 0x3) << 8
    data += (SRCNONSECATTR & 0x1) << 10
    data += (SRCPRIVATTR & 0x1) << 11
    data += (SRCMAXBURSTLEN & 0xF) << 16
    await tb.axi_master.write_dword(DMACH0_S_BASE+0x028 + (ch<<8), data, byteorder='little')
async def AdaSetChXADDRINC(dut, tb, ch, SRCXADDRINC, DESXADDRINC):
    data = SRCXADDRINC & 0xFF
    data += (DESXADDRINC & 0xFF) << 16
    await tb.axi_master.write_dword(DMACH0_S_BASE+0x030 + (ch<<8), data, byteorder='little')
async def AdaEnable(dut, tb, ch):
    CH_CMD = await tb.axi_master.read_dword(DMACH0_S_BASE + (ch<<8))
    CH_CMD = CH_CMD ^ 0x1
    await tb.axi_master.write_dword(DMACH0_S_BASE + (ch<<8), CH_CMD, byteorder = 'little')
async def AdaGetEnable(dut, tb, ch):
    CH_CMD = await tb.axi_master.read_dword(DMACH0_S_BASE + (ch<<8))
    return CH_CMD & 0x1
async def AdaGetStatus(dut, tb, ch):
    CH_STATUS = await tb.axi_master.read_dword(DMACH0_S_BASE + 0x004 + (ch<<8))
    return CH_STATUS
async def AdaSetIntrEn(dut, tb, ch, INTREN_DONE, INTREN_ERR, INTREN_DISABLED, INTREN_STOPPED, INTREN_SRCTRIGINWAIT, INTREN_DESTRIGINWAIT, INTREN_TRIGOUTACKWAIT):
    data = INTREN_DONE & 0x1
    data += (INTREN_ERR & 0x1) << 1
    data += (INTREN_DISABLED & 0x1) << 2
    data += (INTREN_STOPPED & 0x1) << 3
    data += (INTREN_SRCTRIGINWAIT & 0x1) << 8
    data += (INTREN_DESTRIGINWAIT &  0x1) << 9
    data += (INTREN_TRIGOUTACKWAIT & 0x1) << 10
    await tb.axi_master.write_dword(DMACH0_S_BASE + 0x008 + (ch<<8), data, byteorder='little')
async def AdaGetIntrEn(dut, tb, ch):
    return await tb.axi_master.read_dword(DMACH0_S_BASE + 0x008 + (ch<<8))