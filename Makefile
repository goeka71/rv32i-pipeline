TOOL=riscv64-unknown-elf-
LINKER=tests/link.ld
CFLAGS=-march=rv32i -mabi=ilp32 -nostdlib
CI=-I tests/env -I third_party/riscv-tests/isa/macros/scalar
HFLAGS=-O verilog --verilog-data-width 4
RV_TESTS=add addi sub and andi or ori xor xori slt slti sltiu sltu sll slli srl srli sra srai lui auipc jal jalr beq bne simple blt bge bltu bgeu
TESTS=build/add1to10.hex build/lui_test.hex build/auipc_test.hex build/jal_test.hex build/addsub_test.hex build/logic_test.hex $(addsuffix .hex, $(addprefix build/rv32ui/, $(RV_TESTS)))

build/sim : src/*.v tb/cpu_tb.v
	iverilog -o build/sim tb/cpu_tb.v src/*.v

build/%.hex : tests/%.s $(LINKER)
	$(TOOL)gcc $(CFLAGS) -T $(LINKER) -o build/$*.elf $<
	$(TOOL)objcopy $(HFLAGS) build/$*.elf $@

build/rv32ui/%.hex : third_party/riscv-tests/isa/rv32ui/%.S $(LINKER)
	$(TOOL)gcc $(CFLAGS) -T $(LINKER) $(CI) -o build/rv32ui/$*.elf $<
	$(TOOL)objcopy $(HFLAGS) build/rv32ui/$*.elf $@

.PHONY: run
run : build/sim $(TESTS)
	@for n in $(TESTS); do\
		vvp build/sim +HEX=$$n +NAME=$$(basename $$n .hex);\
	done

