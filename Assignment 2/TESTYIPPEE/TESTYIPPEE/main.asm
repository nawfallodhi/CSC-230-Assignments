; a2-signalling.asm
; CSC 230: Fall 2022
;
; Student name:
; Student ID:
; Date of completed work:
;
; *******************************
; Code provided for Assignment #2
;
; Author: Mike Zastre (2022-Oct-15)
;
 
; This skeleton of an assembly-language program is provided to help you
; begin with the programming tasks for A#2. As with A#1, there are "DO
; NOT TOUCH" sections. You are *not* to modify the lines within these
; sections. The only exceptions are for specific changes changes
; announced on Brightspace or in written permission from the course
; instructor. *** Unapproved changes could result in incorrect code
; execution during assignment evaluation, along with an assignment grade
; of zero. ****

.include "m2560def.inc"
.cseg
.org 0

; ***************************************************
; **** BEGINNING OF FIRST "STUDENT CODE" SECTION ****
; ***************************************************

	; initializion code will need to appear in this
    ; section



; ***************************************************
; **** END OF FIRST "STUDENT CODE" SECTION **********
; ***************************************************

; ---------------------------------------------------
; ---- TESTING SECTIONS OF THE CODE -----------------
; ---- TO BE USED AS FUNCTIONS ARE COMPLETED. -------
; ---------------------------------------------------
; ---- YOU CAN SELECT WHICH TEST IS INVOKED ---------
; ---- BY MODIFY THE rjmp INSTRUCTION BELOW. --------
; -----------------------------------------------------

	rjmp test_part_d
	; Test code


test_part_a:
	ldi r16, 0b00100001
	rcall set_leds
	rcall delay_long

	clr r16
	rcall set_leds
	rcall delay_long

	ldi r16, 0b00111000
	rcall set_leds
	rcall delay_short

	clr r16
	rcall set_leds
	rcall delay_long

	ldi r16, 0b00100001
	rcall set_leds
	rcall delay_long

	clr r16
	rcall set_leds

	rjmp end


test_part_b:
	ldi r17, 0b00101010
	rcall slow_leds
	ldi r17, 0b00010101
	rcall slow_leds
	ldi r17, 0b00101010
	rcall slow_leds
	ldi r17, 0b00010101
	rcall slow_leds

	rcall delay_long
	rcall delay_long

	ldi r17, 0b00101010
	rcall fast_leds
	ldi r17, 0b00010101
	rcall fast_leds
	ldi r17, 0b00101010
	rcall fast_leds
	ldi r17, 0b00010101
	rcall fast_leds
	ldi r17, 0b00101010
	rcall fast_leds
	ldi r17, 0b00010101
	rcall fast_leds
	ldi r17, 0b00101010
	rcall fast_leds
	ldi r17, 0b00010101
	rcall fast_leds

	rjmp end

test_part_c:
	ldi r16, 0b11111000
	push r16
	rcall leds_with_speed
	pop r16

	ldi r16, 0b11011100
	push r16
	rcall leds_with_speed
	pop r16

	ldi r20, 0b00100000
test_part_c_loop:
	push r20
	rcall leds_with_speed
	pop r20
	lsr r20
	brne test_part_c_loop

	rjmp end


test_part_d:
	ldi r21, 'E'
	push r21
	rcall encode_letter
	pop r21
	push r25
	rcall leds_with_speed
	pop r25

	rcall delay_long

	ldi r21, 'A'
	push r21
	rcall encode_letter
	pop r21
	push r25
	rcall leds_with_speed
	pop r25

	rcall delay_long


	ldi r21, 'M'
	push r21
	rcall encode_letter
	pop r21
	push r25
	rcall leds_with_speed
	pop r25

	rcall delay_long

	ldi r21, 'H'
	push r21
	rcall encode_letter
	pop r21
	push r25
	rcall leds_with_speed
	pop r25

	rcall delay_long

	rjmp end


test_part_e:
	ldi r25, HIGH(WORD02 << 1)
	ldi r24, LOW(WORD02 << 1)
	rcall display_message
	rjmp end

end:
    rjmp end






; ****************************************************
; **** BEGINNING OF SECOND "STUDENT CODE" SECTION ****
; ****************************************************

set_leds:

	
	ldi r20, 0xFF
	out DDRB, r20
	sts DDRL, r20
	
	clr r17
	clr r18

    ; Leftmost
    mov r19, r16
	andi r19, 0b00100000
    cpi r19, 0b00100000
    brne skip_led1
    ori r17, 0b00000010

skip_led1:

    ; 2nd Leftmost
    mov r19, r16
	andi r19, 0b00010000
    cpi r19, 0b00010000
    brne skip_led2
    ori r17, 0b00001000

skip_led2:

    ; 3rd leftmost
    mov r19, r16
	andi r19, 0b00001000
    cpi r19, 0b00001000
    brne skip_led3
    ori r18, 0b00000010

skip_led3:

    ; 3rd rightmost
    mov r19, r16
	andi r19, 0b00000100
    cpi r19, 0b00000100
    brne skip_led4
    ori r18, 0b00001000

skip_led4:

    ; 2nd rightmost
    mov r19, r16
	andi r19, 0b00000010
    cpi r19, 0b00000010
    brne skip_led5
    ori r18, 0b00100000

skip_led5:

    ; Rightmost
    mov r19, r16
	andi r19, 0b00000001
    cpi r19, 0b00000001
    brne skip_led6
    ori r18, 0b10000000

skip_led6:

    out PORTB, r17
    sts PORTL, r18

    ret

slow_leds:

	mov r16, r17
	rcall set_leds
	rcall delay_long
	ldi r16, 0
	rcall set_leds
	
	ret


fast_leds:
	
	mov r16, r17
	rcall set_leds
	rcall delay_short
	ldi r16, 0
	rcall set_leds

	ret


leds_with_speed:

	push r28
	push r29
	push r16

	in r28, SPL
	in r29, SPH
	ldd r16, Y+6

	mov r19, r16
	andi r19, 0b11000000
    
	cpi r19, 0b11000000
    brne skip_to_slow

    cpi r19, 0b00000000
    brne skip_to_fast

	ret
	
skip_to_slow: nop
	mov r17, r16
	rcall slow_leds	
	rjmp cleanup
	
skip_to_fast: nop
	mov r17, r16
	rcall fast_leds

cleanup:
	pop r16
	pop r29
	pop r28
	ret


; Note -- this function will only ever be tested
; with upper-case letters, but it is a good idea
; to anticipate some errors when programming (i.e. by
; accidentally putting in lower-case letters). Therefore
; the loop does explicitly check if the hyphen/dash occurs,
; in which case it terminates with a code not found
; for any legal letter.

encode_letter:
    ; First, let's see what the stack pointer actually points to
    push r28
    push r29
	push r30
	push r31
    
    in r28, SPL    ; Get current stack pointer
    in r29, SPH
    
	ldd r16, Y+6
    
	ldi r30, low(PATTERNS << 1)
	ldi r31, high(PATTERNS << 1)

search_loop:
	lpm r17, Z+

	cpi r17, '-'
	breq not_found

	cp r17, r16
	breq found_letter

	adiw r30, 7
	rjmp search_loop

found_letter:
	clr r18
	lpm r17, Z+
	cpi r17, 'o'
	brne led1_off
    ori r18, 0b00100000
led1_off:

    ; LED 2 - bit 4
    lpm r17, Z+
    cpi r17, 'o'
    brne led2_off
    ori r18, 0b00010000
led2_off:

    ; LED 3 - bit 3
    lpm r17, Z+
    cpi r17, 'o'
    brne led3_off
    ori r18, 0b00001000
led3_off:

    ; LED 4 - bit 2
    lpm r17, Z+
    cpi r17, 'o'
    brne led4_off
    ori r18, 0b00000100
led4_off:

    ; LED 5 - bit 1
    lpm r17, Z+
    cpi r17, 'o'
    brne led5_off
    ori r18, 0b00000010
led5_off:

    ; LED 6 (rightmost) - bit 0
    lpm r17, Z+
    cpi r17, 'o'
    brne led6_off
    ori r18, 0b00000001
led6_off:

    ; Now get the speed and combine with pattern
    lpm r17, Z+     ; r17 = speed (1 or 2)
    
    ; Move LED pattern to final position (bits 5-0 stay as is)
    mov r25, r18    ; Start with LED pattern in bits 5-0
    
    ; Add speed bits according to leds_with_speed requirements:
    cpi r17, 1
    brne fast_speed
    ; Slow speed: set bits 7-6 to 0b11
    ori r25, 0b11000000
    rjmp speed_done
    
fast_speed:
    ; Fast speed: bits 7-6 remain 0b00 (already cleared)
    ; No action needed
    
speed_done:

not_found:
	pop r31
	pop r30
    pop r29
    pop r28
    ret

display_message:
	ret


; ****************************************************
; **** END OF SECOND "STUDENT CODE" SECTION **********
; ****************************************************




; =============================================
; ==== BEGINNING OF "DO NOT TOUCH" SECTION ====
; =============================================

; about one second
delay_long:
	push r16

	ldi r16, 14
delay_long_loop:
	rcall delay
	dec r16
	brne delay_long_loop

	pop r16
	ret


; about 0.25 of a second
delay_short:
	push r16

	ldi r16, 4
delay_short_loop:
	rcall delay
	dec r16
	brne delay_short_loop

	pop r16
	ret

; When wanting about a 1/5th of a second delay, all other
; code must call this function
;
delay:
	rcall delay_busywait
	ret


; This function is ONLY called from "delay", and
; never directly from other code. Really this is
; nothing other than a specially-tuned triply-nested
; loop. It provides the delay it does by virtue of
; running on a mega2560 processor.
;
delay_busywait:
	push r16
	push r17
	push r18

	ldi r16, 0x08
delay_busywait_loop1:
	dec r16
	breq delay_busywait_exit

	ldi r17, 0xff
delay_busywait_loop2:
	dec r17
	breq delay_busywait_loop1

	ldi r18, 0xff
delay_busywait_loop3:
	dec r18
	breq delay_busywait_loop2
	rjmp delay_busywait_loop3

delay_busywait_exit:
	pop r18
	pop r17
	pop r16
	ret


; Some tables

PATTERNS:
	; LED pattern shown from left to right: "." means off, "o" means
    ; on, 1 means long/slow, while 2 means short/fast.
	.db "A", "..oo..", 1
	.db "B", ".o..o.", 2
	.db "C", "o.o...", 1
	.db "D", ".....o", 1
	.db "E", "oooooo", 1
	.db "F", ".oooo.", 2
	.db "G", "oo..oo", 2
	.db "H", "..oo..", 2
	.db "I", ".o..o.", 1
	.db "J", ".....o", 2
	.db "K", "....oo", 2
	.db "L", "o.o.o.", 1
	.db "M", "oooooo", 2
	.db "N", "oo....", 1
	.db "O", ".oooo.", 1
	.db "P", "o.oo.o", 1
	.db "Q", "o.oo.o", 2
	.db "R", "oo..oo", 1
	.db "S", "....oo", 1
	.db "T", "..oo..", 1
	.db "U", "o.....", 1
	.db "V", "o.o.o.", 2
	.db "W", "o.o...", 2
	.db "W", "oo....", 2
	.db "Y", "..oo..", 2
	.db "Z", "o.....", 2
	.db "-", "o...oo", 1   ; Just in case!

WORD00: .db "HELLOWORLD", 0, 0
WORD01: .db "THE", 0
WORD02: .db "QUICK", 0
WORD03: .db "BROWN", 0
WORD04: .db "FOX", 0
WORD05: .db "JUMPED", 0, 0
WORD06: .db "OVER", 0, 0
WORD07: .db "THE", 0
WORD08: .db "LAZY", 0, 0
WORD09: .db "DOG", 0

; =======================================
; ==== END OF "DO NOT TOUCH" SECTION ====
; =======================================

