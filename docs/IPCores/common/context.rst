.. only:: html

   .. |gh-src| image:: /_static/logos/GitHub-Mark-32px.png
               :scale: 40
               :target: https://github.com/VHDL/PoC/blob/main/src/common/common.vhdl
               :alt: Source Code on GitHub

   .. sidebar:: GitHub Links

      |gh-src| :pocsrc:`Sourcecode <common/common.vhdl>`

.. _PKG/common:

PoC.common Context
==================

The common packages are used by all IP cores. The context provides them by a single line:

.. code-block:: VHDL

   library PoC;
   context PoC.common;

.. vhdl:current-library:: PoC
   :design: PoC

.. vhdl:context:: common


Dependencies
------------

The packages use each other. The configuration of a project is read by package :vhdl:pack:`config`.

.. vhdl:dependency-graph::
   :kinds: package

.. only:: latex

   Source file: :pocsrc:`common.vhdl <common/common.vhdl>`
