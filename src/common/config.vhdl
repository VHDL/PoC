-- =============================================================================
-- Authors:         Thomas B. Preusser
--                  Martin Zabel
--                  Patrick Lehmann
--                  Stefan Unrein
--
-- License:
-- =============================================================================
-- Copyright 2025-2026 The PoC-Library Authors
-- Copyright 2007-2016 Technische Universitaet Dresden - Germany,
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


-- PoC's descriptions of known boards, which are evaluated by the functions of package :vhdl:pack:`config`.
--
-- This package is private: only package :vhdl:pack:`config` uses it.
--
-- * Strings of fixed size for names and settings, e.g. ``T_BOARD_CONFIG_STRING``. An unused character is ``NUL``.
-- * Records describing a board (``T_BOARD_INFO``), its UART and its Ethernet interfaces.
-- * The list of all known boards: ``C_BOARD_INFO_LIST``. To add a board, add it to this list in the package body.
package config_private is
	subtype T_BOARD_STRING        is string(1 to 16);  -- A name of a board.
	subtype T_BOARD_CONFIG_STRING is string(1 to 64);  -- A setting of a board, e.g. its name or its baud rate.
	subtype T_DEVICE_STRING       is string(1 to 32);  -- A name of a device.

	-- The description of a board's UART (RS-232) interface.
	type T_BOARD_UART_DESC is record
		IsDTE           : boolean;                -- ``true`` for a data terminal equipment (DTE), e.g. a PC or a printer.
		FlowControl     : T_BOARD_CONFIG_STRING;  -- ``NONE``, ``SW``, ``HW_CTS_RTS`` or ``HW_RTR_RTS``.
		BaudRate        : T_BOARD_CONFIG_STRING;  -- The baud rate, e.g. ``115.2 kBd``.
		BaudRate_Max    : T_BOARD_CONFIG_STRING;  -- The maximum supported baud rate.
	end record;

	-- The description of one Ethernet interface of a board.
	type T_BOARD_ETHERNET_DESC is record
		IPStyle                 : T_BOARD_CONFIG_STRING;         -- The kind of the Ethernet IP core: ``SOFT`` or ``HARD``.
		RS_DataInterface        : T_BOARD_CONFIG_STRING;         -- The reconciliation sublayer's interface, e.g. ``GMII``.
		PHY_Device              : T_BOARD_CONFIG_STRING;         -- The name of the PHY, e.g. ``MARVEL_88E1111``.
		PHY_DeviceAddress       : std_logic_vector(7 downto 0);  -- The address of the PHY at its management interface.
		PHY_DataInterface       : T_BOARD_CONFIG_STRING;         -- The PHY's data interface, e.g. ``RGMII``.
		PHY_ManagementInterface : T_BOARD_CONFIG_STRING;         -- The PHY's management interface, e.g. ``MDIO``.
	end record;

	subtype T_BOARD_ETHERNET_DESC_INDEX   is natural range 0 to 7;  -- An index of an Ethernet interface.
	-- A vector of descriptions of Ethernet interfaces.
	type    T_BOARD_ETHERNET_DESC_VECTOR  is array(natural range <>) of T_BOARD_ETHERNET_DESC;

	-- The description of a board.
	type T_BOARD_INFO is record
		BoardName     : T_BOARD_CONFIG_STRING;                                      -- The name of the board.
		FPGADevice    : T_BOARD_CONFIG_STRING;                                      -- The name of the board's device.
		UART          : T_BOARD_UART_DESC;                                          -- The UART interface.
		Ethernet      : T_BOARD_ETHERNET_DESC_VECTOR(T_BOARD_ETHERNET_DESC_INDEX);  -- The Ethernet interfaces.
		EthernetCount : T_BOARD_ETHERNET_DESC_INDEX;                                -- The number of Ethernet interfaces.
	end record;

	-- A vector of descriptions of boards.
	type T_BOARD_INFO_VECTOR  is array (natural range <>) of T_BOARD_INFO;

	constant C_BOARD_STRING_EMPTY         : T_BOARD_STRING;         -- No board: use the board of the project.
	constant C_BOARD_CONFIG_STRING_EMPTY  : T_BOARD_CONFIG_STRING;  -- An empty setting.
	constant C_DEVICE_STRING_EMPTY        : T_DEVICE_STRING;        -- No device: use the device of the project.
	constant C_BOARD_INFO_LIST            : T_BOARD_INFO_VECTOR;    -- The descriptions of all known boards.

	-- The string ``str`` with a size of 64 characters: a longer string is cut, a shorter one is filled with ``NUL``.
	-- The index range of ``str`` must begin at ``1``.
	function conf(str : string) return T_BOARD_CONFIG_STRING;
end package;


package body config_private is
	constant C_BOARD_STRING_EMPTY         : T_BOARD_STRING        := (others => NUL);
	constant C_BOARD_CONFIG_STRING_EMPTY  : T_BOARD_CONFIG_STRING := (others => NUL);
	constant C_DEVICE_STRING_EMPTY        : T_DEVICE_STRING       := (others => NUL);

	function conf(str : string) return T_BOARD_CONFIG_STRING is
		constant ConstNUL    : string(1 to 1)        := (others => NUL);
		variable Result      : string(1 to T_BOARD_CONFIG_STRING'length);
	begin
		Result := (others => NUL);
		if (str'length > 0) then
			Result(1 to bound(T_BOARD_CONFIG_STRING'length, 1, str'length)) := ite((str'length > 0), str(1 to imin(T_BOARD_CONFIG_STRING'length, str'length)), ConstNUL);
		end if;
		return Result;
	end function;

	constant C_BOARD_ETHERNET_DESC_EMPTY  : T_BOARD_ETHERNET_DESC := (
		IPStyle                 => C_BOARD_CONFIG_STRING_EMPTY,
		RS_DataInterface        => C_BOARD_CONFIG_STRING_EMPTY,
		PHY_Device              => C_BOARD_CONFIG_STRING_EMPTY,
		PHY_DeviceAddress       => x"00",
		PHY_DataInterface       => C_BOARD_CONFIG_STRING_EMPTY,
		PHY_ManagementInterface => C_BOARD_CONFIG_STRING_EMPTY
	);

	-- predefined UART descriptions
	function brd_CreateUART(IsDTE : boolean; FlowControl : string; BaudRate : string; BaudRate_Max : string := "") return T_BOARD_UART_DESC is
		variable Result     : T_BOARD_UART_DESC;
	begin
		Result.IsDTE        := IsDTE;
		Result.FlowControl  := conf(FlowControl);
		Result.BaudRate     := conf(BaudRate);
		Result.BaudRate_Max := ite((BaudRate_Max = ""), conf(BaudRate), conf(BaudRate_Max));
		return Result;
	end function;

	--                                        IsDTE    FlowControl      BaudRate
	constant C_BOARD_UART_EMPTY             : T_BOARD_UART_DESC  := brd_CreateUART(TRUE,   "NONE",        "0 Bd");
	constant C_BOARD_UART_DTE_115200_NONE   : T_BOARD_UART_DESC  := brd_CreateUART(TRUE,   "NONE",        "115.2 kBd");
	constant C_BOARD_UART_DCE_115200_NONE   : T_BOARD_UART_DESC  := brd_CreateUART(FALSE,  "NONE",        "115.2 kBd");
	constant C_BOARD_UART_DCE_115200_HWCTS  : T_BOARD_UART_DESC  := brd_CreateUART(FALSE,  "HW_CTS_RTS",  "115.2 kBd");
	constant C_BOARD_UART_DCE_460800_NONE   : T_BOARD_UART_DESC  := brd_CreateUART(FALSE,  "NONE",        "460.8 kBd");
	constant C_BOARD_UART_DTE_921600_NONE   : T_BOARD_UART_DESC  := brd_CreateUART(FALSE,  "NONE",        "921.6 kBd");

	function brd_CreateEthernet(IPStyle : string; RS_DataInt : string; PHY_Device : string; PHY_DevAddress : std_logic_vector(7 downto 0); PHY_DataInt : string; PHY_MgntInt : string) return T_BOARD_ETHERNET_DESC is
		variable Result : T_BOARD_ETHERNET_DESC;
	begin
		Result.IPStyle                  := conf(IPStyle);
		Result.RS_DataInterface         := conf(RS_DataInt);
		Result.PHY_Device               := conf(PHY_Device);
		Result.PHY_DeviceAddress        := PHY_DevAddress;
		Result.PHY_DataInterface        := conf(PHY_DataInt);
		Result.PHY_ManagementInterface  := conf(PHY_MgntInt);
		return Result;
	end function;

	constant C_BOARD_ETH_EMPTY                    : T_BOARD_ETHERNET_DESC := brd_CreateEthernet("",     "",     "",               x"00", "",      "");
	constant C_BOARD_ETH_SOFT_GMII_88E1111        : T_BOARD_ETHERNET_DESC := brd_CreateEthernet("SOFT", "GMII", "MARVEL_88E1111", x"07", "GMII",  "MDIO");
	constant C_BOARD_ETH_HARD_GMII_88E1111        : T_BOARD_ETHERNET_DESC := brd_CreateEthernet("HARD", "GMII", "MARVEL_88E1111", x"07", "GMII",  "MDIO");
	constant C_BOARD_ETH_SOFT_SGMII_88E1111_IIC   : T_BOARD_ETHERNET_DESC := brd_CreateEthernet("SOFT", "GMII", "MARVEL_88E1111", x"07", "SGMII", "MDIO_OVER_IIC");
	constant C_BOARD_ETH_SOFT_SGMII_88E1111_MDIO  : T_BOARD_ETHERNET_DESC := brd_CreateEthernet("SOFT", "GMII", "MARVEL_88E1111", x"07", "SGMII", "MDIO");

	constant C_BOARD_ETH_SOFT_MII_LAN8720A        : T_BOARD_ETHERNET_DESC := brd_CreateEthernet("SOFT", "MII",  "SMSC_LAN8720A",  x"01", "MII",   "MDIO");
	constant C_BOARD_ETH_SOFT_MII_DP83848J        : T_BOARD_ETHERNET_DESC := brd_CreateEthernet("SOFT", "MII",  "TI_DP83848J",    x"01", "MII",   "MDIO");
	constant C_BOARD_ETH_SOFT_RGMII_RTL8211E_VL   : T_BOARD_ETHERNET_DESC := brd_CreateEthernet("SOFT", "MII",  "RTL8211E-VL",    x"01", "RGMII", "MDIO");

	constant C_BOARD_ETH_NONE : T_BOARD_ETHERNET_DESC_VECTOR(T_BOARD_ETHERNET_DESC_INDEX)  := (others => C_BOARD_ETH_EMPTY);


	-- Board Descriptions
	-- ===========================================================================
	constant C_BOARD_INFO_LIST   : T_BOARD_INFO_VECTOR    := (
		(
			BoardName =>      conf("GENERIC"),
			FPGADevice =>     conf("GENERIC"),                      -- GENERIC
			UART =>           C_BOARD_UART_DTE_921600_NONE,
			Ethernet =>       (
				0 =>            C_BOARD_ETH_HARD_GMII_88E1111,
				others =>       C_BOARD_ETH_EMPTY
			),
			EthernetCount =>  1
		),
	-- Altera boards
		-- =========================================================================
		(
			BoardName =>      conf("DE0"),
			FPGADevice =>     conf("EP3C16F484"),                    -- EP3C16F484
			UART =>           C_BOARD_UART_EMPTY,
			Ethernet =>       C_BOARD_ETH_NONE,
			EthernetCount =>  0
		),(
			BoardName =>      conf("S2GXAV"),
			FPGADevice =>     conf("EP2SGX90FF1508C3"),              -- EP2SGX90FF1508C3
			UART =>           C_BOARD_UART_EMPTY,
			Ethernet =>       C_BOARD_ETH_NONE,
			EthernetCount =>  0
		),(
			BoardName =>      conf("DE4"),
			FPGADevice =>     conf("EP4SGX230KF40C2"),              -- EP4SGX230KF40C2
			UART =>           C_BOARD_UART_DCE_460800_NONE,
			Ethernet => (
				0 => brd_CreateEthernet("SOFT", "GMII", "MARVEL_88E1111", x"00", "RGMII", "MDIO"),
				1 => brd_CreateEthernet("SOFT", "GMII", "MARVEL_88E1111", x"01", "RGMII", "MDIO"),
				2 => brd_CreateEthernet("SOFT", "GMII", "MARVEL_88E1111", x"02", "RGMII", "MDIO"),
				3 => brd_CreateEthernet("SOFT", "GMII", "MARVEL_88E1111", x"03", "RGMII", "MDIO"),
				others => C_BOARD_ETH_EMPTY
			),
			EthernetCount =>  4
		),(
			BoardName =>      conf("DE5"),
			FPGADevice =>     conf("EP5SGXEA7N2F45C2"),              -- EP5SGXEA7N2F45C2
			UART =>           C_BOARD_UART_EMPTY,
			Ethernet =>       C_BOARD_ETH_NONE,
			EthernetCount =>  0
		),
		-- Lattice boards
		-- =========================================================================
		(
			BoardName =>      conf("ECP5 Versa"),
			FPGADevice =>     conf("LFE5UM-45F-6BG381C"),            -- LFE5UM-45F-6BG381C
			UART =>           C_BOARD_UART_EMPTY,
			Ethernet =>       C_BOARD_ETH_NONE,
			EthernetCount =>  0
		),
		-- Microsemi boards
		-- =========================================================================
		(
			BoardName =>      conf("SF2Plus"),
			FPGADevice =>     conf("M2S010FG484"),                  -- M2S010FG484
			UART =>           C_BOARD_UART_EMPTY,
			Ethernet =>       C_BOARD_ETH_NONE,
			EthernetCount =>  0
		),(
			BoardName =>      conf("Everest"),
			FPGADevice =>     conf("MPF300T-1FCG1152"),            -- MPF300T-1FCG1152
			UART =>           C_BOARD_UART_EMPTY,
			Ethernet =>       C_BOARD_ETH_NONE,
			EthernetCount =>  0
		),
		-- Xilinx boards
		-- =========================================================================
		(
			BoardName =>      conf("S3SK200"),
			FPGADevice =>     conf("XC3S200-4FT256"),            -- XC3S200-4FT256
			UART =>           C_BOARD_UART_EMPTY,
			Ethernet =>       C_BOARD_ETH_NONE,
			EthernetCount =>  0
		),(
			BoardName =>      conf("S3SK1000"),
			FPGADevice =>     conf("XC3S1000-4FT256"),          -- XC2S1000-4FT256
			UART =>           C_BOARD_UART_EMPTY,
			Ethernet =>       C_BOARD_ETH_NONE,
			EthernetCount =>  0
		),(
			BoardName =>      conf("S3ESK500"),
			FPGADevice =>     conf("XC3S500E-4FG320"),          -- XC3S500E-4FG320
			UART =>           C_BOARD_UART_EMPTY,
			Ethernet =>       C_BOARD_ETH_NONE,
			EthernetCount =>  0
		),(
			BoardName =>      conf("S3ESK1600"),
			FPGADevice =>     conf("XC3S1600E-4FG320"),           -- XC3S1600E-4FG320
			UART =>           C_BOARD_UART_EMPTY,
			Ethernet =>       C_BOARD_ETH_NONE,
			EthernetCount =>  0
		),(
			BoardName =>      conf("ATLYS"),
			FPGADevice =>     conf("XC6SLX45-3CSG324"),           -- XC6SLX45-3CSG324
			UART =>           C_BOARD_UART_DCE_460800_NONE,
			Ethernet =>  (
				0 =>            C_BOARD_ETH_HARD_GMII_88E1111,
				others =>       C_BOARD_ETH_EMPTY),
			EthernetCount =>  1
		),(
			BoardName =>      conf("ZC706"),
			FPGADevice =>     conf("XC7Z045-2FFG900"),           -- XC7Z045-2FFG900C
			UART =>           C_BOARD_UART_DTE_921600_NONE,
			Ethernet =>       C_BOARD_ETH_NONE,
			EthernetCount =>  0
		),(
			BoardName =>      conf("ZedBoard"),
			FPGADevice =>     conf("XC7Z020-1CLG484"),           -- XC7Z020-1CLG484
			UART =>           C_BOARD_UART_DTE_921600_NONE,
			Ethernet =>       C_BOARD_ETH_NONE,
			EthernetCount =>  0
		),(
			BoardName =>      conf("AC701"),
			FPGADevice =>     conf("XC7A200T-2FBG676C"),            -- XC7A200T-2FBG676C
			UART =>           C_BOARD_UART_DTE_921600_NONE,
			Ethernet => (
				0 =>            C_BOARD_ETH_SOFT_GMII_88E1111,
				others =>       C_BOARD_ETH_EMPTY),
			EthernetCount =>  1
		),(
			BoardName =>      conf("Nexys4"),
			FPGADevice =>     conf("XC7A100T-1CG324C"),          -- XC7A100T-1CG324C
			UART =>           C_BOARD_UART_DTE_921600_NONE,
			Ethernet => (
				0 =>            C_BOARD_ETH_SOFT_MII_LAN8720A,
				others =>       C_BOARD_ETH_EMPTY),
			EthernetCount =>  1
		),(
			BoardName =>      conf("Nexys4DDR"),
			FPGADevice =>     conf("XC7A100T-1CG324C"),          -- XC7A100T-1CG324C
			UART =>           C_BOARD_UART_DTE_921600_NONE,
			Ethernet => (
				0 =>            C_BOARD_ETH_SOFT_MII_LAN8720A,
				others =>       C_BOARD_ETH_EMPTY),
			EthernetCount =>  1
		),(
			BoardName =>      conf("KC705"),
			FPGADevice =>     conf("XC7K325T-2FFG900C"),            -- XC7K325T-2FFG900C
			UART =>           C_BOARD_UART_DTE_921600_NONE,
			Ethernet => (
				0 =>            C_BOARD_ETH_SOFT_SGMII_88E1111_MDIO,
				others =>       C_BOARD_ETH_EMPTY),
			EthernetCount =>  1
		),(
			BoardName =>      conf("ML505"),
			FPGADevice =>     conf("XC5VLX50T-1FF1136"),            -- XC5VLX50T-1FF1136
			UART =>           C_BOARD_UART_DCE_115200_NONE,
			Ethernet => (
				0 =>            C_BOARD_ETH_HARD_GMII_88E1111,
				others =>       C_BOARD_ETH_EMPTY),
			EthernetCount =>  1
		),(
			BoardName =>      conf("ML506"),
			FPGADevice =>     conf("XC5VSX50T-1FFG1136"),            -- XC5VSX50T-1FFG1136
			UART =>           C_BOARD_UART_DCE_115200_NONE,
			Ethernet => (
				0 =>            C_BOARD_ETH_HARD_GMII_88E1111,
				others =>       C_BOARD_ETH_EMPTY),
			EthernetCount =>  1
		),(
			BoardName =>      conf("ML507"),
			FPGADevice =>     conf("XC5VFX70T-1FFG1136"),            -- XC5VFX70T-1FFG1136
			UART =>           C_BOARD_UART_DCE_115200_NONE,
			Ethernet => (
				0 =>            C_BOARD_ETH_HARD_GMII_88E1111,
				others =>       C_BOARD_ETH_EMPTY),
			EthernetCount =>  1
		),(
			BoardName =>      conf("XUPV5"),
			FPGADevice =>     conf("XC5VLX110T-1FF1136"),            -- XC5VLX110T-1FF1136
			UART =>           C_BOARD_UART_DCE_115200_NONE,
			Ethernet => (
				0 =>            C_BOARD_ETH_HARD_GMII_88E1111,
				others =>       C_BOARD_ETH_EMPTY),
			EthernetCount =>  1
		),(
			BoardName =>      conf("ML605"),
			FPGADevice =>     conf("XC6VLX240T-1FF1156"),            -- XC6VLX240T-1FF1156
			UART =>           C_BOARD_UART_EMPTY,
			Ethernet => (
				0 =>            C_BOARD_ETH_HARD_GMII_88E1111,
				others =>       C_BOARD_ETH_EMPTY),
			EthernetCount =>  1
		),(
			BoardName =>      conf("VC707"),
			FPGADevice =>     conf("XC7VX485T-2FFG1761C"),          -- XC7VX485T-2FFG1761C
			UART =>           C_BOARD_UART_DTE_921600_NONE,
			Ethernet => (
				0 =>            C_BOARD_ETH_SOFT_SGMII_88E1111_IIC,
				others =>       C_BOARD_ETH_EMPTY),
			EthernetCount =>  1
		),(
			BoardName =>      conf("VC709"),
			FPGADevice =>     conf("XC7VX690T-2FFG1761C"),          -- XC7VX690T-2FFG1761C
			UART =>           C_BOARD_UART_DTE_921600_NONE,
			Ethernet =>       C_BOARD_ETH_NONE,
			EthernetCount =>  0
		),(
			BoardName =>      conf("Arty"),
			FPGADevice =>     conf("XC7A35T-L1CSG324I"),               -- XC7A35T-L1CSG324I
			UART =>           C_BOARD_UART_DCE_115200_NONE,
			Ethernet => (
				0 =>            C_BOARD_ETH_SOFT_MII_DP83848J,
				others =>       C_BOARD_ETH_EMPTY),
			EthernetCount =>  1
		),(
			BoardName =>      conf("ArtyS7"),
			FPGADevice =>     conf("XC7S25-1CSGA324C"),               -- XC7S25-1CSGA324C
			UART =>           C_BOARD_UART_DCE_115200_NONE,
			Ethernet =>       C_BOARD_ETH_NONE,
			EthernetCount =>  0
		),(
			BoardName =>      conf("ArtyZ7"),
			FPGADevice =>     conf("XC7Z020-1CLG400C"),               -- XC7Z010-1CLG400C
			UART =>           C_BOARD_UART_DCE_115200_NONE,
			Ethernet => (
				0 =>            C_BOARD_ETH_SOFT_RGMII_RTL8211E_VL,
				others =>       C_BOARD_ETH_EMPTY),
			EthernetCount =>  1
		),
		-- Custom Board (MUST BE LAST ONE)
		-- =========================================================================
		(
			BoardName =>      conf("Custom"),
			FPGADevice =>     conf("Device is unknown for a custom board"),
			UART =>           C_BOARD_UART_EMPTY,
			Ethernet =>       C_BOARD_ETH_NONE,
			EthernetCount =>  0
		)
	);
end package body;


library IEEE;
use     IEEE.std_logic_1164.all;
use     IEEE.numeric_std.all;

use     work.project_configuration.all;
use     work.local_configuration.all;
use     work.config_private.all;
use     work.utils.all;
use     work.strings.all;


-- The configuration of PoC: the board and the device of a project, and their properties.
--
-- A project names its board and its device in package :vhdl:pack:`project_configuration`. This package evaluates both
-- names while a design is elaborated, so an IP core can choose the best implementation for the device.
--
-- * Settings of the project: :vhdl:const:`PROJECT_DIR` and :vhdl:const:`POC_VERBOSE`.
-- * Enumerations of vendors, tools and devices, e.g. :vhdl:type:`T_VENDOR` and :vhdl:type:`T_DEVICE`.
-- * Properties of the project's device: :vhdl:const:`THIS_DEVICE`.
-- * Functions reading a property of a board, e.g. :vhdl:func:`BOARD_NAME`. The board is selected by the parameter
--   ``BoardConfig``; by default, it is the project's board.
-- * Functions reading a property of a device, e.g. :vhdl:func:`VENDOR` and :vhdl:func:`DEVICE`. The device is selected
--   by the parameter ``DeviceString``; by default, it is the project's device.
-- * Settings for tools: :vhdl:func:`getAlteraDeviceName` and :vhdl:func:`getFSMEncoding_gray`.
--
-- .. attention::
--
--    A design using this package can't be elaborated for an unknown board or an unsupported device: an assertion of
--    severity ``failure`` is reported. See :vhdl:func:`DEVICE_INFO` for the supported devices.
package config is
	-- The directory of the project: ``LOCAL_PROJECT_DIR`` of package :vhdl:pack:`local_configuration` with ``/`` as
	-- separator and at its end. For example, ``d:\vhdl\myproject`` becomes ``d:/vhdl/myproject/``.
	constant PROJECT_DIR        : string  := normalizePath(LOCAL_PROJECT_DIR);
	-- ``true``, if PoC's functions report additional messages; the value of ``MY_VERBOSE`` in package
	-- :vhdl:pack:`project_configuration`.
	constant POC_VERBOSE        : boolean := MY_VERBOSE;

	-- A vendor of devices. See :vhdl:func:`VENDOR`.
	type T_VENDOR is (
		VENDOR_UNKNOWN,    -- The vendor is unknown.
		VENDOR_GENERIC,    -- No vendor: a generic device, e.g. for a simulation.
		VENDOR_ALTERA,     -- Altera / Intel.
		VENDOR_LATTICE,    -- Lattice.
		VENDOR_MICROSEMI,  -- Microsemi / Microchip.
		VENDOR_XILINX      -- Xilinx / AMD.
	);

	-- A synthesis tool. See :vhdl:func:`SYNTHESIS_TOOL`.
	type T_SYNTHESIS_TOOL is (
		SYNTHESIS_TOOL_UNKNOWN,          -- The tool is unknown.
		SYNTHESIS_TOOL_GENERIC,          -- No specific tool: the device is generic.
		SYNTHESIS_TOOL_ALTERA_QUARTUS2,  -- Altera Quartus II.
		SYNTHESIS_TOOL_LATTICE_LSE,      -- Lattice Synthesis Engine (LSE).
		SYNTHESIS_TOOL_SYNOPSIS,         -- A synthesis tool from Synopsys.
		SYNTHESIS_TOOL_XILINX_XST,       -- Xilinx Synthesis Technology (XST) of ISE.
		SYNTHESIS_TOOL_XILINX_VIVADO     -- Xilinx Vivado.
	);

	-- A family of devices: all generations of devices with the same name. See :vhdl:func:`DEVICE_FAMILY`.
	type T_DEVICE_FAMILY is (
		DEVICE_FAMILY_UNKNOWN,      -- The family is unknown.
		DEVICE_FAMILY_GENERIC,      -- A generic device.
		DEVICE_FAMILY_ARRIA,        -- Altera Arria.
		DEVICE_FAMILY_CYCLONE,      -- Altera Cyclone.
		DEVICE_FAMILY_STRATIX,      -- Altera Stratix.
		DEVICE_FAMILY_ICE,          -- Lattice iCE.
		DEVICE_FAMILY_MACHXO,       -- Lattice MachXO.
		DEVICE_FAMILY_ECP,          -- Lattice ECP.
		DEVICE_FAMILY_SMARTFUSION,  -- Microsemi SmartFusion.
		DEVICE_FAMILY_POLARFIRE,    -- Microsemi PolarFire.
		DEVICE_FAMILY_SPARTAN,      -- Xilinx Spartan.
		DEVICE_FAMILY_ZYNQ,         -- Xilinx Zynq.
		DEVICE_FAMILY_ARTIX,        -- Xilinx Artix.
		DEVICE_FAMILY_KINTEX,       -- Xilinx Kintex.
		DEVICE_FAMILY_VIRTEX        -- Xilinx Virtex.
	);

	-- A series of devices, which share common features, e.g. primitives. See :vhdl:func:`DEVICE_SERIES`.
	type T_DEVICE_SERIES is (
		DEVICE_SERIES_UNKNOWN,          -- The device belongs to no series known to PoC.
		DEVICE_SERIES_GENERIC,          -- A generic device.
		DEVICE_SERIES_7_SERIES,         -- Xilinx 7 series, including Zynq-7000.
		DEVICE_SERIES_ULTRASCALE,       -- Xilinx UltraScale.
		DEVICE_SERIES_ULTRASCALE_PLUS,  -- Xilinx UltraScale+, including Zynq UltraScale+.
		DEVICE_SERIES_VERSAL,           -- AMD Versal.
		DEVICE_SERIES_CYCLONE_10_GX,    -- Intel Cyclone 10 GX.
		DEVICE_SERIES_ARRIA_10,         -- Intel Arria 10.
		DEVICE_SERIES_STRATIX_10,       -- Intel Stratix 10.
		DEVICE_SERIES_AGILEX,           -- Intel Agilex.
		DEVICE_SERIES_ECP5,             -- Lattice ECP5.
		DEVICE_SERIES_MACHXO2,          -- Lattice MachXO2.
		DEVICE_SERIES_MACHXO3,          -- Lattice MachXO3.
		DEVICE_SERIES_CROSSLINK_NX,     -- Lattice CrossLink-NX.
		DEVICE_SERIES_CERTUS_NX,        -- Lattice Certus-NX.
		DEVICE_SERIES_CERTUSPRO_NX,     -- Lattice CertusPro-NX.
		DEVICE_SERIES_MACHXO5_NX,       -- Lattice MachXO5-NX.
		DEVICE_SERIES_AVANT,            -- Lattice Avant.
		DEVICE_SERIES_ICE40,            -- Lattice iCE40.
		DEVICE_SERIES_POLARFIRE,        -- Microchip PolarFire.
		DEVICE_SERIES_POLARFIRE_SOC,    -- Microchip PolarFire SoC.
		DEVICE_SERIES_SMARFUSION2,      -- Microchip SmartFusion2.
		DEVICE_SERIES_IGLOO2,           -- Microchip IGLOO2.
		DEVICE_SERIES_TRION,            -- Efinix Trion.
		DEVICE_SERIES_TITANIUM          -- Efinix Titanium.
	);

	-- A generation of a device family.
	--
	-- Not every device of this enumeration is supported. See :vhdl:func:`DEVICE` for the recognized names, and
	-- :vhdl:func:`DEVICE_INFO` for the supported devices.
	type T_DEVICE is (
		DEVICE_UNKNOWN,            -- The device is unknown.
		DEVICE_GENERIC,            -- A generic device, e.g. for a simulation.
		DEVICE_MAX2,               -- Altera MAX II.
		DEVICE_MAX10,              -- Altera MAX 10.
		DEVICE_ARRIA1,             -- Altera Arria.
		DEVICE_ARRIA2,             -- Altera Arria II.
		DEVICE_ARRIA5,             -- Altera Arria V.
		DEVICE_ARRIA10,            -- Altera Arria 10.
		DEVICE_CYCLONE1,           -- Altera Cyclone.
		DEVICE_CYCLONE2,           -- Altera Cyclone II.
		DEVICE_CYCLONE3,           -- Altera Cyclone III.
		DEVICE_CYCLONE4,           -- Altera Cyclone IV.
		DEVICE_CYCLONE5,           -- Altera Cyclone V.
		DEVICE_STRATIX1,           -- Altera Stratix.
		DEVICE_STRATIX2,           -- Altera Stratix II.
		DEVICE_STRATIX3,           -- Altera Stratix III.
		DEVICE_STRATIX4,           -- Altera Stratix IV.
		DEVICE_STRATIX5,           -- Altera Stratix V.
		DEVICE_STRATIX10,          -- Altera Stratix 10.
		DEVICE_ICE40,              -- Lattice iCE40.
		DEVICE_ICE65,              -- Lattice iCE65.
		DEVICE_ICE5,               -- Lattice iCE5.
		DEVICE_MACHXO,             -- Lattice MachXO.
		DEVICE_MACHXO2,            -- Lattice MachXO2.
		DEVICE_ECP3,               -- Lattice ECP3.
		DEVICE_ECP4,               -- Lattice ECP4.
		DEVICE_ECP5,               -- Lattice ECP5.
		DEVICE_SMARTFUSION2,       -- Microsemi SmartFusion2.
		DEVICE_POLARFIRE,          -- Microsemi PolarFire.
		DEVICE_SPARTAN3,           -- Xilinx Spartan-3.
		DEVICE_SPARTAN6,           -- Xilinx Spartan-6.
		DEVICE_SPARTAN7,           -- Xilinx Spartan-7.
		DEVICE_ZYNQ7,              -- Xilinx Zynq-7000.
		DEVICE_ZYNQ_ULTRA_PLUS,    -- Xilinx Zynq UltraScale+.
		DEVICE_ARTIX7,             -- Xilinx Artix-7.
		DEVICE_KINTEX7,            -- Xilinx Kintex-7.
		DEVICE_KINTEX_ULTRA,       -- Xilinx Kintex UltraScale.
		DEVICE_KINTEX_ULTRA_PLUS,  -- Xilinx Kintex UltraScale+.
		DEVICE_VIRTEX4,            -- Xilinx Virtex-4.
		DEVICE_VIRTEX5,            -- Xilinx Virtex-5.
		DEVICE_VIRTEX6,            -- Xilinx Virtex-6.
		DEVICE_VIRTEX7,            -- Xilinx Virtex-7.
		DEVICE_VIRTEX_ULTRA,       -- Xilinx Virtex UltraScale.
		DEVICE_VIRTEX_ULTRA_PLUS   -- Xilinx Virtex UltraScale+.
	);

	-- A variant within a generation of devices, e.g. with or without transceivers. See :vhdl:func:`DEVICE_SUBTYPE`.
	type T_DEVICE_SUBTYPE is (
		DEVICE_SUBTYPE_NONE,     -- The device has no subtype.
		DEVICE_SUBTYPE_GENERIC,  -- A generic device.
		DEVICE_SUBTYPE_E,        -- Altera E, e.g. Stratix IV E.
		DEVICE_SUBTYPE_GS,       -- Altera GS.
		DEVICE_SUBTYPE_GX,       -- Altera GX, e.g. Stratix II GX.
		DEVICE_SUBTYPE_GT,       -- Altera GT.
		DEVICE_SUBTYPE_U,        -- Lattice ECP5U.
		DEVICE_SUBTYPE_UM,       -- Lattice ECP5UM.
		DEVICE_SUBTYPE_X,        -- Xilinx X.
		DEVICE_SUBTYPE_T,        -- Xilinx T, e.g. Artix-7 and Kintex-7.
		DEVICE_SUBTYPE_XT,       -- Xilinx XT, e.g. Virtex-7 XT.
		DEVICE_SUBTYPE_HT,       -- Xilinx HT, e.g. Virtex-7 HT.
		DEVICE_SUBTYPE_LX,       -- Xilinx LX, e.g. Spartan-6 LX.
		DEVICE_SUBTYPE_SXT,      -- Xilinx SXT, e.g. Virtex-5 SXT.
		DEVICE_SUBTYPE_LXT,      -- Xilinx LXT, e.g. Spartan-6 LXT.
		DEVICE_SUBTYPE_TXT,      -- Xilinx TXT, e.g. Virtex-5 TXT.
		DEVICE_SUBTYPE_FXT,      -- Xilinx FXT, e.g. Virtex-5 FXT.
		DEVICE_SUBTYPE_CXT,      -- Xilinx CXT, e.g. Virtex-6 CXT.
		DEVICE_SUBTYPE_HXT       -- Xilinx HXT, e.g. Virtex-6 HXT.
	);

	-- A type of high-speed serial transceivers. See :vhdl:func:`TRANSCEIVER_TYPE`.
	type T_TRANSCEIVER is (
		TRANSCEIVER_NONE,      -- The device has no transceivers.
		TRANSCEIVER_GENERIC,   -- The transceiver of a generic device.
		TRANSCEIVER_GXB,       -- Altera GXB.
		TRANSCEIVER_MGT,       -- Lattice transceiver, e.g. of ECP5.
		TRANSCEIVER_GTP_DUAL,  -- Xilinx GTP, a pair of transceivers, e.g. of Virtex-5 LXT.
		TRANSCEIVER_GTPE1,     -- Xilinx GTP, e.g. of Spartan-6 LXT.
		TRANSCEIVER_GTPE2,     -- Xilinx GTP, e.g. of Artix-7.
		TRANSCEIVER_GTX,       -- Xilinx GTX, e.g. of Virtex-5 FXT.
		TRANSCEIVER_GTXE1,     -- Xilinx GTX, e.g. of Virtex-6 LXT.
		TRANSCEIVER_GTXE2,     -- Xilinx GTX, e.g. of Kintex-7.
		TRANSCEIVER_GTH,       -- Xilinx GTH.
		TRANSCEIVER_GTHE1,     -- Xilinx GTH, first generation.
		TRANSCEIVER_GTHE2,     -- Xilinx GTH, second generation.
		TRANSCEIVER_GTHE3,     -- Xilinx GTH, third generation.
		TRANSCEIVER_GTHE4,     -- Xilinx GTH, fourth generation.
		TRANSCEIVER_GTZ,       -- Xilinx GTZ.
		TRANSCEIVER_GTY,       -- Xilinx GTY.
		TRANSCEIVER_GTYE3,     -- Xilinx GTY, third generation.
		TRANSCEIVER_GTYE4      -- Xilinx GTY, fourth generation.
	);

	-- The properties of a device. See :vhdl:func:`DEVICE_INFO`.
	type T_DEVICE_INFO is record
		Vendor          : T_VENDOR;          -- The vendor, from :vhdl:func:`VENDOR`.
		Device          : T_DEVICE;          -- The device, from :vhdl:func:`DEVICE`.
		DevFamily       : T_DEVICE_FAMILY;   -- The family, from :vhdl:func:`DEVICE_FAMILY`.
		DevGeneration   : natural;           -- The generation, from :vhdl:func:`DEVICE_GENERATION`.
		DevNumber       : natural;           -- The number in the device's name, from :vhdl:func:`DEVICE_NUMBER`.
		DevSubType      : T_DEVICE_SUBTYPE;  -- The subtype, from :vhdl:func:`DEVICE_SUBTYPE`.
		DevSeries       : T_DEVICE_SERIES;   -- The series, from :vhdl:func:`DEVICE_SERIES`.

		TransceiverType : T_TRANSCEIVER;     -- The type of the transceivers, from :vhdl:func:`TRANSCEIVER_TYPE`.
		LUT_FanIn       : positive;          -- The number of inputs of a lookup table, from :vhdl:func:`LUT_FANIN`.
		DNA_BITS        : natural;           -- The size of the unique device identifier, from :vhdl:func:`DNA_BITS`.
	end record;

	-- The properties of the project's device. An IP core uses them to choose its implementation:
	-- ``if THIS_DEVICE.Vendor = VENDOR_XILINX generate``.
	constant THIS_DEVICE : T_DEVICE_INFO;

	-- The index of a board in PoC's list of known boards.
	--
	-- The case of the name is ignored. The string's index range must begin at ``1``. For an unknown or an empty name, an
	-- assertion of severity ``failure`` is reported.
	function BOARD(
		BoardConfig : string := C_BOARD_STRING_EMPTY  -- The name of the board; by default, ``MY_BOARD`` of the project.
	) return natural;
	-- The description of a board: its name, its device, its UART and its Ethernet interfaces.
	function BOARD_INFO(BoardConfig : string := C_BOARD_STRING_EMPTY) return T_BOARD_INFO;
	-- The name of a board as in PoC's list of known boards: for ``kc705``, the result is ``KC705``.
	function BOARD_NAME(BoardConfig : string := C_BOARD_STRING_EMPTY) return string;
	-- The name of a board's device, e.g. ``XC7K325T-2FFG900C`` for the board ``KC705``.
	--
	-- ``MY_DEVICE`` of the project isn't evaluated. The board ``Custom`` has no known device, so the result is a text
	-- stating this.
	function BOARD_DEVICE(BoardConfig : string := C_BOARD_STRING_EMPTY) return string;
	-- The baud rate of a board's UART, e.g. ``921.6 kBd``. If PoC knows no UART of the board, it is ``0 Bd``.
	function BOARD_UART_BAUDRATE(BoardConfig : string := C_BOARD_STRING_EMPTY) return string;
	-- The kind of the IP core for a board's Ethernet interface: ``SOFT`` or ``HARD``.
	--
	-- This function and the following functions read a setting of a board's Ethernet interface. If PoC knows no
	-- interface ``EthID`` of the board, the setting is an empty string.
	function BOARD_ETH_IPStyle(
		EthID       : natural := 0;                    -- The index of the Ethernet interface, from 0 to 7.
		BoardConfig : string  := C_BOARD_STRING_EMPTY  -- The name of the board; by default, ``MY_BOARD`` of the project.
	) return string;
	-- The data interface of the Ethernet reconciliation sublayer (RS), e.g. ``GMII``.
	function BOARD_ETH_RS_DataInterface(EthID : natural := 0; BoardConfig : string := C_BOARD_STRING_EMPTY) return string;
	-- The name of the Ethernet PHY, e.g. ``MARVEL_88E1111``.
	function BOARD_ETH_PHY_Device(EthID : natural := 0; BoardConfig : string := C_BOARD_STRING_EMPTY) return string;
	-- The 8-bit address of the Ethernet PHY at its management interface. Without an interface, it is ``x"00"``.
	function BOARD_ETH_PHY_DeviceAddress(
		EthID       : natural := 0;                    -- The index of the Ethernet interface, from 0 to 7.
		BoardConfig : string  := C_BOARD_STRING_EMPTY  -- The name of the board; by default, ``MY_BOARD`` of the project.
	) return std_logic_vector;
	-- The data interface of the Ethernet PHY, e.g. ``SGMII``.
	function BOARD_ETH_PHY_DataInterface(EthID : natural := 0; BoardConfig : string := C_BOARD_STRING_EMPTY) return string;
	-- The management interface of the Ethernet PHY, e.g. ``MDIO``.
	function BOARD_ETH_PHY_ManagementInterface(
		EthID       : natural := 0;                    -- The index of the Ethernet interface, from 0 to 7.
		BoardConfig : string  := C_BOARD_STRING_EMPTY  -- The name of the board; by default, ``MY_BOARD`` of the project.
	) return string;

	-- The vendor of a device, read from the first letters of the device's name.
	--
	-- ===================================  ====================
	-- First letters                        Result
	-- ===================================  ====================
	-- ``GE``                               ``VENDOR_GENERIC``
	-- ``EP``                               ``VENDOR_ALTERA``
	-- ``ICE``, ``LCM``, ``LFE``            ``VENDOR_LATTICE``
	-- ``MPF``                              ``VENDOR_MICROSEMI``
	-- ``XC``                               ``VENDOR_XILINX``
	-- ===================================  ====================
	--
	-- For another name, e.g. ``10AX115`` or ``XA7A35T``, an assertion of severity ``failure`` is reported.
	--
	-- As in every function with the parameter ``DeviceString``, the device is the first of these names, which is neither
	-- empty nor ``None``:
	--
	-- #. the parameter ``DeviceString``,
	-- #. ``MY_DEVICE`` in package :vhdl:pack:`project_configuration`,
	-- #. the device of the board ``MY_BOARD`` in package :vhdl:pack:`project_configuration`.
	--
	-- The case of a name is ignored, and only its first 32 characters are used. The string's index range must begin at
	-- ``1``.
	function VENDOR(
		DeviceString : string := C_DEVICE_STRING_EMPTY  -- The name of the device; by default, the project's device.
	) return T_VENDOR;
	-- The synthesis tool, derived from the vendor of the device. It isn't the tool, which reads this code.
	--
	-- For a Xilinx device, the result is ``SYNTHESIS_TOOL_XILINX_VIVADO`` only in a tool, in which ``1 fs`` is equal to
	-- ``1 us``, as in versions of Vivado with a broken type ``time``. In a simulation, it is
	-- ``SYNTHESIS_TOOL_XILINX_XST``. For Altera, it is ``SYNTHESIS_TOOL_ALTERA_QUARTUS2``, for Lattice
	-- ``SYNTHESIS_TOOL_LATTICE_LSE``, and for Microsemi ``SYNTHESIS_TOOL_SYNOPSIS``.
	function SYNTHESIS_TOOL(DeviceString : string := C_DEVICE_STRING_EMPTY) return T_SYNTHESIS_TOOL;
	-- The device, read from its name: for ``XC7A35T-L1CSG324I``, the result is ``DEVICE_ARTIX7``.
	--
	-- These names are recognized. For another name, an assertion of severity ``failure`` is reported.
	--
	-- * ``GENERIC``
	-- * Altera Cyclone (``EP1C``, ``EP2C``, ``EP3C``) and Stratix (``EP1S``, ``EP2S``, ``EP4S``, ``EP5S``)
	-- * Lattice ECP (``LFE3``, ``LFE4``, ``LFE5``)
	-- * Xilinx Spartan (``XC3S``, ``XC6S``, ``XC7S``), Artix (``XC7A``), Kintex (``XC7K``, ``XCKU``), Virtex (``XC4V``,
	--   ``XC5V``, ``XC6V``, ``XC7V``, ``XCVU``) and Zynq (``XC7Z``, ``XCZU``)
	--
	-- .. attention::
	--
	--    * Lattice iCE isn't recognized. MachXO is recognized only with the digit ``0`` instead of the letter ``O``, e.g.
	--      ``LCMX02``.
	--    * A Kintex or Virtex UltraScale+ device is returned as UltraScale: for ``XCKU5P``, the result is
	--      ``DEVICE_KINTEX_ULTRA``.
	function DEVICE(DeviceString : string := C_DEVICE_STRING_EMPTY) return T_DEVICE;
	-- The family of a device: for ``XC7A35T-L1CSG324I``, the result is ``DEVICE_FAMILY_ARTIX``.
	--
	-- .. attention::
	--
	--    For a Lattice or Microsemi device, and for a Kintex or Virtex UltraScale device, an assertion of severity
	--    ``failure`` is reported.
	function DEVICE_FAMILY(DeviceString : string := C_DEVICE_STRING_EMPTY) return T_DEVICE_FAMILY;
	-- The subtype of a device: for ``XC6SLX45-3CSG324``, the result is ``DEVICE_SUBTYPE_LX``.
	--
	-- For Altera Cyclone, Zynq and UltraScale devices, the result is ``DEVICE_SUBTYPE_NONE``. For an unknown subtype, an
	-- assertion of severity ``failure`` is reported. This is always the case for Stratix I, Stratix V, ECP3, ECP4, MachXO,
	-- Spartan-3 and Virtex-4.
	--
	-- .. attention::
	--
	--    * A Virtex-7 XT or HT device is returned as ``DEVICE_SUBTYPE_T``, and an ECP5UM device as ``DEVICE_SUBTYPE_U``.
	--    * A Spartan-6 LX or Virtex-5 LX device is returned as ``DEVICE_SUBTYPE_LXT``, if its package's name contains a
	--      ``T``, e.g. ``XC6SLX9-2FTG256C``.
	--    * For a Spartan-7 device without an ``X`` behind its number, e.g. ``XC7S25-1CSGA324C``, an assertion of severity
	--      ``failure`` is reported.
	function DEVICE_SUBTYPE(DeviceString : string := C_DEVICE_STRING_EMPTY) return T_DEVICE_SUBTYPE;
	-- The series of a device: for ``XC7A35T-L1CSG324I``, the result is ``DEVICE_SERIES_7_SERIES``.
	--
	-- For a device without a series in :vhdl:type:`T_DEVICE_SERIES`, e.g. Spartan-6 or Cyclone III, the result is
	-- ``DEVICE_SERIES_UNKNOWN``. A Kintex or Virtex UltraScale+ device is returned as ``DEVICE_SERIES_ULTRASCALE``.
	function DEVICE_SERIES(DeviceString : string := C_DEVICE_STRING_EMPTY) return T_DEVICE_SERIES;
	-- The generation of a device: ``7`` for the Xilinx 7 series, else ``0``.
	function DEVICE_GENERATION(DeviceString : string := C_DEVICE_STRING_EMPTY) return natural;
	-- The number in a device's name, which describes the size of the device: for ``XC7A35T-L1CSG324I``, it is ``35``.
	--
	-- For a generic device, the result is ``0``.
	--
	-- .. attention::
	--
	--    The number is read only, if a letter follows directly. Else, the result is ``0``, e.g. for ``XC7Z020-1CLG484``.
	function DEVICE_NUMBER(DeviceString : string := C_DEVICE_STRING_EMPTY) return natural;

	-- The type of a device's transceivers: for ``XC7K325T-2FFG900C``, the result is ``TRANSCEIVER_GTXE2``.
	--
	-- Without transceivers, the result is ``TRANSCEIVER_NONE``. For a device without a known subtype, for Kintex and
	-- Virtex UltraScale, and for Virtex-6 CXT, an assertion of severity ``failure`` is reported.
	--
	-- .. attention::
	--
	--    The result is wrong for some devices. It is ``TRANSCEIVER_GTXE2`` for:
	--
	--    * each Virtex-7 device, although e.g. ``XC7VX690T`` has GTH transceivers,
	--    * a Zynq-7000 device with a hyphen behind its number, although e.g. ``XC7Z020-1CLG484`` has no transceivers,
	--    * each Zynq UltraScale+ device, although these devices have no GTX transceivers.
	--
	--    A Spartan-6 LX or Virtex-5 LX device can be returned with transceivers. See :vhdl:func:`DEVICE_SUBTYPE`.
	function TRANSCEIVER_TYPE(DeviceString : string := C_DEVICE_STRING_EMPTY) return T_TRANSCEIVER;
	-- The number of inputs of a lookup table (LUT), which PoC assumes for a device.
	--
	-- It is ``4`` for Cyclone I to III, Stratix I and II, ECP5 and Spartan-3. It is ``6`` for a generic device, Stratix IV
	-- and V, and the other Xilinx devices. For ECP3, ECP4 and MachXO, an assertion of severity ``failure`` is reported.
	function LUT_FANIN(DeviceString : string := C_DEVICE_STRING_EMPTY) return positive;
	-- The number of bits, which PoC uses for a device's unique identifier (Xilinx: *Device DNA*).
	--
	-- It is ``64`` for the Xilinx 7 series, ECP5 and MachXO2, and ``96`` for UltraScale and UltraScale+. For a device
	-- without a known identifier, it is ``0``.
	function DNA_BITS(DeviceString : string := C_DEVICE_STRING_EMPTY) return natural;

	-- All properties of a device in one record. Each call reports the properties as notes.
	--
	-- Prefer the constant :vhdl:const:`THIS_DEVICE` for the project's device.
	--
	-- Every property must be known, otherwise an assertion of severity ``failure`` is reported. These devices are
	-- supported:
	--
	-- * the generic device ``GENERIC``,
	-- * Altera: Cyclone I to III, Stratix II, and Stratix IV E and GX,
	-- * Xilinx: Spartan-6, Virtex-5, Virtex-6 (without CXT), Artix-7, Kintex-7, Virtex-7, Zynq-7000 and Zynq UltraScale+.
	function DEVICE_INFO(DeviceString : string := C_DEVICE_STRING_EMPTY) return T_DEVICE_INFO;

	-- The name of an Altera device family, as needed by Altera's library ``altera_mf``: for ``DEVICE_STRATIX4``, the
	-- result is ``Stratix IV``.
	--
	-- For a device, which isn't an Arria, Cyclone or Stratix, an assertion of severity ``failure`` is reported.
	function getAlteraDeviceName (device : T_DEVICE) return string;

	-- The encoding of a finite state machine (FSM), as a value for a synthesis attribute, e.g. ``fsm_encoding``.
	--
	-- If ``debug`` is ``true``, the encoding is ``gray``, so the states are known when debugging. Else, the synthesis tool
	-- chooses the encoding: the result is ``auto`` for Xilinx and ``default`` for Altera. For the devices of other vendors
	-- and the generic device, an assertion of severity ``failure`` is reported.
	function getFSMEncoding_gray(debug : boolean) return string;

	-- TODO: add more? Altera transceivers
end package;


package body config is
	-- private functions required by board description
	-- ModelSim requires that this functions is defined before it is used below.
	-- ===========================================================================
	function getLocalDeviceString(DeviceString : string) return string is
		constant ConstNUL        : string(1 to 1)        := (others => NUL);
		constant MY_DEVICE_STR  : string                := BOARD_DEVICE;
		variable Result          : string(1 to T_DEVICE_STRING'length);
	begin
		Result := (others => NUL);
		-- report DeviceString for debugging
		if POC_VERBOSE then
			report "getLocalDeviceString: DeviceString='" & str_trim(DeviceString) & "' MY_DEVICE='" & str_trim(MY_DEVICE) & "' MY_DEVICE_STR='" & str_trim(MY_DEVICE_STR) & "'"  severity NOTE;
		end if;
		-- if DeviceString is populated
		if (str_length(DeviceString) /= 0) and not str_imatch(DeviceString, "None") then
			Result(1 to bound(T_DEVICE_STRING'length, 1, DeviceString'length))  := ite((DeviceString'length > 0), DeviceString(1 to imin(T_DEVICE_STRING'length, DeviceString'length)), ConstNUL);
		-- if MY_DEVICE is set, prefer it
		elsif (str_length(MY_DEVICE) /= 0) and not str_imatch(MY_DEVICE, "None") then
			Result(1 to bound(T_DEVICE_STRING'length, 1, MY_DEVICE'length))      := ite((MY_DEVICE'length > 0), MY_DEVICE(1 to imin(T_DEVICE_STRING'length, MY_DEVICE'length)), ConstNUL);
		-- otherwise use MY_BOARD
		else
			Result(1 to bound(T_DEVICE_STRING'length, 1, MY_DEVICE_STR'length))  := ite((MY_DEVICE_STR'length > 0), MY_DEVICE_STR(1 to imin(T_DEVICE_STRING'length, MY_DEVICE_STR'length)), ConstNUL);
		end if;
		return str_toUpper(Result);
	end function;

	function extractFirstNumber(str : string) return natural is
		variable low      : integer;
		variable high     : integer;
		variable Result   : natural;
		variable Digit    : integer;
	begin
		low      := -1;
		high    := -1;
		for i in str'low to str'high loop
			if chr_isDigit(str(i)) then
				low := i;
				exit;
			end if;
		end loop;
		-- abort if no digit can be found
		if low = -1 then  return 0; end if;

		for i in (low + 1) to str'high loop
			if chr_isAlpha(str(i)) then
				high := i - 1;
				exit;
			end if;
		end loop;

		if high = -1 then    return 0; end if;
		-- return INTEGER'value(str(low to high));      -- 'value(...) is not supported by Vivado Synth 2014.1

		-- convert substring to a number
		for i in low to high loop
			if not chr_isDigit(str(i)) then
				return 0;
			end if;
			Result  := (Result * 10) + (character'pos(str(i)) - character'pos('0'));
		end loop;
		return Result;
	end function;

	-- Public functions
	-- ===========================================================================
	-- TODO: comment
	function BOARD(BoardConfig : string := C_BOARD_STRING_EMPTY) return natural is
		constant MY_BRD      : T_BOARD_CONFIG_STRING  := ite((BoardConfig /= C_BOARD_STRING_EMPTY), conf(BoardConfig), conf(str_toUpper(MY_BOARD)));
		constant BOARD_NAME  : string                := str_trim(MY_BRD);
	begin
		if POC_VERBOSE then  report "PoC configuration: Used board is '" & BOARD_NAME & "'" severity NOTE;    end if;
		for i in C_BOARD_INFO_LIST'range loop
			if str_imatch(BOARD_NAME, C_BOARD_INFO_LIST(i).BoardName) then
				return  i;
			end if;
		end loop;

		report "Unknown board name in MY_BOARD = " & MY_BRD & "." severity failure;
		return C_BOARD_INFO_LIST'high;
	end function;

	function BOARD_INFO(BoardConfig : string := C_BOARD_STRING_EMPTY) return T_BOARD_INFO is
		constant BRD  : natural := BOARD(BoardConfig);
	begin
		return  C_BOARD_INFO_LIST(BRD);
	end function;

	-- TODO: comment
	function BOARD_NAME(BoardConfig : string := C_BOARD_STRING_EMPTY)return string is
		constant BRD  : natural := BOARD(BoardConfig);
	begin
		return str_trim(C_BOARD_INFO_LIST(BRD).BoardName);
	end function;

	-- TODO: comment
	function BOARD_DEVICE(BoardConfig : string := C_BOARD_STRING_EMPTY) return string is
		constant BRD  : natural := BOARD(BoardConfig);
	begin
		return str_trim(C_BOARD_INFO_LIST(BRD).FPGADevice);
	end function;

	function BOARD_UART_BAUDRATE(BoardConfig : string := C_BOARD_STRING_EMPTY) return string is
		constant BRD  : natural := BOARD(BoardConfig);
	begin
		return str_trim(C_BOARD_INFO_LIST(BRD).UART.BaudRate);
	end function;

	function BOARD_ETH_IPStyle(EthID : natural := 0; BoardConfig : string := C_BOARD_STRING_EMPTY) return string is
		constant BRD  : natural := BOARD(BoardConfig);
	begin
		return str_trim(C_BOARD_INFO_LIST(BRD).Ethernet(EthID).IPStyle);
	end function;

	function BOARD_ETH_RS_DataInterface(EthID : natural := 0; BoardConfig : string := C_BOARD_STRING_EMPTY) return string is
		constant BRD  : natural := BOARD(BoardConfig);
	begin
		return str_trim(C_BOARD_INFO_LIST(BRD).Ethernet(EthID).RS_DataInterface);
	end function;

	function BOARD_ETH_PHY_Device(EthID : natural := 0; BoardConfig : string := C_BOARD_STRING_EMPTY) return string is
		constant BRD  : natural := BOARD(BoardConfig);
	begin
		return str_trim(C_BOARD_INFO_LIST(BRD).Ethernet(EthID).PHY_Device);
	end function;

	function BOARD_ETH_PHY_DeviceAddress(EthID : natural := 0; BoardConfig : string := C_BOARD_STRING_EMPTY) return std_logic_vector is
		constant BRD  : natural := BOARD(BoardConfig);
	begin
		return C_BOARD_INFO_LIST(BRD).Ethernet(EthID).PHY_DeviceAddress;
	end function;

	function BOARD_ETH_PHY_DataInterface(EthID : natural := 0; BoardConfig : string := C_BOARD_STRING_EMPTY) return string is
		constant BRD  : natural := BOARD(BoardConfig);
	begin
		return str_trim(C_BOARD_INFO_LIST(BRD).Ethernet(EthID).PHY_DataInterface);
	end function;

	function BOARD_ETH_PHY_ManagementInterface(EthID : natural := 0; BoardConfig : string := C_BOARD_STRING_EMPTY) return string is
		constant BRD  : natural := BOARD(BoardConfig);
	begin
		return str_trim(C_BOARD_INFO_LIST(BRD).Ethernet(EthID).PHY_ManagementInterface);
	end function;

	-- purpose: extract vendor from MY_DEVICE
	function VENDOR(DeviceString : string := C_DEVICE_STRING_EMPTY) return T_VENDOR is
		constant MY_DEV   : string(1 to 32) := getLocalDeviceString(DeviceString);
		constant VEN_STR2 : string(1 to 2)  := MY_DEV(1 to 2);      -- TODO: test if alias declarations also work out on all platforms
		constant VEN_STR3 : string(1 to 3)  := MY_DEV(1 to 3);      -- TODO: test if alias declarations also work out on all platforms
	begin
		case VEN_STR2 is
			when "GE" =>    return VENDOR_GENERIC;
			when "EP" =>    return VENDOR_ALTERA;
			when "XC" =>    return VENDOR_XILINX;
			when others =>  null;
		end case;
		case VEN_STR3 is
			when "MPF" =>   return VENDOR_MICROSEMI;  -- PolarFire devices
			when "ICE" =>   return VENDOR_LATTICE;    -- iCE devices
			when "LCM" =>   return VENDOR_LATTICE;    -- MachXO device
			when "LFE" =>   return VENDOR_LATTICE;    -- ECP devices
			when others =>  report "Unknown vendor in MY_DEVICE = '" & MY_DEV & "'" severity failure;
											return VENDOR_UNKNOWN;
		end case;
	end function;

	function SYNTHESIS_TOOL(DeviceString : string := C_DEVICE_STRING_EMPTY) return T_SYNTHESIS_TOOL is
		constant VEN      : T_VENDOR        := VENDOR(DeviceString);
	begin
		case VEN is
			when VENDOR_GENERIC =>
				return SYNTHESIS_TOOL_GENERIC;
			when VENDOR_ALTERA =>
				return SYNTHESIS_TOOL_ALTERA_QUARTUS2;
			when VENDOR_LATTICE =>
				return SYNTHESIS_TOOL_LATTICE_LSE;
				--return SYNTHESIS_TOOL_SYNOPSIS;
			when VENDOR_MICROSEMI =>
				return SYNTHESIS_TOOL_SYNOPSIS;
			when VENDOR_XILINX =>
				if (1 fs /= 1 us) then
					return SYNTHESIS_TOOL_XILINX_XST;
				else
					return SYNTHESIS_TOOL_XILINX_VIVADO;
				end if;
			when others =>
				return SYNTHESIS_TOOL_UNKNOWN;
		end case;
	end function;

	-- purpose: extract device from MY_DEVICE
	function DEVICE(DeviceString : string := C_DEVICE_STRING_EMPTY) return T_DEVICE is
		constant MY_DEV   : string(1 to 32) := getLocalDeviceString(DeviceString);
		constant VEN      : T_VENDOR        := VENDOR(DeviceString);
		constant DEV_STR  : string(3 to  4) := MY_DEV(3 to 4);      -- TODO: test if alias declarations also work out on all platforms
	begin
		case VEN is
			when VENDOR_GENERIC =>
				if    (MY_DEV(1 to 7) = "GENERIC") then  return DEVICE_GENERIC;
				else  report "Unknown Generic device in MY_DEVICE = '" & MY_DEV & "'" severity failure;
				end if;
			when VENDOR_ALTERA =>
				case DEV_STR is
					when "1C"   =>    return DEVICE_CYCLONE1;
					when "2C"   =>    return DEVICE_CYCLONE2;
					when "3C"   =>    return DEVICE_CYCLONE3;
					when "1S"   =>    return DEVICE_STRATIX1;
					when "2S"   =>    return DEVICE_STRATIX2;
					when "4S"   =>    return DEVICE_STRATIX4;
					when "5S"   =>    return DEVICE_STRATIX5;
					when others =>    report "Unknown Altera device in MY_DEVICE = '" & MY_DEV & "'" severity failure;
				end case;

			when VENDOR_LATTICE =>
				if    (MY_DEV(1 to 6) = "LCMX02") then  return DEVICE_MACHXO2;
				elsif  (MY_DEV(1 to 5) = "LCMX0") then    return DEVICE_MACHXO;
				elsif  (MY_DEV(1 to 5) = "iCE40") then    return DEVICE_ICE40;
				elsif  (MY_DEV(1 to 5) = "iCE65") then    return DEVICE_ICE65;
				elsif  (MY_DEV(1 to 4) = "iCE5") then    return DEVICE_ICE5;
				elsif  (MY_DEV(1 to 4) = "LFE3") then    return DEVICE_ECP3;
				elsif  (MY_DEV(1 to 4) = "LFE4") then    return DEVICE_ECP4;
				elsif  (MY_DEV(1 to 4) = "LFE5") then    return DEVICE_ECP5;
				else  report "Unknown Lattice device in MY_DEVICE = '" & MY_DEV & "'" severity failure;
				end if;

			when VENDOR_MICROSEMI =>
				report "Unknown Microsemi device in MY_DEVICE = '" & MY_DEV & "'" severity failure;

			when VENDOR_XILINX =>
				case DEV_STR is
					when "7A"   =>    return DEVICE_ARTIX7;
					when "7K"   =>    return DEVICE_KINTEX7;
					when "KU"   =>    return DEVICE_KINTEX_ULTRA;
					when "3S"   =>    return DEVICE_SPARTAN3;
					when "6S"   =>    return DEVICE_SPARTAN6;
					when "7S"   =>    return DEVICE_SPARTAN7;
					when "4V"   =>    return DEVICE_VIRTEX4;
					when "5V"   =>    return DEVICE_VIRTEX5;
					when "6V"   =>    return DEVICE_VIRTEX6;
					when "7V"   =>    return DEVICE_VIRTEX7;
					when "VU"   =>    return DEVICE_VIRTEX_ULTRA;
					when "7Z"   =>    return DEVICE_ZYNQ7;
					when "ZU"  =>    return DEVICE_ZYNQ_ULTRA_PLUS;
					-- TODO: Add DEVICE_KINTEX_ULTRA_PLUS,  DEVICE_VIRTEX_ULTRA_PLUS
					when others =>  report "Unknown Xilinx device in MY_DEVICE = '" & MY_DEV & "'" severity failure;
				end case;

			when others => report "Unknown vendor in MY_DEVICE = " & MY_DEV & "." severity failure;
		end case;
		return DEVICE_UNKNOWN;
	end function;

	-- purpose: extract device from MY_DEVICE
	function DEVICE_FAMILY(DeviceString : string := C_DEVICE_STRING_EMPTY) return T_DEVICE_FAMILY is
		constant MY_DEV    : string(1 to 32)  := getLocalDeviceString(DeviceString);
		constant VEN      : T_VENDOR        := VENDOR(DeviceString);
		constant FAM_CHAR  : character        := MY_DEV(4);
	begin
		case VEN is
			when VENDOR_GENERIC =>  return DEVICE_FAMILY_GENERIC;
			when VENDOR_ALTERA =>
				case FAM_CHAR is
					when 'C' =>    return DEVICE_FAMILY_CYCLONE;
					when 'S' =>    return DEVICE_FAMILY_STRATIX;
					when others =>  report "Unknown Altera device family in MY_DEVICE = '" & MY_DEV & "'" severity failure;
				end case;

			when VENDOR_LATTICE =>
				case FAM_CHAR is
					--when 'M' =>    return DEVICE_FAMILY_MACHXO;
					when 'E' =>    return DEVICE_FAMILY_ECP;
					when others =>  report "Unknown Lattice device family in MY_DEVICE = '" & MY_DEV & "'" severity failure;
				end case;

			when VENDOR_XILINX =>
				case FAM_CHAR is
					when 'A' =>    return DEVICE_FAMILY_ARTIX;
					when 'K' =>    return DEVICE_FAMILY_KINTEX;
					when 'S' =>    return DEVICE_FAMILY_SPARTAN;
					when 'V' =>    return DEVICE_FAMILY_VIRTEX;
					when 'Z' =>    return DEVICE_FAMILY_ZYNQ;
					when others =>
						case MY_DEV(3) is
							when 'Z' => return DEVICE_FAMILY_ZYNQ;
							when others => report "Unknown Xilinx device family in MY_DEVICE = '" & MY_DEV & "'" severity failure;
						end case;
				end case;

			when others => report "Unknown vendor in MY_DEVICE = '" & MY_DEV & "'" severity failure;
		end case;
		return DEVICE_FAMILY_UNKNOWN;
	end function;

	-- some devices share some common features: e.g. XADC, BlockRAM, ...
	function DEVICE_SERIES(DeviceString : string := C_DEVICE_STRING_EMPTY) return T_DEVICE_SERIES is
		constant DEV : T_DEVICE := DEVICE(DeviceString);
	begin
		case DEV is
				when DEVICE_GENERIC =>
						return DEVICE_SERIES_GENERIC;

				-- AMD / Xilinx
				when DEVICE_ARTIX7
						| DEVICE_KINTEX7
						| DEVICE_VIRTEX7
						| DEVICE_ZYNQ7
						| DEVICE_SPARTAN7 =>
						return DEVICE_SERIES_7_SERIES;

				when DEVICE_KINTEX_ULTRA
						| DEVICE_VIRTEX_ULTRA =>
						return DEVICE_SERIES_ULTRASCALE;

				when DEVICE_KINTEX_ULTRA_PLUS
						| DEVICE_VIRTEX_ULTRA_PLUS
						| DEVICE_ZYNQ_ULTRA_PLUS =>
						return DEVICE_SERIES_ULTRASCALE_PLUS;

				-- Intel / Altera
				when DEVICE_ARRIA10 =>
						return DEVICE_SERIES_ARRIA_10;

				when DEVICE_STRATIX10 =>
						return DEVICE_SERIES_STRATIX_10;

				-- Lattice
				when DEVICE_ECP5 =>
						return DEVICE_SERIES_ECP5;

				when DEVICE_MACHXO2 =>
						return DEVICE_SERIES_MACHXO2;

				when DEVICE_ICE40 =>
						return DEVICE_SERIES_ICE40;

				-- Microchip / Microsemi
				when DEVICE_POLARFIRE =>
						return DEVICE_SERIES_POLARFIRE;

				when DEVICE_SMARTFUSION2 =>
						return DEVICE_SERIES_SMARFUSION2;

				when others =>
						return DEVICE_SERIES_UNKNOWN;
		end case;
end function;

	function DEVICE_GENERATION(DeviceString : string := C_DEVICE_STRING_EMPTY) return natural is
		constant SERIES    : T_DEVICE_SERIES    := DEVICE_SERIES(DeviceString);
	begin
		if SERIES = DEVICE_SERIES_7_SERIES then
			return 7;
		else
			return 0;
		end if;
	end function;

	function DEVICE_NUMBER(DeviceString : string := C_DEVICE_STRING_EMPTY) return natural is
		constant MY_DEV   : string(1 to 32) := getLocalDeviceString(DeviceString);
		constant VEN      : T_VENDOR        := VENDOR(DeviceString);
	begin
		case VEN is
			when VENDOR_GENERIC =>  return 0;
			when VENDOR_ALTERA =>   return extractFirstNumber(MY_DEV(5 to MY_DEV'high));
			when VENDOR_LATTICE =>  return extractFirstNumber(MY_DEV(6 to MY_DEV'high));
			when VENDOR_XILINX =>   return extractFirstNumber(MY_DEV(5 to MY_DEV'high));
			when others =>          report "Unknown vendor in MY_DEVICE = '" & MY_DEV & "'" severity failure;
															return 0;
		end case;
	end function;

	function DEVICE_SUBTYPE(DeviceString : string := C_DEVICE_STRING_EMPTY) return T_DEVICE_SUBTYPE is
		constant MY_DEV       : string(1 to 32) := getLocalDeviceString(DeviceString);
		constant DEV          : T_DEVICE        := DEVICE(MY_DEV);
		constant DEV_SUB_STR  : string(1 to 2)  := MY_DEV(5 to 6);                                -- WORKAROUND: for GHDL
	begin
		case DEV is
			when DEVICE_GENERIC =>                                                                  return DEVICE_SUBTYPE_GENERIC;
			-- TODO: extract Arria GX subtype
			when DEVICE_ARRIA1 =>
				report "TODO: parse Arria device subtype." severity failure;
				return DEVICE_SUBTYPE_NONE;
			-- TODO: extract ArriaII GX,GZ subtype
			when DEVICE_ARRIA2 =>
				report "TODO: parse ArriaII device subtype." severity failure;
				return DEVICE_SUBTYPE_NONE;
			-- TODO: extract ArriaV GX, GT, SX, GZ subtype
			when DEVICE_ARRIA5 =>
				report "TODO: parse ArriaV device subtype." severity failure;
				return DEVICE_SUBTYPE_NONE;
			-- TODO: extract Arria10 GX, GT, SX subtype
			when DEVICE_ARRIA10 =>
				report "TODO: parse Arria10 device subtype." severity failure;
				return DEVICE_SUBTYPE_NONE;
			-- Altera Cyclon I, II, III, IV, V devices have no subtype
			when DEVICE_CYCLONE1 | DEVICE_CYCLONE2 | DEVICE_CYCLONE3 | DEVICE_CYCLONE4 |
					 DEVICE_CYCLONE5 =>                                                                 return DEVICE_SUBTYPE_NONE;

			when DEVICE_STRATIX2 =>
				if chr_isDigit(DEV_SUB_STR(1)) then                                                   return DEVICE_SUBTYPE_NONE;
				elsif DEV_SUB_STR = "GX" then                                                         return DEVICE_SUBTYPE_GX;
				else  report "Unknown Stratix II subtype: MY_DEVICE = '" & MY_DEV & "'" severity failure;
				end if;

			when DEVICE_STRATIX4 =>
				if    (DEV_SUB_STR(1) = 'E') then                                                     return DEVICE_SUBTYPE_E;
				elsif DEV_SUB_STR = "GX" then                                                         return DEVICE_SUBTYPE_GX;
--        elsif  (DEV_SUB_STR = "GT") then  return DEVICE_SUBTYPE_GT;
				else  report "Unknown Stratix IV subtype: MY_DEVICE = '" & MY_DEV & "'" severity failure;
				end if;

			-- TODO: extract StratixV subtype
			when DEVICE_STRATIX5 =>
				report "TODO: parse Stratix V device subtype." severity failure;
				return DEVICE_SUBTYPE_NONE;

			when DEVICE_ECP5 =>
				if    (DEV_SUB_STR(1) = 'U') then                                                     return DEVICE_SUBTYPE_U;
				elsif DEV_SUB_STR = "UM" then                                                         return DEVICE_SUBTYPE_UM;
				else  report "Unknown Lattice ECP5 subtype: MY_DEVICE = '" & MY_DEV & "'" severity failure;
				end if;

			when DEVICE_SPARTAN3 =>
				report "TODO: parse Spartan3 / Spartan3E / Spartan3AN device subtype." severity failure;
				return DEVICE_SUBTYPE_NONE;

			when DEVICE_SPARTAN6 =>
				if    ((DEV_SUB_STR = "LX") and (not  str_find(MY_DEV(7 to MY_DEV'high), "T"))) then  return DEVICE_SUBTYPE_LX;
				elsif  ((DEV_SUB_STR = "LX") and (    str_find(MY_DEV(7 to MY_DEV'high), "T"))) then  return DEVICE_SUBTYPE_LXT;
				else  report "Unknown Virtex-5 subtype: MY_DEVICE = '" & MY_DEV & "'" severity failure;
				end if;

			when DEVICE_SPARTAN7 =>
				if    str_find(MY_DEV(7 to MY_DEV'high), "X") then                                     return DEVICE_SUBTYPE_X;
				else  report "Unknown Spartan-7 subtype: MY_DEVICE = '" & MY_DEV & "'" severity failure;
				end if;

			when DEVICE_VIRTEX4 =>
				report "Unkown Virtex 4" severity failure;

			when DEVICE_VIRTEX5 =>
				if    ((DEV_SUB_STR = "LX") and (not str_find(MY_DEV(7 to MY_DEV'high), "T"))) then  return DEVICE_SUBTYPE_LX;
				elsif ((DEV_SUB_STR = "LX") and (     str_find(MY_DEV(7 to MY_DEV'high), "T"))) then  return DEVICE_SUBTYPE_LXT;
				elsif ((DEV_SUB_STR = "SX") and (     str_find(MY_DEV(7 to MY_DEV'high), "T"))) then  return DEVICE_SUBTYPE_SXT;
				elsif ((DEV_SUB_STR = "TX") and (     str_find(MY_DEV(7 to MY_DEV'high), "T"))) then  return DEVICE_SUBTYPE_TXT;
				elsif ((DEV_SUB_STR = "FX") and (     str_find(MY_DEV(7 to MY_DEV'high), "T"))) then  return DEVICE_SUBTYPE_FXT;
				else  report "Unknown Virtex-5 subtype: MY_DEVICE = '" & MY_DEV & "'" severity failure;
				end if;

			when DEVICE_VIRTEX6 =>
				if    ((DEV_SUB_STR = "LX") and (not str_find(MY_DEV(7 to MY_DEV'high), "T"))) then  return DEVICE_SUBTYPE_LX;
				elsif ((DEV_SUB_STR = "LX") and (     str_find(MY_DEV(7 to MY_DEV'high), "T"))) then  return DEVICE_SUBTYPE_LXT;
				elsif ((DEV_SUB_STR = "SX") and (     str_find(MY_DEV(7 to MY_DEV'high), "T"))) then  return DEVICE_SUBTYPE_SXT;
				elsif ((DEV_SUB_STR = "CX") and (     str_find(MY_DEV(7 to MY_DEV'high), "T"))) then  return DEVICE_SUBTYPE_CXT;
				elsif ((DEV_SUB_STR = "HX") and (     str_find(MY_DEV(7 to MY_DEV'high), "T"))) then  return DEVICE_SUBTYPE_HXT;
				else  report "Unknown Virtex-6 subtype: MY_DEVICE = '" & MY_DEV & "'" severity failure;
				end if;

			when DEVICE_ARTIX7 =>
				if    ((str_find(MY_DEV(5 to MY_DEV'high), "T"))) then                               return DEVICE_SUBTYPE_T;
				else  report "Unknown Artix-7 subtype: MY_DEVICE = '" & MY_DEV & "'" severity failure;
				end if;

			when DEVICE_KINTEX7 =>
				if    ((str_find(MY_DEV(5 to MY_DEV'high), "T"))) then                               return DEVICE_SUBTYPE_T;
				else  report "Unknown Kintex-7 subtype: MY_DEVICE = '" & MY_DEV & "'" severity failure;
				end if;

			when DEVICE_KINTEX_ULTRA =>                                                            return DEVICE_SUBTYPE_NONE;
			when DEVICE_KINTEX_ULTRA_PLUS =>                                                       return DEVICE_SUBTYPE_NONE;

			when DEVICE_VIRTEX7 =>
				if    ((str_find(MY_DEV(5 to MY_DEV'high), "T"))) then                               return DEVICE_SUBTYPE_T;
				elsif ((DEV_SUB_STR(1) = 'X') and (str_find(MY_DEV(6 to MY_DEV'high), "T"))) then    return DEVICE_SUBTYPE_XT;
				elsif ((DEV_SUB_STR(1) = 'H') and (str_find(MY_DEV(6 to MY_DEV'high), "T"))) then    return DEVICE_SUBTYPE_HT;
				else  report "Unknown Virtex-7 subtype: MY_DEVICE = '" & MY_DEV & "'" severity failure;
				end if;

			when DEVICE_VIRTEX_ULTRA =>                                                            return DEVICE_SUBTYPE_NONE;
			when DEVICE_VIRTEX_ULTRA_PLUS =>                                                       return DEVICE_SUBTYPE_NONE;

			when DEVICE_ZYNQ7 =>                                                                   return DEVICE_SUBTYPE_NONE;
			when DEVICE_ZYNQ_ULTRA_PLUS =>                                                         return DEVICE_SUBTYPE_NONE;

			when others => report "Device sub-type is unknown for the given device." severity failure;
		end case;
		return DEVICE_SUBTYPE_NONE;
	end function;

	function LUT_FANIN(DeviceString : string := C_DEVICE_STRING_EMPTY) return positive is
		constant DEV    : T_DEVICE        := DEVICE(DeviceString);
		constant SERIES : T_DEVICE_SERIES := DEVICE_SERIES(DeviceString);
	begin
		case SERIES is
			when DEVICE_SERIES_GENERIC =>                               return 6;
			when DEVICE_SERIES_7_SERIES | DEVICE_SERIES_ULTRASCALE |
					 DEVICE_SERIES_ULTRASCALE_PLUS =>                       return 6;
			when others => null;
		end case;
		case DEV is
			when DEVICE_CYCLONE1 | DEVICE_CYCLONE2 | DEVICE_CYCLONE3 => return 4;
			when DEVICE_STRATIX1 | DEVICE_STRATIX2 =>                   return 4;
			when DEVICE_STRATIX4 | DEVICE_STRATIX5 =>                   return 6;

			when DEVICE_ECP5 =>                                         return 4;

			when DEVICE_SPARTAN3 =>                                     return 4;
			when DEVICE_SPARTAN6 =>                                     return 6;
			when DEVICE_SPARTAN7 =>                                     return 7;
			when DEVICE_VIRTEX4 | DEVICE_VIRTEX5 | DEVICE_VIRTEX6 =>    return 6;

			when others => report "LUT fan-in is unknown for the given device, using default (4)." severity failure;
										 return 4;
		end case;
	end function;

	function DNA_BITS(
		DeviceString : string := C_DEVICE_STRING_EMPTY
	) return natural is
			constant SERIES : T_DEVICE_SERIES := DEVICE_SERIES(DeviceString);
	begin
			case SERIES is
					-- AMD / Xilinx
					when DEVICE_SERIES_7_SERIES =>
							return 64;  --57;

					when DEVICE_SERIES_ULTRASCALE
						 | DEVICE_SERIES_ULTRASCALE_PLUS =>
							return 96;

					when DEVICE_SERIES_VERSAL =>
							return 128;

					-- Intel
					when DEVICE_SERIES_CYCLONE_10_GX
						 | DEVICE_SERIES_ARRIA_10
						 | DEVICE_SERIES_STRATIX_10
						 | DEVICE_SERIES_AGILEX =>
							return 64;

					-- Lattice
					when DEVICE_SERIES_ECP5
						 | DEVICE_SERIES_MACHXO2 =>
							return 64;

					when DEVICE_SERIES_ICE40 =>
							return 0;

					-- Microchip / Microsemi
					when DEVICE_SERIES_POLARFIRE
						 | DEVICE_SERIES_SMARFUSION2 =>
							return 128;

					-- Efinix
					when DEVICE_SERIES_TRION
						 | DEVICE_SERIES_TITANIUM =>
							return 0;

					when others =>
							return 0;
			end case;
	end function;

	function TRANSCEIVER_TYPE(DeviceString : string := C_DEVICE_STRING_EMPTY) return T_TRANSCEIVER is
		constant MY_DEV   : string(1 to 32)   := getLocalDeviceString(DeviceString);
		constant DEV      : T_DEVICE          := DEVICE(DeviceString);
		constant DEV_NUM  : natural           := DEVICE_NUMBER(DeviceString);
		constant DEV_SUB  : T_DEVICE_SUBTYPE  := DEVICE_SUBTYPE(DeviceString);
	begin
		case DEV is
			when DEVICE_GENERIC =>                                      return TRANSCEIVER_GENERIC;
			when DEVICE_MAX2 | DEVICE_MAX10 =>                          return TRANSCEIVER_NONE;    -- Altera MAX II, 10 devices have no transceivers
			when DEVICE_CYCLONE1 | DEVICE_CYCLONE2 | DEVICE_CYCLONE3 => return TRANSCEIVER_NONE;    -- Altera Cyclon I, II, III devices have no transceivers

			when DEVICE_STRATIX2 =>           return TRANSCEIVER_GXB;
			when DEVICE_STRATIX4 =>           return TRANSCEIVER_GXB;
			--when DEVICE_STRATIX5 =>           return TRANSCEIVER_GXB;

			when DEVICE_ECP5 =>               return TRANSCEIVER_MGT;

			when DEVICE_SPARTAN3 =>           return TRANSCEIVER_NONE;    -- Xilinx Spartan3 devices have no transceivers
			when DEVICE_SPARTAN6 =>
				case DEV_SUB is
					when DEVICE_SUBTYPE_LX =>     return TRANSCEIVER_NONE;
					when DEVICE_SUBTYPE_LXT =>    return TRANSCEIVER_GTPE1;
					when others =>   report "Unknown Spartan-6 subtype: " & T_DEVICE_SUBTYPE'image(DEV_SUB) severity failure;
				end case;

			when DEVICE_SPARTAN7 =>           return TRANSCEIVER_NONE;

			when DEVICE_VIRTEX4 =>
					report "Unknown Virtex-4" severity failure;

			when DEVICE_VIRTEX5 =>
				case DEV_SUB is
					when DEVICE_SUBTYPE_LX =>     return TRANSCEIVER_NONE;
					when DEVICE_SUBTYPE_SXT =>    return TRANSCEIVER_GTP_DUAL;
					when DEVICE_SUBTYPE_LXT =>    return TRANSCEIVER_GTP_DUAL;
					when DEVICE_SUBTYPE_TXT =>    return TRANSCEIVER_GTX;
					when DEVICE_SUBTYPE_FXT =>    return TRANSCEIVER_GTX;
					when others =>          report "Unknown Virtex-5 subtype: " & T_DEVICE_SUBTYPE'image(DEV_SUB) severity failure;
				end case;

			when DEVICE_VIRTEX6 =>
				case DEV_SUB is
					when DEVICE_SUBTYPE_LX =>     return TRANSCEIVER_NONE;
					when DEVICE_SUBTYPE_SXT =>    return TRANSCEIVER_GTXE1;
					when DEVICE_SUBTYPE_LXT =>    return TRANSCEIVER_GTXE1;
					when DEVICE_SUBTYPE_HXT =>    return TRANSCEIVER_GTXE1;
					when others =>                report "Unknown Virtex-6 subtype: " & T_DEVICE_SUBTYPE'image(DEV_SUB) severity failure;
				end case;

			when DEVICE_ARTIX7 =>             return TRANSCEIVER_GTPE2;
			when DEVICE_KINTEX7 =>            return TRANSCEIVER_GTXE2;
			when DEVICE_VIRTEX7 =>
				case DEV_SUB is
					when DEVICE_SUBTYPE_T =>      return TRANSCEIVER_GTXE2;
					when DEVICE_SUBTYPE_X =>      return TRANSCEIVER_GTXE2;

					when DEVICE_SUBTYPE_XT =>
						if DEV_NUM = 485 then       return TRANSCEIVER_GTXE2;
						else                        return TRANSCEIVER_GTHE2;
						end if;
					when DEVICE_SUBTYPE_HT =>     return TRANSCEIVER_GTHE2;
					when others =>                report "Unknown Virtex-7 subtype: " & T_DEVICE_SUBTYPE'image(DEV_SUB) severity failure;
				end case;
			when DEVICE_ZYNQ7 =>
				case DEV_NUM is
					when 10 | 20 =>               return TRANSCEIVER_NONE;
					when 15 =>                    return TRANSCEIVER_GTPE2;
					when others =>                return TRANSCEIVER_GTXE2;
				end case;
			when DEVICE_ZYNQ_ULTRA_PLUS =>
				return TRANSCEIVER_GTXE2;

			when others => report "Unknown device." severity failure;
		end case;
		return TRANSCEIVER_NONE;
	end function;

	-- purpose: extract architecture properties from DEVICE
	function DEVICE_INFO(DeviceString : string := C_DEVICE_STRING_EMPTY) return T_DEVICE_INFO is
		variable Result : T_DEVICE_INFO;
	begin
		Result.Vendor           := VENDOR(DeviceString);
		Result.Device           := DEVICE(DeviceString);
		Result.DevFamily        := DEVICE_FAMILY(DeviceString);
		Result.DevSubType       := DEVICE_SUBTYPE(DeviceString);
		Result.DevSeries        := DEVICE_SERIES(DeviceString);
		Result.DevGeneration    := DEVICE_GENERATION(DeviceString);
		Result.DevNumber        := DEVICE_NUMBER(DeviceString);
		Result.TransceiverType  := TRANSCEIVER_TYPE(DeviceString);
		Result.LUT_FanIn        := LUT_FANIN(DeviceString);
		Result.DNA_BITS         := DNA_BITS(DeviceString);

		report "PoC.config:: DEVICE_INFO.Vendor         = " & T_VENDOR'image(Result.Vendor              ) severity note;
		report "PoC.config:: DEVICE_INFO.Device         = " & T_DEVICE'image(Result.Device              ) severity note;
		report "PoC.config:: DEVICE_INFO.DevFamily      = " & T_DEVICE_FAMILY'image(Result.DevFamily    ) severity note;
		report "PoC.config:: DEVICE_INFO.DevSubType     = " & T_DEVICE_SUBTYPE'image(Result.DevSubType  ) severity note;
		report "PoC.config:: DEVICE_INFO.DevSeries      = " & T_DEVICE_SERIES'image(Result.DevSeries    ) severity note;
		report "PoC.config:: DEVICE_INFO.DevGeneration  = " & integer'image(Result.DevGeneration        ) severity note;
		report "PoC.config:: DEVICE_INFO.DevNumber      = " & integer'image(Result.DevNumber            ) severity note;
		report "PoC.config:: DEVICE_INFO.TransceiverType= " & T_TRANSCEIVER'image(Result.TransceiverType) severity note;
		report "PoC.config:: DEVICE_INFO.LUT_FanIn      = " & integer'image(Result.LUT_FanIn            ) severity note;
		report "PoC.config:: DEVICE_INFO.DNA_BITS       = " & integer'image(Result.DNA_BITS             ) severity note;
		return Result;
	end function;

	-- Convert T_DEVICE to string representation as required by "altera_mf" library
	function getAlteraDeviceName (device : T_DEVICE) return string is
	begin
		case device is
			when DEVICE_ARRIA1    => return "Arria";
			when DEVICE_ARRIA2    => return "Arria II";
			when DEVICE_ARRIA5    => return "Arria V";
			when DEVICE_ARRIA10   => return "Arria 10";
			when DEVICE_CYCLONE1  => return "Cyclone";
			when DEVICE_CYCLONE2  => return "Cyclone II";
			when DEVICE_CYCLONE3  => return "Cyclone III";
			when DEVICE_CYCLONE4  => return "Cyclone IV";
			when DEVICE_CYCLONE5  => return "Cyclone V";
			when DEVICE_STRATIX1  => return "Stratix";
			when DEVICE_STRATIX2  => return "Stratix II";
			when DEVICE_STRATIX3  => return "Stratix III";
			when DEVICE_STRATIX4  => return "Stratix IV";
			when DEVICE_STRATIX5  => return "Stratix V";
			when DEVICE_STRATIX10 => return "Stratix 10";
			when others =>
				report "Unknown Altera device." severity failure;
				return "";
		end case;
	end function;

	-- force FSM to predefined encoding in debug mode
	function getFSMEncoding_gray(debug : boolean) return string is
	begin
		if debug then
			return "gray";
		else
			case VENDOR is
				when VENDOR_ALTERA =>   return "default";
				--when VENDOR_LATTICE =>  return "default";
				when VENDOR_XILINX =>   return "auto";
				when others =>          report "Unknown vendor." severity failure;
																return "";
			end case;
		end if;
	end function;

	constant THIS_DEVICE : T_DEVICE_INFO := DEVICE_INFO(MY_DEVICE);
end package body;
