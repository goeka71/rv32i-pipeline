module cpu_tb;
    reg clk = 0;
    reg reset;
    wire [31:0] pc, instr;

    integer i = 0;

    cpu v1(.clk(clk), .pc(pc), .reset(reset), .instr(instr));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("build/cpu_tb.vcd");
        $dumpvars(0, cpu_tb);

        reset = 1;
        #15
        reset = 0;
    end

    always @(negedge clk) begin
        if (!reset) begin
            i = i + 1;

            if (v1.u_dmem.MemWrite && v1.u_dmem.addr == 32'd2040) begin
                if (v1.u_dmem.write_data == 1)
                    $display("PASS (%0d cycles)", i);
                else
                    $display("FAIL %0d code", v1.u_dmem.write_data);
                $finish;
            end
        end
    end

    initial begin
        @(negedge reset);
        repeat (10000) @(posedge clk);
        $display("TIMEOUT pc = 0x%h", pc);
        $finish;
    end
endmodule