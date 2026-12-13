.globl _start
.text
_start:

# 검사 A (2) : jal로 함수에 가서 어떤 레지스터에 7을 넣고 jalr로 돌아오기 -> 돌아온 다음줄 실행 & 그 레지스터가 7인지 확인
addi x31, x0, 2 # 틀리면 실패코드 2
addi x5, x0, 0 # x5 = 0 : 함수에서 7로 바뀌어야 함
jal x1, funcA # x1 = 돌아올 주소
addi x6, x0, 7 # 돌아온 다음줄 : 이 줄을 건너뛰면 x6 = 0이라 아래에서 fail
bne x5, x6, fail # x5 != 7이면 fail
beq x0, x0, testB

funcA:
addi x5, x0, 7 # x5 = 7
jalr x0, 0(x1) # 복귀 (ret)
beq x0, x0, fail # jalr이 점프하지 않으면 fail

# 검사 B (4) : 어떤 라벨의 주소에 1을 더한 값으로 jalr -> 그 라벨에 정확히 도착해야 pass
testB:
addi x31, x0, 4 # 틀리면 실패코드 4
auipc x7, 0 # x7 = 이 줄의 주소 (P)
addi x7, x7, 21 # x7 = P + 20 + 1 (targetB 주소 + 1, 홀수)
jalr x0, 0(x7) # P+8 : 목표 = (P+21) & ~1 = P+20
beq x0, x0, fail # P+12
beq x0, x0, fail # P+16
targetB: # P+20
auipc x8, 0 # x8 = 실제 도착한 PC. LSB를 안 지웠으면 홀수가 됨
addi x8, x8, 1 # x8 + 1 == x7 이어야 함
bne x8, x7, fail

# 검사 C (8) : jalr x5, 0(x5)처럼 같은 레지스터를 쓸 때, 원래 x5 값으로 점프하고, 점프 후 x5에는 돌아올 주소가 있는지 확인
addi x31, x0, 8 # 틀리면 실패코드 8
auipc x5, 0 # x5 = 이 줄의 주소 (Q)
addi x5, x5, 16 # x5 = Q+16 (targetC 주소)
jalr x5, 0(x5) # Q+8 : 원래 x5(Q+16)로 점프, x5 = Q+12
beq x0, x0, fail # Q+12
targetC: # Q+16
auipc x6, 0 # x6 = Q+16
addi x6, x6, -4 # x6 = Q+12 (jalr 다음 명령어 주소)
bne x5, x6, fail # x5 != Q+12이면 fail

# 검사 D (16) : 기준 주소 + 오프셋으로 jalr했을 때 의도한 곳에 도착하는지 확인
# (음수 오프셋으로 I-type 즉시값 부호 확장까지 확인)
addi x31, x0, 16 # 틀리면 실패코드 16
auipc x7, 0 # x7 = 이 줄의 주소 (R)
addi x7, x7, 28 # x7 = R+28 (기준 주소)
jalr x0, -12(x7) # R+8 : 목표 = R+28-12 = R+16
beq x0, x0, fail # R+12
targetD: # R+16
auipc x8, 0 # x8 = 실제 도착한 PC (R+16이어야 함)
addi x8, x8, 12 # x8 + 12 == R+28
bne x8, x7, fail

pass:
addi x5, x0, 1
sw x5, 2040(x0)
beq x0, x0, end

fail:
sw x31, 2040(x0)

end:
beq x0, x0, end
