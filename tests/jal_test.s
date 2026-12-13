.globl _start
.text
_start:

# 검사 A (2) : jal로 앞쪽 라벨로 점프. jal 바로 다음 줄에는 fail로 가는 명령어
addi x31, x0, 2 # 틀리면 실패코드 2
jal x5, testA
beq x0, x0, fail
testA:

# 검사 B (4) : 점프한 곳에서 jal이 rd에 저장한 값이 jal 다음 명령어의 주소인지 확인
addi x31, x0, 4 # 틀리면 실패코드 4
auipc x6, 0
sub x7, x6, x5 # x7 = x6 - x5 = 8
addi x8, x0, 8 # x8 = 8
bne x7, x8, fail # x7 != 8이면 fail

# 검사 C (8) : 뒤로 가는 jal -> 어떤 코드 블록을 정확히 3번 실행하도록 하고 카운터 3인지 확인
addi x31, x0, 8 # 틀리면 실패코드 8
addi x9, x0, 3 # x9 = 3
addi x10, x0, 0 # x10 = 0 : 카운터 초기화
testC1:
beq x10, x9, testC2 # x10 = 3이면 testC2로.
addi x10, x10, 1 # x10 += 1
jal x0, testC1
testC2:
bne x10, x9, fail # x10 != 3이면 fail

# 검사 D (16) : jal x0, 라벨로 점프한 뒤, x0 = 0인지 확인.
addi x31, x0, 16 # 틀리면 실패코드 16
lui x11, 0
bne x0, x11, fail # x0 != 0이면 fail

pass:
addi x5, x0, 1
sw x5, 2040(x0)
beq x0, x0, end

fail:
sw x31, 2040(x0)

end:
beq x0, x0, end
