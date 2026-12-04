my $x = 1; my @q = (\$x); sub c { $x = 9; "c" } print join(",", map { $_ // "u" } (${$q[0]}, c())[0, 1]), "\n";
