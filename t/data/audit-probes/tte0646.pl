my $x = 1; sub c { $x = 9; "c" } my @l = grep { defined } ($x .= "a"), c(); print join(",", map { $_ // "u" } @l), "\n";
