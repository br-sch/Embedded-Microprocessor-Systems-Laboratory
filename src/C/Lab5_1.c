#include "nios2_ctrl_reg_macros.h"

/*
 * This program demonstrates interrupt-driven control of 7-segment displays on an FPGA board.
 * Pressing pushbuttons toggles the display of digits '1', '2', and '3' on HEX1, HEX2, and HEX3 respectively.
 * Uses Nios II processor interrupts and memory-mapped I/O for real-time hardware interaction.
 */
#include "nios2_ctrl_reg_macros.h"

// Define addresses for HEX displays and pushbuttons
#define HEX_BASE_0_3 0x10000020  // HEX3-HEX0
#define HEX_BASE_4_7 0x10000030  // HEX7-HEX4
#define KEY_BASE 0xFF200050      // Pushbuttons base address

// Global variables to keep track of HEX display state
volatile int hex1_state = 0;  // 0 = blank, 1 = show '1'
volatile int hex2_state = 0;  // 0 = blank, 1 = show '2'
volatile int hex3_state = 0;  // 0 = blank, 1 = show '3'

void config_KEYs(void);
void enable_nios2_interrupts(void);
void pushbutton_ISR(void);

// Interrupt handler
void interrupt_handler(void) {
    int ipending;
    NIOS2_READ_IPENDING(ipending);
    if (ipending & 0x2) {  // Check if interrupt is from the pushbuttons
        pushbutton_ISR();
    }
}

// Pushbutton ISR to toggle HEX display values
void pushbutton_ISR(void) {
    volatile int *key_ptr = (int *)KEY_BASE;
    volatile int *hex_ptr = (int *)HEX_BASE_0_3;
    int key_val = *key_ptr;  // Read pushbutton values

    // Check which button was pressed and toggle the respective HEX display
    if (key_val & 0x2) {  // KEY1 pressed
        hex1_state = !hex1_state;  // Toggle state
        if (hex1_state) {
            *hex_ptr = (*hex_ptr & 0xFFFFFF00) | 0x06;  // Display '1' on HEX1
        } else {
            *hex_ptr = (*hex_ptr & 0xFFFFFF00);  // Clear HEX1
        }
    } else if (key_val & 0x4) {  // KEY2 pressed
        hex2_state = !hex2_state;  // Toggle state
        if (hex2_state) {
            *hex_ptr = (*hex_ptr & 0xFFFF00FF) | 0x6600;  // Display '2' on HEX2
        } else {
            *hex_ptr = (*hex_ptr & 0xFFFF00FF);  // Clear HEX2
        }
    } else if (key_val & 0x8) {  // KEY3 pressed
        hex3_state = !hex3_state;  // Toggle state
        if (hex3_state) {
            *hex_ptr = (*hex_ptr & 0xFF00FFFF) | 0x4F0000;  // Display '3' on HEX3
        } else {
            *hex_ptr = (*hex_ptr & 0xFF00FFFF);  // Clear HEX3
        }
    }
    *key_ptr = 0;  // Clear interrupt
}

// Main program
int main(void) {
    config_KEYs();                // Configure pushbutton interrupts
    enable_nios2_interrupts();     // Enable global interrupts
    
    while (1) {
        // Wait for interrupts (idle)
    }

    return 0;
}

// Function to configure pushbuttons for interrupt generation
void config_KEYs(void) {
    volatile int *key_ptr = (int *)KEY_BASE;
    *key_ptr = 0xE;  // Enable interrupts for KEY1, KEY2, and KEY3
}

// Function to enable interrupts in the Nios II processor
void enable_nios2_interrupts(void) {
    int status;
    NIOS2_READ_STATUS(status);
    status |= 1;  // Set PIE (Processor Interrupt Enable)
    NIOS2_WRITE_STATUS(status);

    int ienable;
    NIOS2_READ_IENABLE(ienable);
    ienable |= 0x2;  // Enable interrupts for pushbuttons
    NIOS2_WRITE_IENABLE(ienable);
}

