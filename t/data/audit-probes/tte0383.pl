my $r = [1, 2]; sub c { $r->[0] = 9; "c" } print sprintf("%s|%s", $r->[0], c()), "\n";
