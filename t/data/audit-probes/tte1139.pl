my $x = 1; my $r = \$x; sub c { $$r++; "c" } my @l = grep { defined } $x, c(); print join(",", map { $_ // "u" } @l), "\n";
