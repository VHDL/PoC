.. only:: html

   .. |gh-src| image:: /_static/logos/GitHub-Mark-32px.png
               :scale: 40
               :target: https://github.com/VHDL/PoC/blob/main/src/common/components.vhdl
               :alt: Source Code on GitHub

   .. sidebar:: GitHub Links

      |gh-src| :pocsrc:`Sourcecode <common/components.vhdl>`

.. _PKG/components:

PoC.components Package
======================

Common primitives like flip-flops, counters, shift registers, comparators and multiplexers as functions, so each is
used in a single line of code.

.. attention::

   The parameter ``INIT`` of some functions is the reset value, not the value after programming the device, e.g. an
   FPGA. The initial value must be set in the declaration of the signal.

.. vhdl:current-library:: PoC
   :design: PoC

.. vhdl:package:: components

.. only:: latex

   Source file: :pocsrc:`components.vhdl <common/components.vhdl>`
