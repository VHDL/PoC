-- =============================================================================
-- Authors:         Thomas B. Preusser
--                  Martin Zabel
--                  Patrick Lehmann
--                  Stefan Unrein
--
-- License:
-- =============================================================================
-- Copyright 2025-2026 The PoC-Library Authors
-- Copyright 2007-2015 Technische Universitaet Dresden - Germany,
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


-- Operations on strings of a fixed size: tests and conversions of characters, formatting of values as text, reading
-- numbers from text, as well as comparing, searching, trimming and cutting strings.
--
-- * Characters: tests like :vhdl:func:`chr_isDigit`, and conversions like :vhdl:func:`chr_toLower`.
-- * Values as text: ``to_string`` for several types, :vhdl:func:`str_format` for real numbers, and the functions
--   ``raw_format_*``, which have no options.
-- * Numbers from text: :vhdl:func:`to_natural` and :vhdl:func:`to_digit`, and one function per base.
-- * Characters as bytes: :vhdl:type:`T_RAWSTRING`, e.g. to store a text in a register or memory.
-- * Strings: comparing (:vhdl:func:`str_match`), searching (:vhdl:func:`str_pos(string, string, natural)`), replacing
--   (:vhdl:func:`str_replace`), trimming (:vhdl:func:`str_trim`) and aligning (:vhdl:func:`str_ralign`).
--
-- In synthesis, a string has a fixed length, so the unused characters at its end are ``NUL``. Some functions, e.g.
-- :vhdl:func:`str_length`, :vhdl:func:`str_match` and :vhdl:func:`str_trim`, handle the first ``NUL`` as the end of the
-- string.
--
-- .. attention::
--
--    The functions are written for strings with an ascending range. A position is an index in the range of the string,
--    and a returned part of a string keeps its indices. So the result of e.g. :vhdl:func:`str_ltrim` doesn't always
--    start at index ``1``; :vhdl:func:`str_normalize` changes that.
package strings is
	-- A character as a byte: its position in the type ``character`` (ISO 8859-1).
	subtype T_RAWCHAR is std_logic_vector(7 downto 0);
	-- A string as a vector of bytes.
	type T_RAWSTRING is array (natural range <>) of T_RAWCHAR;

	-- The IP style with the name ``str``, e.g. ``IPSTYLE_SOFT`` for ``"soft"`` or ``"IPSTYLE_SOFT"``.
	--
	-- Upper and lower case are the same. An unknown name is reported with severity ``failure``.
	function to_IPStyle(str : string) return T_IPSTYLE;

	-- The character of a logic value, e.g. ``'1'`` or ``'U'``.
	function to_char(Value : std_logic) return character;
	-- The character of a byte. The reverse function is :vhdl:func:`to_RawChar`.
	function to_char(rawchar : T_RAWCHAR) return character;

	-- The hexadecimal digit of ``Value`` in upper case: ``'0'`` to ``'9'`` or ``'A'`` to ``'F'``.
	--
	-- .. attention::
	--
	--    A value larger than ``15`` aborts the simulation with an index error.
	function to_HexChar(Value : natural) return character;
	-- The hexadecimal digit of ``Value``, as the function above. The limit is the same.
	function to_HexChar(Value : unsigned) return character;

	-- True, if ``chr`` is a decimal digit: ``'0'`` to ``'9'``.
	function chr_isDigit(chr : character) return boolean;
	-- True, if ``chr`` is a letter from ``'a'`` to ``'f'``. It's false for ``'0'`` to ``'9'``.
	function chr_isLowerHexDigit(chr : character) return boolean;
	-- True, if ``chr`` is a letter from ``'A'`` to ``'F'``. It's false for ``'0'`` to ``'9'``.
	function chr_isUpperHexDigit(chr : character) return boolean;
	-- True, if ``chr`` is a hexadecimal digit: ``'0'`` to ``'9'``, ``'a'`` to ``'f'`` or ``'A'`` to ``'F'``.
	function chr_isHexDigit(chr : character) return boolean;
	-- True, if ``chr`` is a lower case letter. The same as :vhdl:func:`chr_isLowerAlpha`.
	function chr_isLower(chr : character) return boolean;
	-- True, if ``chr`` is a lower case letter: ``'a'`` to ``'z'``.
	function chr_isLowerAlpha(chr : character) return boolean;
	-- True, if ``chr`` is an upper case letter. The same as :vhdl:func:`chr_isUpperAlpha`.
	function chr_isUpper(chr : character) return boolean;
	-- True, if ``chr`` is an upper case letter: ``'A'`` to ``'Z'``.
	function chr_isUpperAlpha(chr : character) return boolean;
	-- True, if ``chr`` is a letter: ``'a'`` to ``'z'`` or ``'A'`` to ``'Z'``.
	function chr_isAlpha(chr : character) return boolean;

	-- A boolean value as ``"1"`` or ``"0"``.
	function raw_format_bool_bin(Value : boolean) return string;
	-- A boolean value as ``"T"`` or ``"F"``.
	function raw_format_bool_chr(Value : boolean) return string;
	-- A boolean value as ``"TRUE"`` or ``"FALSE"``.
	function raw_format_bool_str(Value : boolean) return string;

	-- A vector as a binary number: one character per bit, the leftmost bit first.
	--
	-- Values like ``'U'`` or ``'X'`` are kept.
	function raw_format_slv_bin(slv : std_logic_vector) return string;
	-- A vector as an octal number with leading zeros: one digit per 3 bits.
	--
	-- .. attention::
	--
	--    The length of the vector must be a multiple of 3. Else the simulation aborts, as the lengths of two vectors
	--    don't match.
	function raw_format_slv_oct(slv : std_logic_vector) return string;
	-- A vector of any length as an unsigned decimal number without leading zeros.
	--
	-- Each bit which isn't ``'1'`` counts as ``0``.
	--
	-- .. attention::
	--
	--    If the value is ``0``, the simulation aborts with an index error.
	function raw_format_slv_dec(slv : std_logic_vector) return string;
	-- A vector as a hexadecimal number in upper case with leading zeros: one digit per 4 bits.
	--
	-- A digit with a bit like ``'U'`` or ``'X'`` is ``0``, and a warning is reported.
	--
	-- .. attention::
	--
	--    A vector with an ascending range must have a length, which is a multiple of 4. Else the missing bits are added
	--    at the wrong side: ``"101010"`` with the range ``0 to 5`` returns ``"A8"``, not ``"2A"``.
	function raw_format_slv_hex(slv : std_logic_vector) return string;

	-- A number as a binary number without leading zeros. ``Value`` must be less than ``integer'high``.
	function raw_format_nat_bin(Value : natural) return string;
	-- A number as an octal number. ``Value`` must be less than ``integer'high``.
	--
	-- .. attention::
	--
	--    The number of bits needed for ``Value`` must be a multiple of 3, e.g. for ``4`` to ``7``. Else, e.g. for ``0``
	--    or ``8``, the simulation aborts, see :vhdl:func:`raw_format_slv_oct`.
	function raw_format_nat_oct(Value : natural) return string;
	-- A number as a decimal number, as returned by ``integer'image``.
	function raw_format_nat_dec(Value : natural) return string;
	-- A number as a hexadecimal number in upper case without leading zeros. ``Value`` must be less than
	-- ``integer'high``.
	function raw_format_nat_hex(Value : natural) return string;

	-- A real number with a fixed number of digits after the decimal point.
	--
	-- The number is rounded: ``str_format(3.14159)`` returns ``"3.142"``, and ``str_format(1.9999)`` returns ``"2.000"``.
	-- There is always a digit after the decimal point: ``str_format(2.6, 0)`` returns ``"3.0"``. A small negative number
	-- keeps its sign: ``str_format(-0.0001)`` returns ``"-0.000"``.
	--
	-- .. attention::
	--
	--    The parts before and after the decimal point are computed as integers. If these have 32 bits, a number of
	--    ``2.0**31`` or more, or a precision larger than ``9``, aborts the simulation.
	function str_format(
		Value     : REAL;         -- The number to format.
		precision : natural := 3  -- The number of digits after the decimal point.
	) return string;

	-- A boolean value as ``"TRUE"`` or ``"FALSE"``.
	function to_string(Value : boolean) return string;

	-- An integer number in a chosen base, with a leading ``-`` for a negative number.
	--
	-- VHDL-2008 has a predefined function ``to_string(integer)``. So a call without ``base`` can be ambiguous; then write
	-- ``PoC.strings.to_string(Value)``.
	--
	-- .. attention::
	--
	--    * The number of digits is computed for base 10. For a smaller base, digits are missing: ``to_string(5, 2)``
	--      returns ``"1"``. For a larger base, there can be leading zeros: ``to_string(255, 16)`` returns ``"0FF"``.
	--    * The digits are ``0`` to ``F``. So a base larger than ``16`` can abort the simulation.
	--    * With integers of 32 bits, a number above ``10**9`` or below ``-10**9`` aborts the simulation, for base 10,
	--      too. For another base, the limit can be lower.
	function to_string(
		Value : integer;        -- The number to format.
		base  : positive := 10  -- The base, from ``2`` to ``16``.
	) return string;

	-- A vector as an unsigned number: hexadecimal (upper case), binary or decimal.
	--
	-- For example, the vector ``x"2C"`` with the range ``7 downto 0`` returns ``"2C"``, ``"00101100"`` or ``"44"``. The
	-- hexadecimal and the binary number have leading zeros.
	--
	-- VHDL-2008 has a predefined function ``to_string(std_ulogic_vector)``. So a call with only a vector can be
	-- ambiguous.
	--
	-- .. attention::
	--
	--    * The vector must have a descending range. For an ascending range, e.g. of a literal, the binary number is
	--      reversed, the decimal number can be wrong, and the hexadecimal format aborts the simulation.
	--    * The decimal number of a vector with more than 31 bits is ``0``.
	--    * The binary format aborts the simulation, if ``Length`` is larger than the length of the vector.
	--    * The hexadecimal format ignores ``fill``: it always adds ``0``, and reports warnings.
	function to_string(
		slv    : std_logic_vector;  -- The vector to format. It must not be empty.
		format : character := 'h';  -- ``'h'``: hexadecimal, ``'b'``: binary, ``'d'``: decimal. Others are a failure.
		Length : natural   := 0;    -- The minimum length of the result; ``0`` for as many digits as needed.
		fill   : character := '0'   -- The character added at the left side up to ``Length``.
	) return string;
	-- An unsigned number: hexadecimal, binary or decimal. Same behavior and limits as the function above.
	function to_string(
		slv    : unsigned;          -- The number to format. It must not be empty.
		format : character := 'h';  -- ``'h'``: hexadecimal, ``'b'``: binary, ``'d'``: decimal. Others are a failure.
		Length : natural   := 0;    -- The minimum length of the result; ``0`` for as many digits as needed.
		fill   : character := '0'   -- The character added at the left side up to ``Length``.
	) return string;
	-- The string of a vector of bytes. The byte with the lowest index is the first character.
	function to_string(rawstring : T_RAWSTRING) return string;
	-- The digits of a BCD number. The digit with the lowest index is the last character.
	--
	-- Each digit is a hexadecimal digit, so a code which isn't a decimal digit is ``A`` to ``F``.
	function to_string(Value : T_BCD_VECTOR) return string;

	-- All bytes in one vector. The byte with the lowest index is in the bits ``7 downto 0``.
	function to_slv(rawstring : T_RAWSTRING) return std_logic_vector;

	subtype T_DIGIT_BIN is integer range -1 to 1;   -- The value of a binary digit, or ``-1`` for an error.
	subtype T_DIGIT_OCT is integer range -1 to 7;   -- The value of an octal digit, or ``-1`` for an error.
	subtype T_DIGIT_DEC is integer range -1 to 9;   -- The value of a decimal digit, or ``-1`` for an error.
	subtype T_DIGIT_HEX is integer range -1 to 15;  -- The value of a hexadecimal digit, or ``-1`` for an error.

	-- The value of the binary digit ``chr``, or ``-1`` for another character.
	function to_digit_bin(chr : character) return T_DIGIT_BIN;
	-- The value of the octal digit ``chr``, or ``-1`` for another character.
	function to_digit_oct(chr : character) return T_DIGIT_OCT;
	-- The value of the decimal digit ``chr``, or ``-1`` for another character.
	function to_digit_dec(chr : character) return T_DIGIT_DEC;
	-- The value of the hexadecimal digit ``chr`` in upper or lower case, or ``-1`` for another character.
	function to_digit_hex(chr : character) return T_DIGIT_HEX;
	-- The value of the digit ``chr`` in a chosen base, or ``-1``, if it isn't a digit of this base.
	function to_digit(
		chr  : character;        -- The digit.
		base : character := 'd'  -- ``'b'``: binary, ``'o'``: octal, ``'d'``: decimal, ``'h'``: hexadecimal. Others: failure.
	) return integer;

	-- The value of the binary number ``str``, or ``-1`` for an error.
	--
	-- Each character must be a digit. So a sign, a space, an underscore or a ``NUL`` is an error; :vhdl:func:`str_trim`
	-- removes the ``NUL`` characters. An empty string is ``0``. A number larger than ``integer'high`` aborts the
	-- simulation.
	function to_natural_bin(str : string) return integer;
	-- The value of the octal number ``str``, or ``-1`` for an error, see :vhdl:func:`to_natural_bin`.
	function to_natural_oct(str : string) return integer;
	-- The value of the decimal number ``str``, or ``-1`` for an error, see :vhdl:func:`to_natural_bin`.
	function to_natural_dec(str : string) return integer;
	-- The value of the hexadecimal number ``str`` in upper or lower case, or ``-1`` for an error, see
	-- :vhdl:func:`to_natural_bin`.
	--
	-- A prefix like ``0x`` is an error.
	function to_natural_hex(str : string) return integer;
	-- The value of the number ``str`` in a chosen base, or ``-1`` for an error, see :vhdl:func:`to_natural_bin`.
	function to_natural(
		str  : string;           -- The number: only digits, no sign.
		base : character := 'd'  -- ``'b'``: binary, ``'o'``: octal, ``'d'``: decimal, ``'h'``: hexadecimal. Others: failure.
	) return integer;

	-- The byte of a character. The reverse function is :vhdl:func:`to_char(T_RAWCHAR)`.
	function to_RawChar(char : character) return T_RAWCHAR;
	-- The bytes of a string. The first character has the index ``0``.
	--
	-- The reverse function is :vhdl:func:`to_string(T_RAWSTRING)`.
	function to_RawString(str : string) return T_RAWSTRING;

	-- The string ``str`` with a new length: it's cut or filled at its end. The result has the range ``1 to size``.
	function resize(
		str      : string;           -- The string to resize; it can be empty.
		size     : positive;         -- The new length.
		FillChar : character := NUL  -- The character added at the end.
	) return string;

	-- The lower case letter for ``'A'`` to ``'Z'``. Other characters are returned unchanged.
	function chr_toLower(chr : character) return character;
	-- The upper case letter for ``'a'`` to ``'z'``. Other characters are returned unchanged.
	function chr_toUpper(chr : character) return character;

	-- The lowest index of ``str``, the same as ``str'low``.
	--
	-- Vivado 2017.4 and older, and GHDL 0.36-dev and older may need it as a workaround.
	function str_low(str : string) return integer;
	-- The same characters as ``str``, but with the range ``1 to str'length``.
	function str_normalize(str : string) return string;
	-- The number of characters before the first ``NUL``. Without a ``NUL``, it's ``str'length``.
	function str_length(str : string) return natural;

	-- True, if both strings have the same length and the same characters. ``NUL`` is a character like any other.
	function str_equal(str1 : string; str2 : string) return boolean;
	-- True, if both strings have the same characters before their first ``NUL``.
	--
	-- So ``"Hello"`` matches ``"Hello" & NUL & NUL``, but not ``"Hello World"``.
	function str_match(str1 : string; str2 : string) return boolean;
	-- True, if both strings match as in :vhdl:func:`str_match`, but upper and lower case are the same.
	function str_imatch(str1 : string; str2 : string) return boolean;

	-- The index of the first character ``chr`` in ``str``, or ``-1``, if it isn't found.
	--
	-- The search ends at the first ``NUL``. So ``NUL`` itself is never found.
	function str_pos(
		str   : string;        -- The string to search in.
		chr   : character;     -- The character to search for.
		start : natural := 0   -- The index where the search starts; ``0`` for the beginning of the string.
	) return integer;
	-- The index where the first ``pattern`` in ``str`` starts, or ``-1``, if it isn't found.
	--
	-- The search ends at the first ``NUL``. For example, ``str_pos("Hello World", "World")`` returns ``7``.
	function str_pos(
		str     : string;       -- The string to search in.
		pattern : string;       -- The string to search for. An empty one is found at the first searched character.
		start   : natural := 0  -- The index where the search starts; ``0`` for the beginning of the string.
	) return integer;
	-- The index of a character as :vhdl:func:`str_pos(string, character, natural)`, but upper and lower case are the
	-- same.
	function str_ipos(
		str   : string;        -- The string to search in.
		chr   : character;     -- The character to search for.
		start : natural := 0   -- The index where the search starts; ``0`` for the beginning of the string.
	) return integer;
	-- The index of a pattern as :vhdl:func:`str_pos(string, string, natural)`, but upper and lower case are the same.
	function str_ipos(
		str     : string;       -- The string to search in.
		pattern : string;       -- The string to search for. An empty one is found at the first searched character.
		start   : natural := 0  -- The index where the search starts; ``0`` for the beginning of the string.
	) return integer;

	-- True, if ``str`` contains the character ``chr`` before the first ``NUL``.
	function str_find(str : string; chr : character) return boolean;
	-- True, if ``str`` contains the string ``pattern``, and it starts before the first ``NUL``.
	function str_find(str : string; pattern : string) return boolean;
	-- True, if ``str`` contains the character ``chr`` before the first ``NUL``; upper and lower case are the same.
	function str_ifind(str : string; chr : character) return boolean;
	-- True, if ``str`` contains the string ``pattern``, and it starts before the first ``NUL``; upper and lower case are
	-- the same.
	function str_ifind(str : string; pattern : string) return boolean;

	-- The string ``str`` with the first ``pattern`` replaced by ``replace``.
	--
	-- The strings can have different lengths: ``str_replace("Hello World", "World", "PoC")`` returns ``"Hello PoC"``. If
	-- ``pattern`` isn't found, ``str`` is returned unchanged.
	--
	-- .. attention::
	--
	--    ``str`` must start at index ``1``, see :vhdl:func:`str_normalize`. For another string, the simulation can abort
	--    with an index error.
	function str_replace(
		str     : string;  -- The string to search in.
		pattern : string;  -- The string to search for.
		replace : string   -- The new string.
	) return string;
	-- The string ``str`` with each character ``pattern`` replaced by the character ``replace``.
	--
	-- Characters behind a ``NUL`` are replaced, too.
	function str_replace_all(str : string; pattern : character; replace : character) return string;

	-- The part of ``str`` from the index ``start`` to the end.
	--
	-- A negative ``start`` is counted from the end: ``str_substr("Hello World.", 7)`` and
	-- ``str_substr("Hello World.", -6)`` return ``"World."``.
	--
	-- .. attention::
	--
	--    ``Length`` can't be used to cut the end. If the part ends before the end of ``str``, a failure is reported, e.g.
	--    for ``str_substr("Hello World.", 7, 5)``. So keep the default ``0``.
	function str_substr(
		str    : string;        -- The string to cut. It must not be empty.
		start  : integer := 0;  -- The index of the first character; ``0`` for the beginning of the string.
		Length : integer := 0   -- The number of characters; ``0`` for all up to the end.
	) return string;

	-- The string ``str`` without the characters ``char`` at its beginning.
	function str_ltrim(str : string; char : character := ' ') return string;
	-- The string ``str`` without the characters ``char`` at its end.
	function str_rtrim(str : string; char : character := ' ') return string;
	-- The characters of ``str`` before the first ``NUL``. Spaces are kept.
	function str_trim(str : string) return string;

	-- The string ``str`` in the center of a string with ``Length`` characters.
	--
	-- .. attention::
	--
	--    The function doesn't work: each call aborts the simulation, as the range for ``str`` in the result is one
	--    character too long.
	function str_calign(
		str      : string;           -- The string to align.
		Length   : natural;          -- The length of the result.
		FillChar : character := ' '  -- The character added at both sides.
	) return string;
	-- The string ``str`` at the left side of a string with ``Length`` characters.
	--
	-- .. attention::
	--
	--    If ``str`` is longer than ``Length``, the simulation aborts with an index error.
	function str_lalign(
		str      : string;           -- The string to align.
		Length   : natural;          -- The length of the result, at least ``str'length``.
		FillChar : character := ' '  -- The character added at the right side.
	) return string;
	-- The string ``str`` at the right side of a string with ``Length`` characters.
	--
	-- .. attention::
	--
	--    If ``str`` is longer than ``Length``, the simulation aborts with an index error.
	function str_ralign(
		str      : string;           -- The string to align.
		Length   : natural;          -- The length of the result, at least ``str'length``.
		FillChar : character := ' '  -- The character added at the left side.
	) return string;

	-- The string ``str`` in lower case, see :vhdl:func:`chr_toLower`.
	function str_toLower(str : string) return string;
	-- The string ``str`` in upper case, see :vhdl:func:`chr_toUpper`.
	function str_toUpper(str : string) return string;

	-- A path with ``/`` as separator and at its end: ``C:\git\PoC`` returns ``C:/git/PoC/``.
	--
	-- Each ``\`` is replaced. ``path`` must not be empty.
	function normalizePath(path : string) return string;

--  function resize(rawstr : T_RAWSTRING; size : POSITIVE; FillChar : T_RAWCHAR := x"00")  return T_RAWSTRING;
end package;


package body strings is
	--
	function str_low(str : string) return integer is
	begin
		return str'low;
	end function;

	function str_normalize(str : string) return string is
		variable temp : string(1 to str'length);
	begin
		for i in str'range loop
			temp(i - str'low +1) := str(i);
		end loop;
		return temp;
	end function;

	function to_IPStyle(str : string) return T_IPSTYLE is
		--gives the low place of string back
		-- This WORKAROUND may be needed for Vivado <=2017.4 or GHDL <=0.36-dev
	begin
		for i in T_IPSTYLE loop
			if str_imatch(str_toUpper(str), str_toUpper(T_IPSTYLE'image(i)))
			or str_imatch(str_toUpper(str), str_toUpper(T_IPSTYLE'image(i)(str_low(T_IPSTYLE'image(i))+8 to str_low(T_IPSTYLE'image(i))+str_length(T_IPSTYLE'image(i))-1))) then  --start from char 8 to get rid of prefix
				return i;
			end if;
		end loop;
		report "Unknown IPStyle: '" & str & "'" severity FAILURE;
		return IPSTYLE_UNKNOWN;
	end function;

	-- to_char
	-- ===========================================================================
	function to_char(Value : std_logic) return character is
	begin
		case Value is
			when 'U' =>     return 'U';
			when 'X' =>     return 'X';
			when '0' =>     return '0';
			when '1' =>     return '1';
			when 'Z' =>     return 'Z';
			when 'W' =>     return 'W';
			when 'L' =>     return 'L';
			when 'H' =>     return 'H';
			when '-' =>     return '-';
		end case;
	end function;

	function to_char(rawchar : T_RAWCHAR) return character is
	begin
		return character'val(to_integer(unsigned(rawchar)));
	end function;

	--
	function to_HexChar(Value : natural) return character is
		constant HEX : string := "0123456789ABCDEF";
	begin
		return ite(Value < 16, HEX(Value+1), 'X');
	end function;

	function to_HexChar(Value : unsigned) return character is
	begin
		return to_HexChar(to_integer(Value));
	end function;

	-- chr_is* function
	function chr_isDigit(chr : character) return boolean is
	begin
		return (character'pos('0') <= character'pos(chr)) and (character'pos(chr) <= character'pos('9'));
	end function;

	function chr_isLowerHexDigit(chr : character) return boolean is
	begin
		return (character'pos('a') <= character'pos(chr)) and (character'pos(chr) <= character'pos('f'));
	end function;

	function chr_isUpperHexDigit(chr : character) return boolean is
	begin
		return (character'pos('A') <= character'pos(chr)) and (character'pos(chr) <= character'pos('F'));
	end function;

	function chr_isHexDigit(chr : character) return boolean is
	begin
		return chr_isDigit(chr) or chr_isLowerHexDigit(chr) or chr_isUpperHexDigit(chr);
	end function;

	function chr_isLower(chr : character) return boolean is
	begin
		return chr_isLowerAlpha(chr);
	end function;

	function chr_isLowerAlpha(chr : character) return boolean is
	begin
		return (character'pos('a') <= character'pos(chr)) and (character'pos(chr) <= character'pos('z'));
	end function;

	function chr_isUpper(chr : character) return boolean is
	begin
		return chr_isUpperAlpha(chr);
	end function;

	function chr_isUpperAlpha(chr : character) return boolean is
	begin
		return (character'pos('A') <= character'pos(chr)) and (character'pos(chr) <= character'pos('Z'));
	end function;

	function chr_isAlpha(chr : character) return boolean is
	begin
		return chr_isLowerAlpha(chr) or chr_isUpperAlpha(chr);
	end function;

	-- raw_format_* functions
	-- ===========================================================================
	function raw_format_bool_bin(Value : boolean) return string is
	begin
		return ite(Value, "1", "0");
	end function;

	function raw_format_bool_chr(Value : boolean) return string is
	begin
		return ite(Value, "T", "F");
	end function;

	function raw_format_bool_str(Value : boolean) return string is
	begin
		return str_toUpper(boolean'image(Value));
	end function;

	function raw_format_slv_bin(slv : std_logic_vector) return string is
		variable Value        : std_logic_vector(slv'length - 1 downto 0);
		variable Result       : string(1 to slv'length);
		variable j            : natural;
	begin
		-- convert input slv to a downto ranged vector and normalize range to slv'low = 0
		Value := movez(ite(slv'ascending, descend(slv), slv));
		-- convert each bit to a character
		j := 0;
		for i in Result'reverse_range loop
			Result(i)  := to_char(Value(j));
			j          := j + 1;
		end loop;
		return Result;
	end function;

	function raw_format_slv_oct(slv : std_logic_vector) return string is
		variable Value        : std_logic_vector(slv'length - 1 downto 0);
		variable Digit        : std_logic_vector(2 downto 0);
		variable Result       : string(1 to div_ceil(slv'length, 3));
		variable j            : natural;
	begin
		-- convert input slv to a downto ranged vector; normalize range to slv'low = 0 and resize it to a multiple of 3
		Value := resize(movez(ite(slv'ascending, descend(slv), slv)), (Result'length * 3));
		-- convert 3 bit to a character
		j := 0;
		for i in Result'reverse_range loop
			Digit      := Value((j * 3) + 2 downto (j * 3));
			Result(i)  := to_HexChar(unsigned(Digit));
			j          := j + 1;
		end loop;

		return Result;
	end function;

	function raw_format_slv_dec(slv : std_logic_vector) return string is
		variable Value        : std_logic_vector(slv'length - 1 downto 0);
		variable Result       : string(1 to div_ceil(slv'length, 3));

		subtype  TT_BCD        is integer range 0 to 31;
		type     TT_BCD_VECTOR is array(natural range <>) of TT_BCD;

		variable Temp    : TT_BCD_VECTOR(div_ceil(slv'length, 3) - 1 downto 0);
		variable Carry  : T_UINT_8;

		variable Pos    : natural;
	begin
		Temp  := (others => 0);
		Pos    := 0;
		-- convert input slv to a downto ranged vector
		Value := ite(slv'ascending, descend(slv), slv);

		for i in Value'range loop
			Carry    := to_int(Value(i));
			for j in Temp'reverse_range loop
				Temp(j)  := Temp(j) * 2 + Carry;
				Carry    :=           to_int( Temp(j) > 9);
				Temp(j)  := Temp(j) - to_int((Temp(j) > 9), 0, 10);
			end loop;
		end loop;

		for i in Result'range loop
			Result(i)    := to_HexChar(Temp(Temp'high - i + 1));
			if ((Result(i) /= '0') and (Pos = 0)) then
				Pos  := i;
			end if;
		end loop;
		-- trim leading zeros, except the last
		return Result(imin(Pos, Result'high) to Result'high);
	end function;

	function raw_format_slv_hex(slv : std_logic_vector) return string is
		variable Value        : std_logic_vector(4*div_ceil(slv'length, 4) - 1 downto 0);
		variable Digit        : std_logic_vector(3 downto 0);
		variable Result       : string(1 to div_ceil(slv'length, 4));
		variable j            : natural;
	begin
		Value := resize(slv, Value'length);
		j      := 0;
		for i in Result'reverse_range loop
			Digit      := Value((j * 4) + 3 downto (j * 4));
			Result(i)  := to_HexChar(unsigned(Digit));
			j          := j + 1;
		end loop;
		return Result;
	end function;

	function raw_format_nat_bin(Value : natural) return string is
	begin
		return raw_format_slv_bin(to_slv(Value, log2ceilnz(Value+1)));
	end function;

	function raw_format_nat_oct(Value : natural) return string is
	begin
		return raw_format_slv_oct(to_slv(Value, log2ceilnz(Value+1)));
	end function;

	function raw_format_nat_dec(Value : natural) return string is
	begin
		return integer'image(Value);
	end function;

	function raw_format_nat_hex(Value : natural) return string is
	begin
		return raw_format_slv_hex(to_slv(Value, log2ceilnz(Value+1)));
	end function;

	-- str_format_* functions
	-- ===========================================================================
	function str_format(Value : REAL; precision : natural := 3) return string is
		constant s        : REAL    := sign(Value);
		constant val      : REAL    := Value * s;
		constant int      : integer := integer(floor(val));
		constant frac     : integer := integer(round((val - real(int)) * 10.0**precision));
		constant overflow : boolean := frac >= 10**precision;
		constant int2     : integer := ite(overflow, int+1, int);
		constant frac2    : integer := ite(overflow, frac-10**precision, frac);
		constant frac_str : string  := integer'image(frac2);
		constant res      : string  := integer'image(int2) & "." & (2 to (precision - frac_str'length + 1) => '0') & frac_str;
	begin
		return ite ((s < 0.0), "-" & res, res);
	end function;

	-- to_string
	-- ===========================================================================
	function to_string(Value : boolean) return string is
	begin
		return raw_format_bool_str(Value);
	end function;

	-- convert an integer Value to a STRING using an arbitrary base
	function to_string(Value : integer; base : positive := 10) return string is
		constant absValue : natural  := abs Value;
		constant len      : positive := log10ceilnz(absValue);
		variable power    : positive;
		variable Result   : string(1 to len);
	begin
		power := 1;

		if base = 10 then
			return integer'image(Value);
		else
			for i in len downto 1 loop
				Result(i) := to_HexChar(absValue / power mod base);
				power     := power * base;
			end loop;

			if Value < 0 then
				return '-' & Result;
			else
				return Result;
			end if;
		end if;
	end function;

	-- QUESTION: rename to slv_format(..) ?
	function to_string(slv : std_logic_vector; format : character := 'h'; Length : natural := 0; fill : character := '0') return string is
		constant int          : integer       := ite((slv'length <= 31), to_integer(unsigned(resize(slv, 31))), 0);
		constant str          : string        := integer'image(int);
		constant bin_len      : positive      := slv'length;
		constant dec_len      : positive      := str'length;--log10ceilnz(int);
		constant hex_len      : positive      := ite(((bin_len mod 4) = 0), (bin_len / 4), (bin_len / 4) + 1);
		constant len          : natural       := ite((format = 'b'), bin_len,
																						 ite((format = 'd'), dec_len,
																						 ite((format = 'h'), hex_len, 0)));
		variable j            : natural;
		variable Result       : string(1 to ite((Length = 0), len, imax(len, Length)));
	begin
		j       := 0;
		Result  := (others => fill);

		if (format = 'b') then
			for i in Result'reverse_range loop
				Result(i)    := to_char(slv(j + slv'low));
				j            := j + 1;
			end loop;
		elsif (format = 'd') then
			-- TODO: enable big integer conversion
--      if (slv'length < 32) then
--        return INTEGER'image(int);
--      else
--        return raw_format_slv_dec(slv);
--      end if;
			Result(Result'length - str'length + 1 to Result'high) := str;
		elsif (format = 'h') then
			for i in Result'reverse_range loop
				Result(i)    := to_HexChar(unsigned(slv(imin((j * 4) + 3 + slv'low, slv'high) downto (j * 4) + slv'low)));
				j            := j + 1;
			end loop;
		else
			report "Unknown format character: " & format & "." severity FAILURE;
		end if;

		return Result;
	end function;

	function to_string(rawstring : T_RAWSTRING) return string is
		variable Result    : string(1 to rawstring'length);
	begin
		for i in rawstring'low to rawstring'high loop
			Result(i - rawstring'low + 1)  := to_char(rawstring(i));
		end loop;
		return Result;
	end function;

	function to_string(Value : T_BCD_VECTOR) return string is
		variable Result    : string(1 to Value'length);
	begin
		for i in Value'range loop
			Result(Result'high - (i - Value'low))  := to_HexChar(unsigned(Value(i)));
		end loop;
		return Result;
	end function;

	function to_string(slv : unsigned; format : character := 'h'; Length : natural := 0; fill : character := '0') return string is
	begin
		return to_string(std_logic_vector(slv), format, Length, fill);
	end function;

	-- to_slv
	-- ===========================================================================
	function to_slv(rawstring : T_RAWSTRING) return std_logic_vector is
		variable Result : std_logic_vector((rawstring'length * 8) - 1 downto 0);
	begin
		for i in rawstring'range loop
			Result(((i - rawstring'low) * 8) + 7 downto (i - rawstring'low) * 8)  := rawstring(i);
		end loop;
		return Result;
	end function;

	-- to_digit*
	-- ===========================================================================
	-- convert a binary digit given as CHARACTER to a digit returned as NATURAL; return -1 on error
	function to_digit_bin(chr : character) return T_DIGIT_BIN is
	begin
		case chr is
			when '0' =>     return 0;
			when '1' =>     return 1;
			when others =>  return -1;
		end case;
	end function;

	-- convert an octal digit given as CHARACTER to a digit returned as NATURAL; return -1 on error
	function to_digit_oct(chr : character) return T_DIGIT_OCT is
		variable dec : integer;
	begin
		dec := to_digit_dec(chr);
		return ite((dec < 8), dec, -1);
	end function;

	-- convert a adecimal digit given as CHARACTER to a digit returned as NATURAL; return -1 on error
	function to_digit_dec(chr : character) return T_DIGIT_DEC is
	begin
		if chr_isDigit(chr) then
			return character'pos(chr) - CHARACTER'pos('0');
		else
			return -1;
		end if;
	end function;

	-- convert a hexadecimal digit given as CHARACTER to a digit returned as NATURAL; return -1 on error
	function to_digit_hex(chr : character) return T_DIGIT_HEX is
	begin
		if chr_isDigit(chr) then            return character'pos(chr) - CHARACTER'pos('0');
		elsif chr_isLowerHexDigit(chr) then return character'pos(chr) - CHARACTER'pos('a') + 10;
		elsif chr_isUpperHexDigit(chr) then return character'pos(chr) - CHARACTER'pos('A') + 10;
		else                                return -1;
		end if;
	end function;

	-- convert a digit given as CHARACTER to a digit returned as NATURAL; return -1 on error
	function to_digit(chr : character; base : character := 'd') return integer is
	begin
		case base is
			when 'b' =>     return to_digit_bin(chr);
			when 'o' =>     return to_digit_oct(chr);
			when 'd' =>     return to_digit_dec(chr);
			when 'h' =>     return to_digit_hex(chr);
			when others =>  report "Unknown base character: " & base & "." severity FAILURE;
											return -1;
		end case;
	end function;

	-- to_natural*
	-- ===========================================================================
	-- convert a binary number given as STRING to a NATURAL; return -1 on error
	function to_natural_bin(str : string) return integer is
		variable Result     : natural;
		variable Digit      : integer;
	begin
		for i in str'range loop
			Digit  := to_digit_bin(str(i));
			if Digit /= -1 then
				Result  := Result * 2 + Digit;
			else
				return -1;
			end if;
		end loop;
		return Result;
	end function;

	-- convert an octal number given as STRING to a NATURAL; return -1 on error
	function to_natural_oct(str : string) return integer is
		variable Result     : natural;
		variable Digit      : integer;
	begin
		for i in str'range loop
			Digit  := to_digit_oct(str(i));
			if Digit /= -1 then
				Result  := Result * 8 + Digit;
			else
				return -1;
			end if;
		end loop;
		return Result;
	end function;

	-- convert a decimal number given as STRING to a NATURAL; return -1 on error
	function to_natural_dec(str : string) return integer is
		variable Result     : natural;
		variable Digit      : integer;
	begin
		-- WORKAROUND: Xilinx Vivado Synth
		--  Version:  2014.1
		--  Issue:
		--    INTEGER'value(...) is not supported by Vivado Synth
		--  Solution:
		--    implement a manual conversion using shift and multiply
		for i in str'range loop
			Digit  := to_digit_dec(str(i));
			if Digit /= -1 then
				Result  := Result * 10 + Digit;
			else
				return -1;
			end if;
		end loop;
		return Result;  -- INTEGER'value(str);
	end function;

	-- convert a hexadecimal number given as STRING to a NATURAL; return -1 on error
	function to_natural_hex(str : string) return integer is
		variable Result     : natural;
		variable Digit      : integer;
	begin
		for i in str'range loop
			Digit  := to_digit_hex(str(i));
			if Digit /= -1 then
				Result  := Result * 16 + Digit;
			else
				return -1;
			end if;
		end loop;
		return Result;
	end function;

	-- convert a number given as STRING to a NATURAL; return -1 on error
	function to_natural(str : string; base : character := 'd') return integer is
	begin
		case base is
			when 'b' =>     return to_natural_bin(str);
			when 'o' =>     return to_natural_oct(str);
			when 'd' =>     return to_natural_dec(str);
			when 'h' =>     return to_natural_hex(str);
			when others =>  report "Unknown base character: " & base & "." severity FAILURE;
				return -1;
		end case;
	end function;

	-- to_raw*
	-- ===========================================================================
	-- convert a CHARACTER to a RAWCHAR
	function to_RawChar(char : character) return T_RAWCHAR is
	begin
		return std_logic_vector(to_unsigned(character'pos(char), T_RAWCHAR'length));
	end function;

	-- convert a STRING to a RAWSTRING
	function to_RawString(str : string) return T_RAWSTRING is
		variable Result      : T_RAWSTRING(0 to str'length - 1);
	begin
		for i in str'low to str'high loop
			Result(i - str'low)  := to_RawChar(str(i));
		end loop;
		return Result;
	end function;

	-- resize
	-- ===========================================================================
	function resize(str : string; Size : positive; FillChar : character := NUL) return string is
		constant ConstNUL    : string(1 to 1)        := (others => NUL);
		variable Result      : string(1 to Size);
	begin
		Result := (others => FillChar);
		if (str'length > 0) then
			-- WORKAROUND: for Altera Quartus-II
			--  Version:  15.0
			--  Issue:    array bounds are check regardless of the hierarchy and control flow
			Result(1 to bound(Size, 1, str'length)) := ite((str'length > 0), str(str'low to imin(Size, str'length) + str'low -1), ConstNUL);
		end if;
		return Result;
	end function;

	-- function resize(str : T_RAWSTRING; size : POSITIVE; FillChar : T_RAWCHAR := x"00") return T_RAWSTRING is
		-- constant ConstNUL    : T_RAWSTRING(1 to 1)        := (others => x"00");
		-- variable Result      : T_RAWSTRING(1 to size);
		-- function ifthenelse(cond : BOOLEAN; value1 : T_RAWSTRING; value2 : T_RAWSTRING) return T_RAWSTRING is
		-- begin
			-- if cond then
				-- return value1;
			-- else
				-- return value2;
			-- end if;
		-- end function;
	-- begin
		-- Result := (others => FillChar);
		-- if (str'length > 0) then
			-- Result(1 to imin(size, imax(1, str'length))) := ifthenelse((str'length > 0), str(1 to imin(size, str'length)), ConstNUL);
		-- end if;
		-- return Result;
	-- end function;


	-- Character functions
	-- ===========================================================================
	-- convert an upper case CHARACTER into a lower case CHARACTER
	function chr_toLower(chr : character) return character is
	begin
		if chr_isUpperAlpha(chr) then
			return character'val(character'pos(chr) - character'pos('A') + character'pos('a'));
		else
			return chr;
		end if;
	end function;

	-- convert a lower case CHARACTER into an upper case CHARACTER
	function chr_toUpper(chr : character) return character is
	begin
		if chr_isLowerAlpha(chr) then
			return character'val(character'pos(chr) - character'pos('a') + character'pos('A'));
		else
			return chr;
		end if;
	end function;

	-- String functions
	-- ===========================================================================
	-- count the length of a POC_NUL terminated STRING
	function str_length(str : string) return natural is
	begin
		for i in str'range loop
			if str(i) = NUL then
				return i - str'low;
			end if;
		end loop;
		return str'length;
	end function;

	-- compare two STRINGs for equality
	-- pre-check the string lengthes to suppress warnings for unqual sized string comparisons.
	-- QUESTION: overload "=" operator?
	function str_equal(str1 : string; str2 : string) return boolean is
	begin
		if str1'length /= str2'length then
			return FALSE;
		else
			return (str1 = str2);
		end if;
	end function;

	-- compare two POC_NUL terminated STRINGs
	function str_match(str1 : string; str2 : string) return boolean is
		constant len  : natural     := imin(str1'length, str2'length);
	begin
		-- if both strings are empty
		if ((str1'length = 0 ) and (str2'length = 0)) then    return TRUE;  end if;
		-- compare char by char
		for i in str1'low to str1'low + len - 1 loop
			if (str1(i) /= str2(str2'low + (i - str1'low))) then
				return FALSE;
			elsif ((str1(i) = NUL) xor (str2(str2'low + (i - str1'low)) = NUL)) then
				return FALSE;
			elsif ((str1(i) = NUL) and (str2(str2'low + (i - str1'low)) = NUL)) then
				return TRUE;
			end if;
		end loop;

		-- WORKAROUND: for Xilinx Vivado
		--  Version:  2017.4
		--  Issue:
		--    Expressions in a RETURN statement are not obeying to the short-circuit
		--    operator evaluation rules of VHDL.
		--  Solution:
		--    But, the evaluation of expressions is handled correctly in IF statements.

		-- check special cases
		if (((str1'length = len) and (str2'length = len)) or                    -- both strings are fully consumed and equal
				((str1'length > len) and (str1(str1'low + len) = NUL)) or      -- str1 is longer, but str_length equals len
				((str2'length > len) and (str2(str2'low + len) = NUL))) then  -- str2 is longer, but str_length equals len
			return true;
		else
			return false;
		end if;
--    return (((str1'length = len) and (str2'length = len)) or                            -- both strings are fully consumed and equal
--            ((str1'length > len) and (str1(str1'low + len) = NUL)) or     -- str1 is longer, but str_length equals len
--            ((str2'length > len) and (str2(str2'low + len) = NUL)));      -- str2 is longer, but str_length equals len
	end function;

	-- compare two POC_NUL terminated STRINGs; case insentitve
	function str_imatch(str1 : string; str2 : string) return boolean is
	begin
		return str_match(str_toLower(str1), str_toLower(str2));
	end function;

	-- search for chr in a STRING and return the position; return -1 on error
	function str_pos(str : string; chr : character; start : natural := 0) return integer is
	begin
		for i in imax(str'low, start) to str'high loop
			exit when (str(i) = NUL);
			if str(i) = chr then
				return i;
			end if;
		end loop;
		return -1;
	end function;

	-- search for pattern in a STRING and return the position; return -1 on error
	-- QUESTION: implement KMP algorithm?
	function str_pos(str : string; pattern : string; start : natural := 0) return integer is
	begin
		for i in imax(str'low, start) to (str'high - pattern'length + 1) loop
			exit when (str(i) = NUL);
			if (str(i to i + pattern'length - 1) = pattern) then
				return i;
			end if;
		end loop;
		return -1;
	end function;

	-- search for chr in a STRING and return the position; case insentitve; return -1 on error
	function str_ipos(str : string; chr : character; start : natural := 0) return integer is
	begin
		return str_pos(str_toLower(str), chr_toLower(chr), start);
	end function;

	-- search for pattern in a STRING and return the position; case insentitve; return -1 on error
	function str_ipos(str : string; pattern : string; start : natural := 0) return integer is
	begin
		return str_pos(str_toLower(str), str_toLower(pattern), start);
	end function;

--  function str_pos(str1 : STRING; str2 : STRING) return INTEGER is
--    variable PrefixTable  : integer_vector(0 to str2'length);
--    variable j            : INTEGER;
--  begin
--    -- construct prefix table for KMP algorithm
--    j                := -1;
--    PrefixTable(0)  := -1;
--    for i in str2'range loop
--      while ((j >= 0) and str2(j + 1) /= str2(i)) loop
--        j    := PrefixTable(j);
--      end loop;
--
--      j                    := j + 1;
--      PrefixTable(i - 1)  := j + 1;
--    end loop;
--
--    -- search pattern str2 in text str1
--    j := 0;
--    for i in str1'range loop
--      while ((j >= 0) and str1(i) /= str2(j + 1)) loop
--        j    := PrefixTable(j);
--      end loop;
--
--      j := j + 1;
--      if ((j + 1) = str2'high) then
--        return i - str2'length + 1;
--      end if;
--    end loop;
--
--    return -1;
--  end function;

	-- check if chr exists in STRING str
	function str_find(str : string; chr : character) return boolean is
	begin
		return (str_pos(str, chr) > 0);
	end function;

	-- check if pattern exists in STRING str
	function str_find(str : string; pattern : string) return boolean is
	begin
		return (str_pos(str, pattern) > 0);
	end function;

	-- check if chr exists in STRING str; case insentitve
	function str_ifind(str : string; chr : character) return boolean is
	begin
		return (str_ipos(str, chr) > 0);
	end function;

	-- check if pattern exists in STRING str; case insentitve
	function str_ifind(str : string; pattern : string) return boolean is
	begin
		return (str_ipos(str, pattern) > 0);
	end function;

	-- replace a pattern in a STRING str by the STRING replace
	function str_replace(str : string; pattern : string; replace : string) return string is
		variable pos    : integer;
	begin
		pos := str_pos(str, pattern);
		if pos > 0 then
			if pos = 1 then
				return replace & str(pattern'length + 1 to str'length);
			elsif (pos = str'length - pattern'length + 1) then
				return str(1 to str'length - pattern'length) & replace;
			else
				return str(1 to pos - 1) & replace & str(pos + pattern'length to str'length);
			end if;
		else
			return str;
		end if;
	end function;

	-- replace all pattern characters in a string
	function str_replace_all(str : string; pattern : character; replace : character)  return string is
		variable temp : str'subtype := str;
	begin
		for i in temp'range loop
			if temp(i) = pattern then
				temp(i) := replace;
			end if;
		end loop;

		return temp;
	end function;

	-- return a sub-string of STRING str
	-- EXAMPLES:
	--                123456789ABC
	-- input string: "Hello World."
	--  low=1; high=12; length=12
	--
	--  str_substr("Hello World.",  0,  0)  => "Hello World."   - copy all
	--  str_substr("Hello World.",  7,  0)  => "World."         - copy from pos 7 to end of string
	--  str_substr("Hello World.",  7,  5)  => "World"          - copy from pos 7 for 5 characters
	--  str_substr("Hello World.",  0, -7)  => "Hello World."   - copy all until character 8 from right boundary
	function str_substr(str : string; start : integer := 0; Length : integer := 0) return string is
		variable StartOfString    : positive;
		variable EndOfString      : positive;
	begin
		if start < 0 then      -- start is negative -> start substring at right string boundary
			StartOfString    := str'high + start + 1;
		elsif start = 0 then  -- start is zero -> start substring at left string boundary
			StartOfString    := str'low;
		else                     -- start is positive -> start substring at left string boundary + offset
			StartOfString    := start;
		end if;

		if Length < 0 then    -- Length is negative -> end substring at length'th character before right string boundary
			EndOfString      := str'high + Length;
		elsif Length = 0 then  -- Length is zero -> end substring at right string boundary
			EndOfString      := str'high;
		else                    -- Length is positive -> end substring at StartOfString + Length
			EndOfString      := StartOfString + Length - 1;
		end if;

		if (StartOfString < str'low) then      report "StartOfString is out of str's range. (str=" & str & ")"  severity FAILURE;    end if;
		if (EndOfString < str'high)  then      report "EndOfString is out of str's range. (str=" & str & ")"    severity FAILURE;    end if;

		return str(StartOfString to EndOfString);
	end function;

	-- left-trim the STRING str
	function str_ltrim(str : string; char : character := ' ') return string is
	begin
		for i in str'range loop
			if str(i) /= char then
				return str(i to str'high);
			end if;
		end loop;
		return "";
	end function;

	-- right-trim the STRING str
	function str_rtrim(str : string; char : character := ' ') return string is
	begin
		for i in str'reverse_range loop
			if str(i) /= char then
				return str(str'low to i);
			end if;
		end loop;
		return "";
	end function;

	-- remove POC_NUL string termination characters
	function str_trim(str : string) return string is
	begin
		return str(str'low to str'low + str_length(str) - 1);
	end function;

	-- center-align a STRING str in a FillChar filled STRING of length Length
	function str_calign(str : string; Length : natural; FillChar : character := ' ') return string is
		constant Start    : positive  := (Length - str'length) / 2;
		variable Result   : string(1 to Length);
	begin
		Result    := (others => FillChar);
		Result(Start to (Start + str'length))  := str;
		return Result;
	end function;

	-- left-align a STRING str in a FillChar filled STRING of length Length
	function str_lalign(str : string; Length : natural; FillChar : character := ' ') return string is
		variable Result    : string(1 to Length);
	begin
		Result    := (others => FillChar);
		Result(1 to str'length)  := str;
		return Result;
	end function;

	-- right-align a STRING str in a FillChar filled STRING of length Length
	function str_ralign(str : string; Length : natural; FillChar : character := ' ') return string is
		variable Result    : string(1 to Length);
	begin
		Result    := (others => FillChar);
		Result((Length - str'length + 1) to Length)  := str;
		return Result;
	end function;

	-- convert an upper case STRING into a lower case STRING
	function str_toLower(str : string) return string is
		variable Result    : string(str'range);
	begin
		for i in str'range loop
			Result(i)  := chr_toLower(str(i));
		end loop;
		return Result;
	end function;

	-- convert a lower case STRING into an upper case STRING
	function str_toUpper(str : string) return string is
		variable Result    : string(str'range);
	begin
		for i in str'range loop
			Result(i)  := chr_toUpper(str(i));
		end loop;
		return Result;
	end function;

	--Function has a copy in PoC.config_private
	function normalizePath(path : string) return string is
		variable temp : string(path'range) := path;
	begin
		for i in path'range loop
			if temp(i) = '\' then
				temp(i) := '/';
			end if;
		end loop;
		if temp(temp'high) = '/' then
			return temp;
		end if;
		return temp & '/';
	end function;

end package body;
