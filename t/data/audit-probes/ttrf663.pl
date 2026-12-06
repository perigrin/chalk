my %x = (k => 1); print join(",", grep { $_++ for values %x; 1 } $x{k}), "\n";
