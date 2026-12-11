.data
	//digits 0-9 for display 1
	digit0Disp1: .word 0x0007E000
	digit1Disp1: .word 0x00012000
	digit2Disp1: .word 0x000BC000
	digit3Disp1: .word 0x000B6000
	digit4Disp1: .word 0x000D2000
	digit5Disp1: .word 0x000E6000
	digit6Disp1: .word 0x000EE000
	digit7Disp1: .word 0x00032000
	digit8Disp1: .word 0x000FE000
	digit9Disp1: .word 0x000F6000

	//digits 0-9 for display 2
	digit0Disp2: .word 0x00701C00
	digit1Disp2: .word 0x00100400
	digit2Disp2: .word 0x04301800
	digit3Disp2: .word 0x04300C00
	digit4Disp2: .word 0x04500400
	digit5Disp2: .word 0x04600C00
	digit6Disp2: .word 0x04601C00
	digit7Disp2: .word 0x00300400
	digit8Disp2: .word 0x04701C00
	digit9Disp2: .word 0x04700C00

	//each digit is already mapped to the right number since index starts at 0
	mapping_table_disp1:
		.word digit0Disp1
		.word digit1Disp1
		.word digit2Disp1
		.word digit3Disp1
		.word digit4Disp1
		.word digit5Disp1
		.word digit6Disp1
		.word digit7Disp1
		.word digit8Disp1
		.word digit9Disp1

	//each digit is already mapped to the right number since index starts at 0
	mapping_table_disp2:
		.word digit0Disp2
		.word digit1Disp2
		.word digit2Disp2
		.word digit3Disp2
		.word digit4Disp2
		.word digit5Disp2
		.word digit6Disp2
		.word digit7Disp2
		.word digit8Disp2
		.word digit9Disp2

	digit1: .word 0x0	//stores the first digit for distance reading
	digit2: .word 0x0	// stores the second digit for distance readings



	current_distance_reading: .word 0x0 //stores the current distance reading obtained from current pulse
	time_start: .word 0x0	//stores the start point for measuring elapsed time
	elapsed_time: .word 0x0	//stores elapsed time for pulse to echo and be received
	pulse_active: .word 0x0	//boolean flag that represents if there is currently a pulse active that has not been recieved yet



.syntax unified
	.cpu cortex-m0plus
	.thumb
        
	/*
	Vector table taken from HW6 template code
	 */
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

	/*
	Vector table taken from HW6 template code
	 */


    .global project

	.section .text.project, "ax", %progbits
	.thumb_func
project:
	/*
	Taken from HW6 template
	 */
	// since the vector table is not at the default boot address
	// set the vector table offset register
	ldr	r2, =0xe0000000		// PPB_BASE (cortex0 base address)
	ldr	r1, =0xed08 		// VTOR	(vector table offset register)
	add 	r2, r1
	ldr	r1, =_vector_table_start
	str	r1, [r2]
	
	/*
	Taken from HW6 template
	 */

// GPIO ctrl definitions for seven segment display 1
	.equ GPIO_15_CTRL, 0x4001407c 	// segment E
	.equ GPIO_14_CTRL, 0x40014074 	// segment D
	.equ GPIO_13_CTRL, 0x4001406c 	// segment C
	.equ GPIO_16_CTRL, 0x40014084  	// segment B
	.equ GPIO_17_CTRL, 0x4001408c 	// segment A
	.equ GPIO_18_CTRL, 0x40014094 	// segment F
	.equ GPIO_19_CTRL, 0x4001409c 	// segment G

// GPIO ctrl definitions for seven segment display 1

	.equ GPIO_12_CTRL, 0x40014064 	// segment E
	.equ GPIO_11_CTRL, 0x4001405c 	// segment D
	.equ GPIO_10_CTRL, 0x40014054 	// segment C
	.equ GPIO_20_CTRL, 0x400140a4  	// segment B
	.equ GPIO_21_CTRL, 0x400140ac 	// segment A
	.equ GPIO_22_CTRL, 0x400140b4 	// segment F
	.equ GPIO_26_CTRL, 0x400140d4 	// segment G

// gpio ctrl definitions for hc-sr04 
	.equ GPIO_2_CTRL, 0x40014014 // echo pin
	.equ GPIO_9_CTRL, 0x4001404c // trig pin

// gpio ctrl definition for piezo buzzer
	.equ GPIO_8_CTRL, 0x40014044

//set all pins to SIO and enable output

	ldr r0, =GPIO_15_CTRL
	movs r1, #5 	//FUNCSEL SIO for every pin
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

	ldr r0, =GPIO_2_CTRL
	str r1, [r0]

	ldr r0, =GPIO_8_CTRL        
	movs r1, #5             
	str r1, [r0]

	ldr r0, =0xd0000024         // GPIO_OE_SET
	movs r1, #1					// GPIO 8 mask for buzzer
	lsls r1, r1, #8             // GPIO 8 mask for buzzer
	str r1, [r0]

	ldr r0, =0xd0000024 //GPIO_OE_SET
	movs r2, #1 		//mask for pin 9 (trig)
	lsls r2, #9 		// mask for pin 9 
	str r2, [r0]		// store mask for pin 9 in r0

	//enable all seven segment led outputs

	@ ldr r0, =digit8Disp1
	@ ldr r0, [r0]
	@ ldr r1, =digit8Disp2
	@ ldr r1, [r1]
	@ orrs r0, r0, r1
	@ ldr r2, =0xd0000014 //GPIO_OUT_SET
	@ str r0, [r2]
	@ ldr r2, =0xd0000024
	@ str r0, [r2]


// clear any stale edge in INTR0, then enable GPIO2_EDGE_LOW in PROC0_INTE0
	ldr	r0, =0x40014000		// IO_BANK0
	movs	r1, #1
	lsls	r1, #10			// GPIO2_EDGE_LOW is bit 10
	ldr	r2, =0x0f0		// INTR0 (WC)
	str	r1, [r0, r2]
	ldr	r2, =0x100		// PROC0_INTE0
	str	r1, [r0, r2]

	/* 
		Taken from HW6 Template code
	 */
	// enable IRQ13 (clear then set)
	movs	r0, #1			// IO_IRQ_BANK0 is IRQ13 (bit 13)
	lsls	r0, #13
	ldr	r2, =0xe0000000		// PPB_BASE
	ldr	r1, =0xe280		// NVIC_ICPR (Interrupt Clear-Pending Register)
	add	r1, r2
	str	r0, [r1]		//clear
	ldr	r1, =0xe100		// NVIC_ISER (Interrupt Set-Enable Register)
	add	r1, r2
	str	r0, [r1]		//enable

	/* 
		Taken from HW6 Template code
	 */

//looping branch to continously sample the ultrasonic sensor, calculate distance,
// display current distance reading and sound the buzzer conditionally
main_loop:
	ldr r0, =pulse_active	//loads address of pulse_active from memory
	ldr r1, [r0] 			// stores the value of pulse_active, treated as a boolean
	movs r2, #1     
	cmp r1, r2     			 //checks if pulse_active is equal to 1
	beq continue       		// branches to continue if pulse_active is 1
	b pulse_in				// if 0, no active pulse so a new pulse needs to be sent
	continue:
		bl delay_200_ms 	// delay to reduce the rate at which the displays update
		bl calculate_distance // branches to calculate_distance
		bl display_distance   // branches display_distance
		ldr r0, =current_distance_reading	//loads current_distance_reading address from memory
		ldr r0, [r0]		  // load current_distance_reading value to r0
		cmp r0, #10           //compares distance vlaue to 10 
		bgt dont_beep		  // branch to dont_beep if r0 is > 10
		bl beep               // branches to beep if r0 <= 10
	dont_beep:
	b main_loop

//sound the buzzer using a 1000 Hz square wave with 50% duty cycle using delay instead of pwm
beep:
	push {r0, r1, r2, r3, r4, r5, lr}
	ldr r4, =0xd000001c         // GPIO_OUT_XOR 
	movs r5, #1					// mask for bit 8 which the buzzer is connected to
	lsls r5, r5, #8             // mask for bit 8 which the buzzer is connected to
	movs r0, #200             // determines how long the beep loop runs for, how long the buzzer is active
beep_loop:
	str r5, [r4]                // toggle buzzer
	bl delay_500_us				// branch to 500 us delay
	subs r0, r0, #1				// subtract r0 which is the loop index by 1
	bne beep_loop				// continue looping until r0 
	//exit loop
	ldr r4, =0xd0000018         // GPIO_OUT_CLR 
	str r5, [r4]				// end with buzzer off
	pop {r0-r5, pc}

// waits for 500 us and leaves buzzer on/off based on GPIO_OUT_XOR to create 50% duty cycle
delay_500_us:
	push {r0, r1, r2, r3}
	ldr r1, =0x40054028         // timerawl
	ldr r0, =500             //500 us is 50% percent of period (1000 us)
	ldr r2, [r1]			// load current time in r2
delay_500_loop:
	ldr r3, [r1, #0]
	subs r3, r3, r2
	cmp r3, r0
	ble delay_500_loop
	pop {r0-r3}
	bx lr

calculate_distance:
	push {r0, r1, r2, r3, r4, r5, lr}
	ldr r0, =current_distance_reading	//load address of current_distance_reading in r0
	ldr r1, =elapsed_time				// load address of elapse_time in r1
	ldr r1, [r1]						//load value of elapsed_time in r1
	ldr r5, =343
	muls r1, r5
	ldr r2, =0xd0000060 // DIV_UDIVIDEND 
	str r1, [r2]
	ldr r3, =0xd0000064 // DIV_UDIVISOR
	/*
		// divide by 20000, divide by 2 since echo is round trip and 10000 because 0.0343 cm/us is a float, 
	*/
	ldr  r4, =20000		
	str r4, [r3]
	// wait 8 clock cycles for division to be performed
	bl wait_8_cycles
	ldr r1, =0xd0000070 //DIV_QUOTIENT
	ldr r1, [r1]
	str r1, [r0]

	pop {r0-r5, pc}
	bx lr

	
display_distance:
	push {r0, r1, r2, r3, r4, lr}

	// turn all segments on both displays OFF
	ldr r2, =digit8Disp1
	ldr r2, [r2]
	ldr r3, =digit8Disp2
	ldr r3, [r3]
	orrs r2, r2, r3
	ldr r4, =0xd0000014 // GPIO_OUT_SET
	str r2, [r4]

	ldr r0, =current_distance_reading
	ldr r1, [r0]
	cmp r1, #9
	bgt calculate_digits  //checks if the distance reader is 2 digits
	display_display2_digit:
		ldr r4, =0xd0000018 // GPIO_OUT_CLR (Display 1 ON)
		ldr r2, =digit0Disp1
		ldr r3, [r2]
		str r3, [r4]
		// r1 holds the parameter which is the distance digit to find
		bl find_digit_disp2
	finish:
		pop {r0-r4, pc}
		bx lr

//divide the distance reading by 10 to get two digits. the quotient is the first digit, and the remainder is the second digit
calculate_digits:
	ldr r0, =current_distance_reading 	// gets the address of current_distance_reading
	ldr r0, [r0] 						// gets the value of current_distance_reading
	ldr r1, =0xd0000060 				// DIV_UDIVIDEND
	str r0, [r1]						// store 10 in the dividend
	ldr r1, =0xd0000064 				// DIV_UDIVISOR
	movs r2, #10 						 //store immediate value 10 in r2
	str r2, [r1]  						//store 10 as divisor
	bl wait_8_cycles
	ldr r0, =0xd0000070 				//DIV_QUOTIENT
	ldr r0, [r0] 						//get the value at quotient address
	ldr r1, =0xd0000074					// DIV_REMAINDER
	ldr r1, [r1]						//get the value of the remainder
	ldr r2, =digit1                     //get the address of digit1
	ldr r3, =digit2                     //get the address of digit2
	str r0, [r2]                        // store quotient result in digit1
	str r1, [r3]                        // store remainder result in digit2
	//r0 holds parameter for disp1
	//r1 holds parameter for disp2
	bl find_digit_disp1
	bl find_digit_disp2
	b finish


// use a for loop to find the right bit mask to turn on the number in the parameter
find_digit_disp1:
	push {r2, r3, r4, r5, lr}
	movs r2, #0
	ldr r3, =mapping_table_disp1
	loop_condition2:
		cmp r2, #10 //10 digits to check
		bge done2
		cmp r0, r2 //check if digit is equal to current loop index
		bne next2
		lsls r5, r2, #2
		ldr r4, [r3, r5] // get the digit based on what loop index is
		ldr r4, [r4]
		b found_digit1
		next2:
			adds r2, r2, #1
			b loop_condition2
	done2:
		pop {r2, r3, r4, r5, pc}
		bx lr           

//parameter is r4 from find_digit_disp2
found_digit1:
	ldr r3, =0xd0000018
	str r4, [r3]
	pop {r2, r3, r4, r5, pc}
	bx lr

// use a for loop to find the right bit mask to turn on the number in the parameter
find_digit_disp2:
	push {r2, r3, r4, r5, lr}
	movs r2, #0
	ldr r3, =mapping_table_disp2
	loop_condition:
		cmp r2, #10 //10 digits to check
		bge done
		cmp r1, r2 //check if digit is equal to current loop index
		bne next
		lsls r5, r2, #2
		ldr r4, [r3, r5] // get the digit based on what loop index is
		ldr r4, [r4]
		b found_digit2
		next:
			adds r2, r2, #1
			b loop_condition
	done:
		pop {r2, r3, r4, r5, pc}
		bx lr           

//parameter is r4 from find_digit_disp1
found_digit2:
	ldr r3, =0xd0000018
	str r4, [r3]
	pop {r2, r3, r4, r5, pc}
	bx lr


delay_200_ms:
	push {r0, r1, r2, r3}
	ldr r1, =0x40054028 // timerawl
	ldr	r0, =#200000          		// delay for 1 second
	ldr r2, [r1, #0]
	
delay_loop2:
	ldr     r3, [r1, #0]
	subs     r3, r3, r2      
    cmp     r3, r0         
	blt     delay_loop2
	pop	{r0-r3}
	bx	lr

delay15_microseconds:
	push {r0, r1, r2, r3}
	ldr r1, =0x40054028 // timerawl
	ldr	r0, =#15		// delay for 15 microsecnds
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
	bl delay15_microseconds // delay 15 microseconds to allow pulse to be send out, change to alarm implementation later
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
	ldr r0, =digit1Disp1
	ldr r1, =digit1Disp2
	//bl show_digits
	b continue

wait_for_echo_high:
	push {r4, r5}
	ldr r0, =0xd0000004
	movs r2, #1
	lsls r2, #2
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
	ble wait_loop
	movs r0, #0         // timed out
	pop {r4, r5}
	bx lr

echo_timeout:
	ldr r0, =pulse_active
	movs r1, #0
	str r1, [r0]
	ldr r0, =digit0Disp1
	ldr r1, =digit0Disp2
	//bl show_digits
	b continue

echo_found:
	movs r0, #1
	pop {r4, r5}
	bx lr
	
.thumb_func
io_irq_bank0_handler:
	//check if pulse_active is true, if not then ignore the interrupt
	ldr r0, =pulse_active
	ldr r0, [r0]
	cmp r0, #1
	bne clear_irq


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
	b clear_irq

clear_irq:
// clear echo interrupt
	ldr     r0, =0x40014000         // IO_BANK0
    ldr     r1, =0x0f0	// INTR0 (raw interrupt)
    add     r0, r1
    movs    r1, #1
    lsls    r1, r1, #10     	// GPIO2_EDGE_LOW: bit 10
    str     r1, [r0, #0]		// WC (write clear)

	ldr r0, =digit2Disp1
	ldr r1, =digit2Disp2
	//bl show_digits
	pop {r4, pc}

wait_8_cycles:
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	bx lr


	//////////////////////
	.thumb_func
default_handler:
	b default_handler


