my $r = [1, 2]; sub c { $r->[1] = 9; "c" } print sprintf("%s|%s", @$r, c()), "\n";
