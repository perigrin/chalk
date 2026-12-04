my @x = (1, 2); my $r = \@x; sub c { $x[0] = 9; "c" } print join(",", map { $_ // "u" } ($$r[0], c())[0, 1]), "\n";
