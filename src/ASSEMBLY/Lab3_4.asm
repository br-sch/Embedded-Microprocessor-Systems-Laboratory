.text
/*
 * This program calculates the Nth Fibonacci number using a recursive subroutine (FIBONACCI).
 * The value of N is defined in the data section. The result is stored in register r2.
 * Demonstrates recursion and stack management in assembly language.
 */
.text
.global _start

# Main program
_start:
 movia sp, 0     # Initialize the stack pointer (sp) to the top of the stack memory
    mov r3, r0            # init word counter 
    ldw r4, N(r3)         # Load the data into r4 
    call FIBONACCI           # Call the FIBONACCI subroutine
    br END                   # Jump to END after Fibonacci returns (loop forever)

# Recursive FIBONACCI subroutine
# Input: r4 = N
# Output: r2 = Fibonacci(N) (the result)
FIBONACCI:
    subi sp, sp, 4           # Make space on the stack for return address
    stw ra, 0(sp)            # Save return address (ra) onto the stack

    # Base Case: If N < 2, return N
    movi r5, 2               # r5 = 2 (for comparison)
    blt r4, r5, BASE_CASE    # If N < 2, go to BASE_CASE

    # Recursive Case: FIBONACCI(N) = FIBONACCI(N-1) + FIBONACCI(N-2)
    
    # First recursive call: FIBONACCI(N-1)
    subi sp, sp, 4           # Make space on the stack for N
    stw r4, 0(sp)            # Save N on the stack (because N will change)
    subi r4, r4, 1           # r4 = N - 1
    call FIBONACCI           # Call FIBONACCI(N-1)
    stw r2, 0(sp)            # Save the result of FIBONACCI(N-1) on the stack

    # Restore N from the stack (to use in the second recursive call)
    ldw r4, 4(sp)            # Load N from the stack (this was saved before the first call)
    addi sp, sp, 4           # Restore stack pointer after loading N

    # Second recursive call: FIBONACCI(N-2)
    subi r4, r4, 2           # r4 = N - 2
    call FIBONACCI           # Call FIBONACCI(N-2)

    # Pop the result of FIBONACCI(N-1) from the stack
    ldw r6, 0(sp)            # Load FIBONACCI(N-1) from the stack
    addi sp, sp, 4           # Restore stack pointer

    # Add the results of FIBONACCI(N-1) and FIBONACCI(N-2)
    add r2, r2, r6           # r2 = FIBONACCI(N-1) + FIBONACCI(N-2)

    # Restore return address (ra) from the stack
    ldw ra, 0(sp)            # Load return address (ra) from the stack
    addi sp, sp, 4           # Restore stack pointer
    ret                      # Return to the calling function

# Base Case: if N < 2, return N
BASE_CASE:
    mov r2, r4               # If N < 2, return N (r2 = r4)
    ldw ra, 0(sp)            # Restore return address (ra) from the stack
    addi sp, sp, 4           # Restore stack pointer
    ret                      # Return to the calling function

END:
    br END                   # Infinite loop (halt program)

# Data section
.data
N:
    .word 5                  # Example value of N (can be changed)
.end
