my $x = 1; my $z = 5; my $r = \$x; sub c { $r = \$z; "c" } print join(",", map { $_ // "u" } ($$r, c())[0, 1]), "\n";
