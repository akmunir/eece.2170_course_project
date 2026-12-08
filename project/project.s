.data
	//digits for display 1
	digit0Disp1: .word 0x0007E000
	digit1Disp1: .word 0x00012000
	digit2Disp1: .word 0x000BC000
	digit3Disp1: .word 0x000B6000
	digit4Disp1: .word 0x000D2000
	digit5Disp1: .word 0x000E6000
	digit6Disp1: .word 0x000EE000
	digit7Disp1: .word 0x00032000
	digit8Disp1: .word 0x000FE000

	//digits for display 2
	digit0Disp2: .word 0x00701C00
	digit1Disp2: .word 0x00100400
	digit2Disp2: .word 0x04301800
	digit3Disp2: .word 0x04300C00
	digit4Disp2: .word 0x04500400
	digit5Disp2: .word 0x04600C00
	digit6Disp2: .word 0x04601C00
	digit7Disp2: .word 0x00300400
	digit8Disp2: .word 0x04701C00



.syntax unified
	.cpu cortex-m0plus
	.thumb
        
        .global project

	.section .text.project, "ax", %progbits
	.thumb_func
project:
//gpio ctrl definitions for seven segment display 1
	.equ GPIO_15_CTRL, 0x4001407c 	// E
	.equ GPIO_14_CTRL, 0x40014074 	// D
	.equ GPIO_13_CTRL, 0x4001406c 	// C
	.equ GPIO_16_CTRL, 0x40014084  	// B
	.equ GPIO_17_CTRL, 0x4001408c 	// A
	.equ GPIO_18_CTRL, 0x40014094 	// F
	.equ GPIO_19_CTRL, 0x4001409c 	// G

//gpio ctrl definitions for seven segment display 1

	.equ GPIO_12_CTRL, 0x40014064 	// E
	.equ GPIO_11_CTRL, 0x4001405c 	// D
	.equ GPIO_10_CTRL, 0x40014054 	// C
	.equ GPIO_20_CTRL, 0x400140a4  	// B
	.equ GPIO_21_CTRL, 0x400140ac 	// A
	.equ GPIO_22_CTRL, 0x400140b4 	// F
	.equ GPIO_26_CTRL, 0x400140d4 	// G

// gpio ctrl definitions for hc-sr04 
	.equ GPIO_27_CTRL, 0x400140dc //echo
	.equ GPIO_9_CTRL, 0x4001404c //trig

// gpio ctrl definition for piezo buzzer
	.equ GPIO_8_CTRL, 0x40014044

//set to SIO and enable output

	ldr r0, =GPIO_15_CTRL
	movs r1, #5
	str r1, [r0]

	ldr r0, =GPIO_14_CTRL
	str r1, [r0]

	ldr r0, =GPIO_13_CTRL
	str r1, [r0]

	ldr r0, =GPIO_16_CTRL
	str r1, [r0]

	ldr r0, =GPIO_17_CTRL
	str r1, [r0]

	ldr r0, =GPIO_18_CTRL
	str r1, [r0]

	ldr r0, =GPIO_19_CTRL
	str r1, [r0]

	ldr r0, =GPIO_12_CTRL
	str r1, [r0]

	ldr r0, =GPIO_11_CTRL
	str r1, [r0]

	ldr r0, =GPIO_10_CTRL
	str r1, [r0]

	ldr r0, =GPIO_20_CTRL
	str r1, [r0]

	ldr r0, =GPIO_21_CTRL
	str r1, [r0]

	ldr r0, =GPIO_22_CTRL
	str r1, [r0]

	ldr r0, =GPIO_26_CTRL
	str r1, [r0]	

	ldr r0, =GPIO_9_CTRL
	str r1, [r0]

	ldr r0, =GPIO_27_CTRL
	str r1, [r0]

//enable output for every pin on both displays
	ldr r0, =0xD0000024
	ldr r1, =digit8Disp1
	ldr r1, [r1]
	ldr r2, =digit8Disp2
	ldr r2, [r2]
	orrs r1, r1, r2
	str r1, [r0]
	ldr r2, =0xd0000018
	str r1, [r2]

//enable output for trig pin and set low
	movs r3, #9
	orrs r1, r1, r3
	str r1, [r0]
	str r1, [r2]
// set high to send out pulse
	ands r3, r1, r3
	ldr r2, = 0xd0000014
	str r3, [r2]
	bl delay10_microseconds // delay 10 microseconds to allow pulse to be send out

delay10_microseconds:
	push {r0, r1, r2, r3}
	ldr r1, =0x40054028 // timerawl
	ldr	r0, =#10		// delay for 10 microsecnds
	ldr r2, [r1, #0]
delay_loop:
	ldr     r3, [r1, #0]
	subs     r3, r3, r2      
    cmp     r3, r0         
	blt     delay_loop
	pop	{r0-r3}
	bx	lr 









