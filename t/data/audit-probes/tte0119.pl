my $x = 1; my $r = \$x; sub c { $x = 9; "c" } my @l = grep { defined } $$r, c(); print join(",", map { $_ // "u" } @l), "\n";
