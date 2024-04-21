//-----------------------------------------------------------------------------
// Expansion subsystem clock and power on generator adapted from Arm CMSDK Simple clock and power on reset generator
// A joint work commissioned on behalf of SoC Labs, under Arm Academic Access license.
//
// Contributors
//
// David Flynn (d.w.flynn@soton.ac.uk)
//
// Copyright � 2021-3, SoC Labs (www.soclabs.org)
//-----------------------------------------------------------------------------

//-----------------------------------------------------------------------------
// The confidential and proprietary information contained in this file may
// only be used by a person authorised under and to the extent permitted
// by a subsisting licensing agreement from Arm Limited or its affiliates.
//
//            (C) COPYRIGHT 2010-2013 Arm Limited or its affiliates.
//                ALL RIGHTS RESERVED
//
// This entire notice must be reproduced on all copies of this file
// and copies of this file may only be made by a person if such person is
// permitted to do so under the terms of a subsisting license agreement
// from Arm Limited or its affiliates.
//
//      SVN Information
//
//      Checked In          : $Date: 2017-10-10 15:55:38 +0100 (Tue, 10 Oct 2017) $
//
//      Revision            : $Revision: 371321 $
//
//      Release Information : Cortex-M System Design Kit-r1p1-00rel0
//
//-----------------------------------------------------------------------------
//-----------------------------------------------------------------------------
// Abstract : Simple clock and power on reset generator
//-----------------------------------------------------------------------------
`timescale 1ns/1ps

module clkreset(
  output wire SYSCLK,
  output wire EXPCLK,
  output wire NRST,
  output wire EXP_NRST
  );

  reg clock_q;
  reg clock_q_exp;

  reg [7:0] shifter;
  reg [15:0] exp_shifter;
  
  initial
    begin
      clock_q   <= 1'b0;
      clock_q_exp <= 1'b1;
      shifter   <= 8'h00;
      exp_shifter <= 16'h0000;
      #10 clock_q <= 1'b1;
      #10 clock_q_exp <= 1'b1;
    end

  always @(clock_q) begin
      #1 clock_q <= !clock_q;  // 2ns period, 500 MHz
  end
  assign SYSCLK = clock_q;
    always @(clock_q_exp) begin
      #0.5 clock_q_exp <= !clock_q_exp;  // 1ns period, 1000 MHz
  end
  assign EXPCLK = clock_q_exp;

  always @(posedge clock_q)
    if (! (&shifter)) // until full...
      shifter   <= {shifter[6:0], 1'b1}; // shift left, fill with 1's

  assign NRST       =  shifter[7];

  always @(posedge clock_q_exp)
    if (! (&exp_shifter)) // until full...
      exp_shifter   <= {exp_shifter[14:0], 1'b1}; // shift left, fill with 1's

  assign EXP_NRST   =  exp_shifter[15];

endmodule



