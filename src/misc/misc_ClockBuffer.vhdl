-- =============================================================================
-- Authors:     Stefan Unrein
--
-- Entity:      misc_ClockBuffer
--
-- Description:
-- -------------------------------------
-- Abstraction of a clock-buffer with clock-enable
--
-- License:
-- =============================================================================
-- Copyright 2026-2026 The PoC-Library Authors
--
-- Licensed under the Apache License, Version 2.0 (the "License");
-- you may not use this file except in compliance with the License.
-- You may obtain a copy of the License at
--
--        http://www.apache.org/licenses/LICENSE-2.0
--
-- Unless required by applicable law or agreed to in writing, software
-- distributed under the License is distributed on an "AS IS" BASIS,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the License for the specific language governing permissions and
-- limitations under the License.
-- =============================================================================

library IEEE;
use			IEEE.STD_LOGIC_1164.all;


use work.config.all;
use work.xil.all;


entity misc_ClockBuffer is
	port (
		Clock_In      : in  std_logic;
		Clock_Enable  : in  std_logic := '1';
		Clock_Out     : out std_logic
	);
end entity;


architecture rtl of misc_ClockBuffer is
begin
	buf_gen : if VENDOR = VENDOR_XILINX generate
		Buf : component xil_ClockBuffer
			port map (
				Clock_In      => Clock_In,
				Clock_Enable  => Clock_Enable,
				Clock_Out     => Clock_Out
			);
	else generate
		Clock_Out <= Clock_In when Clock_Enable = '1' else '0';
		assert false report "Buffer for Vendor '" & T_Vendor'image(Vendor) & "' not implemented yet. Using generic implementation." severity WARNING;
	end generate;
end architecture;
