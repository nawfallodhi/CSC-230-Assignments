;
; a3part-D.asm
;
; Part D of assignment #3
;
;
; Student name: Nawfal Lodhi
; Student ID: V01075337
; Date of completed work:
;
; **********************************
; Code provided for Assignment #3
;
; Author: Mike Zastre (2022-Nov-05)
;
; This skeleton of an assembly-language program is provided to help you 
; begin with the programming tasks for A#3. As with A#2 and A#1, there are
; "DO NOT TOUCH" sections. You are *not* to modify the lines within these
; sections. The only exceptions are for specific changes announced on
; Brightspace or in written permission from the course instruction.
; *** Unapproved changes could result in incorrect code execution
; during assignment evaluation, along with an assignment grade of zero. ***
;


; =============================================
; ==== BEGINNING OF "DO NOT TOUCH" SECTION ====
; =============================================
;
; In this "DO NOT TOUCH" section are:
; 
; (1) assembler direction setting up the interrupt-vector table
;
; (2) "includes" for the LCD display
;
; (3) some definitions of constants that may be used later in
;     the program
;
; (4) code for initial setup of the Analog-to-Digital Converter
;     (in the same manner in which it was set up for Lab #4)
;
; (5) Code for setting up three timers (timers 1, 3, and 4).
;
; After all this initial code, your own solutions's code may start
;

.cseg
.org 0
	jmp reset

; Actual .org details for this an other interrupt vectors can be
; obtained from main ATmega2560 data sheet
;
.org 0x22
	jmp timer1

; This included for completeness. Because timer3 is used to
; drive updates of the LCD display, and because LCD routines
; *cannot* be called from within an interrupt handler, we
; will need to use a polling loop for timer3.
;
; .org 0x40
;	jmp timer3

.org 0x54
	jmp timer4

.include "m2560def.inc"
.include "lcd.asm"

.cseg
#define CLOCK 16.0e6
#define DELAY1 0.01
#define DELAY3 0.1
#define DELAY4 0.5

#define BUTTON_RIGHT_MASK 0b00000001	
#define BUTTON_UP_MASK    0b00000010
#define BUTTON_DOWN_MASK  0b00000100
#define BUTTON_LEFT_MASK  0b00001000

#define BUTTON_RIGHT_ADC  0x032
#define BUTTON_UP_ADC     0x0b0   ; was 0x0c3
#define BUTTON_DOWN_ADC   0x160   ; was 0x17c
#define BUTTON_LEFT_ADC   0x22b
#define BUTTON_SELECT_ADC 0x316

.equ PRESCALE_DIV=1024   ; w.r.t. clock, CS[2:0] = 0b101

; TIMER1 is a 16-bit timer. If the Output Compare value is
; larger than what can be stored in 16 bits, then either
; the PRESCALE needs to be larger, or the DELAY has to be
; shorter, or both.
.equ TOP1=int(0.5+(CLOCK/PRESCALE_DIV*DELAY1))
.if TOP1>65535
.error "TOP1 is out of range"
.endif

; TIMER3 is a 16-bit timer. If the Output Compare value is
; larger than what can be stored in 16 bits, then either
; the PRESCALE needs to be larger, or the DELAY has to be
; shorter, or both.
.equ TOP3=int(0.5+(CLOCK/PRESCALE_DIV*DELAY3))
.if TOP3>65535
.error "TOP3 is out of range"
.endif

; TIMER4 is a 16-bit timer. If the Output Compare value is
; larger than what can be stored in 16 bits, then either
; the PRESCALE needs to be larger, or the DELAY has to be
; shorter, or both.
.equ TOP4=int(0.5+(CLOCK/PRESCALE_DIV*DELAY4))
.if TOP4>65535
.error "TOP4 is out of range"
.endif

reset:
; ***************************************************
; **** BEGINNING OF FIRST "STUDENT CODE" SECTION ****
; ***************************************************

; Anything that needs initialization before interrupts
; start must be placed here.

.def DATAH=r25  ;DATAH:DATAL  store 10 bits data from ADC
.def DATAL=r24
.def BOUNDARY_H=r1  ;hold high byte value of the threshold for button
.def BOUNDARY_L=r0  ;hold low byte value of the threshold for button, r1:r0

.equ LIMIT = 900

	ldi r16, low(RAMEND)    ; initializing stack pointer
	out SPL, r16
	ldi r17, high(RAMEND)
	out SPH, r17
	
	ldi r16, 0
	sts CURRENT_CHAR_INDEX, r16

	ldi r18,0						; initializing the TOP_LINE_CONTENT bytes to ' ' 
	ldi r16, ' '
	ldi ZH, high(TOP_LINE_CONTENT)
	ldi ZL, low(TOP_LINE_CONTENT)
top_line_init_loop:
	st Z, r16
	adiw ZH:ZL, 1
	inc r18
	cpi r18, 15
	brne top_line_init_loop

										; initializing the CURRENT_CHARSET_INDEX bytes to 0 so the char incrementation starts from zero for the first time the col is accessed 
	ldi r18,0
	ldi r16, 0
	ldi ZH, high(CURRENT_CHARSET_INDEX)
	ldi ZL, low(CURRENT_CHARSET_INDEX)
charset_index_init_loop:
	st Z, r16
	adiw ZH:ZL, 1
	inc r18
	cpi r18, 15
	brne charset_index_init_loop

	clr r16
	clr r17
	clr r18


; ***************************************************
; ******* END OF FIRST "STUDENT CODE" SECTION *******
; ***************************************************

; =============================================
; ====  START OF "DO NOT TOUCH" SECTION    ====
; =============================================

	; initialize the ADC converter (which is needed
	; to read buttons on shield). Note that we'll
	; use the interrupt handler for timer 1 to
	; read the buttons (i.e., every 10 ms)
	;
	ldi temp, (1 << ADEN) | (1 << ADPS2) | (1 << ADPS1) | (1 << ADPS0)
	sts ADCSRA, temp
	ldi temp, (1 << REFS0)
	sts ADMUX, r16

	; Timer 1 is for sampling the buttons at 10 ms intervals.
	; We will use an interrupt handler for this timer.
	ldi r17, high(TOP1)
	ldi r16, low(TOP1)
	sts OCR1AH, r17
	sts OCR1AL, r16
	clr r16
	sts TCCR1A, r16
	ldi r16, (1 << WGM12) | (1 << CS12) | (1 << CS10)
	sts TCCR1B, r16
	ldi r16, (1 << OCIE1A)
	sts TIMSK1, r16

	; Timer 3 is for updating the LCD display. We are
	; *not* able to call LCD routines from within an 
	; interrupt handler, so this timer must be used
	; in a polling loop.
	ldi r17, high(TOP3)
	ldi r16, low(TOP3)
	sts OCR3AH, r17
	sts OCR3AL, r16
	clr r16
	sts TCCR3A, r16
	ldi r16, (1 << WGM32) | (1 << CS32) | (1 << CS30)
	sts TCCR3B, r16
	; Notice that the code for enabling the Timer 3
	; interrupt is missing at this point.

	; Timer 4 is for updating the contents to be displayed
	; on the top line of the LCD.
	ldi r17, high(TOP4)
	ldi r16, low(TOP4)
	sts OCR4AH, r17
	sts OCR4AL, r16
	clr r16
	sts TCCR4A, r16
	ldi r16, (1 << WGM42) | (1 << CS42) | (1 << CS40)
	sts TCCR4B, r16
	ldi r16, (1 << OCIE4A)
	sts TIMSK4, r16

	sei

; =============================================
; ====    END OF "DO NOT TOUCH" SECTION    ====
; =============================================

; ****************************************************
; **** BEGINNING OF SECOND "STUDENT CODE" SECTION ****
; ****************************************************

start:
	rcall lcd_init  ;initialize lcd


	polling_loop:
		in temp, TIFR3							;checking if the OCF3A bit is set to 1 in TIFR3
		sbrs temp, OCF3A						; if set skip next instruction otherwise keep looping back to check
		rjmp polling_loop

		ldi temp, (1 << OCF3A)					;resetting bit for next loop
		out TIFR3, temp

		lds r20, LAST_BUTTON_PRESSED			; storing value for last pressed
		lds r21, BUTTON_IS_PRESSED				; storing value for if button pressed or not

		cpi r21,0								
		breq no_button

		cpi r20, 1
		breq right_button

		cpi r20, 2
		breq left_button

		cpi r20,3
		breq up_button

		cpi r20,4
		breq down_button

	no_button:
		rcall display_dash						;calling custom function to display dash
		rjmp polling_loop

	right_button:			
		ldi r17, 1								;hardcoded coordinates on the avr lcd board
		ldi r18, 3
		push r17
		push r18
		rcall lcd_gotoxy
		pop r18
		pop r17
	
		ldi r17, 'R'
		rcall display_char_lcd					; display value in TOP_LINE_CONTENT
		rcall clear_board						; clear board except top_line_content
		rcall display_star						; display asterisk custom function
		rjmp polling_loop

	left_button:
		ldi r17, 1
		ldi r18, 0
		push r17
		push r18
		rcall lcd_gotoxy
		pop r18
		pop r17
	
		ldi r17, 'L'
		rcall display_char_lcd
		rcall clear_board
		rcall display_star
		rjmp polling_loop

	up_button:					;index 3 for timer 4
		ldi r17, 1
		ldi r18, 2
		push r17
		push r18
		rcall lcd_gotoxy
		pop r18
		pop r17
	
		ldi r17, 'U'
		rcall display_char_lcd
		rcall display_char_top_row
		rcall clear_board
		rcall display_star
		rjmp polling_loop

	down_button:				;index 4 for timer 4
		ldi r17, 1
		ldi r18, 1
		push r17
		push r18
		rcall lcd_gotoxy
		pop r18
		pop r17
	
		ldi r17, 'D'
		rcall display_char_lcd
		rcall display_char_top_row
		rcall clear_board
		rcall display_star
		rjmp polling_loop

;helper functions to avoid rewriting code
display_dash:
	rcall set_cursor_bottom_left
	ldi r17, '-'
	rcall display_char_lcd
	ret

set_cursor_bottom_left:
	ldi r17, 1
	ldi r18, 15
	push r17
	push r18
	rcall lcd_gotoxy
	pop r18
	pop r17
	ret

display_char_lcd:
	push r17
	rcall lcd_putchar
	pop r17
	ret

display_star:
	rcall set_cursor_bottom_left
	ldi r17, '*'
	rcall display_char_lcd
	ret

clear_board:
	push r16
	push r17 
	push r18 
	push r19
	push r20

	mov r20, r18; holds row of variable
	ldi r17,1  ;fixed index of col
	ldi r18,0 ; holds row index

	clear_loop:
		push r17
		push r18
		rcall lcd_gotoxy
		pop r18
		pop r17

		cp r18, r20
		breq skip_letter

		ldi r16, ' '
		push r16
		rcall lcd_putchar
		pop r16
	
	skip_letter:
		inc r18    ; row index
		cpi r18, 15 ; compare with max-1 as dont want to change last value (15)
		breq continue
		rjmp clear_loop
	
	continue:

		pop r20
		pop r19
		pop r18
		pop r17
		pop r16
		ret

display_char_top_row:						;function to display hex char in first row
	push r16
	push r17
	push r18

	ldi r17,0
	lds r18, CURRENT_CHAR_INDEX
	;ldi r18,0
	
	push r17
	push r18
	rcall lcd_gotoxy
	pop r18
	pop r17
	;;;;;;;;;;;;;;;;;;
	ldi ZH, high(TOP_LINE_CONTENT)
	ldi ZL, low(TOP_LINE_CONTENT)
	add ZL, r18
	ldi r17, 0       
	adc ZH, r17

	ld r17, Z
	rcall display_char_lcd

	pop r18
	pop r17
	pop r16
	ret

stop:
	rjmp stop


timer1:
	push r17
	in r17, SREG
	push r17
	push r23
	push r25

	lds r17, ADCSRA
	ori r17, 0x40
	sts	ADCSRA, r17

	wait:
		lds r17, ADCSRA
		andi r17, 0x40
		brne wait

		clr r23
		; read the value and store the 10-bit result
		lds DATAL, ADCL
		lds DATAH, ADCH

	check_none:
		ldi r17, low(LIMIT);
		mov BOUNDARY_L, r17
		ldi r17, high(LIMIT)
		mov BOUNDARY_H, r17

		cp DATAL, BOUNDARY_L
		cpc DATAH, BOUNDARY_H
		brsh skip		

	check_R:
		ldi r17, low(BUTTON_RIGHT_ADC);
		mov BOUNDARY_L, r17
		ldi r17, high(BUTTON_RIGHT_ADC)
		mov BOUNDARY_H, r17

		cp DATAL, BOUNDARY_L
		cpc DATAH, BOUNDARY_H
		brsh check_U
		ldi r23,1
		ldi r25,1
		sts LAST_BUTTON_PRESSED, r25
		rjmp skip

	check_U:
		ldi r17, low(BUTTON_UP_ADC);
		mov BOUNDARY_L, r17
		ldi r17, high(BUTTON_UP_ADC)
		mov BOUNDARY_H, r17

		cp DATAL, BOUNDARY_L
		cpc DATAH, BOUNDARY_H
		brsh check_D
		ldi r23,1
		ldi r25,3
		sts LAST_BUTTON_PRESSED, r25
		rjmp skip

	check_D:
		ldi r17, low(BUTTON_DOWN_ADC);
		mov BOUNDARY_L, r17
		ldi r17, high(BUTTON_DOWN_ADC)
		mov BOUNDARY_H, r17

		cp DATAL, BOUNDARY_L
		cpc DATAH, BOUNDARY_H
		brsh check_L
		ldi r23,1
		ldi r25,4
		sts LAST_BUTTON_PRESSED, r25
		rjmp skip

	check_L:
		ldi r17, low(BUTTON_LEFT_ADC);
		mov BOUNDARY_L, r17
		ldi r17, high(BUTTON_LEFT_ADC)
		mov BOUNDARY_H, r17

		cp DATAL, BOUNDARY_L
		cpc DATAH, BOUNDARY_H
		brsh skip
		ldi r23,1
		ldi r25,2
		sts LAST_BUTTON_PRESSED, r25
		rjmp skip

	skip:	
		sts BUTTON_IS_PRESSED, r23

		pop r25
		pop r23
		pop r17
		out SREG, r17
		pop r17

		reti

; timer3:
;
; Note: There is no "timer3" interrupt handler as you must use
; timer3 in a polling style (i.e. it is used to drive the refreshing
; of the LCD display, but LCD functions cannot be called/used from
; within an interrupt handler).


timer4:
	push ZL
	push ZH
	push r16
	push r17
	in r17, SREG
	push r17
	push r18
	push r19
	push r20
	push r21
	push r22
	push r23
	push r24

	lds r17, BUTTON_IS_PRESSED
	cpi r17, 1
	brne skip_timer4

	
	ldi ZH, high(AVAILABLE_CHARSET << 1)
	ldi ZL, low(AVAILABLE_CHARSET << 1)

	clr r20						;search counter 
	clr r19						;counter to hold length of string/database of values
	check_length_of_dataset:
		lpm r18, Z+
		cpi r18, '_'
		breq check_up_or_down

		inc r19
		rjmp check_length_of_dataset

	check_up_or_down:
		lds r21, LAST_BUTTON_PRESSED
		cpi r21, 3						; 3 correlates to up
		breq up_pressed

		lds r21, LAST_BUTTON_PRESSED
		cpi r21,4						; 4 correlates down
		breq down_pressed

	check_left_or_right:
		lds r21, LAST_BUTTON_PRESSED
		cpi r21, 1						; 1 correlates to right
		breq right_pressed_jump

		lds r21, LAST_BUTTON_PRESSED
		cpi r21, 2						; 2 correlates to left
		breq left_pressed_jump			;relative branch out of reach so branching to a temp location to then jump to the final destination
	
	skip_timer4:	
		
		pop r24
		pop r23
		pop r22
		pop r21
		pop r20
		pop r19
		pop r18
		pop r17
		out SREG, r17
		pop r17
		pop r16
		pop ZH
		pop ZL
		reti

	up_pressed:

		lds r22, CURRENT_CHAR_INDEX       
		ldi ZH, high(CURRENT_CHARSET_INDEX)				;accessing the index of character array for the specific column
		ldi ZL, low(CURRENT_CHARSET_INDEX)
		add ZL, r22
		ldi r23, 0
		adc ZH, r23
		ld r16, Z

		clr r20									;clear search counter
		;lds r16, CURRENT_CHARSET_INDEX			;current index
		cp r16, r19								;compare with length
		breq reset_end_reached					;if equal then reset to start

		ldi ZH, high(AVAILABLE_CHARSET << 1)
		ldi ZL, low(AVAILABLE_CHARSET << 1)

		increment_char:
			lpm r18, Z+
			cp r20, r16
			breq upchar_found
			inc r20
			rjmp increment_char

		reset_end_reached:
			clr r16
			clr r20
			ldi ZH, high(AVAILABLE_CHARSET << 1)
			ldi ZL, low(AVAILABLE_CHARSET << 1)
			lpm r18, Z 

		upchar_found:
			;sts TOP_LINE_CONTENT, r18						;storing the character for the specific column in the array
			lds r22, CURRENT_CHAR_INDEX
			ldi ZH, high(TOP_LINE_CONTENT)
			ldi ZL, low(TOP_LINE_CONTENT)
			add ZL, r22
			ldi r23, 0       
			adc ZH, r23
			st Z, r18


			inc r16

			ldi ZH, high(CURRENT_CHARSET_INDEX)				;storing the char_index for the specific column in the array
			ldi ZL, low(CURRENT_CHARSET_INDEX)
			add ZL, r22
			ldi r23, 0
			adc ZH, r23
			st Z, r16                        ; store charset index
			;sts CURRENT_CHARSET_INDEX, r16
			rjmp skip_timer4

	right_pressed_jump:
		rjmp right_pressed

	left_pressed_jump:							; temp jump location
		rjmp left_pressed
	
	down_pressed:
		lds r22, CURRENT_CHAR_INDEX				; r22 = column
		ldi ZH, high(CURRENT_CHARSET_INDEX)
		ldi ZL, low(CURRENT_CHARSET_INDEX)
		add ZL, r22
		ldi r23, 0
		adc ZH, r23
		ld r16, Z

		clr r20
		;lds r16, CURRENT_CHARSET_INDEX			;current index
		cpi r16, 0								;compare with length
		breq opposite_reset_end_reached			;if equal then reset to start

		ldi ZH, high(AVAILABLE_CHARSET << 1)
		ldi ZL, low(AVAILABLE_CHARSET << 1)


		decrement_char:
			dec ZL
			lpm r18, Z
			cp r20, r16
			breq downchar_found
			dec r20
			rjmp decrement_char

		opposite_reset_end_reached:
			ldi ZH, high(AVAILABLE_CHARSET << 1)
			ldi ZL, low(AVAILABLE_CHARSET << 1)
			lpm r18, Z
			inc r20

		downchar_found:
			;sts TOP_LINE_CONTENT, r18
			lds r22, CURRENT_CHAR_INDEX
			ldi ZH, high(TOP_LINE_CONTENT)
			ldi ZL, low(TOP_LINE_CONTENT)
			add ZL, r22
			ldi r23, 0
			adc ZH, r23
			st Z, r18   


			dec r20

			ldi ZH, high(CURRENT_CHARSET_INDEX)
			ldi ZL, low(CURRENT_CHARSET_INDEX)
			add ZL, r22
			ldi r23, 0
			adc ZH, r23
			st Z, r20                        ; store charset index

			;sts CURRENT_CHARSET_INDEX, r20
			rjmp skip_timer4

	right_pressed:
		lds r16, CURRENT_CHAR_INDEX

		cycle_right:
			cpi r16, 15				;compare with end row/last value
			breq end_reached
			inc r16
			rjmp store_value
	
		end_reached:
			ldi r16, 15		

		store_value:
			sts CURRENT_CHAR_INDEX, r16
			;clr r20							;clear the current index to the start for switching to the right and left
			;sts CURRENT_CHARSET_INDEX, r20			; old code
			ldi ZH, high(CURRENT_CHARSET_INDEX)
			ldi ZL, low(CURRENT_CHARSET_INDEX)
			add ZL, r16
			ldi r23, 0
			adc ZH, r23
			ld r16, Z   

			rjmp skip_timer4
			
		
	left_pressed:
		lds r16, CURRENT_CHAR_INDEX

		cycle_left:
			cpi r16, 0				;compare with end row/last value
			breq start_reached
			dec r16
			rjmp store_value2
	
		start_reached:
			ldi r16, 0

		store_value2:
			sts CURRENT_CHAR_INDEX, r16
			;clr r20
			;sts CURRENT_CHARSET_INDEX, r20
			ldi ZH, high(CURRENT_CHARSET_INDEX)
			ldi ZL, low(CURRENT_CHARSET_INDEX)
			add ZL, r16
			ldi r23, 0
			adc ZH, r23
			ld r16, Z   

			rjmp skip_timer4

; ****************************************************
; ******* END OF SECOND "STUDENT CODE" SECTION *******
; ****************************************************


; =============================================
; ==== BEGINNING OF "DO NOT TOUCH" SECTION ====
; =============================================

; r17:r16 -- word 1
; r19:r18 -- word 2
; word 1 < word 2? return -1 in r25
; word 1 > word 2? return 1 in r25
; word 1 == word 2? return 0 in r25
;
compare_words:
	; if high bytes are different, look at lower bytes
	cp r17, r19
	breq compare_words_lower_byte

	; since high bytes are different, use these to
	; determine result
	;
	; if C is set from previous cp, it means r17 < r19
	; 
	; preload r25 with 1 with the assume r17 > r19
	ldi r25, 1
	brcs compare_words_is_less_than
	rjmp compare_words_exit

compare_words_is_less_than:
	ldi r25, -1
	rjmp compare_words_exit

compare_words_lower_byte:
	clr r25
	cp r16, r18
	breq compare_words_exit

	ldi r25, 1
	brcs compare_words_is_less_than  ; re-use what we already wrote...

compare_words_exit:
	ret

.cseg
AVAILABLE_CHARSET: .db "0123456789abcdef_", 0


.dseg

BUTTON_IS_PRESSED: .byte 1			; updated by timer1 interrupt, used by LCD update loop
LAST_BUTTON_PRESSED: .byte 1        ; updated by timer1 interrupt, used by LCD update loop

TOP_LINE_CONTENT: .byte 16			; updated by timer4 interrupt, used by LCD update loop
CURRENT_CHARSET_INDEX: .byte 16		; updated by timer4 interrupt, used by LCD update loop
CURRENT_CHAR_INDEX: .byte 1			; ; updated by timer4 interrupt, used by LCD update loop


; =============================================
; ======= END OF "DO NOT TOUCH" SECTION =======
; =============================================


; ***************************************************
; **** BEGINNING OF THIRD "STUDENT CODE" SECTION ****
; ***************************************************

.dseg

CHARSET_INDEX_PER_COL: .byte 16

; If you should need additional memory for storage of state,
; then place it within the section. However, the items here
; must not be simply a way to replace or ignore the memory
; locations provided up above.


; ***************************************************
; ******* END OF THIRD "STUDENT CODE" SECTION *******
; ***************************************************
