.. _Memory managment unit on ARM64:

===================
Address translation
===================

Two stops can show the same numeric program counter and refer to
different code. With address translation enabled, the program counter
identifies a virtual address. The memory management unit (MMU) uses the
active translation context to determine which memory that address refers
to.

One address, two contexts
-------------------------

Consider two applications with separate address spaces. Each reads a
byte at offset 24 within virtual page **V**. Application A sees a byte
in physical page **P**. Application B sees a byte in physical page **Q**.
The offset stays the same in both translations.

.. figure:: images/address-contexts.drawio.svg
   :width: 100%
   :alt: Application A maps virtual page V to physical page P. Application
         B maps V to Q. Both translations preserve the byte offset 24.

   The yellow field is the byte offset within the page. The letters
   stand for example page numbers. Field widths are schematic.

Both applications can run at EL0. Knowing the exception level and the
numeric address still leaves the mapping ambiguous. Conversely, two
different virtual addresses can refer to the same physical page.

.. _Translation regime:
.. _Translation table:
.. _Pagetable entry:

Translation regimes and tables
------------------------------

A **translation regime** defines the rules for translating addresses
in a given context. A **translation table** contains entries describing
mappings or referring to another table. A **page** is a unit of mapped
memory. A table can also describe a larger block.

.. _Automatic paging:

The storage reference contains names from several parts of this model.
For example, the ``TCR_ELn`` family describes translation settings and
the ``TTBR`` family identifies translation table bases. A list of system
registers is insufficient to reconstruct the contents of the tables.

.. _Single level pagetable at EL3:

The number of translation table levels is independent of the processor's
exception level. Arm's `single-level table at EL3 <https://developer.arm.com/documentation/102416/0100/Single-level-table-at-EL3>`_
illustrates one possible configuration. A device can use other layouts.

.. _rpi4-arm64-paging:

Raspberry Pi paging example
---------------------------

The ``arm64_paging`` example includes a short layout file,
``pagetable_layout.txt``. Each row describes a region. The size belongs
to the whole region, so the first row alone cannot tell you the size of
an individual page.

.. list-table::
   :header-rows: 1

   * - Region
     - Size as written
     - Meaning
   * - ``CODE``
     - ``1G``
     - The range the example sets aside for code.
   * - ``UART0``
     - ``4K``
     - A range labeled ``DEVICE`` for the serial peripheral.

Does this mean the processor used two translation entries? The file
describes the intended layout. The accompanying ``example_pagetables.py``
does not read it directly or report the resulting mappings. The two
rows tell us what the author intended to map. The number of active
entries remains unknown.

See :ref:`rpi4-arm64-examples` for the example revisions.

Further reading
---------------

* Arm's `Memory management <https://developer.arm.com/-/media/Arm%20Developer%20Community/PDF/Learn%20the%20Architecture/LearnTheArchitecture-MemoryManagement-101811_0100_00_en.pdf#page=8>`_
  explains address spaces and table lookups.
* The `TCR_EL3 register description <https://developer.arm.com/documentation/ddi0500/d/system-control/aarch64-register-descriptions/translation-control-register--el3>`_
  gives an example of a register associated with a specific regime.
