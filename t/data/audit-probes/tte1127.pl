my $x = 1; my $r = \$x; sub c { $$r++; "c" } print join(",", map { $_ // "u" } ($x, c())[0, 1]), "\n";
