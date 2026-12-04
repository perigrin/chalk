my $x = 1; my $r = \$x; sub c { $$r = 9; "c" } print join(",", map { $_ // "u" } ($x, c())[0, 1]), "\n";
