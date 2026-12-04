my $r = [1, 2]; sub c { $r->[1] = 9; "c" } print join(",", map { $_ // "u" } (@$r, c())[0, 1]), "\n";
