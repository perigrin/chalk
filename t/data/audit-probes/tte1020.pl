my $x = 1; sub c { undef($x); "c" } my @l = grep { defined } $x, c(); print join(",", map { $_ // "u" } @l), "\n";
