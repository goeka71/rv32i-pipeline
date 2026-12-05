module imem(pc, imem_o);
    input [31:0] pc;
    output wire [31:0] imem_o;

    reg [31:0] imem [0:1023]; // 32비트짜리 칸이 1024개(명령어 1024개 저장 가능)
    
    assign imem_o = imem[pc[11:2]]; //imem_o = pc+4라는 주소의 명령어

    reg [8*256-1:0] hexfile;

    initial begin
        if ($value$plusargs("HEX=%s", hexfile))
        $readmemh(hexfile, imem); 
    else
        $display("ERROR: +HEX=파일이름 을 붙여서 실행하세요");
    end
endmodule