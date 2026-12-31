.. only:: html

   .. |gh-src| image:: /_static/logos/GitHub-Mark-32px.png
               :scale: 40
               :target: https://github.com/VHDL/PoC/blob/main/src/common/config.vhdl
               :alt: Source Code on GitHub

   .. sidebar:: GitHub Links

      |gh-src| :pocsrc:`Sourcecode <common/config.vhdl>`

.. _PKG/config:

PoC.config Package
==================

.. vhdl:current-library:: PoC
   :design: PoC

.. vhdl:package:: config


Configuration of a Project
--------------------------

A project creates its two configuration packages from the templates :file:`project_configuration.vhdl.template` and
:file:`local_configuration.vhdl.template`.

.. vhdl:package:: project_configuration

.. vhdl:package:: local_configuration

.. only:: latex

   Source file: :pocsrc:`config.vhdl <common/config.vhdl>`
