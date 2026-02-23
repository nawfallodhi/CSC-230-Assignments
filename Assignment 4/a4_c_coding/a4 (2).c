/* a4.c
 * CSC Fall 2022
 * 
 * Student name: Nawfal Lodhi	
 * Student UVic ID:	V01075337
 * Date of completed work:
 *
 *
 * Code provided for Assignment #4
 *
 * Author: Mike Zastre (2022-Nov-22)
 *
 * This skeleton of a C language program is provided to help you
 * begin the programming tasks for A#4. As with the previous
 * assignments, there are "DO NOT TOUCH" sections. You are *not* to
 * modify the lines within these section.
 *
 * You are also NOT to introduce any new program-or file-scope
 * variables (i.e., ALL of your variables must be local variables).
 * YOU MAY, however, read from and write to the existing program- and
 * file-scope variables. Note: "global" variables are program-
 * and file-scope variables.
 *
 * UNAPPROVED CHANGES to "DO NOT TOUCH" sections could result in
 * either incorrect code execution during assignment evaluation, or
 * perhaps even code that cannot be compiled.  The resulting mark may
 * be zero.
 */


/* =============================================
 * ==== BEGINNING OF "DO NOT TOUCH" SECTION ====
 * =============================================
 */

#define __DELAY_BACKWARD_COMPATIBLE__ 1
#define F_CPU 16000000UL

#include <avr/io.h>
#include <avr/interrupt.h>
#include <util/delay.h>

#define DELAY1 0.000001
#define DELAY3 0.01

#define PRESCALE_DIV1 8
#define PRESCALE_DIV3 64
#define TOP1 ((int)(0.5 + (F_CPU/PRESCALE_DIV1*DELAY1))) 
#define TOP3 ((int)(0.5 + (F_CPU/PRESCALE_DIV3*DELAY3)))

#define PWM_PERIOD ((long int)500)

volatile long int count = 0;
volatile long int slow_count = 0;


ISR(TIMER1_COMPA_vect) {
	count++;
}


ISR(TIMER3_COMPA_vect) {
	slow_count += 5;
}

/* =======================================
 * ==== END OF "DO NOT TOUCH" SECTION ====
 * =======================================
 */


/* *********************************************
 * **** BEGINNING OF "STUDENT CODE" SECTION ****
 * *********************************************
 */

void led_state(uint8_t LED, uint8_t state) {
	DDRL = 0xFF;
	
	if(state == 1){
		switch(LED){
			case 3:
				PORTL |= 0b00000010;
				break;
			case 2:
				PORTL |= 0b00001000;
				break;
			case 1:
				PORTL |= 0b00100000;
				break;
			case 0:
				PORTL |= 0b10000000;
				break;
			default:
				break; 
		}
	} else if(state == 0){
		switch(LED){
			case 3:
				PORTL &= 0b11111101;
				break;
			case 2:
				PORTL &= 0b11110111;
				break;
			case 1:
				PORTL &= 0b11011111;
				break;
			case 0:
				PORTL &= 0b01111111;
				break;
			default:
				break;
		}
	} else{
		return;
	}
}



void SOS() {
    uint8_t light[] = {
        0x1, 0, 0x1, 0, 0x1, 0,
        0xf, 0, 0xf, 0, 0xf, 0,
        0x1, 0, 0x1, 0, 0x1, 0,
        0x0
    };

    int duration[] = {
        100, 250, 100, 250, 100, 500,
        250, 250, 250, 250, 250, 500,
        100, 250, 100, 250, 100, 250,
        250
    };

	int length = 19;
	
	for(int i=0;i<length;++i){	
		if(light[i] == 0x1){
			led_state(0,1);
			_delay_ms(duration[i]);	
		} else if(light[i] == 0xf){
			for(int j=0;j<4;j++){
				led_state(j, 1);
			}
			_delay_ms(duration[i]);
		} else{
			for(int k=0;k<4;k++){
				led_state(k, light[i]);
			}
			_delay_ms(duration[i]);
		}
	}
	return;
}


void glow(uint8_t LED, float brightness) {
	long int threshold = (long int)(PWM_PERIOD * brightness);
	int led_init_state = 0; //off is 0, 1 is on
	while(1) {
		if(count< threshold && led_init_state == 0){
			led_state(LED, 1);
			led_init_state = 1;
		} else if(count<PWM_PERIOD && led_init_state == 1){
			led_state(LED,0);
			led_init_state =0;
		} else if(count>PWM_PERIOD){
			count=0;
			if(led_init_state == 0){
				led_state(LED,1);
				led_init_state=1;	
			}
		}
	}
}



void pulse_glow(uint8_t LED) {
	float threshold = 0; //initialized as 0, will vary
	int led_init_state = 0; //off is 0, 1 is on
	long int last_slow_count = slow_count;
	float direction_of_change = 1; //initially 1
	
	while(1) {
		if(slow_count != last_slow_count){					//comparing the slow count counter with itself
			last_slow_count = slow_count;					//storing it again for next comparison
			
			threshold += (float)(direction_of_change*0.47);	//increase value for shorter pulse
			if(threshold>=PWM_PERIOD){
				threshold=PWM_PERIOD;
				direction_of_change=-1;
			}else if(threshold<=0){
				threshold=0;
				direction_of_change=1;
			}
		}
		
		if(count< threshold && led_init_state == 0){
			led_state(LED, 1);
			led_init_state = 1;
		} else if(count<PWM_PERIOD && led_init_state == 1){
			led_state(LED,0);
			led_init_state =0;
		}else if(count>=PWM_PERIOD){
			count=0;
		}
	}
}

void light_show() {
    uint8_t light[] = {
	    0xf, 0, 0xf, 0, 0xf, 0,
	    0x6, 0, 0x9, 0, 0xf, 0,
	    0xf, 0, 0xf, 0, 0x9, 0,
	    0x6, 0, 0x8, 0xc, 0x6, 0x3,
	    0x1, 0x3, 0x6, 0xc, 0x8, 0xc,
	    0x6, 0x3, 0x1, 0x3, 0x6, 0,
	    0xf, 0, 0xf, 0, 0x6, 0, 0x6, 0
    };

	int duration[] = {
		100, 250, 100, 250, 100, 250,
		250, 250, 250, 250, 250, 500,
		100, 250, 100, 250, 100, 250,
		250, 250, 250, 250, 250, 250,
		250, 250, 250, 250, 250, 250,
		250, 250, 250, 250, 250, 250,
		250, 250, 250, 250, 250, 250,
		250, 250    
	};

	int length = 44;
	
	for(int i=0;i<length;++i){
		if(light[i] == 0x1){					//0001
			led_state(0,1);
			_delay_ms(duration[i]);
			} else if(light[i] == 0xf){			//1111
				for(int j=0;j<4;j++){
					led_state(j, 1);
				}
			_delay_ms(duration[i]);
			} else if(light[i] == 0x6){			// 0110
				for(int x=1;x<3;x++){
					led_state(x, 1);
				}
			_delay_ms(duration[i]);
			} else if(light[i] == 0x3){			// 0011
				for(int x=0;x<2;x++){
					led_state(x, 1);
				}
			_delay_ms(duration[i]);
			} else if(light[i] == 0x9){			// 1001
				for(int x=0;x<4;x++){
					if(x==0 || x==3){
						led_state(x, 1);
					}
			}
			_delay_ms(duration[i]);
			}else if(light[i] == 0xc){			// 1010
				for(int x=0;x<4;x++){
					if(x==1 || x==3){
						led_state(x, 1);
					}
			}
			_delay_ms(duration[i]);
			}else if(light[i] == 0x8){			//1000
			led_state(3,1);
			_delay_ms(duration[i]);
			} else{
				for(int k=0;k<4;k++){				//0000
					led_state(k, light[i]);
				}
			_delay_ms(duration[i]);
		}
	}
	return;
}


/* ***************************************************
 * **** END OF FIRST "STUDENT CODE" SECTION **********
 * ***************************************************
 */


/* =============================================
 * ==== BEGINNING OF "DO NOT TOUCH" SECTION ====
 * =============================================
 */

int main() {
    /* Turn off global interrupts while setting up timers. */

	cli();

	/* Set up timer 1, i.e., an interrupt every 1 microsecond. */
	OCR1A = TOP1;
	TCCR1A = 0;
	TCCR1B = 0;
	TCCR1B |= (1 << WGM12);
    /* Next two lines provide a prescaler value of 8. */
	TCCR1B |= (1 << CS11);
	TCCR1B |= (1 << CS10);
	TIMSK1 |= (1 << OCIE1A);

	/* Set up timer 3, i.e., an interrupt every 10 milliseconds. */
	OCR3A = TOP3;
	TCCR3A = 0;
	TCCR3B = 0;
	TCCR3B |= (1 << WGM32);
    /* Next line provides a prescaler value of 64. */
	TCCR3B |= (1 << CS31);
	TIMSK3 |= (1 << OCIE3A);


	/* Turn on global interrupts */
	sei();

/* =======================================
 * ==== END OF "DO NOT TOUCH" SECTION ====
 * =======================================
 */


/* *********************************************
 * **** BEGINNING OF "STUDENT CODE" SECTION ****
 * *********************************************
 */

//This code could be used to test your work for part A.
/*
	led_state(0, 1);
	_delay_ms(1000);
	led_state(2, 1);
	_delay_ms(1000);
	led_state(1, 1);
	_delay_ms(1000);
	led_state(2, 0);
	_delay_ms(1000);
	led_state(0, 0);
	_delay_ms(1000);
	led_state(1, 0);
	_delay_ms(1000);
*/
 //This code could be used to test your work for part B.

	//SOS();
 //

// This code could be used to test your work for part C.

	//glow(2, 0.1);



// This code could be used to test your work for part D.

	//pulse_glow(3);


// This code could be used to test your work for the bonus part.

	//light_show();

/* ****************************************************
 * **** END OF SECOND "STUDENT CODE" SECTION **********
 * ****************************************************
 */
}
