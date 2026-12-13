TOOL=riscv64-unknown-elf-
LINKER=tests/link.ld
CFLAGS=-march=rv32i -mabi=ilp32 -nostdlib
HFLAGS=-O verilog --verilog-data-width 4
TESTS=build/add1to10.hex build/lui_test.hex build/auipc_test.hex build/jal_test.hex

build/sim : src/*.v tb/cpu_tb.v
	iverilog -o build/sim tb/cpu_tb.v src/*.v

build/%.hex : tests/%.s $(LINKER)
	$(TOOL)gcc $(CFLAGS) -T $(LINKER) -o build/$*.elf $<
	$(TOOL)objcopy $(HFLAGS) build/$*.elf $@

.PHONY: run
run : build/sim $(TESTS)
	@for n in $(TESTS); do\
		vvp build/sim +HEX=$$n;\
	done

