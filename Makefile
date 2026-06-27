JASPER ?= jaspergo

.PHONY: all BlackBox1 BlackBox2 Tasks Game clean

all: BlackBox1 BlackBox2 Tasks Game

BlackBox1:
	cd BlackBox1 && $(JASPER) do.tcl

BlackBox2:
	cd BlackBox2 && $(JASPER) do_bb2.tcl

Tasks:
	cd Tasks && $(JASPER) do.tcl

Game:
	cd Game && $(JASPER) do.tcl

clean:
	rm -rf */jgproject
