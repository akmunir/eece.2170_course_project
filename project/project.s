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

	time_start: .word 0x0
	elapsed_time: .word 0x0
	distance: .word 0x0
	pulse_active: .word 0x0



.syntax unified
	.cpu cortex-m0plus
	.thumb
        
	
	.section .vectors, "a"
	.align 8
	.global _vector_table_start
_vector_table_start:	
	.word __stack_top          /* 0: Initial stack pointer */
	.word reset_handler       /* 1: Reset */
	.word default_handler     /* 2: NMI */
	.word default_handler     /* 3: HardFault */
	.word 0                   /* 4 */
	.word 0                   /* 5 */
	.word 0                   /* 6 */
	.word 0                   /* 7 */
	.word 0                   /* 8 */
	.word 0                   /* 9 */
	.word 0                   /* 10 */
	.word default_handler     /* 11: SVCall */
	.word 0                   /* 12 */
	.word 0                   /* 13 */
	.word default_handler     /* 14: PendSV */
	.word default_handler     /* 15: SysTick */

	/* External IRQs start here */

	/* IRQ 0: TIMER_IRQ_0, used by TIMER ALARM0 */
	.word default_handler // timer_irq0_handler
	// IRQ 1
	.word default_handler // timer_irq1_handler //used by timer alarm1

	/* IRQ 2 to IRQ 12 */
	.word default_handler     /* IRQ 2: TIMER_IRQ_2 */
	.word default_handler     /* IRQ 3: TIMER_IRQ_3 */
	.word default_handler     /* IRQ 4: PWM_IRQ_WRAP */
	.word default_handler     /* IRQ 5: USBCTRL_IRQ */
	.word default_handler     /* IRQ 6: XIP_IRQ */
	.word default_handler     /* IRQ 7: PIO0_IRQ_0 */
	.word default_handler     /* IRQ 8: PIO0_IRQ_1 */
	.word default_handler     /* IRQ 9: PIO1_IRQ_0 */
	.word default_handler     /* IRQ 10: PIO1_IRQ_1 */
	.word default_handler     /* IRQ 11: DMA_IRQ_0 */
	.word default_handler     /* IRQ 12: DMA_IRQ_1 */

	/* IRQ 13: IO_IRQ_BANK0, used by GPIO interrupts */
	//.word io_irq_bank0_handler
	.word io_irq_bank0_handler // IRQ13

	/* IRQ 14 to IRQ 31 */
	.word default_handler     /* IRQ 14: IO_IRQ_QSPI */
	.word default_handler     /* IRQ 15: SIO_IRQ_PROC0 */
	.word default_handler     /* IRQ 16: SIO_IRQ_PROC1 */
	.word default_handler     /* IRQ 17: CLOCKS_IRQ */
	.word default_handler     /* IRQ 18: SPI0_IRQ */
	.word default_handler     /* IRQ 19: SPI1_IRQ */
	.word default_handler     /* IRQ 20: UART0_IRQ */
	.word default_handler     /* IRQ 21: UART1_IRQ */
	.word default_handler     /* IRQ 22: ADC_IRQ_FIFO */
	.word default_handler     /* IRQ 23: I2C0_IRQ */
	.word default_handler     /* IRQ 24: I2C1_IRQ */
	.word default_handler     /* IRQ 25: RTC_IRQ */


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

	ldr r0, =0xd0000024 //enable trig outout

	movs r2, #1
	lsls r2, #9
	str r2, [r0]

	ldr r0, =GPIO_27_CTRL
	str r1, [r0]

// enable IRQ13 (clear then set)
	movs	r0, #1			// IO_IRQ_BANK0 is IRQ13 (bit 13)
	lsls	r0, #13
	ldr	r2, =0xe0000000		// PPB_BASE
	ldr	r1, =0xe280 		// NVIC_ICPR (Interrupt Clear-Pending Register)
	add	r1, r2
	str	r0, [r1]		// clear
	ldr	r1, =0xe100 		// NVIC_ISER (Interrupt Set-Enable Register)
	add	r1, r2
	str	r0, [r1]		// enable

// set GPIO27_EDGE_LOW in IO_BANK0:PROC0_INTE1 (0x40014000 : 0xXXX)
	ldr	r0, =0x40014000		// IO_BANK0
	ldr	r1, =0x10c			// INTR3 Register
	add	r0, r1
	movs	r1, #1
	lsls	r1, #14 	// GPIO27_EDGE_LOW: bit 14
	str	r1, [r0, #0]



main_loop:
	ldr r0, =pulse_active
	ldr r1, [r0]
	movs r2, #1
	cmp r1, r2
	bne pulse_in
	continue:
		bl set_segments
	b main_loop



set_segments:
	push {lr}
	ldr r0, =0xD0000024
	ldr r1, =digit8Disp1
	ldr r1, [r1]
	ldr r2, =digit8Disp2
	ldr r2, [r2]
	orrs r1, r1, r2
	str r1, [r0]
	ldr r0, =0xD0000014
	str r1, [r0]
	ldr r1, =digit0Disp1
	ldr r1, [r1]
	ldr r2, =digit0Disp2
	ldr r2, [r2]
	orrs r1, r1, r2
	ldr r2, =0xd0000018
	str r1, [r2]
	bl delay_1_second
	ldr r1, =digit8Disp1
	ldr r1, [r1]
	ldr r2, =digit8Disp2
	ldr r2, [r2]
	orrs r1, r1, r2
	ldr r2, =0xd0000018
	str r1, [r2]
	bl delay_1_second
	pop {pc}

delay_1_second:
	push {r0, r1, r2, r3}
	ldr r1, =0x40054028 // timerawl
	ldr	r0, =#1000000          		// delay for 1 second
	ldr r2, [r1, #0]
	
delay_loop2:
	ldr     r3, [r1, #0]
	subs     r3, r3, r2      
    cmp     r3, r0         
	blt     delay_loop2
	pop	{r0-r3}
	bx	lr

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

pulse_in:
	//enable output for trig pin and set high
	ldr r0, =pulse_active
	movs r1, #1
	str r1, [r0] // set pulse_active to 1
	ldr r0, =0xd0000014 // GPIO_OUT_SET
	movs r1, #1 
	lsls r1, #9
	str r1, [r0]
	bl delay10_microseconds // delay 10 microseconds to allow pulse to be send out, change to alarm implementation later
	//set trig pin to low
	ldr r0, =0xd0000018 // GPIO_OUT_CLR
	str r1, [r0]

	bl wait_for_echo_high // r0 will hold 1 if there was an echo found. r0 holds 0 if it timed out
	cmp r0, #0
	beq echo_timeout
	ldr r0, =0x40054028 //timerawl
	ldr r2, =time_start 
	ldr r3, [r0]
	str r3, [r2] //store the time that echo goes high

	b continue

wait_for_echo_high:
	push {r4, r5}
	ldr r0, =0xd0000004
	movs r2, #1
	lsls r2, #27
	ldr r3, =0x40054028 // timerawl
	ldr r4, [r3]        // start_time
	ldr r5, =10000      // 10 ms timeout
wait_loop:
	ldr r1, [r0]
	tst r1, r2
	bne echo_found
	ldr r1, [r3]        // read current time
	subs r1, r1, r4     // elapsed = current - start_time
	cmp r1, r5
	blo wait_loop
	movs r0, #0         // timed out
	pop {r4, r5}
	bx lr

echo_timeout:
	ldr r0, =pulse_active
	movs r1, #0
	str r1, [r0]
	b continue

echo_found:
	movs r0, #1
	pop {r4, r5}
	bx lr
	
.thumb_func
io_irq_bank0_handler:
	push {r4, lr}
	ldr r0, =0x40054028 //timerawl
	ldr r1, =elapsed_time 
	ldr r2, =time_start
	ldr r3, [r2]
	ldr r4, [r0]
	subs r4, r4, r3 // calculate elapsed time: current time - time_start
	str r4, [r1] //store in elapsed time
	ldr r0, =pulse_active
	movs r1, #0
	str r1, [r0]

	// clear echo interrupt
	ldr     r0, =0x40014000         // IO_BANK0
    ldr     r1, =0x0fc	// INTR3 (raw interrupt)
    add     r0, r1
    movs    r1, #1
    lsls    r1, r1, #14      	// GPIO27_EDGE_LOW: bit 14
    str     r1, [r0, #0]		// WC (write clear)
	
	pop {r4, pc}





	//////////////////////
	.thumb_func
default_handler:
	b default_handler


