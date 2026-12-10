iverilog -g2012 -o sim.out apb_slave.sv apb_master.sv tb_top.sv
vvp sim.out