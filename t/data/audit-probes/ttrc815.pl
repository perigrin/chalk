my $x = "a"; my @w = (\$x); sub c { $x = 9; "c" } my @l = (${$w[0]}, c()); print join(",", map { $_ // "u" } @l), "\n";
