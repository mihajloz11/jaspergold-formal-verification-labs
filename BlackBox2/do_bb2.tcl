clear -all

analyze -sv09 v_bb_model.v
analyze -sv09 top.sv

elaborate -top {top}

clock clk
reset rst

prove -bg -all

