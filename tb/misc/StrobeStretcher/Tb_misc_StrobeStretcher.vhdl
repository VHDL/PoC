-- =============================================================================
-- Authors:          Patrick Lehmann
--
-- Testbench:        Testbench to verify a stretched strobe signal
--
-- Description:
-- ------------------------------------
--    Converted to OSVVM style. Checker assertions are pending (TODO).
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
use     IEEE.STD_LOGIC_1164.all;
use     IEEE.NUMERIC_STD.all;

library PoC;
use     PoC.utils.all;

library osvvm;
context osvvm.OsvvmContext;


entity Tb_misc_StrobeStretcher is
end entity;


architecture tb of Tb_misc_StrobeStretcher is
	constant TestName   : string := "Tb_misc_StrobeStretcher";
	constant CLK_PERIOD : time   := 10 ns;
	constant OUTPUT_CYCLES : positive := 3;

	signal Clock      : std_logic;
	signal Strobe_in  : std_logic := '0';
	signal Strobe_out : std_logic;
	signal TestDone   : integer_barrier := 1;

begin

	Osvvm.ClockResetPkg.CreateClock(Clk => Clock, Period => CLK_PERIOD);

	ControlProc : process
	begin
		SetTestName(TestName);
		TranscriptOpen;
		SetTranscriptMirror(TRUE);
		Log("NOTE: This is a mechanically converted old-style testbench and needs a proper OSVVM port.", INFO);
		WaitForBarrier(TestDone, 10 ms);
		AlertIf(now >= 10 ms, "Test timed out");
		EndOfTestReports;
		std.env.stop;
	end process;

	procStimuli : process
	begin
		Strobe_in <= '0';
		wait until rising_edge(Clock);

		Strobe_in <= '1';
		wait until rising_edge(Clock);

		Strobe_in <= '0';
		wait until rising_edge(Clock);
		wait until rising_edge(Clock);
		wait until rising_edge(Clock);
		wait until rising_edge(Clock);
		wait until rising_edge(Clock);

		Strobe_in <= '1';
		wait until rising_edge(Clock);

		Strobe_in <= '0';
		wait until rising_edge(Clock);
		wait until rising_edge(Clock);
		wait until rising_edge(Clock);
		wait until rising_edge(Clock);
		wait until rising_edge(Clock);

		-- Retrigger while the output is still high
		Strobe_in <= '1';
		wait until rising_edge(Clock);
		Strobe_in <= '0';
		wait until rising_edge(Clock);
		Strobe_in <= '1';
		wait until rising_edge(Clock);
		Strobe_in <= '0';
		for i in 1 to OUTPUT_CYCLES + 2 loop
			wait until rising_edge(Clock);
		end loop;

		-- Input held high for several cycles
		Strobe_in <= '1';
		for i in 1 to 4 loop
			wait until rising_edge(Clock);
		end loop;
		Strobe_in <= '0';
		for i in 1 to OUTPUT_CYCLES + 2 loop
			wait until rising_edge(Clock);
		end loop;

		WaitForBarrier(TestDone);
		wait;
	end process;

	-- Checker: the output is high for OUTPUT_CYCLES cycles after the last
	-- clock edge with the input high
	procChecker : process
		variable Remaining : natural   := 0;
		variable Expected  : std_logic := '0';
		variable Cycle     : natural   := 0;
	begin
		wait until rising_edge(Clock);
		-- Output still shows the value registered at the previous edge
		AffirmIfEqual(Strobe_out, Expected, "Output in cycle " & integer'image(Cycle) & ": ");
		if Strobe_in = '1' then
			Remaining := OUTPUT_CYCLES;
		elsif Remaining > 0 then
			Remaining := Remaining - 1;
		end if;
		Expected := '1' when Remaining > 0 else '0';
		Cycle    := Cycle + 1;
	end process;

	UUT : entity PoC.misc_StrobeStretcher
		generic map (
			OUTPUT_CYCLES => OUTPUT_CYCLES
		)
		port map (
			Clock     => Clock,
			Input(0)  => Strobe_in,
			Output(0) => Strobe_out
		);
end architecture;
