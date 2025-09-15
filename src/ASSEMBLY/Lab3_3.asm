
/*
 * This program calculates the sum of all integers from 1 to N using a recursive subroutine (FINDSUM).
 * The value of N is defined in the data section. The result is stored in register r2.
 * Demonstrates recursion and stack usage in assembly.
 */

.text
.global _start

# Main program
_start:
    mov r3, r0            # init word counter 
    ldw r4, N(r3)         # Load the data into r4 
    call FINDSUM          # Call the FINDSUM subroutine
    br END                # Jump to END after FINDSUM returns (loop forever)

# Recursive FINDSUM subroutine
# Input: r4 = N
# Output: r2 = result (sum of numbers from 1 to N)
FINDSUM:
    beq r4, r0, BASE      # If N == 0, go to BASE case

    # Save the current return address (ra) onto the stack
    subi sp, sp, 4        # Decrement stack pointer to make space
    stw ra, 0(sp)         # Store the return address on the stack

    # Save N on the stack
    subi sp, sp, 4        # Decrement stack pointer to make space
    stw r4, 0(sp)         # Store N on the stack

    subi r4, r4, 1        # r4 = N - 1
    call FINDSUM          # Recursively call FINDSUM(N-1)

    # Pop N from the stack
    ldw r4, 0(sp)         # Load N from the stack
    addi sp, sp, 4        # Restore the stack pointer

    # Restore the return address (ra) from the stack
    ldw ra, 0(sp)         # Load return address from the stack
    addi sp, sp, 4        # Restore the stack pointer

    # Add N to the result of the recursive call
    add r2, r2, r4        # r2 = N + FINDSUM(N-1)
    ret                   # Return to the calling function (use the address in ra)

BASE:
    movi r2, 0            # Base case: return 0 if N == 0
    ret                   # Return to the calling function (use the address in ra)

END:
    br END                # Infinite loop (halt)

# Data section
.data
N:
    .word 5               # Example value of N (can be changed)
.end