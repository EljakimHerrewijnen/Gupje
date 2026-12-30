=====
ARM64
=====

Gupje's ARM64 shellcode is a small assembly stub that runs on the same
processor as the program being debugged. By the time the host sees a
stop, the processor is already running the stub. Which register values
still describe the interrupted program?

Reading a stop
--------------

Consider an AArch64 program with the value **7** in register ``X0``.
Suppose the stub saves that value before the register changes. The host
library, ``ghidra_assistant``, can still display **7** from the saved copy
while the processor uses the live register for something else.

.. figure:: images/saved-value.drawio.svg
   :width: 100%
   :alt: The device saves the sample value 7. The host shows that saved
         value even when the current value of X0 is unknown.

   The host sees a record of an earlier moment. This example assumes a
   fresh copy of X0.

The same distinction matters for the stack pointer, program counter (PC)
and exception level (EL). Each describes a particular execution context.
A field name on the host alone cannot establish when its value was saved.

.. _arm64-exception-level-stepping:

Exception-level stepping
------------------------

A **step** asks where execution goes next. A **stop** is an observation
of processor state. When an exception intervenes, the next PC can
belong to a handler. Exception-level stepping considers both the next
instruction and the level at which it executes.

In ``ghidra_assistant``, ``ARM64ExceptionStepper`` extends ``ARM64Stepper``.
Both live on the host. A predicted next PC describes what the host
expects. A stop reports what the debugger observed.

.. figure:: images/exception-levels.drawio.svg
   :width: 100%
   :alt: Execution moves from application code at A in EL0 to the handler
         at H in EL1, then returns to the application at B in EL0.

   One possible exception and return. A, H and B label code locations in
   a synthetic example.

Suppose the first stop is at **A**. What can the next stop tell us?

* A stop at **H in EL1** catches the handler. Its current PC identifies
  handler code. The saved return address describes where execution can
  resume.
* A stop at **B in EL0** puts both observations at EL0. The handler
  could have run between them. The two stops alone cannot tell us
  whether it did.

An exception can also stay at the current level. A boot stage may span
several level changes, and two boot stages may run at the same level.
Which stops are visible depends on the device and the debugging session.

The :ref:`Raspberry Pi exception stepper <rpi4-arm64-exception-stepper>`
illustrates a different case. Two pieces of software share the same
exception level, so the level alone cannot identify which one stopped.

ARM64 reference
---------------

.. Preserve deep links to the sections of the former single-page guide.

.. _vector-tables-in-arm64:
.. _vector-exception-levels:
.. _setting-the-vector-base-address:
.. _arm-smc-calling-convention:
.. _stack-pointers:
.. _debugger-vbar-implementation:

* :doc:`aarch64_vbar` explains how the handler and the interrupted
  program can have different exception levels and stack pointers.

.. _debugger-storage-overview-on-arm64:

* :doc:`Debugger storage <debugger/arm64_debugger_storage>` distinguishes
  a register value from a field in the saved record.

.. _system-configuration:

* :doc:`system_configuration` explains why the level suffix matters
  when comparing system registers.

.. _memory-managment-unit-on-arm64:
.. _single-level-pagetable-at-el3:
.. _translation-regime:
.. _translation-table:
.. _pagetable-entry:
.. _automatic-paging:

* :doc:`aarch64_mmu` shows how one virtual address can refer to different
  locations. The :ref:`Raspberry Pi paging example <rpi4-arm64-paging>`
  explains how to read a region layout.

.. toctree::
   :hidden:
   :maxdepth: 1

   aarch64_vbar
   Debugger storage <debugger/arm64_debugger_storage>
   system_configuration
   aarch64_mmu
