my @x = (1, 2); sub c { $x[1] = 9; "c" } sub r { my $k = shift; return $k ? (reverse @x, c()) : () } print join(",", r(1)), "\n";
