# Digital Systems Lab (FPGA / Verilog)

This repository contains a collection of hardware designs and controllers written in Verilog, implemented and physically tested on **Xilinx FPGA** development boards (Nexys A7-100T and Spartan-7). 

These projects were developed as part of the ECE333 Digital Systems Lab course and focus on translating low-level hardware protocols (SPI, UART, VGA, HDMI TMDS) into robust, synchronous RTL designs.

## Hardware & Toolchain
* **FPGA Boards:** Digilent Nexys A7-100T (Artix-7), Spartan-7 XC7S50
* **Languages:** Verilog (RTL & Testbenches)
* **Toolchain:** Xilinx Vivado (Synthesis, Implementation, Simulation)
* **Key Primitives Used:** MMCM/PLL (Clocking), OSERDESE2 (High-speed serialization)

---

## Projects Overview

### 1. HDMI TMDS Controller (Spartan-7)
A complete HDMI video controller implementing the DVI 1.0 / HDMI standard from scratch.
* **Demonstration:** Outputs a generated video signal directly to an external monitor via the Spartan-7's HDMI port. 
* **TMDS Encoding:** Implemented the strict XOR/XNOR transition-minimized encoding algorithm, including DC-balancing and running disparity (tally) calculation.
* **High-Speed Serialization:** Utilized Xilinx 7-Series `OSERDESE2` primitives in a Master/Slave configuration to achieve the required 10-bit DDR output serialization for the HDMI physical layer.

### 2. 3-Axis Accelerometer SPI Driver (Nexys A7)
A hardware driver for the on-board ADXL362 SPI Accelerometer.
* **Demonstration:** By physically tilting the FPGA board at different angles, the real-time X, Y, Z acceleration data (in milli-g's) and temperature are continuously streamed to a computer terminal via UART.
* **Hardware Math:** Implemented DSP/math logic to sum 128 samples, perform arithmetic right-shifts (division by 128) for noise filtering, and convert raw data to milli-g's using a hardware-optimized interpolation function ($y = 4x + 2$).
* **Data Formatting:** Implemented a hardware Double-Dabble algorithm to convert binary data to ASCII for serial transmission.

### 3. UART Transceiver (Nexys A7)
A robust asynchronous serial communication controller.
* **Demonstration:** Performs a continuous internal hardware loopback test by transmitting 4 pre-loaded bytes and directly receiving them to display on the 7-segment LEDs. The baud rate can be dynamically adjusted on-the-fly using the hardware slide switches to visually observe the transmission speed changes.
* **Receiver (Rx):** Implemented **16x oversampling** to ensure robust data recovery. Includes active noise filtering and framing/parity error detection.
* **Transmitter (Tx):** FSM-based transmission with adjustable baud rates via a custom baud-rate generator.

### 4. VGA Display Controller (Nexys A7)
A memory-mapped VGA display driver.
* **Demonstration:** Renders animated retro graphics (e.g., Pacman sprites) to an external VGA monitor.
* **BRAM Interface:** Synchronous read-only access to Block RAM (BRAM) used as Video ROM to statically store and render image frames based on pixel coordinates.
* **Timing Generation:** Precise `hsync` and `vsync` generation based on pixel clock division and standard VGA porch timings.

### 5. 7-Segment Display Driver (Nexys A7)
A multiplexed display controller for the 8-digit 7-segment display.
* **Demonstration:** Smoothly and continuously scrolls a 16-character message across the 8-digit physical LED display, utilizing memory pointers.
* **Multiplexing:** Fast switching between digits using a hardware counter to create the illusion of all digits being on simultaneously.

