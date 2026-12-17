Glossary
########

.. glossary::

   AMBA
     Advanced Microcontroller Bus Architecture. An open family of on-chip interconnect specifications published by
     Arm, comprising e.g. APB, AHB, :term:`AXI4`, :term:`AXI4-Lite` and :term:`AXI4-Stream`.

   AXI4
     Advanced eXtensible Interface, version 4, part of :term:`AMBA` 4. A memory-mapped, burst-capable interface with
     five independent channels (write address, write data, write response, read address, read data), each using a
     ``valid``/``ready`` handshake. PoC implements AXI4 components in :ref:`NS/axi4`.

   AXI4-Lite
     A subset of :term:`AXI4` for simple memory-mapped accesses, e.g. to control and status registers: every
     transaction is a single data transfer (no bursts), the data bus is 32 or 64 bits wide and transaction IDs are
     not supported. PoC implements AXI4-Lite components in :ref:`NS/axi4lite`.

     See also: :term:`Memory-mapped-register`

   AXI4-Stream
     A unidirectional point-to-point streaming interface of the :term:`AMBA` family without addresses. A transfer
     takes place when ``TVALID`` and ``TREADY`` are both high; optional signals like ``TLAST``, ``TKEEP`` or ``TUSER``
     mark packet boundaries, valid bytes or sideband data. PoC implements AXI4-Stream components in
     :ref:`NS/axi4stream`.

   CDC
     See :term:`Clock domain crossing`

   Clock domain crossing
     The transfer of a signal from logic driven by one clock to logic driven by another, unrelated or asynchronous
     clock. To avoid metastability and incoherent data, a crossing needs a synchronizer circuit, a handshake or a
     dual-clock :term:`FIFO`. PoC implements CDC synchronizers in :ref:`NS/sync`.

   Edge interrupt
     An interrupt which is signaled by a transition (edge) or a single-cycle :term:`strobe` on the interrupt line.
     The receiver must capture and store the event, because the source does not keep the request asserted.

     See also: :term:`Level interrupt`, :term:`strobe`

   Elaboration time
     The phase after analysis (compilation) in which a VHDL design hierarchy is built: generics are resolved,
     generate statements are expanded and constants and functions used for them are evaluated. Elaboration happens
     before a simulation starts or as part of synthesis, so code executed at elaboration time can e.g. report or
     write files without being part of the hardware.

   FIFO
     First-in first-out

   Flag
     A longtime stable signal.

     See also: :term:`strobe`

   FPGA
     Field Programmable Gate Array

   I²C
     Inter-Integrated Circuit. A two-wire, multi-controller serial bus with a clock line (SCL) and a data line (SDA),
     both open-drain, using 7- or 10-bit device addresses. Typical bit rates are 100 kbit/s, 400 kbit/s and 1 Mbit/s.
     PoC implements I²C components in :ref:`NS/iic`.

   I²S
     Inter-IC Sound. A synchronous serial interface for transferring PCM audio data between digital audio devices,
     using a bit clock, a word select (left/right channel) signal and a serial data line. Despite the similar name, it
     is unrelated to :term:`I²C`.

   Interrupt
     See also: :term:`IRQ`

   IRQ
     Interrupt Request

     See also: :term:`ISR`

   ISR
     Interrupt Service Routine

     See also: :term:`IRQ`

   Level interrupt
     An interrupt which is signaled by holding the interrupt line at its active level as long as the request is
     pending. The line stays asserted like a :term:`flag` until the :term:`ISR` acknowledges or clears the cause.

     See also: :term:`Edge interrupt`, :term:`flag`

   LIFO
     Last-in first-out

     See :term:`Stack`

   Memory-mapped-register
     A register that is accessible at a fixed address in the address space of a bus, so it can be read or written
     by ordinary bus transactions, e.g. from a CPU. Memory-mapped registers are typically used for control, status
     and data exchange with IP cores. PoC provides a generic implementation in :ref:`IP/axi4lite_Register`.

   MMR
     See :term:`Memory-mapped-register`

   MPSoC
     Multi-Processor System-on-a-Chip. A :term:`SoC` with several (often heterogeneous) processor cores, e.g. the
     AMD/Xilinx Zynq UltraScale+ MPSoC combining Arm application and real-time processors with :term:`FPGA` fabric.

   RS-232
     A standard (TIA/EIA-232) for serial data communication defining electrical signal levels, connectors and
     control signals. In FPGA designs, RS-232 is usually driven by a :term:`UART` through an external level shifter.

     See also: :term:`UART`

   SoC
     System-on-a-Chip

   SPI
     Serial Peripheral Interface

   Stack
     A data structure with :term:`LIFO` behavior: elements are pushed onto the top and popped from the top, so the
     most recently stored element is read first. PoC implements a stack in :ref:`IP/dstruct_Stack`.

   Strobe
     A signal active for one clock cycle.

     See also: :term:`flag`

   UART
     Universal Asynchronous Receiver Transmitter
