my @x = ([1], [2]); sub c { $x[1][0] = 9; "c" } sub r { my $k = shift; return $k ? (map { @$_ } @x, c()) : () } print join(",", r(1)), "\n";
