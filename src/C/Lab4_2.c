#include <stdio.h>
#include <stdint.h>

/*
 * This program finds the largest number in an array of integers and displays it on the FPGA board's LEDs.
 * It writes the maximum value to the LED register (LEDR), allowing visual output on the hardware.
 */
#include <stdio.h>
#include <stdint.h>

#define LEDR_BASE 0x10000000  // Base address for the LEDR (LED register) 0xFF200000

int main() {
    int arr[] = {10, 25, 3, 55, 42};  // Example array of integers
    int n = sizeof(arr) / sizeof(arr[0]);  // Calculate the number of elements in the array
    int max = arr[0];  // Initialize max with the first element

    // Loop through the array to find the largest number
    for (int i = 1; i < n; i++) {
        if (arr[i] > max) {
            max = arr[i];
        }
    }

    // Write the largest number to the LEDR (LED register)
    volatile uint32_t *ledr = (uint32_t *) LEDR_BASE;  // Pointer to LEDR register
    *ledr = max;  // Write the max value to the LEDs

    return 0;
}
