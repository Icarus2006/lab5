CC = iverilog
FLAGS = -Wall -Winfloop
EXE = lab5.out
SRCS = control.v library.v cpu.v testbench.v

run:
	$(CC) $(FLAGS) -o $(EXE) $(SRCS)
	vvp $(EXE)
	gtkwave tb_dumpfile.vcd waveform.gtkw

clean:
	rm -rf $(EXE)
