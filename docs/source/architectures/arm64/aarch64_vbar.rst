.. _Vector tables in ARM64:

=================
Exception context
=================

At a stop inside an exception handler, the current program counter and
the saved return address can both be correct and point to different
code. They describe different moments.

.. _Vector exception levels:

Exception levels
----------------

An exception level describes the privilege of the code running on a
processor. A common arrangement uses EL0 for an application, EL1 for
the operating system, EL2 for a hypervisor and EL3 for a monitor.
The set of implemented levels and the roles assigned to them vary.

.. _Setting the vector base address:
.. _Debugger VBAR implementation:

An exception can stay at the same level or move execution to a higher
one. The processor selects a vector at the destination level. The vector
base address register (VBAR) identifies the start of the table. The
table contains multiple entry points.

What the processor saves
------------------------

In the :ref:`example on the ARM64 page <arm64-exception-level-stepping>`,
the application runs at EL0 and the handler runs at EL1. Consider the
moment the handler begins, before any further exceptions.

.. list-table::
   :header-rows: 1

   * - Register
     - Meaning at that moment
   * - ``CurrentEL``
     - The processor is executing at EL1.
   * - ``SPSR_EL1``
     - The saved processor status describes the interrupted EL0 context.
   * - ``ELR_EL1``
     - The exception return address is B in this example. Its architectural
       meaning depends on the type of exception.

The suffix on the saved registers identifies the level that **took**
the exception. In this example, a register ending in ``_EL1`` holds
information about EL0. The return address alone does not identify the
instruction that caused an exception.

The processor saves the return address and status on exception entry.
Software is responsible for preserving general-purpose registers.
A later exception at the same level can replace the earlier saved
context.

.. _rpi4-arm64-exception-stepper:

Raspberry Pi exception stepper
------------------------------

The ``arm64_exception_stepper`` example pairs the host's
``ARM64ExceptionStepper`` with a mock trusted execution environment
(TEE) in QEMU. The example models a kernel asking a service for a
result. Its kernel and mock TEE both run at EL1. The example also
has an EL2 handler.

This makes two stops at EL1 interesting. They could belong to the same
component, or one could belong to the kernel and the other to the
service. The exception level alone cannot distinguish the two.

.. list-table::
   :header-rows: 1

   * - Observation
     - What it tells you
   * - A stop at EL1
     - The level is known. Identifying the component also requires
       knowing which code contains the reported PC.
   * - A stop in the EL2 handler
     - The handler was visible at that point. The request might still
       be in progress.
   * - The kernel receives the expected result
     - The mock service answered correctly. Intermediate stops may
       still be absent from the trace.

The mock uses names such as *secure monitor* to describe software roles.
A successful response in QEMU does not demonstrate hardware isolation
or a change of security state on a physical Raspberry Pi.

See :ref:`rpi4-arm64-examples` for the difference between the ordinary
stepper and the exception example.

Stack pointers
--------------

``SP`` denotes the active stack pointer. A name such as ``SP_EL0`` denotes
a particular stack pointer register. Code at a higher level can use
``SP_EL0``, so the current EL alone does not identify the active stack.

Gupje's existing storage description names ``SP_EL0``, ``SP_EL1`` and
``SP_EL2`` separately from ``SP``. The same record also has fields for
``SPSR_EL1``, ``SPSR_EL2`` and ``SPSR_EL3``. Treat each saved status as
belonging to its own exception context. The three fields do not form
a chronological history.

.. _ARM SMC calling convention:

.. warning::

   Earlier Gupje documentation reports that handling a secure monitor
   call (SMC) can clobber ``X15``. Preservation of that register on this
   path has not been verified here.

Arm's `Exception model <https://developer.arm.com/-/media/Arm%20Developer%20Community/PDF/Learn%20the%20Architecture/Exception%20model.pdf#page=13>`_
explains the architectural state saved on exception entry.
