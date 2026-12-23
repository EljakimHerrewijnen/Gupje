====================
System configuration
====================

Suppose two stops show different system control values. Before concluding
that a setting changed, compare the **full register names**. A change
from ``SCTLR_EL1`` to ``SCTLR_EL2`` means the observations refer to
different registers.

Reading level suffixes
----------------------

The suffix identifies which system register a field represents. In Arm
documentation, the ``n`` in ``SCTLR_ELn`` stands for a level number.
Gupje's storage table lists separate entries for ``SCTLR_EL1``,
``SCTLR_EL2`` and ``SCTLR_EL3``.

The number alone does not tell you which code a setting affects. For
example, in the usual application and kernel arrangement, EL0 and EL1
share a translation regime. The corresponding system control register
is ``SCTLR_EL1``.

Comparing two observations
--------------------------

A comparison needs a register name, a context and a point in time. If
one of the records did not capture the register, the change is unknown.
This matters when comparing an application stop with a stop in an
exception handler.

* :doc:`aarch64_vbar` distinguishes the current and saved contexts.
* :doc:`aarch64_mmu` explains what a translation regime describes.

Arm's `Exception model <https://developer.arm.com/-/media/Arm%20Developer%20Community/PDF/Learn%20the%20Architecture/Exception%20model.pdf#page=7>`_
covers the relationship between levels and system registers.
