-- =============================================================================
-- Testbench:   Basic testbench for LZ-based bitstream compressor misc_bit_lz.
--
-- Authors:     Thomas B. Preusser
--
-- Description:
-- ------------
--              Basic testbench for PoC.misc_bit_lz. Converted to OSVVM style.
--
-- License:
-- =============================================================================
-- Copyright 2007-2015 Technische Universitaet Dresden - Germany
--                     Chair of VLSI-Design, Diagnostics and Architecture
--
-- Licensed under the Apache License, Version 2.0 (the "License");
-- you may not use this file except in compliance with the License.
-- You may obtain a copy of the License at
--
--              http://www.apache.org/licenses/LICENSE-2.0
--
-- Unless required by applicable law or agreed to in writing, software
-- distributed under the License is distributed on an "AS IS" BASIS,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the License for the specific language governing permissions and
-- limitations under the License.
-- =============================================================================

use     std.textio.all;

library IEEE;
use     IEEE.std_logic_1164.all;
use     IEEE.numeric_std.all;

library PoC;

library osvvm;
context osvvm.OsvvmContext;


entity Tb_misc_bit_lz is
end entity;


architecture tb of Tb_misc_bit_lz is
	constant TestName    : string   := "Tb_misc_bit_lz";
	constant COUNT_BITS  : positive := 7;
	constant OFFSET_BITS : positive := 8;

	constant DATA : std_logic_vector := x"72B6C9B5_25D92DCA_DB26DFFF";

	signal clk   : std_logic;
	signal rst   : std_logic;
	signal din   : std_logic;
	signal put   : std_logic;
	signal flush : std_logic;
	signal odat  : std_logic_vector(COUNT_BITS+OFFSET_BITS downto 0);
	signal ostb  : std_logic;

	signal TestDone : integer_barrier := 1;
	signal EndSeen  : boolean := false;

begin

	Osvvm.ClockResetPkg.CreateClock(Clk => clk, Period => 10 ns);

	ControlProc : process
	begin
		SetTestName(TestName);
		TranscriptOpen;
		SetTranscriptMirror(TRUE);
		Log("NOTE: This is a mechanically converted old-style testbench and needs a proper OSVVM port.", INFO);
		wait until rst = '0';
		ClearAlerts;
		WaitForBarrier(TestDone, 10 ms);
		AlertIf(now >= 10 ms, "Test timed out");
		EndOfTestReports;
		std.env.stop;
	end process;

	-- Stimuli
	process
	begin
		rst   <= '1';
		wait until rising_edge(clk);
		rst   <= '0';
		put   <= '0';
		flush <= '0';
		wait until rising_edge(clk);

		put <= '1';
		for i in DATA'range loop
			din <= DATA(i);
			wait until rising_edge(clk);
		end loop;

		put   <= '0';
		flush <= '1';
		wait until rising_edge(clk);

		flush <= '0';
		wait until EndSeen for 1 us;
		AffirmIf(EndSeen, "End marker received");

		WaitForBarrier(TestDone);
		wait;
	end process;

	-- Output Parsing and Decoding
	--   Reconstructs the bit stream from the compressed output and compares it
	--   with DATA when the end marker is received.
	process
		constant LITERAL_LEN : positive := COUNT_BITS + OFFSET_BITS;
		variable l        : line;
		variable Stream   : std_logic_vector(0 to 4 * DATA'length - 1);  -- reconstructed bits, oldest first
		variable Len      : natural := 0;                                 -- number of valid bits in Stream
		variable LitStart : natural := 0;                                 -- start of the last literal
		variable LastLit  : boolean := false;                             -- last message was a literal
		variable Count    : natural;
		variable RepLen   : natural;
		variable Src      : integer;
		variable Del      : natural;
	begin
		wait until rising_edge(clk);
		AlertIf(not (rst = '1' or not Is_X(ostb)), "Unknown ostb output.");

		if ostb = '1' then
			Count := to_integer(unsigned(odat(odat'left-1 downto OFFSET_BITS)));
			if odat(odat'left) = '1' then
				-- Literal: append LITERAL_LEN bits
				write(l, string'("L: "));
				LitStart := Len;
				for i in odat'left-1 downto 0 loop
					write(l, to_bit(odat(i)));
					Stream(Len) := odat(i);
					Len := Len + 1;
				end loop;
				LastLit := true;
			elsif Count /= 2**COUNT_BITS - 1 then
				-- Repetition: copy RepLen bits starting at Offset before the end of the stream,
				-- followed by the inverted next bit unless the counter overflowed
				RepLen := Count + LITERAL_LEN;
				Src    := Len - 1 - to_integer(unsigned(odat(OFFSET_BITS-1 downto 0)));
				write(l, string'("R: "));
				write(l, RepLen);
				write(l, string'(" @"));
				write(l, to_integer(unsigned(odat(OFFSET_BITS-1 downto 0))));
				AlertIf(Src < 0, "Repetition offset beyond the reconstructed stream");
				if Src >= 0 then
					for k in 0 to RepLen - 1 loop
						Stream(Len) := Stream(Src + k);
						Len := Len + 1;
					end loop;
					if Count /= 2**COUNT_BITS - 2 then
						Stream(Len) := not Stream(Src + RepLen);
						Len := Len + 1;
					end if;
				end if;
				LastLit := false;
			else
				-- End Marker
				write(l, string'("E: "));
				if not LastLit then
					-- Explicit trailing bit of the preceding repetition
					write(l, std_logic'image(odat(0)));
					Stream(Len - 1) := odat(0);
				else
					-- The preceding literal repeats Del bits of the output before it: drop them
					Del := to_integer(unsigned(not odat(OFFSET_BITS-1 downto 0)));
					write(l, '<');
					write(l, Del);
					AffirmIfEqual(Stream(LitStart to LitStart + Del - 1), Stream(LitStart - Del to LitStart - 1),
						"Literal bits repeating the preceding output: ");
					for k in LitStart to Len - Del - 1 loop
						Stream(k) := Stream(k + Del);
					end loop;
					Len := Len - Del;
				end if;
				AffirmIfEqual(Len, DATA'length, "Decoded length: ");
				AffirmIfEqual(Stream(0 to Len - 1), DATA, "Decoded stream: ");
				EndSeen <= true;
			end if;
			writeline(output, l);
		end if;
	end process;

	DUT : entity PoC.misc_bit_lz
		generic map (
			COUNT_BITS  => COUNT_BITS,
			OFFSET_BITS => OFFSET_BITS
		)
		port map (
			Clock   => clk,
			Reset   => rst,
			DataIn  => din,
			Put     => put,
			Flush   => flush,
			DataOut => odat,
			Strobe  => ostb
		);

end architecture tb;
