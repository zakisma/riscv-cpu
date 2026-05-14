.data
.align 2 

.text

main:	
    lw a0 0x00000008 #pointer to start of arr
    lw a1 0x00000004 #size of arr 

for:
    beq a1, zero, done 
    lw t3, 0(a0)

    jal prime 

    sw t2, 0(a0) 
    addi a1, a1, -1 
    addi a0, a0, 4  
    j for

prime:
    addi t0, zero, 2 

loop_prime:
    rem t1, t3, t0 
    beq t1, zero, not_prime_num  
    addi t0, t0, 1  
    blt t0, t3, loop_prime  
    j is_prime_num  

is_prime_num:
    addi t2, zero, 1  
    jalr zero, ra, 0  

not_prime_num:
    addi t2, zero, 0  
    jalr zero, ra, 0  
    
done:
    nop