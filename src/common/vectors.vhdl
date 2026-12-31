-- =============================================================================
-- Authors:         Thomas B. Preusser
--                  Martin Zabel
--                  Patrick Lehmann
--                  Stefan Unrein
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
use     work.strings.all;


-- Vectors of vectors and matrices of bits, with functions to assign, slice and convert them.
--
-- * Vectors of a fixed length, e.g. :vhdl:type:`T_SLV_8`, :vhdl:type:`T_SLU_8` and :vhdl:type:`T_SLS_8`.
-- * Vectors of vectors: :vhdl:type:`T_SLVV`, :vhdl:type:`T_SLUV` and :vhdl:type:`T_SLSV`, each with subtypes for a
--   fixed length of the elements, e.g. :vhdl:type:`T_SLVV_8`.
-- * Matrices: :vhdl:type:`T_SLM`, a matrix of bits, and :vhdl:type:`T_SLM_8`, a matrix of bytes.
-- * Bounds of slices in a flat vector: :vhdl:func:`low(positive_vector, natural)` and
--   :vhdl:func:`high(positive_vector, natural)`.
-- * Rows and columns of a matrix, e.g. :vhdl:func:`get_row(T_SLM, natural)` and
--   :vhdl:func:`slm_slice(T_SLM, natural, natural, natural, natural)`. Procedures like ``assign_row`` assign them.
-- * Conversions between flat vectors, vectors of vectors and matrices, e.g. :vhdl:func:`to_slv(T_SLVV)`,
--   :vhdl:func:`to_slvv(std_logic_vector, natural)` and :vhdl:func:`to_slm(T_SLVV)`. The element or row with the lowest
--   index is in the least significant bits of the flat vector.
-- * Order of the elements: :vhdl:func:`dir(T_SLVV)` and :vhdl:func:`rev(T_SLVV)`.
package vectors is
	subtype T_SLV_2             is std_logic_vector(1 downto 0);    -- A ``std_logic_vector`` of 2 bits.
	subtype T_SLV_3             is std_logic_vector(2 downto 0);    -- A ``std_logic_vector`` of 3 bits.
	subtype T_SLV_4             is std_logic_vector(3 downto 0);    -- A ``std_logic_vector`` of 4 bits.
	subtype T_SLV_8             is std_logic_vector(7 downto 0);    -- A ``std_logic_vector`` of 8 bits.
	subtype T_SLV_12            is std_logic_vector(11 downto 0);   -- A ``std_logic_vector`` of 12 bits.
	subtype T_SLV_16            is std_logic_vector(15 downto 0);   -- A ``std_logic_vector`` of 16 bits.
	subtype T_SLV_24            is std_logic_vector(23 downto 0);   -- A ``std_logic_vector`` of 24 bits.
	subtype T_SLV_32            is std_logic_vector(31 downto 0);   -- A ``std_logic_vector`` of 32 bits.
	subtype T_SLV_48            is std_logic_vector(47 downto 0);   -- A ``std_logic_vector`` of 48 bits.
	subtype T_SLV_64            is std_logic_vector(63 downto 0);   -- A ``std_logic_vector`` of 64 bits.
	subtype T_SLV_96            is std_logic_vector(95 downto 0);   -- A ``std_logic_vector`` of 96 bits.
	subtype T_SLV_128           is std_logic_vector(127 downto 0);  -- A ``std_logic_vector`` of 128 bits.
	subtype T_SLV_256           is std_logic_vector(255 downto 0);  -- A ``std_logic_vector`` of 256 bits.
	subtype T_SLV_512           is std_logic_vector(511 downto 0);  -- A ``std_logic_vector`` of 512 bits.
	subtype T_SLU_2             is unsigned(1 downto 0);    -- An ``unsigned`` number of 2 bits.
	subtype T_SLU_3             is unsigned(2 downto 0);    -- An ``unsigned`` number of 3 bits.
	subtype T_SLU_4             is unsigned(3 downto 0);    -- An ``unsigned`` number of 4 bits.
	subtype T_SLU_8             is unsigned(7 downto 0);    -- An ``unsigned`` number of 8 bits.
	subtype T_SLU_12            is unsigned(11 downto 0);   -- An ``unsigned`` number of 12 bits.
	subtype T_SLU_16            is unsigned(15 downto 0);   -- An ``unsigned`` number of 16 bits.
	subtype T_SLU_24            is unsigned(23 downto 0);   -- An ``unsigned`` number of 24 bits.
	subtype T_SLU_32            is unsigned(31 downto 0);   -- An ``unsigned`` number of 32 bits.
	subtype T_SLU_48            is unsigned(47 downto 0);   -- An ``unsigned`` number of 48 bits.
	subtype T_SLU_64            is unsigned(63 downto 0);   -- An ``unsigned`` number of 64 bits.
	subtype T_SLU_96            is unsigned(95 downto 0);   -- An ``unsigned`` number of 96 bits.
	subtype T_SLU_128           is unsigned(127 downto 0);  -- An ``unsigned`` number of 128 bits.
	subtype T_SLU_256           is unsigned(255 downto 0);  -- An ``unsigned`` number of 256 bits.
	subtype T_SLU_512           is unsigned(511 downto 0);  -- An ``unsigned`` number of 512 bits.
	subtype T_SLS_2             is signed(1 downto 0);    -- A ``signed`` number of 2 bits.
	subtype T_SLS_3             is signed(2 downto 0);    -- A ``signed`` number of 3 bits.
	subtype T_SLS_4             is signed(3 downto 0);    -- A ``signed`` number of 4 bits.
	subtype T_SLS_8             is signed(7 downto 0);    -- A ``signed`` number of 8 bits.
	subtype T_SLS_12            is signed(11 downto 0);   -- A ``signed`` number of 12 bits.
	subtype T_SLS_16            is signed(15 downto 0);   -- A ``signed`` number of 16 bits.
	subtype T_SLS_24            is signed(23 downto 0);   -- A ``signed`` number of 24 bits.
	subtype T_SLS_32            is signed(31 downto 0);   -- A ``signed`` number of 32 bits.
	subtype T_SLS_48            is signed(47 downto 0);   -- A ``signed`` number of 48 bits.
	subtype T_SLS_64            is signed(63 downto 0);   -- A ``signed`` number of 64 bits.
	subtype T_SLS_96            is signed(95 downto 0);   -- A ``signed`` number of 96 bits.
	subtype T_SLS_128           is signed(127 downto 0);  -- A ``signed`` number of 128 bits.
	subtype T_SLS_256           is signed(255 downto 0);  -- A ``signed`` number of 256 bits.
	subtype T_SLS_512           is signed(511 downto 0);  -- A ``signed`` number of 512 bits.

	-- A data word with its byte enables. The lengths of both vectors are set by a constraint.
	type T_DATA_BE is record
		be        : std_logic_vector;  -- The byte enables of ``data``.
		data      : std_logic_vector;  -- The data word.
	end record;

	-- A vector of data words with byte enables.
	type T_DATA_BE_VECTOR is array(natural range <>) of T_DATA_BE;

	-- A vector of ``std_logic_vector``. All elements have the same length.
	type    T_SLVV              is array(NATURAL range <>) of STD_LOGIC_VECTOR;
	subtype T_SLVV_2            is T_SLVV(open)(1 downto 0);    -- A vector of ``std_logic_vector`` with 2 bits each.
	subtype T_SLVV_3            is T_SLVV(open)(2 downto 0);    -- A vector of ``std_logic_vector`` with 3 bits each.
	subtype T_SLVV_4            is T_SLVV(open)(3 downto 0);    -- A vector of ``std_logic_vector`` with 4 bits each.
	subtype T_SLVV_8            is T_SLVV(open)(7 downto 0);    -- A vector of ``std_logic_vector`` with 8 bits each.
	subtype T_SLVV_12           is T_SLVV(open)(11 downto 0);   -- A vector of ``std_logic_vector`` with 12 bits each.
	subtype T_SLVV_16           is T_SLVV(open)(15 downto 0);   -- A vector of ``std_logic_vector`` with 16 bits each.
	subtype T_SLVV_24           is T_SLVV(open)(23 downto 0);   -- A vector of ``std_logic_vector`` with 24 bits each.
	subtype T_SLVV_32           is T_SLVV(open)(31 downto 0);   -- A vector of ``std_logic_vector`` with 32 bits each.
	subtype T_SLVV_48           is T_SLVV(open)(47 downto 0);   -- A vector of ``std_logic_vector`` with 48 bits each.
	subtype T_SLVV_64           is T_SLVV(open)(63 downto 0);   -- A vector of ``std_logic_vector`` with 64 bits each.
	subtype T_SLVV_128          is T_SLVV(open)(127 downto 0);  -- A vector of ``std_logic_vector`` with 128 bits each.
	subtype T_SLVV_256          is T_SLVV(open)(255 downto 0);  -- A vector of ``std_logic_vector`` with 256 bits each.
	subtype T_SLVV_512          is T_SLVV(open)(511 downto 0);  -- A vector of ``std_logic_vector`` with 512 bits each.

	-- A vector of ``unsigned`` numbers. All elements have the same length.
	type    T_SLUV              is array(NATURAL range <>) of UNSIGNED;
	subtype T_SLUV_2            is T_SLUV(open)(1 downto 0);    -- A vector of ``unsigned`` numbers with 2 bits each.
	subtype T_SLUV_3            is T_SLUV(open)(2 downto 0);    -- A vector of ``unsigned`` numbers with 3 bits each.
	subtype T_SLUV_4            is T_SLUV(open)(3 downto 0);    -- A vector of ``unsigned`` numbers with 4 bits each.
	subtype T_SLUV_8            is T_SLUV(open)(7 downto 0);    -- A vector of ``unsigned`` numbers with 8 bits each.
	subtype T_SLUV_12           is T_SLUV(open)(11 downto 0);   -- A vector of ``unsigned`` numbers with 12 bits each.
	subtype T_SLUV_16           is T_SLUV(open)(15 downto 0);   -- A vector of ``unsigned`` numbers with 16 bits each.
	subtype T_SLUV_24           is T_SLUV(open)(23 downto 0);   -- A vector of ``unsigned`` numbers with 24 bits each.
	subtype T_SLUV_32           is T_SLUV(open)(31 downto 0);   -- A vector of ``unsigned`` numbers with 32 bits each.
	subtype T_SLUV_48           is T_SLUV(open)(47 downto 0);   -- A vector of ``unsigned`` numbers with 48 bits each.
	subtype T_SLUV_64           is T_SLUV(open)(63 downto 0);   -- A vector of ``unsigned`` numbers with 64 bits each.
	subtype T_SLUV_128          is T_SLUV(open)(127 downto 0);  -- A vector of ``unsigned`` numbers with 128 bits each.
	subtype T_SLUV_256          is T_SLUV(open)(255 downto 0);  -- A vector of ``unsigned`` numbers with 256 bits each.
	subtype T_SLUV_512          is T_SLUV(open)(511 downto 0);  -- A vector of ``unsigned`` numbers with 512 bits each.

	-- A vector of ``signed`` numbers. All elements have the same length.
	type    T_SLSV              is array(NATURAL range <>) of SIGNED;
	subtype T_SLSV_2            is T_SLSV(open)(1 downto 0);    -- A vector of ``signed`` numbers with 2 bits each.
	subtype T_SLSV_3            is T_SLSV(open)(2 downto 0);    -- A vector of ``signed`` numbers with 3 bits each.
	subtype T_SLSV_4            is T_SLSV(open)(3 downto 0);    -- A vector of ``signed`` numbers with 4 bits each.
	subtype T_SLSV_8            is T_SLSV(open)(7 downto 0);    -- A vector of ``signed`` numbers with 8 bits each.
	subtype T_SLSV_12           is T_SLSV(open)(11 downto 0);   -- A vector of ``signed`` numbers with 12 bits each.
	subtype T_SLSV_16           is T_SLSV(open)(15 downto 0);   -- A vector of ``signed`` numbers with 16 bits each.
	subtype T_SLSV_24           is T_SLSV(open)(23 downto 0);   -- A vector of ``signed`` numbers with 24 bits each.
	subtype T_SLSV_32           is T_SLSV(open)(31 downto 0);   -- A vector of ``signed`` numbers with 32 bits each.
	subtype T_SLSV_48           is T_SLSV(open)(47 downto 0);   -- A vector of ``signed`` numbers with 48 bits each.
	subtype T_SLSV_64           is T_SLSV(open)(63 downto 0);   -- A vector of ``signed`` numbers with 64 bits each.
	subtype T_SLSV_128          is T_SLSV(open)(127 downto 0);  -- A vector of ``signed`` numbers with 128 bits each.
	subtype T_SLSV_256          is T_SLSV(open)(255 downto 0);  -- A vector of ``signed`` numbers with 256 bits each.
	subtype T_SLSV_512          is T_SLSV(open)(511 downto 0);  -- A vector of ``signed`` numbers with 512 bits each.

	-- A matrix of bits.
	--
	-- * Dimension 1 selects the row, e.g. a word.
	-- * Dimension 2 selects the column, e.g. a bit or byte in a word.
	--
	-- .. attention::
	--
	--    You **must** initialize your matrix signal with ``'Z'`` to get correct simulation results (iSIM, vSIM,
	--    GHDL/GTKWave), if it's assigned by several concurrent calls of ``assign_row`` or ``assign_col``. Each call drives
	--    all elements of the matrix, so elements assigned by another call are ``'U'`` without this initial value.
	--
	--    Example: ``signal myMatrix : T_SLM(3 downto 0, 7 downto 0) := (others => (others => 'Z'));``
	type    T_SLM               is array(natural range <>, natural range <>) of std_logic;
	-- A matrix of bytes: dimension 1 selects the row, and dimension 2 the byte in the row.
	type    T_SLM_8             is array(natural range <>, natural range <>) of T_SLV_8;
	-- A matrix of 32-bit words: dimension 1 selects the row, and dimension 2 the word in the row.
	type    T_SLM_32            is array(natural range <>, natural range <>) of T_SLV_32;

	-- The lowest bit of slice ``index`` in a flat vector, which is a concatenation of slices with the lengths ``lenvec``.
	--
	-- The slice with the lowest index is in the least significant bits. For example, the lengths ``(8, 4, 2)`` give the
	-- slices ``7 downto 0``, ``11 downto 8`` and ``13 downto 12``. Select a slice by
	-- ``flat(high(lenvec, index) downto low(lenvec, index))``.
	function low (lenvec : positive_vector; index : natural) return natural;
	-- The lowest bit of a slice, as the function above. A slice can be empty (length ``0``).
	function low (lenvec : natural_vector; index : natural) return natural;
	-- The highest bit of a slice in a flat vector; see :vhdl:func:`low(positive_vector, natural)`.
	function high(lenvec : positive_vector; index : natural) return natural;
	-- The highest bit of a slice, as the function above. For an empty slice, it's one less than the lowest bit.
	--
	-- .. attention::
	--
	--    If all slices from the first to this one are empty, the result ``-1`` is an error, as it isn't a ``natural``.
	function high(lenvec : natural_vector; index : natural) return natural;

	-- A vector of ``length`` bits with the value ``const`` and the range ``length - 1 downto 0``.
	function genVector(const : std_logic;        length : natural) return std_logic_vector;
	-- A vector of ``length`` elements with the value ``const`` and the range ``length - 1 downto 0``.
	function genVector(const : std_logic_vector; length : natural) return T_SLVV;

	-- Assign a vector to a complete row of a matrix.
	--
	-- The leftmost bit is assigned to the leftmost column. The vector's length must be the number of columns.
	--
	-- .. attention::
	--
	--    Initialize the matrix signal with ``'Z'``, if it's assigned by several concurrent calls of ``assign_row`` or
	--    ``assign_col``; see :vhdl:type:`T_SLM`.
	procedure assign_row(signal slm : out T_SLM   ; slv : std_logic_vector; constant RowIndex : natural);
	-- Assign a vector of bytes to a complete row of a matrix of bytes.
	procedure assign_row(signal slm : out T_SLM_8 ; slv : T_SLVV_8        ; constant RowIndex : natural);
	-- Assign a vector of 32-bit words to a complete row of a matrix of 32-bit words.
	procedure assign_row(signal slm : out T_SLM_32; slv : T_SLVV_32       ; constant RowIndex : natural);
	-- Assign a short vector to a part of a row. The rightmost bit is assigned to the column ``Position``, and the bits to
	-- its left to the next higher columns. The other columns aren't assigned.
	procedure assign_row(signal slm : out T_SLM; slv : std_logic_vector; constant RowIndex : natural; Position : natural);
	-- Assign a short vector to the columns ``High downto Low`` of a row. The other columns aren't assigned.
	procedure assign_row(
		signal   slm      : out T_SLM;         -- The matrix.
		slv               : std_logic_vector;  -- The ``High - Low + 1`` bits to assign.
		constant RowIndex : natural;           -- The row.
		High              : natural;           -- The highest column, which gets the leftmost bit.
		Low               : natural            -- The lowest column.
	);
	-- Assign bytes to the columns ``High downto Low`` of a row in a matrix of bytes. The other columns aren't assigned.
	procedure assign_row(
		signal   slm      : out T_SLM_8;  -- The matrix.
		slv               : T_SLVV_8;     -- The ``High - Low + 1`` bytes to assign.
		constant RowIndex : natural;      -- The row.
		High              : natural;      -- The highest column, which gets the leftmost byte.
		Low               : natural       -- The lowest column.
	);
	-- Assign a vector to a complete column of a matrix.
	-- The leftmost bit is assigned to the leftmost row index. The vector's length must be the number of rows.
	procedure assign_col(signal slm : out T_SLM   ; slv : std_logic_vector; constant ColIndex : natural);

	-- Get a part of a matrix.
	--
	-- The ranges of the result are ``Height - 1 downto 0`` and ``Width - 1 downto 0``. Its element ``(0, 0)`` is the
	-- element ``(RowIndex, ColIndex)`` of ``slm``.
	function slm_slice(
		slm      : T_SLM;    -- The matrix.
		RowIndex : natural;  -- The lowest row of the part.
		ColIndex : natural;  -- The lowest column of the part.
		Height   : natural;  -- The number of rows.
		Width    : natural   -- The number of columns.
	) return T_SLM;
	-- Get the rows ``High downto Low`` of a matrix with all columns. Both ranges of the result are descending to ``0``.
	function slm_slice_rows(slm : T_SLM; High : natural; Low : natural) return T_SLM;
	-- Get the columns ``High downto Low`` of a matrix with all rows. Both ranges of the result are descending to ``0``.
	function slm_slice_cols(slm : T_SLM; High : natural; Low : natural) return T_SLM;

	-- Invert each element of a matrix. The result has the ranges of ``a``.
	function "not" (a    : t_slm) return t_slm;
	-- Combine two matrices element by element with *and*.
	--
	-- Both matrices must have the same number of rows and columns. The elements are combined by position from left to
	-- right, not by index. The result has the ranges of ``a``.
	function "and" (a, b : t_slm) return t_slm;
	-- Combine two matrices element by element with *or*, by position as for *and*.
	function "or"  (a, b : t_slm) return t_slm;
	-- Combine two matrices element by element with *xor*, by position as for *and*.
	function "xor" (a, b : t_slm) return t_slm;
	-- Combine two matrices element by element with *nand*, by position as for *and*.
	function "nand"(a, b : t_slm) return t_slm;
	-- Combine two matrices element by element with *nor*, by position as for *and*.
	function "nor" (a, b : t_slm) return t_slm;
	-- Combine two matrices element by element with *xnor*, by position as for *and*.
	function "xnor"(a, b : t_slm) return t_slm;

	-- Append the rows of ``slm2`` to the rows of ``slm1``.
	--
	-- The rows of ``slm1`` keep their indices, and the rows of ``slm2`` follow at the higher indices. Both ranges of the
	-- result are descending to ``0``. Both matrices must have the same number of columns, and start at index ``0``.
	function slm_merge_rows(slm1 : T_SLM; slm2 : T_SLM) return T_SLM;
	-- Append the columns of ``slm2`` to the columns of ``slm1``, as :vhdl:func:`slm_merge_rows` does for rows. Both
	-- matrices must have the same number of rows, and start at index ``0``.
	function slm_merge_cols(slm1 : T_SLM; slm2 : T_SLM) return T_SLM;

	-- Get a column of a matrix. The result has the range of the rows.
	function get_col(slm     : T_SLM    ; ColIndex : natural) return std_logic_vector;
	-- Get a row of a matrix. The result has the range of the columns.
	function get_row(slm     : T_SLM    ; RowIndex : natural) return std_logic_vector;
	-- Get a row of a matrix of bytes. The result has the range of the columns.
	function get_row(slm     : T_SLM_8  ; RowIndex : natural) return T_SLVV_8;
	-- Get a row of a matrix of 32-bit words. The result has the range of the columns.
	function get_row(slm     : T_SLM_32 ; RowIndex : natural) return T_SLVV_32;
	-- Get the columns ``Length - 1 downto 0`` of a row.
	function get_row(slm     : T_SLM    ; RowIndex : natural; Length : positive) return std_logic_vector;
	-- Get the columns ``High downto Low`` of a row. The result has the range ``High downto Low``, too.
	function get_row(slm     : T_SLM    ; RowIndex : natural; High : natural; Low : natural) return std_logic_vector;

	-- Get the bit ``RowIndex`` of each element. The result has the range of ``slvv``.
	--
	-- .. attention::
	--
	--    This isn't the element ``slvv(RowIndex)``, but a column of the matrix returned by :vhdl:func:`to_slm(T_SLVV)`.
	function extract_row(slvv : T_SLVV; RowIndex : natural) return std_logic_vector;
	-- Get the bit ``RowIndex`` of each element, as the function above.
	function extract_row(sluv : T_SLUV; RowIndex : natural) return unsigned;
	-- Get the bit ``RowIndex`` of each element, as the function above.
	function extract_row(slsv : T_SLSV; RowIndex : natural) return signed;

	-- Concatenate all elements to a flat vector with a range descending to ``0``.
	--
	-- The element with the lowest index is in the least significant bits, for each direction of the range. For example,
	-- ``(1 => x"A", 0 => x"5")`` is converted to ``x"A5"``. The vector must have at least one element.
	function to_slv(slvv : T_SLVV)                return std_logic_vector;
	-- Concatenate all elements to a flat vector, as the function above.
	function to_slv(sluv : T_SLUV)                return std_logic_vector;
	-- Concatenate all elements to a flat vector, as the function above.
	function to_slv(slsv : T_SLSV)                return std_logic_vector;
	-- Concatenate all elements to a flat vector, as :vhdl:func:`to_slv(T_SLUV)`. The lowest index must be ``0``.
	function to_unsigned(sluv : T_SLUV)           return unsigned;
	-- Concatenate all elements to a flat vector, as :vhdl:func:`to_slv(T_SLSV)`. The lowest index must be ``0``.
	function to_signed(slsv : T_SLSV)             return signed;

	-- Concatenate all rows of a matrix to a flat vector with a range descending to ``0``.
	--
	-- Row ``0`` is in the least significant bits, and column ``0`` is the least significant bit of a row. The lowest index
	-- of the rows and columns must be ``0``.
	function to_slv(slm : T_SLM)                  return std_logic_vector;
	-- Concatenate all rows of a matrix to a flat vector, as :vhdl:func:`to_slv(T_SLM)`.
	function to_unsigned(slm : T_SLM)             return unsigned;
	-- Concatenate all rows of a matrix to a flat vector, as :vhdl:func:`to_slv(T_SLM)`.
	function to_signed(slm : T_SLM)               return signed;

	-- Split a flat vector into elements of ``sub_element_length`` bits.
	--
	-- The least significant bits are element ``0``. The ranges of the vector and of its elements are descending to ``0``.
	-- For example, the value ``x"A5"`` is split into the 4-bit elements ``(1 => x"A", 0 => x"5")``.
	--
	-- .. attention::
	--
	--    The range of ``slv`` must be descending, and its length must be a multiple of ``sub_element_length``. Otherwise,
	--    an assertion of severity ``failure`` is reported. A string literal or a concatenation by ``&`` has an ascending
	--    range: assign it to a constant or signal with a descending range first.
	function to_slvv(slv : std_logic_vector; sub_element_length : natural)      return T_SLVV;
	-- Split a flat vector into elements of 2 bits; see :vhdl:func:`to_slvv(std_logic_vector, natural)`.
	function to_slvv_2(slv : std_logic_vector)    return T_SLVV_2;
	-- Split a flat vector into elements of 4 bits; see :vhdl:func:`to_slvv(std_logic_vector, natural)`.
	function to_slvv_4(slv : std_logic_vector)    return T_SLVV_4;
	-- Split a flat vector into elements of 8 bits; see :vhdl:func:`to_slvv(std_logic_vector, natural)`.
	function to_slvv_8(slv : std_logic_vector)    return T_SLVV_8;
	-- Split a flat vector into elements of 12 bits; see :vhdl:func:`to_slvv(std_logic_vector, natural)`.
	function to_slvv_12(slv : std_logic_vector)   return T_SLVV_12;
	-- Split a flat vector into elements of 16 bits; see :vhdl:func:`to_slvv(std_logic_vector, natural)`.
	function to_slvv_16(slv : std_logic_vector)   return T_SLVV_16;
	-- Split a flat vector into elements of 32 bits; see :vhdl:func:`to_slvv(std_logic_vector, natural)`.
	function to_slvv_32(slv : std_logic_vector)   return T_SLVV_32;
	-- Split a flat vector into elements of 64 bits; see :vhdl:func:`to_slvv(std_logic_vector, natural)`.
	function to_slvv_64(slv : std_logic_vector)   return T_SLVV_64;
	-- Split a flat vector into elements of 128 bits; see :vhdl:func:`to_slvv(std_logic_vector, natural)`.
	function to_slvv_128(slv : std_logic_vector)  return T_SLVV_128;
	-- Split a flat vector into elements of 256 bits; see :vhdl:func:`to_slvv(std_logic_vector, natural)`.
	function to_slvv_256(slv : std_logic_vector)  return T_SLVV_256;
	-- Split a flat vector into elements of 512 bits; see :vhdl:func:`to_slvv(std_logic_vector, natural)`.
	function to_slvv_512(slv : std_logic_vector)  return T_SLVV_512;

	-- Split a flat vector into numbers of ``sub_element_length`` bits, as :vhdl:func:`to_slvv(std_logic_vector, natural)`.
	function to_sluv(us : unsigned; sub_element_length : natural) return T_SLUV;
	-- Split a flat vector into numbers of 2 bits; see :vhdl:func:`to_sluv(unsigned, natural)`.
	function to_sluv_2(us : unsigned)    return T_SLUV_2;
	-- Split a flat vector into numbers of 4 bits; see :vhdl:func:`to_sluv(unsigned, natural)`.
	function to_sluv_4(us : unsigned)    return T_SLUV_4;
	-- Split a flat vector into numbers of 8 bits; see :vhdl:func:`to_sluv(unsigned, natural)`.
	function to_sluv_8(us : unsigned)    return T_SLUV_8;
	-- Split a flat vector into numbers of 12 bits; see :vhdl:func:`to_sluv(unsigned, natural)`.
	function to_sluv_12(us : unsigned)   return T_SLUV_12;
	-- Split a flat vector into numbers of 16 bits; see :vhdl:func:`to_sluv(unsigned, natural)`.
	function to_sluv_16(us : unsigned)   return T_SLUV_16;
	-- Split a flat vector into numbers of 32 bits; see :vhdl:func:`to_sluv(unsigned, natural)`.
	function to_sluv_32(us : unsigned)   return T_SLUV_32;
	-- Split a flat vector into numbers of 64 bits; see :vhdl:func:`to_sluv(unsigned, natural)`.
	function to_sluv_64(us : unsigned)   return T_SLUV_64;
	-- Split a flat vector into numbers of 128 bits; see :vhdl:func:`to_sluv(unsigned, natural)`.
	function to_sluv_128(us : unsigned)  return T_SLUV_128;
	-- Split a flat vector into numbers of 256 bits; see :vhdl:func:`to_sluv(unsigned, natural)`.
	function to_sluv_256(us : unsigned)  return T_SLUV_256;
	-- Split a flat vector into numbers of 512 bits; see :vhdl:func:`to_sluv(unsigned, natural)`.
	function to_sluv_512(us : unsigned)  return T_SLUV_512;

	-- Split a flat vector into numbers of ``sub_element_length`` bits, as :vhdl:func:`to_slvv(std_logic_vector, natural)`.
	function to_slsv(s : signed; sub_element_length : natural) return T_SLSV;
	-- Split a flat vector into numbers of 2 bits; see :vhdl:func:`to_slsv(signed, natural)`.
	function to_slsv_2(s : signed)    return T_SLSV_2;
	-- Split a flat vector into numbers of 4 bits; see :vhdl:func:`to_slsv(signed, natural)`.
	function to_slsv_4(s : signed)    return T_SLSV_4;
	-- Split a flat vector into numbers of 8 bits; see :vhdl:func:`to_slsv(signed, natural)`.
	function to_slsv_8(s : signed)    return T_SLSV_8;
	-- Split a flat vector into numbers of 12 bits; see :vhdl:func:`to_slsv(signed, natural)`.
	function to_slsv_12(s : signed)   return T_SLSV_12;
	-- Split a flat vector into numbers of 16 bits; see :vhdl:func:`to_slsv(signed, natural)`.
	function to_slsv_16(s : signed)   return T_SLSV_16;
	-- Split a flat vector into numbers of 32 bits; see :vhdl:func:`to_slsv(signed, natural)`.
	function to_slsv_32(s : signed)   return T_SLSV_32;
	-- Split a flat vector into numbers of 64 bits; see :vhdl:func:`to_slsv(signed, natural)`.
	function to_slsv_64(s : signed)   return T_SLSV_64;
	-- Split a flat vector into numbers of 128 bits; see :vhdl:func:`to_slsv(signed, natural)`.
	function to_slsv_128(s : signed)  return T_SLSV_128;
	-- Split a flat vector into numbers of 256 bits; see :vhdl:func:`to_slsv(signed, natural)`.
	function to_slsv_256(s : signed)  return T_SLSV_256;
	-- Split a flat vector into numbers of 512 bits; see :vhdl:func:`to_slsv(signed, natural)`.
	function to_slsv_512(s : signed)  return T_SLSV_512;

	-- Convert each row of a matrix to an element of a vector.
	--
	-- Row ``i`` is element ``i``, and the leftmost column is the leftmost bit. The ranges of the vector and its elements
	-- are descending to ``0``. The lowest index of the rows must be ``0``.
	--
	-- The functions for a fixed length of the elements, e.g. :vhdl:func:`to_slvv_8(T_SLM)`, report a message of severity
	-- ``failure``, if the matrix has another number of columns.
	function to_slvv(slm : T_SLM)     return T_SLVV;
	-- Convert each row of a matrix with 2 columns to an element; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slvv_2(slm : T_SLM)   return T_SLVV_2;
	-- Convert each row of a matrix with 4 columns to an element; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slvv_4(slm : T_SLM)   return T_SLVV_4;
	-- Convert each row of a matrix with 8 columns to an element; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slvv_8(slm : T_SLM)   return T_SLVV_8;
	-- Convert each row of a matrix with 12 columns to an element; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slvv_12(slm : T_SLM)  return T_SLVV_12;
	-- Convert each row of a matrix with 16 columns to an element; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slvv_16(slm : T_SLM)  return T_SLVV_16;
	-- Convert each row of a matrix with 32 columns to an element; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slvv_32(slm : T_SLM)  return T_SLVV_32;
	-- Convert each row of a matrix with 64 columns to an element; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slvv_64(slm : T_SLM)  return T_SLVV_64;
	-- Convert each row of a matrix with 128 columns to an element; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slvv_128(slm : T_SLM) return T_SLVV_128;
	-- Convert each row of a matrix with 256 columns to an element; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slvv_256(slm : T_SLM) return T_SLVV_256;
	-- Convert each row of a matrix with 512 columns to an element; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slvv_512(slm : T_SLM) return T_SLVV_512;

	-- Convert each row of a matrix to an unsigned number, as :vhdl:func:`to_slvv(T_SLM)`.
	function to_sluv(slm : T_SLM)     return T_SLUV;
	-- Convert each row of a matrix with 2 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_sluv_2(slm : T_SLM)   return T_SLUV_2;
	-- Convert each row of a matrix with 4 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_sluv_4(slm : T_SLM)   return T_SLUV_4;
	-- Convert each row of a matrix with 8 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_sluv_8(slm : T_SLM)   return T_SLUV_8;
	-- Convert each row of a matrix with 12 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_sluv_12(slm : T_SLM)  return T_SLUV_12;
	-- Convert each row of a matrix with 16 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_sluv_16(slm : T_SLM)  return T_SLUV_16;
	-- Convert each row of a matrix with 32 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_sluv_32(slm : T_SLM)  return T_SLUV_32;
	-- Convert each row of a matrix with 64 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_sluv_64(slm : T_SLM)  return T_SLUV_64;
	-- Convert each row of a matrix with 128 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_sluv_128(slm : T_SLM) return T_SLUV_128;
	-- Convert each row of a matrix with 256 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_sluv_256(slm : T_SLM) return T_SLUV_256;
	-- Convert each row of a matrix with 512 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_sluv_512(slm : T_SLM) return T_SLUV_512;

	-- Convert each row of a matrix to a signed number, as :vhdl:func:`to_slvv(T_SLM)`.
	function to_slsv(slm : T_SLM)     return T_SLSV;
	-- Convert each row of a matrix with 2 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slsv_2(slm : T_SLM)   return T_SLSV_2;
	-- Convert each row of a matrix with 4 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slsv_4(slm : T_SLM)   return T_SLSV_4;
	-- Convert each row of a matrix with 8 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slsv_8(slm : T_SLM)   return T_SLSV_8;
	-- Convert each row of a matrix with 12 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slsv_12(slm : T_SLM)  return T_SLSV_12;
	-- Convert each row of a matrix with 16 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slsv_16(slm : T_SLM)  return T_SLSV_16;
	-- Convert each row of a matrix with 32 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slsv_32(slm : T_SLM)  return T_SLSV_32;
	-- Convert each row of a matrix with 64 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slsv_64(slm : T_SLM)  return T_SLSV_64;
	-- Convert each row of a matrix with 128 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slsv_128(slm : T_SLM) return T_SLSV_128;
	-- Convert each row of a matrix with 256 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slsv_256(slm : T_SLM) return T_SLSV_256;
	-- Convert each row of a matrix with 512 columns to a number; see :vhdl:func:`to_slvv(T_SLM)`.
	function to_slsv_512(slm : T_SLM) return T_SLSV_512;

	-- Convert a flat vector to a matrix of ``ROWS`` rows and ``COLS`` columns.
	--
	-- The element ``(i, j)`` is the bit ``slv(i * COLS + j)``, so row ``0`` is in the least significant bits of a
	-- descending vector. Further bits are ignored. Both ranges of the matrix are descending to ``0``.
	function to_slm(slv  : std_logic_vector; ROWS : positive; COLS : positive) return T_SLM;
	-- Convert a flat vector to a matrix, as the function above.
	function to_slm(us   : unsigned;         ROWS : positive; COLS : positive) return T_SLM;
	-- Convert a flat vector to a matrix, as the function above.
	function to_slm(s    : signed;           ROWS : positive; COLS : positive) return T_SLM;
	-- Convert a vector of vectors to a matrix: element ``i`` is row ``i``. The ranges of vector and elements are kept.
	function to_slm(slvv : T_SLVV)  return T_SLM;
	-- Convert a vector of unsigned numbers to a matrix, as :vhdl:func:`to_slm(T_SLVV)`.
	function to_slm(sluv : T_SLUV)  return T_SLM;
	-- Convert a vector of signed numbers to a matrix, as :vhdl:func:`to_slm(T_SLVV)`.
	function to_slm(slsv : T_SLSV)  return T_SLM;

	-- Change the direction of the range, but keep the order of the elements from left to right.
	--
	-- For example, the range ``2 downto 0`` becomes ``0 to 2``, so element ``2`` becomes element ``0``.
	function dir(slvv : T_SLVV)     return T_SLVV;
	-- Change the direction of the range, as the function above.
	function dir(sluv : T_SLUV)     return T_SLUV;
	-- Change the direction of the range, as the function above.
	function dir(slsv : T_SLSV)     return T_SLSV;

	-- Reverse the order of the elements, but keep the range.
	--
	-- The first element becomes the last one. The elements themselves aren't changed. The lowest index must be ``0``.
	function rev(slvv : T_SLVV)     return T_SLVV;
	-- Reverse the order of the elements, as the function above.
	function rev(sluv : T_SLUV)     return T_SLUV;
	-- Reverse the order of the elements, as the function above.
	function rev(slsv : T_SLSV)     return T_SLSV;

	-- Extend a matrix to ``size`` rows.
	--
	-- The rows of ``slm`` keep their indices, and the other rows are filled with ``'0'``. Both ranges of the result are
	-- descending, and the indices of the columns are kept.
	--
	-- .. attention::
	--
	--    The function can't remove rows: ``size`` must be greater than the highest row index of ``slm``.
	function resize(slm : T_SLM; size : positive) return T_SLM;

	-- Format bytes as hexadecimal numbers from left to right, separated by ``sep``, e.g. ``12:AB:0F``. If ``sep`` is
	-- ``NUL``, there is no separator.
	function to_string(slvv : T_SLVV_8; sep : character := ':') return string;
	-- Format a matrix as binary numbers with one line per row, starting with the lowest row index. The result starts and
	-- ends with a line break.
	--
	-- .. attention::
	--
	--    The number of columns must be a multiple of ``groups``. Otherwise, the last column is missing in each line: the
	--    row ``001101`` is formatted as ``0011 0`` in groups of 4 columns.
	function to_string(
		slm    : T_SLM;            -- The matrix to format.
		groups : positive := 4;    -- The number of columns in a group; groups are separated by a space.
		format : character := 'b'  -- Only ``'b'`` is supported, else the result is ``Format not supported.``
	) return string;

	-- FIXME: genVector: provide also for SLUV, SLSV
	-- FIXME: add binary operators for SLVV, SLUV, SLSV
	-- FIXME: add unary operators
	-- TODO: resize
end package vectors;


package body vectors is
	-- slicing boundary calulations
	-- ==========================================================================
	function low(lenvec : positive_vector; index : natural) return natural is
		variable pos    : natural   := 0;
	begin
		for i in lenvec'low to index - 1 loop
			pos := pos + lenvec(i);
		end loop;
		return pos;
	end function;

	function low(lenvec : natural_vector; index : natural) return natural is
		variable pos    : natural    := 0;
	begin
		for i in lenvec'low to index - 1 loop
			pos := pos + lenvec(i);
		end loop;
		return pos;
	end function;

	function high(lenvec : positive_vector; index : natural) return natural is
		variable pos    : natural   := 0;
	begin
		for i in lenvec'low to index loop
			pos := pos + lenvec(i);
		end loop;
		return pos - 1;
	end function;

	function high(lenvec : natural_vector; index : natural) return natural is
		variable pos    : natural    := 0;
	begin
		for i in lenvec'low to index loop
			pos := pos + lenvec(i);
		end loop;
		return pos - 1;
	end function;

	-- Make vector of constant
	function genVector(const : std_logic;   length : natural) return std_logic_vector is
		constant slv : std_logic_vector(length -1 downto 0) := (others => const);  -- FIXME: use (length - 1 downto 0 => ...) directly in return statement
	begin
		return slv;
	end function;

	-- FIXME: input as std_logic, return an SLVV of that size
	function genVector(const : std_logic_vector; length : natural) return T_SLVV is
		constant slv : T_SLVV(length -1 downto 0)(const'range) := (others => const);  -- FIXME: use (length - 1 downto 0 => ...) directly in return statement
	begin
		return slv;
	end function;

	-- Assign procedures: assign_*
	-- ==========================================================================
	procedure assign_row(signal slm : out T_SLM; slv : std_logic_vector; constant RowIndex : natural) is
		variable temp : std_logic_vector(slm'range(2));
	begin
		temp := slv;
		for i in temp'range loop
			slm(RowIndex, i)  <= temp(i);
		end loop;
	end procedure;

	--todo : test
	procedure assign_row(signal slm : out T_SLM_8; slv : T_SLVV_8; constant RowIndex : natural) is
		variable temp : T_SLVV_8(slm'range(2));
	begin
		temp := slv;
		for i in temp'range loop
			slm(RowIndex, i)  <= temp(i);
		end loop;
	end procedure;

	--todo : test
	procedure assign_row(signal slm : out T_SLM_32; slv : T_SLVV_32; constant RowIndex : natural) is
		variable temp : T_SLVV_32(slm'range(2));
	begin
		temp := slv;
		for i in temp'range loop
			slm(RowIndex, i)  <= temp(i);
		end loop;
	end procedure;

	procedure assign_row(signal slm : out T_SLM; slv : std_logic_vector; constant RowIndex : natural; Position : natural) is
		variable temp : std_logic_vector(Position + slv'length - 1 downto Position);  -- FIXME: check alias usage
	begin
		temp := slv;
		for i in temp'range loop
			slm(RowIndex, i)  <= temp(i);
		end loop;
	end procedure;

	procedure assign_row(signal slm : out T_SLM; slv : std_logic_vector; constant RowIndex : natural; High : natural; Low : natural) is
		variable temp : std_logic_vector(High downto Low);  -- FIXME: check alias usage
	begin
		temp := slv;
		for i in temp'range loop
			slm(RowIndex, i)  <= temp(i);
		end loop;
	end procedure;

	--todo : test
	procedure assign_row(signal slm : out T_SLM_8; slv : T_SLVV_8; constant RowIndex : natural; High : natural; Low : natural) is
		variable temp : T_SLVV_8(High downto Low);  -- FIXME: check alias usage
	begin
		temp := slv;
		for i in temp'range loop
			slm(RowIndex, i)  <= temp(i);
		end loop;
	end procedure;

	procedure assign_col(signal slm : out T_SLM; slv : std_logic_vector; constant ColIndex : natural) is
		variable temp : std_logic_vector(slm'range(1));  -- FIXME: check alias usage
	begin
		temp := slv;
		for i in temp'range loop
			slm(i, ColIndex)  <= temp(i);
		end loop;
	end procedure;

	-- Matrix to matrix conversion: slm_slice*
	-- ==========================================================================
	function slm_slice(slm : T_SLM; RowIndex : natural; ColIndex : natural; Height : natural; Width : natural) return T_SLM is
		variable Result : T_SLM(Height - 1 downto 0, Width - 1 downto 0) := (others => (others => '0'));
	begin
		for i in 0 to Height - 1 loop
			for j in 0 to Width - 1 loop
				Result(i, j)    := slm(RowIndex + i, ColIndex + j);
			end loop;
		end loop;
		return Result;
	end function;

	function slm_slice_rows(slm : T_SLM; High : natural; Low : natural) return T_SLM is
		variable Result : T_SLM(High - Low downto 0, slm'length(2) - 1 downto 0) := (others => (others => '0'));
	begin
		for i in 0 to High - Low loop
			for j in 0 to slm'length(2) - 1 loop
				Result(i, j)    := slm(Low + i, slm'low(2) + j);
			end loop;
		end loop;
		return Result;
	end function;

	function slm_slice_cols(slm : T_SLM; High : natural; Low : natural) return T_SLM is
		variable Result : T_SLM(slm'length(1) - 1 downto 0, High - Low downto 0) := (others => (others => '0'));
	begin
		for i in 0 to slm'length(1) - 1 loop
			for j in 0 to High - Low loop
				Result(i, j)    := slm(slm'low(1) + i, Low + j);
			end loop;
		end loop;
		return Result;
	end function;

	-- Boolean Operators
	function "not"(a : t_slm) return t_slm is
		variable res : t_slm(a'range(1), a'range(2));
	begin
		for i in res'range(1) loop
			for j in res'range(2) loop
				res(i, j) := not a(i, j);
			end loop;
		end loop;
		return  res;
	end function;

	function "and"(a, b : t_slm) return t_slm is
		variable bb  : t_slm(a'range(1), a'range(2));
		variable res : t_slm(a'range(1), a'range(2));
	begin
		bb := b;
		for i in res'range(1) loop
			for j in res'range(2) loop
				res(i, j) := a(i, j) and bb(i, j);
			end loop;
		end loop;
		return  res;
	end function;

	function "or"(a, b : t_slm) return t_slm is
		variable bb  : t_slm(a'range(1), a'range(2));
		variable res : t_slm(a'range(1), a'range(2));
	begin
		bb := b;
		for i in res'range(1) loop
			for j in res'range(2) loop
				res(i, j) := a(i, j) or bb(i, j);
			end loop;
		end loop;
		return  res;
	end function;

	function "xor"(a, b : t_slm) return t_slm is
		variable bb  : t_slm(a'range(1), a'range(2));
		variable res : t_slm(a'range(1), a'range(2));
	begin
		bb := b;
		for i in res'range(1) loop
			for j in res'range(2) loop
				res(i, j) := a(i, j) xor bb(i, j);
			end loop;
		end loop;
		return  res;
	end function;

	function "nand"(a, b : t_slm) return t_slm is
	begin
		return  not(a and b);
	end function;

	function "nor"(a, b : t_slm) return t_slm is
	begin
		return  not(a or b);
	end function;

	function "xnor"(a, b : t_slm) return t_slm is
	begin
		return  not(a xor b);
	end function;

	-- Matrix concatenation: slm_merge_*
	function slm_merge_rows(slm1 : T_SLM; slm2 : T_SLM) return T_SLM is
		constant ROWS     : positive    := slm1'length(1) + slm2'length(1);
		constant COLUMNS  : positive    := slm1'length(2);
		variable slm      : T_SLM(ROWS - 1 downto 0, COLUMNS - 1 downto 0);
	begin
		for i in slm1'range(1) loop
			for j in slm1'range(2) loop
				slm(i, j)   := slm1(i, j);
			end loop;
		end loop;
		for i in slm2'range(1) loop
			for j in slm2'range(2) loop
				slm(slm1'length(1) + i, j)    := slm2(i, j);
			end loop;
		end loop;
		return slm;
	end function;

	function slm_merge_cols(slm1 : T_SLM; slm2 : T_SLM) return T_SLM is
		constant ROWS     : positive    := slm1'length(1);
		constant COLUMNS  : positive    := slm1'length(2) + slm2'length(2);
		variable slm      : T_SLM(ROWS - 1 downto 0, COLUMNS - 1 downto 0);
	begin
		for i in slm1'range(1) loop
			for j in slm1'range(2) loop
				slm(i, j)   := slm1(i, j);
			end loop;
			for j in slm2'range(2) loop
				slm(i, slm1'length(2) + j)    := slm2(i, j);
			end loop;
		end loop;
		return slm;
	end function;


	-- Matrix to vector conversion: get_*
	-- ==========================================================================
	-- get a matrix column
	function get_col(slm : T_SLM; ColIndex : natural) return std_logic_vector is
		variable slv    : std_logic_vector(slm'range(1));
	begin
		for i in slm'range(1) loop
			slv(i)  := slm(i, ColIndex);
		end loop;
		return slv;
	end function;

	-- get a matrix row
	function get_row(slm : T_SLM; RowIndex : natural) return std_logic_vector is
		variable slv : std_logic_vector(slm'range(2));
	begin
		for i in slv'range loop
			slv(i)  := slm(RowIndex, i);
		end loop;
		return slv;
	end function;

	function get_row(slm : T_SLM; RowIndex : natural) return unsigned is
		variable us : unsigned(slm'range(2));
	begin
		for i in us'range loop
			us(i)  := slm(RowIndex, i);
		end loop;
		return us;
	end function;

	function get_row(slm : T_SLM; RowIndex : natural) return signed is
		variable s : signed(slm'range(2));
	begin
		for i in s'range loop
			s(i)  := slm(RowIndex, i);
		end loop;
		return s;
	end function;

	-- TODO: test
	function get_row(slm : T_SLM_8; RowIndex : natural)  return T_SLVV_8 is
		variable slv : T_SLVV_8(slm'range(2));
	begin
		for i in slv'range loop
			slv(i)  := slm(RowIndex, i);
		end loop;
		return slv;
	end function;

	-- TODO: test
	function get_row(slm : T_SLM_32; RowIndex : natural)  return T_SLVV_32 is
		variable slv : T_SLVV_32(slm'range(2));
	begin
		for i in slv'range loop
			slv(i)  := slm(RowIndex, i);
		end loop;
		return slv;
	end function;

	-- get a matrix row of defined length [length - 1 downto 0]
	function get_row(slm : T_SLM; RowIndex : natural; Length : positive) return std_logic_vector is
	begin
		return get_row(slm, RowIndex, (Length - 1), 0);
	end function;

	-- get a sub vector of a matrix row at high:low
	function get_row(slm : T_SLM; RowIndex : natural; High : natural; Low : natural) return std_logic_vector is
		variable slv    : std_logic_vector(High downto Low);
	begin
		for i in slv'range loop
			slv(i)  := slm(RowIndex, i);
		end loop;
		return slv;
	end function;

	-- Vector-vector to vector conversion: extract_*
	-- ==========================================================================
	-- get a vector-vector row
	function extract_row(slvv : T_SLVV; RowIndex : natural) return std_logic_vector is
		variable slv : std_logic_vector(slvv'range);
	begin
		for i in slv'range loop
			slv(i)  := slvv(i)(RowIndex);
		end loop;
		return slv;
	end function;

	function extract_row(sluv : T_SLUV; RowIndex : natural) return unsigned is
		variable us : unsigned(sluv'range);
	begin
		for i in us'range loop
			us(i)  := sluv(i)(RowIndex);
		end loop;
		return us;
	end function;

	function extract_row(slsv : T_SLSV; RowIndex : natural) return signed is
		variable s : signed(slsv'range);
	begin
		for i in s'range loop
			s(i)  := slsv(i)(RowIndex);
		end loop;
		return s;
	end function;

	-- Convert to vector: to_slv
	-- ==========================================================================
	-- convert vector-vector to flatten vector
	function to_slv(slvv : T_SLVV) return std_logic_vector is
		constant first_len  : natural := slvv'length;
		constant second_len : natural := slvv(slvv'left)'length;
		variable slv        : std_logic_vector((first_len * second_len) - 1 downto 0);
	begin
		for i in slvv'range loop
			slv(((i - slvv'low) * second_len) + second_len -1 downto ((i - slvv'low) * second_len)) := slvv(i);
		end loop;
		return slv;
	end function;

	function to_slv(sluv : T_SLUV) return std_logic_vector is
		constant first_len  : natural := sluv'length;
		constant second_len : natural := sluv(sluv'left)'length;
		variable slv        : std_logic_vector((first_len * second_len) - 1 downto 0);
	begin
		for i in sluv'range loop
			slv(((i - sluv'low) * second_len) + second_len -1 downto ((i - sluv'low) * second_len)) := std_logic_vector(sluv(i));
		end loop;
		return slv;
	end function;

	function to_slv(slsv : T_SLSV) return std_logic_vector is
		constant first_len  : natural := slsv'length;
		constant second_len : natural := slsv(slsv'left)'length;
		variable slv        : std_logic_vector((first_len * second_len) - 1 downto 0);
	begin
		for i in slsv'range loop
			slv(((i - slsv'low) * second_len) + second_len -1 downto ((i - slsv'low) * second_len)) := std_logic_vector(slsv(i));
		end loop;
		return slv;
	end function;

	function to_unsigned(sluv : T_SLUV) return unsigned is
		constant first_len  : natural := sluv'length;
		constant second_len : natural := sluv(sluv'left)'length;
		variable us         : unsigned((first_len * second_len) - 1 downto 0);
	begin
		for i in sluv'range loop
			us((i * second_len) + second_len -1 downto (i * second_len))   := sluv(i);
		end loop;
		return us;
	end function;

	function to_signed(slsv : T_SLSV) return signed is
		constant first_len  : natural := slsv'length;
		constant second_len : natural := slsv(slsv'left)'length;
		variable s          : signed((first_len * second_len) - 1 downto 0);
	begin
		for i in slsv'range loop
			s((i * second_len) + second_len -1 downto (i * second_len))   := slsv(i);
		end loop;
		return s;
	end function;

	-- convert matrix to flatten vector
	function to_slv(slm : T_SLM) return std_logic_vector is
		variable slv : std_logic_vector((slm'length(1) * slm'length(2)) - 1 downto 0);
	begin
		for i in slm'range(1) loop
			for j in slm'range(2) loop
				slv((i * slm'length(2)) + j)    := slm(i, j);
			end loop;
		end loop;
		return slv;
	end function;

	function to_unsigned(slm : T_SLM) return unsigned is
		variable us : unsigned((slm'length(1) * slm'length(2)) - 1 downto 0);
	begin
		for i in slm'range(1) loop
			for j in slm'range(2) loop
				us((i * slm'length(2)) + j)    := slm(i, j);
			end loop;
		end loop;
		return us;
	end function;

	function to_signed(slm : T_SLM) return signed is
		variable s : signed((slm'length(1) * slm'length(2)) - 1 downto 0);
	begin
		for i in slm'range(1) loop
			for j in slm'range(2) loop
				s((i * slm'length(2)) + j)    := slm(i, j);
			end loop;
		end loop;
		return s;
	end function;


	-- Convert flat vector to a vector-vector: to_slvv_*
	-- ==========================================================================
	-- create vector-vector from vector
	function to_slvv(slv : std_logic_vector; sub_element_length : natural) return T_SLVV is
		variable Result : T_SLVV((slv'length / sub_element_length) - 1 downto 0)(sub_element_length -1 downto 0);
	begin
		assert ((slv'length mod sub_element_length) = 0) report "to_slvv: width mismatch - slv'length is no multiple of sub_element_length (slv'length=" & INTEGER'image(slv'length) & ")" severity FAILURE;
		assert slv'left >= slv'right report "to_slvv:: slv is not descending: slv'left=" & integer'image(slv'left) & ", slv'right=" & integer'image(slv'right) severity FAILURE;

		for i in Result'range loop
			Result(i) := slv((i * sub_element_length) + sub_element_length -1 +slv'low downto (i * sub_element_length) +slv'low);
		end loop;
		return Result;
	end function;

	function to_sluv(slv : std_logic_vector; sub_element_length : natural) return T_SLUV is
		variable Result : T_SLUV((slv'length / sub_element_length) - 1 downto 0)(sub_element_length -1 downto 0);
	begin
		if ((slv'length mod sub_element_length) /= 0) then  report "to_sluv: width mismatch - slv'length is no multiple of sub_element_length (slv'length=" & INTEGER'image(slv'length) & ")" severity FAILURE; end if;

		for i in Result'range loop
			Result(i) := unsigned(slv((i * sub_element_length) + sub_element_length -1 +slv'low downto (i * sub_element_length) +slv'low));
		end loop;
		return Result;
	end function;

	function to_sluv(us : unsigned; sub_element_length : natural) return T_SLUV is
		variable Result   : T_SLUV((us'length / sub_element_length) - 1 downto 0)(sub_element_length -1 downto 0);
	begin
		if ((us'length mod sub_element_length) /= 0) then  report "to_sluv: width mismatch - us'length is no multiple of sub_element_length (us'length=" & INTEGER'image(us'length) & ")" severity FAILURE; end if;

		for i in Result'range loop
			Result(i) := us((i * sub_element_length) + sub_element_length -1 +us'low downto (i * sub_element_length) +us'low);
		end loop;
		return Result;
	end function;

	function to_slsv(slv : std_logic_vector; sub_element_length : natural) return T_SLSV is
		variable Result   : T_SLSV((slv'length / sub_element_length) - 1 downto 0)(sub_element_length -1 downto 0);
	begin
		if ((slv'length mod sub_element_length) /= 0) then  report "to_slsv: width mismatch - slv'length is no multiple of sub_element_length (slv'length=" & INTEGER'image(slv'length) & ")" severity FAILURE; end if;

		for i in Result'range loop
			Result(i) := signed(slv((i * sub_element_length) + sub_element_length -1 +slv'low downto (i * sub_element_length) +slv'low));
		end loop;
		return Result;
	end function;

	function to_slsv(s : signed; sub_element_length : natural) return T_SLSV is
		variable Result   : T_SLSV((s'length / sub_element_length) - 1 downto 0)(sub_element_length -1 downto 0);
	begin
		if ((s'length mod sub_element_length) /= 0) then  report "to_slsv: width mismatch - s'length is no multiple of sub_element_length (s'length=" & INTEGER'image(s'length) & ")" severity FAILURE; end if;

		for i in Result'range loop
			Result(i) := s((i * sub_element_length) + sub_element_length -1 +s'low downto (i * sub_element_length) +s'low);
		end loop;
		return Result;
	end function;

	-- create vector-vector from vector (2 bit)
	function to_slvv_2(slv : std_logic_vector) return T_SLVV_2 is
	begin
		return to_slvv(slv, 2);
	end function;

	function to_sluv_2(slv : std_logic_vector) return T_SLUV_2 is
	begin
		return to_sluv(slv, 2);
	end function;

	function to_sluv_2(us : unsigned) return T_SLUV_2 is
	begin
		return to_sluv(us, 2);
	end function;

	function to_slsv_2(slv : std_logic_vector) return T_SLSV_2 is
	begin
		return to_slsv(slv, 2);
	end function;

	function to_slsv_2(s : signed) return T_SLSV_2 is
	begin
		return to_slsv(s, 2);
	end function;

	-- create vector-vector from vector (4 bit)
	function to_slvv_4(slv : std_logic_vector) return T_SLVV_4 is
	begin
		return to_slvv(slv, 4);
	end function;

	function to_sluv_4(slv : std_logic_vector) return T_SLUV_4 is
	begin
		return to_sluv(slv, 4);
	end function;

	function to_sluv_4(us : unsigned) return T_SLUV_4 is
	begin
		return to_sluv(us, 4);
	end function;

	function to_slsv_4(slv : std_logic_vector) return T_SLSV_4 is
	begin
		return to_slsv(slv, 4);
	end function;

	function to_slsv_4(s : signed) return T_SLSV_4 is
	begin
		return to_slsv(s, 4);
	end function;

	-- create vector-vector from vector (8 bit)
	function to_slvv_8(slv : std_logic_vector) return T_SLVV_8 is
	begin
		return to_slvv(slv, 8);
	end function;

	function to_sluv_8(slv : std_logic_vector) return T_SLUV_8 is
	begin
		return to_sluv(slv, 8);
	end function;

	function to_sluv_8(us : unsigned) return T_SLUV_8 is
	begin
		return to_sluv(us, 8);
	end function;

	function to_slsv_8(slv : std_logic_vector) return T_SLSV_8 is
	begin
		return to_slsv(slv, 8);
	end function;

	function to_slsv_8(s : signed) return T_SLSV_8 is
	begin
		return to_slsv(s, 8);
	end function;

	-- create vector-vector from vector (12 bit)
	function to_slvv_12(slv : std_logic_vector) return T_SLVV_12 is
	begin
		return to_slvv(slv, 12);
	end function;

	function to_sluv_12(slv : std_logic_vector) return T_SLUV_12 is
	begin
		return to_sluv(slv, 12);
	end function;

	function to_sluv_12(us : unsigned) return T_SLUV_12 is
	begin
		return to_sluv(us, 12);
	end function;

	function to_slsv_12(slv : std_logic_vector) return T_SLSV_12 is
	begin
		return to_slsv(slv, 12);
	end function;

	function to_slsv_12(s : signed) return T_SLSV_12 is
	begin
		return to_slsv(s, 12);
	end function;

	-- create vector-vector from vector (16 bit)
	function to_slvv_16(slv : std_logic_vector) return T_SLVV_16 is
	begin
		return to_slvv(slv, 16);
	end function;

	function to_sluv_16(slv : std_logic_vector) return T_SLUV_16 is
	begin
		return to_sluv(slv, 16);
	end function;

	function to_sluv_16(us : unsigned) return T_SLUV_16 is
	begin
		return to_sluv(us, 16);
	end function;

	function to_slsv_16(slv : std_logic_vector) return T_SLSV_16 is
	begin
		return to_slsv(slv, 16);
	end function;

	function to_slsv_16(s : signed) return T_SLSV_16 is
	begin
		return to_slsv(s, 16);
	end function;

	-- create vector-vector from vector (32 bit)
	function to_slvv_32(slv : std_logic_vector) return T_SLVV_32 is
	begin
		return to_slvv(slv, 32);
	end function;

	function to_sluv_32(slv : std_logic_vector) return T_SLUV_32 is
	begin
		return to_sluv(slv, 32);
	end function;

	function to_sluv_32(us : unsigned) return T_SLUV_32 is
	begin
		return to_sluv(us, 32);
	end function;

	function to_slsv_32(slv : std_logic_vector) return T_SLSV_32 is
	begin
		return to_slsv(slv, 32);
	end function;

	function to_slsv_32(s : signed) return T_SLSV_32 is
	begin
		return to_slsv(s, 32);
	end function;

	-- create vector-vector from vector (64 bit)
	function to_slvv_64(slv : std_logic_vector) return T_SLVV_64 is
	begin
		return to_slvv(slv, 64);
	end function;

	function to_sluv_64(slv : std_logic_vector) return T_SLUV_64 is
	begin
		return to_sluv(slv, 64);
	end function;

	function to_sluv_64(us : unsigned) return T_SLUV_64 is
	begin
		return to_sluv(us, 64);
	end function;

	function to_slsv_64(slv : std_logic_vector) return T_SLSV_64 is
	begin
		return to_slsv(slv, 64);
	end function;

	function to_slsv_64(s : signed) return T_SLSV_64 is
	begin
		return to_slsv(s, 64);
	end function;

	-- create vector-vector from vector (128 bit)
	function to_slvv_128(slv : std_logic_vector) return T_SLVV_128 is
	begin
		return to_slvv(slv, 128);
	end function;

	function to_sluv_128(slv : std_logic_vector) return T_SLUV_128 is
	begin
		return to_sluv(slv, 128);
	end function;

	function to_sluv_128(us : unsigned) return T_SLUV_128 is
	begin
		return to_sluv(us, 128);
	end function;

	function to_slsv_128(slv : std_logic_vector) return T_SLSV_128 is
	begin
		return to_slsv(slv, 128);
	end function;

	function to_slsv_128(s : signed) return T_SLSV_128 is
	begin
		return to_slsv(s, 128);
	end function;

	-- create vector-vector from vector (256 bit)
	function to_slvv_256(slv : std_logic_vector) return T_SLVV_256 is
	begin
		return to_slvv(slv, 256);
	end function;

	function to_sluv_256(slv : std_logic_vector) return T_SLUV_256 is
	begin
		return to_sluv(slv, 256);
	end function;

	function to_sluv_256(us : unsigned) return T_SLUV_256 is
	begin
		return to_sluv(us, 256);
	end function;

	function to_slsv_256(slv : std_logic_vector) return T_SLSV_256 is
	begin
		return to_slsv(slv, 256);
	end function;

	function to_slsv_256(s : signed) return T_SLSV_256 is
	begin
		return to_slsv(s, 256);
	end function;

	-- create vector-vector from vector (512 bit)
	function to_slvv_512(slv : std_logic_vector) return T_SLVV_512 is
	begin
		return to_slvv(slv, 512);
	end function;

	function to_sluv_512(slv : std_logic_vector) return T_SLUV_512 is
	begin
		return to_sluv(slv, 512);
	end function;

	function to_sluv_512(us : unsigned) return T_SLUV_512 is
	begin
		return to_sluv(us, 512);
	end function;

	function to_slsv_512(slv : std_logic_vector) return T_SLSV_512 is
	begin
		return to_slsv(slv, 512);
	end function;

	function to_slsv_512(s : signed) return T_SLSV_512 is
	begin
		return to_slsv(s, 512);
	end function;

	-- Convert matrix to avector-vector: to_slvv_*
	-- ==========================================================================
	-- create vector-vector from matrix
	function to_slvv(slm : T_SLM) return T_SLVV is
		variable Result : T_SLVV(slm'length(1) -1 downto 0)(slm'length(2) -1 downto 0);
	begin
		for i in slm'range(1) loop
			Result(i) := get_row(slm, i);
		end loop;
		return Result;
	end function;

	function to_sluv(slm : T_SLM) return T_SLUV is
		variable Result : T_SLUV(slm'length(1) -1 downto 0)(slm'length(2) -1 downto 0);
	begin
		for i in slm'range(1) loop
			Result(i) := get_row(slm, i);
		end loop;
		return Result;
	end function;

	function to_slsv(slm : T_SLM) return T_SLSV is
		variable Result : T_SLSV(slm'length(1) -1 downto 0)(slm'length(2) -1 downto 0);
	begin
		for i in slm'range(1) loop
			Result(i) := get_row(slm, i);
		end loop;
		return Result;
	end function;

	-- create vector-vector from matrix (2 bit)
	function to_slvv_2(slm : T_SLM) return T_SLVV_2 is
	begin
		-- FIXME: change to assert statement
		if (slm'length(2) /= 2) then  report "to_slvv_2: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slvv(slm);
	end function;

	function to_sluv_2(slm : T_SLM) return T_SLUV_2 is
	begin
		if (slm'length(2) /= 2) then  report "to_sluv_2: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_sluv(slm);
	end function;

	function to_slsv_2(slm : T_SLM) return T_SLSV_2 is
	begin
		if (slm'length(2) /= 2) then  report "to_slsv_2: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slsv(slm);
	end function;

	-- create vector-vector from matrix (4 bit)
	function to_slvv_4(slm : T_SLM) return T_SLVV_4 is
	begin
		if (slm'length(2) /= 4) then  report "to_slvv_4: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slvv(slm);
	end function;

	function to_sluv_4(slm : T_SLM) return T_SLUV_4 is
	begin
		if (slm'length(2) /= 4) then  report "to_sluv_4: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_sluv(slm);
	end function;

	function to_slsv_4(slm : T_SLM) return T_SLSV_4 is
	begin
		if (slm'length(2) /= 4) then  report "to_slsv_4: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slsv(slm);
	end function;

	-- create vector-vector from matrix (8 bit)
	function to_slvv_8(slm : T_SLM) return T_SLVV_8 is
	begin
		if (slm'length(2) /= 8) then  report "to_slvv_8: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slvv(slm);
	end function;

	function to_sluv_8(slm : T_SLM) return T_SLUV_8 is
	begin
		if (slm'length(2) /= 8) then  report "to_sluv_8: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_sluv(slm);
	end function;

	function to_slsv_8(slm : T_SLM) return T_SLSV_8 is
	begin
		if (slm'length(2) /= 8) then  report "to_slsv_8: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slsv(slm);
	end function;

	-- create vector-vector from matrix (12 bit)
	function to_slvv_12(slm : T_SLM) return T_SLVV_12 is
	begin
		if (slm'length(2) /= 12) then  report "to_slvv_12: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slvv(slm);
	end function;

	function to_sluv_12(slm : T_SLM) return T_SLUV_12 is
	begin
		if (slm'length(2) /= 12) then  report "to_sluv_12: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_sluv(slm);
	end function;

	function to_slsv_12(slm : T_SLM) return T_SLSV_12 is
	begin
		if (slm'length(2) /= 12) then  report "to_slsv_12: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slsv(slm);
	end function;

	-- create vector-vector from matrix (16 bit)
	function to_slvv_16(slm : T_SLM) return T_SLVV_16 is
	begin
		if (slm'length(2) /= 16) then  report "to_slvv_16: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slvv(slm);
	end function;

	function to_sluv_16(slm : T_SLM) return T_SLUV_16 is
	begin
		if (slm'length(2) /= 16) then  report "to_sluv_16: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_sluv(slm);
	end function;

	function to_slsv_16(slm : T_SLM) return T_SLSV_16 is
	begin
		if (slm'length(2) /= 16) then  report "to_slsv_16: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slsv(slm);
	end function;

	-- create vector-vector from matrix (32 bit)
	function to_slvv_32(slm : T_SLM) return T_SLVV_32 is
	begin
		if (slm'length(2) /= 32) then  report "to_slvv_32: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slvv(slm);
	end function;

	function to_sluv_32(slm : T_SLM) return T_SLUV_32 is
	begin
		if (slm'length(2) /= 32) then  report "to_sluv_32: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_sluv(slm);
	end function;

	function to_slsv_32(slm : T_SLM) return T_SLSV_32 is
	begin
		if (slm'length(2) /= 32) then  report "to_slsv_32: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slsv(slm);
	end function;

	-- create vector-vector from matrix (64 bit)
	function to_slvv_64(slm : T_SLM) return T_SLVV_64 is
	begin
		if (slm'length(2) /= 64) then  report "to_slvv_64: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slvv(slm);
	end function;

	function to_sluv_64(slm : T_SLM) return T_SLUV_64 is
	begin
		if (slm'length(2) /= 64) then  report "to_sluv_64: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_sluv(slm);
	end function;

	function to_slsv_64(slm : T_SLM) return T_SLSV_64 is
	begin
		if (slm'length(2) /= 64) then  report "to_slsv_64: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slsv(slm);
	end function;

	-- create vector-vector from matrix (128 bit)
	function to_slvv_128(slm : T_SLM) return T_SLVV_128 is
	begin
		if (slm'length(2) /= 128) then  report "to_slvv_128: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slvv(slm);
	end function;

	function to_sluv_128(slm : T_SLM) return T_SLUV_128 is
	begin
		if (slm'length(2) /= 128) then  report "to_sluv_128: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_sluv(slm);
	end function;

	function to_slsv_128(slm : T_SLM) return T_SLSV_128 is
	begin
		if (slm'length(2) /= 128) then  report "to_slsv_128: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slsv(slm);
	end function;

	-- create vector-vector from matrix (256 bit)
	function to_slvv_256(slm : T_SLM) return T_SLVV_256 is
	begin
		if (slm'length(2) /= 256) then  report "to_slvv_256: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slvv(slm);
	end function;

	function to_sluv_256(slm : T_SLM) return T_SLUV_256 is
	begin
		if (slm'length(2) /= 256) then  report "to_sluv_256: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_sluv(slm);
	end function;

	function to_slsv_256(slm : T_SLM) return T_SLSV_256 is
	begin
		if (slm'length(2) /= 256) then  report "to_slsv_256: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slsv(slm);
	end function;

	-- create vector-vector from matrix (512 bit)
	function to_slvv_512(slm : T_SLM) return T_SLVV_512 is
	begin
		if (slm'length(2) /= 512) then  report "to_slvv_512: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slvv(slm);
	end function;

	function to_sluv_512(slm : T_SLM) return T_SLUV_512 is
	begin
		if (slm'length(2) /= 512) then  report "to_sluv_512: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_sluv(slm);
	end function;

	function to_slsv_512(slm : T_SLM) return T_SLSV_512 is
	begin
		if (slm'length(2) /= 512) then  report "to_slsv_512: type mismatch - slm'length(2)=" & integer'image(slm'length(2)) severity FAILURE; end if;
		return to_slsv(slm);
	end function;

	-- Convert vector-vector to matrix: to_slm
	-- ==========================================================================
	-- create matrix from vector
	function to_slm(slv : std_logic_vector; ROWS : positive; COLS : positive) return T_SLM is
		variable slm : T_SLM(ROWS - 1 downto 0, COLS - 1 downto 0);
	begin
		for i in 0 to ROWS - 1 loop
			for j in 0 to COLS - 1 loop
				slm(i, j) := slv((i * COLS) + j);
			end loop;
		end loop;
		return slm;
	end function;

	function to_slm(us : unsigned; ROWS : positive; COLS : positive) return T_SLM is
		variable slm : T_SLM(ROWS - 1 downto 0, COLS - 1 downto 0);
	begin
		for i in 0 to ROWS - 1 loop
			for j in 0 to COLS - 1 loop
				slm(i, j) := us((i * COLS) + j);
			end loop;
		end loop;
		return slm;
	end function;

	function to_slm(s : signed; ROWS : positive; COLS : positive) return T_SLM is
		variable slm : T_SLM(ROWS - 1 downto 0, COLS - 1 downto 0);
	begin
		for i in 0 to ROWS - 1 loop
			for j in 0 to COLS - 1 loop
				slm(i, j) := s((i * COLS) + j);
			end loop;
		end loop;
		return slm;
	end function;

	-- create matrix from vector-vector
	function to_slm(slvv : T_SLVV) return T_SLM is
		variable slm : T_SLM(slvv'range, slvv(slvv'left)'range);
	begin
		for i in slvv'range loop
			for j in slvv(slvv'left)'range loop
				slm(i, j) := slvv(i)(j);
			end loop;
		end loop;
		return slm;
	end function;

	function to_slm(sluv : T_SLUV) return T_SLM is
		variable slm : T_SLM(sluv'range, sluv(sluv'left)'range);
	begin
		for i in sluv'range loop
			for j in sluv(sluv'left)'range loop
				slm(i, j) := sluv(i)(j);
			end loop;
		end loop;
		return slm;
	end function;

	function to_slm(slsv : T_SLSV) return T_SLM is
		variable slm  : T_SLM(slsv'range, slsv(slsv'left)'range);
	begin
		for i in slsv'range loop
			for j in slsv(slsv'left)'range loop
				slm(i, j) := slsv(i)(j);
			end loop;
		end loop;
		return slm;
	end function;

	-- Change vector direction
	-- ==========================================================================
	function dir(slvv : T_SLVV) return T_SLVV is
		variable Result : T_SLVV(slvv'reverse_range)(slvv(slvv'low)'range);
	begin
		Result := slvv;
		return Result;
	end function;

	function dir(sluv : T_SLUV) return T_SLUV is
		variable Result : T_SLUV(sluv'reverse_range)(sluv(sluv'low)'range);
	begin
		Result := sluv;
		return Result;
	end function;

	function dir(slsv : T_SLSV) return T_SLSV is
		variable Result : T_SLSV(slsv'reverse_range)(slsv(slsv'low)'range);
	begin
		Result := slsv;
		return Result;
	end function;

	-- Reverse vector elements
	function rev(slvv : T_SLVV) return T_SLVV is
		variable Result : T_SLVV(slvv'range)(slvv(slvv'low)'range);
	begin
		for i in slvv'low to slvv'high loop
			Result(slvv'high - i) := slvv(i);
		end loop;
		return Result;
	end function;

	function rev(sluv : T_SLUV) return T_SLUV is
		variable Result : T_SLUV(sluv'range)(sluv(sluv'low)'range);
	begin
		for i in sluv'low to sluv'high loop
			Result(sluv'high - i) := sluv(i);
		end loop;
		return Result;
	end function;

	function rev(slsv : T_SLSV) return T_SLSV is
		variable Result : T_SLSV(slsv'range)(slsv(slsv'low)'range);
	begin
		for i in slsv'low to slsv'high loop
			Result(slsv'high - i) := slsv(i);
		end loop;
		return Result;
	end function;

	-- Resize functions
	-- ==========================================================================
	-- Resizes the vector to the specified length. Input vectors larger than the specified size are truncated from the left side. Smaller input
	-- vectors are extended on the left by the provided fill value (default: '0'). Use the resize functions of the numeric_std package for
	-- value-preserving resizes of the signed and unsigned data types.
	function resize(slm : T_SLM; size : positive) return T_SLM is
		variable Result : T_SLM(size - 1 downto 0, slm'high(2) downto slm'low(2))   := (others => (others => '0'));         -- WORKAROUND: Xilinx iSIM work-around, because 'range(2) evaluates to 'range(1); see work-around notes at T_SLM type declaration
	begin
		for i in slm'range(1) loop
			for j in slm'high(2) downto slm'low(2) loop         -- WORKAROUND: Xilinx iSIM work-around, because 'range(2) evaluates to 'range(1); see work-around notes at T_SLM type declaration
				Result(i, j)  := slm(i, j);
			end loop;
		end loop;
		return Result;
	end function;

	function to_string(slvv : T_SLVV_8; sep : character := ':') return string is
		constant hex_len : positive             := ite((sep = NUL), (slvv'length * 2), (slvv'length * 3) - 1);
		variable Result  : string(1 to hex_len) := (others => sep);
		variable pos     : positive             := 1;
	begin
		for i in slvv'range loop
			Result(pos to pos + 1)  := to_string(slvv(i), 'h');
			pos                     := pos + ite((sep = NUL), 2, 3);
		end loop;
		return Result;
	end function;

	function to_string_bin(slm : T_SLM; groups : positive := 4; format : character := 'h') return string is
		constant PerLineOverheader  : positive  := div_ceil(slm'length(2), groups);
		variable Result             : string(1 to (slm'length(1) * (slm'length(2) + PerLineOverheader)) + 10);
		variable Writer             : positive;
		variable GroupCounter       : natural;
	begin
		Result        := (others => NUL);
		Result(1)     := LF;
		Writer        := 2;
		GroupCounter  := 0;
		for i in slm'low(1) to slm'high(1) loop
			for j in slm'range(2) loop
				Result(Writer)    := to_char(slm(i, j));
				Writer            := Writer + 1;
				GroupCounter      := GroupCounter + 1;
				if GroupCounter = groups then
					Result(Writer)  := ' ';
					Writer          := Writer + 1;
					GroupCounter    := 0;
				end if;
			end loop;
			Result(Writer - 1)  := LF;
			GroupCounter        := 0;
		end loop;
		return str_trim(Result);
	end function;

	function to_string(slm : T_SLM; groups : positive := 4; format : character := 'b') return string is
	begin
		if (format = 'b') then
			return to_string_bin(slm, groups);
		else
			return "Format not supported.";
		end if;
	end function;
end package body;
