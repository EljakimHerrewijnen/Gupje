# Gupje

Gupje is a bare-metal debugger for mobile phones and other complex systems.
It helps you [debug the boot flow](docs/source/overview.rst). The goal is
to keep the debugger available across handoffs so you can inspect processor
state and control execution from one boot stage to the next. The capabilities
available at each stage depend on the device and its firmware.

## Architectures

- [ARM64](docs/source/architectures/arm64/index.rst)
- [ARM](docs/source/architectures/arm/index.rst)
- [ARM Thumb](docs/source/architectures/arm_thumb/index.rst)
- [RISC-V](docs/source/architectures/riscv/index.rst)

## Debugger operations

- Send and receive data through a user-provided transport.
- Read and write a subset of the processor registers.

These functions are enough for a processor to run. The code size of the debugger is currently smaller than 4096 bytes(depends a bit on user setup) but will probably grow to include 1 extra page to support custom functionality. Like dumping extra registers and more specific processor dependent code. 

In the future it should also be possible to add fuzzing and same architecture rehosting for more advanced fuzzing. Once I find a project to implement this at least.

## Overview

A Python script on the host communicates with the debugger stub on the device through Ghidra Assistant.

![Simple Gupje Target](simple_device.drawio.svg)

The stub needs to be running on the device before debugging can begin.

## Quick Start


### Gupje Setup
Because Gupje attempts to be a architecture based debugger the user only has to provide send/receive functionality to Gupje. Like sahara_tx/sahara_rx in Qualcomm based devices or a raw USB endpoint for the nvidia shield tablet.

Example C code for running gupje:

```c

void send(void *buffer, uint32_t size, uint32_t *num_xfer){
    // TODO implement
}

int recv(void *buffer, uint32_t size, uint32_t *num_xfer){
    // TODO implement
    return 0;
}

void recv_data(void *data, uint32_t len) {
    uint32_t rx_err_code;
    uint32_t xfer = 0;
    while(1) {
        recv(data, len, &xfer);
        if(xfer >= len) {
            break;            
        }
    }
}

int mystrlen(char *data) {
    int i=0;
    while(1) {
        if(data[i++] == '\0'){
            break;
        }
    }
    return i-1;
}

void usb_log(char * msg, uint32_t * error){
    send(msg, mystrlen(msg), error);
}

void concrete_main(uint32_t debugger){
    // TODO device specific code
}
```

#### Building
Download an Android NDK and set it's root path:
```bash
$ export ANDROID_NDK_ROOT=$TOOLCHAINENV/android-ndk-r21_Linux
```

Now you can build one of your targets:
```bash
$ make -f devices/rpi4/Makefile
```

Other protocols, like UART, are also possible. I will try to add more reference devices and implementations. 

### Memory layout
Overall 4 pages are always reserved for the debugger. I usually try to place them at the end of a memory region since the chance of these pages being corrupted/used by other functions is smaller. 3 pages are required at least for the debugger to function properly.

![debugger memory layout](simple_device_memory.drawio.svg)

## Documentation
The full documentation is covered in the ``documentation`` folder. To build it, navigate to the folder and run:
```bash
make livehtml
```
Install the python dependencies if they are missing. 

This code works in combination with the ``Ghidra Assistant``, which is another personal project to make Ghidra more instrumentable. 

## Example devices
The documentation includes examples for the [NVIDIA Shield Tablet](docs/source/targets/nvidia_shield.rst)
and [Raspberry Pi 4](docs/source/targets/rpi4.rst).

## TODO

    * Support an Iphone (7? 11?)
    * Add code that allows the host to easily write and execute shellcode on the device. This will significantly decrease the size of the debugger. (extra page required)
    * Add a more *minimal* approach to the debugger. That does not store data but can just be used to read/write memory. Usefull for exploitation when there is a very limited constraint on shellcode size.
    * Implement code block stepping.
    * Build an emulator to explain the debugger

### ARM64

    * Allow restoring all registers by writing X15 to SP and jump to ELRn to create a *fully* restored state. Figure out a way to branch without corrupting X15. (ELR?)

### Thumb
    * headless mode is not supported
    * Figure out VBAR to implement single step debugging

