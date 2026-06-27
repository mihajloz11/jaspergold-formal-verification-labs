analyze -sv sv_model.sv
analyze -sv bb1_top.sv
analyze -sv bb1_checker.sv
analyze -sv bb1_bind.sv

elaborate -top bb1_top

clock clk
reset rst

prove -all

report -summary


