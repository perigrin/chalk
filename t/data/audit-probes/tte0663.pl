my $x = 1; my $t; sub c { $t = 9; "c" } my @l = grep { defined } ($t = $x), c(); print join(",", map { $_ // "u" } @l), "\n";
