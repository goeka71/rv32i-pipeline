// riscv_test.h : rv32i-pipeline용 riscv-tests 환경
//
// riscv-tests의 원래 env/p/riscv_test.h를 대신한다.
// 원본은 CSR, 트랩, ecall, tohost(Spike용)를 쓰는데 우리 CPU에는 없으므로,
// 같은 매크로 이름을 우리 판정 규약으로 다시 정의한다.
//   - PASS : 바이트 주소 2040에 1을 쓰고 제자리 루프
//   - FAIL : 바이트 주소 2040에 실패한 테스트 번호(2, 3, 4, ...)를 쓰고 제자리 루프

#ifndef RV32I_PIPELINE_RISCV_TEST_H
#define RV32I_PIPELINE_RISCV_TEST_H

// 테스트 번호를 담는 레지스터 (원본과 같이 gp = x3)
#define TESTNUM gp

// "이 테스트는 32비트 유저 모드 정수 명령어만 쓴다"는 선언.
// 준비할 게 없으므로 빈 매크로.
#define RVTEST_RV32U

// 프로그램 시작: 코드 섹션, _start 라벨, 테스트 번호 초기화
#define RVTEST_CODE_BEGIN       \
        .text;                  \
        .globl _start;          \
_start:                         \
        li TESTNUM, 0;

// 코드 끝: 할 일 없음
#define RVTEST_CODE_END

// 통과: 2040에 1
#define RVTEST_PASS             \
        li TESTNUM, 1;          \
        sw TESTNUM, 2040(x0);   \
1:      j 1b;

// 실패: 2040에 테스트 번호
#define RVTEST_FAIL             \
        sw TESTNUM, 2040(x0);   \
1:      j 1b;

// 데이터 영역 시작/끝: 할 일 없음 (원본은 여기서 Spike용 tohost를 만듦)
#define RVTEST_DATA_BEGIN
#define RVTEST_DATA_END

#endif