module control(opcode, funct7, funct3, RegWrite, ImmSrc, ALUSrcA, ALUSrcB, ALUOp, Branch, MemWrite, ResultSrc, Jump);
    input [6:0] opcode, funct7;
    input [2:0] funct3;
    output reg [2:0] ImmSrc;
    output reg [3:0] ALUOp;
    output reg RegWrite, ALUSrcB, MemWrite, Branch;
    output reg [1:0] ALUSrcA, Jump, ResultSrc;

    always@(*)
    begin
        RegWrite = 1;
        ImmSrc = 3'b000;
        ALUSrcA = 2'b01;
        ALUSrcB = 0;
        ALUOp = 4'b0000;
        Branch = 0;
        MemWrite = 0;
        ResultSrc = 0;
        Jump = 2'b00;

        case (opcode)
            7'b0110011 : begin // R-Type
                case (funct3)
                    3'b000 : begin
                        if (funct7 == 7'b0000_000) ALUOp = 4'b0000; // ADD
                        else if (funct7 == 7'b0100_000) ALUOp = 4'b0001; // SUB
                    end
                    3'b001 : ALUOp = 4'b0010; // SLL
                    3'b010 : ALUOp = 4'b0011; // SLT
                    3'b011 : ALUOp = 4'b0100; // SLTU
                    3'b100 : ALUOp = 4'b0101; // XOR
                    3'b101 : begin
                        if (funct7 == 7'b0000_000) ALUOp = 4'b0110; // SRL
                        else if (funct7 == 7'b0100_000) ALUOp = 4'b0111;// SRA
                    end
                    3'b111 : ALUOp = 4'b1000; // AND
                    3'b110 : ALUOp = 4'b1001; // OR
                endcase
            end

            7'b0010011 : begin // I-Type
                ImmSrc = 3'b001;
                ALUSrcB = 1;
                case (funct3)
                    3'b000 : ALUOp = 4'b0000; // ADDI
                    3'b010 : ALUOp = 4'b0011; // SLTI
                    3'b011 : ALUOp = 4'b0100; // SLTUI
                    3'b100 : ALUOp = 4'b0101; // XORI
                    3'b111 : ALUOp = 4'b1000; // ANDI
                    3'b110 : ALUOp = 4'b1001; // ORI
                    3'b001 : ALUOp = 4'b0010; // SLLI
                    3'b101 : begin
                        if (funct7 == 7'b0000_000) ALUOp = 4'b0110; // SRLI
                        else if (funct7 == 7'b0100_000) ALUOp = 4'b0111;// SRAI
                    end
                endcase
            end

            7'b0000011 : begin // LW 
                ImmSrc = 3'b001;
                ALUSrcB = 1;
                ResultSrc = 2'b01;
            end

            7'b0100011 : begin // SW
                RegWrite = 0;
                ImmSrc = 3'b010;
                ALUSrcB = 1;
                MemWrite = 1;
            end

            7'b1100011 : begin // B-Type
                RegWrite = 0;
                ImmSrc = 3'b011;
                Branch = 1;
                if (funct3[2] == 0) ALUOp = 4'b0001; // BEQ, BNE
                else if (funct3[1]) ALUOp = 4'b0100; // BLTU, BGEU
                else ALUOp = 4'b0011; // BLT, BGE
            end

            7'b0110111 : begin // LUI
                ImmSrc = 3'b100;
                ALUSrcA = 2'b00;
                ALUSrcB = 1;
            end

            7'b0010111 : begin // AUIPC
                ImmSrc = 3'b100;
                ALUSrcA = 2'b11;
                ALUSrcB = 1;
            end

            7'b1101111 : begin // JAL
                ImmSrc = 3'b101;
                ALUSrcB = 1;
                ResultSrc = 2'b10;
                Jump = 2'b01;
            end

            7'b1100111 : begin // JALR
                ImmSrc = 3'b001;
                ALUSrcB = 1;
                ResultSrc = 2'b10;
                Jump = 2'b11;
            end

            default : RegWrite = 0;
        endcase
    end
endmodule