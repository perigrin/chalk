my $r = [1, 2]; sub c { $r->[1] = 9; "c" } print join(",", sort(@$r, c())), "\n";
