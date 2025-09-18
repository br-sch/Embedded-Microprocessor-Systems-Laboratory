/*
 * This program implements the Bubble Sort algorithm in assembly to sort a list of integers in descending order.
 * The list and its length are defined in the data section. The sorting is performed in-place.
 * The SWAP subroutine exchanges two elements if the first is smaller than the second.
 */
.text
.global _start

# Main program start
_start:
    movia r3, List          # Load the address of the List into r3
    ldw r4, 0(r3)           # Load the number of elements (first element of the list) into r4
    call BUBBLESORT         # Call the Bubble Sort subroutine
    END: br END                  # End of program

# Bubble Sort Subroutine
BUBBLESORT:
    subi r4, r4, 1          # r4 = number of elements - 1 (this is the number of comparisons needed)
 call LOOP1
 ret
 
LOOP1:
    movi r5, 0              # Initialize flag to 0 (no swaps yet)
    mov r6, r3              # r6 points to the start of the list (after the count)
 call LOOP2
 br LOOP1

LOOP2:
    addi r7, r6, 4          # r7 points to the first data element in the list (List + 1)
    ldw r8, 0(r7)           # Load element i into r8
    ldw r9, 4(r7)           # Load element i+1 into r9
    call SWAP               # Call SWAP to check and possibly swap r8 and r9
    beq r2, r0, NOSWAP      # If no swap happened, skip
    movi r5, 1              # Set flag to indicate a swap occurred
 br LOOP2

NOSWAP:
    addi r6, r6, 4          # Move to the next element in the list
    subi r4, r4, 1          # Decrement the element counter
    bgt r4, r0, LOOP2       # Continue until all elements are compared (r4 > 0)

    beq r5, r0, DONE        # If no swaps were made, sorting is done
    movia r4, List          # Reload the number of elements into r4
    ldw r4, 0(r4)           # Load the number of elements (first element of the list)
    subi r4, r4, 1          # r4 = number of elements - 1
    br LOOP1                # Repeat until no swaps are needed

DONE:
    br END           # Return to main program

# SWAP Subroutine: Swap elements if the first is smaller than the second
# Input: r8 = element i, r9 = element i+1
# Output: r2 = 1 if swap occurred, 0 otherwise
SWAP:
    blt r8, r9, DO_SWAP     # If r8 < r9, do the swap
    movi r2, 0              # No swap occurred
    ret                     # Return

DO_SWAP:
    stw r9, 0(r7)           # Store r9 (larger) at the position of r8
    stw r8, 4(r7)           # Store r8 (smaller) at the position of r9
    movi r2, 1              # Indicate that a swap occurred
    ret                     # Return


# Data section: the list to sort
.data
List:
    .word 11                # First word: the number of elements (not part of the list to sort)
    .word 10, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9
.end
