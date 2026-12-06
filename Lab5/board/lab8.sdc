# lab8.sdc - timing constraint: the 50 MHz board clock (the same as Labs 2 - 4)
create_clock -name CLOCK_50 -period 20.000 [get_ports CLOCK_50]
derive_clock_uncertainty
