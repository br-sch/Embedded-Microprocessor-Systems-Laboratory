#include <stdint.h>

/*
 * This program implements a digital stopwatch on an FPGA board using C.
 * It tracks minutes, seconds, and hundredths of a second, displaying the time on 7-segment displays.
 * The stopwatch can be started and stopped using pushbuttons, and uses an interval timer for timekeeping.
 */
#include <stdint.h>

#define HEX_BASE_0_3 0x10000020  // Base address for HEX3-HEX0
#define HEX_BASE_4_5 0x10000030  // Base address for HEX5-HEX4
#define TIMER_BASE 0x10002000    // Interval Timer base address
#define PUSHBUTTON_BASE 0x10000050 // Pushbuttons base address

volatile int *timer_ptr = (int *)TIMER_BASE;
volatile int *hex0_3_ptr = (int *)HEX_BASE_0_3;
volatile int *hex4_5_ptr = (int *)HEX_BASE_4_5;
volatile int *pushbutton_ptr = (int *)PUSHBUTTON_BASE;

// Time variables
int minutes = 0;
int seconds = 0;
int hundredths = 0;

// Clock state
int running = 0;

// Function prototypes
void update_time();
void display_time_on_7seg();
void handle_pushbuttons();

int main() {
    // Configure interval timer for 0.01s (100 Hz)
    *(timer_ptr + 2) = 624999;    // Timer period for 0.01 second intervals
    *(timer_ptr + 3) = 0b011;     // Start the timer with continuous mode

    while (1) {
        // Poll the timer status
        int timer_status = *(timer_ptr + 0);
        if (timer_status & 0x1) {  // Check if timer has triggered
            if (running) {
                update_time();     // Update the clock time
            }
            display_time_on_7seg(); // Show the time on the 7-segment display
            *(timer_ptr + 0) = 0;  // Clear the timer interrupt flag
        }

        // Poll the push buttons
        handle_pushbuttons(); // Check for start/stop input
    }
    
    return 0;
}

// Function to update the time
void update_time() {
    hundredths++;
    if (hundredths >= 100) {
        hundredths = 0;
        seconds++;
    }
    if (seconds >= 60) {
        seconds = 0;
        minutes++;
    }
    if (minutes >= 60) {
        minutes = 0; // Reset the clock if it reaches 59:59:99
    }
}

// Function to display time on 7-segment displays
void display_time_on_7seg() {
    int hex_digits[6];
    
    // Split the time into individual digits for MM:SS:DD
    hex_digits[0] = hundredths % 10;        // D1
    hex_digits[1] = hundredths / 10;        // D2
    hex_digits[2] = seconds % 10;           // S1
    hex_digits[3] = seconds / 10;           // S2
    hex_digits[4] = minutes % 10;           // M1
    hex_digits[5] = minutes / 10;           // M2

    // Display DD on HEX0-1 (hundredths of a second)
    *hex0_3_ptr = (hex_digits[1] << 8) | (hex_digits[0]);

    // Display SS on HEX2-3 (seconds)
    *hex0_3_ptr |= (hex_digits[3] << 24) | (hex_digits[2] << 16);

    // Display MM on HEX4-5 (minutes)
    *hex4_5_ptr = (hex_digits[5] << 8) | (hex_digits[4]);
}

// Function to handle pushbutton input
void handle_pushbuttons() {
    int pushbutton_status = *pushbutton_ptr;
    
    // If any button is pressed, toggle the clock running state
    if (pushbutton_status != 0) {
        running = !running;
        *pushbutton_ptr = 0;  // Clear the pushbutton flag
    }
}
