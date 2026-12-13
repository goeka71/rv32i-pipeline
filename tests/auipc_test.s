.globl _start
.text
_start:

# 검사 A (2) : AUIPC를 연달아 두 번(imm = 0) 실행 & 두 결과의 차이가 4인지 확인
addi x31, x0, 2 # 틀리면 실패코드 2
auipc x5, 0 # x5 = 0 + pc
auipc x6, 0 # x6 = 0 + pc
addi x7, x0, 4 # x7 = 4
sub x8, x6, x5 # x8 = x6 - x5
bne x7, x8, fail # x8 != x7이면 fail.

# 검사 B (4) : AUIPC rA, 0 직후 AUIPC rB, 1 실행 & rB-rA가 예상값과 같은지 확인
addi x31, x0, 4
auipc x9, 0 # x9 = 0 + pc
auipc x10, 1 # x10 = 4096 + pc -> x10-x9 예상값 = 4100
addi x11, x0, 2047
addi x11, x11, 2047
addi x11, x11, 6 # 3번에 나눠서 x11 = 4100 만들기
sub x12, x10, x9 # x12 = x10-x9
bne x11, x12, fail

pass:
addi x5, x0, 1
sw x5, 2040(x0)
beq x0, x0, end

fail:
sw x31, 2040(x0)

end:
beq x0, x0, end
