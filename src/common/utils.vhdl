-- =============================================================================
-- Authors:   Thomas B. Preusser
--            Martin Zabel
--            Patrick Lehmann
--            Paul Genssler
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
--        http://www.apache.org/licenses/LICENSE-2.0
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


-- Common helper functions, types and constants, used by most parts of PoC.
--
-- * The environment: :vhdl:const:`SIMULATION` and :vhdl:const:`INTEGER_BITS`.
-- * Vectors of numbers, e.g. :vhdl:type:`natural_vector`, with operators to calculate with each element, and smaller
--   integer ranges, e.g. :vhdl:type:`T_UINT_8`.
-- * Enumerations, e.g. :vhdl:type:`T_POLARITY` and :vhdl:type:`T_BYTE_ORDER`, with operators.
-- * Integer arithmetic, e.g. :vhdl:func:`div_ceil`, :vhdl:func:`ceil_pow2` and :vhdl:func:`log2ceil`.
-- * Conditional expressions, e.g. :vhdl:func:`ite(boolean, integer, integer)` and :vhdl:func:`inc_if`.
-- * Minimum, maximum and sum, e.g. :vhdl:func:`imax(integer, integer)`, and the search for a number in a vector.
-- * Conversions between types, e.g. :vhdl:func:`to_slv(natural, positive)`, and BCD digits (:vhdl:type:`T_BCD`).
-- * Operations on vectors of bits: reductions, e.g. :vhdl:func:`slv_or`, changes of order, length or index range, e.g.
--   :vhdl:func:`swap`, the search for a set bit, and bit masks, e.g. :vhdl:func:`genmask_low`.
-- * Conversions between binary, Gray, one-hot and one-cold code, e.g. :vhdl:func:`onehot2bin`.
package utils is
	constant SIMULATION   : boolean;   -- ``true`` in a simulation, ``false`` in a synthesis.
	constant INTEGER_BITS : positive;  -- The number of bits of type ``integer`` in the used tool, e.g. ``32``.

	type natural_vector  is array(natural range <>) of natural;   -- A vector of natural numbers.
	type positive_vector is array(natural range <>) of positive;  -- A vector of positive numbers.

	-- Divide each element by ``int``, and round towards zero.
	function "/"(vec : integer_vector; int : integer) return integer_vector;
	-- Multiply each element by ``int``.
	function "*"(vec : integer_vector; int : integer) return integer_vector;
	-- Subtract ``int`` from each element.
	function "-"(vec : integer_vector; int : integer) return integer_vector;
	-- Add ``int`` to each element.
	function "+"(vec : integer_vector; int : integer) return integer_vector;
	-- Divide each element by ``int``, and round down.
	function "/"(vec : natural_vector; int : positive) return natural_vector;
	-- Multiply each element by ``int``.
	function "*"(vec : natural_vector; int : natural) return natural_vector;
	-- Subtract ``int`` from each element. A negative result is an error.
	function "-"(vec : natural_vector; int : integer) return natural_vector;
	-- Add ``int`` to each element. A negative result is an error.
	function "+"(vec : natural_vector; int : integer) return natural_vector;
	-- Divide each element by ``int``, and round down. A result of ``0`` is an error.
	function "/"(vec : positive_vector; int : positive) return positive_vector;
	-- Multiply each element by ``int``.
	function "*"(vec : positive_vector; int : positive) return positive_vector;
	-- Subtract ``int`` from each element. A result less than ``1`` is an error.
	function "-"(vec : positive_vector; int : integer) return positive_vector;
	-- Add ``int`` to each element. A result less than ``1`` is an error.
	function "+"(vec : positive_vector; int : integer) return positive_vector;
	-- Divide each element by ``int``.
	function "/"(vec : real_vector; int : real) return real_vector;
	-- Multiply each element by ``int``.
	function "*"(vec : real_vector; int : real) return real_vector;
	-- Subtract ``int`` from each element.
	function "-"(vec : real_vector; int : real) return real_vector;
	-- Add ``int`` to each element.
	function "+"(vec : real_vector; int : real) return real_vector;

	-- The elements of ``vec`` without the zeros.
	--
	-- The elements are taken from the lowest to the highest index, and the result starts at index ``0``. For example, the
	-- vector ``(0, 3, 0, 5)`` with the range ``0 to 3`` becomes ``(3, 5)``.
	--
	-- .. attention::
	--
	--    The lowest index of ``vec`` must be ``0``. Any other vector causes an index error.
	function remove_zero(vec : natural_vector) return positive_vector;
	-- A copy of ``vec`` starting at index ``0``, with the same limitation as the function above.
	function remove_zero(vec : positive_vector) return positive_vector;
	-- The elements of ``vec`` without the zeros as natural numbers, with the same limitation as the function above.
	function remove_zero(vec : natural_vector) return natural_vector;
	-- A copy of ``vec`` as natural numbers starting at index ``0``, with the same limitation as the function above.
	function remove_zero(vec : positive_vector) return natural_vector;

	subtype T_INT_8   is integer range -128 to 127;      -- The range of a signed number of 8 bits.
	subtype T_INT_16  is integer range -32768 to 32767;  -- The range of a signed number of 16 bits.
	subtype T_UINT_8  is integer range 0 to 255;         -- The range of an unsigned number of 8 bits.
	subtype T_UINT_16 is integer range 0 to 65535;       -- The range of an unsigned number of 16 bits.

	-- The implementation style of an IP core (Intellectual Property).
	type T_IPSTYLE is (
		IPSTYLE_UNKNOWN,  -- The style is unknown.
		IPSTYLE_HARD,     -- A hard IP core, which is a fixed block of the device.
		IPSTYLE_SOFT      -- A soft IP core, which is implemented in the logic of the device.
	);

	-- The order of the bits (or parts) of a word in a sequence.
	type T_BIT_ORDER is (
		LSB_FIRST,  -- The least-significant bit is the first one.
		MSB_FIRST   -- The most-significant bit is the first one.
	);
	-- The other bit order.
	function "not"(left : T_BIT_ORDER) return T_BIT_ORDER;

	-- The order of the bytes in a word (endianness).
	type T_BYTE_ORDER is (
		LITTLE_ENDIAN,  -- The least-significant byte is the first one.
		BIG_ENDIAN      -- The most-significant byte is the first one.
	);
	-- The other byte order.
	function "not"(left : T_BYTE_ORDER) return T_BYTE_ORDER;

	-- The active level of a signal.
	type T_POLARITY is (
		HIGH_ACTIVE,  -- The signal is active, if it's ``'1'``.
		LOW_ACTIVE    -- The signal is active, if it's ``'0'``.
	);
	-- The other polarity.
	function "not"(left : T_POLARITY) return T_POLARITY;
	-- ``right``, inverted for ``LOW_ACTIVE``.
	--
	-- The operator converts a signal with a configurable polarity to a high-active signal, and back.
	function "xor"(left : T_POLARITY; right : bit) return bit;
	-- Each bit of ``right``, inverted for ``LOW_ACTIVE``.
	function "xor"(left : T_POLARITY; right : bit_vector) return bit_vector;
	-- ``right``, inverted for ``LOW_ACTIVE``.
	function "xor"(left : T_POLARITY; right : std_logic) return std_logic;
	-- Each bit of ``right``, inverted for ``LOW_ACTIVE``.
	function "xor"(left : T_POLARITY; right : std_logic_vector) return std_logic_vector;
	-- ``left``, inverted for ``LOW_ACTIVE``.
	function "xor"(left : bit; right : T_POLARITY) return bit;
	-- Each bit of ``left``, inverted for ``LOW_ACTIVE``.
	function "xor"(left : bit_vector; right : T_POLARITY) return bit_vector;
	-- ``left``, inverted for ``LOW_ACTIVE``.
	function "xor"(left : std_logic; right : T_POLARITY) return std_logic;
	-- Each bit of ``left``, inverted for ``LOW_ACTIVE``.
	function "xor"(left : std_logic_vector; right : T_POLARITY) return std_logic_vector;
	-- ``right``, inverted for ``HIGH_ACTIVE``.
	--
	-- The operator converts a signal with a configurable polarity to a low-active signal, and back.
	function "xnor"(left : T_POLARITY; right : bit) return bit;
	-- Each bit of ``right``, inverted for ``HIGH_ACTIVE``.
	function "xnor"(left : T_POLARITY; right : bit_vector) return bit_vector;
	-- ``right``, inverted for ``HIGH_ACTIVE``.
	function "xnor"(left : T_POLARITY; right : std_logic) return std_logic;
	-- Each bit of ``right``, inverted for ``HIGH_ACTIVE``.
	function "xnor"(left : T_POLARITY; right : std_logic_vector) return std_logic_vector;
	-- ``left``, inverted for ``HIGH_ACTIVE``.
	function "xnor"(left : bit; right : T_POLARITY) return bit;
	-- Each bit of ``left``, inverted for ``HIGH_ACTIVE``.
	function "xnor"(left : bit_vector; right : T_POLARITY) return bit_vector;
	-- ``left``, inverted for ``HIGH_ACTIVE``.
	function "xnor"(left : std_logic; right : T_POLARITY) return std_logic;
	-- Each bit of ``left``, inverted for ``HIGH_ACTIVE``.
	function "xnor"(left : std_logic_vector; right : T_POLARITY) return std_logic_vector;

	-- The active edge of a clock.
	type T_CLOCK_EDGE is (
		RISING_EDGE,  -- The edge from ``'0'`` to ``'1'``.
		FALLING_EDGE  -- The edge from ``'1'`` to ``'0'``.
	);
	-- The other clock edge.
	function "not"(left : T_CLOCK_EDGE) return T_CLOCK_EDGE;

	-- The rounding of a real number to an integer.
	--
	-- .. attention::
	--
	--    No function of PoC supports ``ROUND_TO_ZERO`` and ``ROUND_TO_INF``.
	type T_ROUNDING_STYLE is (
		ROUND_TO_NEAREST,  -- Round to the nearest integer, and a half away from zero.
		ROUND_TO_ZERO,     -- Round towards zero.
		ROUND_TO_INF,      -- Round towards infinity.
		ROUND_UP,          -- Round to the next higher integer.
		ROUND_DOWN         -- Round to the next lower integer.
	);

	type T_BCD        is array(3 downto 0) of std_logic;    -- A decimal digit as a binary number (BCD).
	type T_BCD_VECTOR is array(natural range <>) of T_BCD;  -- A decimal number: a vector of BCD digits.
	constant C_BCD_MINUS : T_BCD := "1010";                 -- The code of a minus sign, e.g. on a 7-segment display.
	constant C_BCD_OFF   : T_BCD := "1011";                 -- The code of a digit which is switched off.

	-- The quotient ``a / b``, rounded up. For example, ``div_ceil(7, 3)`` returns ``3``.
	--
	-- .. attention::
	--
	--    ``a + b - 1`` must not be greater than ``integer'high``.
	function div_ceil(a : natural; b : positive) return natural;

	-- ``true``, if ``int`` is a power of 2: ``1``, ``2``, ``4``, ...
	--
	-- .. attention::
	--
	--    ``0`` causes an error. So does a number greater than ``2**30``, if ``integer`` has 32 bits.
	function is_pow2(int : natural) return boolean;
	-- The smallest power of 2, which isn't less than ``int``. For example, ``ceil_pow2(5)`` returns ``8``.
	--
	-- .. attention::
	--
	--    ``0`` causes an error. So does a number greater than ``2**30``, if ``integer`` has 32 bits.
	function ceil_pow2(int : natural) return positive;
	-- The largest power of 2, which isn't greater than ``int``. For example, ``floor_pow2(5)`` returns ``4``.
	--
	-- For ``0``, the result is ``0``.
	--
	-- .. attention::
	--
	--    If ``integer`` has 64 bits, the result is wrong for ``2**31`` and greater numbers, as only 31 bits are used.
	function floor_pow2(int : natural) return natural;

	-- The binary logarithm of ``arg``, rounded up: the number of bits needed for the values ``0`` to ``arg - 1``.
	--
	-- For example, ``log2ceil(8)`` returns ``3``, ``log2ceil(9)`` returns ``4``, and ``log2ceil(1)`` returns ``0``.
	function log2ceil(arg : positive) return natural;
	-- The binary logarithm of ``arg``, rounded up, but at least ``1``. So a vector of this size has at least one bit.
	function log2ceilnz(arg : positive) return positive;
	-- The decimal logarithm of ``arg``, rounded up: the number of digits needed for the values ``0`` to ``arg - 1``.
	--
	-- For example, ``log10ceil(1000)`` returns ``3``, and ``log10ceil(1)`` returns ``0``.
	--
	-- .. attention::
	--
	--    A number greater than ``10**9`` causes an error, if ``integer`` has 32 bits.
	function log10ceil(arg : positive) return natural;
	-- The decimal logarithm of ``arg``, rounded up, but at least ``1``. For ``0``, the result is ``1``.
	--
	-- The limit is the same as for :vhdl:func:`log10ceil`.
	function log10ceilnz(arg : natural) return positive;

	-- An if-then-else expression: ``value1``, if ``cond`` is true, else ``value2``.
	function ite(cond : boolean; value1 : boolean; value2 : boolean) return boolean;
	-- An if-then-else expression for integers.
	function ite(cond : boolean; value1 : integer; value2 : integer) return integer;
	-- An if-then-else expression for real numbers.
	function ite(cond : boolean; value1 : real; value2 : real) return real;
	-- An if-then-else expression for bits.
	function ite(cond : boolean; value1 : std_logic; value2 : std_logic) return std_logic;
	-- An if-then-else expression for vectors. Their lengths can be different, also in the overloads below.
	function ite(cond : boolean; value1 : std_logic_vector; value2 : std_logic_vector) return std_logic_vector;
	-- An if-then-else expression for vectors of type ``bit_vector``.
	function ite(cond : boolean; value1 : bit_vector; value2 : bit_vector) return bit_vector;
	-- An if-then-else expression for unsigned numbers.
	function ite(cond : boolean; value1 : unsigned; value2 : unsigned) return unsigned;
	-- An if-then-else expression for signed numbers.
	function ite(cond : boolean; value1 : signed; value2 : signed) return signed;
	-- An if-then-else expression for characters.
	function ite(cond : boolean; value1 : character; value2 : character) return character;
	-- An if-then-else expression for strings.
	function ite(cond : boolean; value1 : string; value2 : string) return string;

	-- ``value + increment``, if ``cond`` is true, else ``value``.
	function inc_if(cond : boolean; value : integer; increment : integer := 1) return integer;
	-- ``value - decrement``, if ``cond`` is true, else ``value``.
	function dec_if(cond : boolean; value : integer; decrement : integer := 1) return integer;

	-- The smaller one of two integers.
	function imin(arg1 : integer; arg2 : integer) return integer;
	-- The smaller one of two real numbers.
	alias rmin is IEEE.math_real.realmin[real, real return real];

	-- The smallest element of ``vec``. For an empty vector, it's the highest value of the type, e.g. ``integer'high``.
	function imin(vec : integer_vector) return integer;
	-- The smallest element of a vector of natural numbers.
	function imin(vec : natural_vector) return natural;
	-- The smallest element of a vector of positive numbers.
	function imin(vec : positive_vector) return positive;
	-- The smallest element of a vector of real numbers.
	function rmin(vec : real_vector) return real;

	-- The larger one of two integers.
	function imax(arg1 : integer; arg2 : integer) return integer;
	-- The larger one of two real numbers.
	alias rmax is IEEE.math_real.realmax[real, real return real];

	-- The largest element of ``vec``. For an empty vector, it's the lowest value of the type, e.g. ``integer'low``.
	function imax(vec : integer_vector) return integer;
	-- The largest element of a vector of natural numbers.
	function imax(vec : natural_vector) return natural;
	-- The largest element of a vector of positive numbers.
	function imax(vec : positive_vector) return positive;
	-- The largest element of a vector of real numbers.
	function rmax(vec : real_vector) return real;

	-- The sum of all elements of ``vec``; ``0`` for an empty vector.
	function isum(vec : natural_vector) return natural;
	-- The sum of all elements of a vector of positive numbers; ``0`` for an empty vector.
	function isum(vec : positive_vector) return natural;
	-- The sum of all elements of a vector of integers; ``0`` for an empty vector.
	function isum(vec : integer_vector) return integer;
	-- The sum of all elements of a vector of real numbers; ``0.0`` for an empty vector.
	function rsum(vec : real_vector) return real;

	-- The index of the leftmost element of ``vec``, which is equal to ``comp``; ``falseNum``, if there is none.
	function indexof(vec : integer_vector;  comp : integer;  falseNum : integer := -1) return integer;
	-- The index of the leftmost element equal to ``comp`` in a vector of natural numbers.
	function indexof(vec : natural_vector;  comp : natural;  falseNum : integer := -1) return integer;
	-- The index of the leftmost element equal to ``comp`` in a vector of positive numbers.
	function indexof(vec : positive_vector;  comp : positive; falseNum : integer := -1) return integer;
	-- The index of the leftmost element of ``vec``, which is about equal to ``comp``.
	--
	-- .. attention::
	--
	--    A negative ``comp`` is never found, as the limits of the comparison are swapped.
	function indexof(
		vec      : real_vector;       -- The vector to search in.
		comp     : real;              -- The number to search for.
		falseNum : integer := -1;     -- The result, if no element is found.
		epsilon  : real    := 1.0E-6  -- The accepted difference relative to ``comp``. So ``0.0`` must match exactly.
	) return integer;

	-- ``one``, if ``bool`` is true, else ``zero``.
	function to_int(bool : boolean; zero : integer := 0; one : integer := 1) return integer;
	-- ``one``, if ``sl`` is ``'1'``. Any other value, also ``'H'``, returns ``zero``.
	function to_int(sl : std_logic; zero : integer := 0; one : integer := 1) return integer;

	-- ``'1'``, if ``Value`` is true, else ``'0'``.
	function to_sl(Value : boolean)   return std_logic;
	-- The value of type ``std_logic`` with the character ``Value``; ``'X'`` for any other character, also in lower case.
	function to_sl(Value : character) return std_logic;

	-- The number ``Value`` as a vector with the range ``(Size - 1 downto 0)``.
	--
	-- If the number needs more bits, its upper bits are cut off, and ``numeric_std`` reports a warning.
	function to_slv(Value : natural; Size : positive)   return std_logic_vector;
	-- The unsigned number ``Value`` as a vector with the same range.
	function to_slv(Value : unsigned)                   return std_logic_vector;

	-- The BCD digit of the number ``Digit``, from ``0`` to ``9``. A larger number isn't reported as an error.
	function to_BCD(Digit : integer) return T_BCD;
	-- The BCD digit of the character ``Digit``, from ``'0'`` to ``'9'``. Any other one is wrong or an error.
	function to_BCD(Digit : character) return T_BCD;
	-- The BCD digit of an unsigned number, which must have 4 bits. Its value isn't checked.
	function to_BCD(Digit : unsigned) return T_BCD;
	-- The BCD digit of a vector, which must have 4 bits. Its value isn't checked.
	function to_BCD(Digit : std_logic_vector) return T_BCD;
	-- The number ``Value`` as a vector of BCD digits with the range ``(Size - 1 downto 0)``.
	--
	-- The least-significant digit has the index ``0``. For example, ``to_BCD_Vector(42, 3)`` returns the digits ``0``,
	-- ``4`` and ``2``.
	--
	-- .. attention::
	--
	--    ``Size`` must be given: if it's less than the number of digits, as the default value is, an index error occurs. A
	--    negative number causes an error, too.
	function to_BCD_Vector(
		Value : integer;          -- The number to convert, not negative.
		Size  : natural := 0;     -- The number of digits of the result.
		Fill  : T_BCD   := x"0"   -- The digit for the leading digits, which ``Value`` doesn't have.
	) return T_BCD_VECTOR;
	-- The string ``Value`` of decimal digits as a vector of BCD digits, with the same limitations as the function above.
	function to_BCD_Vector(
		Value : string;           -- The digits to convert.
		Size  : natural := 0;     -- The number of digits of the result.
		Fill  : T_BCD   := x"0"   -- The digit for the leading digits, which ``Value`` doesn't have.
	) return T_BCD_VECTOR;

	-- ``index``, limited to the range ``lowerBound`` to ``upperBound``.
	function bound(index : integer; lowerBound : integer; upperBound : integer) return integer;
	-- The unsigned number ``slv`` as an index; ``0`` for an empty vector.
	--
	-- In a simulation, the index is limited to ``max``, to prevent errors by an index out of range. In a synthesis, there
	-- is no limit, and so no additional logic.
	function to_index(
		slv : unsigned;      -- The number to convert.
		max : natural := 0   -- The highest index; ``0`` for no limit.
	) return integer;
	-- The vector ``slv``, read as an unsigned number, as an index. It's limited as in the function above.
	function to_index(
		slv : std_logic_vector;  -- The vector to convert.
		max : natural := 0       -- The highest index; ``0`` for no limit.
	) return integer;

	-- ``true``, if ``c`` is the character of a value of type ``std_logic``, in upper case.
	function is_sl(c : character) return boolean;

	-- All bits of ``vec``, combined by *or*; ``'0'`` for an empty vector.
	function slv_or  (vec : std_logic_vector) return std_logic;
	-- The inverted result of :vhdl:func:`slv_or`; ``'1'`` for an empty vector.
	function slv_nor (vec : std_logic_vector) return std_logic;
	-- All bits of ``vec``, combined by *and*; ``'1'`` for an empty vector.
	function slv_and (vec : std_logic_vector) return std_logic;
	-- The inverted result of :vhdl:func:`slv_and`; ``'0'`` for an empty vector.
	function slv_nand(vec : std_logic_vector) return std_logic;
	-- All bits of ``vec``, combined by *xor*: ``'1'`` for an odd number of ones; ``'0'`` for an empty vector.
	--
	-- There is no function ``slv_xnor``, as its result isn't well-defined: for an odd number of bits,
	-- ``not slv_xor(vec)`` isn't the same as all bits combined by *xnor*.
	function slv_xor (vec : std_logic_vector) return std_logic;

	-- The number of bits which are ``'1'`` (Hamming weight). An ``'H'`` isn't counted.
	function hammingWeight(v: std_logic_vector) return natural;

	-- Reverse the order of the bits. The result has the same range as ``vec``.
	function reverse(vec : std_logic_vector) return std_logic_vector;
	-- Reverse the order of the bits in a vector of type ``bit_vector``.
	function reverse(vec : bit_vector) return bit_vector;
	-- Reverse the order of the bits in an unsigned number.
	function reverse(vec : unsigned) return unsigned;

	-- Convert ``Value`` to ``real``, and scale it by :vhdl:func:`scale(real, integer, integer, T_ROUNDING_STYLE)`.
	--
	-- .. attention::
	--
	--    ``Value`` isn't scaled from a range of integers. Only ``0`` and ``1`` are in the range from ``0.0`` to ``1.0``:
	--    ``scale(2, 1, 4)`` returns ``9``.
	function scale(
		Value         : integer;                              -- The number to scale.
		Minimum       : integer;                              -- The smallest result.
		Maximum       : integer;                              -- The largest result.
		RoundingStyle : T_ROUNDING_STYLE := ROUND_TO_NEAREST  -- The rounding of the result.
	) return integer;
	-- Scale ``Value`` from the range ``0.0`` to ``1.0`` to an integer from ``Minimum`` to ``Maximum``.
	--
	-- With ``ROUND_TO_NEAREST``, each integer has a part of the same size in the range of ``Value``. So a random number
	-- stays evenly distributed. For example, ``scale(0.5, 1, 4)`` returns ``3``. If ``Maximum`` is less than ``Minimum``,
	-- the result is ``integer'low``.
	--
	-- .. attention::
	--
	--    * The limits of the range are not safe: ``1.0`` returns ``Maximum + 1``, and ``0.0`` returns ``Minimum - 1``, if
	--      ``Minimum`` isn't positive.
	--    * ``ROUND_UP`` can return ``Maximum + 1``, and ``ROUND_DOWN`` can return ``Minimum - 1``.
	--    * Any other rounding style is reported with severity ``failure``.
	function scale(
		Value         : real;                                 -- The number to scale, from ``0.0`` to ``1.0``.
		Minimum       : integer;                              -- The smallest result.
		Maximum       : integer;                              -- The largest result.
		RoundingStyle : T_ROUNDING_STYLE := ROUND_TO_NEAREST  -- The rounding of the result.
	) return integer;
	-- Scale ``Value`` from the range ``0.0`` to ``1.0`` to a real number from ``Minimum`` to ``Maximum``.
	--
	-- If ``Maximum`` is less than ``Minimum``, the result is ``real'low``.
	function scale(Value : real;    Minimum : real;    Maximum : real) return real;

	-- Change the length of ``vec`` at the end with the highest index. The lowest index and the direction don't change.
	--
	-- A longer vector is filled with ``fill``. For example, ``"1100"`` with the range ``3 downto 0`` becomes ``"001100"``
	-- with 6 bits, and ``"00"`` with 2 bits. Use the functions ``resize`` of ``numeric_std`` for signed and unsigned
	-- numbers.
	--
	-- .. attention::
	--
	--    A length of ``0`` causes an error, if the lowest index of ``vec`` is ``0``.
	function resize(
		vec    : bit_vector;  -- The vector to resize.
		length : natural;     -- The number of bits of the result.
		fill   : bit := '0'   -- The value of the added bits.
	) return bit_vector;
	-- Change the length of a vector of type ``std_logic_vector`` as the function above.
	function resize(
		vec    : std_logic_vector;  -- The vector to resize.
		length : natural;           -- The number of bits of the result.
		fill   : std_logic := '0'   -- The value of the added bits.
	) return std_logic_vector;

	-- Add ``ofs`` to the index of each bit: with ``2``, the range ``7 downto 0`` becomes ``9 downto 2``.
	function move(vec : std_logic_vector; ofs : integer) return std_logic_vector;

	-- Move the index range, so that the lowest index is ``0``: ``11 downto 4`` becomes ``7 downto 0``.
	function movez(vec : std_logic_vector) return std_logic_vector;

	-- Change the index range to an ascending one, e.g. from ``7 downto 0`` to ``0 to 7``. The leftmost bit stays leftmost.
	function ascend(vec : std_logic_vector) return std_logic_vector;
	-- Change the index range to a descending one, e.g. from ``0 to 7`` to ``7 downto 0``. The leftmost bit stays leftmost.
	function descend(vec : std_logic_vector) return std_logic_vector;

	-- Keep only the least-significant set bit: the ``'1'`` with the lowest index. Every other bit is ``'0'``.
	--
	-- For example, ``"00101100"`` with the range ``7 downto 0`` becomes ``"00000100"``. Without a set bit, all bits of the
	-- result are ``'0'``.
	function lssb(arg : std_logic_vector) return std_logic_vector;
	-- Keep only the rightmost set bit, for any range of ``arg``. The result has the range ``(arg'length - 1 downto 0)``.
	function lssb(arg : bit_vector) return bit_vector;

	-- The index of the least-significant set bit: the lowest index of a ``'1'``.
	--
	-- Without a set bit, the result is the lowest index of ``arg``, as if this bit is set.
	function lssb_idx(arg : std_logic_vector) return integer;
	-- The position of the rightmost set bit in a vector of type ``bit_vector``; ``0`` without a set bit.
	--
	-- .. attention::
	--
	--    The position is counted from the rightmost bit, which is ``0``. It's the index only for a range
	--    ``(n - 1 downto 0)``.
	function lssb_idx(arg : bit_vector) return integer;

	-- Keep only the most-significant set bit: the ``'1'`` with the highest index. Every other bit is ``'0'``.
	--
	-- For example, ``"00101100"`` with the range ``7 downto 0`` becomes ``"00100000"``. Without a set bit, all bits of the
	-- result are ``'0'``.
	function mssb(arg : std_logic_vector) return std_logic_vector;
	-- Keep only the leftmost set bit, for any range of ``arg``. The result has the range ``(arg'length - 1 downto 0)``.
	function mssb(arg : bit_vector) return bit_vector;
	-- The index of the most-significant set bit: the highest index of a ``'1'``.
	--
	-- Without a set bit, the result is the highest index of ``arg``, as if this bit is set.
	function mssb_idx(arg : std_logic_vector) return integer;
	-- The position of the leftmost set bit in a vector of type ``bit_vector``; ``arg'length - 1`` without a set bit.
	--
	-- .. attention::
	--
	--    The position is counted from the rightmost bit, which is ``0``. It's the index only for a range
	--    ``(n - 1 downto 0)``.
	function mssb_idx(arg : bit_vector) return integer;

	-- Reverse the order of the segments in ``slv``, e.g. of its bytes, to change the endianness.
	--
	-- For example, ``x"1234"`` with segments of 8 bits becomes ``x"3412"``. The result has the range
	-- ``(slv'length - 1 downto 0)``.
	--
	-- .. attention::
	--
	--    * The range of ``slv`` must be descending. An ascending range, also the one of a literal, causes an error.
	--    * If the length of ``slv`` isn't a multiple of ``Size``, the remaining bits on the left of the result are
	--      ``'U'``.
	function swap(
		slv  : std_logic_vector;  -- The vector to change.
		Size : positive           -- The number of bits of a segment.
	) return std_logic_vector;
	-- Divide ``slv`` into chunks, and reverse the order of the segments in each chunk by :vhdl:func:`swap`.
	--
	-- For example, ``x"1234"`` with 2 chunks and segments of 4 bits becomes ``x"2143"``.
	--
	-- .. attention::
	--
	--    * ``slv`` must have a range ``(n - 1 downto 0)``. Any other range, also the one of a literal, causes an error.
	--    * If the length of ``slv`` isn't a multiple of ``NumChunks``, or the length of a chunk isn't a multiple of
	--      ``Size``, the remaining bits are ``'U'``.
	function swapChunks(
		slv       : std_logic_vector;  -- The vector to change.
		Size      : positive;          -- The number of bits of a segment.
		NumChunks : positive := 1      -- The number of chunks.
	) return std_logic_vector;

	-- Reverse the order of the bits in each chunk of ``Chunksize`` bits. The order of the chunks doesn't change.
	--
	-- For example, ``"00101100"`` with chunks of 4 bits becomes ``"01000011"``.
	--
	-- .. attention::
	--
	--    * ``slv`` must have a range ``(n - 1 downto 0)``. Any other range, also the one of a literal, causes an error.
	--    * If the length of ``slv`` isn't a multiple of ``Chunksize``, the remaining bits on the left of the result are
	--      ``'U'``.
	function bit_swap(slv : std_logic_vector; Chunksize : positive) return std_logic_vector;

	-- A bit mask with ones on the left, and zeros on the right.
	--
	-- .. attention::
	--
	--    * The mask has only ``Bits - 1`` ones: ``genmask_high(3, 8)`` returns ``"11000000"``.
	--    * The range of the result is ascending, if ``Bits`` isn't ``0``. Assign the mask to a signal or constant with a
	--      descending range, before a bit is accessed by its index.
	function genmask_high(
		Bits       : natural;  -- The number of ones plus ``1``; ``0`` for no ones.
		MaskLength : positive  -- The number of bits of the mask.
	) return std_logic_vector;
	-- A bit mask with ``Bits`` ones on the right, and zeros on the left. ``genmask_low(3, 8)`` returns ``"00000111"``.
	--
	-- .. attention::
	--
	--    The range of the result is ascending, if ``Bits`` isn't ``0``. Assign the mask to a signal or constant with a
	--    descending range, before a bit is accessed by its index.
	function genmask_low(
		Bits       : natural;  -- The number of ones, at most ``MaskLength``.
		MaskLength : positive  -- The number of bits of the mask.
	) return std_logic_vector;
	-- A bit mask of alternating zeros and ones. For example, ``genmask_alternate(5)`` returns ``"01010"``.
	function genmask_alternate(
		len : positive;          -- The number of bits of the mask.
		lsb : std_logic := '0'   -- The value of the rightmost bit.
	) return std_logic_vector;

	-- Convert a one-hot code to a binary number: the index of the bit which is ``'1'``.
	--
	-- The result has enough bits for the highest index of ``onehot`` and for ``empty_val``. In a simulation, a code with
	-- more than one ``'1'`` is reported with severity ``warning``, and all bits of the result are ``'X'``. The same is
	-- done for a code without a ``'1'``, if ``empty_val`` is negative.
	function onehot2bin(
		onehot    : std_logic_vector;  -- The one-hot code.
		empty_val : integer := -1      -- The result for a code without a ``'1'``; negative, if this code is an error.
	) return unsigned;

	-- Convert a Gray code to a binary number. The result has the same range as ``gray_val``.
	function gray2bin (gray_val : std_logic_vector) return std_logic_vector;
	-- Convert a Gray code to an unsigned number.
	function gray2bin (gray_val : std_logic_vector) return unsigned;

	-- Convert a binary number to a one-hot code: only the bit with the index ``binary`` is ``'1'``.
	--
	-- For example, ``"10"`` becomes ``"0100"``. If ``bits`` is too small for the index, all bits are ``'0'``.
	function bin2onehot(
		binary : std_logic_vector;  -- The binary number.
		bits   : natural := 0       -- The number of bits of the code; ``0`` for ``2**binary'length`` bits.
	) return std_logic_vector;
	-- Convert an unsigned number to a one-hot code.
	function bin2onehot(
		binary : unsigned;     -- The unsigned number.
		bits   : natural := 0  -- The number of bits of the code; ``0`` for ``2**binary'length`` bits.
	) return std_logic_vector;

	-- Convert a binary number to a one-cold code of ``2**value'length`` bits, which is an inverted one-hot code.
	--
	-- For example, ``"10"`` becomes ``"1011"``.
	function bin2onecold(value : std_logic_vector) return std_logic_vector;
	-- Convert an unsigned number to a one-cold code.
	function bin2onecold(value : unsigned)         return std_logic_vector;

	-- Convert a binary number to a Gray code. The result has the same range as ``value``.
	function bin2gray(value : std_logic_vector) return std_logic_vector;
	-- Convert an unsigned number to a Gray code.
	function bin2gray(value : unsigned)         return std_logic_vector;

	-- FIXME: replace ``*min``, ``*max`` functions by VHDL-2008 minimum and maximum functions
	-- QUESTION: extract T_BCD to an own BCD package?
	--    => overloaded operators for +/-/=/... and conversion functions
end package;


package body utils is

	-- Environment
	-- ==========================================================================
	function is_simulation return boolean is
		variable temp : boolean := false;
	begin
		--synthesis translate_off
		temp := true;
		--synthesis translate_on

		return temp;
	end function;

	function get_integer_bits return positive is
	begin
		return integer(log2(real(integer'high))) +1;
	end function;


	-- deferred constant assignment
	constant SIMULATION   : boolean  := is_simulation;
	constant INTEGER_BITS : positive := get_integer_bits;

	-- Vector Opperations
	-- ===========================================================================
	function "/"(vec : integer_vector; int : integer) return integer_vector is
		variable result : vec'subtype;
	begin
		for i in vec'range loop
			result(i) := vec(i) / int;
		end loop;
		return result;
	end function;

	function "*"(vec : integer_vector; int : integer) return integer_vector is
		variable result : vec'subtype;
	begin
		for i in vec'range loop
			result(i) := vec(i) * int;
		end loop;
		return result;
	end function;

	function "-"(vec : integer_vector; int : integer) return integer_vector is
		variable result : vec'subtype;
	begin
		for i in vec'range loop
			result(i) := vec(i) - int;
		end loop;
		return result;
	end function;

	function "+"(vec : integer_vector; int : integer) return integer_vector is
		variable result : vec'subtype;
	begin
		for i in vec'range loop
			result(i) := vec(i) + int;
		end loop;
		return result;
	end function;

	function "/"(vec : natural_vector; int : positive) return natural_vector is
		variable result : vec'subtype;
	begin
		for i in vec'range loop
			result(i) := vec(i) / int;
		end loop;
		return result;
	end function;

	function "*"(vec : natural_vector; int : natural) return natural_vector is
		variable result : vec'subtype;
	begin
		for i in vec'range loop
			result(i) := vec(i) * int;
		end loop;
		return result;
	end function;

	function "-"(vec : natural_vector; int : integer) return natural_vector is
		variable result : vec'subtype;
	begin
		for i in vec'range loop
			result(i) := vec(i) - int;
		end loop;
		return result;
	end function;

	function "+"(vec : natural_vector; int : integer) return natural_vector is
		variable result : vec'subtype;
	begin
		for i in vec'range loop
			result(i) := vec(i) + int;
		end loop;
		return result;
	end function;

	function "/"(vec : positive_vector; int : positive) return positive_vector is
		variable result : vec'subtype;
	begin
		for i in vec'range loop
			result(i) := vec(i) / int;
		end loop;
		return result;
	end function;

	function "*"(vec : positive_vector; int : positive) return positive_vector is
		variable result : vec'subtype;
	begin
		for i in vec'range loop
			result(i) := vec(i) * int;
		end loop;
		return result;
	end function;

	function "-"(vec : positive_vector; int : integer) return positive_vector is
		variable result : vec'subtype;
	begin
		for i in vec'range loop
			result(i) := vec(i) - int;
		end loop;
		return result;
	end function;

	function "+"(vec : positive_vector; int : integer) return positive_vector is
		variable result : vec'subtype;
	begin
		for i in vec'range loop
			result(i) := vec(i) + int;
		end loop;
		return result;
	end function;

	function "/"(vec : real_vector; int : real) return real_vector is
		variable result : vec'subtype;
	begin
		for i in vec'range loop
			result(i) := vec(i) / int;
		end loop;
		return result;
	end function;

	function "*"(vec : real_vector; int : real) return real_vector is
		variable result : vec'subtype;
	begin
		for i in vec'range loop
			result(i) := vec(i) * int;
		end loop;
		return result;
	end function;

	function "-"(vec : real_vector; int : real) return real_vector is
		variable result : vec'subtype;
	begin
		for i in vec'range loop
			result(i) := vec(i) - int;
		end loop;
		return result;
	end function;

	function "+"(vec : real_vector; int : real) return real_vector is
		variable result : vec'subtype;
	begin
		for i in vec'range loop
			result(i) := vec(i) + int;
		end loop;
		return result;
	end function;


	function remove_zero(vec : natural_vector) return positive_vector is
		variable temp : positive_vector(0 to vec'high);
		variable pos  : natural := 0;
	begin
		for i in 0 to vec'length -1 loop
			if vec(i) > 0 then
				temp(pos) := vec(i + vec'low);
				pos       := pos +1;
			end if;
		end loop;

		return temp(0 to pos -1);
	end function;

	function remove_zero(vec : positive_vector) return positive_vector is
		variable temp : positive_vector(0 to vec'high);
		variable pos  : natural := 0;
	begin
		for i in 0 to vec'length -1 loop
			if vec(i) > 0 then
				temp(pos) := vec(i + vec'low);
				pos       := pos +1;
			end if;
		end loop;

		return temp(0 to pos -1);
	end function;

	function remove_zero(vec : natural_vector) return natural_vector is
		variable temp : natural_vector(0 to vec'high);
		variable pos  : natural := 0;
	begin
		for i in 0 to vec'length -1 loop
			if vec(i) > 0 then
				temp(pos) := vec(i + vec'low);
				pos       := pos +1;
			end if;
		end loop;

		return temp(0 to pos -1);
	end function;

	function remove_zero(vec : positive_vector) return natural_vector is
		variable temp : natural_vector(0 to vec'high);
		variable pos  : natural := 0;
	begin
		for i in 0 to vec'length -1 loop
			if vec(i) > 0 then
				temp(pos) := vec(i + vec'low);
				pos       := pos +1;
			end if;
		end loop;

		return temp(0 to pos -1);
	end function;

	-- New operators for new enumeration types
	-- ===========================================================================
	-- Bit order
	function "not"(left : T_BIT_ORDER) return T_BIT_ORDER is
	begin
		return T_BIT_ORDER'val((T_BIT_ORDER'pos(left) + 1) mod 2);
	end function;

	-- Byte order (Endian)
	function "not"(left : T_BYTE_ORDER) return T_BYTE_ORDER is
	begin
		return T_BYTE_ORDER'val((T_BYTE_ORDER'pos(left) + 1) mod 2);
	end function;

	-- Active logic level
	function "not"(left : T_POLARITY) return T_POLARITY is
	begin
		return T_POLARITY'val((T_POLARITY'pos(left) + 1) mod 2);
	end function;

	function "xor"(left : T_POLARITY; right : bit) return bit is
	begin
		if (left = HIGH_ACTIVE) then
			return right;
		else
			return not right;
		end if;
	end function;

	function "xor"(left : T_POLARITY; right : bit_vector) return bit_vector is
	begin
		if (left = HIGH_ACTIVE) then
			return right;
		else
			return not right;
		end if;
	end function;

	function "xor"(left : T_POLARITY; right : std_logic) return std_logic is
	begin
		if (left = HIGH_ACTIVE) then
			return right;
		else
			return not right;
		end if;
	end function;

	function "xor"(left : T_POLARITY; right : std_logic_vector) return std_logic_vector is
	begin
		if (left = HIGH_ACTIVE) then
			return right;
		else
			return not right;
		end if;
	end function;

	function "xor"(left : bit; right : T_POLARITY) return bit is
	begin
		if (right = HIGH_ACTIVE) then
			return left;
		else
			return not left;
		end if;
	end function;

	function "xor"(left : bit_vector; right : T_POLARITY) return bit_vector is
	begin
		if (right = HIGH_ACTIVE) then
			return left;
		else
			return not left;
		end if;
	end function;

	function "xor"(left : std_logic; right : T_POLARITY) return std_logic is
	begin
		if (right = HIGH_ACTIVE) then
			return left;
		else
			return not left;
		end if;
	end function;

	function "xor"(left : std_logic_vector; right : T_POLARITY) return std_logic_vector is
	begin
		if (right = HIGH_ACTIVE) then
			return left;
		else
			return not left;
		end if;
	end function;

	function "xnor"(left : T_POLARITY; right : bit) return bit is
	begin
		return not (left xor right);
	end function;

	function "xnor"(left : T_POLARITY; right : bit_vector) return bit_vector is
	begin
		return not (left xor right);
	end function;

	function "xnor"(left : T_POLARITY; right : std_logic) return std_logic is
	begin
		return not (left xor right);
	end function;

	function "xnor"(left : T_POLARITY; right : std_logic_vector) return std_logic_vector is
	begin
		return not (left xor right);
	end function;

	function "xnor"(left : bit; right : T_POLARITY) return bit is
	begin
		return not (left xor right);
	end function;

	function "xnor"(left : bit_vector; right : T_POLARITY) return bit_vector is
	begin
		return not (left xor right);
	end function;

	function "xnor"(left : std_logic; right : T_POLARITY) return std_logic is
	begin
		return not (left xor right);
	end function;

	function "xnor"(left : std_logic_vector; right : T_POLARITY) return std_logic_vector is
	begin
		return not (left xor right);
	end function;

	-- active clock edge
	function "not"(left : T_CLOCK_EDGE) return T_CLOCK_EDGE is
	begin
		return T_CLOCK_EDGE'val((T_CLOCK_EDGE'pos(left) + 1) mod 2);
	end function;


	-- Divisions: div_*
	-- ===========================================================================
	-- integer division; always round-up
	function div_ceil(a : natural; b : positive) return natural is    -- calculates: ceil(a / b)
	begin
		return (a + (b - 1)) / b;
	end function;

	-- Power functions: *_pow2
	-- ==========================================================================
	-- return TRUE, if input is a power of 2
	function is_pow2(int : natural) return boolean is
	begin
		return ceil_pow2(int) = int;
	end function;

	-- round to next power of 2
	function ceil_pow2(int : natural) return positive is
	begin
		return 2 ** log2ceil(int);
	end function;

	-- round to previous power of 2
	function floor_pow2(int : natural) return natural is
		variable temp : unsigned(30 downto 0);
	begin
		temp    := to_unsigned(int, 31);
		for i in temp'range loop
			if (temp(i) = '1') then
				return 2 ** i;
			end if;
		end loop;
		return 0;
	end function;

	-- Logarithms: log*ceil*
	-- ==========================================================================
	-- return log2; always rounded up
	function log2ceil(arg : positive) return natural is
		variable tmp : positive := 2;
		variable log : natural  := 1;
	begin
		if arg = 1 then    return 0; end if;
		for i in 1 to INTEGER_BITS -2 loop
			if arg <= 2**i then
				return i;
			end if;
		end loop;
		return INTEGER_BITS -1;
	end function;

	-- return log2; always rounded up; the return value is >= 1
	function log2ceilnz(arg : positive) return positive is
	begin
		return imax(1, log2ceil(arg));
	end function;

	-- return log10; always rounded up
	function log10ceil(arg : positive) return natural is
		variable tmp : positive := 10;
		variable log : natural  := 1;
	begin
		if arg = 1 then    return 0; end if;
		while arg > tmp loop
			tmp := tmp * 10;
			log := log + 1;
		end loop;
		return log;
	end function;

	-- return log2; always rounded up; the return value is >= 1
	function log10ceilnz(arg : natural) return positive is
	begin
		if arg = 0 then
			return 1;
		else
			return imax(1, log10ceil(arg));
		end if;
	end function;


	-- if-then-else (ite)
	-- ==========================================================================
	function ite(cond : boolean; value1 : boolean; value2 : boolean) return boolean is
	begin
		if cond then
			return value1;
		else
			return value2;
		end if;
	end function;

	function ite(cond : boolean; value1 : integer; value2 : integer) return integer is
	begin
		if cond then
			return value1;
		else
			return value2;
		end if;
	end function;

	function ite(cond : boolean; value1 : REAL; value2 : REAL) return REAL is
	begin
		if cond then
			return value1;
		else
			return value2;
		end if;
	end function;

	function ite(cond : boolean; value1 : std_logic; value2 : std_logic) return std_logic is
	begin
		if cond then
			return value1;
		else
			return value2;
		end if;
	end function;

	function ite(cond : boolean; value1 : std_logic_vector; value2 : std_logic_vector) return std_logic_vector is
	begin
		if cond then
			return value1;
		else
			return value2;
		end if;
	end function;

	function ite(cond : boolean; value1 : bit_vector; value2 : bit_vector) return bit_vector is
	begin
		if cond then
			return value1;
		else
			return value2;
		end if;
	end function;

	function ite(cond : boolean; value1 : unsigned; value2 : unsigned) return unsigned is
	begin
		if cond then
			return value1;
		else
			return value2;
		end if;
	end function;

	function ite(cond : boolean; value1 : signed; value2 : signed) return signed is
	begin
		if cond then
			return value1;
		else
			return value2;
		end if;
	end function;

	function ite(cond : boolean; value1 : character; value2 : character) return character is
	begin
		if cond then
			return value1;
		else
			return value2;
		end if;
	end function;

	function ite(cond : boolean; value1 : string; value2 : string) return string is
	begin
		if cond then
			return value1;
		else
			return value2;
		end if;
	end function;

	-- conditional increment / decrement
	-- ===========================================================================
	-- return the by increment incremented Value if cond is true else passthrough Value
	function inc_if(cond : boolean; value : integer; increment : integer := 1) return integer is
	begin
		if cond then
			return value + increment;
		else
			return value;
		end if;
	end function;

	-- return the by decrement decremented Value if cond is true else passthrough Value
	function dec_if(cond : boolean; value : integer; decrement : integer := 1) return integer is
	begin
		if cond then
			return value - decrement;
		else
			return value;
		end if;
	end function;

	-- *min / *max / *sum
	-- ===========================================================================
	function imin(arg1 : integer; arg2 : integer) return integer is
	begin
		if arg1 < arg2 then
			return arg1;
		else
			return arg2;
		end if;
	end function;

	function imin(vec : integer_vector) return integer is
		variable result : integer;
	begin
		result := integer'high;
		for i in vec'range loop
			if vec(i) < result then
				result := vec(i);
			end if;
		end loop;
		return result;
	end function;

	function imin(vec : natural_vector) return natural is
		variable result : natural;
	begin
		result := natural'high;
		for i in vec'range loop
			if vec(i) < result then
				result := vec(i);
			end if;
		end loop;
		return result;
	end function;

	function imin(vec : positive_vector) return positive is
		variable result : positive;
	begin
		result := positive'high;
		for i in vec'range loop
			if vec(i) < result then
				result := vec(i);
			end if;
		end loop;
		return result;
	end function;

	function rmin(vec : real_vector) return real is
		variable  result : real;
	begin
		result := real'high;
		for i in vec'range loop
			if vec(i) < result then
				result := vec(i);
			end if;
		end loop;
		return  result;
	end function;

	function imax(arg1 : integer; arg2 : integer) return integer is
	begin
		if arg1 > arg2 then return arg1; end if;
		return arg2;
	end function;

	function imax(vec : integer_vector) return integer is
		variable result : integer;
	begin
		result := integer'low;
		for i in vec'range loop
			if vec(i) > result then
				result := vec(i);
			end if;
		end loop;
		return result;
	end function;

	function imax(vec : natural_vector) return natural is
		variable result : natural;
	begin
		result := natural'low;
		for i in vec'range loop
			if vec(i) > result then
				result := vec(i);
			end if;
		end loop;
		return result;
	end function;

	function imax(vec : positive_vector) return positive is
		variable result : positive;
	begin
		result := positive'low;
		for i in vec'range loop
			if vec(i) > result then
				result := vec(i);
			end if;
		end loop;
		return result;
	end function;

	function rmax(vec : real_vector) return real is
		variable  result : real;
	begin
		result := real'low;
		for i in vec'range loop
			if vec(i) > result then
				result := vec(i);
			end if;
		end loop;
		return  result;
	end function;

	function isum(vec : integer_vector) return integer is
		variable  result : integer;
	begin
		result := 0;
		for i in vec'range loop
			result := result + vec(i);
		end loop;
		return  result;
	end function;

	function isum(vec : natural_vector) return natural is
		variable result : natural;
	begin
		result := 0;
		for i in vec'range loop
			result := result + vec(i);
		end loop;
		return result;
	end function;

	function isum(vec : positive_vector) return natural is
		variable result : natural;
	begin
		result := 0;
		for i in vec'range loop
			result := result + vec(i);
		end loop;
		return result;
	end function;

	function rsum(vec : real_vector) return real is
		variable  result : real;
	begin
		result := 0.0;
		for i in vec'range loop
			result := result + vec(i);
		end loop;
		return  result;
	end function;

	-- Find Index in array
	--=============================================================================
	function indexof(vec : natural_vector; comp : natural; falseNum : integer := -1) return integer is
	begin
		for i in vec'range loop
			if vec(i) = comp then
			return i;
			end if;
		end loop;
		return falseNum;
	end function;

	function indexof(vec : integer_vector; comp : integer; falseNum : integer := -1) return integer is
	begin
		for i in vec'range loop
			if vec(i) = comp then
			return i;
			end if;
		end loop;
		return falseNum;
	end function;

	function indexof(vec : positive_vector; comp : positive; falseNum : integer := -1) return integer is
	begin
		for i in vec'range loop
			if vec(i) = comp then
			return i;
			end if;
		end loop;
		return falseNum;
	end function;

	function indexof(vec : real_vector; comp : real; falseNum : integer := -1; epsilon : real := 1.0E-6) return integer is
		constant upper : real := comp + (comp * epsilon);
		constant lower : real := comp - (comp * epsilon);
	begin
		for i in vec'range loop
			if (vec(i) >= lower) and (vec(i) <= upper) then
			return i;
			end if;
		end loop;
		return falseNum;
	end function;

	-- Vector aggregate functions: slv_*
	-- ==========================================================================
	function slv_or(vec : std_logic_vector) return std_logic is
		variable result : std_logic;
	begin
		result := '0';
		for i in vec'range loop
			result := result or vec(i);
		end loop;
		return result;
	end function;

	function slv_nor(vec : std_logic_vector) return std_logic is
	begin
		return not slv_or(vec);
	end function;

	function slv_and(vec : std_logic_vector) return std_logic is
		variable result : std_logic;
	begin
		result := '1';
		for i in vec'range loop
			result := result and vec(i);
		end loop;
		return result;
	end function;

	function slv_nand(vec : std_logic_vector) return std_logic is
	begin
		return not slv_and(vec);
	end function;

	function slv_xor(vec : std_logic_vector) return std_logic is
		variable  res : std_logic;
	begin
		res := '0';
		for i in vec'range loop
			res := res xor vec(i);
		end loop;
		return  res;
	end function;

	-- Example from: https://riptutorial.com/vhdl/example/32304/computing-the-hamming-weight-of-a-vector
	function hammingWeight(v: std_logic_vector) return natural is
		constant size: natural := v'length;
		constant vv: std_logic_vector(size - 1 downto 0) := v;
		variable h: natural;
	begin
		h := 0;
		if size = 1 and vv(0) = '1' then
			h := 1;
		elsif size > 1 then
			h := hammingWeight(vv(size - 1 downto size / 2)) + hammingWeight(vv(size / 2 - 1 downto 0));
		end if;
		return h;
	end function;

	-- ===========================================================================
	-- Type conversion
	-- ===========================================================================
	-- Convert to integer: to_int
	function to_int(bool : boolean; zero : integer := 0; one : integer := 1) return integer is
	begin
		return ite(bool, one, zero);
	end function;

	function to_int(sl : std_logic; zero : integer := 0; one : integer := 1) return integer is
	begin
		if (sl = '1') then
			return one;
		end if;
		return zero;
	end function;

	-- Convert to bit: to_sl
	-- ===========================================================================
	function to_sl(value : boolean) return std_logic is
	begin
		return ite(value, '1', '0');
	end function;

	function to_sl(value : character) return std_logic is
	begin
		case value is
			when 'U' =>    return 'U';
			when '0' =>    return '0';
			when '1' =>    return '1';
			when 'Z' =>    return 'Z';
			when 'W' =>    return 'W';
			when 'L' =>    return 'L';
			when 'H' =>    return 'H';
			when '-' =>    return '-';
			when others => return 'X';
		end case;
	end function;

	-- Convert to vector: to_slv
	-- ===========================================================================
	-- short for std_logic_vector(to_unsigned(Value, Size))
	-- the return value is guaranteed to have the range (Size-1 downto 0)
	function to_slv(value : natural; size : positive) return std_logic_vector is
		constant res : std_logic_vector(size-1 downto 0) := std_logic_vector(to_unsigned(value, size));
	begin
		return res;
	end function;

	function to_slv(value : unsigned) return std_logic_vector is
	begin
		return std_logic_vector(value);
	end function;

	-- Convert to T_BCD or T_BCD_VECTOR: to_BCD*
	-- ===========================================================================
	function to_BCD(Digit : integer) return T_BCD is
	begin
		return T_BCD(to_unsigned(Digit, T_BCD'length));
	end function;

	function to_BCD(Digit : character) return T_BCD is
	begin
		return T_BCD(to_unsigned((character'pos(Digit) - CHARACTER'pos('0')), T_BCD'length));
	end function;

	function to_BCD(Digit : unsigned) return T_BCD is
	begin
		return T_BCD(Digit);
	end function;

	function to_BCD(Digit : std_logic_vector) return T_BCD is
	begin
		return T_BCD(Digit);
	end function;

	function to_BCD_Vector(Value : integer; Size : natural := 0; Fill : T_BCD := x"0") return T_BCD_VECTOR is
	begin
		return to_BCD_Vector(integer'image(Value), Size, Fill);
	end function;

	function to_BCD_Vector(Value : string; Size : natural := 0; Fill : T_BCD := x"0") return T_BCD_VECTOR is
		variable result : T_BCD_VECTOR(Size - 1 downto 0);
	begin
		result := (others => Fill);
		for i in Value'range loop
			result(Value'length - (i - Value'low) - 1) := to_BCD(Value(i));
		end loop;
		return result;
	end function;

	-- bound array indices for simulation, to prevent out of range errors
	function bound(index : integer; lowerBound : integer; upperBound : integer) return integer is
	begin
		if index < lowerBound then
			return lowerBound;
		elsif upperBound < index then
			return upperBound;
		else
			return index;
		end if;
	end function;

	function to_index(slv : unsigned; max : natural := 0) return integer is
		variable res : integer;
	begin
		if (slv'length = 0) then
			return 0;
		end if;

		res := to_integer(slv);
		if SIMULATION and max > 0 then
			res := imin(res, max);
		end if;
		return  res;
	end function;

	-- bound array indices for simulation, to prevent out of range errors
	function to_index(slv : std_logic_vector; max : natural := 0) return integer is
	begin
		return to_index(unsigned(slv), max);
	end function;

	-- is_*
	-- ===========================================================================
	function is_sl(c : character) return boolean is
	begin
		case c is
			when 'U'|'X'|'0'|'1'|'Z'|'W'|'L'|'H'|'-' => return  true;
			when others                              => return  false;
		end case;
	end function;


	-- Reverse vector elements
	function reverse(vec : std_logic_vector) return std_logic_vector is
		variable res : std_logic_vector(vec'range);
	begin
		for i in vec'low to vec'high loop
			res(vec'low + (vec'high-i)) := vec(i);
		end loop;
		return    res;
	end function;

	function reverse(vec : bit_vector) return bit_vector is
		variable res : bit_vector(vec'range);
	begin
		res := to_bitvector(reverse(to_stdlogicvector(vec)));
		return  res;
	end function;

	function reverse(vec : unsigned) return unsigned is
	begin
		return unsigned(reverse(std_logic_vector(vec)));
	end function;


	-- Swap sub vectors in vector
	-- ==========================================================================
	function swap(slv : std_logic_vector; Size : positive) return std_logic_vector is
		constant SegmentCount : natural := slv'length / Size;
		variable FromH        : natural;
		variable FromL        : natural;
		variable ToH          : natural;
		variable ToL          : natural;
		variable result       : std_logic_vector(slv'length - 1 downto 0);
	begin
		for i in 0 to SegmentCount - 1 loop
			FromH := ((i + 1) * Size) - 1 + slv'low;
			FromL := i * Size + slv'low;
			ToH   := ((SegmentCount - i) * Size) - 1;
			ToL   := (SegmentCount - i - 1) * Size;
			result(ToH downto ToL) := slv(FromH downto FromL);
		end loop;
		return result;
	end function;

	function swapChunks(slv : std_logic_vector; Size : positive; NumChunks : positive := 1) return std_logic_vector is
		constant SegmentDepth : natural   := slv'length / NumChunks;
		variable H            : natural;
		variable L            : natural;
		variable result       : std_logic_vector(slv'length - 1 downto 0);
	begin
		for i in 0 to NumChunks - 1 loop
			H := ((i + 1) * SegmentDepth) - 1;
			L := i * SegmentDepth;
			result(H downto L) := swap(slv(H downto L), Size);
		end loop;
		return result;
	end function;


	-- Swap the bits in a chunk
	-- ==========================================================================
	function bit_swap(slv : std_logic_vector; Chunksize : positive) return std_logic_vector is
		constant SegmentCount : natural := slv'length / Chunksize;
		variable FromH        : natural;
		variable FromL        : natural;
		variable result       : std_logic_vector(slv'length - 1 downto 0);
	begin
		for i in 0 to SegmentCount - 1 loop
			FromH := ((i + 1) * Chunksize) - 1;
			FromL := i * Chunksize;
			result(FromH downto FromL) := reverse(slv(FromH downto FromL));
		end loop;
		return result;
	end function;


	-- generate bit masks
	-- ==========================================================================
	function genmask_high(Bits : natural; MaskLength : positive) return std_logic_vector is
	begin
		if Bits = 0 then
			return (MaskLength - 1 downto 0 => '0');
		else
			return (MaskLength - 1 downto MaskLength - Bits + 1 => '1') & (MaskLength - Bits downto 0 => '0');
		end if;
	end function;

	function genmask_low(Bits : natural; MaskLength : positive) return std_logic_vector is
	begin
		if Bits = 0 then
			return (MaskLength - 1 downto 0 => '0');
		else
			return (MaskLength - 1 downto Bits => '0') & (Bits - 1 downto 0 => '1');
		end if;
	end function;

	function genmask_alternate(len : positive; lsb : std_logic := '0') return std_logic_vector is
		variable curr : std_logic;
		variable res  : std_logic_vector(len-1 downto 0);
	begin
		curr := lsb;
		for i in res'reverse_range loop
			res(i) := curr;
			curr   := not curr;
		end loop;
		return  res;
	end function;

	-- binary encoding conversion functions
	-- ==========================================================================
	-- One-Hot-Code to Binary-Code
	function onehot2bin(onehot : std_logic_vector; empty_val : integer := -1) return unsigned is
		variable res : unsigned(log2ceilnz(imax(onehot'high, empty_val)+1)-1 downto 0);
		variable chk : natural;
	begin
		-- Note: empty_val = 0 takes the regular path to reduce on synthesized hardware
		if empty_val > 0 and onehot = (onehot'range => '0') then
			res := to_unsigned(empty_val, res'length);
		else
			res := (others => '0');
			chk := 0;
			for i in onehot'range loop
				if onehot(i) = '1' then
					res := res or to_unsigned(i, res'length);
					chk := chk + 1;
				end if;
			end loop;

			if SIMULATION and chk /= 1 and (chk > 1 or empty_val < 0) then
				report "Broken 1-Hot-Code with "&integer'image(chk)&" bits set."
					severity warning;
				res := (others => 'X'); -- computed result is implementation-dependant
			end if;
		end if;
		return res;
	end function;

	-- Gray-Code to Binary-Code
	function gray2bin(gray_val : std_logic_vector) return std_logic_vector is
		variable tmp : std_logic_vector(gray_val'length downto 0);
		variable res : std_logic_vector(gray_val'range);
	begin
		tmp := '0' & gray_val;
		for i in tmp'left-1 downto 0 loop
			tmp(i) := tmp(i+1) xor tmp(i);
		end loop;
		res := tmp(tmp'left-1 downto 0);
		return  res;
	end function;

	function gray2bin(gray_val : std_logic_vector) return unsigned is
	begin
		return unsigned(std_logic_vector'(gray2bin(gray_val)));
	end function;

	-- Binary-Code to One-Hot-Code
	function bin2onehot(binary : unsigned; bits : natural := 0) return std_logic_vector is
		variable result : unsigned(2**binary'length - 1 downto 0) := (others => '0');
	begin
		result(to_integer(binary)) := '1';
		return std_logic_vector(resize(result, ite(bits = 0, result'length, bits)));
	end function;

	function bin2onehot(binary : std_logic_vector; bits : natural := 0) return std_logic_vector is
	begin
		return bin2onehot(unsigned(binary), bits);
	end function;

	-- Binary-Code to Gray-Code
	function bin2gray(Value : std_logic_vector) return std_logic_vector is
		variable tmp : std_logic_vector(Value'length downto 0);
		variable res : std_logic_vector(Value'range);
	begin
		tmp := ('0' & Value) xor (Value & '0');
		res := tmp(Value'length downto 1);
		return  res;
	end function;

	function bin2gray(Value : unsigned) return std_logic_vector is
	begin
		return bin2gray(std_logic_vector(Value));
	end function;

	-- Binary-Code to One-Cold-Code
	function bin2onecold(value : std_logic_vector) return std_logic_vector is
	begin
		return not bin2onehot(value);
	end function;

	function bin2onecold(Value : unsigned) return std_logic_vector is
	begin
		return bin2onecold(std_logic_vector(Value));
	end function;


	-- bit searching / bit indices
	-- ==========================================================================
	-- Least-Significant Set Bit (lssb): computes a vector of the same length with at most one bit set at the rightmost '1' found in arg.
	function lssb(arg : std_logic_vector) return std_logic_vector is
		variable temp : arg'subtype := (others => '0');
	begin
		for i in arg'low to arg'high loop
			if arg(i) = '1' then
				temp(i) := '1';
				exit;
			end if;
		end loop;
		return temp;
	end function;

	function lssb(arg : bit_vector) return bit_vector is
	begin
		return to_bitvector(lssb(to_stdlogicvector(arg)));
	end function;

	-- Most-Significant Set Bit (mssb): computes a vector of the same length with at most one bit set at the leftmost '1' found in arg.
	function mssb(arg : std_logic_vector) return std_logic_vector is
		variable temp : arg'subtype := (others => '0');
	begin
		for i in arg'high downto arg'low loop
			if arg(i) = '1' then
				temp(i) := '1';
				exit;
			end if;
		end loop;
		return temp;
	end function;

	function mssb(arg : bit_vector) return bit_vector is
	begin
		return to_bitvector(mssb(to_stdlogicvector(arg)));
	end function;

	-- Index of lssb
	function lssb_idx(arg : std_logic_vector) return integer is
	begin
		for i in arg'low to arg'high loop
			if arg(i) = '1' then
				return i;
			end if;
		end loop;
		return arg'low;
	end function;

	function lssb_idx(arg : bit_vector) return integer is
	begin
		return lssb_idx(to_stdlogicvector(arg));
	end function;

	-- Index of mssb
	function mssb_idx(arg : std_logic_vector) return integer is
	begin
		for i in arg'high downto arg'low loop
			if arg(i) = '1' then
				return i;
			end if;
		end loop;
		return arg'high;
	end function;

	function mssb_idx(arg : bit_vector) return integer is
	begin
		return mssb_idx(to_stdlogicvector(arg));
	end function;

	-- scale a value into a given range
	function scale(Value : integer; Minimum : integer; Maximum : integer; RoundingStyle : T_ROUNDING_STYLE := ROUND_TO_NEAREST) return integer is
	begin
		return scale(real(Value), Minimum, Maximum, RoundingStyle);
	end function;

	function scale(Value : real; Minimum : integer; Maximum : integer; RoundingStyle : T_ROUNDING_STYLE := ROUND_TO_NEAREST) return integer is
		variable result : real;
	begin
		if Maximum < Minimum then
			return integer'low;
		else
			result := real(Value) * ((real(Maximum) + 0.5) - (real(Minimum) - 0.5)) + (real(Minimum) - 0.5);
			case RoundingStyle is
				when ROUND_TO_NEAREST => return integer(round(result));
				when ROUND_TO_ZERO =>    report "scale: unsupported RoundingStyle." severity FAILURE;
				when ROUND_TO_INF =>     report "scale: unsupported RoundingStyle." severity FAILURE;
				when ROUND_UP =>         return integer(ceil(result));
				when ROUND_DOWN =>       return integer(floor(result));
			end case;
			return integer(result);
		end if;
	end function;

	function scale(Value : real; Minimum : real; Maximum : real) return real is
	begin
		if Maximum < Minimum then
			return real'low;
		else
			return Value * (Maximum - Minimum) + Minimum;
		end if;
	end function;

	function resize(vec : bit_vector; length : natural; fill : bit := '0') return bit_vector is
		constant  high2b : natural := vec'low+length-1;
		constant  highcp : integer := imin(vec'high, high2b); --integer to support also NULL range
		variable  res_up : bit_vector(vec'low to high2b);
		variable  res_dn : bit_vector(high2b downto vec'low);
	begin
		if vec'ascending then
			res_up := (others => fill);
			res_up(vec'low to highcp) := vec(vec'low to highcp);
			return res_up;
		else
			res_dn := (others => fill);
			res_dn(highcp downto vec'low) := vec(highcp downto vec'low);
			return  res_dn;
		end if;
	end function;

	function resize(vec : std_logic_vector; length : natural; fill : std_logic := '0') return std_logic_vector is
		constant  high2b  : natural := vec'low+length-1;
		constant  highcp  : integer := imin(vec'high, high2b); --integer to support also NULL range
		variable  res_up  : std_logic_vector(vec'low to high2b);
		variable  res_dn  : std_logic_vector(high2b downto vec'low);
	begin
		if vec'ascending then
			res_up := (others => fill);
			res_up(vec'low to highcp) := vec(vec'low to highcp);
			return res_up;
		else
			res_dn := (others => fill);
			res_dn(highcp downto vec'low) := vec(highcp downto vec'low);
			return res_dn;
		end if;
	end function;

	-- Move vector boundaries
	-- ==========================================================================
	function move(vec : std_logic_vector; ofs : integer) return std_logic_vector is
		variable res_up : std_logic_vector(vec'low +ofs to     vec'high+ofs);
		variable res_dn : std_logic_vector(vec'high+ofs downto vec'low +ofs);
	begin
		if vec'ascending then
			res_up := vec;
			return res_up;
		else
			res_dn := vec;
			return res_dn;
		end if;
	end function;

	function movez(vec : std_logic_vector) return std_logic_vector is
	begin
		return move(vec, -vec'low);
	end function;

	function ascend(vec : std_logic_vector) return std_logic_vector is
		variable res : std_logic_vector(vec'low to vec'high);
	begin
		res := vec;
		return res;
	end function;

	function descend(vec : std_logic_vector) return std_logic_vector is
		variable res : std_logic_vector(vec'high downto vec'low);
	begin
		res := vec;
		return res;
	end function;
end package body;
