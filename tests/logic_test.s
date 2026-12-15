.globl _start
.text
_start:

# A (2) : 0x55(01010101), 0xFF(11111111)에 대하여 and(0x55), or(0xFF), xor(0xAA) 결과 확인
addi x31, x0, 2
addi x5, x0, 0x55 # x5 = 0x55
addi x6, x0, 0xFF # x6 = 0xFF
and x7, x5, x6 # x7 = 0x55 and 0xFF
or x8, x5, x6 # x8 = 0x55 or 0xFF
xor x9, x5, x6 # x9 = 0x55 xor 0xFF
bne x7, x5, fail
bne x8, x6, fail
addi x10, x0, 0xAA
bne x10, x9, fail

# B (4) : 0xFFFF0000, 0x0F0F0F0F로 and(0x0F0F0000), or(0xFFFF0F0F), xor(0xF0F00F0F) -> 32비트 전체가 맞는지 확인
addi x31, x0, 4
li x5, 0xFFFF0000
li x6, 0x0F0F0F0F
li x7, 0x0F0F0000 # and
and x8, x5, x6
bne x7, x8, fail
li x7, 0xFFFF0F0F # or
or x8, x5, x6
bne x7, x8, fail
li x7, 0xF0F00F0F # xor
xor x8, x5, x6
bne x7, x8, fail

# C (8) : a xor a의 결과가 0인지 확인
addi x31, x0, 8
addi x5, x0, 5 # x5 = 5
xor x6, x5, x5
bne x6, x0, fail

# D (16) : xori rd, rs, -1 결과가 NOT rs와 같은지 확인
addi x31, x0, 16
xori x6, x5, -1 # x6 = 5 xor -1
addi x7, x0, -1
sub x7, x7, x5
bne x6, x7, fail

# E (32) : 0x12345678 andi -16(0xFF0)
addi x31, x0, 32
li x5, 0x12345678
andi x6, x5, -16
li x7, 0x12345670
bne x7, x6, fail

# F (64) : 0x12345000 ori 0x678 = 0x12345678 확인
addi x31, x0, 64
li x6, 0x12345000 # 참고 : x5 = 0x12345678
ori x7, x6, 0x678
bne x7, x5, fail

# G (128) : 0 ori -2048 
addi x31, x0, 128
ori x5, x0, -2048
addi x6, x0, -2048
bne x5, x6, fail


pass:
addi x5, x0, 1
sw x5, 2040(x0)
beq x0, x0, end

fail:
sw x31, 2040(x0)

end:
beq x0, x0, end
