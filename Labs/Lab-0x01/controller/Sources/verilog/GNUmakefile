TAR ?=          tar -zh
DATE :=         $(shell date +%Y%m%d)

TESTS =         tc_RRR tc_D100 tc_T tc_C5 tc_B tc_S

SIMULATOR1 ?=   iverilog -g2 # -Wall
SIMULATOR2 ?=   vvp # -v
WAVEVIEWER ?=   gtkwave

.PHONY: help
help:
	#   -----------------------------------------------------------
	#       available targets:
	#   -----------------------------------------------------------
	#
	#   help        - print this help screen
	#   clean       - clean up all intermediate files
	#
	#   <testcase>  - run this specified test case (see list)
	#   [MODE=batch|gui] <testcase> 
	#               - run test in batch | gui mode (default: $(MODE))
	#   tests       - run all test cases (see list)"
	#
	#   $(TESTS)

.PHONY: clean
clean:
	-$(RM) *.log *.vcd *.vpp

#   ----------------------------------------------------------------
#               BUILD MAIN TARGETS 
#   ----------------------------------------------------------------

.PHONY: tests
tests: $(TESTS)

%:  PROJECT_DEFINES = -DDUMPFILE=\"$@.vcd\" -DVERILOG_MODULE -I . -y .
%:  %.v  
	$(SIMULATOR1) $(PROJECT_DEFINES) -o $@.vpp $<
	$(SIMULATOR2) $@.vpp
ifeq ($(MODE), gui)
	$(WAVEVIEWER) -f $@.vcd -a $@.do
endif
