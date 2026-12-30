.. only:: html

   .. |gh-src| image:: /_static/logos/GitHub-Mark-32px.png
               :scale: 40
               :target: https://github.com/VHDL/PoC/blob/main/src/common/strings.vhdl
               :alt: Source Code on GitHub

   .. sidebar:: GitHub Links

      |gh-src| :pocsrc:`Sourcecode <common/strings.vhdl>`

.. _PKG/strings:

PoC.strings Package
===================

Operations on strings of fixed size: tests and conversions of characters, formatting of values as text, reading
numbers from text, as well as comparing, searching, trimming and cutting of strings. In synthesis, a string has a
fixed length, so an unused character is ``NUL``.

.. vhdl:current-library:: PoC
   :design: PoC

.. vhdl:package:: strings

.. only:: latex

   Source file: :pocsrc:`strings.vhdl <common/strings.vhdl>`
