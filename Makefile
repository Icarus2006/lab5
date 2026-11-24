CC = iverilog
FLAGS = -Wall -Winfloop
EXE = lab5.out
SRCS = control.v library.v cpu.v testbench.v

run:
	$(CC) $(FLAGS) -o $(EXE) $(SRCS)
	vvp $(EXE)
	@printf "\033[1;35m"
	@cat banner.txt
	@printf "\033[0m]"
	@printf "\033[1;32m 1. gtkwave\033[0m\n"
	@printf "\033[1;36m 2. surfer #-please choose surfer-#\033[0m\n"
	@read choice; \
	echo "You chose $$choice" ;\
	case "$$choice" in \
	1|gtkwave) echo "You should choose Surfer, but i forgive you..." ;\
		if [ -f waveform.gtkw ]; then\
		gtkwave tb_dumpfile.vcd waveform.gtkw; \
		else\
		gtkwave tb_dumpfile.vcd; \
		fi ;;\
	*|2|surfer) echo "GOOD JOB!!!" ;\
		if [ -f waveform.surfer ]; then\
		surfer -s waveform.surfer tb_dumpfile.vcd; \
		 else\
		surfer tb_dumpfile.vcd; \
		 fi;; \
	esac 

clean:
	rm -rf $(EXE)
