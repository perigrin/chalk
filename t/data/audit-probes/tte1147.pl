my $x = 1; my @q = (\$x); sub c { $x = 9; "c" } sub r { return (${$q[0]}, c()) } print join(",", map { $_ // "u" } r()), "\n";
