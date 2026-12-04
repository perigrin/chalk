my $r = [1, 2]; sub c { $r->[0] = 9; "c" } print join(",", map { $_ // "u" } ($r->[0], c())[0, 1]), "\n";
