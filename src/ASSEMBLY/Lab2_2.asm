/* 
 * This program processes a list of 32-bit numbers and, for each number, calculates:
 * 1. The maximum number of consecutive '1' bits (ONES subroutine)
 * 2. The maximum number of consecutive '0' bits (ZEROES subroutine)
 * 3. The maximum number of consecutive alternating bits (ALTERNATE subroutine, e.g., 101010...)
 * It iterates through the list, updates the maximum found for each category, and halts at the end.
 * The numbers to be tested are defined in the TEST_NUM section.
 */

.text
.global _start
_start:
mov r3, r0 /* init word counter */
mov r10, r0 /* init '1' result */
mov r11, r0 /* init '0' result */
mov r12, r0 /* init alternate */

LOOP1:
ldw r4, TEST_NUM(r3) /* Load the data into r4 */
beq r4, r0, END
mov r2, r0 /* r2 will hold the result */
call ONES
cmpgtu r9, r2, r10 /* Compare if new result is higher */
beq r9, r0, LOOP2
mov r10, r2 
LOOP2:
ldw r4, TEST_NUM(r3) /* Load the data into r4 */
call ZEROES
cmpgtu r9, r2, r11 /* Compare if new result is higher */
beq r9, r0, LOOP3
mov r11, r2 
LOOP3:
ldw r4, TEST_NUM(r3) /* Load the data into r4 */
call ALTERNATE
cmpgtu r9, r2, r12 /* Compare if new result is higher */
beq r9, r0, NO_STORE
mov r12, r2 
NO_STORE:
addi r3, r3, 4 /* move to the next word */
br LOOP1

END: br END /* Wait here */

ONES:
mov r2, r0 /* init counter */
LOOP_ONES: 
beq r4, r0, ONES_END /* Loop until r9 contains no more 1s */
srli r5, r4, 0x01 /* Count the 1s by shifting the number and */
and r4, r4, r5 /* ANDing it with the shifted result */
addi r2, r2, 0x01 /* Increment the counter */
br LOOP_ONES
ONES_END: ret

ZEROES:
movia r5, 0xFFFFFFFF  /* Load r5 with 0xFFFFFFFF (all 1s) */
xor r4, r4, r5        /* Invert r4 by XORing with all 1s */
mov r2, r0 /* init counter */
LOOP_ZEROES: 
beq r4, r0, ZEROES_END /* Loop until r9 contains no more 1s */
srli r5, r4, 0x01 /* Count the 1s by shifting the number and */
and r4, r4, r5 /* ANDing it with the shifted result */
addi r2, r2, 0x01 /* Increment the counter */
br LOOP_ZEROES
ZEROES_END: ret

ALTERNATE:
movia r5, 0xAAAAAAAA /* Load alternating pattern 101010... into r11 */
xor r4, r4, r5       /* XOR r4 with alternating pattern */
mov r2, r0 /* init counter */
LOOP_ALTERNATE: 
beq r4, r0, ALTERNATE_END /* Loop until r9 contains no more 1s */
srli r5, r4, 0x01 /* Count the 1s by shifting the number and */
and r4, r4, r5 /* ANDing it with the shifted result */
addi r2, r2, 0x01 /* Increment the counter */
br LOOP_ALTERNATE
ALTERNATE_END: ret

TEST_NUM:
.word 0x3fabedef /* The number to be tested */
.word 0x4c5eade2
.word 0x015bf4ba
.word 0x00affaba
.word 0x000fca35
.word 0xcc56ab2f
.word 0x1256abcc
.word 0xfab511ad
.word 0x3dbc231b
.word 0x0
.end

