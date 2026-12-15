module alu(i1, i2, ALUOp, AluRes, zero);
    input [31:0] i1, i2;
    input [3:0] ALUOp;
    output reg [31:0] AluRes;
    output reg zero;

    always@(*) begin
        case (ALUOp)
            4'b0000: AluRes = i1 + i2; // ADD
            4'b0001: AluRes = i1 - i2; // SUB
            4'b0010 : AluRes = i1 << i2[4:0]; // SLL (Shift Left Logical)
            4'b0011 : AluRes = ($signed(i1) < $signed(i2)); // SLT (Set Less Than)
            4'b0100 : AluRes = ($unsigned(i1) < $unsigned(i2)); // SLTU
            4'b0101 : AluRes = i1 ^ i2; // XOR
            4'b0110 : AluRes = i1 >> i2[4:0]; // SRL (Shift Right Logical)
            4'b0111 : AluRes = $signed(i1) >>> i2[4:0]; // SRA (Shift Right Arithmetic)
            4'b1000: AluRes = i1 & i2; // AND
            4'b1001: AluRes = i1 | i2; // OR 
        endcase

        if (AluRes == 0) zero = 1'b1;
        else zero = 1'b0;
    end
endmodule