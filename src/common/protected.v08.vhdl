-- =============================================================================
-- Authors:          Patrick Lehmann
--
-- License:
-- =============================================================================
-- Copyright 2007-2016 Technische Universitaet Dresden - Germany,
--                      Chair of VLSI-Design, Diagnostics and Architecture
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


-- Protected types, which store a value of type ``boolean``, ``integer``, ``natural``, ``positive`` or ``real`` in a
-- shared variable.
--
-- They are used in simulation only, e.g. to count events of several processes. Each type has the methods ``Set``,
-- ``Get`` and ``Clear``. The types for numbers, e.g. :vhdl:type:`P_INTEGER`, also have the methods ``Add`` and ``Sub``.
-- :vhdl:type:`P_BOOLEAN` has the method ``Toggle``.
package ProtectedTypes is
	-- A ``boolean`` value. The initial value is ``false``.
	type P_BOOLEAN is protected
		-- Set the value to ``false``.
		procedure Clear;
		-- Set the value to ``Value``, or to ``true``, if no value is given.
		procedure Set(Value : boolean := TRUE);
		-- The stored value.
		impure function Get return boolean;
		-- Invert the value, and return the new value.
		impure function Toggle return boolean;
	end protected;

	-- An ``integer`` value. The initial value is ``0``.
	type P_INTEGER is protected
		-- Set the value to ``0``.
		procedure Clear;
		-- Set the value to ``Value``.
		procedure Set(Value : integer);
		-- The stored value.
		impure function Get return integer;
		-- Add ``Value`` to the stored value.
		procedure Add(Value : integer);
		-- Add ``Value`` to the stored value, and return the new value.
		impure function Add(Value : integer) return integer;
		-- Subtract ``Value`` from the stored value.
		procedure Sub(Value : integer);
		-- Subtract ``Value`` from the stored value, and return the new value.
		impure function Sub(Value : integer) return integer;

		-- TODO: Mult, Div, Pow, Mod, Rem
	end protected;

	-- A ``natural`` value. The initial value is ``0``.
	type P_NATURAL is protected
		-- Set the value to ``0``.
		procedure Clear;
		-- Set the value to ``Value``.
		procedure Set(Value : natural);
		-- The stored value.
		impure function Get return natural;
		-- Add ``Value`` to the stored value.
		procedure Add(Value : natural);
		-- Add ``Value`` to the stored value, and return the new value.
		impure function Add(Value : natural) return natural;
		-- Subtract ``Value`` from the stored value. A result less than ``0`` aborts the simulation.
		procedure Sub(Value : natural);
		-- Subtract ``Value`` from the stored value, and return the new value. A result less than ``0`` aborts the
		-- simulation.
		impure function Sub(Value : natural) return natural;

		-- TODO: Mult, Div, Pow, Mod, Rem
	end protected;

	-- A ``positive`` value. The initial value is ``1``.
	type P_POSITIVE is protected
		-- Set the value to ``1``.
		procedure Clear;
		-- Set the value to ``Value``.
		procedure Set(Value : positive);
		-- The stored value.
		impure function Get return positive;
		-- Add ``Value`` to the stored value.
		procedure Add(Value : positive);
		-- Add ``Value`` to the stored value, and return the new value.
		impure function Add(Value : positive) return positive;
		-- Subtract ``Value`` from the stored value. A result less than ``1`` aborts the simulation.
		procedure Sub(Value : positive);
		-- Subtract ``Value`` from the stored value, and return the new value. A result less than ``1`` aborts the
		-- simulation.
		impure function Sub(Value : positive) return positive;

		-- TODO: Mult, Div, Pow, Mod, Rem
	end protected;

	-- A ``real`` value. The initial value is ``0.0``.
	type P_REAL is protected
		-- Set the value to ``0.0``.
		procedure Clear;
		-- Set the value to ``Value``.
		procedure Set(Value : REAL);
		-- The stored value.
		impure function Get return REAL;
		-- Add ``Value`` to the stored value.
		procedure Add(Value : REAL);
		-- Add ``Value`` to the stored value, and return the new value.
		impure function Add(Value : REAL) return REAL;
		-- Subtract ``Value`` from the stored value.
		procedure Sub(Value : REAL);
		-- Subtract ``Value`` from the stored value, and return the new value.
		impure function Sub(Value : REAL) return REAL;

		-- TODO: Round, Mult, Div, Pow, Mod
	end protected;
end package;


package body ProtectedTypes is
	-- protected BOOLEAN implementation
	-- ===========================================================================
	type P_BOOLEAN is protected body
		variable InnerValue    : boolean    := FALSE;

		procedure Clear is
		begin
			InnerValue  := FALSE;
		end procedure;

		procedure Set(Value : boolean := TRUE) is
		begin
			InnerValue  := Value;
		end procedure;

		impure function Get return boolean is
		begin
			return InnerValue;
		end function;

		impure function Toggle return boolean is
		begin
			InnerValue  := not InnerValue;
			return InnerValue;
		end function;
	end protected body;

	-- protected INTEGER implementation
	-- ===========================================================================
	type P_INTEGER is protected body
		variable InnerValue    : integer    := 0;

		procedure Clear is
		begin
			InnerValue  := 0;
		end procedure;

		procedure Set(Value : integer) is
		begin
			InnerValue  := Value;
		end procedure;

		impure function Get return integer is
		begin
			return InnerValue;
		end function;

		procedure Add(Value : integer) is
		begin
			InnerValue  := InnerValue + Value;
		end procedure;

		impure function Add(Value : integer) return integer is
		begin
			Add(Value);
			return InnerValue;
		end function;

		procedure Sub(Value : integer) is
		begin
			InnerValue  := InnerValue - Value;
		end procedure;

		impure function Sub(Value : integer) return integer is
		begin
			Sub(Value);
			return InnerValue;
		end function;
	end protected body;

	-- protected NATURAL implementation
	-- ===========================================================================
	type P_NATURAL is protected body
		variable InnerValue    : natural    := 0;

		procedure Clear is
		begin
			InnerValue  := 0;
		end procedure;

		procedure Set(Value : natural) is
		begin
			InnerValue  := Value;
		end procedure;

		impure function Get return natural is
		begin
			return InnerValue;
		end function;

		procedure Add(Value : natural) is
		begin
			InnerValue  := InnerValue + Value;
		end procedure;

		impure function Add(Value : natural) return natural is
		begin
			Add(Value);
			return InnerValue;
		end function;

		procedure Sub(Value : natural) is
		begin
			InnerValue  := InnerValue - Value;
		end procedure;

		impure function Sub(Value : natural) return natural is
		begin
			Sub(Value);
			return InnerValue;
		end function;
	end protected body;

	-- protected POSITIVE implementation
	-- ===========================================================================
	type P_POSITIVE is protected body
		variable InnerValue    : positive    := 1;

		procedure Clear is
		begin
			InnerValue  := 1;
		end procedure;

		procedure Set(Value : positive) is
		begin
			InnerValue  := Value;
		end procedure;

		impure function Get return positive is
		begin
			return InnerValue;
		end function;

		procedure Add(Value : positive) is
		begin
			InnerValue  := InnerValue + Value;
		end procedure;

		impure function Add(Value : positive) return positive is
		begin
			Add(Value);
			return InnerValue;
		end function;

		procedure Sub(Value : positive) is
		begin
			InnerValue  := InnerValue - Value;
		end procedure;

		impure function Sub(Value : positive) return positive is
		begin
			Sub(Value);
			return InnerValue;
		end function;
	end protected body;

	-- protected REAL implementation
	-- ===========================================================================
	type P_REAL is protected body
		variable InnerValue    : REAL    := 0.0;

		procedure Clear is
		begin
			InnerValue  := 0.0;
		end procedure;

		procedure Set(Value : REAL) is
		begin
			InnerValue  := Value;
		end procedure;

		impure function Get return REAL is
		begin
			return InnerValue;
		end function;

		procedure Add(Value : REAL) is
		begin
			InnerValue  := InnerValue + Value;
		end procedure;

		impure function Add(Value : REAL) return REAL is
		begin
			Add(Value);
			return InnerValue;
		end function;

		procedure Sub(Value : REAL) is
		begin
			InnerValue  := InnerValue - Value;
		end procedure;

		impure function Sub(Value : REAL) return REAL is
		begin
			Sub(Value);
			return InnerValue;
		end function;
	end protected body;
end package body;
