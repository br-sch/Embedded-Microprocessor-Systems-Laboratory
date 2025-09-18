/*
 * This program processes a list of 32-bit numbers and, for each number, calculates:
 * 1. The maximum number of consecutive '1' bits (ONES subroutine)
 * 2. The maximum number of consecutive '0' bits (ZEROES subroutine)
 * 3. The maximum number of consecutive alternating bits (ALTERNATE subroutine, e.g., 101010...)
 * It iterates through the list, updates the maximum found for each category, and then displays
 * the results on the 7-segment displays of the DE-series FPGA board.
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
beq r4, r0, DISPLAY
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

DISPLAY:
movia r8,0x10000020 # insert base address of HEX3䀀EX0 of your DE-series board here
mov r4, r10 # display r10 on HEX1-0
call DIVIDE # ones digit will be in r2; tens digit in r3
mov r4, r2 # pass ones digit to SEG7_CODE
call SEG7_CODE
mov r14, r2 # save bit code
mov r4, r3 # retrieve tens digit, pass to SEG7_CODE
call SEG7_CODE
slli r2, r2, 8
or r14, r14, r2 # bit code for tens j bit code for ones

mov r4, r11 # display r10 on HEX2-3
call DIVIDE # ones digit will be in r2; tens digit in r3
mov r4, r2 # pass ones digit to SEG7_CODE
call SEG7_CODE
slli r2, r2, 16
or r14, r14, r2 # save bit code
mov r4, r3 # retrieve tens digit, pass to SEG7_CODE
call SEG7_CODE
slli r2, r2, 24
or r14, r14, r2 # bit code for tens j bit code for ones
stw r14, (r8)

movia r8,0x10000030 # insert base address of HEX3䀀EX0 of your DE-series board here
mov r4, r12 # display r12 on HEX4-5
call DIVIDE # ones digit will be in r2; tens digit in r3
mov r4, r2 # pass ones digit to SEG7_CODE
call SEG7_CODE
mov r14, r2 # save bit code
mov r4, r3 # retrieve tens digit, pass to SEG7_CODE
call SEG7_CODE
slli r2, r2, 8
or r14, r14, r2 # bit code for tens j bit code for ones

stw r14, (r8)


END: br END /* Wait here */

/* --------------------------------------Functions Zone------------------------------------------------ */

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

/* Subroutine to perform the integer division r4 / 10.
* Returns: quotient in r3, and remainder in r2
*/
DIVIDE: mov r2, r4 # r2 will be the remainder
movi r5, 10 # divisor
movi r3, 0 # r3 will be the quotient
CONT: blt r2, r5, DIV_END
sub r2, r2, r5 # subtract the divisor, and ...
addi r3, r3, 1 # increment the quotient
br CONT
DIV_END: ret # quotient is in r3, remainder in r2

SEG7_CODE: movia r15, BIT_CODES # starting address of bit codes
add r15, r15, r4 # index into the bit codes
ldb r2, (r15) # read the bit code needed for our digit
ret

BIT_CODES: .byte 0b00111111, 0b00000110, 0b01011011, 0b01001111, 0b01100110
.byte 0b01101101, 0b01111101, 0b00000111, 0b01111111, 0b01100111
.skip 2 # pad with 2 bytes to maintain word alignment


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