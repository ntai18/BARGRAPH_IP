connect -url tcp:127.0.0.1:3121
targets -set -filter {jtag_cable_name =~ "Digilent Arty 210319A277E0A" && level==0} -index 0
fpga -file D:/project/bargraph/arty_bargraph_sys/vitis/bargraph/_ide/bitstream/design_1_wrapper.bit
configparams mdm-detect-bscan-mask 2
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
rst -system
after 3000
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
dow D:/project/bargraph/arty_bargraph_sys/vitis/bargraph/Debug/bargraph.elf
targets -set -nocase -filter {name =~ "*microblaze*#0" && bscan=="USER2" }
con
