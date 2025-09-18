/*
 * This program calculates the sum of all integers from N down to 1 (i.e., computes N!).
 * The value of N is defined in the data section. The result is stored in register r2.
 * The FINDSUM subroutine performs the summation using a loop.
 */
.text
.global _start

_start:
mov r3, r0    # init word counter 
    ldw r4, N(r3)   # Load the data into r4 
    call FINDSUM        # Call the FINDSUM subroutine
    END: br END         # Wait here 

FINDSUM:
    movi r2, 0          # Initialize sum (r2) to 0
LOOP:
    beq r4, r0, DONE    # If N == 0, exit loop
    add r2, r2, r4      # sum += N
    subi r4, r4, 1      # N = N - 1
    br LOOP             # Repeat the loop
DONE:
    ret                 # Return to the calling function

N:
    .word 9             # Example value of N (can be changed)
.end
