#include <stdint.h>
#include <string.h>

/*
 * This program scrolls a text message across the 7-segment displays of an FPGA board.
 * The message scrolls automatically at a fixed interval, controlled by an interval timer.
 * Pushbuttons are used to start and stop the scrolling.
 */
#include <stdint.h>
#include <string.h>

#define HEX_BASE_0_3 0x10000020  // Base address for HEX3-HEX0
#define HEX_BASE_4_5 0x10000030  // Base address for HEX5-HEX4
#define TIMER_BASE 0x10002000    // Interval Timer base address
#define PUSHBUTTON_BASE 0x10000050 // Pushbuttons base address

volatile int *timer_ptr = (int *)TIMER_BASE;
volatile int *hex0_3_ptr = (int *)HEX_BASE_0_3;
volatile int *hex4_5_ptr = (int *)HEX_BASE_4_5;
volatile int *pushbutton_ptr = (int *)PUSHBUTTON_BASE;

// Message to be scrolled
char message[] = "DE2-115 ";  // Scrolling message
int message_length;

// State variables
int running = 0;
int message_pos = 0;

// Function prototypes
void display_message_on_7seg();
void handle_pushbuttons();

int main() {
    // Set message length
    message_length = strlen(message);

    // Configure interval timer for 0.2s (5 Hz)
    *(timer_ptr + 2) = 12499999;  // Timer period for 0.2 second intervals
    *(timer_ptr + 3) = 0b011;     // Start the timer with continuous mode

    while (1) {
        // Poll the timer status
        int timer_status = *(timer_ptr + 0);
        if (timer_status & 0x1) {  // Check if timer has triggered
            if (running) {
                // Move to the next position in the message
                message_pos = (message_pos + 1) % message_length;
                display_message_on_7seg();  // Show the next portion of the message
            }
            *(timer_ptr + 0) = 0;  // Clear the timer interrupt flag
        }

        // Poll the push buttons
        handle_pushbuttons(); // Check for start/stop input
    }
    
    return 0;
}

// Function to display a substring of the message on 7-segment displays
void display_message_on_7seg() {
    int display_data[6] = {0};  // Array for the 6 characters (HEX5-0)

    // Get the next 6 characters from the message, wrapping around if necessary
    for (int i = 0; i < 6; i++) {
        int char_pos = (message_pos + i) % message_length;
        display_data[i] = message[char_pos];
    }

    // Display the first four characters on HEX0-3 (HEX3-0)
    *hex0_3_ptr = (display_data[3] << 24) | (display_data[2] << 16) | (display_data[1] << 8) | display_data[0];

    // Display the next two characters on HEX4-5 (HEX5-4)
    *hex4_5_ptr = (display_data[5] << 8) | display_data[4];
}

// Function to handle pushbutton input
void handle_pushbuttons() {
    static int prev_button_status = 0;  // Store previous button status to detect changes

    int pushbutton_status = *pushbutton_ptr;

    // Toggle running state on button press (edge detection)
    if (pushbutton_status != 0 && prev_button_status == 0) {
        running = !running;  // Toggle the running state
    }

    prev_button_status = pushbutton_status;  // Update the previous status
    *pushbutton_ptr = 0;  // Clear the pushbutton flag
}
