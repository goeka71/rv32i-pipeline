.globl _start

.text
_start:
addi x1, x0, 0
addi x2, x0, 0
addi x3, x0, 10
addi x4, x0, 55
	
loop:  
addi x1, x1, 1
add x2, x2, x1
bne x1, x3, loop

bne x2, x4, fail

pass:
addi x5, x0, 1
sw x5, 2040(x0)
beq x0, x0, end 

fail:
addi x5, x0, 2
sw x5, 2040(x0)
		
end:
beq x0, x0, end
