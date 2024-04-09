#-----------------------------------------------------------------------------
# DMA350 Register Enumerations 
# A joint work commissioned on behalf of SoC Labs, under Arm Academic Access license.
#
# Contributors
#
# Daniel Newbrook (d.newbrook@soton.ac.uk)
# 
# Copyright � 2021-4, SoC Labs (www.soclabs.org)
#-----------------------------------------------------------------------------

from enum import Enum

class TRANSIZE_type(Enum):
    Byte = 0
    Halfword = 1
    Word = 2
    DoubleWord = 3
    bits128 = 4
    bits256 = 5
    bits512 = 6
    bits1024 = 7
class XYTYPE_type(Enum):
    dis = 0 
    cont = 1
    wrap = 2
    fill = 3
