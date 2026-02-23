; reset-rightmost.asm
; CSC 230: Fall 2022
;
; Code provided for Assignment #1
;
; Mike Zastre (2022-Sept-22)

; This skeleton of an assembly-language program is provided to help you
; begin with the programming task for A#1, part (b). In this and other
; files provided through the semester, you will see lines of code
; indicating "DO NOT TOUCH" sections. You are *not* to modify the
; lines within these sections. The only exceptions are for specific
; changes announced on conneX or in written permission from the course
; instructor. *** Unapproved changes could result in incorrect code
; execution during assignment evaluation, along with an assignment grade
; of zero. ****
;
; In a more positive vein, you are expected to place your code with the
; area marked "STUDENT CODE" sections.

; ==== BEGINNING OF "DO NOT TOUCH" SECTION ====
; Your task: You are to take the bit sequence stored in R16,
; and to reset the rightmost contiguous sequence of set
; by storing this new value in R25. For example, given
; the bit sequence 0b01011100, resetting the right-most
; contigous sequence of set bits will produce 0b01000000.
; As another example, given the bit sequence 0b10110110,
; the result will be 0b10110000.
;
; Your solution must work, of course, for bit sequences other
; than those provided in the example. (How does your
; algorithm handle a value with no set bits? with all set bits?)

; ANY SIGNIFICANT IDEAS YOU FIND ON THE WEB THAT HAVE HELPED
; YOU DEVELOP YOUR SOLUTION MUST BE CITED AS A COMMENT (THAT
; IS, WHAT THE IDEA IS, PLUS THE URL).

    .cseg
    .org 0

; ==== END OF "DO NOT TOUCH" SECTION ==========

	;ldi R16, 0b01011100
	;ldi R16, 0b10110110
	ldi R16, 0b10101010

	; THE RESULT **MUST** END UP IN R25

; **** BEGINNING OF "STUDENT CODE" SECTION **** 

; Your solution here.

	cpi r16, 0			; check if all bits set to 0 (special case1)
	breq case1	   
	cpi r16, 0b11111111 ; check if all bits set to 1 (special case2)
	breq case2
	
	mov r17,r16		; x
	neg r17			; -x
	and r17, r16

	mov r18, r16
	add r18, r17

	mov r25, r16
	and r25, r18
	rjmp done
	
	case1:
		ldi r25, 0
		rjmp done
	
	case2:
		ldi r25, 0
		rjmp done

	done:

	/*
		
		https://stackoverflow.com/questions/31393100/how-to-get-position-of-right-most-set-bit-in-c

		Idea is that isolating the lowest set bit ( x & -x) finds the right most 1 using twos-compliment, 
		regardless of whether its the start of the contigious 1s. adding the result to 
		the original x flips the lowest bit, resetting the contigious 1s to zero. then adding that 
		to the original once again resets the non-contigious ones. Took lots of trial and error.

	*/


; **** END OF "STUDENT CODE" SECTION ********** 



; ==== BEGINNING OF "DO NOT TOUCH" SECTION ====
reset_rightmost_stop:
    rjmp reset_rightmost_stop


; ==== END OF "DO NOT TOUCH" SECTION ==========
