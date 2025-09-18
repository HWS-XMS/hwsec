TARGETS ?=      icestick #icesugar
#FPGA_TYPE ?=   hx1k
#FPGA_PKG ?=    tq144

VPATH =         ../../Sources/verilog

SYNTH ?=        yosys -p

PNR   ?=        nextpnr-ice40 --$(FPGA_TYPE) --package $(FPGA_PKG)
ICETIME ?=      icetime -d $(FPGA_TYPE)
ICEPACK ?=      icepack
ICEPROG ?=      iceprog

.PHONY: help
help:
	#   -----------------------------------------------------------
	#       available targets:
	#   -----------------------------------------------------------
	#
	#   help        - print this help screen
	#   clean       - clean up all intermediate files
	#
	#   synthesis   - run Synthesis
	#   pnr         - run Place and Route
	#   timing      - run Timing report
	#   bitfile     - generate Bitfile
	#
	#   $(TARGETS)  - start Bitfile
	#

.PHONY: clean
clean:
	-$(RM) *.json *.pnr *.rpt *.bin

#   ----------------------------------------------------------------
#               BUILD MAIN TARGETS 
#   ----------------------------------------------------------------

.PHONY: synthesis
synthesis:  $(TARGET).json

%.json: uart_tx.v uart_rx.v uart_ui.v glitchctrl.v fancyled.v %.v
	$(SYNTH) "synth_ice40 -top $(basename $@) -json $@" $?

.PHONY: pnr
pnr: %.pnr

%.pnr: %.json %.pcf
	$(PNR) --pcf $(basename $@).pcf --json $< --asc $@

.PHONY: timing
timing: %.rpt

%.rpt: %.pnr
	$(ICETIME) -mtr $@ $<

.PHONY: bitfile
bitfile: %.bin

%.bin: %.pnr
	$(ICEPACK) $< $@

.PHONY: %
%: %.bin %.rpt
	$(ICEPROG) $<

icestick:  FPGA_TYPE = hx1k
icestick:  FPGA_PKG  = tq144

#icesugar:  FPGA_TYPE = lp1k
#icesugar:  FPGA_PKG  = cm36

