# Embedded Microprocessor Systems Laboratory

This project contains a series of assembly and C programs developed for the Embedded Microprocessor Systems Laboratory course. The scripts are designed to run on the Altera DE2-115 FPGA development board, using the Nios II soft-core processor. Code is written in both assembly and C, and is compiled and loaded using the Intel/Altera Quartus II and Nios II IDE tools.

## Hardware
- **Board:** Altera DE2-115 FPGA
- **Processor:** Nios II soft-core
- **Peripherals:** 7-segment displays, pushbuttons, LEDs, interval timer

## Development Tools

## Online Simulator
- You can run and test Nios II/DE2-115 code online using the following simulator:
	[Nios II/DE2-115 Online Simulator](https://cpulator.01xz.net/?sys=nios-de2-115&d_audio=48000)
- **Quartus II** (for FPGA design and programming)
- **Nios II IDE** (for compiling and loading C/assembly code)

## Script Summary

### Assembly Scripts
- **Lab1_1.asm:** Finds the largest number in a list of integers and stores the result.
- **Lab1_2.asm:** Converts a binary number to its decimal representation and stores the digits in memory.
- **Lab2_1.asm:** Calculates the maximum number of consecutive '1' bits in a list of 32-bit numbers.
- **Lab2_2.asm:** Calculates the maximum number of consecutive '0' bits in a list of 32-bit numbers.
- **Lab2_3.asm:** Analyzes 32-bit numbers for the longest sequences of 1s, 0s, and alternating bits; displays results on 7-segment displays.
- **Lab3_1.asm:** Iterative sum from 1 to N
- **Lab3_2.asm:** Bubble sort algorithm for integer arrays
- **Lab3_3.asm:** Recursive sum from 1 to N
- **Lab3_4.asm:** Recursive Fibonacci calculation

### C Scripts
- **Lab4_1.c:** Find and print the largest number in an array
- **Lab4_2.c:** Display the largest number in an array on the board's LEDs
- **Lab4_3.c:** Analyze a 32-bit integer for longest sequences of 1s, 0s, and alternating bits; display results on 7-segment displays
- **Lab4_4.c:** Digital stopwatch with start/stop control using pushbuttons and interval timer
- **Lab4_5.c:** Scroll a text message across the 7-segment displays, controlled by pushbuttons
- **Lab5_1.c:** Interrupt-driven control of 7-segment displays using pushbuttons

---

Each script demonstrates key concepts in embedded systems, including:
- Assembly and C programming for Nios II
- Memory-mapped I/O
- Interrupt handling
- Real-time control and display
- Hardware/software integration