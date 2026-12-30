.. only:: html

   .. |gh-src| image:: /_static/logos/GitHub-Mark-32px.png
               :scale: 40
               :target: https://github.com/VHDL/PoC/blob/main/src/common/utils.vhdl
               :alt: Source Code on GitHub

   .. sidebar:: GitHub Links

      |gh-src| :pocsrc:`Sourcecode <common/utils.vhdl>`

.. _PKG/utils:

PoC.utils Package
=================

Common helper functions, which every other package of PoC uses: enumerations like :vhdl:type:`T_POLARITY`, vectors of
integers, conditional expressions (``ite``), minimum, maximum and sum of vectors, logarithms, conversions between types,
operations on vectors of bits, and conversions between binary, Gray and one-hot code.

.. vhdl:current-library:: PoC
   :design: PoC

.. vhdl:package:: utils

.. only:: latex

   Source file: :pocsrc:`utils.vhdl <common/utils.vhdl>`
