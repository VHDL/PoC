-- =============================================================================
-- Authors:         Patrick Lehmann
--                  Martin Zabel
--                  Thomas B. Preusser
--                  Stefan Unrein
--
-- License:
-- =============================================================================
-- Copyright 2025-2026 The PoC-Library Authors
-- Copyright 2007-2016 Technische Universitaet Dresden - Germany,
--                     Chair for VLSI-Design, Diagnostics and Architecture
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
use     IEEE.math_real.all;

use     work.config.all;
use     work.utils.all;
use     work.strings.all;


-- Physical types for frequencies, baud rates and memory sizes, and functions to compute with them and with times.
--
-- * Types: :vhdl:type:`FREQ`, :vhdl:type:`BAUD` and :vhdl:type:`MEMORY` are physical types, and :vhdl:type:`T_TIME` is
--   a time in seconds. Each type has a vector type, e.g. :vhdl:type:`T_FREQVEC`.
-- * Conversions between these types, e.g. :vhdl:func:`to_freq(T_TIME)`.
-- * Conversions from numbers, e.g. :vhdl:func:`ns2Time(integer)` and :vhdl:func:`MHz2Freq(real)`, and to numbers, e.g.
--   :vhdl:func:`to_real(FREQ, FREQ)`. A conversion to a string is e.g. :vhdl:func:`to_string(FREQ, natural)`.
-- * Arithmetic: quotients and products, e.g. :vhdl:func:`div(FREQ, FREQ)`, and the minimum, maximum and sum of values.
--   The first letter of e.g. :vhdl:func:`fmin(FREQ, FREQ)` is the type: ``t`` for a time, ``f`` for a frequency, ``b``
--   for a baud rate, and ``m`` for a memory size.
-- * Clock cycles: :vhdl:func:`TimingToCycles(T_TIME, FREQ, T_ROUNDING_STYLE)` computes the number of clock cycles of a
--   delay, and :vhdl:func:`CyclesToDelay(natural, FREQ)` the delay of a number of clock cycles.
--
-- The names of functions and parameters use these abbreviations:
--
-- ========  =============
-- Name      Meaning
-- ========  =============
-- ``t``     time
-- ``p``     period
-- ``d``     delay
-- ``f``     frequency
-- ``br``    baud rate
-- ``vec``   vector
-- ========  =============
--
-- If ``MY_VERBOSE`` is ``true`` in the configuration of the project, some functions report their parameters and result
-- as a note, e.g. :vhdl:func:`to_freq(T_TIME)`.
--
-- .. attention::
--
--    Vivado's type ``time`` was broken from version 2012.4 up to version 2025.1, so this package computes with the type
--    :vhdl:type:`T_TIME`, a real number of seconds.
--
-- .. attention::
--
--    Xilinx Synthesis Tool (XST) before version 14.7 doesn't support this package. It was tested with XST and iSim
--    14.7, Vivado Synthesis and xSim 2015.4, Quartus II 13.1, QuestaSim 10.0d, and GHDL 0.31.
package physical is
	-- A time in seconds as a real number. Most functions of this package use it instead of the type ``time``.
	--
	-- .. attention::
	--
	--    From version 2012.4 up to version 2025.1, Vivado's implementation of the type ``time`` is broken. The internal
	--    representation has only 32 instead of 64 bits. And Vivado maps ``1 us`` to ``1 fs``, ``1 ms`` to ``1 ps`` and so
	--    on (factor ``1.0e9``).
	subtype T_TIME is real range real'low to real'high;

	-- A frequency in whole Hertz.
	--
	-- The highest frequency is ``integer'high`` Hz: about 2.147 GHz, if the type ``integer`` has 32 bits. There is no
	-- unit ``GHz``, because Vivado maps ``1 GHz`` to ``1 Hz``. Use ``1000 MHz`` instead.
	type FREQ is range 0 to integer'high units
		Hz;              -- Hertz, the primary unit.
		kHz = 1000 Hz;   -- Kilohertz.
		MHz = 1000 kHz;  -- Megahertz.
	end units;

	-- A baud rate in whole Baud, which are symbols per second.
	--
	-- The highest baud rate is ``integer'high`` Bd: about 2.147 GBd, if the type ``integer`` has 32 bits. There is no
	-- unit ``GBd``, because Vivado maps ``1 GBd`` to ``1 Bd``. Use ``1000 MBd`` instead.
	type BAUD is range 0 to integer'high units
		Bd;              -- Baud, the primary unit.
		kBd = 1000 Bd;   -- Kilobaud.
		MBd = 1000 kBd;  -- Megabaud.
	end units;

	-- A memory size in whole bytes.
	--
	-- The largest size is ``integer'high`` bytes: 1 byte less than 2 GiB, if the type ``integer`` has 32 bits. There is
	-- no unit ``GiB``, because Vivado maps ``1 GiB`` to ``1 B``. Use ``1024 MiB`` instead.
	type MEMORY is range 0 to integer'high units
		Byte;             -- Byte, the primary unit.
		KiB = 1024 Byte;  -- Kibibyte.
		MiB = 1024 KiB;   -- Mebibyte.
	end units;

	-- A vector of times.
	type T_TIMEVEC is array(natural range <>) of T_TIME;
	-- A vector of frequencies.
	type T_FREQVEC is array(natural range <>) of FREQ;
	-- A vector of baud rates.
	type T_BAUDVEC is array(natural range <>) of BAUD;
	-- A vector of memory sizes.
	type T_MEMVEC  is array(natural range <>) of MEMORY;

	-- If ``true``, each call of ``TimingToCycles`` reports a note with the expected time, the time of the computed clock
	-- cycles, and the difference.
	constant C_PHYSICAL_REPORT_TIMING_DEVIATION : boolean := true;

	-- The period of a frequency as a value of type ``time``, limited to the resolution of this type.
	--
	-- Testbenches can use it without restrictions. For the problem with this type in Vivado, see :vhdl:type:`T_TIME`.
	-- ``f`` must not be ``0 Hz``.
	function to_time(f : FREQ) return time;
	-- The period of a frequency in seconds. ``f`` must not be ``0 Hz``.
	function to_time(f : FREQ) return T_TIME;
	-- The frequency of a period, rounded to whole Hertz.
	--
	-- The period must be at least ``500.0e-12`` (500 ps), else an assertion of severity ``failure`` is reported. The
	-- result for a period longer than 2 seconds is ``0 Hz``.
	function to_freq(p : T_TIME) return FREQ;
	-- The frequency with the same value as a baud rate: ``1 Bd`` is ``1 Hz``.
	function to_freq(br : BAUD) return FREQ;
	-- The baud rate given as a string: a number, one space and a unit, e.g. ``"115.2 kBd"``.
	--
	-- The units are ``Bd``, ``kBd``, ``MBd`` and ``GBd``. Upper and lower case letters are different. For another format
	-- or unit, an assertion of severity ``failure`` is reported.
	--
	-- .. attention::
	--
	--    Some results are wrong:
	--
	--    * A whole number of ``MBd`` or ``GBd`` is read as ``kBd``: ``to_baud("3 MBd")`` and ``to_baud("3.0 MBd")``
	--      return ``3 kBd``. A number with a fraction is correct: ``to_baud("1.5 MBd")`` returns ``1500 kBd``.
	--    * The result can be wrong, if the fraction has more digits than needed for ``1 Bd``, e.g. more than 3 digits for
	--      ``kBd``: ``to_baud("1.23456 kBd")`` returns ``24400 Bd``.
	--    * The fraction of a number in ``Bd`` is ignored.
	function to_baud(str : string) return BAUD;
	-- The baud rate with the same value as a frequency: ``1 Hz`` is ``1 Bd``.
	function to_baud(f : FREQ) return BAUD;
	-- The baud rate for the duration of one symbol, rounded to whole Baud. The limits are the same as for
	-- :vhdl:func:`to_freq(T_TIME)`.
	function to_baud(p : T_TIME) return BAUD;

	-- The quotient ``a / b`` of two times as a real number. ``b`` must not be ``0 fs``.
	--
	-- Long times are truncated before the division: to 1 ps from ``1 us`` on, to 1 ns from ``1 ms`` on, and to 1 us from
	-- ``1 sec`` on. If the simulator's resolution of ``time`` is lower than 1 fs, they are truncated more.
	function div(a : time; b : time) return real;
	-- The quotient ``a / b`` of two frequencies as a real number. ``b`` must not be ``0 Hz``.
	function div(a : FREQ; b : FREQ) return real;

	-- The frequency of ``x`` events in the time ``t``, rounded to whole Hertz: ``1.0 / 10 ns`` is ``100 MHz``.
	function "/"(x : real; t : time) return FREQ;
	-- The duration of ``x`` periods of the frequency ``f``: ``5.0 / 100 MHz`` is ``50 ns``.
	function "/"(x : real; f : FREQ) return time;
	-- The number of periods of the frequency ``f`` in the time ``t``: ``1 us * 100 MHz`` is ``100.0``.
	--
	-- The function computes with the period of ``f``, which is limited to the resolution of type ``time``. So the result
	-- can have a small error: ``10 ns * 33 MHz`` is ``0.3300000033``.
	function "*"(t : time; f : FREQ) return real;
	-- The number of periods of the frequency ``f`` in the time ``t``: ``100 MHz * 1 us`` is ``100.0``.
	--
	-- .. attention::
	--
	--    The function computes with the frequency ``1.0 / t``, which is rounded to whole Hertz. So the error is large for
	--    a long time: ``300 Hz * 1.5 sec`` is ``300.0``, not ``450.0``. For more than 2 seconds, it's a division by zero.
	--    ``t * f`` doesn't have this problem.
	function "*"(f : FREQ; t : time) return real;

	-- An if-then-else expression for frequencies: ``value1``, if ``cond`` is true, else ``value2``.
	--
	-- For the type :vhdl:type:`T_TIME`, use the function ``ite`` for real numbers in package :vhdl:pack:`utils`.
	function ite(cond : boolean; value1 : FREQ; value2 : FREQ) return FREQ;
	-- An if-then-else expression for baud rates: ``value1``, if ``cond`` is true, else ``value2``.
	function ite(cond : boolean; value1 : BAUD; value2 : BAUD) return BAUD;
	-- An if-then-else expression for memory sizes: ``value1``, if ``cond`` is true, else ``value2``.
	function ite(cond : boolean; value1 : MEMORY; value2 : MEMORY) return MEMORY;

	-- The smaller one of two times.
	function tmin(arg1 : T_TIME; arg2 : T_TIME) return T_TIME;
	-- The smaller one of two frequencies.
	function fmin(arg1 : FREQ; arg2 : FREQ) return FREQ;
	-- The smaller one of two baud rates.
	function bmin(arg1 : BAUD; arg2 : BAUD) return BAUD;
	-- The smaller one of two memory sizes.
	function mmin(arg1 : MEMORY; arg2 : MEMORY) return MEMORY;

	-- The larger one of two times.
	function tmax(arg1 : T_TIME; arg2 : T_TIME) return T_TIME;
	-- The larger one of two frequencies.
	function fmax(arg1 : FREQ; arg2 : FREQ) return FREQ;
	-- The larger one of two baud rates.
	function bmax(arg1 : BAUD; arg2 : BAUD) return BAUD;
	-- The larger one of two memory sizes.
	function mmax(arg1 : MEMORY; arg2 : MEMORY) return MEMORY;

	-- The smallest time in a vector; ``T_TIME'high`` for a null vector.
	function tmin(vec : T_TIMEVEC) return T_TIME;
	-- The smallest frequency in a vector; ``FREQ'high`` for a null vector.
	function fmin(vec : T_FREQVEC) return FREQ;
	-- The smallest baud rate in a vector; ``BAUD'high`` for a null vector.
	function bmin(vec : T_BAUDVEC) return BAUD;
	-- The smallest memory size in a vector; ``MEMORY'high`` for a null vector.
	function mmin(vec : T_MEMVEC) return MEMORY;

	-- The largest time in a vector; ``T_TIME'low`` for a null vector.
	function tmax(vec : T_TIMEVEC) return T_TIME;
	-- The largest frequency in a vector; ``0 Hz`` for a null vector.
	function fmax(vec : T_FREQVEC) return FREQ;
	-- The largest baud rate in a vector; ``0 Bd`` for a null vector.
	function bmax(vec : T_BAUDVEC) return BAUD;
	-- The largest memory size in a vector; ``0 Byte`` for a null vector.
	function mmax(vec : T_MEMVEC) return MEMORY;

	-- The sum of the times in a vector; ``0.0`` for a null vector.
	function tsum(vec : T_TIMEVEC) return T_TIME;
	-- The sum of the frequencies in a vector; ``0 Hz`` for a null vector.
	function fsum(vec : T_FREQVEC) return FREQ;
	-- The sum of the baud rates in a vector; ``0 Bd`` for a null vector.
	function bsum(vec : T_BAUDVEC) return BAUD;
	-- The sum of the memory sizes in a vector; ``0 Byte`` for a null vector.
	function msum(vec : T_MEMVEC) return MEMORY;

	-- The time of a whole number of femtoseconds, in seconds.
	function fs2Time(t_fs : integer) return T_TIME;
	-- The time of a whole number of picoseconds, in seconds.
	function ps2Time(t_ps : integer) return T_TIME;
	-- The time of a whole number of nanoseconds, in seconds: ``ns2Time(5)`` returns ``5.0e-9``.
	function ns2Time(t_ns : integer) return T_TIME;
	-- The time of a whole number of microseconds, in seconds.
	function us2Time(t_us : integer) return T_TIME;
	-- The time of a whole number of milliseconds, in seconds.
	function ms2Time(t_ms : integer) return T_TIME;
	-- The time of a whole number of seconds.
	function sec2Time(t_sec : integer) return T_TIME;

	-- The time of a real number of femtoseconds, in seconds.
	function fs2Time(t_fs : REAL) return T_TIME;
	-- The time of a real number of picoseconds, in seconds.
	function ps2Time(t_ps : REAL) return T_TIME;
	-- The time of a real number of nanoseconds, in seconds.
	function ns2Time(t_ns : REAL) return T_TIME;
	-- The time of a real number of microseconds, in seconds.
	function us2Time(t_us : REAL) return T_TIME;
	-- The time of a real number of milliseconds, in seconds: ``ms2Time(2.5)`` returns ``2.5e-3``.
	function ms2Time(t_ms : REAL) return T_TIME;
	-- The time of a real number of seconds.
	function sec2Time(t_sec : REAL) return T_TIME;

	-- The period of a frequency given as a whole number of Hertz, in seconds.
	--
	-- The frequency must not be ``0``, and must be in the range of :vhdl:type:`FREQ`.
	function Hz2Time(f_Hz : natural) return T_TIME;
	-- The period of a frequency given as a whole number of kilohertz: ``kHz2Time(4)`` returns ``250.0e-6``.
	function kHz2Time(f_kHz : natural) return T_TIME;
	-- The period of a frequency given as a whole number of megahertz, in seconds.
	function MHz2Time(f_MHz : natural) return T_TIME;
	-- The period of a frequency given as a whole number of gigahertz, in seconds.
	function GHz2Time(f_GHz : natural) return T_TIME;

	-- The period of a frequency given as a real number of Hertz, in seconds.
	--
	-- The frequency must not be ``0.0``. It isn't limited to the range of :vhdl:type:`FREQ`.
	function Hz2Time(f_Hz : REAL) return T_TIME;
	-- The period of a frequency given as a real number of kilohertz, in seconds.
	function kHz2Time(f_kHz : REAL) return T_TIME;
	-- The period of a frequency given as a real number of megahertz, in seconds.
	function MHz2Time(f_MHz : REAL) return T_TIME;
	-- The period of a frequency given as a real number of gigahertz: ``GHz2Time(5.0)`` returns ``200.0e-12``.
	function GHz2Time(f_GHz : REAL) return T_TIME;

	-- The frequency given as a whole number of Hertz.
	function Hz2Freq(f_Hz : natural) return FREQ;
	-- The frequency given as a whole number of kilohertz.
	function kHz2Freq(f_kHz : natural) return FREQ;
	-- The frequency given as a whole number of megahertz.
	function MHz2Freq(f_MHz : natural) return FREQ;
	-- The frequency given as a whole number of gigahertz; at most ``2``, if the type ``integer`` has 32 bits.
	function GHz2Freq(f_GHz : natural) return FREQ;

	-- The frequency given as a real number of Hertz, rounded to whole Hertz.
	function Hz2Freq(f_Hz : REAL) return FREQ;
	-- The frequency given as a real number of kilohertz, rounded to whole Hertz.
	function kHz2Freq(f_kHz : REAL) return FREQ;
	-- The frequency given as a real number of megahertz, rounded to whole Hertz.
	function MHz2Freq(f_MHz : REAL) return FREQ;
	-- The frequency given as a real number of gigahertz, rounded to whole Hertz.
	function GHz2Freq(f_GHz : REAL) return FREQ;

	-- The time ``t`` as a real number in the unit ``scale``: ``to_real(1500 ns, 1 us)`` returns ``1.5``.
	--
	-- ``scale`` must be one of ``1 fs``, ``1 ps``, ``1 ns``, ``1 us``, ``1 ms`` and ``1 sec``. For another value, an
	-- assertion of severity ``failure`` is reported. The precision is described at :vhdl:func:`div(time, time)`.
	function to_real(t : time; scale : time) return REAL;
	-- The time ``t`` as a multiple of ``scale``, which can be any time except ``0.0``.
	function to_real(t : T_TIME; scale : T_TIME) return REAL;
	-- The frequency ``f`` as a real number in the unit ``scale``: ``1 Hz``, ``1 kHz``, ``1 MHz`` or ``1000 MHz``.
	function to_real(f : FREQ; scale : FREQ) return REAL;
	-- The baud rate ``br`` as a real number in the unit ``scale``: ``1 Bd``, ``1 kBd``, ``1 MBd`` or ``1000 MBd``.
	function to_real(br : BAUD; scale : BAUD) return REAL;
	-- The memory size ``mem`` as a real number in the unit ``scale``: ``1 Byte``, ``1 KiB``, ``1 MiB`` or ``1024 MiB``.
	function to_real(mem : MEMORY; scale : MEMORY) return REAL;

	-- The time ``t`` as a multiple of ``scale``, rounded to an integer.
	--
	-- The rounding styles are:
	--
	-- * ``ROUND_TO_NEAREST``: to the nearest integer, and a half away from zero: ``2.5`` to ``3``, and ``-2.5`` to
	--   ``-3``.
	-- * ``ROUND_UP``: up to an integer: ``2.1`` to ``3``, and ``-2.1`` to ``-2``.
	-- * ``ROUND_DOWN``: down to an integer: ``2.9`` to ``2``, and ``-2.1`` to ``-3``.
	--
	-- For ``ROUND_TO_ZERO`` and ``ROUND_TO_INF``, an assertion of severity ``failure`` is reported.
	function to_int(
		t             : T_TIME;                               -- The time to convert.
		scale         : T_TIME;                               -- The unit, which can be any time except ``0.0``.
		RoundingStyle : T_ROUNDING_STYLE := ROUND_TO_NEAREST  -- The rounding style.
	) return integer;
	-- The frequency ``f`` in the unit ``scale``, rounded to an integer.
	function to_int(
		f             : FREQ;                                 -- The frequency to convert.
		scale         : FREQ;                                 -- The unit: ``1 Hz``, ``1 kHz``, ``1 MHz`` or ``1000 MHz``.
		RoundingStyle : T_ROUNDING_STYLE := ROUND_TO_NEAREST  -- The rounding style as for a time.
	) return integer;
	-- The baud rate ``br`` in the unit ``scale``, rounded to an integer.
	function to_int(
		br            : BAUD;                                 -- The baud rate to convert.
		scale         : BAUD;                                 -- The unit: ``1 Bd``, ``1 kBd``, ``1 MBd`` or ``1000 MBd``.
		RoundingStyle : T_ROUNDING_STYLE := ROUND_TO_NEAREST  -- The rounding style as for a time.
	) return integer;
	-- The memory size ``mem`` in the unit ``scale``, rounded to an integer. The default is to round up, in contrast to
	-- the other types: ``to_int(1025 Byte, 1 KiB)`` returns ``2``.
	function to_int(
		mem           : MEMORY;                       -- The memory size to convert.
		scale         : MEMORY;                       -- The unit: ``1 Byte``, ``1 KiB``, ``1 MiB`` or ``1024 MiB``.
		RoundingStyle : T_ROUNDING_STYLE := ROUND_UP  -- The rounding style as for a time.
	) return integer;

	-- The number of clock cycles needed for the time ``Timing``, for a clock given by its period.
	--
	-- By default, the number is rounded up, so the clock cycles take at least the time ``Timing``: 95 ns are 10 clock
	-- cycles of 10 ns. The rounding styles ``ROUND_TO_ZERO`` and ``ROUND_TO_INF`` aren't supported: An assertion of
	-- severity ``failure`` is reported. If :vhdl:const:`C_PHYSICAL_REPORT_TIMING_DEVIATION` is ``true``, each call
	-- reports a note.
	--
	-- .. attention::
	--
	--    The quotient of two real numbers isn't always exact. If the time is a multiple of the period, ``ROUND_UP`` can
	--    return 1 clock cycle too many, and ``ROUND_DOWN`` 1 clock cycle too few:
	--    ``TimingToCycles(ns2Time(30), ns2Time(10))`` returns ``4``, not ``3``.
	function TimingToCycles(
		Timing        : T_TIME;                       -- The time to reach; greater than ``0.0``.
		Clock_Period  : T_TIME;                       -- The period of the clock; greater than ``0.0``.
		RoundingStyle : T_ROUNDING_STYLE := ROUND_UP  -- ``ROUND_UP``, ``ROUND_DOWN`` or ``ROUND_TO_NEAREST``.
	) return natural;
	-- The number of clock cycles needed for the time ``Timing`` as above, for a clock given by its frequency.
	function TimingToCycles(
		Timing          : T_TIME;                       -- The time to reach; greater than ``0.0``.
		Clock_Frequency : FREQ;                         -- The frequency of the clock; not ``0 Hz``.
		RoundingStyle   : T_ROUNDING_STYLE := ROUND_UP  -- ``ROUND_UP``, ``ROUND_DOWN`` or ``ROUND_TO_NEAREST``.
	) return natural;

	-- The duration of a number of clock cycles in seconds, for a clock given by its period.
	function CyclesToDelay(Cycles : natural; Clock_Period : T_TIME) return T_TIME;
	-- The duration of a number of clock cycles in seconds, for a clock given by its frequency, which must not be
	-- ``0 Hz``.
	function CyclesToDelay(Cycles : natural; Clock_Frequency : FREQ) return T_TIME;

	-- The time ``t`` as a string with a unit from ``fs`` to ``sec``: ``to_string(1500 ns, 3)`` returns ``"1.500 us"``.
	--
	-- ``precision`` is the number of digits after the decimal point. For ``0``, there is still 1 digit. The unit is
	-- chosen before the number is rounded, so ``to_string(999999 Hz, 2)`` returns ``"1000.00 kHz"``.
	function to_string(t : time; precision : natural) return string;
	-- The time ``t``, given in seconds, as a string with a unit from ``fs`` to ``sec``.
	function to_string(t : T_TIME; precision : natural) return string;
	-- The frequency ``f`` as a string with a unit from ``Hz`` to ``GHz``: ``to_string(1250 MHz, 2)`` returns
	-- ``"1.25 GHz"``.
	function to_string(f : FREQ; precision : natural) return string;
	-- The baud rate ``br`` as a string with a unit from ``Bd`` to ``GBd``: ``to_string(115200 Bd, 1)`` returns
	-- ``"115.2 kBd"``.
	function to_string(br : BAUD; precision : natural) return string;
	-- The memory size ``mem`` as a string with a unit from ``B`` to ``GiB``: ``to_string(1536 Byte, 3)`` returns
	-- ``"1.500 KiB"``.
	function to_string(mem : MEMORY; precision : natural) return string;

	-- Units of the types above, which aren't supported:
	--    GHz = 1000 MHz; -- suffix not supported because Vivado maps 1 GHz to 1 Hz
	--    GBd = 1000 MBd; -- suffix not supported because Vivado maps 1 GBd to 1 Bd
	--    GiB = 1024 MiB; -- suffix not supported because Vivado maps 1 GiB to 1 B
	-- Function for T_TIME: include package PoC.utils instead.
	--    function ite(cond : BOOLEAN; value1 : T_TIME;  value2 : T_TIME)  return T_TIME;
end package;


package body physical is

	-- WORKAROUND: for simulators with a "Minimal Time Resolution" > 1 fs
	--  Version:  all
	--  Vendors:  all
	--  Issue:
	--    Some simulators use a lower minimal time resolution (MTR) than the VHDL
	--    standard (LRM) defines (1 fs). Usually, the MTR is set to 1 ps or 1 ns.
	--    Most simulators allow the user to specify a higher MTR -> check the
	--    simulator documentation.
	--  Solution:
	--    The currently set MTR can be calculated in VHDL. Using the correct MTR
	--    can prevent cleared intermediate values and division by zero errors.
	--  Examples:
	--    Mentor Graphics QuestaSim/ModelSim (vSim): default MTR = ? ??
	--    Xilinx ISE Simulator (iSim):               default MTR = 1 ps
	--    Xilinx Vivado Simulator (xSim):            default MTR = 1 ps
	function MinimalTimeResolutionInSimulation return time is
	begin
		if    (1 fs > 0 sec) then  return 1 fs;
		elsif  (1 ps > 0 sec) then  return 1 ps;
		elsif  (1 ns > 0 sec) then  return 1 ns;
		elsif  (1 us > 0 sec) then  return 1 us;
		elsif  (1 ms > 0 sec) then  return 1 ms;
		else                      return 1 sec;
		end if;
	end function;

	-- real division for physical types
	-- ===========================================================================
	function div(a : time; b : time) return REAL is
		constant MTRIS  : time    := MinimalTimeResolutionInSimulation;
		variable a_real : real;
		variable b_real : real;
	begin
		-- WORKAROUND: for Altera Quartus
		--  Version:  all
		--  Issue:
		--    Results of TIME arithmetic must be in 32-bit integer range, because
		--    the internally used 64-bit integer for type TIME can not be
		--    represented in VHDL.
		--  Solution:
		--    Pre- and post-scale all values to stay in the integer range.
		if    a < 1 us  then
			a_real  := real(a / MTRIS);
		elsif a < 1 ms  then
			a_real  := real(a / (1000 * MTRIS)) * 1000.0;
		elsif a < 1 sec then
			a_real  := real(a / (1000000 * MTRIS)) * 1000000.0;
		else
			a_real  := real(a / (1000000000 * MTRIS)) * 1000000000.0;
		end if;

		if    b < 1 us  then
			b_real  := real(b / MTRIS);
		elsif b < 1 ms  then
			b_real  := real(b / (1000 * MTRIS)) * 1000.0;
		elsif b < 1 sec then
			b_real  := real(b / (1000000 * MTRIS)) * 1000000.0;
		else
			b_real  := real(b / (1000000000 * MTRIS)) * 1000000000.0;
		end if;

		return a_real / b_real;
	end function;

	function div(a : T_TIME; b : T_TIME) return REAL is
	begin
		return a / b;
	end function;

	function div(a : FREQ; b : FREQ) return REAL is
	begin
		return real(a / 1 Hz) / real(b / 1 Hz);
	end function;

	function div(a : BAUD; b : BAUD) return REAL is
	begin
		return real(a / 1 Bd) / real(b / 1 Bd);
	end function;

	function div(a : MEMORY; b : MEMORY) return REAL is
	begin
		return real(a / 1 Byte) / real(b / 1 Byte);
	end function;

	-- conversion functions
	-- ===========================================================================
	function to_time(f : FREQ) return time is -- can be used by testbenches without restrictions
		variable res : time;
	begin
		res := div(1000 MHz, f) * 1 ns;
		if POC_VERBOSE then
			report "to_time: f= " & to_string(f, 3) & "  return " & to_string(res, 3) severity note;
		end if;
		return res;
	end function;

	function to_time(f : FREQ) return T_TIME is
		variable res : T_TIME;
	begin
		if SYNTHESIS_TOOL = SYNTHESIS_TOOL_XILINX_VIVADO then --Vivado does not itself complain about divide by zero
			if f <= 0 Hz then -- yes, can be negative in Vivado!
				report "to_time: Invalid f=" & FREQ'image(f) severity failure;
				return 0.0;
			end if;
		end if;
		res := 1.0 / real(f / 1 Hz);
		if POC_VERBOSE then
			report "to_time: f= " & to_string(f, 3) & "  return " & to_string(res, 3) severity note;
		end if;
		return res;
	end function;

	function to_freq(p : T_TIME) return FREQ is
		variable res : FREQ;
	begin
		if p <= 0.0 then
			report "to_freq: Invalid p=" & T_TIME'image(p) severity failure;
			return 0 Hz;
		end if;
		if (p >= 500.0e-12) then  res := integer(1.0 / p) * 1 Hz;
		else report "to_freq: input period exceeds output frequency scale." severity failure;
		end if;
		if POC_VERBOSE then
			report "to_freq: p= " & to_string(p, 3) & "  return " & to_string(res, 3) severity note;
		end if;
		return res;
	end function;

	function to_freq(br : BAUD) return FREQ is
		variable res : FREQ;
	begin
		res := (br / 1 Bd)  * 1  Hz;
		if POC_VERBOSE then
			report "to_freq: br= " & to_string(br, 3) & "  return " & to_string(res, 3) severity note;
		end if;
		return res;
	end function;

	function to_baud(str : string) return BAUD is
		variable pos    : integer;
		variable int    : natural;
		variable base    : positive;
		variable frac    : natural;
		variable digits  : natural;
	begin
		pos      := str'low;
		int      := 0;
		frac    := 0;
		digits  := 0;
		-- read integer part
		for i in pos to str'high loop
			if chr_isDigit(str(i)) then    int := int * 10 + to_digit_dec(str(i));
			elsif (str(i) = '.') then                pos  := -i;  exit;
			elsif (str(i) = ' ') then                pos  := i;    exit;
			else                                    pos := 0;    exit;
			end if;
		end loop;
		-- read fractional part
		if ((pos < 0) and (-pos < str'high)) then
			for i in -pos+1 to str'high loop
				if ((frac = 0) and (str(i) = '0')) then  next;
				elsif chr_isDigit(str(i)) then  frac  := frac * 10 + to_digit_dec(str(i));
				elsif (str(i) = ' ') then                digits  := i + pos - 1;  pos  := i;  exit;
				else                                                            pos  := 0;  exit;
				end if;
			end loop;
		end if;
		-- abort if format is unknown
		if pos = 0 then report "to_baud: Unknown format" severity FAILURE;  end if;
		-- parse unit
		pos := pos + 1;
		if ((pos + 1 = str'high) and (str(pos to pos + 1) = "Bd")) then
																		return int * 1 Bd;
		elsif (pos + 2 = str'high) then
			if (str(pos to pos + 2) = "kBd") then
				if frac = 0 then          return (int * 1 kBd);
				elsif (digits <= 3) then    return (int * 1 kBd) + (frac * 10**(3 - digits) * 1 Bd);
				else                        return (int * 1 kBd) + (frac / 10**(digits - 3) * 100 Bd);
				end if;
			elsif (str(pos to pos + 2) = "MBd") then
				if frac = 0 then          return (int * 1 kBd);
				elsif (digits <= 3) then    return (int * 1 MBd) + (frac * 10**(3 - digits) * 1 kBd);
				elsif (digits <= 6) then    return (int * 1 MBd) + (frac * 10**(6 - digits) * 1 Bd);
				else                        return (int * 1 MBd) + (frac / 10**(digits - 6) * 100000 Bd);
				end if;
			elsif (str(pos to pos + 2) = "GBd") then
				if frac = 0 then          return (int * 1 kBd);
				elsif (digits <= 3) then    return (int * 1000 MBd) + (frac * 10**(3 - digits) * 1 MBd);
				elsif (digits <= 6) then    return (int * 1000 MBd) + (frac * 10**(6 - digits) * 1 kBd);
				elsif (digits <= 9) then    return (int * 1000 MBd) + (frac * 10**(9 - digits) * 1 Bd);
				else                        return (int * 1000 MBd) + (frac / 10**(digits - 9) * 100000000 Bd);
				end if;
			else
				report "to_baud: Unknown unit." severity FAILURE;
			end if;
		else
			report "to_baud: Unknown format" severity FAILURE;
		end if;
		return 0 Bd;
	end function;

	function to_baud(f : FREQ)     return BAUD is
		variable res : BAUD;
	begin
		if SYNTHESIS_TOOL = SYNTHESIS_TOOL_XILINX_VIVADO then --Vivado does not itself complain about divide by zero
			if f <= 0 Hz then -- yes, can be negative in Vivado!
				report "to_baud: Invalid f=" & FREQ'image(f) severity failure;
				return 0 Bd;
			end if;
		end if;
		res := (f / 1 Hz)  * 1  Bd;
		if POC_VERBOSE then
			report "to_baud: f= " & to_string(f, 3) & "  return " & to_string(res, 3) severity note;
		end if;
		return res;
	end function;

	function to_baud(p : T_TIME)   return BAUD is
		variable res : BAUD;
	begin
		if p <= 0.0 then
			report "to_freq: Invalid p=" & T_TIME'image(p) severity failure;
			return 0 Bd;
		end if;
		if (p >= 500.0e-12) then  res := integer(1.0 / p) * 1 Bd;
			else report "to_baud: input period exceeds output Boudrate scale." severity failure;
		end if;
		if POC_VERBOSE then
			report "to_baud: p= " & to_string(p, 3) & "  return " & to_string(res, 3) severity note;
		end if;
		return res;
	end function;

	-- inter-type arithmetic
	-- ===========================================================================
	function "/"(x : real; t : time) return FREQ is
	begin
		return  x*div(1 ms, t) * 1 kHz;
	end function;
	function "/"(x : real; f : FREQ) return time is
	begin
		return  x*div(1 kHz, f) * 1 ms;
	end function;
	function "*"(t : time; f : FREQ) return real is
	begin
		return  div(t, 1.0/f);
	end function;
	function "*"(f : FREQ; t : time) return real is
	begin
		return  div(f, 1.0/t);
	end function;

	-- if-then-else
	-- ===========================================================================
	--  include package PoC.utils instead.
	--function ite(cond : BOOLEAN; value1 : T_TIME;  value2 : T_TIME) return T_TIME is
	--begin
	--  if cond then
	--    return value1;
	--  else
	--    return value2;
	--  end if;
	--end function;

	function ite(cond : boolean; value1 : FREQ;  value2 : FREQ) return FREQ is
	begin
		if cond then
			return value1;
		else
			return value2;
		end if;
	end function;

	function ite(cond : boolean; value1 : BAUD;  value2 : BAUD) return BAUD is
	begin
		if cond then
			return value1;
		else
			return value2;
		end if;
	end function;

	function ite(cond : boolean; value1 : MEMORY;  value2 : MEMORY) return MEMORY is
	begin
		if cond then
			return value1;
		else
			return value2;
		end if;
	end function;

	-- min/ max for 2 arguments
	-- ===========================================================================
	-- Calculates: min(arg1, arg2) for times
	function tmin(arg1 : T_TIME; arg2 : T_TIME) return T_TIME is
	begin
		if arg1 < arg2 then return arg1; end if;
		return arg2;
	end function;

	-- Calculates: min(arg1, arg2) for frequencies
	function fmin(arg1 : FREQ; arg2 : FREQ) return FREQ is
	begin
		if arg1 < arg2 then return arg1; end if;
		return arg2;
	end function;

	-- Calculates: min(arg1, arg2) for symbols per second
	function bmin(arg1 : BAUD; arg2 : BAUD) return BAUD is
	begin
		if arg1 < arg2 then return arg1; end if;
		return arg2;
	end function;

	-- Calculates: min(arg1, arg2) for memory
	function mmin(arg1 : MEMORY; arg2 : MEMORY) return MEMORY is
	begin
		if arg1 < arg2 then return arg1; end if;
		return arg2;
	end function;

	-- Calculates: max(arg1, arg2) for times
	function tmax(arg1 : T_TIME; arg2 : T_TIME) return T_TIME is
	begin
		if arg1 > arg2 then return arg1; end if;
		return arg2;
	end function;

	-- Calculates: max(arg1, arg2) for frequencies
	function fmax(arg1 : FREQ; arg2 : FREQ) return FREQ is
	begin
		if arg1 > arg2 then return arg1; end if;
		return arg2;
	end function;

	-- Calculates: max(arg1, arg2) for symbols per second
	function bmax(arg1 : BAUD; arg2 : BAUD) return BAUD is
	begin
		if arg1 > arg2 then return arg1; end if;
		return arg2;
	end function;

	-- Calculates: max(arg1, arg2) for memory
	function mmax(arg1 : MEMORY; arg2 : MEMORY) return MEMORY is
	begin
		if arg1 > arg2 then return arg1; end if;
		return arg2;
	end function;

	-- min/max/sum as vector aggregation
	-- ===========================================================================
	-- Calculates: min(vec) for a time vector
	function tmin(vec : T_TIMEVEC)  return T_TIME is
		variable  res : T_TIME := T_TIME'high;
	begin
		for i in vec'range loop
			if vec(i) < res then
				res := vec(i);
			end if;
		end loop;
		return  res;
	end function;

	-- Calculates: min(vec) for a frequency vector
	function fmin(vec : T_FREQVEC)  return FREQ is
		variable  res : FREQ := FREQ'high;
	begin
		for i in vec'range loop
			if (integer(FREQ'pos(vec(i))) < integer(FREQ'pos(res))) then -- Quartus workaround
				res := vec(i);
			end if;
		end loop;
		return  res;
	end function;

	-- Calculates: min(vec) for a baud vector
	function bmin(vec : T_BAUDVEC)  return BAUD is
		variable  res : BAUD := BAUD'high;
	begin
		for i in vec'range loop
			if (integer(BAUD'pos(vec(i))) < integer(BAUD'pos(res))) then -- Quartus workaround
				res := vec(i);
			end if;
		end loop;
		return  res;
	end function;

	-- Calculates: min(vec) for a memory vector
	function mmin(vec : T_MEMVEC)  return MEMORY is
		variable  res : MEMORY := MEMORY'high;
	begin
		for i in vec'range loop
			if (integer(MEMORY'pos(vec(i))) < integer(MEMORY'pos(res))) then -- Quartus workaround
				res := vec(i);
			end if;
		end loop;
		return  res;
	end function;

	-- Calculates: max(vec) for a time vector
	function tmax(vec : T_TIMEVEC)  return T_TIME is
		variable  res : T_TIME := T_TIME'low;
	begin
		for i in vec'range loop
			if vec(i) > res then
				res := vec(i);
			end if;
		end loop;
		return  res;
	end function;

	-- Calculates: max(vec) for a frequency vector
	function fmax(vec : T_FREQVEC)  return FREQ is
		variable  res : FREQ := FREQ'low;
	begin
		for i in vec'range loop
			if (integer(FREQ'pos(vec(i))) > integer(FREQ'pos(res))) then -- Quartus workaround
				res := vec(i);
			end if;
		end loop;
		return  res;
	end function;

	-- Calculates: max(vec) for a baud vector
	function bmax(vec : T_BAUDVEC)  return BAUD is
		variable  res : BAUD := BAUD'low;
	begin
		for i in vec'range loop
			if (integer(BAUD'pos(vec(i))) > integer(BAUD'pos(res))) then -- Quartus workaround
				res := vec(i);
			end if;
		end loop;
		return  res;
	end function;

	-- Calculates: max(vec) for a memory vector
	function mmax(vec : T_MEMVEC)  return MEMORY is
		variable  res : MEMORY := MEMORY'low;
	begin
		for i in vec'range loop
			if (integer(MEMORY'pos(vec(i))) > integer(MEMORY'pos(res))) then -- Quartus workaround
				res := vec(i);
			end if;
		end loop;
		return  res;
	end function;

	-- Calculates: sum(vec) for a time vector
	function tsum(vec : T_TIMEVEC)  return T_TIME is
		variable  res : T_TIME := 0.0;
	begin
		for i in vec'range loop
			res  := res + vec(i);
		end loop;
		return  res;
	end function;

	-- Calculates: sum(vec) for a frequency vector
	function fsum(vec : T_FREQVEC)  return FREQ is
		variable  res : FREQ := 0 Hz;
	begin
		for i in vec'range loop
			res  := res + vec(i);
		end loop;
		return  res;
	end function;

	-- Calculates: sum(vec) for a baud vector
	function bsum(vec : T_BAUDVEC)  return BAUD is
		variable  res : BAUD := 0 Bd;
	begin
		for i in vec'range loop
			res  := res + vec(i);
		end loop;
		return  res;
	end function;

	-- Calculates: sum(vec) for a memory vector
	function msum(vec : T_MEMVEC)  return MEMORY is
		variable  res : MEMORY := 0 Byte;
	begin
		for i in vec'range loop
			res  := res + vec(i);
		end loop;
		return  res;
	end function;

	-- convert standard types (NATURAL, REAL) to time (T_TIME)
	-- ===========================================================================
	function fs2Time(t_fs : integer) return T_TIME is
	begin
		return real(t_fs) * 1.0e-15;
	end function;

	function ps2Time(t_ps : integer) return T_TIME is
	begin
		return real(t_ps) * 1.0e-12;
	end function;

	function ns2Time(t_ns : integer) return T_TIME is
	begin
		return real(t_ns) * 1.0e-9;
	end function;

	function us2Time(t_us : integer) return T_TIME is
	begin
		return real(t_us) * 1.0e-6;
	end function;

	function ms2Time(t_ms : integer) return T_TIME is
	begin
		return real(t_ms) * 1.0e-3;
	end function;

	function sec2Time(t_sec : integer) return T_TIME is
	begin
		return real(t_sec);
	end function;

	function fs2Time(t_fs : REAL) return T_TIME is
	begin
		return t_fs * 1.0e-15;
	end function;

	function ps2Time(t_ps : REAL) return T_TIME is
	begin
		return t_ps * 1.0e-12;
	end function;

	function ns2Time(t_ns : REAL) return T_TIME is
	begin
		return t_ns * 1.0e-9;
	end function;

	function us2Time(t_us : REAL) return T_TIME is
	begin
		return t_us * 1.0e-6;
	end function;

	function ms2Time(t_ms : REAL) return T_TIME is
	begin
		return t_ms * 1.0e-3;
	end function;

	function sec2Time(t_sec : REAL) return T_TIME is
	begin
		return t_sec;
	end function;

	-- convert standard types (NATURAL, REAL) to period (T_TIME)
	-- ===========================================================================
	function Hz2Time(f_Hz : natural) return T_TIME is
	begin
		return to_time(Hz2Freq(f_Hz));
	end function;

	function kHz2Time(f_kHz : natural) return T_TIME is
	begin
		return to_time(kHz2Freq(f_kHz));
	end function;

	function MHz2Time(f_MHz : natural) return T_TIME
	 is
	begin
		return to_time(MHz2Freq(f_MHz));
	end function;

	function GHz2Time(f_GHz : natural) return T_TIME is
	begin
		return to_time(GHz2Freq(f_GHz));
	end function;

	function Hz2Time(f_Hz : REAL) return T_TIME is
	begin
		return 1.0 / f_Hz;
	end function;

	function kHz2Time(f_kHz : REAL) return T_TIME is
	begin
		return 1.0e-3 / f_kHz;
	end function;

	function MHz2Time(f_MHz : REAL) return T_TIME is
	begin
		return 1.0e-6 / f_MHz;
	end function;

	function GHz2Time(f_GHz : REAL) return T_TIME is
	begin
		return 1.0e-9 / f_GHz;
	end function;

	-- convert standard types (NATURAL, REAL) to frequency (FREQ)
	-- ===========================================================================
	function Hz2Freq(f_Hz : natural) return FREQ is
	begin
		return f_Hz * 1 Hz;
	end function;

	function kHz2Freq(f_kHz : natural) return FREQ is
	begin
		return f_kHz * 1 kHz;
	end function;

	function MHz2Freq(f_MHz : natural) return FREQ is
	begin
		return f_MHz * 1 MHz;
	end function;

	function GHz2Freq(f_GHz : natural) return FREQ is
	begin
		return f_GHz * 1000 MHz;
	end function;

	-- *Hz2Freq: convert to integer first for Vivado
	function Hz2Freq(f_Hz : REAL )return FREQ is
	begin
		return integer(f_Hz) * 1 Hz;
	end function;

	function kHz2Freq(f_kHz : REAL )return FREQ is
	begin
		return integer(f_kHz * 1000.0) * 1 Hz;
	end function;

	function MHz2Freq(f_MHz : REAL )return FREQ is
	begin
		return integer(f_MHz * 1000000.0) * 1 Hz;
	end function;

	function GHz2Freq(f_GHz : REAL )return FREQ is
	begin
		return integer(f_GHz * 1000000000.0) * 1 Hz;
	end function;

	-- convert physical types to standard type (REAL)
	-- ===========================================================================
	function to_real(t : time; scale : time) return REAL is
	begin
		if    (scale = 1  fs) then  return div(t, 1   fs);
		elsif  (scale = 1  ps) then  return div(t, 1   ps);
		elsif  (scale = 1  ns) then  return div(t, 1   ns);
		elsif  (scale = 1  us) then  return div(t, 1   us);
		elsif  (scale = 1  ms) then  return div(t, 1   ms);
		elsif  (scale = 1 sec) then  return div(t, 1 sec);
		else  report "to_real: scale must have a value of '1 <unit>'" severity failure;
		return 0.0;
		end if;
	end function;

	function to_real(t : T_TIME; scale : T_TIME) return REAL is
	begin
		if SYNTHESIS_TOOL = SYNTHESIS_TOOL_XILINX_VIVADO then --Vivado does not itself complain about divide by zero
			if scale = 0.0 then
				report "to_real: Invalid scale=" & T_TIME'image(scale) severity failure;
				return 0.0;
			end if;
		end if;
		return t/scale;
	end function;

	function to_real(f : FREQ; scale : FREQ) return REAL is
	begin
		if    (scale = 1  Hz) then  return div(f, 1   Hz);
		elsif  (scale = 1 kHz) then  return div(f, 1 kHz);
		elsif  (scale = 1 MHz) then  return div(f, 1 MHz);
		elsif  (scale = 1000 MHz) then  return div(f, 1000 MHz);
		else  report "to_real: scale must have a value of '1 <unit>'" severity failure;
		end if;
		return 0.0;
	end function;

	function to_real(br : BAUD; scale : BAUD) return REAL is
	begin
		if    (scale = 1  Bd) then  return div(br, 1  Bd);
		elsif  (scale = 1 kBd) then  return div(br, 1 kBd);
		elsif  (scale = 1 MBd) then  return div(br, 1 MBd);
		elsif  (scale = 1000 MBd) then  return div(br, 1000 MBd);
		else  report "to_real: scale must have a value of '1 <unit>'" severity failure;
		end if;
		return 0.0;
	end function;

	function to_real(mem : MEMORY; scale : MEMORY) return REAL is
	begin
		if    (scale = 1 Byte)  then  return div(mem, 1  Byte);
		elsif  (scale = 1 KiB)    then  return div(mem, 1 KiB);
		elsif  (scale = 1 MiB)    then  return div(mem, 1 MiB);
		elsif  (scale = 1024 MiB) then  return div(mem, 1024 MiB);
		else  report "to_real: scale must have a value of '1 <unit>'" severity failure;
		end if;
		return 0.0;
	end function;

	-- convert physical types to standard type (INTEGER)
	-- ===========================================================================
	function to_int(t : T_TIME; scale : T_TIME; RoundingStyle : T_ROUNDING_STYLE := ROUND_TO_NEAREST) return integer is
	begin
		case RoundingStyle is
			when ROUND_UP =>          return integer(ceil(to_real(t, scale)));
			when ROUND_DOWN =>        return integer(floor(to_real(t, scale)));
			when ROUND_TO_NEAREST =>  return integer(round(to_real(t, scale)));
			when others =>            null;
		end case;
		report "to_int: unsupported RoundingStyle: " & T_ROUNDING_STYLE'image(RoundingStyle) severity failure;
		return 0;
	end function;

	function to_int(f : FREQ; scale : FREQ; RoundingStyle : T_ROUNDING_STYLE := ROUND_TO_NEAREST) return integer is
	begin
		case RoundingStyle is
			when ROUND_UP =>          return integer(ceil(to_real(f, scale)));
			when ROUND_DOWN =>        return integer(floor(to_real(f, scale)));
			when ROUND_TO_NEAREST =>  return integer(round(to_real(f, scale)));
			when others =>            null;
		end case;
		report "to_int: unsupported RoundingStyle: " & T_ROUNDING_STYLE'image(RoundingStyle) severity failure;
		return 0;
	end function;

	function to_int(br : BAUD; scale : BAUD; RoundingStyle : T_ROUNDING_STYLE := ROUND_TO_NEAREST) return integer is
	begin
		case RoundingStyle is
			when ROUND_UP =>          return integer(ceil(to_real(br, scale)));
			when ROUND_DOWN =>        return integer(floor(to_real(br, scale)));
			when ROUND_TO_NEAREST =>  return integer(round(to_real(br, scale)));
			when others =>            null;
		end case;
		report "to_int: unsupported RoundingStyle: " & T_ROUNDING_STYLE'image(RoundingStyle) severity failure;
		return 0;
	end function;

	function to_int(mem : MEMORY; scale : MEMORY; RoundingStyle : T_ROUNDING_STYLE := ROUND_UP) return integer is
	begin
		case RoundingStyle is
			when ROUND_UP =>          return integer(ceil(to_real(mem, scale)));
			when ROUND_DOWN =>        return integer(floor(to_real(mem, scale)));
			when ROUND_TO_NEAREST =>  return integer(round(to_real(mem, scale)));
			when others =>            null;
		end case;
		report "to_int: unsupported RoundingStyle: " & T_ROUNDING_STYLE'image(RoundingStyle) severity failure;
		return 0;
	end function;

	-- calculate needed counter cycles to achieve a given 1. timing/delay and 2. frequency/period
	-- ===========================================================================
	--  @param Timing          A given timing or delay, which should be achieved
	--  @param Clock_Period    The period of the circuits clock
	--  @RoundingStyle        Default = ROUND_UP; other choises: ROUND_UP, ROUND_DOWN, ROUND_TO_NEAREST
	function TimingToCycles(Timing : T_TIME; Clock_Period : T_TIME; RoundingStyle : T_ROUNDING_STYLE := ROUND_UP) return natural is
		variable res_real  : REAL;
		variable res_nat  : natural;
		variable res_time  : T_TIME;
		variable res_dev  : REAL;
	begin
		if SYNTHESIS_TOOL = SYNTHESIS_TOOL_XILINX_VIVADO then --Vivado does not itself complain about divide by zero
			if Clock_Period = 0.0 then
				report "TimingToCycles: Invalid Clock_Period=" & T_TIME'image(Clock_period) severity failure;
				return 0;
			end if;
		end if;
		res_real := div(Timing, Clock_Period);
		case RoundingStyle is
			when ROUND_TO_NEAREST =>  res_nat := natural(round(res_real));
			when ROUND_UP =>          res_nat := natural(ceil(res_real));
			when ROUND_DOWN =>        res_nat := natural(floor(res_real));
			when others =>  report "RoundingStyle '" & T_ROUNDING_STYLE'image(RoundingStyle) & "' not supported." severity failure;
		end case;
		res_time  := CyclesToDelay(res_nat, Clock_Period);
		res_dev    := (div(res_time, Timing) - 1.0) * 100.0;

		if POC_VERBOSE then
			report "TimingToCycles: " &   LF &
						 "  Timing: " &          to_string(Timing, 3) & LF &
						 "  Clock_Period: " &    to_string(Clock_Period, 3) & LF &
						 "  RoundingStyle: " &  str_substr(T_ROUNDING_STYLE'image(RoundingStyle), 7) & LF &
						 "  res_real = " &      str_format(res_real, 3) & LF &
						 "  => " &              integer'image(res_nat)
			severity note;
		end if;

		if C_PHYSICAL_REPORT_TIMING_DEVIATION then
			report "TimingToCycles (timing deviation report): " & LF &
						 "  timing to achieve: " & to_string(Timing, 3) & LF &
						 "  calculated cycles: " & integer'image(res_nat) & " cy" & LF &
						 "  resulting timing:  " & to_string(res_time, 3) & LF &
						 "  deviation:         " & to_string(res_time - Timing, 3) & " (" & str_format(res_dev, 2) & "%)"
			severity note;
		end if;

		return res_nat;
	end function;

	function TimingToCycles(Timing : T_TIME; Clock_Frequency  : FREQ; RoundingStyle : T_ROUNDING_STYLE := ROUND_UP) return natural is
	begin
		return TimingToCycles(Timing, to_time(Clock_Frequency), RoundingStyle);
	end function;

	function CyclesToDelay(Cycles : natural; Clock_Period : T_TIME) return T_TIME is
	begin
		return Clock_Period * real(Cycles);
	end function;

	function CyclesToDelay(Cycles : natural; Clock_Frequency : FREQ) return T_TIME is
	begin
		return CyclesToDelay(Cycles, to_time(Clock_Frequency));
	end function;

	-- convert and format physical types to STRING
	function to_string(t : time; precision : natural) return string is
		variable tt     : time;
		variable unit    : string(1 to 3)  := (others => NUL);
		variable value  : REAL;
	begin
		tt := abs t;
		if (tt < 1 ps) then
			unit(1 to 2)  := "fs";
			value          := to_real(tt, 1 fs);
		elsif (tt < 1 ns) then
			unit(1 to 2)  := "ps";
			value          := to_real(tt, 1 ps);
		elsif (tt < 1 us) then
			unit(1 to 2)  := "ns";
			value          := to_real(tt, 1 ns);
		elsif (tt < 1 ms) then
			unit(1 to 2)  := "us";
			value          := to_real(tt, 1 us);
		elsif (tt < 1 sec) then
			unit(1 to 2)  := "ms";
			value          := to_real(tt, 1 ms);
		else
			unit          := "sec";
			value          := to_real(tt, 1 sec);
		end if;

		return ite(t >= 0 fs, str_format(value, precision) & " " & str_trim(unit),
										'-' & str_format(value, precision) & " " & str_trim(unit));
	end function;

	function to_string(t : T_TIME; precision : natural) return string is
		variable tt     : T_TIME;
		variable unit    : string(1 to 3)  := (others => NUL);
		variable value  : real;
	begin
		tt := abs t;
		if (tt < 1.0e-12) then
			unit(1 to 2)  := "fs";
			value          := to_real(tt, 1.0e-15);
		elsif (tt < 1.0e-9) then
			unit(1 to 2)  := "ps";
			value          := to_real(tt, 1.0e-12);
		elsif (tt < 1.0e-6) then
			unit(1 to 2)  := "ns";
			value          := to_real(tt, 1.0e-9);
		elsif (tt < 1.0e-3) then
			unit(1 to 2)  := "us";
			value          := to_real(tt, 1.0e-6);
		elsif (tt < 1.0) then
			unit(1 to 2)  := "ms";
			value          := to_real(tt, 1.0e-3);
		else
			unit          := "sec";
			value          := to_real(tt, 1.0);
		end if;

		return ite(t >= 0.0, str_format(value, precision) & " " & str_trim(unit),
									 '-' & str_format(value, precision) & " " & str_trim(unit));
	end function;

	function to_string(f : FREQ; precision : natural) return string is
		variable unit    : string(1 to 3)  := (others => NUL);
		variable value  : REAL;
	begin
		if (f < 1 kHz) then
			unit(1 to 2)  := "Hz";
			value          := to_real(f, 1 Hz);
		elsif (f < 1 MHz) then
			unit          := "kHz";
			value          := to_real(f, 1 kHz);
		elsif (f < 1000 MHz) then
			unit          := "MHz";
			value          := to_real(f, 1 MHz);
		else
			unit          := "GHz";
			value          := to_real(f, 1000 MHz);
		end if;

		return str_format(value, precision) & " " & str_trim(unit);
	end function;

	function to_string(br : BAUD; precision : natural) return string is
		variable unit    : string(1 to 3)  := (others => NUL);
		variable value  : REAL;
	begin
		if (br < 1 kBd) then
			unit(1 to 2)  := "Bd";
			value          := to_real(br, 1 Bd);
		elsif (br < 1 MBd) then
			unit          := "kBd";
			value          := to_real(br, 1 kBd);
		elsif (br < 1000 MBd) then
			unit          := "MBd";
			value          := to_real(br, 1 MBd);
		else
			unit          := "GBd";
			value          := to_real(br, 1000 MBd);
		end if;

		return str_format(value, precision) & " " & str_trim(unit);
	end function;

	function to_string(mem : MEMORY; precision : natural) return string is
		variable unit    : string(1 to 3)  := (others => NUL);
		variable value  : REAL;
	begin
		if (mem < 1 KiB) then
			unit(1)        := 'B';
			value          := to_real(mem, 1 Byte);
		elsif (mem < 1 MiB) then
			unit          := "KiB";
			value          := to_real(mem, 1 KiB);
		elsif (mem < 1024 MiB) then
			unit          := "MiB";
			value          := to_real(mem, 1 MiB);
		else
			unit          := "GiB";
			value          := to_real(mem, 1024 MiB);
		end if;

		return str_format(value, precision) & " " & str_trim(unit);
	end function;

end package body;
