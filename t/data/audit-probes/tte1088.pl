my $x = 1; sub w { $_[0] = 9 } sub c { w($x); "c" } my @l = grep { defined } $x, c(); print join(",", map { $_ // "u" } @l), "\n";
