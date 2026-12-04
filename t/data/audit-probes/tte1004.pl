my $x = 1; sub c { undef($x); "c" } my @l = [$x, c()]->@*; print join(",", map { $_ // "u" } @l), "\n";
