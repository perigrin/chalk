my $x = 1; my $r = \$x; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } ($$r, c())[0, 1]), "\n";
