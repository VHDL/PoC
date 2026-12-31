-- =============================================================================
-- Authors:          Patrick Lehmann
--                   Stefan Unrein
--
-- License:
-- =============================================================================
-- Copyright 2025-2026 The PoC-Library Authors
-- Copyright 2007-2015 Technische Universitaet Dresden - Germany
--                     Chair of VLSI-Design, Diagnostics and Architecture
--
-- Licensed under the Apache License, Version 2.0 (the "License");
-- you may not use this file except in compliance with the License.
-- You may obtain a copy of the License at
--
--    http://www.apache.org/licenses/LICENSE-2.0
--
-- Unless required by applicable law or agreed to in writing, software
-- distributed under the License is distributed on an "AS IS" BASIS,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the License for the specific language governing permissions and
-- limitations under the License.
-- =============================================================================

library IEEE;
use     IEEE.std_logic_1164.all;
use     IEEE.numeric_std.all;
use     IEEE.math_real.all;

use     work.utils.all;


-- Mathematical functions to compute constants, e.g. sizes and time increments, while a design is elaborated.
--
-- * Figurate numbers, e.g. :vhdl:func:`triangularNumber`.
-- * Combinatorics and number theory: :vhdl:func:`binomialCoefficient`, :vhdl:func:`greatestCommonDivisor` and
--   :vhdl:func:`leastCommonMultiple`.
-- * Fractions: :vhdl:func:`fract` approximates a real number by a fraction, and
--   :vhdl:func:`fract2timing(natural, natural)` distributes the fraction over a sequence of steps.
package math is
	-- A number as an integer part and a fraction: ``whole + numerator / denominator``.
	type T_FRACTIONAL is record
		whole       : integer;  -- The integer part.
		numerator   : natural;  -- The numerator of the fractional part; ``0`` for an integer number.
		denominator : natural;  -- The denominator of the fractional part.
	end record;

	-- The square number ``N * N``.
	function squareNumber(N : natural) return natural;
	-- The cubic number ``N * N * N``.
	function cubicNumber(N : natural) return natural;
	-- The triangular number ``N * (N + 1) / 2``, which is the sum of the numbers from ``1`` to ``N``.
	function triangularNumber(N : natural) return natural;

	-- The binomial coefficient *N choose K*: the number of ways to choose ``K`` of ``N`` elements.
	--
	-- .. attention::
	--
	--    The result is correct only for ``K <= 2``. For a larger ``K``, it can be too small, as each factor is rounded
	--    down: ``binomialCoefficient(6, 3)`` returns ``12``, not ``20``.
	function binomialCoefficient(
		N : positive;  -- The number of elements to choose from.
		K : positive   -- The number of chosen elements.
	) return positive;

	-- The greatest common divisor (GCD) of ``N1`` and ``N2``.
	function greatestCommonDivisor(N1 : positive; N2 : positive) return positive;
	-- The least common multiple (LCM) of ``N1`` and ``N2``.
	function leastCommonMultiple(N1 : positive; N2 : positive) return positive;

	-- Approximate the real number ``F`` by an integer part and a fraction.
	--
	-- The search for the fraction ends, if its error is at most ``maxError``, or if its denominator reaches
	-- ``maxDenominator``. If the error of the best fraction isn't less than ``maxError``, an assertion of severity
	-- ``failure`` is reported.
	--
	-- For example, ``fract(6.4)`` returns the integer part ``6`` and the fraction ``2/5``. For a negative number, the
	-- integer part is negative, and the fraction is the absolute value: ``fract(-1.25)`` returns ``-1`` and ``1/4``.
	--
	-- .. attention::
	--
	--    ``F`` must not be in the range ``-1.0 < F <= 0.0``. The function divides by ``F``, and can't represent the sign
	--    of a number without an integer part.
	function fract(
		F              : real;               -- The number to approximate.
		maxDenominator : natural := 1000;    -- The largest denominator tried.
		maxError       : real    := 1.0E-6   -- The accepted difference between the fractional part and the fraction.
	) return T_FRACTIONAL;

	-- Distribute ``numerator`` events evenly over ``denominator`` steps, and return the steps with an event.
	--
	-- The steps are numbered from ``1`` to ``denominator``, and the last event is in the last step. For example, 2 events
	-- in 5 steps are in the steps ``(3, 5)``. So a counter, which is incremented once more in each of these steps, is
	-- correct after ``denominator`` steps. If ``numerator`` is ``0``, the result is ``(0 => 0)``.
	--
	-- .. seealso::
	--
	--    ``clock_Timer``
	--       |rarr| A clock using the steps to correct its time.
	function fract2timing(
		numerator   : natural;  -- The number of events, at most ``denominator``.
		denominator : natural   -- The number of steps.
	) return natural_vector;
	-- Distribute events as the function above, for the fractional part of a number. Its integer part is ignored.
	function fract2timing(
		fractional : T_FRACTIONAL  -- The number, e.g. a result of :vhdl:func:`fract`.
	) return natural_vector;
end package;

package body math is
	-- figurate numbers
	function squareNumber(N : natural) return natural is
	begin
		return N*N;
	end function;

	function cubicNumber(N : natural) return natural is
	begin
		return N*N*N;
	end function;

	function triangularNumber(N : natural) return natural is
		variable T  : natural;
	begin
		return (N * (N + 1) / 2);
	end function;

	-- coefficients
	function binomialCoefficient(N : positive; K : positive) return positive is
		variable Result    : positive;
	begin
		Result    := 1;
		for i in 1 to K loop
			Result := Result * (((N + 1) - i) / i);
		end loop;
		return Result;
	end function;

	-- greatest common divisor (gcd)
	function greatestCommonDivisor(N1 : positive; N2 : positive) return positive is
		variable M1        : positive;
		variable M2        : natural;
		variable Remainer  : natural;
	begin
		M1  := imax(N1, N2);
		M2  := imin(N1, N2);
		while M2 /= 0 loop
			Remainer  := M1 mod M2;
			M1        := M2;
			M2        := Remainer;
		end loop;
		return M1;
	end function;

	-- least common multiple (lcm)
	function leastCommonMultiple(N1 : positive; N2 : positive) return positive is
	begin
		return ((N1 * N2) / greatestCommonDivisor(N1, N2));
	end function;

	-- calculate fraction of positive float and give out as vector of integers
	function fract(F : real; maxDenominator : natural := 1000; maxError : real := 1.0E-6) return T_FRACTIONAL is
		constant fulls        : integer := integer(trunc(F));
		constant divByOne     : real    := 1.0 / F;
		constant remainder    : real    := ite(F >= 0.0, F - trunc(F), -F - trunc(-F));
		variable numerator    : natural := 0;
		variable denominator  : natural := 1;
		variable newFraction  : real    := 0.0;
		variable Error        : real    := remainder;
		variable result       : T_FRACTIONAL := (whole => fulls, denominator => 1, numerator => 0);
		variable bestError    : real    := remainder;
	begin
		if fulls = 0 then  -- precalculate values to avoid infinite loop errors
			numerator   := 1;
			denominator := integer(divByOne);
			newFraction := real(numerator) / real(denominator);
			Error       := REALMAX(remainder, newFraction) - REALMIN(remainder, newFraction);
			bestError   := Error;
			result.numerator := numerator;
			result.denominator := denominator;
		end if;

		while (Error > maxError) and (denominator < maxDenominator) loop
			if newFraction > remainder then
				denominator := denominator + 1;
				numerator   := numerator - 1;
			elsif (numerator +1) = denominator then
				denominator := denominator + 1;
			else
				numerator   := numerator + 1;
			end if;

			newFraction := real(numerator) / real(denominator);
			Error := REALMAX(remainder, newFraction) - REALMIN(remainder, newFraction);
			if Error < bestError then
				bestError := Error;
				result.numerator := numerator;
				result.denominator := denominator;
			end if;
		end loop;
		assert (bestError < maxError)  report "Didn't find suitable fraction for F=" & real'image(F) & "! Target Error=" & real'image(maxError) & " Actual Error=" & real'image(bestError) & "!" severity failure;
		return result;
	end function;

	-- calculate time increments to met fraction
	function fract2timing(numerator : natural; denominator : natural) return natural_vector is
		constant fractionalInReal: real             := real(numerator) / real(denominator);
		constant zeroes          : natural_vector(0 to 0) := (others => 0);
		variable actualNumerator : natural  := 1;
		variable tab             : natural  := 0;
		constant increment       : real  := fractionalInReal;
		variable remainder       : real  := fractionalInReal;
		variable result          : natural_vector(0 to numerator -1) := (others => 0);
	begin
		if numerator = 0 then
			return zeroes;
		end if;
		while actualNumerator <= denominator -1 loop
			if remainder  >= 1.0 then
				result(tab) := actualNumerator;
				remainder   := remainder -1.0 +increment;
				tab         := tab +1;
				actualNumerator := actualNumerator +1;
			else
				remainder   := remainder +increment;
				actualNumerator := actualNumerator +1;
			end if;
		end loop;
		result(result'high) := denominator;
		return result;
	end function;
	-- calculate time increments to met fraction
	function fract2timing(fractional : T_FRACTIONAL) return natural_vector is
	begin
		return fract2timing(fractional.numerator,fractional.denominator);
	end function;
end package body;
