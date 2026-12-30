======
RISC-V
======

Gupje includes a RISC-V device stub. The companion ``ghidra_assistant``
library has separate RV32 and RV64 processor models. The width of a
host model and the width of the values saved by a device are separate
properties.

Register width
--------------

In the base integer instruction sets, **XLEN** is the number of bits in
an integer register. A register holds 32 bits in RV32I and 64 bits in
RV64I. The value ``1`` looks the same in either case. Its printed value
alone cannot tell you the width of the saved field.

The device stub uses 32-bit loads and stores for integer state. The
RV64 host model alone cannot establish that the device preserves full
64-bit registers. Hardware behavior remains unverified here.

Reading register names
----------------------

The same spelling can mean different things across architectures.
RISC-V ``x0`` always reads as zero. ARM64 ``X0`` is a general-purpose
register. Both architectures have a program counter, but their privilege
models use different names.

RISC-V describes machine (M), supervisor (S) and user (U) modes. Only
machine mode is mandatory. The ARM64 exception level numbers do not
give a one-to-one mapping to these modes.

The RISC-V specifications describe the `RV32I register model <https://docs.riscv.org/reference/isa/unpriv/rv32.html>`_,
the `RV64I width changes <https://docs.riscv.org/reference/isa/unpriv/rv64.html>`_
and the `privilege levels <https://docs.riscv.org/reference/isa/priv/priv-intro.html>`_.
