.. raw:: latex

   \part{Introduction}

.. #
   This library is published and maintained by **Chair for VLSI Design, Diagnostics
   and Architecture** - Faculty of Computer Science, Technische Universität Dresden,
   Germany |br|
   `https://tu-dresden.de/ing/informatik/ti/vlsi <https://tu-dresden.de/ing/informatik/ti/vlsi>`_

.. only:: html

   .. image:: /_static/logos/tu-dresden.jpg
      :scale: 10
      :alt: Technische Universität Dresden

.. only:: latex

   .. image:: /_static/logos/tu-dresden.jpg
      :scale: 80
      :alt: Technische Universität Dresden

--------------------------------------------------------------------------------

.. shields::
   :github:                VHDL/PoC
   :source-license:        github:LICENSE.md
   :documentation-license: CC-BY-4.0 github:docs/References/Licenses/Doc-License.rst
   :documentation:         github-pages

   github, src-license, ghp-doc, doc-license


The PoC-Library Documentation
#############################

PoC - "Pile of Cores" provides implementations for often required hardware
functions such as Arithmetic Units, Caches, Clock-Domain-Crossing Circuits,
FIFOs, RAM wrappers, and I/O Controllers. The hardware modules are typically
provided as VHDL or Verilog source code, so it can be easily re-used in a
variety of hardware designs.

All hardware modules use a common set of VHDL packages to share new VHDL types,
sub-programs and constants. Additionally, a set of simulation helper packages
eases the writing of testbenches. Because PoC hosts a huge amount of IP cores,
all cores are grouped into sub-namespaces to build a better hierachy.

Various simulation and synthesis tool chains are supported to interoperate with
PoC. To generalize all supported free and commercial vendor tool chains, PoC is
shipped with a Python based infrastructure to offer a command line based frontend.


.. only:: html

   News
   ****

.. only:: latex

   .. rubric:: News

.. attention:: v3.1.0

   .. rubric:: New

   * Adapters between AXI4-Stream and PoC.Stream: ``axi4stream_To_Stream``, ``stream_To_AXI4Stream``
   * Clock buffers with clock enable: ``misc_ClockBuffer``, ``xil_ClockBuffer``
   * OSVVM-based testbenches for the common packages ``config``, ``physical`` and ``strings``, for ``dstruct`` and
     for the ``fifo`` cores
   * Vivado scripting in ``tools/Vivado``; ``tools/poc.tcl`` as single entry point for synthesis and simulation

   .. rubric:: Changes

   * :ref:`xil_SystemMonitor <IP/xil_SystemMonitor>` supports Series-7, UltraScale and UltraScale+ devices.
   * The DNA bit width is part of the device description (``THIS_DEVICE.DNA_BITS``).
   * Documentation: block diagrams and pages for the AXI4 components, waveforms, completed glossary, extended
     :ref:`change log <CHANGE:v3.1.0>`.

   See :ref:`CHANGE:v3.1.0` for details.

.. note:: v3.0.0

   * Uniform naming scheme for most IP cores and files (``<namespace>_<Name>``, e.g. ``arith_addw`` →
     ``arith_Adder_Wide``). User code instantiating renamed entities must be updated.
   * Restructured AXI4 subdirectories: ``src/bus/axi4``, ``src/bus/axi4lite``, ``src/bus/axi4stream``.
   * AXI4 multiplexer / demultiplexer (``axi4_Mux``, ``axi4_DeMux``), AXI4-Lite demultiplexer (``axi4lite_DeMux``).
   * ``build.pro`` files everywhere; ``my_config`` / ``my_project`` renamed to ``project_configuration`` /
     ``local_configuration``.
   * Whitespace fixes.

   See :ref:`CHANGE:v3.0.0` for details.

.. admonition:: v2.3.0

   * New AXI4-Lite devices

     * ``axi4lite_OCRAM_Adapter``
     * ``DRP_AXI4Lite_Bridge``
     * ``axi4lite_UART``
     * ``axi4lite_HighResolutionClock``

   * Documentation updates
   * More OSVVM-based testcases

   See :ref:`CHANGE:v2.3.0` for details.

.. admonition:: v2.2.0

   * Documentation updates
   * More OSVVM-based testcases

   See :ref:`CHANGE:v2.2.0` for details.

.. admonition:: v2.1.0

   * :ref:`IP/axi4lite_GitVersionRegister`

   See :ref:`CHANGE:v2.1.0` for details.

.. admonition:: v2.0.0

   * :ref:`IP/axi4lite_Register`
   * :ref:`NS/axi4` namespace: 2 packages, 5 entities
   * :ref:`NS/axi4lite` namespace: 2 packages, 3 entities
   * :ref:`NS/axi4stream` namespace: 1 package, 7 entities

   See :ref:`CHANGE:v2.0.0` for details.


.. attention::

   In **Feb. 2025**, The PoC-Library was forked to the VHDL namespace at GitHub, which is operated by the Open-Source
   VHDL Group (OSVG). It's planned to update The PoC-Library (new features, bug fixes, etc) as well as removing some
   burdens like Xilinx ISE support.

   In **July 2025**, the changes made, upcoming changes as well as a roadmap will be presented at
   `FPGA Conference Europe 2025 <https://www.fpga-conference.eu/>`__ in Munich. Besides general PoC updates, a first
   AXI4-Lite IP core will be release to The PoC-Library.

See :ref:`Change Log <CHANGE>` for latest updates.


.. only:: html

   Cite the PoC-Library
   ********************

.. only:: latex

   .. rubric:: Cite the PoC-Library

The PoC-Library hosted at `GitHub.com <https://www.github.com>`_. Please use the
following `biblatex <https://www.ctan.org/pkg/biblatex>`_ entry to cite us:

.. code-block:: tex

   # BibLaTex example entry
   @online{poc,
     title={{PoC - Pile of Cores}},
     author={{Contributors of the Open Source VHDL Group}},
     organization={{OSVG}},
     year={2025},
     url={https://github.com/VHDL/PoC},
     urldate={2025-03-04},
   }


.. toctree::
   :caption: Introduction
   :hidden:

   WhatIsPoC/index
   QuickStart
   GetInvolved/index
   References/Licenses/License
   References/Licenses/Doc-License


.. raw:: latex

   \part{General}

.. toctree::
   :caption: General
   :hidden:

   UsingPoC/index
   Interfaces/index
   Miscelaneous/ThirdParty
   ConstraintFiles/index
   ToolChains/index
   Examples/index

.. raw:: latex

   \part{IP Cores}

.. toctree::
   :caption: IP Cores
   :hidden:

   PoC.alt.* <IPCores/alt/index>
   PoC.arith.* <IPCores/arith/index>
   PoC.bus.* <IPCores/bus/index>
   PoC.cache.* <IPCores/cache/index>
   PoC.comm.* <IPCores/comm/index>
   PoC.dstruct.* <IPCores/dstruct/index>
   PoC.fifo.* <IPCores/fifo/index>
   PoC.io.* <IPCores/io/index>
   PoC.mem.* <IPCores/mem/index>
   PoC.misc.* <IPCores/misc/index>
   PoC.net.* <IPCores/net/index>
   PoC.sort.* <IPCores/sort/index>
   PoC.sync.* <IPCores/sync/index>
   PoC.xil.* <IPCores/xil/index>

.. raw:: latex

   \part{Packages}

.. toctree::
   :caption: Packages
   :hidden:

   PoC.common <IPCores/common/context>
   PoC.components <IPCores/common/components>
   PoC.config <IPCores/common/config>
   PoC.math <IPCores/common/math>
   PoC.physical <IPCores/common/physical>
   PoC.ProtectedTypes <IPCores/common/protected>
   PoC.strings <IPCores/common/strings>
   PoC.utils <IPCores/common/utils>
   PoC.vectors <IPCores/common/vectors>

.. raw:: latex

   \part{References and Reports}

.. toctree::
   :caption: References and Reports
   :hidden:

   unittests/index
   References/CommandReference
   More ... <References/more>

.. raw:: latex

   \part{Appendix}

.. toctree::
   :caption: Appendix
   :hidden:

   ChangeLog/index
   Glossary
   genindex
