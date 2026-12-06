my $x = "a"; my @w = (\$x); sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } ${$w[0]}), "\n";
