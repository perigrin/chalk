my $x = 1; my @q = (\$x); sub c { $x = 9; "c" } my @l = map { $$_ } \(${$q[0]}, c()); print join(",", map { $_ // "u" } @l), "\n";
