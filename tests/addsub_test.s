.globl _start
.text
_start:

# 검사 A (2) : 0x7FFFFFFF add 1 결과가 lui로 만든 0x80000000와 동일한지 확인
addi x31, x0, 2 # 틀리면 실패코드 2
lui x20, 0x7FFFF # x20 = 0x7FFFF000
addi x21, x0, 1000
add x21, x21, x21 # 2000
add x21, x21, x21 # 4000
addi x21, x21, 95 # 4095 = 0xFFF
add x20, x20, x21 # x20 = 0x7FFFFFFF

addi x6, x0, 1 # x6 = 1
add x7, x20, x6 # x7 = 1 + 0x7FFFFFFF = 비교값
lui x8, 0x80000 # 0x80000000 = 기대값
bne x7, x8, fail

# 검사 B (4) : 5 sub 7 정답이 -2인지 확인
addi x31, x0, 4
addi x5, x0, 5 # x5 = 5
addi x6, x0, 7 # x6 = 7
sub x7, x5, x6 # x7 = 5 sub 7
addi x8, x0, 2 # x8 = 2
add x9, x7, x8 # x9 = (5 sub 7) + 2
bne x9, x0, fail

# 검사 C (8) : sub rd, x0, rs로 rs의 음수를 만들고, 그걸 rs에 다시 add하면 0이 되는지 확인
addi x31, x0, 8
addi x5, x0, 10 # x5 = 10
sub x7, x0, x5 # x7 = 0 sub 10
add x8, x7, x5 # x8 = 0 sub 10 + 10
bne x8, x0, fail

# 검사 D (16) : 0x80000000 - 1의 결과를 직접 계산하고 확인.
addi x31, x0, 16
lui x5, 0x80000 # x5 = 0x80000000
addi x6, x0, 1 # x6 = 1
sub x7, x5, x6 # x7 = 0x80000000 sub 1
bne x7, x20, fail

# 검사 E (32, 64) : imm 2047과 -2048을 각각 넣고 확인. 
# 2047
addi x31, x0, 32
addi x7, x0, 2047 # x7 = 2047
addi x8, x0, 1000
add x8, x8, x8
addi x8, x8, 47 # x8 = 2047
bne x7, x8, fail

# -2048
addi x31, x0, 64
addi x7, x0, -2048 # x7 = -2048
addi x8, x0, 1000
add  x8, x8, x8
addi x8, x8, 48 # x8 = 2048
add  x9, x7, x8 # x9 = -2048 add 2048
bne  x9, x0, fail

# 검사 F (128) : add x5, x5, x6, addi x5, x5, 3처럼 결과를 입력과 같은 레지스터에 쓸 때도 맞는지 확인.
addi x31, x0, 128
addi x5, x0, 10 # x5 = 10
addi x6, x0, 20 # x6 = 20
add x5, x5, x6 # x5 = 10 add 20
addi x8, x0, 30 # x8 = 30
bne x5, x8, fail


pass:
addi x5, x0, 1
sw x5, 2040(x0)
beq x0, x0, end

fail:
sw x31, 2040(x0)

end:
beq x0, x0, end
