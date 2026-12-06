my $x = "a"; my @w = (\$x); sub c { $x = 9; "c" } sub r { return (${$w[0]}, c()) } print join(",", map { $_ // "u" } r()), "\n";
