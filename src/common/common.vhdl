-- =============================================================================
-- Authors:         Patrick Lehmann
--
-- License:
-- =============================================================================
-- Copyright 2024-2026 The PoC-Library Authors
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

-- The common packages of PoC in a single context. Most IP cores use some of these packages.
--
-- With the context, a design unit does not need a use clause for each package:
--
-- .. code-block:: VHDL
--
--    library PoC;
--    context PoC.common;
--
-- The package :vhdl:pack:`ProtectedTypes` isn't part of the context.
context common is
	library PoC ;
	use     PoC.config.all;
	use     PoC.components.all;
	use     PoC.math.all;
	use     PoC.physical.all;
	use     PoC.strings.all;
	use     PoC.utils.all;
	use     PoC.vectors.all;
end context;
