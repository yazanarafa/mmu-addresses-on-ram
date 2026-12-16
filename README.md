# mmu-addresses-on-ram

This is a `.bat` script that retrieves raw memory addresses currently used by processes.

Each row represents a process and shows its start address, end address, size, and number of addresses.

## How It Relates to the MMU

This is also useful for explaining the Memory Management Unit (MMU) by showing the relocation address for each process.

The MMU is a hardware component between the CPU and RAM that translates logical addresses into physical addresses at runtime.
