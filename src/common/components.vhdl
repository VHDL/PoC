-- =============================================================================
-- Authors:           Patrick Lehmann
--
-- License:
-- =============================================================================
-- Copyright 2025-2026 The PoC-Library Authors
-- Copyright 2007-2016 Technische Universitaet Dresden - Germany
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

use     work.utils.all;


-- Common primitives like flip-flops, counters, shift registers, comparators and multiplexers as functions, so each is
-- used in a single line of code.
--
-- * Registers: :vhdl:func:`registered` makes a register optional.
-- * Flip-flops: RS flip-flops, e.g. :vhdl:func:`ffrs`, D flip-flops, e.g. :vhdl:func:`ffdse`, and T flip-flops, e.g.
--   :vhdl:func:`fftre`.
-- * Counters: :vhdl:func:`upcounter_next` counts up, and :vhdl:func:`downcounter_neg` checks the end of a counter
--   counting down.
-- * Shift registers, e.g. :vhdl:func:`shreg_left`, and rotate registers, e.g. :vhdl:func:`rreg_left`.
-- * Comparators, e.g. :vhdl:func:`comp(unsigned, unsigned)`, and multiplexers, e.g.
--   :vhdl:func:`mux(std_logic, std_logic, std_logic)`.
--
-- The functions for flip-flops, counters and shift registers compute the next value from the current value. The
-- assignment with a clock edge creates the register, so set, reset and enable are synchronous:
--
-- .. code-block:: VHDL
--
--    Counter <= upcounter_next(cnt => Counter, rst => Reset, en => Enable) when rising_edge(Clock);
--
-- .. attention::
--
--    The parameter ``INIT`` of some functions is the reset value, not the value after programming the device, e.g. an
--    FPGA. The initial value must be set in the declaration of the signal.
package components is
	-- The condition for an optional register: ``rising_edge(Clock)``, if ``IsRegistered`` is ``true``, else ``true``.
	--
	-- For example, ``Output <= Input when registered(Clock, ADD_REGISTER);`` is a register or a wire.
	function registered(signal Clock : std_logic; constant IsRegistered : boolean) return boolean;

	-- The next value of an RS flip-flop. The reset has priority over the set.
	function ffrs(q : std_logic; rst : std_logic := '0'; set : std_logic := '0') return std_logic;
	-- The next value of an RS flip-flop. The set has priority over the reset.
	function ffsr(q : std_logic; rst : std_logic := '0'; set : std_logic := '0') return std_logic;
	-- The next value of a D flip-flop with reset and enable. The reset has priority over the enable.
	function ffdre(
		q             : std_logic;         -- The current value.
		d             : std_logic;         -- The next value, if enabled.
		rst           : std_logic := '0';  -- The reset.
		en            : std_logic := '1';  -- The enable; the value is kept for ``'0'``.
		constant INIT : std_logic := '0'   -- The reset value; a synthesis supports only ``'0'`` and ``'1'``.
	) return std_logic;
	-- The next value of a register of D flip-flops with reset and enable. The reset has priority over the enable.
	--
	-- If ``INIT`` is shorter than ``q``, it's filled up with ``'0'``.
	--
	-- .. attention::
	--
	--    ``d`` must have the same index range as ``q``, because the bits are assigned by their index. The range of a
	--    literal is ascending, so for ``q(3 downto 0)``, the function ``ffdre(q, "0011")`` returns ``"1100"``.
	function ffdre(
		q             : std_logic_vector;                    -- The current value.
		d             : std_logic_vector;                    -- The next value, if enabled.
		rst           : std_logic := '0';                    -- The reset.
		en            : std_logic := '1';                    -- The enable; the value is kept for ``'0'``.
		constant INIT : std_logic_vector := (0 to 0 => '0')  -- The reset value; by default, all bits are ``'0'``.
	) return std_logic_vector;
	-- The next value of a D flip-flop with set and enable. The set has priority over the enable.
	function ffdse(
		q   : std_logic;         -- The current value.
		d   : std_logic;         -- The next value, if enabled.
		set : std_logic := '0';  -- The set: the next value is ``'1'``.
		en  : std_logic := '1'   -- The enable; the value is kept for ``'0'``.
	) return std_logic;
	-- The next value of a T flip-flop with reset and enable. The reset has priority over the enable.
	function fftre(
		q             : std_logic;         -- The current value.
		t             : std_logic;         -- The toggle: the value is inverted, if enabled.
		rst           : std_logic := '0';  -- The reset.
		en            : std_logic := '1';  -- The enable; the value is kept for ``'0'``.
		constant INIT : std_logic := '0'   -- The reset value; a synthesis supports only ``'0'`` and ``'1'``.
	) return std_logic;
	-- The next value of a T flip-flop with set and enable. The set has priority over the enable.
	function fftse(
		q   : std_logic;         -- The current value.
		t   : std_logic;         -- The toggle: the value is inverted, if enabled.
		set : std_logic := '0';  -- The set: the next value is ``'1'``.
		en  : std_logic := '1'   -- The enable; the value is kept for ``'0'``.
	) return std_logic;

	-- The next value of a counter counting up. The reset has priority over the enable.
	--
	-- After its highest value, the counter continues with ``0``.
	function upcounter_next(
		cnt           : unsigned;          -- The current value.
		rst           : std_logic := '0';  -- The reset.
		en            : std_logic := '1';  -- The enable; the value is kept for ``'0'``.
		constant INIT : natural := 0       -- The reset value.
	) return unsigned;
	-- ``'1'``, if a counter counting up has reached ``value``.
	--
	-- The comparison is optimized: it checks only the bits, which are ``'1'`` in ``value``. So the result is correct only
	-- for a counter, which doesn't count further than ``value``. For the value ``5``, the result is also ``'1'`` for
	-- ``7``.
	function upcounter_equal(cnt : unsigned; value : natural) return std_logic;
	-- The next value of a counter counting down, with a signal as reset value. The reset has priority over the enable.
	--
	-- The counter doesn't stop at ``0``: it continues with negative numbers, see :vhdl:func:`downcounter_neg`. After its
	-- lowest value, it continues with its highest value.
	function downcounter_next(
		cnt  : signed;            -- The current value, with 1 bit more than ``init``.
		init : unsigned;          -- The reset value.
		rst  : std_logic := '0';  -- The reset.
		en   : std_logic := '1'   -- The enable; the value is kept for ``'0'``.
	) return signed;
	-- The next value of a counter counting down, with a constant as reset value. The reset has priority over the enable.
	--
	-- The counter must have at least ``log2ceil(INIT) + 2`` bits, else an assertion of severity ``failure`` is reported.
	-- For example, 5 bits are needed for ``7``. This isn't checked for ``0``.
	function downcounter_next(
		cnt           : signed;            -- The current value.
		rst           : std_logic := '0';  -- The reset.
		en            : std_logic := '1';  -- The enable; the value is kept for ``'0'``.
		constant INIT : natural := 0       -- The reset value.
	) return signed;
	-- Intended to be ``'1'``, if a counter counting down has reached ``value``.
	--
	-- .. attention::
	--
	--    The result is wrong: it's always ``'1'``, except for the value ``0`` and the counter ``-1``.
	function downcounter_equal(cnt : signed; value : integer) return std_logic;
	-- ``'1'``, if a counter counting down is negative.
	--
	-- A counter starting with ``N`` is negative after ``N + 1`` steps. ``cnt`` must have a descending range.
	function downcounter_neg(cnt : signed) return std_logic;

	-- The next value of a shift register shifting to the left, without a reset.
	--
	-- The bit ``i`` is inserted on the right side, and the leftmost bit is lost: ``"1001"`` and ``'1'`` become
	-- ``"0011"``. If ``en`` is ``'0'``, the value is kept. ``q`` must have a descending range.
	function shreg_left(q : std_logic_vector; i : std_logic; en : std_logic := '1') return std_logic_vector;
	-- The next value of a shift register shifting to the right, without a reset. The bit ``i`` is inserted on the left
	-- side.
	--
	-- .. attention::
	--
	--    The function can't be used: It reads the bit ``q'right - 1``, which doesn't exist, so a simulation is aborted.
	function shreg_right(q : std_logic_vector; i : std_logic; en : std_logic := '1') return std_logic_vector;
	-- The next value of a register rotating to the left, without a reset.
	--
	-- The leftmost bit is moved to the right side: ``"1001"`` becomes ``"0011"``. If ``en`` is ``'0'``, the value is
	-- kept. ``q`` must have a descending range.
	function rreg_left(q : std_logic_vector; en : std_logic := '1') return std_logic_vector;
	-- The next value of a register rotating to the right, without a reset. The rightmost bit is moved to the left side.
	--
	-- .. attention::
	--
	--    The function can't be used: It reads the bit ``q'right - 1``, which doesn't exist, so a simulation is aborted.
	function rreg_right(q : std_logic_vector; en : std_logic := '1') return std_logic_vector;

	-- Compare two vectors as unsigned numbers. Each call reports a warning about this conversion.
	--
	-- The result has 2 bits:
	--
	-- * ``"10"``: ``value1`` is less than ``value2``.
	-- * ``"00"``: Both values are equal.
	-- * ``"01"``: ``value1`` is greater than ``value2``.
	function comp(value1 : std_logic_vector; value2 : std_logic_vector) return std_logic_vector;
	-- Compare two unsigned numbers: ``"10"`` for less, ``"00"`` for equal, and ``"01"`` for greater.
	function comp(value1 : unsigned; value2 : unsigned) return unsigned;
	-- Compare two signed numbers: ``"10"`` for less, ``"00"`` for equal, and ``"01"`` for greater.
	function comp(value1 : signed; value2 : signed) return signed;
	-- ``'1'``, if all bits of a vector are ``'0'``. The result for a null vector is ``'0'``.
	function comp_allzero(value : std_logic_vector) return std_logic;
	-- ``'1'``, if all bits of an unsigned number are ``'0'``.
	function comp_allzero(value : unsigned) return std_logic;
	-- ``'1'``, if all bits of a signed number are ``'0'``.
	function comp_allzero(value : signed) return std_logic;
	-- ``'1'``, if all bits of a vector are ``'1'``. The result for a null vector is ``'0'``.
	function comp_allone(value : std_logic_vector) return std_logic;
	-- ``'1'``, if all bits of an unsigned number are ``'1'``.
	function comp_allone(value : unsigned) return std_logic;
	-- ``'1'``, if all bits of a signed number are ``'1'``.
	function comp_allone(value : signed) return std_logic;

	-- A multiplexer for single bits: ``sl0``, if ``sel`` is ``'0'``, and ``sl1``, if ``sel`` is ``'1'``.
	function mux(sel : std_logic; sl0 : std_logic; sl1 : std_logic) return std_logic;
	-- A multiplexer for vectors of the same length: ``slv0``, if ``sel`` is ``'0'``, and ``slv1``, if ``sel`` is ``'1'``.
	function mux(sel : std_logic; slv0 : std_logic_vector; slv1 : std_logic_vector) return std_logic_vector;
	-- A multiplexer for unsigned numbers of the same length: ``us0``, if ``sel`` is ``'0'``, and ``us1``, if ``sel`` is
	-- ``'1'``.
	function mux(sel : std_logic; us0 : unsigned; us1 : unsigned) return unsigned;
	-- A multiplexer for signed numbers of the same length: ``s0``, if ``sel`` is ``'0'``, and ``s1``, if ``sel`` is
	-- ``'1'``.
	function mux(sel : std_logic; s0 : signed; s1 : signed) return signed;
end package;


package body components is
	-- implement an optional register stage
	-- ===========================================================================
	function registered(signal Clock : std_logic; constant IsRegistered : boolean) return boolean is
	begin
		return ite(IsRegistered, rising_edge(Clock), TRUE);
	end function;

	-- FlipFlops
	-- ===========================================================================
	-- D-flipflop with reset and enable
	function ffdre(q : std_logic; d : std_logic; rst : std_logic := '0'; en : std_logic := '1'; constant INIT : std_logic := '0') return std_logic is
	begin
		if not SIMULATION then
			if (INIT = '0') then
				return ((d and en) or (q and not en)) and not rst;
			elsif (INIT = '1') then
				return ((d and en) or (q and not en)) or rst;
			else
				report "Unsupported INIT value for synthesis." severity FAILURE;
				return 'X';
			end if;
		elsif (rst = '1') then
			return INIT;
		else
			return ((d and en) or (q and not en));
		end if;
	end function;

	function ffdre(q : std_logic_vector; d : std_logic_vector; rst : std_logic := '0'; en : std_logic := '1'; constant INIT : std_logic_vector := (0 to 0 => '0')) return std_logic_vector is
		constant INIT_I    : std_logic_vector(q'range)    := resize(INIT, q'length);
		variable Result    : std_logic_vector(q'range);
	begin
		for i in q'range loop
			Result(i)    := ffdre(q => q(i), d => d(i), rst => rst, en => en, INIT => INIT_I(i));
		end loop;
		return Result;
	end function;

	-- D-flipflop with set and enable
	function ffdse(q : std_logic; d : std_logic; set : std_logic := '0'; en : std_logic := '1') return std_logic is
	begin
		return ffdre(q => q, d => d, rst => set, en => en, INIT => '1');
	end function;

	-- T-flipflop with reset and enable
	function fftre(q : std_logic; t : std_logic; rst : std_logic := '0'; en : std_logic := '1'; constant INIT : std_logic := '0') return std_logic is
	begin
		if not SIMULATION then
			if (INIT = '0') then
				return ((not q and (t and en)) or (q and not (t and en))) and not rst;
			elsif (INIT = '1') then
				return ((not q and (t and en)) or (q and not (t and en))) or rst;
			else
				report "Unsupported INIT value for synthesis." severity FAILURE;
				return 'X';
			end if;
		elsif (rst = '1') then
			return INIT;
		else
			return ((not q and (t and en)) or (q and not (t and en)));
		end if;
	end function;

	-- T-flipflop with set and enable
	function fftse(q : std_logic; t : std_logic; set : std_logic := '0'; en : std_logic := '1') return std_logic is
	begin
		return fftre(q => q, t => t, rst => set, en => en, INIT => '1');
	end function;

	-- RS-flipflop with dominant rst
	function ffrs(q : std_logic; rst : std_logic := '0'; set : std_logic := '0') return std_logic is
	begin
		return (q or set) and not rst;
	end function;

	-- RS-flipflop with dominant set
	function ffsr(q : std_logic; rst : std_logic := '0'; set : std_logic := '0') return std_logic is
	begin
		return (q and not rst) or set;
	end function;


	-- Counters
	-- ===========================================================================
	-- up-counter
	function upcounter_next(cnt : unsigned; rst : std_logic := '0'; en : std_logic := '1'; constant INIT : natural := 0) return unsigned is
	begin
		if (rst = '1') then
			return to_unsigned(INIT, cnt'length);
		elsif (en = '1') then
			return cnt + 1;
		else
			return cnt;
		end if;
	end function;

	function upcounter_equal(cnt : unsigned; value : natural) return std_logic is
	begin
		-- optimized comparison for only up counting values
		return to_sl((cnt and to_unsigned(value, cnt'length)) = value);
	end function;

	-- down-counter
	function downcounter_next(cnt : signed; init : unsigned; rst : std_logic := '0'; en : std_logic := '1') return signed is
	begin
		if (rst = '1') then
			return signed('0' & init);
		elsif (en = '1') then
			return cnt - 1;
		else
			return cnt;
		end if;
	end function;

	function downcounter_next(cnt : signed; rst : std_logic := '0'; en : std_logic := '1'; constant INIT : natural := 0) return signed is
	begin
		if INIT > 0 then
			assert (log2ceil(INIT) +1) <= (cnt'length -1) report "PoC.components.downcounter_next: INIT overflows the counter sizes!" severity failure;
		end if;

		if (rst = '1') then
			return to_signed(INIT, cnt'length);
		elsif (en = '1') then
			return cnt - 1;
		else
			return cnt;
		end if;
	end function;

	function downcounter_equal(cnt : signed; value : integer) return std_logic is
	begin
		-- optimized comparison for only down counting values
		return to_sl((cnt nor to_signed(value, cnt'length)) /= value);
	end function;

	function downcounter_neg(cnt : signed) return std_logic is
	begin
		return cnt(cnt'high);
	end function;

	-- Shift/Rotate Registers
	-- ===========================================================================
	function shreg_left(q : std_logic_vector; i : std_logic; en : std_logic := '1') return std_logic_vector is
	begin
		return mux(en, q, q(q'left - 1 downto q'right) & i);
	end function;

	function shreg_right(q : std_logic_vector; i : std_logic; en : std_logic := '1') return std_logic_vector is
	begin
		return mux(en, q, i & q(q'left downto q'right - 1));
	end function;

	function rreg_left(q : std_logic_vector; en : std_logic := '1') return std_logic_vector is
	begin
		return mux(en, q, q(q'left - 1 downto q'right) & q(q'left));
	end function;

	function rreg_right(q : std_logic_vector; en : std_logic := '1') return std_logic_vector is
	begin
		return mux(en, q, q(q'right) & q(q'left downto q'right - 1));
	end function;

	-- compare functions
	-- ===========================================================================
	-- Returns, when
	--  1-    => value1 < value2 (difference is negative)
	--  00    => value1 = value2 (difference is zero)
	--  -1    => value1 > value2 (difference is positive)
	function comp(value1 : std_logic_vector; value2 : std_logic_vector) return std_logic_vector is
	begin
		report "Comparing two STD_LOGIC_VECTORs - implicit conversion to UNSIGNED" severity WARNING;
		return std_logic_vector(comp(unsigned(value1), unsigned(value2)));
	end function;

	function comp(value1 : unsigned; value2 : unsigned) return unsigned is
	begin
		if value1 < value2 then
			return "10";
		elsif value1 = value2 then
			return "00";
		else
			return "01";
		end if;
	end function;

	function comp(value1 : signed; value2 : signed) return signed is
	begin
		if value1 < value2 then
			return "10";
		elsif value1 = value2 then
			return "00";
		else
			return "01";
		end if;
	end function;

	function comp_allzero(value  : std_logic_vector) return std_logic is
	begin
		return comp_allzero(unsigned(value));
	end function;

	function comp_allzero(value  : unsigned) return std_logic is
	begin
		return to_sl(value = (value'range => '0'));
	end function;

	function comp_allzero(value  : signed) return std_logic is
	begin
		return to_sl(value = (value'range => '0'));
	end function;

	function comp_allone(value  : std_logic_vector) return std_logic is
	begin
		return comp_allone(unsigned(value));
	end function;

	function comp_allone(value  : unsigned) return std_logic is
	begin
		return to_sl(value = (value'range => '1'));
	end function;

	function comp_allone(value  : signed) return std_logic is
	begin
		return to_sl(value = (value'range => '1'));
	end function;


	-- multiplexers
	function mux(sel : std_logic; sl0 : std_logic; sl1 : std_logic) return std_logic is
	begin
		return (sl0 and not sel) or (sl1 and sel);
	end function;

	function mux(sel : std_logic; slv0 : std_logic_vector; slv1 : std_logic_vector) return std_logic_vector is
	begin
		return (slv0 and not (slv0'range => sel)) or (slv1 and (slv1'range => sel));
	end function;

	function mux(sel : std_logic; us0 : unsigned; us1 : unsigned) return unsigned is
	begin
		return (us0 and not (us0'range => sel)) or (us1 and (us1'range => sel));
	end function;

	function mux(sel : std_logic; s0 : signed; s1 : signed) return signed is
	begin
		return (s0 and not (s0'range => sel)) or (s1 and (s1'range => sel));
	end function;
end package body;
