RM      = rm -f
ASCIIDOC = asciidoc

TARGETS = userinterface components ICEstick styleguide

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
	#   figures     - make included figures
	#   targets     - make all targets
	#   <target>      $(TARGETS)
	#

.PHONY: dist
dist:   clean
	# not yet implemented

.PHONY: clean
clean:
	$(MAKE) -C figures $@
	$(RM) *.html

.PHONY: figures
figures:
	$(MAKE) -C $@ $@

.PHONY: targets
targets:    figures $(TARGETS)

userinterface: userinterface.adoc
	$(ASCIIDOC) $< > $@.html

components: components.adoc
	$(ASCIIDOC) $< > $@.html

ICEstick: ICEstick.adoc
	$(ASCIIDOC) $< > $@.html

styleguide: styleguide.adoc
	$(ASCIIDOC) $< > $@.html
