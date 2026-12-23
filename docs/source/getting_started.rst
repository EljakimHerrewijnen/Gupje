===============
Getting Started
===============

Clone the repository
--------------------

The `Gupje repository on GitHub <https://github.com/EljakimHerrewijnen/Gupje>`_
uses Git submodules for the example targets. Include them in the checkout
with ``--recursive``.

.. code-block:: bash

    git clone --recursive https://github.com/EljakimHerrewijnen/Gupje.git

Cross compiler
--------------

Gupje needs a cross-compiler for the target architecture. This example uses
the `Android NDK <https://developer.android.com/ndk>`_ r21e on x86-64 Linux.
Run these commands in the directory where you want to keep the NDK.

.. code-block:: bash

    wget https://dl.google.com/android/repository/android-ndk-r21e-linux-x86_64.zip
    unzip android-ndk-r21e-linux-x86_64.zip
    export ANDROID_NDK_ROOT="$PWD/android-ndk-r21e"

If you already have the NDK, set ``ANDROID_NDK_ROOT`` to its installation
directory in the shell you use for the build.

Target setup
------------

Each target has its own build configuration. Start with the
:doc:`targets/rpi4` example or see the
:doc:`NVIDIA Shield Tablet <targets/nvidia_shield>` page.
