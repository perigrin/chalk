my $x = 1; my @r = (\$x); sub c { $x = 9; "c" } my @l = (${$r[0]}, c()); print join(",", map { $_ // "u" } @l), "\n";
