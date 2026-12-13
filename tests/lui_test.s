.globl _start
.text
_start:

# 검사 A (0010)
addi x31, x0, 2 # 틀리면 실패코드 2
lui x5, 1 # x5 = 1 << 12 = 4096
addi x6, x0, 2047
addi x6, x6, 2047
addi x6, x6, 2 # addi imm 최대값이 2047이므로 세 번에 나눠서 4096 만들기
bne x5, x6, fail

# 검사 B (0100)
addi x31, x0, 4
lui x7, 0x80000 # x7 = 0x80000000
beq x7, x0, fail # 0이면 실패
add x8, x7, x7 # 0x80000000 + 0x80000000 = 0
bne x8, x0, fail # 0이 아니면 실패

# 검사 C (1000)
addi x31, x0, 8
addi x10, x0, 1
lui x0, 0x12345
addi x9, x0, 1
bne x9, x10, fail

pass:
addi x5, x0, 1
sw x5, 2040(x0)
beq x0, x0, end

fail:
sw x31, 2040(x0)

end:
beq x0, x0, end