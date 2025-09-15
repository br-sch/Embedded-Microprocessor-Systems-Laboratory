#include <stdint.h>

/*
 * This program analyzes a 32-bit integer to find:
 * 1. The longest sequence of consecutive 1s
 * 2. The longest sequence of consecutive 0s
 * 3. The longest sequence of alternating bits (1-0-1-0...)
 * Results are displayed on the FPGA board's 7-segment displays using memory-mapped I/O.
 */

#include <stdint.h>

#define HEX_BASE_0_3 0x10000020  // Base address for HEX3-HEX0
#define HEX_BASE_4_7 0x10000030  // Base address for HEX7-HEX4

// Function prototypes
int longest_ones_sequence(int data);
int longest_zeros_sequence(int data);
int longest_alternating_sequence(int data);
uint32_t seg7_digit(int digit);
void display_result_on_7seg(int result);

int main() {
    int data = 0x3fabedef;  // Example data (binary representation) 0b110110111011
 
    // Find the longest sequences
    int max_ones = longest_ones_sequence(data);
    int max_zeros = longest_zeros_sequence(data);
    int max_alt = longest_alternating_sequence(data);

    // Display the results on 7-segment displays (example: displaying max_ones)
 printf("The longest ones are: %d\n", max_ones);  
 printf("The longest zeroes are: %d\n", max_zeros);  
 printf("The longest alternating are: %d\n", max_alt); 
    display_on_7seg(max_ones, 0);
 display_on_7seg(max_zeros, 2);
 display_on_7seg(max_alt, 4);

    return 0;
}

int longest_ones_sequence(int data) {
    int max_count = 0;
    int current_count = 0;

    while (data != 0) {
        if (data & 1) {  // If the least significant bit is 1
            current_count++;
            if (current_count > max_count) {
                max_count = current_count;
            }
        } else {
            current_count = 0;  // Reset current count when a 0 is found
        }
        data >>= 1;  // Shift right to check the next bit
    }
    return max_count;
}

int longest_zeros_sequence(int data) {
    int max_count = 0;
    int current_count = 0;
    
    // Process all bits in the data
    for (int i = 0; i < 32; i++) {  // Assuming we are dealing with a 32-bit word
        if ((data & 1) == 0) {  // Check if the least significant bit (LSB) is 0
            current_count++;  // Increment the current sequence of 0's
            if (current_count > max_count) {
                max_count = current_count;  // Update the max count if needed
            }
        } else {
            current_count = 0;  // Reset the count if a 1 is found
        }
        
        data >>= 1;  // Shift the data to the right to process the next bit
    }

    return max_count;
}

int longest_alternating_sequence(int data) {
    int max_count = 0;
    int current_count = 1;  // Start with 1 since the first bit itself is part of the sequence
    int last_bit = data & 1;  // Get the least significant bit (LSB)

    data >>= 1;  // Shift right to check the next bit

    while (data != 0) {
        if ((data & 1) != last_bit) {  // If the current bit is different from the last bit
            current_count++;
            if (current_count > max_count) {
                max_count = current_count;
            }
        } else {
            current_count = 1;  // Reset when the sequence is broken
        }

        last_bit = data & 1;  // Update last_bit to the current bit
        data >>= 1;  // Shift right to check the next bit
    }
    return max_count;
}


// Function to convert a decimal number to the 7-segment display encoding
uint32_t seg7_digit(int digit) {
    switch (digit) {
        case 0: return 0x3F;
        case 1: return 0x06;
        case 2: return 0x5B;
        case 3: return 0x4F;
        case 4: return 0x66;
        case 5: return 0x6D;
        case 6: return 0x7D;
        case 7: return 0x07;
        case 8: return 0x7F;
        case 9: return 0x6F;
        default: return 0x00;  // Turn off display for invalid digits
    }
}

// Function to display a number on the 7-segment displays
void display_on_7seg(int value, int hex_start) {
    volatile uint32_t *hex_register;
    
    if (hex_start < 4) {
        hex_register = (uint32_t *) HEX_BASE_0_3;  // For HEX0-HEX3
    } else {
        hex_register = (uint32_t *) HEX_BASE_4_7;  // For HEX4-HEX7
    }

    uint32_t hex_value = *hex_register;  // Read the current value to preserve other digits

    // Calculate the correct offset and clear the bits for the required HEX displays
    if (hex_start == 0) {  // HEX0-HEX1
        hex_value &= 0xFFFF0000;  // Clear bits for HEX0 and HEX1 (bits 15:0)
        hex_value |= seg7_digit(value % 10) << 0;   // Display least significant digit on HEX0 (bits 7:0)
        hex_value |= seg7_digit((value / 10) % 10) << 8;  // Display most significant digit on HEX1 (bits 15:8)
    } else if (hex_start == 2) {  // HEX2-HEX3
        hex_value &= 0x0000FFFF;  // Clear bits for HEX2 and HEX3 (bits 31:16)
        hex_value |= seg7_digit(value % 10) << 16;  // Display least significant digit on HEX2 (bits 23:16)
        hex_value |= seg7_digit((value / 10) % 10) << 24; // Display most significant digit on HEX3 (bits 31:24)
    } else if (hex_start == 4) {  // HEX4-HEX5
        hex_value &= 0xFFFF0000;  // Clear bits for HEX4 and HEX5 (bits 15:0)
        hex_value |= seg7_digit(value % 10) << 0;   // Display least significant digit on HEX4 (bits 7:0)
        hex_value |= seg7_digit((value / 10) % 10) << 8;  // Display most significant digit on HEX5 (bits 15:8)
    }

    *hex_register = hex_value;  // Write the updated value back to the register
}
