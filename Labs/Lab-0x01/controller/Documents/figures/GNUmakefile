RM      = rm -f
DOT     = dot -Tpng

FIGURES = rstseq swshot triggered readback toplevel

.PHONY: help
help:
	#   -----------------------------------------------------------
	#       available targets:
	#   -----------------------------------------------------------
	#
	#   help        - print this help screen
	#   dist        - build a tarball with all important files
	#   clean       - clean up all intermediate files
	#
	#   figures     - make all figures
	#   <figure>      $(FIGURES)
	#

.PHONY: dist
dist:   clean
	# not yet implemented

.PHONY: clean
clean:
	$(RM) *.png

.PHONY: figures
figures:   $(FIGURES)

rstseq: rstseq.dot
	$(DOT) $< > $@.png

swshot: swshot.dot
	$(DOT) $< > $@.png

triggered: triggered.dot
	$(DOT) $< > $@.png

readback: readback.dot
	$(DOT) $< > $@.png

toplevel: toplevel.dot
	$(DOT) $< > $@.png
