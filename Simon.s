
#TINY DETAIL FROM ME: Unfortunately, the program doesn't show the LED turning off (back to black in the middle of the sequence)
#if the next value in the sequence turns the same LED on again when 
#ran on fast execution (works perfectly on slow execution)


.data
sequence:  .word 0,0,0,0
count_4:     .word 4
_rand: .byte 0,0,0,0,0,0,0,0,0,0

.equ a, 16807
seed: .word 0



replay_str: .string "\nDo you want to play again? (Enter 0 for yes and 1 for no): "
Done: .string "\nSequence from Simon is done, your turn! "
Incorrect: .string "\n Unfortunately that was wrong!"
Correct: .string "\n Good Job!"

.globl main
.text

main:
    
    # TODO: Before we deal with the LEDs, we need to generate a random
    # sequence of numbers that we will use to indicate the button/LED
    # to light up. 
    
    li t0, 4        # Number of elements in the sequence
    li t1, 0        # Loop counter
randLoop:
    bge t1, t0, randLoopEnd     # Exit the loop if all elements have been generated
    li a0, 4
    jal rand       # Generate a random number
    sw a0, sequence(t1)         # Store the number in the sequence array
    addi t1, t1, 1              # Increment the loop counter
    j randLoop

#Feel free to comment this out, and use it to print the sequeunces being generated!
randLoopEnd:
    
    li t1, 0        # Reset loop counter
    la t2, sequence 
    li t0, 4
printLoop:
    
    lw a0, 0(t2)     
    li a7, 1                 
    ecall 
    addi t1, t1, 1                       
    lw a0, 4(t2)        
    li a7, 1                 
    ecall                   
    addi t1, t1, 1           
    lw a0, 8(t2)     
    li a7, 1                 
    ecall                    
    addi t1, t1, 1           
    lw a0, 12(t2)     
    li a7, 1                 
    ecall                    
    addi t1, t1, 1           
    blt t1, t0, printLoop    
    
    j new                
    
    # TODO: Now read the sequence and replay it on the LEDs. You will
    # need to use the delay function to ensure that the LEDs light up 
    # slowly. 
 
  new: 
    la t0, sequence # load the address of the sequence
    li a5, 0    # load the count of elements in the sequence

    
    # Loop through the sequence
    index_loop:
        #conitnue index_loop untill we have iterating throgh all elements in sequence
        li t3, 5
        #once all elements in sequence have been iterated over + led have been turned on, go check user input
        beq a5, t3, user_input 
        addi a5, a5, 1
     
        
        #check what element in the sequence we are observing, go to designated label
        
        #at index 0
        li a3, 1
        beq a5, a3, index_one

        #at index 1
        li a4, 2  
        beq a5, a4, index_two

        #at index 2
        li t5, 3  
        beq a5, t5, index_three

        #at index 3
        li a6, 4  
        beq a5, a6, index_four
        
        j index_loop


    index_one:
        #load value at specifc index into t6
        la t0, sequence
        lbu t6, 0(t0)
        j turn_on_light
        
    index_two:
        #load value at specifc index into t6
        la t0, sequence
        lbu t6, 4(t0)
        j turn_on_light
        
    index_three:
        #load value at specifc index into t6
        la t0, sequence
        lbu t6, 8(t0)
        j turn_on_light
        
    index_four:
        #load value at specifc index into t6
        la t0, sequence
        lbu t6, 12(t0)
        j turn_on_light
        
    turn_on_light:
        # Turn on specific light based on the value in t6
        beq t6,zero, turn_on_red
        li a3, 1
        beq t6, a3, turn_on_green
        li a4, 2
        beq t6, a4, turn_on_blue
        li a6, 3
        beq t6, a6, turn_on_yellow

        #return back to index_loop to view next slement in sequence
        j index_loop 
        
    turn_on_red:
        li a0, 0xff0000
        li a1, 0
        li a2, 0
        jal setLED # Light up the LED
        # Wait for 2 seconds
        li a0, 1000
        jal delay
    
        # Turn off the LED
        li a0, 0x000000
        li a1, 0
        li a2, 0
        jal setLED
    
        # Wait for 1 second
        li a3, 1000
        jal delay
        #return back to index_loop to view next slement in sequence
        j index_loop
    
    
    turn_on_green:
        li a0, 0x00ff00
        li a1, 0
        li a2, 1
        jal setLED # Light up the LED
        # Wait for 1.5 seconds
        li a0, 1000
        jal delay
    
        # Turn off the LED
        li a0, 0x000000
        li a1, 0
        li a2, 1
        jal setLED
    
        # Wait for 1 second
        li a3, 1000
        jal delay
    
        # Jump to the next color
        #j blue
        #return back to index_loop to view next slement in sequence
        j index_loop
    
    turn_on_blue:
        li a0, 0x0000ff
        li a1, 1
        li a2, 0
        jal setLED # Light up the LED
        # Wait for 1 second
        li a0, 1000
        jal delay
    
        # Turn off the LED
        li a0, 0x000000
        li a1, 1
        li a2, 0
        jal setLED
    
        # Wait for 1 second
        li a3, 1000
        jal delay
        #return back to index_loop to view next slement in sequence
        j index_loop

    turn_on_yellow:
        li a0, 0xffff00
        li a1, 1
        li a2, 1
        jal setLED # Light up the LED
        # Wait for 3 seconds
        li a0, 1000
        jal delay
    
        li a0, 0x000000
        li a1, 1
        li a2, 1
        jal setLED
    
        # Wait for 1 second
        li a3, 1000
        jal delay
        #return back to index_loop to view next slement in sequence
        j index_loop

    # TODO: Read through the sequence again and check for user input
    # using pollDpad.
    
    user_input:
        li a7, 4
	    la a0, Done
	    ecall
        la t0, sequence
        li a5, 0
        j second_index_loop
     
    # Loop through the sequence    
    second_index_loop:
        #conitnue index_loop untill we have iterating throgh all elements in sequence
        li t3, 5
        #conitnue second_index_loop untill we we have check the user input with all sequencs
        beq a5, t3, success  
        addi a5, a5, 1
        
        li a3, 1
        beq a5, a3, one_index

        li a4, 2  
        beq a5, a4, two_index

        li t5, 3  
        beq a5, t5, three_index

        li a6, 4  
        beq a5, a6, four_index
        
        j second_index_loop
        
    #check if the value at index one of sequence matchies with users input on Dpad    
    one_index:
        la t0, sequence
        lbu t6, 0(t0)
        jal pollDpad
        mv t5, a0
        #if it does match, go back to second_index_loop to check next element in sequence
        beq t6, t5, second_index_loop
        #else automatically fail 
        j fail
    
    #check if the value at index two of sequence matchies with users input on Dpad       
    two_index:
        la t0, sequence
        lbu t6, 4(t0)
        jal pollDpad
        mv t5, a0
        #if it does match, go back to second_index_loop to check next element in sequence
        beq t6, t5, second_index_loop
        #else automatically fail 
        j fail
    
    #check if the value at index three of sequence matchies with users input on Dpad   
    three_index:
        la t0, sequence
        lbu t6, 8(t0)
        jal pollDpad
        mv t5, a0
        #if it does match, go back to second_index_loop to check next element in sequence
        beq t6, t5, second_index_loop
        #else automatically fail 
        j fail
        
    #check if the value at index four of sequence matchies with users input on Dpad   
    four_index:
        la t0, sequence
        lbu t6, 12(t0)
        jal pollDpad
        mv t5, a0
        #if it does match, go back to second_index_loop to check next element in sequence
        beq t6, t5, success
        #else automatically fail 
        j fail
    
    
    #show success by turning all led lights to green
    success:
        li a7, 4
	    la a0, Correct
	    ecall

        li a0, 0x00ff00
        li a1, 0
        li a2, 0
        jal setLED # Light up the LED
        li a0, 500
        jal delay

    
        li a0, 0x00ff00
        li a1, 0
        li a2, 1
        jal setLED # Light up the LED
        li a0, 500
        jal delay

    
        li a0, 0x00ff00
        li a1, 1
        li a2, 0
        jal setLED # Light up the LED
        li a0, 500
        jal delay

    
        li a0, 0x00ff00
        li a1, 1
        li a2, 1
        jal setLED # Light up the LED
        li a0, 500
        jal delay
    
        
        j reset_black
        
    fail: 
    	li a7, 4
	    la a0, Incorrect
	    ecall

        li a0, 0xff0000
        li a1, 0
        li a2, 0
        jal setLED # Light up the LED
        li a0, 500
        jal delay
    
        li a0, 0xff0000
        li a1, 0
        li a2, 1
        jal setLED # Light up the LED
        li a0, 500
        jal delay
    
        li a0, 0xff0000
        li a1, 1
        li a2, 0
        jal setLED # Light up the LED
        li a0, 500
        jal delay
    
        li a0, 0xff0000
        li a1, 1
        li a2, 1
        jal setLED # Light up the LED
        li a0, 500
        jal delay
    
        j reset_black
    




    # TODO: Ask if the user wishes to play again and either loop back to
    # start a new round or terminate, based on their input.
 
    reset_black:
        #reset black
        li a0, 0x000000
        li a1, 0
        li a2, 0
        jal setLED # Light up the LED

    
        li a0, 0x000000
        li a1, 0
        li a2, 1
        jal setLED # Light up the LED

    
        li a0, 0x000000
        li a1, 1
        li a2, 0
        jal setLED # Light up the LED

    
        li a0, 0x000000
        li a1, 1
        li a2, 1
        jal setLED # Light up the LED
        
        j check_replay
        
    check_replay:
    # Ask the user if they want to replay the game
    
	    li a7, 4
	    la a0, replay_str
	    ecall

        jal readInt
	    mv t6, a0
    
        beq t6, zero, replay_game
    
        j end_program

    replay_game:
        # Reset the count and replay the game
        li a5, 0
        j main
    
    end_program:
        # End the program
        li a7, 10         # System call number for exit
        ecall
        

        
    
    
# --- HELPER FUNCTIONS ---
# Feel free to use (or modify) them however you see fit
     
# Takes in the number of milliseconds to wait (in a0) before returning
delay:
    mv t0, a0
    li a7, 30
    ecall
    mv t1, a0
delayLoop:
    ecall
    sub t2, a0, t1
    bgez t2, delayIfEnd
    addi t2, t2, -1
delayIfEnd:
    bltu t2, t0, delayLoop
    jr ra

# Takes in a number in a0, and returns a (sort of) random number from 0 to
# this number (exclusive)

#Enhanced rand_new
rand_new: 
    lw t0, seed         # load current seed value
    jal get_time     
    add t0, t0, t1   
    li t1, 1103515245   
    li t2, 12345        
    mul t0, t0, t1   
    add t0, t0, t2   
    la t3, seed      
    sw t0, (0)t3     
    remu t1, t0, a0  
    ret

    
get_time:
    li a7, 30    # system call number for time
    ecall
    mv t1, a0
    ret
    
rand:
    mv t0, a0
    li a7, 30
    ecall
    remu a0, a0, t0
    jr ra
    
# Takes in an RGB color in a0, an x-coordinate in a1, and a y-coordinate
# in a2. Then it sets the led at (x, y) to the given color.
setLED:
    li t1, LED_MATRIX_0_WIDTH
    mul t0, a2, t1
    add t0, t0, a1
    li t1, 4
    mul t0, t0, t1
    li t1, LED_MATRIX_0_BASE
    add t0, t1, t0
    sw a0, (0)t0
    jr ra
    
# Polls the d-pad input until a button is pressed, then returns a number
# representing the button that was pressed in a0.
# The possible return values are:
# 0: UP
# 1: DOWN
# 2: LEFT
# 3: RIGHT
pollDpad:
    mv a0, zero
    li t1, 4
pollLoop:
    bge a0, t1, pollLoopEnd
    li t2, D_PAD_0_BASE
    slli t3, a0, 2
    add t2, t2, t3
    lw t3, (0)t2
    bnez t3, pollRelease
    addi a0, a0, 1
    j pollLoop
pollLoopEnd:
    j pollDpad
pollRelease:
    lw t3, (0)t2
    bnez t3, pollRelease
pollExit:
    jr ra
    
    
readInt:
    addi sp, sp, -12
    li a0, 0
    mv a1, sp
    li a2, 12
    li a7, 63
    ecall
    li a1, 1
    add a2, sp, a0
    addi a2, a2, -2
    mv a0, zero
parse:
    blt a2, sp, parseEnd
    lb a7, 0(a2)
    addi a7, a7, -48
    li a3, 9
    bltu a3, a7, error
    mul a7, a7, a1
    add a0, a0, a7
    li a3, 10
    mul a1, a1, a3
    addi a2, a2, -1
    j parse
parseEnd:
    addi sp, sp, 12
    ret

error:
    li a7, 93
    li a0, 1
    ecall
