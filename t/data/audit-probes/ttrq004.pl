our %x = (a => 1); our %y; *y = \%x; $y{b} = 2; print join(",", sort keys %x), "\n";
