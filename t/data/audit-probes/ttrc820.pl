my $x = "a"; my @w = (\$x); sub c { $x = 9; "c" } print join(",", map { $_ // "u" } ${$w[0]}, c()), "\n";
