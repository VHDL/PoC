.. only:: html

   .. |gh-src| image:: /_static/logos/GitHub-Mark-32px.png
               :scale: 40
               :target: https://github.com/VHDL/PoC/blob/main/src/common/physical.vhdl
               :alt: Source Code on GitHub

   .. sidebar:: GitHub Links

      |gh-src| :pocsrc:`Sourcecode <common/physical.vhdl>`

.. _PKG/physical:

PoC.physical Package
====================

Physical types for frequencies (:vhdl:type:`FREQ`), baud rates (:vhdl:type:`BAUD`) and memory sizes
(:vhdl:type:`MEMORY`), with conversions between them, and functions computing the number of clock cycles of a delay.

The names of the functions use these abbreviations:

========  =============
Name      Meaning
========  =============
``t``     time
``p``     period
``d``     delay
``f``     frequency
``br``    baud rate
``vec``   vector
========  =============

.. attention::

   Vivado's type ``time`` was broken from 2012.4 up to version 2025.1, so this package computes with the type
   :vhdl:type:`T_TIME`, a real number of seconds.

.. vhdl:current-library:: PoC
   :design: PoC

.. vhdl:package:: physical

.. only:: latex

   Source file: :pocsrc:`physical.vhdl <common/physical.vhdl>`
