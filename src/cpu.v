/* 전체 동일 과정
    1. pc값 -> imem.v 입력
    2. imem.v 결과값
        - funct7, funct3, opcode -> control.v : 제어신호들 출력
        - _31_25, _24_20, _11_7 -> immGen.v : imm값들 출력
            - 결과적으로 32비트 값 imm_i, imm_s, imm_b 만들어짐
        - _24_20, _19_15, _11_7 -> regfile.v : 레지스터 로드/스토어
    3. regfile.v에서 _24_20, _19_15의 레지스터값 READ
        - 결과적으로 32비트 값 rn1(_19_15), rn2(_24_20) 만들어짐
    4. ImmSrc에 따라 적절한 imm 값이 골라짐
    5. ALUSrcB Src에 따라 rn2 vs. imm 중 적절한 값이 골라짐
    6. ALUOp에 따라 alu.v에서 적절한 연산이 이루어짐
*/

module cpu(
    input clk,
    input reset,
    output [31:0] pc,
    output [31:0] instr
);
    wire [31:0] next_pc;

    // 명령어 구성
    wire [6:0] opcode;
    wire [2:0] funct3;
    wire [4:0] _24_20, _19_15, _11_7;
    wire [6:0] _31_25; // 이게 funct7 역할도 함. 
    wire [19:0] _31_12;
    
    // 제어신호
    wire RegWrite, ALUSrcB, MemWrite;
    wire [1:0] ALUSrcA, Branch, Jump, ResultSrc;
    wire [2:0] ImmSrc;
    wire [3:0] ALUOp;

    // 32비트 : 레지스터 값 & imm
    wire [31:0] rn1, rn2, imm_i, imm_s, imm_b, imm_u, imm_j, offset;

    wire [31:0] alu_res;
    wire zero;

    wire [31:0] load_data;

    wire branch0, branch1;
    wire [1:0] PCSrc;

    assign next_pc = (PCSrc == 2'b00) ? (pc + 4) : ((PCSrc == 2'b01) ? (pc + offset) : ({alu_res[31:1], 1'b0}));

    pc u_pc(.clk(clk), .reset(reset), .next_pc(next_pc), .pc(pc)); // posedge마다 pc <= next_pc(=pc+4)가 작동 (branch의 경우 예외)
    imem u_imem(.pc(pc), .imem_o(instr)); // pc값에 맞는 imem 내 명령어가 instr에 들어감
    
    // 명령어 분할
    assign opcode = instr[6:0];
    assign _11_7 = instr[11:7];
    assign funct3 = instr[14:12];
    assign _19_15 = instr[19:15];
    assign _24_20 = instr[24:20];
    assign _31_25 = instr[31:25];
    assign _31_12 = instr[31:12];

    // 분할 결과 통해 제어신호 도출
    control u_control(opcode, _31_25, funct3, RegWrite, ImmSrc, ALUSrcA, ALUSrcB, ALUOp, Branch, MemWrite, ResultSrc, Jump);

    // 분할 결과 통해 imm 값들 도출
    immGen u_immGen(._31_25(_31_25), ._24_20(_24_20), ._11_7(_11_7), ._31_12(_31_12),
                    .imm_i(imm_i), .imm_s(imm_s), .imm_b(imm_b), .imm_u(imm_u), .imm_j(imm_j));
    // ImmSrc = 000 -> offset = 0, 001 -> imm_i, 010 -> imm_s, 011 -> imm_b, 100 -> imm_u, 101 : imm_j
    assign offset = (ImmSrc == 3'b101) ? imm_j : 
                    ((ImmSrc == 3'b001) ? imm_i : 
                    ((ImmSrc == 3'b010) ? imm_s :
                    ((ImmSrc == 3'b011) ? imm_b :
                    ((ImmSrc == 3'b100) ? imm_u : 
                                        32'b0))));

    // RegWrite = 1이면 레지스터 rd에 write_data WRITE.
        // ResultSrc = 01 : dmem에서 READ한 값(read_data)을 레지스터 rd에 WRITE
        // ResultSrc = 00 : alu_res를 레지스터 rd에 WRITE 
        // ResultSrc = 10 : next_pc 값
    // 항상 레지스터 rs1 값 rn1에, rs2 값 rn2에 READ.
    regfile u_regfile(.rs1(_19_15), .rs2(_24_20), .rd(_11_7), .write_data((ResultSrc == 2'b00) ? alu_res : ((ResultSrc == 2'b01) ? load_data : pc+4)), 
                        .clk(clk), .RegWrite(RegWrite), 
                        .rn1(rn1), .rn2(rn2));

    // ALUSrcA = 00 -> 0, 01 -> rn1, 11 -> pc
    // ALUSrcB = 0 -> rn2, 1 -> offset
    alu u_alu(.i1((ALUSrcA == 2'b00) ? 32'b0 : ((ALUSrcA == 2'b11) ? pc : rn1)), .i2(ALUSrcB ? offset : rn2), .ALUOp(ALUOp), .AluRes(alu_res), .zero(zero));

    assign branch0 = Branch[0]; // beq or bne
    assign branch1 = Branch[1];  // branch or not
    assign PCSrc = {Jump[1], ((branch0 ^ zero) && branch1) || Jump[0]};

    // MemWrite = 1이면 주소 addr에 write_data WRITE.
    // 항상 주소 addr의 값을 read_data에 READ. 
    dmem u_dmem(.MemWrite(MemWrite), .clk(clk), .addr(alu_res), .write_data(rn2), .read_data(load_data));
endmodule